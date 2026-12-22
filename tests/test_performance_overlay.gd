extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    # Exercise only the overlay factory. Adding the full main scene would also
    # load and draw the world map, which is outside this test's responsibility.
    var main := MainScript.new()
    # A detached node reports is_processing() as false until process mode is set;
    # enable it explicitly so the assertions below test the production code only.
    main.set_process(true)

    # Release-like mode: no overlay, but frame processing must stay enabled so
    # future time progression and AI ticks keep running in exported builds.
    main.diagnostics_enabled = false
    main._create_performance_overlay()
    if not TestCheck.check(
            self,
            main.performance_overlay == null,
            "diagnostics disabled does not create the performance overlay"
    ):
        main.free()
        return
    if not TestCheck.check(
            self,
            main.is_processing(),
            "diagnostics disabled must not disable _process (gameplay tick)"
    ):
        main.free()
        return
    main._process(1.0)
    if not TestCheck.check(
            self,
            main.is_processing(),
            "_process without an overlay is a safe no-op and keeps processing enabled"
    ):
        main.free()
        return

    # Debug-like mode: overlay exists and reports the expected values.
    main.diagnostics_enabled = true
    main._create_performance_overlay()
    if not TestCheck.check(
            self,
            main.performance_overlay != null,
            "diagnostics enabled creates performance overlay label"
    ):
        main.free()
        return
    if not TestCheck.check(
            self,
            main.is_processing(),
            "diagnostics enabled keeps _process enabled"
    ):
        main.free()
        return
    var label: Label = main.performance_overlay
    if not TestCheck.check(self, label.text.contains("FPS:"), "performance overlay displays FPS"):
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

    main.free()
    print("OK: diagnostics overlay is opt-in and never disables frame processing")
    quit()
