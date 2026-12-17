extends SceneTree

const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var main_script = load("res://scripts/main.gd")
    if not TestCheck.check(self, main_script != null, "main.gd must load before spatial-grid test"):
        return
    if not TestCheck.check(self, main_script.can_instantiate(), "main.gd must be instantiable before spatial-grid test"):
        return

    var map = main_script.new()
    map.country_shapes.assign([
        {"bounds": Rect2(Vector2(0.0, 0.0), Vector2(15.0, 15.0))}
    ])
    map._build_country_spatial_index()
    for cell_x in [12, 13]:
        for cell_y in [6, 7]:
            var key: String = map._spatial_cell_key(cell_x, cell_y)
            if not TestCheck.check(self, map.country_spatial_index.has(key), "spatial grid contains boundary cell"):
                return
            if not TestCheck.check(self, map.country_spatial_index[key].has(0), "boundary cell references country"):
                return
    if not TestCheck.check(self, not map.country_spatial_index.has("11:6"), "spatial grid excludes cell left of bounds"):
        return
    if not TestCheck.check(self, not map.country_spatial_index.has("12:5"), "spatial grid excludes cell above bounds"):
        return

    map.country_shapes.assign([
        {"bounds": Rect2(Vector2(-180.0, -90.0), Vector2(360.0, 180.0))}
    ])
    map._build_country_spatial_index()
    if not TestCheck.check(self, map.country_spatial_index.has("0:0"), "spatial grid includes first world cell"):
        return
    if not TestCheck.check(self, map.country_spatial_index.has("24:12"), "spatial grid includes last world cell"):
        return
    if not TestCheck.check(self, map.country_spatial_index["0:0"].has(0), "first world cell references country"):
        return
    if not TestCheck.check(self, map.country_spatial_index["24:12"].has(0), "last world cell references country"):
        return

    map.country_shapes.assign([
        {"bounds": Rect2(Vector2(-220.0, -120.0), Vector2(440.0, 240.0))}
    ])
    map._build_country_spatial_index()
    if not TestCheck.check(self, map.country_spatial_index.has("0:0"), "out-of-world bounds clamp to first cell"):
        return
    if not TestCheck.check(self, map.country_spatial_index.has("24:12"), "out-of-world bounds clamp to last cell"):
        return
    if not TestCheck.check(self, map.country_spatial_index.size() == 25 * 13, "clamped bounds cover expected grid cells"):
        return

    print("OK: spatial grid includes exact cell edges and clamps world bounds")
    map.free()
    quit()
