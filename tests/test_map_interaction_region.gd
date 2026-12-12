extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var viewports := [Vector2(1280, 720), Vector2(960, 540), Vector2(800, 360)]
    for viewport in viewports:
        var scale := clampf(minf(viewport.x / 1280.0, viewport.y / 720.0), 0.85, 1.15)
        var safe := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
        var layout: Dictionary = Layout.calculate(viewport, safe, scale, 58.0 * scale)
        var rect: Rect2 = Layout.map_interaction_rect(viewport, layout)
        if not TestCheck.check(self, rect.position.x == 0.0, "map interaction region starts at left edge"):
            return
        if not TestCheck.check(self, rect.size.x == viewport.x, "map interaction region spans viewport width"):
            return
        if not TestCheck.check(self, rect.position.y > 0.0, "map interaction region starts below top HUD"):
            return
        if not TestCheck.check(self, rect.end.y < viewport.y, "map interaction region ends above bottom HUD"):
            return
        if not TestCheck.check(
                self,
                rect.has_point(Vector2(viewport.x * 0.5, (rect.position.y + rect.end.y) * 0.5)),
                "map interaction region contains its center"
        ):
            return
        if not TestCheck.check(
                self,
                rect.has_point(Vector2(viewport.x * 0.5, rect.position.y)),
                "map interaction region includes its top boundary"
        ):
            return
        if not TestCheck.check(
                self,
                not rect.has_point(Vector2(viewport.x * 0.5, rect.end.y)),
                "map interaction region excludes its bottom boundary"
        ):
            return
    print("OK: map gesture region excludes top and bottom HUD areas")
    quit()
