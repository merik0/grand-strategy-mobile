extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var narrow: Dictionary = Layout.country_info_layout(560.0, 1.0)
    if not TestCheck.check(self, not narrow["wide"], "tests/test_country_info_layout.gd: check 1"):
                return
    if not TestCheck.check(self, narrow["name_width"] == 560.0, "tests/test_country_info_layout.gd: check 2"):
                return
    if not TestCheck.check(self, narrow["metadata_width"] == 0.0, "tests/test_country_info_layout.gd: check 3"):
                return

    var wide: Dictionary = Layout.country_info_layout(1100.0, 1.0)
    if not TestCheck.check(self, wide["wide"], "tests/test_country_info_layout.gd: check 4"):
                return
    if not TestCheck.check(self, is_equal_approx(wide["name_width"], 682.0), "tests/test_country_info_layout.gd: check 5"):
                return
    if not TestCheck.check(self, is_equal_approx(wide["metadata_x"], 748.0), "tests/test_country_info_layout.gd: check 6"):
                return
    if not TestCheck.check(self, is_equal_approx(wide["metadata_width"], 352.0), "tests/test_country_info_layout.gd: check 7"):
                return
    if not TestCheck.check(self, is_equal_approx(wide["divider_x"], 738.0), "tests/test_country_info_layout.gd: check 8"):
                return
    if not TestCheck.check(self, wide["name_width"] < wide["metadata_x"], "tests/test_country_info_layout.gd: check 9"):
                return

    var scaled: Dictionary = Layout.country_info_layout(1100.0, 0.9)
    if not TestCheck.check(self, scaled["wide"], "tests/test_country_info_layout.gd: check 10"):
                return
    if not TestCheck.check(self, is_equal_approx(scaled["divider_x"], 739.0), "tests/test_country_info_layout.gd: check 11"):
                return

    print("OK: country information panel adapts metadata columns to width and scale")
    quit()
