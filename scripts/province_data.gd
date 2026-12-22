extends RefCounted
## Province data loader.
##
## The index (identity, Turkish display names, provenance, adjacency) loads once.
## Geometry loads per country on demand so the whole world never has to be in
## memory at the same time. Nothing here draws or mutates game state.

const INDEX_PATH := "res://data/provinces/index.json"
const PROVINCE_DIR := "res://data/provinces/"
const MIN_RING_POINTS := 3

var schema_version := 0
var source: Dictionary = {}
var simplification: Dictionary = {}
## iso3 -> {display_name, source_name, file, province_count}
var countries: Dictionary = {}
## province id -> {country_id, display_name, source_name, aliases, neighbours}
var province_records: Dictionary = {}
## "cty:TUR" -> "TUR"
var country_ids: Dictionary = {}

var last_load_ms := 0.0
var load_warnings: Array[String] = []

var _geometry: Dictionary = {}


func load_index(path: String = INDEX_PATH) -> bool:
    if not FileAccess.file_exists(path):
        push_error("Province index is missing: " + path)
        return false
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        push_error("Could not open the province index.")
        return false
    var parsed = JSON.parse_string(file.get_as_text())
    if not parsed is Dictionary:
        push_error("Province index is not valid JSON.")
        return false

    schema_version = int(parsed.get("schema_version", 0))
    source = parsed.get("source", {})
    simplification = parsed.get("simplification", {})
    countries = parsed.get("countries", {})
    province_records = parsed.get("provinces", {})
    country_ids.clear()
    for iso3 in countries:
        country_ids["cty:" + str(iso3)] = str(iso3)
    return schema_version > 0 and not countries.is_empty()


func has_country_data(iso3: String) -> bool:
    return countries.has(iso3)


func is_country_loaded(iso3: String) -> bool:
    return _geometry.has(iso3)


func loaded_countries() -> Array:
    return _geometry.keys()


func load_country(iso3: String) -> bool:
    if _geometry.has(iso3):
        return true
    if not countries.has(iso3):
        return false

    var path := PROVINCE_DIR + str(countries[iso3].get("file", ""))
    var started := Time.get_ticks_usec()
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        push_error("Could not open province geometry: " + path)
        return false
    var parsed = JSON.parse_string(file.get_as_text())
    if not parsed is Dictionary or str(parsed.get("type", "")) != "FeatureCollection":
        push_error("Province geometry is not a GeoJSON FeatureCollection: " + path)
        return false

    var loaded: Array[Dictionary] = []
    for feature in parsed.get("features", []):
        if not feature is Dictionary:
            continue
        var properties: Dictionary = feature.get("properties", {})
        var province_id := str(properties.get("id", ""))
        var record := get_province_record(province_id)
        if record.is_empty():
            load_warnings.append("Unknown province id in %s: %s" % [iso3, province_id])
            continue
        if str(record.get("country_id", "")) != "cty:" + iso3:
            load_warnings.append("Province %s does not belong to %s" % [province_id, iso3])
            continue
        var entry := _build_province_geometry(province_id, record, feature.get("geometry", {}))
        if entry.is_empty():
            continue
        loaded.append(entry)

    if loaded.is_empty():
        push_error("No usable province geometry loaded for " + iso3)
        return false
    _geometry[iso3] = loaded
    last_load_ms = float(Time.get_ticks_usec() - started) / 1000.0
    return true


func unload_country(iso3: String) -> void:
    _geometry.erase(iso3)


func get_country_provinces(iso3: String) -> Array:
    return _geometry.get(iso3, [])


func get_province_record(province_id: String) -> Dictionary:
    return province_records.get(province_id, {})


func get_provinces_of_country(country_id: String) -> Array:
    var ids: Array = []
    for province_id in province_records:
        if str(province_records[province_id].get("country_id", "")) == country_id:
            ids.append(province_id)
    ids.sort()
    return ids


func get_neighbours(province_id: String) -> Array:
    var record := get_province_record(province_id)
    return record.get("neighbours", [])


func get_display_name(province_id: String) -> String:
    var record := get_province_record(province_id)
    return str(record.get("display_name", province_id))


func get_country_display_name(iso3: String) -> String:
    var country: Dictionary = countries.get(iso3, {})
    return str(country.get("display_name", iso3))


func get_country_id(iso3: String) -> String:
    return "cty:" + iso3


func iso3_for_country_id(country_id: String) -> String:
    return str(country_ids.get(country_id, ""))


func province_count(iso3: String) -> int:
    var country: Dictionary = countries.get(iso3, {})
    return int(country.get("province_count", 0))


func _build_province_geometry(province_id: String, record: Dictionary, geometry: Dictionary) -> Dictionary:
    var raw_polygons: Array = []
    match str(geometry.get("type", "")):
        "Polygon":
            raw_polygons = [geometry.get("coordinates", [])]
        "MultiPolygon":
            raw_polygons = geometry.get("coordinates", [])
        _:
            load_warnings.append("Province %s has unsupported geometry" % province_id)
            return {}

    var polygons: Array[Dictionary] = []
    var min_point := Vector2(INF, INF)
    var max_point := Vector2(-INF, -INF)
    for raw_polygon in raw_polygons:
        if not raw_polygon is Array or raw_polygon.is_empty():
            continue
        var ring := _ring_points(raw_polygon[0])
        if ring.size() < MIN_RING_POINTS:
            continue
        var holes: Array[PackedVector2Array] = []
        for hole_index in range(1, raw_polygon.size()):
            var hole := _ring_points(raw_polygon[hole_index])
            if hole.size() >= MIN_RING_POINTS:
                holes.append(hole)
        polygons.append({"ring": ring, "holes": holes})
        for point in ring:
            min_point.x = minf(min_point.x, point.x)
            min_point.y = minf(min_point.y, point.y)
            max_point.x = maxf(max_point.x, point.x)
            max_point.y = maxf(max_point.y, point.y)

    if polygons.is_empty():
        load_warnings.append("Province %s has no usable polygon" % province_id)
        return {}

    return {
        "id": province_id,
        "country_id": str(record.get("country_id", "")),
        "display_name": str(record.get("display_name", province_id)),
        "polygons": polygons,
        "bounds": Rect2(min_point, max_point - min_point),
    }


func _ring_points(raw_ring) -> PackedVector2Array:
    if not raw_ring is Array:
        return PackedVector2Array()
    var points := PackedVector2Array()
    for coordinate in raw_ring:
        if not coordinate is Array or coordinate.size() < 2:
            continue
        points.append(Vector2(float(coordinate[0]), float(coordinate[1])))
    # GeoJSON rings repeat their first point at the end; drawing and
    # triangulation need the ring without that duplicate.
    if points.size() >= 2 and points[0].is_equal_approx(points[points.size() - 1]):
        points.remove_at(points.size() - 1)
    return points
