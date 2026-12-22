#!/usr/bin/env python3
"""Validate the committed province data independently of the importer.

Offline QA tool: shapely is not a game dependency. Run it after any change to
data/provinces/ and in review before the data is used by the game.

Checks:
  * index schema, provenance and simplification record
  * province ID format, uniqueness and per-country sequencing
  * every index record has a matching feature and vice versa
  * rings closed, finite, in range, at least four positions, no self-intersection
  * no ring spans the antimeridian outside the polar band
  * each country's provinces form a valid coverage (no overlap, no gaps)
  * provinces of different countries do not overlap
  * adjacency is symmetric, refers to known IDs and is backed by a shared edge

Usage:
    python3 tools/validate_provinces.py
    python3 tools/validate_provinces.py --data-dir data/provinces --report /tmp/validation.json
"""

from __future__ import annotations

import argparse
import json
import math
import re
import sys
from pathlib import Path

import shapely
from shapely.geometry import shape

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = PROJECT_ROOT / "data" / "provinces"
ID_PATTERN = re.compile(r"^prv:cty:([A-Z]{3}):(\d{4})$")
COORDINATE_PRECISION = 5


class Validator:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.checks: list[str] = []

    def check(self, condition: bool, message: str) -> bool:
        if condition:
            self.checks.append(message)
            return True
        self.errors.append(message)
        return False

    def fail(self, message: str) -> None:
        self.errors.append(message)


def segment_key(point_a, point_b) -> tuple:
    first = (round(point_a[0], COORDINATE_PRECISION), round(point_a[1], COORDINATE_PRECISION))
    second = (round(point_b[0], COORDINATE_PRECISION), round(point_b[1], COORDINATE_PRECISION))
    return (first, second) if first <= second else (second, first)


def ring_problems(ring) -> list[str]:
    problems: list[str] = []
    if len(ring) < 4:
        problems.append("ring has fewer than four positions")
        return problems
    if ring[0][0] != ring[-1][0] or ring[0][1] != ring[-1][1]:
        problems.append("ring is not closed")
    for coordinate in ring:
        if len(coordinate) < 2:
            problems.append("coordinate has fewer than two values")
            break
        lon, lat = float(coordinate[0]), float(coordinate[1])
        if not math.isfinite(lon) or not math.isfinite(lat):
            problems.append("coordinate is not finite")
            break
        if lon < -180.0 or lon > 180.0 or lat < -90.0 or lat > 90.0:
            problems.append("coordinate is outside the valid longitude/latitude range")
            break
    longitudes = [float(c[0]) for c in ring]
    latitudes = [float(c[1]) for c in ring]
    if max(longitudes) - min(longitudes) > 180.0 and max(abs(v) for v in latitudes) < 85.0:
        problems.append("ring spans the antimeridian outside the polar band")
    return problems


def raw_rings(geometry_payload: dict) -> list[list]:
    """Return rings exactly as stored in the file, without shapely normalisation."""
    coordinates = geometry_payload.get("coordinates") or []
    if geometry_payload.get("type") == "Polygon":
        return [ring for ring in coordinates if isinstance(ring, list)]
    rings: list[list] = []
    for polygon in coordinates:
        if isinstance(polygon, list):
            rings.extend(ring for ring in polygon if isinstance(ring, list))
    return rings


def shared_segments(geometry) -> set[tuple]:
    polygons = geometry.geoms if geometry.geom_type == "MultiPolygon" else [geometry]
    keys: set[tuple] = set()
    for polygon in polygons:
        for ring in [polygon.exterior, *polygon.interiors]:
            coordinates = list(ring.coords)
            for position in range(len(coordinates) - 1):
                keys.add(segment_key(coordinates[position], coordinates[position + 1]))
    return keys


def validate(data_dir: Path, validator: Validator) -> dict:
    index_path = data_dir / "index.json"
    if not validator.check(index_path.exists(), f"index file exists: {index_path}"):
        return {}

    index = json.loads(index_path.read_text(encoding="utf-8"))
    validator.check(index.get("schema_version") == 1, "index schema_version is 1")
    source = index.get("source", {})
    validator.check(bool(source.get("dataset")), "index records the source dataset")
    validator.check(bool(source.get("commit")), "index records the pinned source commit")
    validator.check(bool(source.get("sha256")), "index records the source checksum")
    validator.check(bool(source.get("license")), "index records the source license")
    simplification = index.get("simplification", {})
    validator.check(
        simplification.get("method") == "shapely.ops.coverage_simplify",
        "index records topology-preserving simplification",
    )

    countries = index.get("countries", {})
    provinces = index.get("provinces", {})
    validator.check(bool(countries), "index lists at least one country")
    validator.check(bool(provinces), "index lists provinces")

    geometries: dict[str, dict] = {}
    country_geometry: dict[str, list] = {}
    adjacency: dict[str, list[str]] = {}
    totals = {"provinces": 0, "positions": 0}

    for iso3, country in countries.items():
        file_path = data_dir / str(country.get("file", ""))
        if not validator.check(file_path.exists(), f"{iso3}: province file exists"):
            continue
        validator.check(bool(country.get("display_name")), f"{iso3}: Turkish display name present")

        collection = json.loads(file_path.read_text(encoding="utf-8"))
        validator.check(collection.get("type") == "FeatureCollection", f"{iso3}: file is a FeatureCollection")
        features = collection.get("features", [])
        validator.check(
            len(features) == int(country.get("province_count", -1)),
            f"{iso3}: feature count matches province_count ({len(features)})",
        )

        sequences: list[int] = []
        country_geometries: list = []
        for feature in features:
            properties = feature.get("properties", {})
            province_id = str(properties.get("id", ""))
            match = ID_PATTERN.match(province_id)
            if not validator.check(match is not None, f"{iso3}: province id matches the project format ({province_id})"):
                continue
            validator.check(match.group(1) == iso3, f"{iso3}: province id country segment matches the file")
            validator.check(
                properties.get("country_id") == f"cty:{iso3}",
                f"{province_id}: feature country_id matches the file",
            )
            sequences.append(int(match.group(2)))

            record = provinces.get(province_id)
            if not validator.check(record is not None, f"{province_id}: index record exists"):
                continue
            validator.check(record.get("country_id") == f"cty:{iso3}", f"{province_id}: index country_id matches")
            validator.check(bool(record.get("display_name")), f"{province_id}: display name present")
            validator.check(bool(record.get("source_name")), f"{province_id}: source name preserved")
            validator.check(
                isinstance(record.get("aliases"), dict) and bool(record["aliases"].get("adm1_code")),
                f"{province_id}: source crosswalk preserved",
            )
            adjacency[province_id] = list(record.get("neighbours", []))

            geometry_payload = feature.get("geometry", {})
            validator.check(
                geometry_payload.get("type") in ("Polygon", "MultiPolygon"),
                f"{province_id}: geometry is polygonal",
            )
            for ring in raw_rings(geometry_payload):
                for problem in ring_problems(ring):
                    validator.fail(f"{province_id}: {problem}")
            geometry = shape(geometry_payload)
            validator.check(not geometry.is_empty, f"{province_id}: geometry is not empty")
            validator.check(geometry.is_valid, f"{province_id}: geometry is OGC-valid")
            geometries[province_id] = geometry
            country_geometries.append(geometry)

        if sequences:
            validator.check(
                sorted(sequences) == list(range(1, len(sequences) + 1)),
                f"{iso3}: province sequence numbers are 0001..{len(sequences):04d} without gaps",
            )
        if country_geometries:
            validator.check(
                shapely.coverage_is_valid(country_geometries),
                f"{iso3}: provinces form a valid coverage (no overlap, no gaps)",
            )
        country_geometry[iso3] = country_geometries
        totals["provinces"] += len(features)
        totals["positions"] += sum(
            sum(len(ring.coords) for ring in ([p.exterior, *p.interiors] if p.geom_type == "Polygon"
                                              else [ring for part in p.geoms for ring in [part.exterior, *part.interiors]]))
            for p in country_geometries
        )

    validator.check(
        totals["provinces"] == len(provinces),
        f"index province records match features ({len(provinces)} records, {totals['provinces']} features)",
    )

    iso_list = list(country_geometry)
    for first_index in range(len(iso_list)):
        for second_index in range(first_index + 1, len(iso_list)):
            first, second = iso_list[first_index], iso_list[second_index]
            overlap = shapely.unary_union(country_geometry[first]).intersection(
                shapely.unary_union(country_geometry[second])
            )
            validator.check(
                overlap.is_empty or overlap.area < 1e-9,
                f"{first}/{second}: provinces do not overlap",
            )

    for province_id, neighbours in adjacency.items():
        for neighbour in neighbours:
            if not validator.check(neighbour in geometries, f"{province_id}: neighbour {neighbour} exists"):
                continue
            validator.check(neighbour != province_id, f"{province_id}: does not list itself as a neighbour")
            validator.check(
                province_id in adjacency.get(neighbour, []),
                f"{province_id}/{neighbour}: adjacency is symmetric",
            )
            shared = shared_segments(geometries[province_id]) & shared_segments(geometries[neighbour])
            validator.check(bool(shared), f"{province_id}/{neighbour}: adjacency is backed by a shared edge")

    totals["countries"] = len(countries)
    totals["adjacency_pairs"] = sum(len(values) for values in adjacency.values()) // 2
    return totals


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--data-dir", type=Path, default=DATA_DIR)
    parser.add_argument("--report", type=Path, default=None)
    arguments = parser.parse_args()

    validator = Validator()
    totals = validate(arguments.data_dir, validator)
    report = {
        "data_dir": str(arguments.data_dir),
        "checks_passed": len(validator.checks),
        "errors": validator.errors,
        "totals": totals,
        "shapely_version": shapely.__version__,
    }
    text = json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True)
    if arguments.report:
        arguments.report.write_text(text + "\n", encoding="utf-8")
    print(text)

    if validator.errors:
        print(f"FAILED: {len(validator.errors)} problem(s)", file=sys.stderr)
        return 1
    print(f"OK: {len(validator.checks)} checks passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
