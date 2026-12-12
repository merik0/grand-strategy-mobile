extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var font := ThemeDB.fallback_font
    var wide_text := "Kıta: Kuzey Amerika"
    var wide_size := Layout.fit_text_font_size(font, wide_text, 150.0, 12, 9)
        if not TestCheck.check(self, wide_size <= 12 and wide_size >= 9, "tests/test_panel_text_sizing.gd: check 1"):
        return
        if not TestCheck.check(self, font.get_string_size(wide_text, HORIZONTAL_ALIGNMENT_LEFT, -1, wide_size).x <= 150.0
        or wide_size == 9, "tests/test_panel_text_sizing.gd: check 2"):
        return

    var long_country := "Saint Vincent and the Grenadines"
    var narrow_size := Layout.fit_text_font_size(font, long_country, 180.0, 22, 14)
        if not TestCheck.check(self, narrow_size <= 22 and narrow_size >= 14, "tests/test_panel_text_sizing.gd: check 3"):
        return
        if not TestCheck.check(self, font.get_string_size(long_country, HORIZONTAL_ALIGNMENT_LEFT, -1, narrow_size).x <= 180.0
        or narrow_size == 14, "tests/test_panel_text_sizing.gd: check 4"):
        return

        if not TestCheck.check(self, Layout.fit_text_font_size(font, "Türkiye", 300.0, 22, 14) == 22, "tests/test_panel_text_sizing.gd: check 5"):
        return
    print("OK: panel text font sizing adapts to available width")
    quit()
