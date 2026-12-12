extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var viewports := [
        Vector2(1280, 720),
        Vector2(960, 540),
        Vector2(800, 360),
        Vector2(2340, 1080)
    ]
    var safe_areas := [
        {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0},
        {"left": 24.0, "top": 0.0, "right": 24.0, "bottom": 12.0}
    ]

    for viewport in viewports:
        var scale := clampf(minf(viewport.x / 1280.0, viewport.y / 720.0), 0.85, 1.15)
        for safe in safe_areas:
            var layout: Dictionary = Layout.calculate(viewport, safe, scale, 58.0 * scale)
            var left := float(layout["left_margin"])
            var right := float(layout["right_margin"])
            var top := float(layout["top_margin"])
            var bottom := float(layout["bottom_margin"])
            var top_height := float(layout["top_height"])
            var bottom_y := float(layout["bottom_y"])
            var bottom_height := float(layout["bottom_height"])
            var zoom_in: Rect2 = layout["zoom_in_rect"]
            var zoom_out: Rect2 = layout["zoom_out_rect"]

            if not TestCheck.check(self, left >= float(safe["left"]) + 8.0 * scale, "tests/test_ui_layout.gd: check 1"):
                return
            if not TestCheck.check(self, right >= float(safe["right"]) + 8.0 * scale, "tests/test_ui_layout.gd: check 2"):
                return
            if not TestCheck.check(self, top >= float(safe["top"]) + 8.0 * scale, "tests/test_ui_layout.gd: check 3"):
                return
            if not TestCheck.check(self, bottom >= float(safe["bottom"]) + 8.0 * scale, "tests/test_ui_layout.gd: check 4"):
                return
            if not TestCheck.check(self, left + right < viewport.x, "tests/test_ui_layout.gd: check 5"):
                return
            if not TestCheck.check(self, top + top_height < bottom_y, "tests/test_ui_layout.gd: check 6"):
                return
            if not TestCheck.check(
                    self,
                    bottom_y + bottom_height < viewport.y - bottom
                        or is_equal_approx(bottom_y + bottom_height, viewport.y - bottom),
                    "bottom HUD panel stays within the safe bottom edge"
            ):
                return
            if not TestCheck.check(self, zoom_in.size.x >= 48.0 * 0.85, "tests/test_ui_layout.gd: check 8"):
                return
            if not TestCheck.check(self, zoom_in.position.x >= 0.0 and zoom_in.end.x <= viewport.x, "tests/test_ui_layout.gd: check 9"):
                return
            if not TestCheck.check(self, zoom_out.position.y >= top + top_height, "tests/test_ui_layout.gd: check 10"):
                return
            if not TestCheck.check(self, zoom_out.position.x >= 0.0 and zoom_out.end.x <= viewport.x, "tests/test_ui_layout.gd: check 11"):
                return
            if not TestCheck.check(self, zoom_in.end.y <= bottom_y, "tests/test_ui_layout.gd: check 12"):
                return

    print("OK: responsive HUD layout stays within landscape viewports and safe areas")
    quit()
