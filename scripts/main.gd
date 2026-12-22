extends Node2D

const WORLD_DATA_PATH := "res://data/world_countries.geojson"
const UI_THEME = preload("res://scripts/ui_theme.gd")
const UI_LAYOUT = preload("res://scripts/ui_layout.gd")
const COUNTRY_INFO_PANEL = preload("res://scripts/country_info_panel.gd")
const MOBILE_HUD_CONTROLS = preload("res://scripts/mobile_hud_controls.gd")
const PROVINCE_DATA = preload("res://scripts/province_data.gd")
const PROVINCE_LAYER = preload("res://scripts/province_layer.gd")
const GAME_STATE = preload("res://scripts/game_state.gd")
const PROVINCE_ZOOM_THRESHOLD := 2.0
const MIN_ZOOM := 0.65
## Country map limit: unchanged from the phone-tested builds.
const MAX_ZOOM := 4.0
## The province layer is allowed to go deeper so province borders can be read.
const PROVINCE_MAX_ZOOM := 8.0
const STATUS_MESSAGE_MS := 3000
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
const TAP_MOVE_THRESHOLD := 12.0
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
var country_info_panel: PanelContainer
var mobile_hud_controls: Control
var performance_overlay: Label
# Diagnostics are debug-only, but frame processing is not: _process must keep
# running in every build so future time progression and AI ticks are not
# silently disabled in release exports.
var diagnostics_enabled := OS.is_debug_build()
var performance_update_elapsed := 0.0
const PERFORMANCE_UPDATE_INTERVAL := 0.5
var province_data
var province_layer
var game_state
var selected_province_id := ""
var province_ids_valid: Dictionary = {}
var country_ids_valid: Dictionary = {}
var status_message := ""
var status_expires_ms := 0
var far_zoom_border_segments := PackedVector2Array()
var border_variant_scale := -1.0
var border_variant_prepared := -1
var draw_geometry_cache: Array[Dictionary] = []
var draw_border_segments := PackedVector2Array()
var cached_draw_scale := -1.0
var cached_draw_viewport := Vector2.ZERO

func _ready() -> void:
    _create_ui_styles()
    _create_country_info_panel()
    _create_mobile_hud_controls()
    _create_performance_overlay()
    _load_world_data()
    _load_province_data()
    get_viewport().size_changed.connect(queue_redraw)
    queue_redraw()

func _create_ui_styles() -> void:
    panel_style = UI_THEME.make_panel_style()
    control_style = UI_THEME.make_control_style()

func _create_country_info_panel() -> void:
    var overlay := CanvasLayer.new()
    overlay.layer = 1
    add_child(overlay)
    country_info_panel = COUNTRY_INFO_PANEL.new()
    overlay.add_child(country_info_panel)

func _create_mobile_hud_controls() -> void:
    var overlay := CanvasLayer.new()
    overlay.layer = 2
    add_child(overlay)
    mobile_hud_controls = MOBILE_HUD_CONTROLS.new()
    overlay.add_child(mobile_hud_controls)


func _create_performance_overlay() -> void:
    # Release builds skip the overlay but keep _process enabled for gameplay.
    if not diagnostics_enabled:
        return

    var overlay := CanvasLayer.new()
    overlay.name = "PerformanceOverlayLayer"
    overlay.layer = 10
    add_child(overlay)

    var panel := PanelContainer.new()
    panel.name = "PerformanceOverlayPanel"
    panel.position = Vector2(12.0, 66.0)
    panel.size = Vector2(250.0, 86.0)
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_theme_stylebox_override("panel", UI_THEME.make_control_style())
    overlay.add_child(panel)

    var margin := MarginContainer.new()
    margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
    margin.add_theme_constant_override("margin_left", 9)
    margin.add_theme_constant_override("margin_right", 9)
    margin.add_theme_constant_override("margin_top", 5)
    margin.add_theme_constant_override("margin_bottom", 5)
    panel.add_child(margin)

    performance_overlay = Label.new()
    performance_overlay.name = "PerformanceOverlay"
    performance_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    performance_overlay.add_theme_color_override("font_color", TEXT_MAIN)
    performance_overlay.add_theme_font_size_override("font_size", 12)
    margin.add_child(performance_overlay)
    _update_performance_overlay()


func _process(delta: float) -> void:
    if not is_instance_valid(performance_overlay):
        return

    performance_update_elapsed += delta
    if performance_update_elapsed < PERFORMANCE_UPDATE_INTERVAL:
        return

    performance_update_elapsed = 0.0
    _update_performance_overlay()


func _update_performance_overlay() -> void:
    if not is_instance_valid(performance_overlay):
        return

    var godot_memory_mb := float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0
    var object_count := int(Performance.get_monitor(Performance.OBJECT_COUNT))
    var prepared: int = 0 if province_layer == null else province_layer.prepared_countries().size()
    performance_overlay.text = (
        "FPS: %d\nGodot bellek: %.1f MB\nNesneler: %d\nÜlkeler: %d | Zoom: %.2f / %.1f\nİl ülkesi: %d | İl: %d"
        % [
            Engine.get_frames_per_second(),
            godot_memory_mb,
            object_count,
            countries.size(),
            zoom_level,
            _zoom_ceiling(zoom_level),
            prepared,
            0 if province_data == null else province_data.province_records.size(),
        ]
    )


func _load_province_data() -> void:
    province_data = PROVINCE_DATA.new()
    if not province_data.load_index():
        province_data = null
        return
    province_layer = PROVINCE_LAYER.new(province_data)
    game_state = GAME_STATE.new()
    for province_id in province_data.province_records:
        var record: Dictionary = province_data.province_records[province_id]
        province_ids_valid[str(province_id)] = str(record.get("country_id", ""))
    for iso3 in province_data.countries:
        country_ids_valid[province_data.get_country_id(iso3)] = str(iso3)
    game_state.reset(province_data.province_records)


func _province_zoom_active() -> bool:
    return province_layer != null and zoom_level >= PROVINCE_ZOOM_THRESHOLD


func _prepare_visible_provinces(viewport: Vector2, map_scale: float) -> void:
    """Load and bake province data for countries that are on screen."""
    if not _province_zoom_active():
        return
    var map_center := viewport * 0.5 + camera_offset
    var visible_rect := Rect2(Vector2.ZERO, viewport).grow(120.0)
    for shape in draw_geometry_cache:
        var iso3 := str(shape["iso3"])
        if not province_data.has_country_data(iso3):
            continue
        var local_bounds: Rect2 = shape["bounds"]
        var screen_bounds := Rect2(local_bounds.position + map_center, local_bounds.size)
        if screen_bounds.intersects(visible_rect):
            province_layer.ensure_country(iso3)


func _province_color(province_id: String) -> Color:
    if game_state == null:
        return UI_THEME.PROVINCE_UNOWNED
    return UI_THEME.province_fill(game_state.get_province_owner(province_id))


func _province_panel_data(province_id: String) -> Dictionary:
    var record: Dictionary = province_data.get_province_record(province_id)
    if record.is_empty():
        return {}
    var country_id := str(record.get("country_id", ""))
    var owner_id: String = game_state.get_province_owner(province_id)
    var aliases: Dictionary = record.get("aliases", {})
    var code := str(aliases.get("iso_3166_2", ""))
    if code.is_empty():
        code = province_id
    return {
        "display_name": str(record.get("display_name", province_id)),
        "country_name": province_data.get_country_display_name(province_data.iso3_for_country_id(country_id)),
        "owner_name": province_data.get_country_display_name(province_data.iso3_for_country_id(owner_id)),
        "code": code,
    }


func _set_status(message: String) -> void:
    status_message = message
    status_expires_ms = Time.get_ticks_msec() + STATUS_MESSAGE_MS


func _current_status() -> String:
    if status_message.is_empty():
        return ""
    if Time.get_ticks_msec() > status_expires_ms:
        status_message = ""
        return ""
    return status_message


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
    var map_scale := _map_scale()
    var center := get_viewport_rect().size * 0.5 + camera_offset
    return center + Vector2(lon * map_scale, -lat * map_scale)

func _screen_to_world(point: Vector2) -> Vector2:
    var map_scale := _map_scale()
    var center := get_viewport_rect().size * 0.5 + camera_offset
    var local := (point - center) / map_scale
    return Vector2(local.x, -local.y)

func _polygon_points(ring: Array) -> PackedVector2Array:
    var points := PackedVector2Array()
    for coordinate in ring:
        if coordinate is Array and coordinate.size() >= 2:
            points.append(_world_to_screen(float(coordinate[0]), float(coordinate[1])))
    return points

func _world_to_screen_cached(lon: float, lat: float, center: Vector2, scale: float) -> Vector2:
    return center + Vector2(lon * scale, -lat * scale)


func _rebuild_draw_geometry_cache(map_scale: float, viewport: Vector2) -> void:
    draw_geometry_cache.clear()
    draw_border_segments.clear()
    cached_draw_scale = map_scale
    cached_draw_viewport = viewport

    for shape in country_shapes:
        var source_ring: PackedVector2Array = shape["ring"]
        var cached_ring := PackedVector2Array()
        for coordinate in source_ring:
            cached_ring.append(Vector2(coordinate.x * map_scale, -coordinate.y * map_scale))

        var cached_holes: Array = []
        for source_hole in shape.get("holes", []):
            var cached_hole := PackedVector2Array()
            for coordinate in source_hole:
                cached_hole.append(Vector2(coordinate.x * map_scale, -coordinate.y * map_scale))
            cached_holes.append(cached_hole)

        var cached_hole_outlines: Array = []
        var cached_border_segments := PackedVector2Array()
        for source_hole_outline in shape.get("hole_outlines", []):
            var cached_hole_outline := PackedVector2Array()
            for coordinate in source_hole_outline:
                cached_hole_outline.append(Vector2(coordinate.x * map_scale, -coordinate.y * map_scale))
            cached_hole_outlines.append(cached_hole_outline)
            _append_outline_segments(cached_border_segments, cached_hole_outline)

        var cached_outline := PackedVector2Array()
        for coordinate in shape["ring_outline"]:
            cached_outline.append(Vector2(coordinate.x * map_scale, -coordinate.y * map_scale))
        _append_outline_segments(cached_border_segments, cached_outline)
        draw_border_segments.append_array(cached_border_segments)

        var bounds: Rect2 = shape["bounds"]
        var projected_bounds := Rect2(
            Vector2(bounds.position.x * map_scale, -(bounds.position.y + bounds.size.y) * map_scale),
            Vector2(bounds.size.x * map_scale, bounds.size.y * map_scale)
        )
        draw_geometry_cache.append({
            "name": shape["name"],
            "iso3": shape["iso3"],
            "ring": cached_ring,
            "holes": cached_holes,
            "hole_outlines": cached_hole_outlines,
            "bounds": projected_bounds,
            "border_segments": cached_border_segments
        })


func _ensure_border_variants(map_scale: float) -> void:
    var prepared: int = 0 if province_layer == null else province_layer.prepared_countries().size()
    if is_equal_approx(border_variant_scale, map_scale) and border_variant_prepared == prepared:
        return
    border_variant_scale = map_scale
    border_variant_prepared = prepared
    far_zoom_border_segments = PackedVector2Array()
    for cached_shape in draw_geometry_cache:
        var iso3 := str(cached_shape["iso3"])
        # Countries drawn by the province layer must not also draw the coarse
        # 1:110m outline, or the two coastlines would disagree on screen.
        if province_layer != null and province_layer.is_prepared(iso3):
            continue
        far_zoom_border_segments.append_array(cached_shape["border_segments"])


func _draw() -> void:
    var viewport := get_viewport_rect().size
    # A rotation or a zoom-out can leave the stored offset outside the world.
    _clamp_camera_to_world()
    draw_rect(Rect2(Vector2.ZERO, viewport), MAP_BACKGROUND, true)

    var map_scale := _map_scale()
    if not is_equal_approx(cached_draw_scale, map_scale) or cached_draw_viewport != viewport:
        _rebuild_draw_geometry_cache(map_scale, viewport)

    var map_center := viewport * 0.5 + camera_offset
    var viewport_bounds := Rect2(Vector2.ZERO, viewport)
    var province_active := _province_zoom_active()
    if province_active:
        _prepare_visible_provinces(viewport, map_scale)
    _ensure_border_variants(map_scale)

    # Cached geometry is map-local. Only the CanvasItem translation changes while panning.
    draw_set_transform(map_center, 0.0, Vector2.ONE)
    for cached_shape in draw_geometry_cache:
        var local_bounds: Rect2 = cached_shape["bounds"]
        var screen_bounds := Rect2(local_bounds.position + map_center, local_bounds.size)
        if not screen_bounds.intersects(viewport_bounds):
            continue
        if province_active and province_layer.is_prepared(str(cached_shape["iso3"])):
            # The approved province union replaces the coarse country fill here.
            continue

        var country_name := str(cached_shape["name"])
        var country_iso3 := str(cached_shape["iso3"])
        var is_selected := false
        if not selected_country_iso3.is_empty() and not country_iso3.is_empty():
            is_selected = country_iso3 == selected_country_iso3
        else:
            is_selected = country_name == selected_country
        var fill := MAP_SELECTED if is_selected else MAP_FILL

        var points: PackedVector2Array = cached_shape["ring"]
        if points.size() >= 3:
            draw_colored_polygon(points, fill)

        var holes: Array = cached_shape["holes"]
        for hole in holes:
            var hole_points: PackedVector2Array = hole
            if hole_points.size() >= 3:
                draw_colored_polygon(hole_points, MAP_BACKGROUND)

    # The complete border buffer is built with the geometry cache, not copied on every pan frame.
    # CanvasItem clipping handles segments outside the viewport.
    var border_segments := far_zoom_border_segments if border_variant_prepared > 0 else draw_border_segments
    if not border_segments.is_empty():
        draw_multiline(border_segments, MAP_BORDER, maxf(1.0, 1.2 * _ui_scale()), true)

    if province_active and border_variant_prepared > 0:
        province_layer.draw_visible(
            self,
            map_scale,
            map_center,
            viewport_bounds,
            selected_province_id,
            Callable(self, "_province_color"),
            maxf(1.0, 1.2 * _ui_scale())
        )

    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    _draw_mobile_hud(viewport)


func _append_outline_segments(target: PackedVector2Array, line_points: PackedVector2Array) -> void:
    if line_points.size() < 2:
        return
    for point_index in range(line_points.size() - 1):
        target.append(line_points[point_index])
        target.append(line_points[point_index + 1])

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

    var safe_rect := DisplayServer.get_display_safe_area()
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

    var province_info := {}
    if not selected_province_id.is_empty() and province_data != null:
        province_info = _province_panel_data(selected_province_id)
    if is_instance_valid(country_info_panel):
        country_info_panel.update_panel(
            selected_country,
            selected_country_iso3,
            selected_country_continent,
            viewport,
            layout,
            province_info,
            _current_status()
        )
    if is_instance_valid(mobile_hud_controls):
        mobile_hud_controls.update_layout(viewport, layout)
        mobile_hud_controls.set_province_mode(not selected_province_id.is_empty(), diagnostics_enabled)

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
                elif _handle_action_button(event.position):
                    pass
                else:
                    _select_at(event.position)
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
                _pan_by(event.relative)
                var start: Vector2 = touch_start_positions.get(drag_index, event.position)
                if event.position.distance_to(start) > TAP_MOVE_THRESHOLD * _ui_scale():
                    touch_moved = true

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
                    elif _handle_action_button(event.position):
                        pass
                    elif _is_map_area(event.position):
                        _select_at(event.position)
                mouse_dragging = false
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _set_zoom(zoom_level * 1.12)
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _set_zoom(zoom_level / 1.12)

    elif event is InputEventMouseMotion and mouse_dragging:
        _pan_by(event.relative)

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

func _handle_action_button(point: Vector2) -> bool:
    var layout := _hud_layout(get_viewport_rect().size)
    if (layout["save_rect"] as Rect2).has_point(point):
        _save_game()
        return true
    if (layout["load_rect"] as Rect2).has_point(point):
        _load_game()
        return true
    if selected_province_id.is_empty():
        return false
    if (layout["country_back_rect"] as Rect2).has_point(point):
        selected_province_id = ""
        _set_status("Ülke görünümüne dönüldü")
        queue_redraw()
        return true
    if diagnostics_enabled and (layout["owner_rect"] as Rect2).has_point(point):
        _cycle_province_owner()
        return true
    return false


func _save_game() -> void:
    if game_state == null:
        return
    if game_state.save_to():
        _set_status("Oyun kaydedildi (%d il)" % game_state.province_owners.size())
    else:
        _set_status("Kayıt başarısız")
    queue_redraw()


func _load_game() -> void:
    if game_state == null:
        return
    var report := {}
    if game_state.load_from(GAME_STATE.SAVE_PATH, province_ids_valid, country_ids_valid):
        report = game_state.last_report
        var ignored: int = report.get("ignored_provinces", []).size() + report.get("ignored_owners", []).size()
        if ignored > 0:
            _set_status("Oyun yüklendi, %d geçersiz kayıt atlandı" % ignored)
        else:
            _set_status("Oyun yüklendi")
    else:
        var error := str(game_state.last_report.get("error", ""))
        _set_status("Yükleme başarısız" if error.is_empty() else "Yükleme başarısız: " + error)
    queue_redraw()


func _cycle_province_owner() -> void:
    if selected_province_id.is_empty() or game_state == null:
        return
    # Debug-only ownership action: proves ownership is state, not geometry.
    var owners: Array = country_ids_valid.keys()
    owners.sort()
    if owners.is_empty():
        return
    var current: String = game_state.get_province_owner(selected_province_id)
    var next_index := (owners.find(current) + 1) % owners.size()
    if game_state.set_province_owner(selected_province_id, str(owners[next_index]), province_ids_valid, country_ids_valid):
        var owner_name: String = province_data.get_country_display_name(
            province_data.iso3_for_country_id(str(owners[next_index]))
        )
        _set_status("Yeni sahip: " + owner_name)
        queue_redraw()


func _select_at(screen_position: Vector2) -> void:
    if _province_zoom_active():
        var world := _screen_to_world(screen_position)
        var province_id: String = province_layer.pick(world)
        if not province_id.is_empty():
            _select_province(province_id)
            return
    _select_country_at(screen_position)


func _select_province(province_id: String) -> void:
    selected_province_id = province_id
    var record: Dictionary = province_data.get_province_record(province_id)
    var iso3: String = province_data.iso3_for_country_id(str(record.get("country_id", "")))
    if not iso3.is_empty():
        selected_country = province_data.get_country_display_name(iso3)
        selected_country_iso3 = iso3
    status_message = ""
    queue_redraw()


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
        selected_province_id = ""
        status_message = ""
        queue_redraw()
        return
    selected_country = ""
    selected_country_iso3 = ""
    selected_country_continent = ""
    selected_province_id = ""
    status_message = ""
    queue_redraw()

func _zoom_ceiling(requested: float) -> float:
    """Deepest allowed zoom for a requested level.

    Below the province threshold the country map keeps its existing 4.0 limit.
    Only a view that is already at province depth may go to PROVINCE_MAX_ZOOM,
    and only when province data is actually available to draw.
    """
    if province_layer != null and requested >= PROVINCE_ZOOM_THRESHOLD:
        return PROVINCE_MAX_ZOOM
    return MAX_ZOOM


func _camera_limit(half_extent: float, viewport_extent: float) -> float:
    var extent_limit := half_extent - viewport_extent * 0.5
    # When the world is smaller than the viewport on this axis it cannot be
    # panned out of view, so keep the existing free panning behaviour.
    return INF if extent_limit <= 0.0 else extent_limit


func _clamp_camera_offset(offset: Vector2, map_scale: float, viewport: Vector2) -> Vector2:
    var limit_x := _camera_limit(180.0 * map_scale, viewport.x)
    var limit_y := _camera_limit(90.0 * map_scale, viewport.y)
    return Vector2(clampf(offset.x, -limit_x, limit_x), clampf(offset.y, -limit_y, limit_y))


func _clamp_camera_to_world() -> void:
    camera_offset = _clamp_camera_offset(camera_offset, _map_scale(), get_viewport_rect().size)


func _pan_by(delta: Vector2) -> void:
    camera_offset = _clamp_camera_offset(camera_offset + delta, _map_scale(), get_viewport_rect().size)
    queue_redraw()


func _set_zoom(value: float) -> void:
    zoom_level = clampf(value, MIN_ZOOM, _zoom_ceiling(value))
    # Zooming out shrinks the world, so an old pan offset may now point past it.
    _clamp_camera_to_world()
    if _province_zoom_active():
        # Bake before the next frame so the first province frame has no gap.
        _prepare_visible_provinces(get_viewport_rect().size, _map_scale())
    queue_redraw()
