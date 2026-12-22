extends RefCounted
## Country state: one validated record per roster country.
##
## Read-only in this task group. It loads, validates and exposes the data so
## later systems can read it; gameplay mutation (B) and saving (A3) are separate
## task groups with their own tests. Nothing here writes to disk.
##
## The data policy lives in the JSON file itself (`data_policy`): no field is a
## 1936 historical figure. Derived fields carry a `derived:` provenance tag and
## placeholders carry `placeholder:`, so a caller can always tell what a number
## means. `tools/validate_country_state.py` is the authority for the schema; the
## checks below are a runtime guard so a damaged or edited file cannot load.

const DATA_PATH := "res://data/countries_state.json"
const SUPPORTED_SCHEMA_VERSION := 1

const COUNTRY_KEYS: Array[String] = [
    "tag",
    "name",
    "continent",
    "capital_province",
    "government",
    "stability",
    "war_support",
    "political_power",
    "factories",
    "resources",
    "manpower",
    "research",
    "army",
    "provenance",
]
const FACTORY_KEYS: Array[String] = ["civilian", "military", "dockyards"]
const RESEARCH_KEYS: Array[String] = ["slots"]
const ARMY_KEYS: Array[String] = ["divisions", "equipment"]
const RESOURCE_KEYS: Array[String] = ["oil", "steel", "aluminium", "rubber", "tungsten", "chromium"]
const PROVENANCE_FIELDS: Array[String] = [
    "tag",
    "name",
    "continent",
    "capital_province",
    "government",
    "stability",
    "war_support",
    "political_power",
    "factories.civilian",
    "factories.military",
    "factories.dockyards",
    "resources",
    "manpower",
    "research.slots",
    "army.divisions",
    "army.equipment",
]
const GOVERNMENTS: Array[String] = ["republic", "monarchy", "democracy", "authoritarian", "communist", "fascist"]

## field -> [minimum, maximum, must be a whole number]
const RANGES := {
    "stability": [0.0, 1.0, false],
    "war_support": [0.0, 1.0, false],
    "political_power": [0.0, 2000.0, false],
    "factories.civilian": [1.0, 40.0, true],
    "factories.military": [0.0, 20.0, true],
    "factories.dockyards": [0.0, 20.0, true],
    "resources": [0.0, 1000.0, true],
    "manpower": [10000.0, 10000000.0, true],
    "research.slots": [1.0, 6.0, true],
    "army.divisions": [0.0, 2000.0, true],
    "army.equipment": [0.0, 1000000.0, true],
}

var schema_version := 0
var data_policy: Dictionary = {}
## tag -> validated record
var states: Dictionary = {}
## Details of the last load, for the UI and for tests.
var last_report: Dictionary = {}


func load_file(path: String = DATA_PATH) -> bool:
    if not FileAccess.file_exists(path):
        last_report = {"ok": false, "errors": ["no country state file at %s" % path]}
        return false
    var text := FileAccess.get_file_as_string(path)
    return load_from_text(text)


func load_from_text(text: String) -> bool:
    var parsed = JSON.parse_string(text)
    if not parsed is Dictionary:
        last_report = {"ok": false, "errors": ["country state is not valid JSON"]}
        return false
    return load_from_dict(parsed)


func load_from_dict(document: Dictionary) -> bool:
    var errors: Array[String] = []
    var expected_keys: Array[String] = ["schema_version", "data_policy", "countries"]
    for key in document.keys():
        if not expected_keys.has(str(key)):
            errors.append("unexpected top-level key: %s" % key)
    for key in expected_keys:
        if not document.has(key):
            errors.append("missing top-level key: %s" % key)
    if not errors.is_empty():
        last_report = {"ok": false, "errors": errors}
        return false

    var version := int(document["schema_version"])
    if version != SUPPORTED_SCHEMA_VERSION:
        last_report = {
            "ok": false,
            "errors": ["unsupported country state schema version: %d" % version],
        }
        return false

    var policy = document["data_policy"]
    if not policy is Dictionary:
        last_report = {"ok": false, "errors": ["data_policy must be an object"]}
        return false
    if bool(policy.get("historical_claims", true)):
        errors.append("data_policy.historical_claims must be false")

    var countries = document["countries"]
    if not countries is Dictionary:
        last_report = {"ok": false, "errors": ["countries must be an object"]}
        return false

    var validated: Dictionary = {}
    for tag in countries.keys():
        var record = countries[tag]
        var label := str(tag)
        if not record is Dictionary:
            errors.append("%s: entry must be an object" % label)
            continue
        _validate_record(label, record, errors)
        validated[label] = record

    if not errors.is_empty():
        # A damaged file must not half-load: keep the previous state untouched.
        last_report = {"ok": false, "errors": errors}
        return false

    schema_version = version
    data_policy = policy
    states = validated
    last_report = {"ok": true, "countries": states.size(), "policy": str(policy.get("id", ""))}
    return true


func _validate_record(label: String, record: Dictionary, errors: Array[String]) -> void:
    for key in record.keys():
        if not COUNTRY_KEYS.has(str(key)):
            errors.append("%s: unknown field %s" % [label, key])
    for key in COUNTRY_KEYS:
        if not record.has(key):
            errors.append("%s: missing field %s" % [label, key])
    if str(record.get("tag", "")) != label:
        errors.append("%s: tag field must equal its key" % label)
    for text_field in ["name", "continent"]:
        var value = record.get(text_field)
        if not value is String or str(value).is_empty():
            errors.append("%s: %s must be a non-empty string" % [label, text_field])

    var capital = record.get("capital_province")
    if capital != null and not capital is String:
        errors.append("%s: capital_province must be a string or null" % label)
    var government = record.get("government")
    if government != null and not GOVERNMENTS.has(str(government)):
        errors.append("%s: government %s is not allowed" % [label, government])

    for field in ["stability", "war_support", "political_power", "manpower"]:
        _validate_number(label, field, record.get(field), errors)
    for group in ["factories", "resources", "research", "army"]:
        var nested = record.get(group)
        if not nested is Dictionary:
            errors.append("%s: %s must be an object" % [label, group])
            continue
        var expected: Array[String] = []
        if group == "factories":
            expected = FACTORY_KEYS
        elif group == "resources":
            expected = RESOURCE_KEYS
        elif group == "research":
            expected = RESEARCH_KEYS
        else:
            expected = ARMY_KEYS
        for key in nested.keys():
            if not expected.has(str(key)):
                errors.append("%s: unknown field %s.%s" % [label, group, key])
        for key in expected:
            if not nested.has(key):
                errors.append("%s: missing field %s.%s" % [label, group, key])
                continue
            var path := "%s.%s" % [group, key]
            var range_key := "resources" if group == "resources" else path
            _validate_number(label, range_key, nested[key], errors)

    var provenance = record.get("provenance")
    if not provenance is Dictionary:
        errors.append("%s: provenance must be an object" % label)
        return
    for field in PROVENANCE_FIELDS:
        if not provenance.has(field):
            errors.append("%s: missing provenance for %s" % [label, field])
            continue
        var value = provenance[field]
        if not value is String or str(value).is_empty():
            errors.append("%s: provenance for %s must be a non-empty string" % [label, field])


func _validate_number(label: String, field: String, value, errors: Array[String]) -> void:
    if not RANGES.has(field):
        errors.append("%s: no range defined for %s" % [label, field])
        return
    var bounds: Array = RANGES[field]
    if value == null or not (value is float or value is int) or value is bool:
        errors.append("%s: %s must be numeric" % [label, field])
        return
    var number := float(value)
    if number < float(bounds[0]) or number > float(bounds[1]):
        errors.append("%s: %s=%s outside %s..%s" % [label, field, number, bounds[0], bounds[1]])
    if bool(bounds[2]) and number != floor(number):
        errors.append("%s: %s must be a whole number" % [label, field])


func has_country(tag: String) -> bool:
    return states.has(tag)


func country_count() -> int:
    return states.size()


func tags() -> Array:
    var keys := states.keys()
    keys.sort()
    return keys


## A copy, so callers cannot mutate the loaded data by accident.
func record(tag: String) -> Dictionary:
    if not states.has(tag):
        return {}
    return (states[tag] as Dictionary).duplicate(true)


func name_of(tag: String) -> String:
    return str(_field(tag, "name", ""))


func continent_of(tag: String) -> String:
    return str(_field(tag, "continent", ""))


func capital_province(tag: String) -> String:
    var value = _field(tag, "capital_province", null)
    return "" if value == null else str(value)


func government(tag: String) -> Variant:
    return _field(tag, "government", null)


func stability(tag: String) -> float:
    return float(_field(tag, "stability", 0.0))


func war_support(tag: String) -> float:
    return float(_field(tag, "war_support", 0.0))


func political_power(tag: String) -> float:
    return float(_field(tag, "political_power", 0.0))


func factories(tag: String) -> Dictionary:
    var value = _field(tag, "factories", {})
    return (value as Dictionary).duplicate() if value is Dictionary else {}


func civilian_factories(tag: String) -> int:
    return int(factories(tag).get("civilian", 0))


func military_factories(tag: String) -> int:
    return int(factories(tag).get("military", 0))


func dockyards(tag: String) -> int:
    return int(factories(tag).get("dockyards", 0))


func resource(tag: String, key: String) -> int:
    var value = _field(tag, "resources", {})
    if not value is Dictionary:
        return 0
    return int((value as Dictionary).get(key, 0))


func manpower(tag: String) -> int:
    return int(_field(tag, "manpower", 0))


func research_slots(tag: String) -> int:
    var value = _field(tag, "research", {})
    if not value is Dictionary:
        return 0
    return int((value as Dictionary).get("slots", 0))


func divisions(tag: String) -> int:
    var value = _field(tag, "army", {})
    if not value is Dictionary:
        return 0
    return int((value as Dictionary).get("divisions", 0))


func equipment(tag: String) -> int:
    var value = _field(tag, "army", {})
    if not value is Dictionary:
        return 0
    return int((value as Dictionary).get("equipment", 0))


func provenance(tag: String, field: String) -> String:
    var value = _field(tag, "provenance", {})
    if not value is Dictionary:
        return ""
    return str((value as Dictionary).get(field, ""))


## Snapshot of the fields gameplay will change, for the save system in A3.
func to_dict() -> Dictionary:
    var snapshot: Dictionary = {}
    for tag in states:
        var state: Dictionary = states[tag]
        snapshot[tag] = {
            "stability": float(state.get("stability", 0.0)),
            "war_support": float(state.get("war_support", 0.0)),
            "political_power": float(state.get("political_power", 0.0)),
            "factories": (state.get("factories", {}) as Dictionary).duplicate(),
            "resources": (state.get("resources", {}) as Dictionary).duplicate(),
            "manpower": int(state.get("manpower", 0)),
            "research": (state.get("research", {}) as Dictionary).duplicate(),
            "army": (state.get("army", {}) as Dictionary).duplicate(),
        }
    return {"schema_version": SUPPORTED_SCHEMA_VERSION, "countries": snapshot}


func _field(tag: String, key: String, fallback):
    if not states.has(tag):
        return fallback
    var state: Dictionary = states[tag]
    return state.get(key, fallback)
