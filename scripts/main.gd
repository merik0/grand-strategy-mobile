extends Node2D

const COUNTRY_DATA_PATH := "res://data/countries.json"

var countries: Array = []
var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var dragging := false

func _ready() -> void:
    _load_country_data()
    queue_redraw()

func _load_country_data() -> void:
    if not FileAccess.file_exists(COUNTRY_DATA_PATH):
        push_warning("Country data not found: %s" % COUNTRY_DATA_PATH)
        return
    var file := FileAccess.open(COUNTRY_DATA_PATH, FileAccess.READ)
    if file == null:
        push_error("Could not open country data.")
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary and parsed.has("countries"):
        countries = parsed["countries"]
    else:
        push_error("countries.json has an invalid structure.")

func _draw() -> void:
    var viewport := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, viewport), Color("#18232b"), true)
    var center := viewport * 0.5 + camera_offset
    var grid_step := 80.0 * zoom_level
    if grid_step > 12.0:
        for x in range(-20, 21):
            var px := center.x + float(x) * grid_step
            draw_line(Vector2(px, 0), Vector2(px, viewport.y), Color("#293943"), 1.0)
        for y in range(-20, 21):
            var py := center.y + float(y) * grid_step
            draw_line(Vector2(0, py), Vector2(viewport.x, py), Color("#293943"), 1.0)
    draw_circle(center, 5.0, Color("#e4c27a"))
    draw_string(ThemeDB.fallback_font, Vector2(24, 36),
        "GRAND STRATEGY MOBILE  |  HOI4-INSPIRED PROTOTYPE",
        HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0e6d2"))
    draw_string(ThemeDB.fallback_font, Vector2(24, 66),
        "Drag to move map • Mouse wheel to zoom • World map data is next",
        HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#b8c6cc"))

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        dragging = event.pressed
    elif event is InputEventScreenDrag and dragging:
        camera_offset += event.relative
        queue_redraw()
    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            dragging = event.pressed
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _set_zoom(zoom_level * 1.1)
        elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _set_zoom(zoom_level / 1.1)
    elif event is InputEventMouseMotion and dragging:
        camera_offset += event.relative
        queue_redraw()

func _set_zoom(value: float) -> void:
    zoom_level = clampf(value, 0.5, 2.5)
    queue_redraw()
