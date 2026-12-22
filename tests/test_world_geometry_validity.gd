extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")

# Countries whose runtime rings previously failed polygon triangulation and
# rendered without a fill. They are asserted explicitly as a named regression.
const REGRESSION_ISO3 := ["SAH", "TKM", "ATA"]


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    var main := MainScript.new()
    main._load_world_data()

    if not TestCheck.check(self, not main.countries.is_empty(), "world map data loads"):
        main.free()
        return
    if not TestCheck.check(
            self,
            main.country_shapes.size() >= main.countries.size(),
            "every country contributes at least one drawable shape"
    ):
        main.free()
        return

    var found_regression_ids := {}
    var checked_rings := 0
    for shape in main.country_shapes:
        var iso3 := str(shape["iso3"])
        if iso3 in REGRESSION_ISO3:
            found_regression_ids[iso3] = true

        var ring: PackedVector2Array = shape["ring"]
        if not TestCheck.check(
                self,
                ring.size() >= 3,
                "%s exterior ring has at least three points" % iso3
        ):
            main.free()
            return
        if not TestCheck.check(
                self,
                not Geometry2D.triangulate_polygon(ring).is_empty(),
                "%s exterior ring must be triangulable for filled drawing" % iso3
        ):
            main.free()
            return
        checked_rings += 1

        for hole in shape.get("holes", []):
            var hole_ring: PackedVector2Array = hole
            if hole_ring.size() < 3:
                continue
            if not TestCheck.check(
                    self,
                    not Geometry2D.triangulate_polygon(hole_ring).is_empty(),
                    "%s interior ring must be triangulable" % iso3
            ):
                main.free()
                return
            checked_rings += 1

        # A longitude jump above 180 degrees would draw a line across the whole
        # map. Only the South-Pole seam (latitude +/-90) may do that.
        for point_index in range(ring.size() - 1):
            var first := ring[point_index]
            var second := ring[point_index + 1]
            if absf(first.x - second.x) > 180.0:
                if not TestCheck.check(
                        self,
                        is_equal_approx(absf(first.y), 90.0) and is_equal_approx(absf(second.y), 90.0),
                        "%s ring has no non-polar antimeridian jump" % iso3
                ):
                    main.free()
                    return

    for iso3 in REGRESSION_ISO3:
        if not TestCheck.check(
                self,
                found_regression_ids.has(iso3),
                "regression country %s is present in the runtime map" % iso3
        ):
            main.free()
            return

    print("OK: all %d map rings triangulate and no ring crosses the antimeridian" % checked_rings)
    main.free()
    quit()
