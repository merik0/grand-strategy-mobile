#!/usr/bin/env python3
"""Validate the reduced Natural Earth country GeoJSON used by the map prototype."""
import json
import math
from pathlib import Path

DATA_PATH = Path(__file__).resolve().parents[1] / "data" / "world_countries.geojson"
EXPECTED_FEATURES = 177


def fail(message: str) -> None:
    raise SystemExit(f"World data validation failed: {message}")


def validate_ring(ring, feature_name: str, polygon_index: int, ring_index: int) -> int:
    label = f"{feature_name}, polygon {polygon_index}, ring {ring_index}"
    if not isinstance(ring, list) or len(ring) < 4:
        fail(f"{label} must contain at least four coordinates")
    if ring[0] != ring[-1]:
        fail(f"{label} is not closed")
    for point_index, point in enumerate(ring):
        if not isinstance(point, list) or len(point) < 2:
            fail(f"{label}, point {point_index} is not a coordinate pair")
        lon, lat = point[0], point[1]
        if (isinstance(lon, bool) or isinstance(lat, bool)
                or not isinstance(lon, (int, float))
                or not isinstance(lat, (int, float))
                or not math.isfinite(lon) or not math.isfinite(lat)):
            fail(f"{label}, point {point_index} has non-finite/non-numeric coordinates")
        if not -180 <= lon <= 180 or not -90 <= lat <= 90:
            fail(f"{label}, point {point_index} is outside longitude/latitude bounds")
    validate_ring_topology(ring, label)
    return len(ring)


def dedupe_ring(ring):
    """Drop repeated consecutive points, which are harmless for triangulation."""
    cleaned = []
    for point in ring:
        if not cleaned or point != cleaned[-1]:
            cleaned.append(point)
    if cleaned and cleaned[0] != cleaned[-1]:
        cleaned.append(cleaned[0])
    return cleaned


def _orientation(a, b, c) -> int:
    value = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    if abs(value) < 1e-12:
        return 0
    return 1 if value > 0 else -1


def _segments_cross(p1, p2, p3, p4) -> bool:
    return (
        _orientation(p1, p2, p3) != _orientation(p1, p2, p4)
        and _orientation(p3, p4, p1) != _orientation(p3, p4, p2)
    )


def validate_ring_topology(ring, label: str) -> None:
    """Reject rings that Godot cannot fill and rings that cross the antimeridian.

    Godot triangulates each country ring at draw time; a self-intersecting ring
    produces "Invalid polygon data, triangulation failed" and the country is
    drawn without a fill. A longitude jump above 180 degrees is only valid on
    the South-Pole seam, where every longitude is the same point.
    """
    points = dedupe_ring(ring)
    segments = len(points) - 1
    for i in range(segments):
        for j in range(i + 1, segments):
            if abs(i - j) <= 1 or (i == 0 and j == segments - 1):
                continue
            if _segments_cross(points[i], points[i + 1], points[j], points[j + 1]):
                fail(f"{label} self-intersects between segments {i} and {j}")

    for index in range(len(ring) - 1):
        if abs(ring[index][0] - ring[index + 1][0]) > 180:
            polar = abs(ring[index][1]) == 90 and abs(ring[index + 1][1]) == 90
            if not polar:
                fail(f"{label} crosses the antimeridian outside the polar seam at point {index}")


def main() -> None:
    try:
        data = json.loads(DATA_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        fail(str(error))

    if not isinstance(data, dict) or data.get("type") != "FeatureCollection":
        fail("root must be a GeoJSON FeatureCollection")
    features = data.get("features")
    if not isinstance(features, list) or len(features) != EXPECTED_FEATURES:
        fail(f"expected {EXPECTED_FEATURES} country features")

    seen_ids = set()
    polygon_count = 0
    ring_count = 0
    point_count = 0
    # Mirror the runtime's 15-degree picking grid and verify that every
    # exterior-ring vertex is registered in the cell used by a tap there.
    grid_degrees = 15.0
    spatial_cells = {}

    for index, feature in enumerate(features):
        if not isinstance(feature, dict) or feature.get("type") != "Feature":
            fail(f"feature {index} is not a GeoJSON Feature")
        properties = feature.get("properties")
        if not isinstance(properties, dict):
            fail(f"feature {index} has no properties object")
        name, country_id = properties.get("name"), properties.get("iso3")
        if not isinstance(name, str) or not name.strip():
            fail(f"feature {index} has no country name")
        if not isinstance(country_id, str) or len(country_id) != 3:
            fail(f"{name} has no three-character ISO3 identifier")
        if country_id in seen_ids:
            fail(f"duplicate country ISO3 identifier: {country_id}")
        seen_ids.add(country_id)

        geometry = feature.get("geometry")
        if not isinstance(geometry, dict):
            fail(f"{name} has no geometry")
        geometry_type = geometry.get("type")
        coordinates = geometry.get("coordinates")
        if geometry_type == "Polygon":
            polygons = [coordinates]
        elif geometry_type == "MultiPolygon":
            polygons = coordinates
        else:
            fail(f"{name} has unsupported geometry type: {geometry_type}")
        if not isinstance(polygons, list) or not polygons:
            fail(f"{name} has no polygon coordinate groups")

        for polygon_index, polygon in enumerate(polygons):
            if not isinstance(polygon, list) or not polygon:
                fail(f"{name}, polygon {polygon_index} has no rings")
            polygon_count += 1
            for ring_index, ring in enumerate(polygon):
                point_count += validate_ring(ring, name, polygon_index, ring_index)
                ring_count += 1

            # Runtime stores one shape per polygon, indexed by its exterior
            # bounds. Check all exterior vertices, including exact grid edges.
            exterior = polygon[0]
            min_lon = min(point[0] for point in exterior)
            max_lon = max(point[0] for point in exterior)
            min_lat = min(point[1] for point in exterior)
            max_lat = max(point[1] for point in exterior)
            min_x = max(0, min(24, math.floor((min_lon + 180.0) / grid_degrees)))
            max_x = max(0, min(24, math.floor((max_lon + 180.0) / grid_degrees)))
            min_y = max(0, min(12, math.floor((min_lat + 90.0) / grid_degrees)))
            max_y = max(0, min(12, math.floor((max_lat + 90.0) / grid_degrees)))
            registered = {
                (cell_x, cell_y)
                for cell_x in range(min_x, max_x + 1)
                for cell_y in range(min_y, max_y + 1)
            }
            for point_index, (lon, lat, *_) in enumerate(exterior):
                cell = (
                    max(0, min(24, math.floor((lon + 180.0) / grid_degrees))),
                    max(0, min(12, math.floor((lat + 90.0) / grid_degrees))),
                )
                if cell not in registered:
                    fail(
                        f"{name}, polygon {polygon_index}, exterior point "
                        f"{point_index} is missing from its picking-grid cell"
                    )

    if len(seen_ids) != EXPECTED_FEATURES:
        fail("country identifiers are not unique")
    print(
        "OK: GeoJSON countries="
        f"{len(features)}, polygons={polygon_count}, rings={ring_count}, "
        f"coordinates={point_count}, unique ISO3 identifiers={len(seen_ids)}, "
        "spatial picking-grid vertex coverage=OK, ring topology=OK"
    )


if __name__ == "__main__":
    main()
