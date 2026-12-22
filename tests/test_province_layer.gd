extends SceneTree

const ProvinceData = preload("res://scripts/province_data.gd")
const ProvinceLayer = preload("res://scripts/province_layer.gd")
const TestCheck = preload("res://tests/test_check.gd")

const COUNTRIES := ["TUR", "NLD", "CHE"]


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    var data := ProvinceData.new()
    if not TestCheck.check(self, data.load_index(), "province index loads"):
        return
    var layer := ProvinceLayer.new(data)
    if not TestCheck.check(
            self,
            is_equal_approx(layer.PROVINCE_ZOOM_THRESHOLD, 2.0),
            "province zoom threshold is 2.0"
    ):
        return

    if not TestCheck.check(self, layer.ensure_country("TUR"), "Turkey bakes into meshes"):
        return
    if not TestCheck.check(self, layer.is_prepared("TUR"), "Turkey is reported as prepared"):
        return
    if not TestCheck.check(
            self,
            not layer.is_prepared("CHE"),
            "baking one country does not bake another"
    ):
        return
    if not TestCheck.check(
            self,
            layer.triangle_count("TUR") >= 81,
            "Turkey baked at least one triangle per province (%d)" % layer.triangle_count("TUR")
    ):
        return
    if not TestCheck.check(self, layer.warnings.is_empty(), "baking reported no warnings: %s" % str(layer.warnings)):
        return

    for iso3 in COUNTRIES:
        if not TestCheck.check(self, layer.ensure_country(iso3), "%s bakes into meshes" % iso3):
            return

    for iso3 in COUNTRIES:
        var counts: Dictionary = layer.border_segment_counts(iso3)
        if not TestCheck.check(
                self,
                int(counts["internal"]) > 0,
                "%s has internal province borders (%d segments)" % [iso3, int(counts["internal"])]
        ):
            return
        if not TestCheck.check(
                self,
                int(counts["outline"]) > 0,
                "%s has an outer boundary (%d segments)" % [iso3, int(counts["outline"])]
        ):
            return
        for entry in layer.get_provinces(iso3):
            if not TestCheck.check(
                    self,
                    entry["mesh"] != null and int(entry["triangle_count"]) > 0,
                    "%s has a baked fill mesh" % entry["id"]
            ):
                return
            if not TestCheck.check(
                    self,
                    entry["sample_point"] != Vector2.ZERO,
                    "%s has an interior sample point" % entry["id"]
            ):
                return

    # Every province must be pickable at a point that is genuinely inside it.
    var checked_picks := 0
    for iso3 in COUNTRIES:
        for entry in layer.get_provinces(iso3):
            var picked: String = layer.pick(entry["sample_point"])
            if not TestCheck.check(
                    self,
                    picked == str(entry["id"]),
                    "%s is selected at its own interior point (got '%s')" % [entry["id"], picked]
            ):
                return
            checked_picks += 1

    if not TestCheck.check(
            self,
            checked_picks == 122,
            "all 122 provinces are pickable (%d checked)" % checked_picks
    ):
        return

    # A point in the Mediterranean must not select a province.
    if not TestCheck.check(
            self,
            layer.pick(Vector2(25.0, 34.5)).is_empty(),
            "open sea selects no province"
    ):
        return

    # Every baked fill is a real mesh surface, not an empty placeholder.
    var mesh_vertices := 0
    for iso3 in COUNTRIES:
        for entry in layer.get_provinces(iso3):
            var mesh: ArrayMesh = entry["mesh"]
            if not TestCheck.check(self, mesh.get_surface_count() == 1, "%s mesh has one surface" % entry["id"]):
                return
            var arrays := mesh.surface_get_arrays(0)
            mesh_vertices += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()

    # Culling: a small viewport must draw fewer provinces than the whole country.
    var world_view := Rect2(Vector2(-10000, -10000), Vector2(20000, 20000))
    var whole: Array = layer.visible_entries("TUR", 10.0, Vector2.ZERO, world_view)
    var tiny: Array = layer.visible_entries("TUR", 10.0, Vector2.ZERO, Rect2(Vector2.ZERO, Vector2(10, 10)))
    if not TestCheck.check(self, whole.size() == 81, "a full viewport keeps all 81 Turkish provinces (%d)" % whole.size()):
        return
    if not TestCheck.check(self, tiny.size() < whole.size(), "a small viewport culls provinces (%d)" % tiny.size()):
        return

    # The real draw path runs inside _draw() on a canvas node.
    var canvas := _TestCanvas.new()
    canvas.layer = layer
    canvas.viewport_rect = world_view
    canvas.selected = "prv:cty:CHE:0001"
    root.add_child(canvas)
    canvas.queue_redraw()
    await process_frame
    await process_frame
    if not TestCheck.check(self, canvas.drawn == 122, "the draw path renders 122 provinces (%d)" % canvas.drawn):
        canvas.queue_free()
        return
    if not TestCheck.check(self, canvas.errors.is_empty(), "the draw path reported no errors: %s" % str(canvas.errors)):
        canvas.queue_free()
        return
    canvas.queue_free()

    print("OK: 122 province meshes, %d mesh vertices, %d Turkish triangles, %d pick checks" % [
        mesh_vertices, layer.triangle_count("TUR"), checked_picks
    ])
    quit()


func _fill(_province_id: String) -> Color:
    return Color(0.4, 0.4, 0.4, 1.0)


class _TestCanvas:
    extends Node2D

    var layer
    var viewport_rect := Rect2()
    var selected := ""
    var drawn := -1
    var errors: Array[String] = []

    func _draw() -> void:
        if layer == null:
            return
        if not layer.is_prepared("TUR"):
            errors.append("layer not prepared before drawing")
        drawn = layer.draw_visible(
            self, 10.0, Vector2.ZERO, viewport_rect, selected, Callable(_fill), 1.2
        )
        if not selected.is_empty() and not layer.draw_selection(self, selected, 10.0):
            errors.append("selection outline was not drawn")

    func _fill(_province_id: String) -> Color:
        return Color(0.4, 0.4, 0.4, 1.0)
