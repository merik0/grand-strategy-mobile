extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var narrow: Dictionary = Layout.country_info_layout(560.0, 1.0)
    if not TestCheck.check(self, not narrow["wide"], "narrow panel uses stacked metadata"):
        return
    if not TestCheck.check(self, narrow["name_width"] == 560.0, "narrow panel name uses full width"):
        return
    if not TestCheck.check(self, narrow["metadata_width"] == 0.0, "narrow panel metadata width is zero"):
        return

    var wide: Dictionary = Layout.country_info_layout(1100.0, 1.0)
    if not TestCheck.check(self, wide["wide"], "wide panel uses metadata columns"):
        return
    if not TestCheck.check(self, is_equal_approx(wide["name_width"], 682.0), "wide panel name width"):
        return
    if not TestCheck.check(self, is_equal_approx(wide["metadata_x"], 748.0), "wide panel metadata position"):
        return
    if not TestCheck.check(self, is_equal_approx(wide["metadata_width"], 352.0), "wide panel metadata width"):
        return
    if not TestCheck.check(self, is_equal_approx(wide["divider_x"], 738.0), "wide panel divider position"):
        return
    if not TestCheck.check(self, wide["name_width"] < wide["metadata_x"], "wide panel columns do not overlap"):
        return

    var scaled: Dictionary = Layout.country_info_layout(1100.0, 0.9)
    if not TestCheck.check(self, scaled["wide"], "scaled panel remains wide"):
        return
    if not TestCheck.check(self, is_equal_approx(scaled["divider_x"], 739.0), "scaled panel divider position"):
        return

    print("OK: country information panel adapts metadata columns to width and scale")
    quit()
