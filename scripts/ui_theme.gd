extends RefCounted
## Shared visual tokens and reusable styles for the Android-first map HUD.

const MAP_FILL := Color("#293640")
const MAP_SELECTED := Color("#9a7845")
const MAP_BORDER := Color("#71808a")
const MAP_BACKGROUND := Color("#101820")
const PANEL := Color("#18232c")
const PANEL_EDGE := Color("#35434d")
const CONTROL_PANEL := Color("#202f39")
const TEXT_MAIN := Color("#e8e4da")
const TEXT_SECONDARY := Color("#aab4ba")
const TEXT_ACCENT := Color("#c5a46a")
const WARNING := Color("#d39a58")


static func make_panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = PANEL
    style.border_color = PANEL_EDGE
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    return style


static func make_control_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = CONTROL_PANEL
    style.border_color = PANEL_EDGE
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    return style
