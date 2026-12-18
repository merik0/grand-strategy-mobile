extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var main := MainScript.new()
    var segments := PackedVector2Array()
    var closed_outline := PackedVector2Array([
        Vector2(0.0, 0.0),
        Vector2(10.0, 0.0),
        Vector2(10.0, 10.0),
        Vector2(0.0, 0.0),
    ])

    main._append_outline_segments(segments, closed_outline)
    if not TestCheck.check(
            self,
            segments.size() == 6,
            "closed outline becomes three independent line segments"
    ):
        main.free()
        return
    if not TestCheck.check(
            self,
            segments[0] == Vector2(0.0, 0.0)
            and segments[1] == Vector2(10.0, 0.0)
            and segments[2] == Vector2(10.0, 0.0)
            and segments[3] == Vector2(10.0, 10.0)
            and segments[4] == Vector2(10.0, 10.0)
            and segments[5] == Vector2(0.0, 0.0),
            "batched segments preserve original outline order and closure"
    ):
        main.free()
        return

    main._append_outline_segments(segments, PackedVector2Array())
    if not TestCheck.check(
            self,
            segments.size() == 6,
            "empty outline adds no line segments"
    ):
        main.free()
        return

    print("OK: country outline segments can be safely batched")
    main.free()
    quit()
