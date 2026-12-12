extends SceneTree

const UITheme = preload("res://scripts/ui_theme.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var panel := UITheme.make_panel_style()
    var control := UITheme.make_control_style()

    if not TestCheck.check(self, UITheme.MAP_BACKGROUND == Color("#101820"), "tests/test_ui_theme.gd: check 1"):
                return
    if not TestCheck.check(self, UITheme.MAP_SELECTED == Color("#9a7845"), "tests/test_ui_theme.gd: check 2"):
                return
    if not TestCheck.check(self, UITheme.TEXT_MAIN == Color("#e8e4da"), "tests/test_ui_theme.gd: check 3"):
                return
    if not TestCheck.check(self, UITheme.TEXT_SECONDARY == Color("#aab4ba"), "tests/test_ui_theme.gd: check 4"):
                return
    if not TestCheck.check(self, UITheme.TEXT_ACCENT == Color("#c5a46a"), "tests/test_ui_theme.gd: check 5"):
                return
    if not TestCheck.check(self, panel.bg_color == UITheme.PANEL, "tests/test_ui_theme.gd: check 6"):
                return
    if not TestCheck.check(self, panel.border_color == UITheme.PANEL_EDGE, "tests/test_ui_theme.gd: check 7"):
                return
    if not TestCheck.check(self, panel.corner_radius_top_left == 12, "tests/test_ui_theme.gd: check 8"):
                return
    if not TestCheck.check(self, control.bg_color == UITheme.CONTROL_PANEL, "tests/test_ui_theme.gd: check 9"):
                return
    if not TestCheck.check(self, control.border_color == UITheme.PANEL_EDGE, "tests/test_ui_theme.gd: check 10"):
                return
    if not TestCheck.check(self, control.corner_radius_top_left == 10, "tests/test_ui_theme.gd: check 11"):
                return

    print("OK: shared UI palette and reusable panel/control styles")
    quit()
