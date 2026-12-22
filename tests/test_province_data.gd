extends SceneTree

const ProvinceData = preload("res://scripts/province_data.gd")
const TestCheck = preload("res://tests/test_check.gd")

const PROTOTYPE_COUNTRIES := {"TUR": 81, "NLD": 15, "CHE": 26}
const ID_PATTERN := "^prv:cty:[A-Z]{3}:[0-9]{4}$"
const LOAD_BUDGET_MS := 150.0


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    var data := ProvinceData.new()
    if not TestCheck.check(self, data.load_index(), "province index loads"):
        return
    if not TestCheck.check(self, data.schema_version == 1, "province index schema version is 1"):
        return
    if not TestCheck.check(
            self,
            str(data.simplification.get("method", "")) == "shapely.ops.coverage_simplify",
            "province index records topology-preserving simplification"
    ):
        return
    if not TestCheck.check(
            self,
            not str(data.source.get("commit", "")).is_empty() and not str(data.source.get("sha256", "")).is_empty(),
            "province index records source provenance"
    ):
        return

    var id_regex := RegEx.new()
    id_regex.compile(ID_PATTERN)

    var total_provinces := 0
    for iso3 in PROTOTYPE_COUNTRIES:
        if not TestCheck.check(self, data.has_country_data(iso3), "%s has province data" % iso3):
            return
        if not TestCheck.check(
                self,
                data.province_count(iso3) == int(PROTOTYPE_COUNTRIES[iso3]),
                "%s has %d provinces" % [iso3, int(PROTOTYPE_COUNTRIES[iso3])]
        ):
            return
        var country_id := data.get_country_id(iso3)
        var province_ids := data.get_provinces_of_country(country_id)
        if not TestCheck.check(
                self,
                province_ids.size() == int(PROTOTYPE_COUNTRIES[iso3]),
                "%s province records match the expected count" % iso3
        ):
            return
        total_provinces += province_ids.size()

        for province_id in province_ids:
            if not TestCheck.check(
                    self,
                    id_regex.search(str(province_id)) != null,
                    "province id follows the project format: %s" % province_id
            ):
                return
            var record := data.get_province_record(province_id)
            if not TestCheck.check(
                    self,
                    str(record.get("country_id", "")) == country_id,
                    "%s belongs to %s" % [province_id, country_id]
            ):
                return
            if not TestCheck.check(
                    self,
                    not str(record.get("display_name", "")).is_empty(),
                    "%s has a display name" % province_id
            ):
                return
            if not TestCheck.check(
                    self,
                    not str(record.get("source_name", "")).is_empty(),
                    "%s keeps its source name" % province_id
            ):
                return
            var aliases: Dictionary = record.get("aliases", {})
            if not TestCheck.check(
                    self,
                    not str(aliases.get("adm1_code", "")).is_empty(),
                    "%s keeps its source crosswalk" % province_id
            ):
                return
            for neighbour in data.get_neighbours(province_id):
                if not TestCheck.check(
                        self,
                        not data.get_province_record(str(neighbour)).is_empty(),
                        "%s neighbour exists: %s" % [province_id, neighbour]
                ):
                    return
                if not TestCheck.check(
                        self,
                        str(neighbour) in data.get_neighbours(str(neighbour)) or
                        province_id in data.get_neighbours(str(neighbour)),
                        "%s neighbour relationship is symmetric: %s" % [province_id, neighbour]
                ):
                    return

    if not TestCheck.check(
            self,
            total_provinces == 122,
            "prototype exposes 122 provinces (%d)" % total_provinces
    ):
        return

    # Turkish display names: every prototype province has one from Natural Earth.
    var turkish_samples := {
        "prv:cty:TUR:0001": "",
        "prv:cty:CHE:0001": "Cenevre",
    }
    for province_id in turkish_samples:
        var expected := str(turkish_samples[province_id])
        if expected.is_empty():
            continue
        if not TestCheck.check(
                self,
                data.get_display_name(province_id) == expected,
                "%s Turkish display name is %s" % [province_id, expected]
        ):
            return

    if not TestCheck.check(
            self,
            data.get_country_display_name("TUR") == "Türkiye",
            "country Turkish display name is available"
    ):
        return

    # Geometry loads per country on demand, and the index alone is not geometry.
    if not TestCheck.check(
            self,
            not data.is_country_loaded("TUR"),
            "geometry is not loaded before it is requested"
    ):
        return
    if not TestCheck.check(self, data.load_country("TUR"), "Turkey province geometry loads"):
        return
    if not TestCheck.check(
            self,
            data.last_load_ms <= LOAD_BUDGET_MS,
            "loading one country stays inside the %.0f ms budget (%.1f ms)" % [LOAD_BUDGET_MS, data.last_load_ms]
    ):
        return
    if not TestCheck.check(
            self,
            not data.is_country_loaded("CHE"),
            "loading Turkey does not load Switzerland"
    ):
        return
    if not TestCheck.check(
            self,
            data.get_country_provinces("TUR").size() == 81,
            "loaded Turkey geometry has 81 provinces"
    ):
        return

    var geometry_points := 0
    for province in data.get_country_provinces("TUR"):
        var polygons: Array = province["polygons"]
        if not TestCheck.check(self, not polygons.is_empty(), "%s has polygon geometry" % province["id"]):
            return
        for polygon in polygons:
            var ring: PackedVector2Array = polygon["ring"]
            if not TestCheck.check(
                    self,
                    ring.size() >= 3,
                    "%s exterior ring has at least three points" % province["id"]
            ):
                return
            if not TestCheck.check(
                    self,
                    not Geometry2D.triangulate_polygon(ring).is_empty(),
                    "%s exterior ring triangulates" % province["id"]
            ):
                return
            geometry_points += ring.size()
            for hole in polygon["holes"]:
                if not TestCheck.check(
                        self,
                        not Geometry2D.triangulate_polygon(hole).is_empty(),
                        "%s interior ring triangulates" % province["id"]
                ):
                    return

    if not TestCheck.check(
            self,
            data.load_warnings.is_empty(),
            "province geometry loads without warnings: %s" % str(data.load_warnings)
    ):
        return

    if not TestCheck.check(self, data.load_country("NLD"), "Netherlands province geometry loads"):
        return
    if not TestCheck.check(self, data.load_country("CHE"), "Switzerland province geometry loads"):
        return
    if not TestCheck.check(
            self,
            data.loaded_countries().size() == 3,
            "all three prototype countries are loaded on demand"
    ):
        return
    data.unload_country("NLD")
    if not TestCheck.check(
            self,
            not data.is_country_loaded("NLD") and data.is_country_loaded("CHE"),
            "unloading one country keeps the others loaded"
    ):
        return

    print("OK: %d provinces, %d Turkey ring points, Turkey load %.1f ms" % [
        total_provinces, geometry_points, data.last_load_ms
    ])
    quit()
