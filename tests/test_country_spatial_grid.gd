extends SceneTree

const MainMap = preload("res://scripts/main.gd")
const TestCheck = preload("res://tests/test_check.gd")


func _initialize() -> void:
    var map = MainMap.new()

    # A shape ending exactly on longitude/latitude grid boundaries must be
    # registered on both sides of each maximum edge.
    map.country_shapes = [
        {"bounds": Rect2(Vector2(0.0, 0.0), Vector2(15.0, 15.0))}
    ]
    map._build_country_spatial_index()
    for cell_x in [12, 13]:
        for cell_y in [6, 7]:
            var key := map._spatial_cell_key(cell_x, cell_y)
            if not TestCheck.check(self, map.country_spatial_index.has(key), "tests/test_country_spatial_grid.gd: check 1"):
                return
            if not TestCheck.check(self, map.country_spatial_index[key].has(0), "tests/test_country_spatial_grid.gd: check 2"):
                return
    if not TestCheck.check(self, not map.country_spatial_index.has("11:6"), "tests/test_country_spatial_grid.gd: check 3"):
                return
    if not TestCheck.check(self, not map.country_spatial_index.has("12:5"), "tests/test_country_spatial_grid.gd: check 4"):
                return

    # World extrema clamp to the first and last supported cells.
    map.country_shapes = [
        {"bounds": Rect2(Vector2(-180.0, -90.0), Vector2(360.0, 180.0))}
    ]
    map._build_country_spatial_index()
    if not TestCheck.check(self, map.country_spatial_index.has("0:0"), "tests/test_country_spatial_grid.gd: check 5"):
                return
    if not TestCheck.check(self, map.country_spatial_index.has("24:12"), "tests/test_country_spatial_grid.gd: check 6"):
                return
    if not TestCheck.check(self, map.country_spatial_index["0:0"].has(0), "tests/test_country_spatial_grid.gd: check 7"):
                return
    if not TestCheck.check(self, map.country_spatial_index["24:12"].has(0), "tests/test_country_spatial_grid.gd: check 8"):
                return

    # Bounds extending beyond the world remain safely clamped.
    map.country_shapes = [
        {"bounds": Rect2(Vector2(-220.0, -120.0), Vector2(440.0, 240.0))}
    ]
    map._build_country_spatial_index()
    if not TestCheck.check(self, map.country_spatial_index.has("0:0"), "tests/test_country_spatial_grid.gd: check 9"):
                return
    if not TestCheck.check(self, map.country_spatial_index.has("24:12"), "tests/test_country_spatial_grid.gd: check 10"):
                return
    if not TestCheck.check(self, map.country_spatial_index.size() == 25 * 13, "tests/test_country_spatial_grid.gd: check 11"):
                return

    print("OK: spatial grid includes exact cell edges and clamps world bounds")
    map.free()
    quit()
