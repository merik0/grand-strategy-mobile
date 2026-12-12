extends SceneTree

const MainMap = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    if not TestCheck.check(self, MainMap.can_instantiate(), "main map script must be instantiable before bounds test"):
        return
    var map = MainMap.new()
    var bounds := Rect2(Vector2(-10.0, -5.0), Vector2(20.0, 10.0))

    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(-10.0, -5.0)), "inclusive bounds: top-left"):
        return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(10.0, -5.0)), "inclusive bounds: top-right"):
        return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(-10.0, 5.0)), "inclusive bounds: bottom-left"):
        return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(10.0, 5.0)), "inclusive bounds: bottom-right"):
        return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(0.0, 0.0)), "inclusive bounds: center"):
        return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(10.001, 0.0)), "inclusive bounds: outside right"):
        return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(0.0, 5.001)), "inclusive bounds: outside bottom"):
        return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(-10.001, 0.0)), "inclusive bounds: outside left"):
        return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(0.0, -5.001)), "inclusive bounds: outside top"):
        return

    if not TestCheck.check(self, not bounds.has_point(Vector2(10.0, 0.0)), "Rect2 excludes right edge"):
        return
    if not TestCheck.check(self, not bounds.has_point(Vector2(0.0, 5.0)), "Rect2 excludes bottom edge"):
        return

    print("OK: inclusive country bounds accept all edges and reject outside points")
    map.free()
    quit()
