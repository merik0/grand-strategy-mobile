extends RefCounted
## Province render layer.
##
## Fills are triangulated once per province when the country loads and then drawn
## as cached meshes, so no province polygon is triangulated per frame. Border
## segments are classified once (shared edge = internal border, single edge =
## outer boundary) and only rescaled when the map scale changes.

const PROVINCE_ZOOM_THRESHOLD := 2.0
const PICK_GRID_DEGREES := 5.0
const FILL_BORDER_COLOR := Color("#0e161c")
const OUTLINE_COLOR := Color("#71808a")
const SELECTED_OUTLINE_COLOR := Color("#e0c184")
const COORDINATE_SCALE := 100000.0

var data
var baked: Dictionary = {}
var spatial_index: Dictionary = {}
var warnings: Array[String] = []


func _init(province_data) -> void:
    data = province_data


func ensure_country(iso3: String) -> bool:
    """Load and bake a country once. Returns true when it is ready to draw."""
    if baked.has(iso3):
        return true
    if not data.has_country_data(iso3):
        return false
    if not data.is_country_loaded(iso3) and not data.load_country(iso3):
        return false
    return _bake_country(iso3)


func is_prepared(iso3: String) -> bool:
    return baked.has(iso3)


func prepared_countries() -> Array:
    return baked.keys()


func get_provinces(iso3: String) -> Array:
    if not baked.has(iso3):
        return []
    return baked[iso3]["provinces"]


func province_entry(province_id: String) -> Dictionary:
    for iso3 in baked:
        for entry in baked[iso3]["provinces"]:
            if str(entry["id"]) == province_id:
                return entry
    return {}


func triangle_count(iso3: String) -> int:
    if not baked.has(iso3):
        return 0
    var total := 0
    for entry in baked[iso3]["provinces"]:
        total += int(entry["triangle_count"])
    return total


func _bake_country(iso3: String) -> bool:
    var provinces: Array[Dictionary] = []
    var segment_counts: Dictionary = {}
    var province_polygons: Array = []

    for geometry in data.get_country_provinces(iso3):
        province_polygons.append(geometry)
        for polygon in geometry["polygons"]:
            _count_ring_segments(segment_counts, polygon["ring"])
            for hole in polygon["holes"]:
                _count_ring_segments(segment_counts, hole)

    var internal_segments := PackedVector2Array()
    var outline_segments := PackedVector2Array()
    for geometry in province_polygons:
        var triangles: Array[PackedVector2Array] = []
        for polygon in geometry["polygons"]:
            _append_ring_segments(outline_segments, internal_segments, segment_counts, polygon["ring"])
            for hole in polygon["holes"]:
                _append_ring_segments(outline_segments, internal_segments, segment_counts, hole)
            _triangulate_polygon(polygon["ring"], polygon["holes"], triangles, str(geometry["id"]))

        var mesh := _build_mesh(triangles)
        if mesh == null:
            warnings.append("Province %s has no triangulable fill" % geometry["id"])
        provinces.append({
            "id": geometry["id"],
            "country_id": geometry["country_id"],
            "display_name": geometry["display_name"],
            "mesh": mesh,
            "triangle_count": triangles.size(),
            "bounds": geometry["bounds"],
            "ring": geometry["polygons"][0]["ring"],
            "polygons": geometry["polygons"],
            "sample_point": _sample_point(triangles),
        })

    if provinces.is_empty():
        return false

    var country_bounds: Rect2 = provinces[0]["bounds"]
    for entry in provinces:
        country_bounds = country_bounds.merge(entry["bounds"])

    baked[iso3] = {
        "bounds": country_bounds,
        "provinces": provinces,
        "internal_segments_geo": internal_segments,
        "outline_segments_geo": outline_segments,
        "internal_segments": PackedVector2Array(),
        "outline_segments": PackedVector2Array(),
        "cached_scale": -1.0,
    }
    _index_country(iso3)
    return true


func _count_ring_segments(counts: Dictionary, ring: PackedVector2Array) -> void:
    for index in range(ring.size()):
        var key := _segment_key(ring[index], ring[(index + 1) % ring.size()])
        counts[key] = int(counts.get(key, 0)) + 1


func _append_ring_segments(
        outline: PackedVector2Array,
        internal: PackedVector2Array,
        counts: Dictionary,
        ring: PackedVector2Array
) -> void:
    for index in range(ring.size()):
        var first := ring[index]
        var second := ring[(index + 1) % ring.size()]
        # A segment used by two provinces separates them; a segment used once is
        # the country's outer boundary (coastline, national border or a lake).
        if int(counts.get(_segment_key(first, second), 0)) >= 2:
            internal.append(first)
            internal.append(second)
        else:
            outline.append(first)
            outline.append(second)


func _segment_key(first: Vector2, second: Vector2) -> String:
    var a := Vector2i(roundi(first.x * COORDINATE_SCALE), roundi(first.y * COORDINATE_SCALE))
    var b := Vector2i(roundi(second.x * COORDINATE_SCALE), roundi(second.y * COORDINATE_SCALE))
    if a.x > b.x or (a.x == b.x and a.y > b.y):
        var swap := a
        a = b
        b = swap
    return "%d,%d|%d,%d" % [a.x, a.y, b.x, b.y]


func _triangulate_polygon(
        ring: PackedVector2Array,
        holes: Array,
        triangles: Array[PackedVector2Array],
        province_id: String
) -> void:
    var parts: Array = [ring]
    for hole in holes:
        var hole_points: PackedVector2Array = hole
        var split: Array = []
        for part in parts:
            var clipped := Geometry2D.clip_polygons(part, hole_points)
            if clipped.is_empty():
                split.append(part)
            else:
                split.append_array(clipped)
        parts = split

    for part in parts:
        var points: PackedVector2Array = part
        if points.size() < 3:
            continue
        var indices := Geometry2D.triangulate_polygon(points)
        if indices.is_empty():
            warnings.append("Province %s ring failed triangulation" % province_id)
            continue
        for index in range(0, indices.size(), 3):
            triangles.append(PackedVector2Array([
                points[indices[index]],
                points[indices[index + 1]],
                points[indices[index + 2]],
            ]))


func _build_mesh(triangles: Array[PackedVector2Array]) -> ArrayMesh:
    if triangles.is_empty():
        return null
    var vertices := PackedVector3Array()
    var indices := PackedInt32Array()
    for triangle in triangles:
        var base := vertices.size()
        for point in triangle:
            vertices.append(Vector3(point.x, point.y, 0.0))
        indices.append(base)
        indices.append(base + 1)
        indices.append(base + 2)

    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh


func _sample_point(triangles: Array[PackedVector2Array]) -> Vector2:
    if triangles.is_empty():
        return Vector2.ZERO
    var best := triangles[0]
    var best_area := 0.0
    for triangle in triangles:
        var area := absf((triangle[1] - triangle[0]).cross(triangle[2] - triangle[0]))
        if area > best_area:
            best_area = area
            best = triangle
    return (best[0] + best[1] + best[2]) / 3.0


func _index_country(iso3: String) -> void:
    for entry in baked[iso3]["provinces"]:
        var bounds: Rect2 = entry["bounds"]
        var min_x := clampi(floori((bounds.position.x + 180.0) / PICK_GRID_DEGREES), 0, 71)
        var max_x := clampi(floori((bounds.position.x + bounds.size.x + 180.0) / PICK_GRID_DEGREES), 0, 71)
        var min_y := clampi(floori((bounds.position.y + 90.0) / PICK_GRID_DEGREES), 0, 35)
        var max_y := clampi(floori((bounds.position.y + bounds.size.y + 90.0) / PICK_GRID_DEGREES), 0, 35)
        for cell_x in range(min_x, max_x + 1):
            for cell_y in range(min_y, max_y + 1):
                var key := str(cell_x) + ":" + str(cell_y)
                if not spatial_index.has(key):
                    spatial_index[key] = []
                spatial_index[key].append(entry)


func pick(world_point: Vector2) -> String:
    """Return the province id under a longitude/latitude point, or an empty string."""
    var cell_x := floori((world_point.x + 180.0) / PICK_GRID_DEGREES)
    var cell_y := floori((world_point.y + 90.0) / PICK_GRID_DEGREES)
    var candidates: Array = spatial_index.get(str(cell_x) + ":" + str(cell_y), [])
    for entry in candidates:
        if not _bounds_contain(entry["bounds"], world_point):
            continue
        for polygon in entry["polygons"]:
            if not Geometry2D.is_point_in_polygon(world_point, polygon["ring"]):
                continue
            var inside_hole := false
            for hole in polygon["holes"]:
                if Geometry2D.is_point_in_polygon(world_point, hole):
                    inside_hole = true
                    break
            if not inside_hole:
                return str(entry["id"])
    return ""


func _bounds_contain(bounds: Rect2, point: Vector2) -> bool:
    return (
        point.x >= bounds.position.x
        and point.y >= bounds.position.y
        and point.x <= bounds.end.x
        and point.y <= bounds.end.y
    )


func _ensure_scaled(iso3: String, map_scale: float) -> void:
    var country: Dictionary = baked[iso3]
    if is_equal_approx(float(country["cached_scale"]), map_scale):
        return
    country["cached_scale"] = map_scale
    country["internal_segments"] = _scale_segments(country["internal_segments_geo"], map_scale)
    country["outline_segments"] = _scale_segments(country["outline_segments_geo"], map_scale)


func _scale_segments(source: PackedVector2Array, map_scale: float) -> PackedVector2Array:
    var scaled := PackedVector2Array()
    scaled.resize(source.size())
    for index in range(source.size()):
        scaled[index] = Vector2(source[index].x * map_scale, -source[index].y * map_scale)
    return scaled


func border_segment_counts(iso3: String) -> Dictionary:
    if not baked.has(iso3):
        return {"internal": 0, "outline": 0}
    return {
        "internal": int(baked[iso3]["internal_segments_geo"].size()) / 2,
        "outline": int(baked[iso3]["outline_segments_geo"].size()) / 2,
    }


func _projected_bounds(bounds: Rect2, map_scale: float, map_center: Vector2) -> Rect2:
    return Rect2(
        Vector2(bounds.position.x * map_scale, -(bounds.position.y + bounds.size.y) * map_scale) + map_center,
        Vector2(bounds.size.x * map_scale, bounds.size.y * map_scale)
    )


func visible_entries(iso3: String, map_scale: float, map_center: Vector2, viewport_rect: Rect2) -> Array:
    """Provinces of one country whose projected bounds touch the viewport."""
    var visible: Array = []
    if not baked.has(iso3):
        return visible
    if not _projected_bounds(baked[iso3]["bounds"], map_scale, map_center).intersects(viewport_rect):
        return visible
    for entry in baked[iso3]["provinces"]:
        if _projected_bounds(entry["bounds"], map_scale, map_center).intersects(viewport_rect):
            visible.append(entry)
    return visible


func draw_country(
        canvas: CanvasItem,
        iso3: String,
        map_scale: float,
        map_center: Vector2,
        viewport_rect: Rect2,
        color_of: Callable,
        border_width: float
) -> int:
    """Draw one prepared country. Returns the number of provinces drawn."""
    if not baked.has(iso3):
        return 0
    var country: Dictionary = baked[iso3]
    if not _projected_bounds(country["bounds"], map_scale, map_center).intersects(viewport_rect):
        return 0
    _ensure_scaled(iso3, map_scale)
    var mesh_transform := Transform2D(Vector2(map_scale, 0.0), Vector2(0.0, -map_scale), Vector2.ZERO)
    var visible := visible_entries(iso3, map_scale, map_center, viewport_rect)

    for entry in visible:
        var mesh: ArrayMesh = entry["mesh"]
        if mesh != null:
            var fill: Color = color_of.call(str(entry["id"]))
            canvas.draw_mesh(mesh, null, mesh_transform, fill)

    var internal: PackedVector2Array = country["internal_segments"]
    if not internal.is_empty():
        canvas.draw_multiline(internal, FILL_BORDER_COLOR, maxf(1.0, border_width * 0.6), true)
    var outline: PackedVector2Array = country["outline_segments"]
    if not outline.is_empty():
        canvas.draw_multiline(outline, OUTLINE_COLOR, maxf(1.0, border_width), true)
    return visible.size()


func draw_selection(canvas: CanvasItem, province_id: String, map_scale: float) -> bool:
    """Outline the selected province. Coordinates stay map-local; the canvas is
    already translated to the map centre by the caller."""
    var entry := province_entry(province_id)
    if entry.is_empty():
        return false
    var segments := PackedVector2Array()
    for polygon in entry["polygons"]:
        var ring: PackedVector2Array = polygon["ring"]
        for index in range(ring.size()):
            var first := ring[index]
            var second := ring[(index + 1) % ring.size()]
            segments.append(Vector2(first.x * map_scale, -first.y * map_scale))
            segments.append(Vector2(second.x * map_scale, -second.y * map_scale))
    if segments.is_empty():
        return false
    canvas.draw_multiline(segments, SELECTED_OUTLINE_COLOR, 2.5, true)
    return true


func draw_visible(
        canvas: CanvasItem,
        map_scale: float,
        map_center: Vector2,
        viewport_rect: Rect2,
        selected_province_id: String,
        color_of: Callable,
        border_width: float
) -> int:
    var drawn := 0
    for iso3 in baked:
        drawn += draw_country(canvas, iso3, map_scale, map_center, viewport_rect, color_of, border_width)
    if not selected_province_id.is_empty():
        draw_selection(canvas, selected_province_id, map_scale)
    return drawn
