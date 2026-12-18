extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var main = MainScript.new()
    var ring := PackedVector2Array([
        Vector2(0.0, 0.0),
        Vector2(10.0, 0.0),
        Vector2(10.0, 10.0),
        Vector2(0.0, 0.0),
    ])
    var hole := PackedVector2Array([
        Vector2(2.0, 2.0),
        Vector2(3.0, 2.0),
        Vector2(2.0, 3.0),
    ])
    var hole_outline := hole.duplicate()
    hole_outline.append(hole[0])
    var outline := ring.duplicate()
    outline.append(ring[0])

    main.country_shapes.assign([{
        "name": "Cache Test",
        "iso3": "TST",
        "ring": ring,
        "ring_outline": outline,
        "holes": [hole],
        "hole_outlines": [hole_outline],
        "bounds": Rect2(Vector2(0.0, 0.0), Vector2(10.0, 10.0)),
    }])
    main._rebuild_draw_geometry_cache(2.0, Vector2(800.0, 600.0))

    if not TestCheck.check(self, main.draw_geometry_cache.size() == 1, "cache keeps one entry per map shape"):
        return
    var cached: Dictionary = main.draw_geometry_cache[0]
    var cached_ring: PackedVector2Array = cached["ring"]
    if not TestCheck.check(
            self,
            cached_ring[1] == Vector2(20.0, 0.0)
            and cached_ring[2] == Vector2(20.0, -20.0),
            "cached ring applies map scale and latitude inversion once"
    ):
        return
    var cached_bounds: Rect2 = cached["bounds"]
    if not TestCheck.check(
            self,
            cached_bounds == Rect2(Vector2(0.0, -20.0), Vector2(20.0, 20.0)),
            "cached bounds use positive screen-space dimensions"
    ):
        return
    var cached_holes: Array = cached["holes"]
    if not TestCheck.check(
            self,
            cached_holes.size() == 1 and cached_holes[0][0] == Vector2(4.0, -4.0),
            "interior rings are projected into the geometry cache"
    ):
        return
    var cached_borders: PackedVector2Array = cached["border_segments"]
    if not TestCheck.check(
            self,
            cached_borders.size() == 14,
            "outer and hole outlines are cached as the expected line segments"
    ):
        return

    if not TestCheck.check(
            self,
            main.draw_border_segments.size() == cached_borders.size(),
            "combined border buffer is aggregated once when geometry cache is rebuilt"
    ):
        return

    var cached_first_point: Vector2 = cached_ring[1]
    main.camera_offset = Vector2(120.0, -45.0)
    if not TestCheck.check(
            self,
            cached_ring[1] == cached_first_point,
            "camera panning does not require changing cached map-local geometry"
    ):
        return

    main._rebuild_draw_geometry_cache(3.0, Vector2(800.0, 600.0))
    var zoomed_ring: PackedVector2Array = main.draw_geometry_cache[0]["ring"]
    if not TestCheck.check(
            self,
            zoomed_ring[1] == Vector2(30.0, 0.0),
            "cache rebuild updates projected geometry when zoom scale changes"
    ):
        return

    print("OK: projected map geometry cache preserves rings, holes, bounds, and pan independence")
    main.free()
    quit()
