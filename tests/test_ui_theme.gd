extends SceneTree

const UITheme = preload("res://scripts/ui_theme.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var panel := UITheme.make_panel_style()
    var control := UITheme.make_control_style()

    if not TestCheck.check(self, UITheme.MAP_BACKGROUND == Color("#101820"), "theme map background token"):
        return
    if not TestCheck.check(self, UITheme.MAP_SELECTED == Color("#9a7845"), "theme selected map token"):
        return
    if not TestCheck.check(self, UITheme.TEXT_MAIN == Color("#e8e4da"), "theme main text token"):
        return
    if not TestCheck.check(self, UITheme.TEXT_SECONDARY == Color("#aab4ba"), "theme secondary text token"):
        return
    if not TestCheck.check(self, UITheme.TEXT_ACCENT == Color("#c5a46a"), "theme accent text token"):
        return
    if not TestCheck.check(self, panel.bg_color == UITheme.PANEL, "panel style background"):
        return
    if not TestCheck.check(self, panel.border_color == UITheme.PANEL_EDGE, "panel style border"):
        return
    if not TestCheck.check(self, panel.corner_radius_top_left == 12, "panel style corner radius"):
        return
    if not TestCheck.check(self, control.bg_color == UITheme.CONTROL_PANEL, "control style background"):
        return
    if not TestCheck.check(self, control.border_color == UITheme.PANEL_EDGE, "control style border"):
        return
    if not TestCheck.check(self, control.corner_radius_top_left == 10, "control style corner radius"):
        return

    print("OK: shared UI palette and reusable panel/control styles")
    quit()
