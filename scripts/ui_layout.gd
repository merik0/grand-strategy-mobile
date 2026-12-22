extends RefCounted
## Shared responsive geometry for the drawn map HUD and its touch hit regions.

static func calculate(viewport: Vector2, safe: Dictionary, scale: float, button_size: float) -> Dictionary:
    var left_margin := maxf(16.0 * scale, float(safe["left"]) + 8.0 * scale)
    var right_margin := maxf(16.0 * scale, float(safe["right"]) + 8.0 * scale)
    var top_margin := maxf(16.0 * scale, float(safe["top"]) + 8.0 * scale)
    var bottom_margin := maxf(16.0 * scale, float(safe["bottom"]) + 8.0 * scale)
    var top_height := 60.0 * scale
    var bottom_height := 112.0 * scale
    var bottom_y := viewport.y - bottom_height - bottom_margin
    var button_x := viewport.x - right_margin - button_size
    var button_y := bottom_y - button_size - 10.0 * scale
    var action_width := 96.0 * scale
    var action_height := 40.0 * scale
    var action_gap := 6.0 * scale
    var action_bottom := bottom_y - 10.0 * scale
    return {
        "scale": scale,
        "left_margin": left_margin,
        "right_margin": right_margin,
        "top_margin": top_margin,
        "bottom_margin": bottom_margin,
        "top_height": top_height,
        "bottom_height": bottom_height,
        "bottom_y": bottom_y,
        "zoom_in_rect": Rect2(button_x, button_y, button_size, button_size),
        "zoom_out_rect": Rect2(button_x, button_y - button_size - 8.0 * scale, button_size, button_size),
        "action_width": action_width,
        "action_height": action_height,
        "save_rect": Rect2(left_margin, action_bottom - action_height, action_width, action_height),
        "load_rect": Rect2(
            left_margin,
            action_bottom - 2.0 * action_height - action_gap,
            action_width,
            action_height
        ),
        "country_back_rect": Rect2(
            left_margin,
            action_bottom - 3.0 * action_height - 2.0 * action_gap,
            action_width,
            action_height
        ),
        "owner_rect": Rect2(
            left_margin,
            action_bottom - 4.0 * action_height - 3.0 * action_gap,
            action_width,
            action_height
        )
    }

static func country_info_layout(content_width: float, scale: float) -> Dictionary:
    var wide := content_width + 28.0 * scale >= 900.0 * scale
    var name_width := content_width
    var metadata_x := 0.0
    var metadata_width := 0.0
    var divider_x := 0.0
    if wide:
        name_width = content_width * 0.62
        metadata_x = content_width * 0.68
        metadata_width = content_width * 0.32
        divider_x = metadata_x - 10.0 * scale
    return {
        "wide": wide,
        "name_width": name_width,
        "metadata_x": metadata_x,
        "metadata_width": metadata_width,
        "divider_x": divider_x
    }

static func map_interaction_rect(viewport: Vector2, layout: Dictionary) -> Rect2:
    var top_limit := float(layout["top_margin"]) + float(layout["top_height"])
    var bottom_limit := float(layout["bottom_y"])
    return Rect2(Vector2(0.0, top_limit), Vector2(viewport.x, maxf(0.0, bottom_limit - top_limit)))

static func fit_text_font_size(font: Font, text: String, max_width: float, preferred_size: int, minimum_size: int) -> int:
    var font_size := maxi(minimum_size, preferred_size)
    while font_size > minimum_size and font.get_string_size(
            text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_width:
        font_size -= 1
    return font_size
