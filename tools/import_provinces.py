#!/usr/bin/env python3
"""Import Natural Earth Admin-1 provinces into the project province data format.

This is an offline authoring tool. It is not shipped with the game and shapely is
not a game dependency: the game only reads the JSON this script writes.

Source (pinned, public domain):
    nvkelso/natural-earth-vector @ ca96624a56bd078437bca8184e78163e5039ad19
    geojson/ne_10m_admin_1_states_provinces.geojson
    geojson/ne_110m_admin_0_countries.geojson  (country Turkish display names)

Output:
    data/provinces/index.json          province records, provenance, adjacency
    data/provinces/<ISO3>.geojson      simplified province geometry per country

Usage:
    python3 tools/import_provinces.py --countries TUR NLD CHE
    python3 tools/import_provinces.py --countries TUR NLD CHE --report /tmp/report.json

Simplification uses shapely.ops.coverage_simplify so shared borders are
simplified once and stay edge-matched. Per-polygon simplify is refused because
it opens gaps and overlaps between neighbouring provinces.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import sys
import urllib.request
from pathlib import Path

import shapely
from shapely.geometry import MultiPolygon, Polygon, shape
from shapely.validation import explain_validity

PROJECT_ROOT = Path(__file__).resolve().parents[1]
WORLD_DATA_PATH = PROJECT_ROOT / "data" / "world_countries.geojson"
OUTPUT_DIR = PROJECT_ROOT / "data" / "provinces"
CACHE_DIR = Path.home() / ".cache" / "grand-strategy-mobile"

SOURCE_COMMIT = "ca96624a56bd078437bca8184e78163e5039ad19"
ADMIN1_URL = (
    "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/"
    f"{SOURCE_COMMIT}/geojson/ne_10m_admin_1_states_provinces.geojson"
)
ADMIN0_URL = (
    "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/"
    f"{SOURCE_COMMIT}/geojson/ne_110m_admin_0_countries.geojson"
)
ADMIN1_SHA256 = "22d0e3ad85eb3e27f17cabf8ba2d50e554fbc27a87796ff891d958185da62fb5"
ADMIN0_SHA256 = "6866c877d39cba9c357620878839b336d569f8c662d3cfab4cb1dbe2d39c977f"
ADMIN1_VERSION = "5.1.1"
# 0.01 deg keeps the worst province border within ~0.6 px of the unsimplified
# source at the deepest province zoom (8x); 0.02 deg allowed ~1.8 px.
DEFAULT_TOLERANCE = 0.01
COORDINATE_PRECISION = 5
MAX_REPAIR_AREA_DRIFT = 0.001


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def fetch_pinned(url: str, expected_sha256: str, cache_name: str) -> Path:
    """Return a cached copy of a pinned source file, downloading it if needed."""
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    path = CACHE_DIR / cache_name
    if not path.exists():
        print(f"Downloading {url}", file=sys.stderr)
        urllib.request.urlretrieve(url, path)
    actual = sha256_of(path)
    if actual != expected_sha256:
        raise SystemExit(
            f"Checksum mismatch for {path}: expected {expected_sha256}, got {actual}. "
            "Delete the cached file and retry, or check the pinned source."
        )
    return path


def load_features(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if data.get("type") != "FeatureCollection":
        raise SystemExit(f"{path} is not a GeoJSON FeatureCollection")
    return data["features"]


def runtime_roster() -> set[str]:
    features = load_features(WORLD_DATA_PATH)
    return {str(f["properties"].get("iso3", "")) for f in features if f.get("properties")}


def turkish_country_names(path: Path) -> dict[str, dict[str, str]]:
    names: dict[str, dict[str, str]] = {}
    for feature in load_features(path):
        props = feature.get("properties", {})
        iso3 = str(props.get("ADM0_A3", ""))
        if not iso3:
            continue
        names[iso3] = {
            "display_name": str(props.get("NAME_TR") or props.get("NAME") or iso3),
            "source_name": str(props.get("NAME") or iso3),
        }
    return names


def ring_is_closed_and_finite(ring: list) -> bool:
    if not isinstance(ring, list) or len(ring) < 4:
        return False
    first, last = ring[0], ring[-1]
    if len(first) < 2 or len(last) < 2:
        return False
    if first[0] != last[0] or first[1] != last[1]:
        return False
    for coordinate in ring:
        if len(coordinate) < 2:
            return False
        lon, lat = coordinate[0], coordinate[1]
        if not isinstance(lon, (int, float)) or not isinstance(lat, (int, float)):
            return False
        if not math.isfinite(lon) or not math.isfinite(lat):
            return False
        if lon < -180.0 or lon > 180.0 or lat < -90.0 or lat > 90.0:
            return False
    return True


def geometry_rings(geometry) -> list[list]:
    polygons = geometry.geoms if isinstance(geometry, MultiPolygon) else [geometry]
    rings: list[list] = []
    for polygon in polygons:
        rings.append(list(polygon.exterior.coords))
        rings.extend(list(interior.coords) for interior in polygon.interiors)
    return rings


def ensure_valid(geometries: list, labels: list[str], report: dict) -> list:
    """Repair OGC-invalid source geometries with an audited, bounded repair."""
    repaired: list = []
    repaired_labels: list[str] = []
    for geometry, label in zip(geometries, labels):
        if geometry.is_valid:
            repaired.append(geometry)
            continue
        reason = explain_validity(geometry)
        fixed = shapely.make_valid(geometry)
        if fixed.is_empty or not fixed.is_valid:
            raise SystemExit(f"{label}: cannot repair invalid geometry ({reason})")
        if fixed.geom_type not in ("Polygon", "MultiPolygon"):
            fixed = shapely.get_parts(fixed)
            fixed = MultiPolygon([part for part in fixed if isinstance(part, Polygon)])
            if fixed.is_empty:
                raise SystemExit(f"{label}: repair produced no polygonal geometry")
        drift = abs(fixed.area - geometry.area) / geometry.area
        if drift > MAX_REPAIR_AREA_DRIFT:
            raise SystemExit(f"{label}: repair changed area by {drift:.4%}, above the allowed bound")
        repaired.append(fixed)
        repaired_labels.append(label)
        report.setdefault("repaired_geometries", []).append(
            {"id": label, "reason": reason, "area_drift": round(drift, 8)}
        )
    report["repaired_count"] = len(repaired_labels)
    return repaired


def validate_imported(geometries: list, labels: list[str], tolerance: float, report: dict) -> None:
    """Fail the import if any post-simplification gate does not hold."""
    problems: list[str] = []

    invalid = [label for geometry, label in zip(geometries, labels) if not geometry.is_valid]
    if invalid:
        problems.append(f"invalid geometries after simplification: {invalid}")

    if not shapely.coverage_is_valid(geometries):
        problems.append("province coverage is not valid (overlap, gap or unmatched edges)")

    for geometry, label in zip(geometries, labels):
        for ring in geometry_rings(geometry):
            coordinates = [[round(x, COORDINATE_PRECISION), round(y, COORDINATE_PRECISION)] for x, y in ring]
            if not ring_is_closed_and_finite(coordinates):
                problems.append(f"{label}: ring is not closed or has invalid coordinates")
                break
            longitudes = [c[0] for c in coordinates]
            latitudes = [c[1] for c in coordinates]
            if max(longitudes) - min(longitudes) > 180.0 and max(abs(v) for v in latitudes) < 85.0:
                problems.append(f"{label}: ring spans the antimeridian outside the polar band")
                break

    if problems:
        raise SystemExit("Province validation failed:\n  - " + "\n  - ".join(problems))

    report["validation"] = {
        "invalid_geometries": 0,
        "coverage_is_valid": True,
        "rings_checked": sum(len(geometry_rings(g)) for g in geometries),
        "tolerance_degrees": tolerance,
    }


def rounded_coordinates(ring) -> list[list[float]]:
    return [[round(x, COORDINATE_PRECISION), round(y, COORDINATE_PRECISION)] for x, y in ring]


def geometry_to_geojson(geometry) -> dict:
    if isinstance(geometry, MultiPolygon):
        return {
            "type": "MultiPolygon",
            "coordinates": [
                [rounded_coordinates(polygon.exterior.coords)]
                + [rounded_coordinates(interior.coords) for interior in polygon.interiors]
                for polygon in geometry.geoms
            ],
        }
    return {
        "type": "Polygon",
        "coordinates": [rounded_coordinates(geometry.exterior.coords)]
        + [rounded_coordinates(interior.coords) for interior in geometry.interiors],
    }


def segment_key(point_a, point_b) -> tuple:
    first = (round(point_a[0], COORDINATE_PRECISION), round(point_a[1], COORDINATE_PRECISION))
    second = (round(point_b[0], COORDINATE_PRECISION), round(point_b[1], COORDINATE_PRECISION))
    return (first, second) if first <= second else (second, first)


def build_adjacency(geometries: list, province_ids: list[str]) -> dict[str, list[str]]:
    """Neighbours are provinces that share at least one border segment."""
    segment_owners: dict[tuple, set[int]] = {}
    for index, geometry in enumerate(geometries):
        for ring in geometry_rings(geometry):
            for position in range(len(ring) - 1):
                key = segment_key(ring[position], ring[position + 1])
                segment_owners.setdefault(key, set()).add(index)

    neighbours: dict[str, set[str]] = {province_id: set() for province_id in province_ids}
    for owners in segment_owners.values():
        if len(owners) != 2:
            continue
        first, second = tuple(owners)
        neighbours[province_ids[first]].add(province_ids[second])
        neighbours[province_ids[second]].add(province_ids[first])
    return {province_id: sorted(values) for province_id, values in neighbours.items()}


def count_positions(geometry) -> int:
    return sum(len(ring) for ring in geometry_rings(geometry))


def build_country_payload(iso3: str, records: list[dict]) -> dict:
    return {
        "type": "FeatureCollection",
        "name": iso3,
        "features": [
            {
                "type": "Feature",
                "properties": {"id": record["id"], "country_id": record["country_id"]},
                "geometry": record["geometry"],
            }
            for record in records
        ],
    }


def import_countries(countries: list[str], tolerance: float, admin1_path: Path, admin0_path: Path) -> dict:
    roster = runtime_roster()
    country_names = turkish_country_names(admin0_path)
    features = load_features(admin1_path)

    unknown = [iso3 for iso3 in countries if iso3 not in roster]
    if unknown:
        raise SystemExit(f"Requested countries are not in the runtime roster: {unknown}")

    report: dict = {
        "source": {
            "dataset": "Natural Earth 1:10m Admin-1 States/Provinces",
            "version": ADMIN1_VERSION,
            "commit": SOURCE_COMMIT,
            "url": ADMIN1_URL,
            "license": "Natural Earth public domain",
            "sha256": ADMIN1_SHA256,
            "country_name_source": {"url": ADMIN0_URL, "sha256": ADMIN0_SHA256},
        },
        "tolerance_degrees": tolerance,
        "countries": {},
        "files": {},
    }

    payloads: dict[str, str] = {}
    index_provinces: dict[str, dict] = {}
    index_countries: dict[str, dict] = {}
    excluded_parent_codes: set[str] = set()

    for iso3 in countries:
        selected = [f for f in features if f.get("properties", {}).get("adm0_a3") == iso3]
        if not selected:
            raise SystemExit(f"{iso3}: no Admin-1 features in the pinned source")
        selected.sort(key=lambda f: str(f["properties"].get("adm1_code", "")))

        geometries = [shape(f["geometry"]) for f in selected]
        labels = [str(f["properties"].get("adm1_code", "")) for f in selected]
        geometries = ensure_valid(geometries, labels, report)
        simplified = list(shapely.coverage_simplify(geometries, tolerance))
        validate_imported(simplified, labels, tolerance, report)

        province_ids = [f"prv:cty:{iso3}:{position + 1:04d}" for position in range(len(selected))]
        adjacency = build_adjacency(simplified, province_ids)

        records: list[dict] = []
        for position, (feature, geometry) in enumerate(zip(selected, simplified)):
            props = feature["properties"]
            province_id = province_ids[position]
            turkish_name = str(props.get("name_tr") or "").strip()
            source_name = str(props.get("name") or "").strip()
            display_name = turkish_name or source_name or province_id
            index_provinces[province_id] = {
                "country_id": f"cty:{iso3}",
                "display_name": display_name,
                "source_name": str(props.get("name") or ""),
                "aliases": {
                    "adm1_code": str(props.get("adm1_code") or ""),
                    "iso_3166_2": str(props.get("iso_3166_2") or ""),
                    "name_en": str(props.get("name_en") or ""),
                    "name_local": str(props.get("name_local") or ""),
                    "name_alt": str(props.get("name_alt") or ""),
                },
                "neighbours": adjacency[province_id],
            }
            records.append(
                {
                    "id": province_id,
                    "country_id": f"cty:{iso3}",
                    "geometry": geometry_to_geojson(geometry),
                }
            )

        payload = build_country_payload(iso3, records)
        text = json.dumps(payload, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
        payloads[f"{iso3}.geojson"] = text

        names = country_names.get(iso3, {"display_name": iso3, "source_name": iso3})
        index_countries[iso3] = {
            "display_name": names["display_name"],
            "source_name": names["source_name"],
            "file": f"{iso3}.geojson",
            "province_count": len(records),
        }
        report["countries"][iso3] = {
            "provinces": len(records),
            "positions": sum(count_positions(g) for g in simplified),
            "geometry_types": sorted({g.geom_type for g in simplified}),
            "provinces_missing_turkish_name": [
                province_id
                for province_id, record in index_provinces.items()
                if record["country_id"] == f"cty:{iso3}" and not record["display_name"]
            ],
            "provinces_where_turkish_equals_source": [
                province_id
                for province_id, record in index_provinces.items()
                if record["country_id"] == f"cty:{iso3}" and record["display_name"] == record["source_name"]
            ],
        }
        report["files"][f"{iso3}.geojson"] = len(text.encode("utf-8"))

    source_parent_codes = {str(f["properties"].get("adm0_a3", "")) for f in features}
    excluded_parent_codes = source_parent_codes - roster
    report["excluded_parent_codes"] = sorted(code for code in excluded_parent_codes if code)
    report["excluded_parent_code_count"] = len(report["excluded_parent_codes"])

    index = {
        "schema_version": 1,
        "source": report["source"],
        "simplification": {
            "method": "shapely.ops.coverage_simplify",
            "tolerance_degrees": tolerance,
            "coordinate_precision": COORDINATE_PRECISION,
            "tool": "tools/import_provinces.py",
            "shapely_version": shapely.__version__,
        },
        "countries": index_countries,
        "provinces": index_provinces,
    }
    payloads["index.json"] = json.dumps(index, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    report["index_bytes"] = len(payloads["index.json"].encode("utf-8"))
    report["total_positions"] = sum(
        int(data["positions"]) for data in report["countries"].values()
    )
    return {"payloads": payloads, "report": report}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--countries", nargs="+", default=["TUR", "NLD", "CHE"])
    parser.add_argument("--tolerance", type=float, default=DEFAULT_TOLERANCE)
    parser.add_argument("--out-dir", type=Path, default=OUTPUT_DIR)
    parser.add_argument("--report", type=Path, default=None)
    parser.add_argument("--check-determinism", action="store_true")
    arguments = parser.parse_args()

    admin1_path = fetch_pinned(ADMIN1_URL, ADMIN1_SHA256, "ne_10m_admin_1_states_provinces.geojson")
    admin0_path = fetch_pinned(ADMIN0_URL, ADMIN0_SHA256, "ne_110m_admin_0_countries.geojson")

    first = import_countries(arguments.countries, arguments.tolerance, admin1_path, admin0_path)
    if arguments.check_determinism:
        second = import_countries(arguments.countries, arguments.tolerance, admin1_path, admin0_path)
        if first["payloads"] != second["payloads"]:
            raise SystemExit("Import is not deterministic: two runs produced different output")
        first["report"]["deterministic"] = True

    out_dir: Path = arguments.out_dir
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, text in first["payloads"].items():
        (out_dir / name).write_text(text, encoding="utf-8")

    try:
        first["report"]["output_dir"] = str(out_dir.relative_to(PROJECT_ROOT))
    except ValueError:
        first["report"]["output_dir"] = str(out_dir)
    text = json.dumps(first["report"], ensure_ascii=False, indent=2, sort_keys=True)
    if arguments.report:
        arguments.report.write_text(text + "\n", encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
