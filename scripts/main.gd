extends Node2D

const WORLD_DATA_PATH := "res://data/world_countries.geojson"
const MAP_FILL := Color("#526d78")
const MAP_SELECTED := Color("#c39b58")
const MAP_BORDER := Color("#17252c")
const MAP_BACKGROUND := Color("#101a21")

var countries: Array = []
var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var dragging := false
var press_position := Vector2.ZERO
var selected_country := ""

func _ready() -> void:
    _load_world_data()
    queue_redraw()

func _load_world_data() -> void:
    if not FileAccess.file_exists(WORLD_DATA_PATH):
        push_error("World map data is missing.")
        return
    var file := FileAccess.open(WORLD_DATA_PATH, FileAccess.READ)
    if file == null:
        push_error("Could not open world map data.")
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary and parsed.get("type", "") == "FeatureCollection":
        countries = parsed.get("features", [])
    else:
        push_error("World map GeoJSON has an invalid structure.")

func _map_scale() -> float:
    var size := get_viewport_rect().size
    return minf(size.x / 360.0, size.y / 180.0) * 0.92 * zoom_level

func _world_to_screen(lon: float, lat: float) -> Vector2:
    var scale := _map_scale()
    var center := get_viewport_rect().size * 0.5 + camera_offset
    return center + Vector2(lon * scale, -lat * scale)

func _screen_to_world(point: Vector2) -> Vector2:
    var scale := _map_scale()
    var center := get_viewport_rect().size * 0.5 + camera_offset
    var local := (point - center) / scale
    return Vector2(local.x, -local.y)

func _polygon_points(ring: Array) -> PackedVector2Array:
    var points := PackedVector2Array()
    for coordinate in ring:
        if coordinate is Array and coordinate.size() >= 2:
            points.append(_world_to_screen(float(coordinate[0]), float(coordinate[1])))
    return points

func _draw() -> void:
    var viewport := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, viewport), MAP_BACKGROUND, true)

    for feature in countries:
        var geometry: Dictionary = feature.get("geometry", {})
        var properties: Dictionary = feature.get("properties", {})
        var is_selected := str(properties.get("name", "")) == selected_country
        var fill := MAP_SELECTED if is_selected else MAP_FILL
        var polygons: Array = []
        if geometry.get("type", "") == "Polygon":
            polygons = [geometry.get("coordinates", [])]
        elif geometry.get("type", "") == "MultiPolygon":
            polygons = geometry.get("coordinates", [])

        for polygon in polygons:
            if polygon is Array and not polygon.is_empty():
                var points := _polygon_points(polygon[0])
                if points.size() >= 3:
                    draw_colored_polygon(points, fill)
                    var outline := points.duplicate()
                    outline.append(points[0])
                    draw_polyline(outline, MAP_BORDER, 1.0, true)

    draw_rect(Rect2(Vector2(12, 12), Vector2(viewport.x - 24, 54)), Color("#192832"), true)
    draw_string(ThemeDB.fallback_font, Vector2(28, 46),
        "GRAND STRATEGY MOBILE  •  WORLD MAP PROTOTYPE",
        HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#f0e6d2"))

    var status := "Tap a country to select it"
    if not selected_country.is_empty():
        status = "Selected country: " + selected_country
    draw_rect(Rect2(Vector2(12, viewport.y - 58), Vector2(viewport.x - 24, 44)), Color("#192832"), true)
    draw_string(ThemeDB.fallback_font, Vector2(28, viewport.y - 30),
        status + "   •   Drag to move   •   Wheel to zoom",
        HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e4c27a"))

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            dragging = true
            press_position = event.position
        else:
            if dragging and press_position.distance_to(event.position) < 14.0:
                _select_country_at(event.position)
            dragging = false

    elif event is InputEventScreenDrag and dragging:
        camera_offset += event.relative
        queue_redraw()

    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed:
                dragging = true
                press_position = event.position
            else:
                if dragging and press_position.distance_to(event.position) < 8.0:
                    _select_country_at(event.position)
                dragging = false
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _set_zoom(zoom_level * 1.12)
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _set_zoom(zoom_level / 1.12)

    elif event is InputEventMouseMotion and dragging:
        camera_offset += event.relative
        queue_redraw()

func _select_country_at(screen_position: Vector2) -> void:
    var world := _screen_to_world(screen_position)
    for feature in countries:
        var geometry: Dictionary = feature.get("geometry", {})
        var polygons: Array = []
        if geometry.get("type", "") == "Polygon":
            polygons = [geometry.get("coordinates", [])]
        elif geometry.get("type", "") == "MultiPolygon":
            polygons = geometry.get("coordinates", [])

        for polygon in polygons:
            if polygon is Array and not polygon.is_empty():
                var ring: PackedVector2Array = []
                for coordinate in polygon[0]:
                    ring.append(Vector2(float(coordinate[0]), float(coordinate[1])))
                if ring.size() >= 3 and Geometry2D.is_point_in_polygon(world, ring):
                    selected_country = str(feature.get("properties", {}).get("name", "Unknown"))
                    queue_redraw()
                    return
    selected_country = ""
    queue_redraw()

func _set_zoom(value: float) -> void:
    zoom_level = clampf(value, 0.65, 3.0)
    queue_redraw()
