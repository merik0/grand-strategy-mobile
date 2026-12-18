extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var main := MainScript.new()
    root.add_child(main)

    var overlay_layer := main.get_node_or_null("PerformanceOverlayLayer")
    if OS.is_debug_build():
        if not TestCheck.check(
                self,
                overlay_layer != null,
                "debug build creates performance overlay layer"
        ):
            return
        var label := main.get_node_or_null(
            "PerformanceOverlayLayer/PerformanceOverlayPanel/MarginContainer/PerformanceOverlay"
        ) as Label
        if not TestCheck.check(
                self,
                label != null,
                "debug build creates performance overlay label"
        ):
            return
        if not TestCheck.check(
                self,
                label.text.contains("FPS:"),
                "performance overlay displays FPS"
        ):
            return
        if not TestCheck.check(
                self,
                label.text.contains("Godot bellek:"),
                "performance overlay labels Godot memory"
        ):
            return
        if not TestCheck.check(
                self,
                label.text.contains("Nesneler:"),
                "performance overlay displays object count"
        ):
            return
    else:
        if not TestCheck.check(
                self,
                overlay_layer == null,
                "release build does not create performance overlay"
        ):
            return

    main.free()
    print("OK: debug-only performance overlay and release-build guard")
    quit()
