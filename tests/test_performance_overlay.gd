extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    # Exercise only the overlay factory. Adding the full main scene would also
    # load and draw the world map, which is outside this test's responsibility.
    var main := MainScript.new()
    main._create_performance_overlay()

    var overlay_layer := main.get_node_or_null("PerformanceOverlayLayer")
    if OS.is_debug_build():
        if not TestCheck.check(
                self,
                overlay_layer != null,
                "debug build creates performance overlay layer"
        ):
            main.free()
            return
        var label := main.get_node_or_null(
            "PerformanceOverlayLayer/PerformanceOverlayPanel/MarginContainer/PerformanceOverlay"
        ) as Label
        if not TestCheck.check(
                self,
                label != null,
                "debug build creates performance overlay label"
        ):
            main.free()
            return
        if not TestCheck.check(
                self,
                label.text.contains("FPS:"),
                "performance overlay displays FPS"
        ):
            main.free()
            return
        if not TestCheck.check(
                self,
                label.text.contains("Godot bellek:"),
                "performance overlay labels Godot memory"
        ):
            main.free()
            return
        if not TestCheck.check(
                self,
                label.text.contains("Nesneler:"),
                "performance overlay displays object count"
        ):
            main.free()
            return
    else:
        if not TestCheck.check(
                self,
                overlay_layer == null,
                "release build does not create performance overlay"
        ):
            main.free()
            return

    main.free()
    print("OK: debug-only performance overlay and release-build guard")
    quit()
