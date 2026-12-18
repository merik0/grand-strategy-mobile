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

    if OS.is_debug_build():
        if not TestCheck.check(
                self,
                main.performance_overlay != null,
                "debug build creates performance overlay label"
        ):
            main.free()
            return
        var label: Label = main.performance_overlay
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
                main.performance_overlay == null,
                "release build does not create performance overlay"
        ):
            main.free()
            return

    main.free()
    print("OK: debug-only performance overlay and release-build guard")
    quit()
