extends SceneTree

const ProvinceData = preload("res://scripts/province_data.gd")
const GameState = preload("res://scripts/game_state.gd")
const TestCheck = preload("res://tests/test_check.gd")

const SAVE_PATH := "user://saves/test_slot.json"


func _initialize() -> void:
    _run_test.call_deferred()


func _run_test() -> void:
    var data := ProvinceData.new()
    if not TestCheck.check(self, data.load_index(), "province index loads"):
        return
    var valid_provinces := {}
    for province_id in data.province_records:
        valid_provinces[str(province_id)] = str(data.province_records[province_id].get("country_id", ""))
    var valid_countries := {}
    for iso3 in data.countries:
        valid_countries[data.get_country_id(iso3)] = str(iso3)

    var state := GameState.new()
    state.reset(data.province_records)
    if not TestCheck.check(
            self,
            state.province_owners.size() == 122,
            "every province gets an owner on reset (%d)" % state.province_owners.size()
    ):
        return
    if not TestCheck.check(
            self,
            state.get_province_owner("prv:cty:TUR:0001") == "cty:TUR",
            "a province starts owned by its parent country"
    ):
        return
    if not TestCheck.check(
            self,
            state.get_provinces_of_country("cty:TUR").size() == 81,
            "Turkey owns 81 provinces before any change"
    ):
        return

    # Ownership changes are validated against known identifiers.
    if not TestCheck.check(
            self,
            not state.set_province_owner("prv:cty:TUR:0001", "cty:NLD", {}, valid_countries),
            "an unknown province id is rejected"
    ):
        return
    if not TestCheck.check(
            self,
            not state.set_province_owner("prv:cty:TUR:0001", "cty:XXX", valid_provinces, valid_countries),
            "an unknown owner id is rejected"
    ):
        return
    if not TestCheck.check(
            self,
            state.get_province_owner("prv:cty:TUR:0001") == "cty:TUR",
            "a rejected change leaves the owner untouched"
    ):
        return
    if not TestCheck.check(
            self,
            state.set_province_owner("prv:cty:TUR:0001", "cty:NLD", valid_provinces, valid_countries),
            "a valid ownership change is accepted"
    ):
        return
    if not TestCheck.check(
            self,
            state.get_province_owner("prv:cty:TUR:0001") == "cty:NLD",
            "the ownership change is stored"
    ):
        return
    if not TestCheck.check(
            self,
            state.get_provinces_of_country("cty:NLD").size() == 16,
            "the new owner lists the captured province"
    ):
        return

    state.game_date = {"year": 1937, "month": 3, "day": 14}
    if not TestCheck.check(self, state.save_to(SAVE_PATH), "the game state saves"):
        return
    if not TestCheck.check(self, FileAccess.file_exists(SAVE_PATH), "the save file exists on disk"):
        return
    if not TestCheck.check(
            self,
            not FileAccess.file_exists(SAVE_PATH + ".tmp"),
            "the temporary save file is gone after an atomic write"
    ):
        return

    var restored := GameState.new()
    restored.reset(data.province_records)
    if not TestCheck.check(
            self,
            restored.load_from(SAVE_PATH, valid_provinces, valid_countries),
            "the game state loads"
    ):
        return
    if not TestCheck.check(
            self,
            restored.get_province_owner("prv:cty:TUR:0001") == "cty:NLD",
            "the loaded state keeps the ownership change"
    ):
        return
    if not TestCheck.check(
            self,
            int(restored.game_date["year"]) == 1937 and int(restored.game_date["day"]) == 14,
            "the loaded state keeps the game date"
    ):
        return
    if not TestCheck.check(
            self,
            restored.province_owners.size() == 122,
            "the loaded state covers every province"
    ):
        return
    if not TestCheck.check(
            self,
            restored.last_report["errors"].is_empty(),
            "a clean save loads without errors: %s" % str(restored.last_report["errors"])
    ):
        return

    # A save with unknown ids must report them and keep the state usable.
    var tampered := state.to_dict()
    tampered["province_owners"]["prv:cty:TUR:9999"] = "cty:TUR"
    tampered["province_owners"]["prv:cty:TUR:0002"] = "cty:ZZZ"
    var tampered_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    tampered_file.store_string(JSON.stringify(tampered))
    tampered_file.close()

    var tolerant := GameState.new()
    tolerant.reset(data.province_records)
    if not TestCheck.check(
            self,
            tolerant.load_from(SAVE_PATH, valid_provinces, valid_countries),
            "a save with unknown ids still loads the valid parts"
    ):
        return
    if not TestCheck.check(
            self,
            "prv:cty:TUR:9999" in tolerant.last_report["ignored_provinces"],
            "unknown province ids are reported"
    ):
        return
    if not TestCheck.check(
            self,
            not tolerant.last_report["ignored_owners"].is_empty(),
            "unknown owner ids are reported"
    ):
        return
    if not TestCheck.check(
            self,
            tolerant.get_province_owner("prv:cty:TUR:0002") == "cty:TUR",
            "a rejected owner falls back to the parent country"
    ):
        return

    # A future schema version must be refused instead of half-applied.
    var future := state.to_dict()
    future["schema_version"] = GameState.SCHEMA_VERSION + 1
    var future_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    future_file.store_string(JSON.stringify(future))
    future_file.close()
    var refusing := GameState.new()
    refusing.reset(data.province_records)
    refusing.load_from(SAVE_PATH, valid_provinces, valid_countries)
    if not TestCheck.check(
            self,
            not refusing.last_report["errors"].is_empty(),
            "an unsupported schema version is refused"
    ):
        return

    DirAccess.remove_absolute(SAVE_PATH)
    print("OK: ownership validated, saved, restored, and tampered saves reported")
    quit()
