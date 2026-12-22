extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    var main := MainScript.new()
    root.add_child(main)
    await process_frame
    await process_frame

    if not TestCheck.check(self, main.province_layer != null, "province layer is available"):
        main.queue_free()
        return

    # The country map keeps its phone-tested limit.
    if not TestCheck.check(
            self,
            is_equal_approx(main._zoom_ceiling(1.0), 4.0),
            "country view ceiling stays at 4.0"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            is_equal_approx(main.MAX_ZOOM, 4.0),
            "the country zoom limit constant is unchanged"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            is_equal_approx(main._zoom_ceiling(main.PROVINCE_ZOOM_THRESHOLD), 8.0),
            "province view ceiling is 8.0"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            is_equal_approx(main._zoom_ceiling(50.0), 8.0),
            "an oversized zoom request is capped at the province ceiling"
    ):
        main.queue_free()
        return

    # Minimum zoom and the pinch/button path are unchanged.
    main._set_zoom(0.01)
    if not TestCheck.check(self, is_equal_approx(main.zoom_level, 0.65), "minimum zoom stays at 0.65"):
        main.queue_free()
        return
    main._set_zoom(99.0)
    if not TestCheck.check(self, is_equal_approx(main.zoom_level, 8.0), "maximum zoom reaches 8.0 in province view"):
        main.queue_free()
        return
    if not TestCheck.check(self, main._province_zoom_active(), "province view is active at 8.0"):
        main.queue_free()
        return

    # Repeated pinch-in steps must settle at the ceiling, not overshoot it.
    main._set_zoom(0.95)
    for _step in range(40):
        main._set_zoom(main.zoom_level * 1.2)
    if not TestCheck.check(
            self,
            is_equal_approx(main.zoom_level, 8.0),
            "40 pinch-in steps settle exactly at the province ceiling (%.3f)" % main.zoom_level
    ):
        main.queue_free()
        return

    # The zoom ceiling must fall back to 4.0 when province data is unavailable.
    var province_layer_backup = main.province_layer
    main.province_layer = null
    if not TestCheck.check(
            self,
            is_equal_approx(main._zoom_ceiling(9.0), 4.0),
            "without province data the ceiling falls back to 4.0"
    ):
        main.queue_free()
        return
    main._set_zoom(9.0)
    if not TestCheck.check(
            self,
            is_equal_approx(main.zoom_level, 4.0),
            "without province data zoom stops at 4.0"
    ):
        main.queue_free()
        return
    main.province_layer = province_layer_backup

    # Camera bounds: the world may not be panned off screen at province depth.
    main._set_zoom(8.0)
    main._pan_by(Vector2(1000000.0, 1000000.0))
    var viewport: Vector2 = main.get_viewport_rect().size
    var top_left: Vector2 = main._world_to_screen(-180.0, 90.0)
    var bottom_right: Vector2 = main._world_to_screen(180.0, -90.0)
    if not TestCheck.check(
            self,
            top_left.x <= 0.0 and top_left.y <= 0.0,
            "a huge pan still leaves the world covering the top-left corner"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            bottom_right.x >= viewport.x and bottom_right.y >= viewport.y,
            "a huge pan still leaves the world covering the bottom-right corner"
    ):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            main.camera_offset.is_finite(),
            "the camera offset stays finite after clamping"
    ):
        main.queue_free()
        return

    # Zooming out shrinks the world, so the clamped offset must follow.
    var wide_offset := main.camera_offset
    main._set_zoom(1.0)
    if not TestCheck.check(
            self,
            main.camera_offset.length() <= wide_offset.length(),
            "zooming out never pushes the camera further out"
    ):
        main.queue_free()
        return

    # At the default zoom the whole world fits, so panning stays free (unchanged).
    main._set_zoom(0.95)
    main.camera_offset = Vector2.ZERO
    main._pan_by(Vector2(200.0, 120.0))
    if not TestCheck.check(
            self,
            main.camera_offset.is_equal_approx(Vector2(200.0, 120.0)),
            "panning stays free at the default zoom"
    ):
        main.queue_free()
        return
    main.camera_offset = Vector2.ZERO

    # Province selection and centring still work at the deepest zoom.
    main._set_zoom(8.0)
    var layer = main.province_layer
    if not TestCheck.check(self, layer.ensure_country("TUR"), "Turkey bakes for the deep zoom test"):
        main.queue_free()
        return
    var province: Dictionary = layer.get_provinces("TUR")[0]
    var sample: Vector2 = province["sample_point"]
    var scale: float = main._map_scale()
    main.camera_offset = Vector2(-sample.x * scale, sample.y * scale)
    main.queue_redraw()
    await process_frame
    await process_frame

    var centred: Vector2 = main._world_to_screen(sample.x, sample.y)
    if not TestCheck.check(
            self,
            centred.distance_to(viewport * 0.5) < 0.5,
            "a province can be centred at 8x zoom (offset %.2f px)" % centred.distance_to(viewport * 0.5)
    ):
        main.queue_free()
        return
    var round_trip: Vector2 = main._screen_to_world(centred)
    if not TestCheck.check(
            self,
            round_trip.distance_to(sample) < 0.0001,
            "world/screen conversion round-trips at 8x zoom"
    ):
        main.queue_free()
        return

    main._select_at(centred)
    if not TestCheck.check(
            self,
            main.selected_province_id == str(province["id"]),
            "province selection works at 8x zoom (%s)" % main.selected_province_id
    ):
        main.queue_free()
        return

    # Panning by hand at 8x must move the map and keep selection consistent.
    var before: Vector2 = main.camera_offset
    main._pan_by(Vector2(60.0, -40.0))
    if not TestCheck.check(
            self,
            not main.camera_offset.is_equal_approx(before),
            "panning moves the camera at 8x zoom"
    ):
        main.queue_free()
        return
    var moved: Vector2 = main._world_to_screen(sample.x, sample.y)
    if not TestCheck.check(
            self,
            moved.distance_to(centred) > 10.0,
            "the map follows the pan at 8x zoom"
    ):
        main.queue_free()
        return
    main._select_at(moved)
    if not TestCheck.check(
            self,
            main.selected_province_id == str(province["id"]),
            "selection still resolves after panning at 8x zoom"
    ):
        main.queue_free()
        return

    # Culling and drawing must still produce provinces at the deepest zoom.
    var visible: Array = layer.visible_entries("TUR", main._map_scale(), main._world_to_screen(0.0, 0.0), Rect2(Vector2.ZERO, viewport))
    if not TestCheck.check(
            self,
            not visible.is_empty(),
            "provinces remain visible after deep zoom and panning"
    ):
        main.queue_free()
        return

    # Back to country view: the province layer is no longer active.
    main._set_zoom(1.0)
    if not TestCheck.check(self, not main._province_zoom_active(), "province view deactivates below the threshold"):
        main.queue_free()
        return
    if not TestCheck.check(
            self,
            is_equal_approx(main._zoom_ceiling(main.zoom_level), 4.0),
            "the ceiling returns to 4.0 after leaving province view"
    ):
        main.queue_free()
        return

    main.queue_free()
    print("OK: province zoom depth 8.0 with an unchanged 4.0 country limit, clamped camera and working selection")
    quit()
