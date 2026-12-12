extends Node2D

const WORLD_DATA_PATH := "res://data/world_countries.geojson"
const UI_THEME = preload("res://scripts/ui_theme.gd")
const UI_LAYOUT = preload("res://scripts/ui_layout.gd")
const MAP_FILL: Color = UI_THEME.MAP_FILL
const MAP_SELECTED: Color = UI_THEME.MAP_SELECTED
const MAP_BORDER: Color = UI_THEME.MAP_BORDER
const MAP_BACKGROUND: Color = UI_THEME.MAP_BACKGROUND
const PANEL: Color = UI_THEME.PANEL
const PANEL_EDGE: Color = UI_THEME.PANEL_EDGE
const CONTROL_PANEL: Color = UI_THEME.CONTROL_PANEL
const TEXT_MAIN: Color = UI_THEME.TEXT_MAIN
const TEXT_SECONDARY: Color = UI_THEME.TEXT_SECONDARY
const TEXT_ACCENT: Color = UI_THEME.TEXT_ACCENT

var countries: Array = []
var country_shapes: Array[Dictionary] = []
var country_spatial_index: Dictionary = {}
const PICK_GRID_DEGREES := 15.0
var camera_offset := Vector2.ZERO
var zoom_level := 0.95
var selected_country := ""
var selected_country_iso3 := ""
var selected_country_continent := ""
var active_touches: Dictionary = {}
var touch_start_positions: Dictionary = {}
var previous_pinch_distance := 0.0
var touch_moved := false
var multi_touch_gesture := false
var mouse_dragging := false
var mouse_press_position := Vector2.ZERO
var panel_style: StyleBoxFlat
var control_style: StyleBoxFlat

func _ready() -> void:
    _create_ui_styles()
    _load_world_data()
    queue_redraw()

func _create_ui_styles() -> void:
    panel_style = UI_THEME.make_panel_style()
    control_style = UI_THEME.make_control_style()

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
        _build_country_shapes()
    else:
        push_error("World map GeoJSON has an invalid structure.")

func _build_country_shapes() -> void:
    country_shapes.clear()
    for feature in countries:
        if not feature is Dictionary:
            continue
        var geometry: Dictionary = feature.get("geometry", {})
        var properties: Dictionary = feature.get("properties", {})
        var country_name := str(properties.get("name", "Unknown"))
        var polygons: Array = []
        match geometry.get("type", ""):
            "Polygon":
                polygons = [geometry.get("coordinates", [])]
            "MultiPolygon":
                polygons = geometry.get("coordinates", [])

        for polygon in polygons:
            if not polygon is Array or polygon.is_empty():
                continue
            var ring := _build_geo_ring(polygon[0])
            if ring.size() < 3:
                continue

            var ring_outline := ring.duplicate()
            ring_outline.append(ring[0])
            var holes: Array[PackedVector2Array] = []
            var hole_outlines: Array[PackedVector2Array] = []
            for ring_index in range(1, polygon.size()):
                var hole := _build_geo_ring(polygon[ring_index])
                if hole.size() >= 3:
                    holes.append(hole)
                    var hole_outline := hole.duplicate()
                    hole_outline.append(hole[0])
                    hole_outlines.append(hole_outline)

            var min_lon := INF
            var min_lat := INF
            var max_lon := -INF
            var max_lat := -INF
            for point in ring:
                min_lon = minf(min_lon, point.x)
                min_lat = minf(min_lat, point.y)
                max_lon = maxf(max_lon, point.x)
                max_lat = maxf(max_lat, point.y)

            country_shapes.append({
                "name": country_name,
                "iso3": str(properties.get("iso3", "")),
                "continent": str(properties.get("continent", "")),
                "ring": ring,
                "ring_outline": ring_outline,
                "holes": holes,
                "hole_outlines": hole_outlines,
                "bounds": Rect2(
                    Vector2(min_lon, min_lat),
                    Vector2(max_lon - min_lon, max_lat - min_lat)
                )
            })
    _build_country_spatial_index()

func _spatial_cell_key(x: int, y: int) -> String:
    return str(x) + ":" + str(y)

func _build_country_spatial_index() -> void:
    country_spatial_index.clear()
    for shape_index in range(country_shapes.size()):
        var bounds: Rect2 = country_shapes[shape_index]["bounds"]
        # Clamp grid coordinates to the valid longitude/latitude domain.
        # Inclusive maximum bounds intentionally register a shape on both sides
        # of a cell edge, so taps exactly on that edge retain their candidates.
        var min_x := clampi(floori((bounds.position.x + 180.0) / PICK_GRID_DEGREES), 0, 24)
        var max_x := clampi(floori((bounds.position.x + bounds.size.x + 180.0) / PICK_GRID_DEGREES), 0, 24)
        var min_y := clampi(floori((bounds.position.y + 90.0) / PICK_GRID_DEGREES), 0, 12)
        var max_y := clampi(floori((bounds.position.y + bounds.size.y + 90.0) / PICK_GRID_DEGREES), 0, 12)
        for cell_x in range(min_x, max_x + 1):
            for cell_y in range(min_y, max_y + 1):
                var key := _spatial_cell_key(cell_x, cell_y)
                if not country_spatial_index.has(key):
                    country_spatial_index[key] = []
                country_spatial_index[key].append(shape_index)

func _build_geo_ring(coordinates: Array) -> PackedVector2Array:
    var ring := PackedVector2Array()
    for coordinate in coordinates:
        if not coordinate is Array or coordinate.size() < 2:
            continue
        ring.append(Vector2(float(coordinate[0]), float(coordinate[1])))
    return ring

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

    var viewport_bounds := Rect2(Vector2.ZERO, viewport)
    var scale := _map_scale()
    for shape in country_shapes:
        var bounds: Rect2 = shape["bounds"]
        var screen_top_left := _world_to_screen(bounds.position.x, bounds.position.y + bounds.size.y)
        var screen_bounds := Rect2(screen_top_left, Vector2(bounds.size.x * scale, bounds.size.y * scale))
        if not screen_bounds.intersects(viewport_bounds):
            continue

        var country_name := str(shape["name"])
        var country_iso3 := str(shape["iso3"])
        var ring: PackedVector2Array = shape["ring"]
        var points := PackedVector2Array()
        for coordinate in ring:
            points.append(_world_to_screen(coordinate.x, coordinate.y))
        if points.size() >= 3:
            var is_selected := false
            if not selected_country_iso3.is_empty() and not country_iso3.is_empty():
                is_selected = country_iso3 == selected_country_iso3
            else:
                is_selected = country_name == selected_country
            var fill := MAP_SELECTED if is_selected else MAP_FILL
            draw_colored_polygon(points, fill)

            # GeoJSON interior rings are water cutouts. Draw the cutout first;
            # any country feature contained inside it is drawn later in dataset order.
            var holes: Array = shape.get("holes", [])
            var hole_outlines: Array = shape.get("hole_outlines", [])
            for hole_index in range(holes.size()):
                var hole: PackedVector2Array = holes[hole_index]
                var hole_points := PackedVector2Array()
                for coordinate in hole:
                    hole_points.append(_world_to_screen(coordinate.x, coordinate.y))
                if hole_points.size() >= 3:
                    draw_colored_polygon(hole_points, MAP_BACKGROUND)
                    var hole_outline_points: PackedVector2Array = []
                    var source_hole_outline: PackedVector2Array = hole_outlines[hole_index]
                    for coordinate in source_hole_outline:
                        hole_outline_points.append(_world_to_screen(coordinate.x, coordinate.y))
                    draw_polyline(hole_outline_points, MAP_BORDER, maxf(1.0, 1.2 * _ui_scale()), true)

            var source_outline: PackedVector2Array = shape["ring_outline"]
            var outline_points := PackedVector2Array()
            for coordinate in source_outline:
                outline_points.append(_world_to_screen(coordinate.x, coordinate.y))
            draw_polyline(outline_points, MAP_BORDER, maxf(1.0, 1.2 * _ui_scale()), true)

    _draw_mobile_hud(viewport)

func _ui_scale() -> float:
    var size := get_viewport_rect().size
    var scale_x := size.x / 1280.0
    var scale_y := size.y / 720.0
    return clampf(minf(scale_x, scale_y), 0.85, 1.15)

func _zoom_button_size() -> float:
    return 58.0 * _ui_scale()

func _safe_area_insets(viewport: Vector2) -> Dictionary:
    var screen_size := DisplayServer.screen_get_size(DisplayServer.SCREEN_OF_MAIN_WINDOW)
    if screen_size.x <= 0 or screen_size.y <= 0:
        return {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}

    var safe_rect := DisplayServer.get_display_safe_area(DisplayServer.SCREEN_OF_MAIN_WINDOW)
    if safe_rect.size.x <= 0 or safe_rect.size.y <= 0:
        return {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}

    var scale_x := viewport.x / float(screen_size.x)
    var scale_y := viewport.y / float(screen_size.y)
    return {
        "left": float(safe_rect.position.x) * scale_x,
        "top": float(safe_rect.position.y) * scale_y,
        "right": float(screen_size.x - safe_rect.position.x - safe_rect.size.x) * scale_x,
        "bottom": float(screen_size.y - safe_rect.position.y - safe_rect.size.y) * scale_y
    }

func _hud_layout(viewport: Vector2) -> Dictionary:
    return UI_LAYOUT.calculate(viewport, _safe_area_insets(viewport), _ui_scale(), _zoom_button_size())

func _draw_mobile_hud(viewport: Vector2) -> void:
    var layout := _hud_layout(viewport)
    var s: float = layout["scale"]
    var left_margin: float = layout["left_margin"]
    var right_margin: float = layout["right_margin"]
    var top_margin: float = layout["top_margin"]
    var top_height: float = layout["top_height"]
    var bottom_y: float = layout["bottom_y"]
    var usable_width := viewport.x - left_margin - right_margin

    # Compact title strip: keep the map as the dominant surface.
    var header_rect := Rect2(left_margin, top_margin, usable_width, top_height)
    draw_style_box(panel_style, header_rect)
    var compact_header := usable_width < 900.0 * s
    var header_text_width := usable_width - 24.0 * s
    var header_font_size := int((18.0 if compact_header else 20.0) * s)
    draw_rect(Rect2(left_margin, top_margin + 13.0 * s, 3.0 * s, 34.0 * s), TEXT_ACCENT, true)
    draw_string(ThemeDB.fallback_font, Vector2(left_margin + 13.0 * s, top_margin + 36.0 * s),
        "GRAND STRATEGY", HORIZONTAL_ALIGNMENT_LEFT,
        header_text_width if compact_header else header_text_width * 0.55,
        header_font_size, TEXT_MAIN)
    if not compact_header:
        draw_string(ThemeDB.fallback_font, Vector2(viewport.x - right_margin - 190.0 * s, top_margin + 34.0 * s),
            "DÜNYA HARİTASI", HORIZONTAL_ALIGNMENT_RIGHT, 190.0 * s, int(15.0 * s), TEXT_ACCENT)

    # Country information: label, divider, country name, then existing metadata.
    var info_panel := Rect2(left_margin, bottom_y, usable_width, float(layout["bottom_height"]))
    draw_style_box(panel_style, info_panel)
    draw_rect(Rect2(info_panel.position, Vector2(3.0 * s, info_panel.size.y)), TEXT_ACCENT, true)

    var content_left := info_panel.position.x + 14.0 * s
    var content_width := maxf(100.0 * s, info_panel.size.x - 28.0 * s)
    draw_string(ThemeDB.fallback_font, Vector2(content_left, bottom_y + 22.0 * s),
        "ÜLKE BİLGİSİ", HORIZONTAL_ALIGNMENT_LEFT, content_width, int(10.0 * s), TEXT_ACCENT)
    draw_line(Vector2(content_left, bottom_y + 32.0 * s),
        Vector2(info_panel.end.x - 14.0 * s, bottom_y + 32.0 * s), PANEL_EDGE, maxf(1.0, s))

    var country_label := "Haritadan bir ülke seç"
    var iso_label := ""
    var continent_label := ""
    if not selected_country.is_empty():
        country_label = selected_country
        iso_label = "ISO3: " + selected_country_iso3
        if not selected_country_continent.is_empty():
            continent_label = "Kıta: " + selected_country_continent

    var country_layout: Dictionary = UI_LAYOUT.country_info_layout(content_width, s)
    var country_text_width: float = country_layout["name_width"]
    if country_layout["wide"]:
        var meta_x := content_left + float(country_layout["metadata_x"])
        var meta_width: float = country_layout["metadata_width"]
        var divider_x := content_left + float(country_layout["divider_x"])
        draw_line(Vector2(divider_x, bottom_y + 43.0 * s),
            Vector2(divider_x, bottom_y + 91.0 * s), PANEL_EDGE, maxf(1.0, s))
        if not iso_label.is_empty():
            var iso_font_size := UI_LAYOUT.fit_text_font_size(
                ThemeDB.fallback_font, iso_label, meta_width, int(12.0 * s), int(9.0 * s))
            draw_string(ThemeDB.fallback_font, Vector2(meta_x, bottom_y + 62.0 * s),
                iso_label, HORIZONTAL_ALIGNMENT_LEFT, meta_width, iso_font_size, TEXT_SECONDARY)
        if not continent_label.is_empty():
            var continent_font_size := UI_LAYOUT.fit_text_font_size(
                ThemeDB.fallback_font, continent_label, meta_width, int(12.0 * s), int(9.0 * s))
            draw_string(ThemeDB.fallback_font, Vector2(meta_x, bottom_y + 84.0 * s),
                continent_label, HORIZONTAL_ALIGNMENT_LEFT, meta_width, continent_font_size, TEXT_SECONDARY)
        if selected_country.is_empty():
            draw_string(ThemeDB.fallback_font, Vector2(meta_x, bottom_y + 62.0 * s),
                "Seçmek için haritaya dokun", HORIZONTAL_ALIGNMENT_LEFT,
                meta_width, int(11.0 * s), TEXT_SECONDARY)
    else:
        var compact_detail := iso_label
        if not continent_label.is_empty():
            if not compact_detail.is_empty():
                compact_detail += "   •   "
            compact_detail += continent_label
        if compact_detail.is_empty():
            compact_detail = "Seçmek için haritaya dokun"
        var detail_font_size := UI_LAYOUT.fit_text_font_size(
            ThemeDB.fallback_font, compact_detail, content_width, int(12.0 * s), int(9.0 * s))
        draw_string(ThemeDB.fallback_font, Vector2(content_left, bottom_y + 88.0 * s),
            compact_detail, HORIZONTAL_ALIGNMENT_LEFT, content_width, detail_font_size, TEXT_SECONDARY)

    var country_font_size := UI_LAYOUT.fit_text_font_size(
        ThemeDB.fallback_font, country_label, country_text_width, int(22.0 * s), int(14.0 * s))
    draw_string(ThemeDB.fallback_font, Vector2(content_left, bottom_y + 63.0 * s),
        country_label, HORIZONTAL_ALIGNMENT_LEFT, country_text_width, country_font_size, TEXT_MAIN)
    var zoom_in_rect: Rect2 = layout["zoom_in_rect"]
    var zoom_out_rect: Rect2 = layout["zoom_out_rect"]
    draw_style_box(control_style, zoom_in_rect)
    draw_string(ThemeDB.fallback_font, zoom_in_rect.position + Vector2(14.0 * s, 31.0 * s),
        "+", HORIZONTAL_ALIGNMENT_LEFT, -1, int(27.0 * s), TEXT_MAIN)
    draw_style_box(control_style, zoom_out_rect)
    draw_string(ThemeDB.fallback_font, zoom_out_rect.position + Vector2(16.0 * s, 31.0 * s),
        "−", HORIZONTAL_ALIGNMENT_LEFT, -1, int(27.0 * s), TEXT_MAIN)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch_index: int = event.index
        if event.pressed:
            active_touches[touch_index] = event.position
            touch_start_positions[touch_index] = event.position
            if active_touches.size() >= 2:
                multi_touch_gesture = true
                previous_pinch_distance = _current_pinch_distance()
            elif active_touches.size() == 1:
                touch_moved = false
        else:
            var was_single_tap := active_touches.size() == 1 and not touch_moved and not multi_touch_gesture
            if was_single_tap and _is_map_area(event.position):
                if _is_zoom_in_button(event.position):
                    _set_zoom(zoom_level * 1.2)
                elif _is_zoom_out_button(event.position):
                    _set_zoom(zoom_level / 1.2)
                else:
                    _select_country_at(event.position)
            active_touches.erase(touch_index)
            touch_start_positions.erase(touch_index)
            previous_pinch_distance = _current_pinch_distance() if active_touches.size() >= 2 else 0.0
            if active_touches.is_empty():
                touch_moved = false
                multi_touch_gesture = false
                previous_pinch_distance = 0.0

    elif event is InputEventScreenDrag:
        var drag_index: int = event.index
        if active_touches.has(drag_index):
            active_touches[drag_index] = event.position
            if active_touches.size() >= 2:
                var new_distance := _current_pinch_distance()
                if previous_pinch_distance > 0.0 and new_distance > 0.0:
                    _set_zoom(zoom_level * new_distance / previous_pinch_distance)
                previous_pinch_distance = new_distance
                touch_moved = true
            elif not multi_touch_gesture:
                # Once a gesture has involved multiple fingers, do not turn
                # the remaining finger into a one-finger pan after pinch release.
                camera_offset += event.relative
                touch_moved = true
                queue_redraw()

    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed:
                mouse_dragging = true
                mouse_press_position = event.position
            else:
                if mouse_dragging and mouse_press_position.distance_to(event.position) < 8.0:
                    if _is_zoom_in_button(event.position):
                        _set_zoom(zoom_level * 1.2)
                    elif _is_zoom_out_button(event.position):
                        _set_zoom(zoom_level / 1.2)
                    elif _is_map_area(event.position):
                        _select_country_at(event.position)
                mouse_dragging = false
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _set_zoom(zoom_level * 1.12)
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _set_zoom(zoom_level / 1.12)

    elif event is InputEventMouseMotion and mouse_dragging:
        camera_offset += event.relative
        queue_redraw()

func _current_pinch_distance() -> float:
    if active_touches.size() < 2:
        return 0.0
    var keys := active_touches.keys()
    return Vector2(active_touches[keys[0]]).distance_to(Vector2(active_touches[keys[1]]))

func _is_map_area(point: Vector2) -> bool:
    var size := get_viewport_rect().size
    var layout := _hud_layout(size)
    var map_rect: Rect2 = UI_LAYOUT.map_interaction_rect(size, layout)
    return map_rect.has_point(point)

func _is_zoom_in_button(point: Vector2) -> bool:
    var layout := _hud_layout(get_viewport_rect().size)
    var button_rect: Rect2 = layout["zoom_in_rect"]
    return button_rect.has_point(point)

func _is_zoom_out_button(point: Vector2) -> bool:
    var layout := _hud_layout(get_viewport_rect().size)
    var button_rect: Rect2 = layout["zoom_out_rect"]
    return button_rect.has_point(point)

func _bounds_contains_inclusive(bounds: Rect2, point: Vector2) -> bool:
    # Rect2.has_point() excludes its right and bottom edges. GeoJSON bounds
    # are built from inclusive min/max vertices, so include all four edges.
    return (
        point.x >= bounds.position.x
        and point.y >= bounds.position.y
        and point.x <= bounds.end.x
        and point.y <= bounds.end.y
    )

func _select_country_at(screen_position: Vector2) -> void:
    var world := _screen_to_world(screen_position)
    var cell_x := floori((world.x + 180.0) / PICK_GRID_DEGREES)
    var cell_y := floori((world.y + 90.0) / PICK_GRID_DEGREES)
    var candidates: Array = country_spatial_index.get(_spatial_cell_key(cell_x, cell_y), [])
    # Keep selection reliable if a tap lands outside the indexed world grid
    # (for example after panning beyond the map bounds).
    if candidates.is_empty():
        candidates = range(country_shapes.size())
    for shape_index in candidates:
        var shape: Dictionary = country_shapes[shape_index]
        var bounds: Rect2 = shape["bounds"]
        if not _bounds_contains_inclusive(bounds, world):
            continue
        var ring: PackedVector2Array = shape["ring"]
        if ring.size() < 3 or not Geometry2D.is_point_in_polygon(world, ring):
            continue

        var inside_hole := false
        var holes: Array = shape.get("holes", [])
        for hole in holes:
            if Geometry2D.is_point_in_polygon(world, hole):
                inside_hole = true
                break
        if inside_hole:
            continue

        selected_country = str(shape["name"])
        selected_country_iso3 = str(shape["iso3"])
        selected_country_continent = str(shape["continent"])
        queue_redraw()
        return
    selected_country = ""
    selected_country_iso3 = ""
    selected_country_continent = ""
    queue_redraw()

func _set_zoom(value: float) -> void:
    zoom_level = clampf(value, 0.65, 4.0)
    queue_redraw()
