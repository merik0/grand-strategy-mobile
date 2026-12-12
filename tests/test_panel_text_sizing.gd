extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")


func _initialize() -> void:
    var font := ThemeDB.fallback_font
    var wide_text := "Kıta: Kuzey Amerika"
    var wide_size := Layout.fit_text_font_size(font, wide_text, 150.0, 12, 9)
    assert(wide_size <= 12 and wide_size >= 9)
    assert(font.get_string_size(wide_text, HORIZONTAL_ALIGNMENT_LEFT, -1, wide_size).x <= 150.0
        or wide_size == 9)

    var long_country := "Saint Vincent and the Grenadines"
    var narrow_size := Layout.fit_text_font_size(font, long_country, 180.0, 22, 14)
    assert(narrow_size <= 22 and narrow_size >= 14)
    assert(font.get_string_size(long_country, HORIZONTAL_ALIGNMENT_LEFT, -1, narrow_size).x <= 180.0
        or narrow_size == 14)

    assert(Layout.fit_text_font_size(font, "Türkiye", 300.0, 22, 14) == 22)
    print("OK: panel text font sizing adapts to available width")
    quit()
