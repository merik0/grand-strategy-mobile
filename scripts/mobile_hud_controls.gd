extends Control
## Native title strip and zoom-control visuals.
## Input remains owned by Main._input so existing touch gestures stay unchanged.

const UI_THEME = preload("res://scripts/ui_theme.gd")

var header_panel: PanelContainer
var title_label: Label
var subtitle_label: Label
var zoom_in_button: Button
var zoom_out_button: Button
var save_button: Button
var load_button: Button
var country_back_button: Button
var owner_button: Button
var province_mode := false


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _build_header()
    _build_zoom_controls()
    _build_action_controls()


func _build_header() -> void:
    header_panel = PanelContainer.new()
    header_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    header_panel.add_theme_stylebox_override("panel", UI_THEME.make_panel_style())
    add_child(header_panel)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 13)
    margin.add_theme_constant_override("margin_right", 13)
    margin.add_theme_constant_override("margin_top", 5)
    margin.add_theme_constant_override("margin_bottom", 5)
    margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
    header_panel.add_child(margin)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 10)
    row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    margin.add_child(row)

    var accent := ColorRect.new()
    accent.color = UI_THEME.TEXT_ACCENT
    accent.custom_minimum_size = Vector2(3, 34)
    accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
    row.add_child(accent)

    title_label = Label.new()
    title_label.text = "GRAND STRATEGY"
    title_label.add_theme_color_override("font_color", UI_THEME.TEXT_MAIN)
    title_label.add_theme_font_size_override("font_size", 20)
    title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    row.add_child(title_label)

    subtitle_label = Label.new()
    subtitle_label.text = "DÜNYA HARİTASI"
    subtitle_label.add_theme_color_override("font_color", UI_THEME.TEXT_ACCENT)
    subtitle_label.add_theme_font_size_override("font_size", 15)
    subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    row.add_child(subtitle_label)


func _build_zoom_controls() -> void:
    zoom_in_button = _make_zoom_button("+")
    zoom_out_button = _make_zoom_button("−")
    add_child(zoom_in_button)
    add_child(zoom_out_button)


func _build_action_controls() -> void:
    save_button = _make_action_button("KAYDET")
    load_button = _make_action_button("YÜKLE")
    country_back_button = _make_action_button("ÜLKE")
    owner_button = _make_action_button("SAHİP")
    add_child(save_button)
    add_child(load_button)
    add_child(country_back_button)
    add_child(owner_button)


func _make_action_button(caption: String) -> Button:
    var button := _make_zoom_button(caption)
    button.add_theme_font_size_override("font_size", 13)
    return button


func set_province_mode(enabled: bool, show_owner_test: bool) -> void:
    province_mode = enabled
    country_back_button.visible = enabled
    owner_button.visible = enabled and show_owner_test


func _make_zoom_button(caption: String) -> Button:
    var button := Button.new()
    button.text = caption
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_IGNORE
    button.add_theme_stylebox_override("normal", UI_THEME.make_control_style())
    button.add_theme_stylebox_override("hover", UI_THEME.make_control_style())
    button.add_theme_stylebox_override("pressed", UI_THEME.make_control_style())
    button.add_theme_color_override("font_color", UI_THEME.TEXT_MAIN)
    button.add_theme_font_size_override("font_size", 27)
    return button


func update_layout(viewport: Vector2, layout: Dictionary) -> void:
    var scale: float = layout["scale"]
    var left_margin: float = layout["left_margin"]
    var right_margin: float = layout["right_margin"]
    var top_margin: float = layout["top_margin"]
    var top_height: float = layout["top_height"]
    var usable_width := maxf(100.0, viewport.x - left_margin - right_margin)

    header_panel.position = Vector2(left_margin, top_margin)
    header_panel.size = Vector2(usable_width, top_height)
    var compact_header := usable_width < 900.0 * scale
    subtitle_label.visible = not compact_header
    title_label.add_theme_font_size_override("font_size", int((18.0 if compact_header else 20.0) * scale))
    subtitle_label.add_theme_font_size_override("font_size", int(15.0 * scale))

    var zoom_in_rect: Rect2 = layout["zoom_in_rect"]
    var zoom_out_rect: Rect2 = layout["zoom_out_rect"]
    zoom_in_button.position = zoom_in_rect.position
    zoom_in_button.size = zoom_in_rect.size
    zoom_out_button.position = zoom_out_rect.position
    zoom_out_button.size = zoom_out_rect.size
    zoom_in_button.add_theme_font_size_override("font_size", int(27.0 * scale))
    zoom_out_button.add_theme_font_size_override("font_size", int(27.0 * scale))

    var save_rect: Rect2 = layout["save_rect"]
    var load_rect: Rect2 = layout["load_rect"]
    var country_back_rect: Rect2 = layout["country_back_rect"]
    var owner_rect: Rect2 = layout["owner_rect"]
    save_button.position = save_rect.position
    save_button.size = save_rect.size
    load_button.position = load_rect.position
    load_button.size = load_rect.size
    country_back_button.position = country_back_rect.position
    country_back_button.size = country_back_rect.size
    owner_button.position = owner_rect.position
    owner_button.size = owner_rect.size
    var action_font := int(13.0 * scale)
    for button in [save_button, load_button, country_back_button, owner_button]:
        button.add_theme_font_size_override("font_size", action_font)
