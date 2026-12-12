extends SceneTree

const UITheme = preload("res://scripts/ui_theme.gd")


func _initialize() -> void:
    var panel := UITheme.make_panel_style()
    var control := UITheme.make_control_style()

    assert(UITheme.MAP_BACKGROUND == Color("#101820"))
    assert(UITheme.MAP_SELECTED == Color("#9a7845"))
    assert(UITheme.TEXT_MAIN == Color("#e8e4da"))
    assert(UITheme.TEXT_SECONDARY == Color("#aab4ba"))
    assert(UITheme.TEXT_ACCENT == Color("#c5a46a"))
    assert(panel.bg_color == UITheme.PANEL)
    assert(panel.border_color == UITheme.PANEL_EDGE)
    assert(panel.corner_radius_top_left == 12)
    assert(control.bg_color == UITheme.CONTROL_PANEL)
    assert(control.border_color == UITheme.PANEL_EDGE)
    assert(control.corner_radius_top_left == 10)

    print("OK: shared UI palette and reusable panel/control styles")
    quit()
