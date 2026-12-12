extends SceneTree

const MainMap = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var map = MainMap.new()
    var bounds := Rect2(Vector2(-10.0, -5.0), Vector2(20.0, 10.0))

    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(-10.0, -5.0)), "tests/test_country_bounds.gd: check 1"):
                return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(10.0, -5.0)), "tests/test_country_bounds.gd: check 2"):
                return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(-10.0, 5.0)), "tests/test_country_bounds.gd: check 3"):
                return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(10.0, 5.0)), "tests/test_country_bounds.gd: check 4"):
                return
    if not TestCheck.check(self, map._bounds_contains_inclusive(bounds, Vector2(0.0, 0.0)), "tests/test_country_bounds.gd: check 5"):
                return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(10.001, 0.0)), "tests/test_country_bounds.gd: check 6"):
                return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(0.0, 5.001)), "tests/test_country_bounds.gd: check 7"):
                return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(-10.001, 0.0)), "tests/test_country_bounds.gd: check 8"):
                return
    if not TestCheck.check(self, not map._bounds_contains_inclusive(bounds, Vector2(0.0, -5.001)), "tests/test_country_bounds.gd: check 9"):
                return

    # Document the engine behavior this helper protects against.
    if not TestCheck.check(self, not bounds.has_point(Vector2(10.0, 0.0)), "tests/test_country_bounds.gd: check 10"):
                return
    if not TestCheck.check(self, not bounds.has_point(Vector2(0.0, 5.0)), "tests/test_country_bounds.gd: check 11"):
                return

    print("OK: inclusive country bounds accept all edges and reject outside points")
    map.free()
    quit()
