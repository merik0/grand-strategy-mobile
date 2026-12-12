extends SceneTree

const MainMap = preload("res://scripts/main.gd")


func _initialize() -> void:
    var map = MainMap.new()
    var bounds := Rect2(Vector2(-10.0, -5.0), Vector2(20.0, 10.0))

    assert(map._bounds_contains_inclusive(bounds, Vector2(-10.0, -5.0)))
    assert(map._bounds_contains_inclusive(bounds, Vector2(10.0, -5.0)))
    assert(map._bounds_contains_inclusive(bounds, Vector2(-10.0, 5.0)))
    assert(map._bounds_contains_inclusive(bounds, Vector2(10.0, 5.0)))
    assert(map._bounds_contains_inclusive(bounds, Vector2(0.0, 0.0)))
    assert(not map._bounds_contains_inclusive(bounds, Vector2(10.001, 0.0)))
    assert(not map._bounds_contains_inclusive(bounds, Vector2(0.0, 5.001)))
    assert(not map._bounds_contains_inclusive(bounds, Vector2(-10.001, 0.0)))
    assert(not map._bounds_contains_inclusive(bounds, Vector2(0.0, -5.001)))

    # Document the engine behavior this helper protects against.
    assert(not bounds.has_point(Vector2(10.0, 0.0)))
    assert(not bounds.has_point(Vector2(0.0, 5.0)))

    print("OK: inclusive country bounds accept all edges and reject outside points")
    map.free()
    quit()
