extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")


func _initialize() -> void:
    var viewports := [Vector2(1280, 720), Vector2(960, 540), Vector2(800, 360)]
    for viewport in viewports:
        var scale := clampf(minf(viewport.x / 1280.0, viewport.y / 720.0), 0.85, 1.15)
        var safe := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
        var layout: Dictionary = Layout.calculate(viewport, safe, scale, 58.0 * scale)
        var rect: Rect2 = Layout.map_interaction_rect(viewport, layout)
        assert(rect.position.x == 0.0)
        assert(rect.size.x == viewport.x)
        assert(rect.position.y > 0.0)
        assert(rect.end.y < viewport.y)
        assert(rect.has_point(Vector2(viewport.x * 0.5, (rect.position.y + rect.end.y) * 0.5)))
        assert(not rect.has_point(Vector2(viewport.x * 0.5, rect.position.y)))
        assert(not rect.has_point(Vector2(viewport.x * 0.5, rect.end.y)))
    print("OK: map gesture region excludes top and bottom HUD areas")
    quit()
