extends PanelContainer
## Native Control-based country information panel; map drawing/input remain in Main.

const UI_THEME = preload("res://scripts/ui_theme.gd")
const UI_LAYOUT = preload("res://scripts/ui_layout.gd")

var heading_label: Label
var country_label: Label
var compact_detail_label: Label
var iso_label: Label
var continent_label: Label
var hint_label: Label
var info_row: HBoxContainer
var name_column: VBoxContainer
var metadata_column: VBoxContainer
var metadata_divider: VSeparator


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_theme_stylebox_override("panel", UI_THEME.make_panel_style())

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 14)
    margin.add_theme_constant_override("margin_right", 14)
    margin.add_theme_constant_override("margin_top", 8)
    margin.add_theme_constant_override("margin_bottom", 8)
    add_child(margin)

    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 5)
    margin.add_child(content)

    heading_label = _make_label("ÜLKE BİLGİSİ", UI_THEME.TEXT_ACCENT, 10)
    content.add_child(heading_label)
    var separator := HSeparator.new()
    separator.add_theme_color_override("separator", UI_THEME.PANEL_EDGE)
    content.add_child(separator)

    info_row = HBoxContainer.new()
    info_row.add_theme_constant_override("separation", 10)
    info_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content.add_child(info_row)

    name_column = VBoxContainer.new()
    name_column.add_theme_constant_override("separation", 4)
    name_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    info_row.add_child(name_column)

    country_label = _make_label("Ülke seçilmedi", UI_THEME.TEXT_MAIN, 22)
    name_column.add_child(country_label)
    compact_detail_label = _make_label("Seçmek için haritaya dokun", UI_THEME.TEXT_SECONDARY, 12)
    name_column.add_child(compact_detail_label)

    metadata_divider = VSeparator.new()
    metadata_divider.add_theme_color_override("separator", UI_THEME.PANEL_EDGE)
    info_row.add_child(metadata_divider)

    metadata_column = VBoxContainer.new()
    metadata_column.add_theme_constant_override("separation", 4)
    metadata_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    metadata_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    info_row.add_child(metadata_column)

    iso_label = _make_label("", UI_THEME.TEXT_SECONDARY, 12)
    metadata_column.add_child(iso_label)
    continent_label = _make_label("", UI_THEME.TEXT_SECONDARY, 12)
    metadata_column.add_child(continent_label)
    hint_label = _make_label("Seçmek için haritaya dokun", UI_THEME.TEXT_SECONDARY, 11)
    metadata_column.add_child(hint_label)


func _make_label(value: String, color: Color, font_size: int) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_color_override("font_color", color)
    label.add_theme_font_size_override("font_size", font_size)
    label.clip_text = true
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return label


func update_panel(
        country: String,
        iso3: String,
        continent: String,
        viewport: Vector2,
        layout: Dictionary,
        province: Dictionary = {},
        status: String = ""
) -> void:
    if not is_node_ready():
        return

    var scale: float = layout["scale"]
    var left_margin: float = layout["left_margin"]
    var right_margin: float = layout["right_margin"]
    var bottom_y: float = layout["bottom_y"]
    var panel_height: float = layout["bottom_height"]
    position = Vector2(left_margin, bottom_y)
    size = Vector2(maxf(100.0, viewport.x - left_margin - right_margin), panel_height)

    var has_province := not province.is_empty()
    var has_country := not country.is_empty()
    heading_label.text = "İL BİLGİSİ" if has_province else "ÜLKE BİLGİSİ"

    if has_province:
        var province_name := str(province.get("display_name", ""))
        var owner_name := str(province.get("owner_name", ""))
        var parent_name := str(province.get("country_name", ""))
        var code := str(province.get("code", ""))
        country_label.text = province_name
        iso_label.text = "Kod: " + code if not code.is_empty() else ""
        continent_label.text = "Sahip: " + owner_name if not owner_name.is_empty() else ""
        compact_detail_label.text = "Ülke: " + parent_name
        if not owner_name.is_empty():
            compact_detail_label.text += "   •   Sahip: " + owner_name
        hint_label.text = status if not status.is_empty() else "Ülkeye dönmek için ÜLKE"
        hint_label.visible = true
    else:
        country_label.text = country if has_country else "Ülke seçilmedi"
        iso_label.text = "ISO3: " + iso3 if has_country and not iso3.is_empty() else ""
        continent_label.text = "Kıta: " + continent if has_country and not continent.is_empty() else ""
        hint_label.text = status if not status.is_empty() else "Seçmek için haritaya dokun"
        hint_label.visible = not has_country or not status.is_empty()
        compact_detail_label.text = ""
        if has_country:
            compact_detail_label.text = iso_label.text
            if not continent_label.text.is_empty():
                if not compact_detail_label.text.is_empty():
                    compact_detail_label.text += "   •   "
                compact_detail_label.text += continent_label.text
        else:
            compact_detail_label.text = "Seçmek için haritaya dokun"

    var content_width := maxf(100.0 * scale, size.x - 28.0 * scale)
    var responsive: Dictionary = UI_LAYOUT.country_info_layout(content_width, scale)
    var wide: bool = responsive["wide"]
    metadata_divider.visible = wide
    metadata_column.visible = wide
    compact_detail_label.visible = not wide

    var name_width: float = float(responsive["name_width"])
    var metadata_width: float = float(responsive["metadata_width"])
    # Match the actual HBox allocation to the responsive text-fitting widths.
    name_column.size_flags_stretch_ratio = 0.66 if wide else 1.0
    metadata_column.size_flags_stretch_ratio = 0.34
    country_label.add_theme_font_size_override("font_size", UI_LAYOUT.fit_text_font_size(
        ThemeDB.fallback_font, country_label.text, name_width, int(22.0 * scale), int(14.0 * scale)))
    compact_detail_label.add_theme_font_size_override("font_size", UI_LAYOUT.fit_text_font_size(
        ThemeDB.fallback_font, compact_detail_label.text, content_width, int(12.0 * scale), int(9.0 * scale)))
    iso_label.add_theme_font_size_override("font_size", UI_LAYOUT.fit_text_font_size(
        ThemeDB.fallback_font, iso_label.text, metadata_width, int(12.0 * scale), int(9.0 * scale)))
    continent_label.add_theme_font_size_override("font_size", UI_LAYOUT.fit_text_font_size(
        ThemeDB.fallback_font, continent_label.text, metadata_width, int(12.0 * scale), int(9.0 * scale)))
    hint_label.add_theme_font_size_override("font_size", int(11.0 * scale))
    heading_label.add_theme_font_size_override("font_size", int(10.0 * scale))
