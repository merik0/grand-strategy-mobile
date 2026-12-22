extends RefCounted
## Game state: which country owns each province, plus the simulation date.
##
## Ownership lives here, never in the province geometry files, so a province can
## change hands without touching map data. Every write is validated against the
## known province and country identifiers.

const SCHEMA_VERSION := 1
const SAVE_DIR := "user://saves"
const SAVE_PATH := "user://saves/slot1.json"

var schema_version := SCHEMA_VERSION
var game_date := {"year": 1936, "month": 1, "day": 1}
## province id -> country id
var province_owners: Dictionary = {}
## Details of the last load or save, for the UI and for tests.
var last_report: Dictionary = {}


func reset(province_records: Dictionary) -> void:
    """Default every province to the owner of its parent country."""
    province_owners.clear()
    for province_id in province_records:
        var record: Dictionary = province_records[province_id]
        province_owners[str(province_id)] = str(record.get("country_id", ""))
    last_report = {"action": "reset", "provinces": province_owners.size()}


func get_province_owner(province_id: String) -> String:
    return str(province_owners.get(province_id, ""))


func set_province_owner(province_id: String, owner_id: String, valid_provinces: Dictionary, valid_countries: Dictionary) -> bool:
    if not valid_provinces.has(province_id):
        last_report = {"action": "set_owner", "error": "unknown province", "province_id": province_id}
        return false
    if not valid_countries.has(owner_id):
        last_report = {"action": "set_owner", "error": "unknown owner", "owner_id": owner_id}
        return false
    province_owners[province_id] = owner_id
    last_report = {"action": "set_owner", "province_id": province_id, "owner_id": owner_id}
    return true


func get_provinces_of_country(country_id: String) -> Array:
    var ids: Array = []
    for province_id in province_owners:
        if str(province_owners[province_id]) == country_id:
            ids.append(str(province_id))
    ids.sort()
    return ids


func owner_counts() -> Dictionary:
    var counts: Dictionary = {}
    for province_id in province_owners:
        var owner := str(province_owners[province_id])
        counts[owner] = int(counts.get(owner, 0)) + 1
    return counts


func to_dict() -> Dictionary:
    return {
        "schema_version": schema_version,
        "game_date": game_date.duplicate(),
        "province_owners": province_owners.duplicate(),
    }


func apply_dict(data: Dictionary, valid_provinces: Dictionary, valid_countries: Dictionary) -> Dictionary:
    """Replace the state from a save payload, reporting anything that was ignored."""
    var report := {
        "action": "load",
        "ignored_provinces": [],
        "ignored_owners": [],
        "errors": [],
    }
    var version := int(data.get("schema_version", 0))
    if version <= 0 or version > SCHEMA_VERSION:
        report["errors"].append("unsupported save schema version: %d" % version)
        last_report = report
        return report

    var date: Dictionary = data.get("game_date", {})
    game_date = {
        "year": int(date.get("year", game_date["year"])),
        "month": clampi(int(date.get("month", game_date["month"])), 1, 12),
        "day": clampi(int(date.get("day", game_date["day"])), 1, 31),
    }

    var owners: Dictionary = data.get("province_owners", {})
    province_owners.clear()
    for province_id in owners:
        var owner_id := str(owners[province_id])
        if not valid_provinces.has(str(province_id)):
            report["ignored_provinces"].append(str(province_id))
            continue
        if not valid_countries.has(owner_id):
            report["ignored_owners"].append("%s=%s" % [province_id, owner_id])
            continue
        province_owners[str(province_id)] = owner_id

    # Provinces missing from the save keep their parent country as owner.
    for province_id in valid_provinces:
        if not province_owners.has(str(province_id)):
            province_owners[str(province_id)] = str(valid_provinces[province_id])
            report["errors"].append("missing province restored to its parent country: %s" % province_id)

    report["loaded"] = province_owners.size()
    last_report = report
    return report


func save_to(path: String = SAVE_PATH) -> bool:
    var directory := path.get_base_dir()
    if not DirAccess.dir_exists_absolute(directory):
        var created := DirAccess.make_dir_recursive_absolute(directory)
        if created != OK:
            last_report = {"action": "save", "error": "could not create %s" % directory}
            return false

    var payload := JSON.stringify(to_dict())
    var temporary := path + ".tmp"
    var file := FileAccess.open(temporary, FileAccess.WRITE)
    if file == null:
        last_report = {"action": "save", "error": "could not write %s" % temporary}
        return false
    file.store_string(payload)
    file.flush()
    file.close()

    # Rename over the previous save so a power loss cannot leave a half-written slot.
    var directory_access := DirAccess.open(directory)
    if directory_access == null:
        last_report = {"action": "save", "error": "could not open %s" % directory}
        return false
    if directory_access.file_exists(path.get_file()):
        directory_access.remove(path.get_file())
    var renamed := directory_access.rename(temporary.get_file(), path.get_file())
    if renamed != OK:
        last_report = {"action": "save", "error": "could not replace %s" % path}
        return false

    last_report = {"action": "save", "path": path, "provinces": province_owners.size()}
    return true


func load_from(path: String = SAVE_PATH, valid_provinces: Dictionary = {}, valid_countries: Dictionary = {}) -> bool:
    if not FileAccess.file_exists(path):
        last_report = {"action": "load", "error": "no save file at %s" % path}
        return false
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        last_report = {"action": "load", "error": "could not open %s" % path}
        return false
    var parsed = JSON.parse_string(file.get_as_text())
    if not parsed is Dictionary:
        last_report = {"action": "load", "error": "save file is not valid JSON"}
        return false
    var report := apply_dict(parsed, valid_provinces, valid_countries)
    return report["errors"].is_empty() or not province_owners.is_empty()
