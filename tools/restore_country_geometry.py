#!/usr/bin/env python3
"""Restore individually broken country rings from the pinned Natural Earth source.

The runtime map file `data/world_countries.geojson` is a reduced copy of Natural
Earth 1:110m Admin-0 countries. Three rings in that reduced copy are not simple
polygons in the equirectangular plane, so Godot's polygon triangulation fails and
the affected countries render without a fill:

* SAH (Western Sahara) - reduced ring self-intersects.
* TKM (Turkmenistan)   - reduced ring self-intersects.
* ATA (Antarctica)     - the reduction moved the South-Pole seam north, so the
  main ring crosses itself.

The pinned Natural Earth source contains the same countries at the same scale
with valid rings. This tool copies only the broken polygons from the source and
leaves every other feature, property, and ID untouched.

Usage:
    python3 tools/restore_country_geometry.py --source ne_110m_admin_0_countries.geojson
    python3 tools/restore_country_geometry.py --source ... --check   # verify only
"""
import argparse
import json
from pathlib import Path

TARGET_PATH = Path(__file__).resolve().parents[1] / "data" / "world_countries.geojson"

# (target ISO3, polygon index inside that feature) pairs verified broken.
REPAIRS = [("SAH", 0), ("TKM", 0), ("ATA", 7)]

EPSILON = 1e-9


def _polygons(feature):
    geometry = feature["geometry"]
    coordinates = geometry["coordinates"]
    return [coordinates] if geometry["type"] == "Polygon" else coordinates


def _set_polygon(feature, polygon_index, polygon):
    geometry = feature["geometry"]
    if geometry["type"] == "Polygon":
        geometry["coordinates"] = polygon
    else:
        geometry["coordinates"][polygon_index] = polygon


def _dedupe(ring):
    cleaned = []
    for point in ring:
        if not cleaned or point != cleaned[-1]:
            cleaned.append(point)
    if cleaned and cleaned[0] != cleaned[-1]:
        cleaned.append(cleaned[0])
    return cleaned


def _orientation(a, b, c):
    value = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    if abs(value) < 1e-12:
        return 0
    return 1 if value > 0 else -1


def _segments_cross(p1, p2, p3, p4):
    return (
        _orientation(p1, p2, p3) != _orientation(p1, p2, p4)
        and _orientation(p3, p4, p1) != _orientation(p3, p4, p2)
    )


def self_intersections(ring):
    points = _dedupe(ring)
    count = 0
    segments = len(points) - 1
    for i in range(segments):
        for j in range(i + 1, segments):
            if abs(i - j) <= 1 or (i == 0 and j == segments - 1):
                continue
            if _segments_cross(points[i], points[i + 1], points[j], points[j + 1]):
                count += 1
    return count


def antimeridian_jumps(ring):
    return [
        index
        for index in range(len(ring) - 1)
        if abs(ring[index][0] - ring[index + 1][0]) > 180.0
    ]


def _bbox(ring):
    lons = [point[0] for point in ring]
    lats = [point[1] for point in ring]
    return min(lons), max(lons), min(lats), max(lats)


def _inside(inner, outer):
    return (
        inner[0] >= outer[0] - EPSILON
        and inner[1] <= outer[1] + EPSILON
        and inner[2] >= outer[2] - EPSILON
        and inner[3] <= outer[3] + EPSILON
    )


def _find_feature(features, key, value):
    for feature in features:
        if feature["properties"].get(key) == value:
            return feature
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, help="pinned ne_110m_admin_0_countries.geojson")
    parser.add_argument("--target", default=str(TARGET_PATH), help="runtime world_countries.geojson")
    parser.add_argument("--check", action="store_true", help="validate only, do not write")
    args = parser.parse_args()

    target_path = Path(args.target)
    source = json.loads(Path(args.source).read_text(encoding="utf-8"))
    target = json.loads(target_path.read_text(encoding="utf-8"))
    original = json.loads(target_path.read_text(encoding="utf-8"))

    source_features = source["features"]
    target_features = target["features"]
    problems = []

    for iso3, polygon_index in REPAIRS:
        target_feature = _find_feature(target_features, "iso3", iso3)
        source_feature = _find_feature(source_features, "ADM0_A3", iso3)
        if target_feature is None or source_feature is None:
            problems.append(f"{iso3}: feature missing (target={target_feature is not None}, source={source_feature is not None})")
            continue

        target_name = target_feature["properties"].get("name")
        source_name = source_feature["properties"].get("ADMIN")
        if target_name != source_name:
            problems.append(f"{iso3}: name mismatch ({target_name!r} vs {source_name!r})")
            continue

        target_polygons = _polygons(target_feature)
        source_polygons = _polygons(source_feature)
        if polygon_index >= len(target_polygons) or polygon_index >= len(source_polygons):
            problems.append(f"{iso3}: polygon index {polygon_index} out of range")
            continue

        target_ring = target_polygons[polygon_index][0]
        source_ring = source_polygons[polygon_index][0]

        if source_ring[0] != source_ring[-1]:
            problems.append(f"{iso3}[{polygon_index}]: source ring is not closed")
            continue
        if self_intersections(source_ring):
            problems.append(f"{iso3}[{polygon_index}]: source ring self-intersects")
            continue
        if not _inside(_bbox(target_ring), _bbox(source_ring)):
            problems.append(f"{iso3}[{polygon_index}]: source bbox does not contain the current bbox")
            continue
        if not self_intersections(target_ring):
            print(f"{iso3}[{polygon_index}]: already simple, no change needed")
            continue

        before = len(target_ring)
        replacement = json.loads(json.dumps(source_polygons[polygon_index]))
        _set_polygon(target_feature, polygon_index, replacement)
        after = len(replacement[0])
        print(
            f"{iso3}[{polygon_index}]: restored from source, "
            f"points {before} -> {after}, bbox {_bbox(target_ring)} -> {_bbox(replacement[0])}"
        )

    if problems:
        for problem in problems:
            print(f"ERROR: {problem}")
        raise SystemExit(1)

    # Post-condition: every repaired ring must now be simple and free of
    # non-polar antimeridian jumps. Verify before writing anything.
    for iso3, polygon_index in REPAIRS:
        target_feature = _find_feature(target_features, "iso3", iso3)
        ring = _polygons(target_feature)[polygon_index][0]
        if self_intersections(ring):
            raise SystemExit(f"ERROR: {iso3}[{polygon_index}] still self-intersects after repair")
        for index in antimeridian_jumps(ring):
            first, second = ring[index], ring[index + 1]
            if abs(first[1]) != 90.0 or abs(second[1]) != 90.0:
                raise SystemExit(
                    f"ERROR: {iso3}[{polygon_index}] has a non-polar antimeridian jump at {index}"
                )

    untouched_before = [feature for feature in original["features"] if feature["properties"]["iso3"] not in {iso for iso, _ in REPAIRS}]
    untouched_after = [feature for feature in target_features if feature["properties"]["iso3"] not in {iso for iso, _ in REPAIRS}]
    if untouched_before != untouched_after:
        raise SystemExit("ERROR: a non-repaired feature changed; aborting")

    if args.check:
        print("OK: repairs are applicable and no other feature would change")
        return

    payload = json.dumps(target, separators=(",", ":"))
    target_path.write_text(payload, encoding="utf-8")
    print(f"OK: wrote {target_path} ({len(payload)} characters, was {len(json.dumps(original, separators=(',', ':')))} )")


if __name__ == "__main__":
    main()
