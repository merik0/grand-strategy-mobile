extends SceneTree

const Layout = preload("res://scripts/ui_layout.gd")


func _initialize() -> void:
    var narrow: Dictionary = Layout.country_info_layout(560.0, 1.0)
    assert(not narrow["wide"])
    assert(narrow["name_width"] == 560.0)
    assert(narrow["metadata_width"] == 0.0)

    var wide: Dictionary = Layout.country_info_layout(1100.0, 1.0)
    assert(wide["wide"])
    assert(is_equal_approx(wide["name_width"], 682.0))
    assert(is_equal_approx(wide["metadata_x"], 748.0))
    assert(is_equal_approx(wide["metadata_width"], 352.0))
    assert(is_equal_approx(wide["divider_x"], 738.0))
    assert(wide["name_width"] < wide["metadata_x"])

    var scaled: Dictionary = Layout.country_info_layout(1100.0, 0.9)
    assert(scaled["wide"])
    assert(is_equal_approx(scaled["divider_x"], 739.0))

    print("OK: country information panel adapts metadata columns to width and scale")
    quit()
