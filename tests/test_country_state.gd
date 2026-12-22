extends SceneTree

const CountryState = preload("res://scripts/country_state.gd")
const TestCheck = preload("res://tests/test_check.gd")

const STATE_PATH := "res://data/countries_state.json"
const ROSTER_PATH := "res://data/world_countries.geojson"
const PROVINCE_INDEX_PATH := "res://data/provinces/index.json"


func _initialize() -> void:
    _run_test.call_deferred()


func _check(condition: bool, message: String) -> bool:
    return TestCheck.check(self, condition, message)


func _read_json(path: String):
    return JSON.parse_string(FileAccess.get_file_as_string(path))


## A valid document copied from the committed file, ready to be damaged on purpose.
func _base_document() -> Dictionary:
    var parsed = _read_json(STATE_PATH)
    return (parsed as Dictionary).duplicate(true)


func _run_test() -> void:
    # --- loading the committed file ----------------------------------------
    var states = CountryState.new()
    if not _check(states.load_file(), "the committed country state file loads (%s)" % [states.last_report]):
        return
    if not _check(bool(states.last_report.get("ok", false)), "the load report is ok"):
        return
    if not _check(states.schema_version == 1, "the schema version is 1 (%d)" % states.schema_version):
        return
    if not _check(states.country_count() == 177, "all 177 roster countries are present (%d)" % states.country_count()):
        return

    var roster = _read_json(ROSTER_PATH)
    if not _check(roster is Dictionary, "the roster file parses"):
        return
    var roster_tags: Array = []
    for feature in roster["features"]:
        roster_tags.append(str(feature["properties"]["iso3"]))
    roster_tags.sort()
    if not _check(states.tags() == roster_tags, "country tags match the map roster exactly"):
        return

    # --- data policy --------------------------------------------------------
    if not _check(states.data_policy.get("id", "") == "baseline_policy_v1", "the policy id is recorded"):
        return
    if not _check(states.data_policy.get("historical_claims") == false,
            "the file states that it makes no historical claims"):
        return
    if not _check((states.data_policy.get("rules", []) as Array).size() >= 5, "the policy records its rules"):
        return
    if not _check((states.data_policy.get("sources", []) as Array).size() >= 3, "the policy records its sources"):
        return

    # --- per-country ranges and provenance ---------------------------------
    for tag in states.tags():
        var stability := states.stability(tag)
        if not _check(stability >= 0.0 and stability <= 1.0, "%s stability in range (%s)" % [tag, stability]):
            return
        var war_support := states.war_support(tag)
        if not _check(war_support >= 0.0 and war_support <= 1.0, "%s war support in range" % tag):
            return
        var power := states.political_power(tag)
        if not _check(power >= 0.0 and power <= 2000.0, "%s political power in range" % tag):
            return
        var civilian := states.civilian_factories(tag)
        if not _check(civilian >= 1 and civilian <= 40, "%s civilian factories in range (%d)" % [tag, civilian]):
            return
        var military := states.military_factories(tag)
        if not _check(military >= 0 and military <= 20, "%s military factories in range" % tag):
            return
        var dockyards := states.dockyards(tag)
        if not _check(dockyards >= 0 and dockyards <= 20, "%s dockyards in range" % tag):
            return
        var manpower := states.manpower(tag)
        if not _check(manpower >= 10000 and manpower <= 10000000, "%s manpower in range (%d)" % [tag, manpower]):
            return
        var slots := states.research_slots(tag)
        if not _check(slots >= 1 and slots <= 6, "%s research slots in range" % tag):
            return
        if not _check(states.divisions(tag) >= 0 and states.divisions(tag) <= 2000, "%s divisions in range" % tag):
            return
        for resource_key in CountryState.RESOURCE_KEYS:
            var amount := states.resource(tag, resource_key)
            if not _check(amount >= 0 and amount <= 1000, "%s %s in range" % [tag, resource_key]):
                return
        for field in CountryState.PROVENANCE_FIELDS:
            if not _check(not states.provenance(tag, field).is_empty(), "%s has provenance for %s" % [tag, field]):
                return
        if not _check(states.government(tag) == null, "%s government is unknown, not invented" % tag):
            return

    # --- capitals ----------------------------------------------------------
    var province_index = _read_json(PROVINCE_INDEX_PATH)
    if not _check(province_index is Dictionary, "the province index parses"):
        return
    var provinces: Dictionary = province_index["provinces"]
    if not _check(states.capital_province("TUR") == "prv:cty:TUR:0051", "Turkey's capital is the Ankara province"):
        return
    if not _check(states.capital_province("CHE") == "prv:cty:CHE:0022", "Switzerland's capital is the Bern province"):
        return
    if not _check(states.capital_province("NLD") == "prv:cty:NLD:0004", "the Netherlands' capital is Noord-Holland"):
        return
    var with_capital := 0
    for tag in states.tags():
        var capital := states.capital_province(tag)
        if capital.is_empty():
            continue
        with_capital += 1
        if not _check(provinces.has(capital), "%s capital %s exists in the province index" % [tag, capital]):
            return
        if not _check(str(provinces[capital].get("country_id", "")) == "cty:%s" % tag,
                "%s capital belongs to %s" % [tag, tag]):
            return
    if not _check(with_capital == 3, "only the three countries with province data have a capital (%d)" % with_capital):
        return

    # --- accessors ---------------------------------------------------------
    if not _check(states.name_of("TUR") == "Turkey", "Turkey's name comes from the roster"):
        return
    if not _check(not states.continent_of("TUR").is_empty(), "Turkey's continent is present"):
        return
    if not _check(states.manpower("TUR") > 0, "Turkey has a derived manpower value"):
        return
    if not _check(states.provenance("TUR", "manpower").begins_with("derived:"),
            "Turkey's manpower is tagged as derived, not historical"):
        return
    if not _check(states.provenance("TUR", "stability").begins_with("placeholder:"),
            "stability is tagged as a placeholder"):
        return

    # Unknown tags must be safe, not crashing.
    if not _check(not states.has_country("ZZZ"), "an unknown tag is reported as absent"):
        return
    if not _check(states.record("ZZZ").is_empty(), "an unknown tag returns an empty record"):
        return
    if not _check(states.manpower("ZZZ") == 0 and states.name_of("ZZZ") == "" and states.capital_province("ZZZ") == "",
            "unknown tags return neutral values"):
        return

    # Records are copies: mutating one must not change the loaded data.
    var copy: Dictionary = states.record("TUR")
    copy["stability"] = 0.99
    if not _check(not is_equal_approx(states.stability("TUR"), 0.99), "record() returns a copy"):
        return

    # --- snapshot for the save system --------------------------------------
    var snapshot: Dictionary = states.to_dict()
    if not _check(int(snapshot.get("schema_version", 0)) == 1, "the snapshot carries the schema version"):
        return
    var snapshot_countries: Dictionary = snapshot["countries"]
    if not _check(snapshot_countries.size() == 177, "the snapshot covers every country"):
        return
    if not _check((snapshot_countries["TUR"] as Dictionary).has("stability")
            and (snapshot_countries["TUR"] as Dictionary).has("factories")
            and (snapshot_countries["TUR"] as Dictionary).has("manpower"),
            "the snapshot carries the mutable gameplay fields"):
        return

    # --- damaged payloads are rejected -------------------------------------
    var guarded = CountryState.new()
    if not _check(guarded.load_from_dict(_base_document()), "the base document loads in a fresh loader"):
        return

    var wrong_version := _base_document()
    wrong_version["schema_version"] = 2
    var unknown_key := _base_document()
    unknown_key["extra"] = true
    var missing_field := _base_document()
    (missing_field["countries"]["FRA"] as Dictionary).erase("manpower")
    var unknown_field := _base_document()
    (unknown_field["countries"]["FRA"] as Dictionary)["nukes"] = 3
    var out_of_range := _base_document()
    (out_of_range["countries"]["FRA"] as Dictionary)["stability"] = 1.7
    var non_numeric := _base_document()
    (non_numeric["countries"]["FRA"] as Dictionary)["manpower"] = "a lot"
    var fractional_integer := _base_document()
    (fractional_integer["countries"]["FRA"] as Dictionary)["manpower"] = 12345.5
    var bad_government := _base_document()
    (bad_government["countries"]["FRA"] as Dictionary)["government"] = "wizardry"
    var missing_provenance := _base_document()
    (missing_provenance["countries"]["FRA"] as Dictionary)["provenance"].erase("manpower")
    var claims_history := _base_document()
    claims_history["data_policy"]["historical_claims"] = true

    var damaged := {
        "unsupported schema version": wrong_version,
        "unexpected top-level key": unknown_key,
        "missing field": missing_field,
        "unknown field": unknown_field,
        "value out of range": out_of_range,
        "non-numeric value": non_numeric,
        "fractional integer field": fractional_integer,
        "invalid government": bad_government,
        "missing provenance": missing_provenance,
        "historical claims": claims_history,
    }
    for label in damaged:
        if not _check(not guarded.load_from_dict(damaged[label]), "rejected: %s" % label):
            return
    if not _check(guarded.country_count() == 177, "rejected payloads leave the loaded state intact"):
        return
    if not _check(not bool(guarded.last_report.get("ok", true)), "the last report says the load failed"):
        return
    if not _check(not (guarded.last_report.get("errors", []) as Array).is_empty(), "the report explains why"):
        return

    # A broken JSON text is rejected without crashing. Godot logs its own
    # "Parse JSON failed" line here on purpose; the test asserts the rejection.
    var broken = CountryState.new()
    if not _check(not broken.load_from_text("{not json"), "invalid JSON text is rejected"):
        return
    if not _check(broken.country_count() == 0, "a failed load leaves the loader empty"):
        return

    print("OK: country state loads 177 countries, enforces ranges and provenance, and rejects damaged payloads")
    quit()
