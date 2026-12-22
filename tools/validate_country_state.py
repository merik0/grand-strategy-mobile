"""Validate data/countries_state.json against the documented data policy.

Offline and structural: it does not re-derive values from Natural Earth (that is
`tools/build_country_state.py --check`), it proves the committed file is
complete, well typed, in range, traceable, and consistent with the roster and the
province index.

Exit code 0 prints "OK: N checks passed"; any failure prints the reason and
exits 1.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
STATE_PATH = PROJECT_ROOT / "data" / "countries_state.json"
ROSTER_PATH = PROJECT_ROOT / "data" / "world_countries.geojson"
PROVINCE_INDEX_PATH = PROJECT_ROOT / "data" / "provinces" / "index.json"

SUPPORTED_SCHEMA_VERSION = 1
COUNTRY_KEYS = {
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
}
FACTORY_KEYS = {"civilian", "military", "dockyards"}
RESEARCH_KEYS = {"slots"}
ARMY_KEYS = {"divisions", "equipment"}
RESOURCE_KEYS = {"oil", "steel", "aluminium", "rubber", "tungsten", "chromium"}
PROVENANCE_FIELDS = {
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
}
ALLOWED_PROVENANCE = {
    "source:world_countries_geojson",
    "geo:province_index_v1",
    "unknown:no_source",
    "unknown:no_province_data",
    "unknown:no_source_row",
    "unknown:missing_source_value",
    "placeholder:baseline_defaults_v1",
    "placeholder:no_coastline_data",
    "placeholder:no_resource_data",
    "derived:ne_gdp_md_2019",
    "derived:ne_pop_est_2019",
}
GOVERNMENTS = {None, "republic", "monarchy", "democracy", "authoritarian", "communist", "fascist"}

RANGES = {
    "stability": (0.0, 1.0),
    "war_support": (0.0, 1.0),
    "political_power": (0.0, 2000.0),
    "factories.civilian": (1, 40),
    "factories.military": (0, 20),
    "factories.dockyards": (0, 20),
    "manpower": (10_000, 10_000_000),
    "research.slots": (1, 6),
    "army.divisions": (0, 2000),
    "army.equipment": (0, 1_000_000),
    "resources": (0, 1000),
}

CHECKS = 0


def fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


def check(condition: bool, message: str) -> None:
    global CHECKS
    if not condition:
        fail(message)
    CHECKS += 1


def in_range(value, key: str, label: str) -> None:
    low, high = RANGES[key]
    check(isinstance(value, (int, float)) and not isinstance(value, bool), f"{label}: {key} must be numeric")
    check(low <= value <= high, f"{label}: {key}={value} outside {low}..{high}")


def no_duplicate_keys(pairs):
    seen = {}
    for key, value in pairs:
        if key in seen:
            fail(f"duplicate JSON key: {key}")
        seen[key] = value
    return seen


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--state", type=Path, default=STATE_PATH, help="file to validate (defaults to the committed one)")
    arguments = parser.parse_args()
    state_path = arguments.state

    if not state_path.exists():
        fail(f"{state_path} is missing; run tools/build_country_state.py")
    raw = state_path.read_text(encoding="utf-8")
    document = json.loads(raw, object_pairs_hook=no_duplicate_keys)
    roster = json.loads(ROSTER_PATH.read_text(encoding="utf-8"))
    province_index = json.loads(PROVINCE_INDEX_PATH.read_text(encoding="utf-8"))

    roster_by_tag = {str(feature["properties"]["iso3"]): feature["properties"] for feature in roster["features"]}
    province_parents = {
        province_id: str(record.get("country_id", "")) for province_id, record in province_index["provinces"].items()
    }

    # --- document shape -----------------------------------------------------
    check(set(document.keys()) == {"schema_version", "data_policy", "countries"},
          f"top-level keys must be exactly schema_version, data_policy, countries; found {sorted(document.keys())}")
    check(document["schema_version"] == SUPPORTED_SCHEMA_VERSION,
          f"schema_version must be {SUPPORTED_SCHEMA_VERSION}, found {document['schema_version']}")

    policy = document["data_policy"]
    check(isinstance(policy, dict), "data_policy must be an object")
    for key in ("id", "historical_claims", "summary", "sources", "rules"):
        check(key in policy, f"data_policy is missing {key}")
    check(policy["historical_claims"] is False,
          "data_policy.historical_claims must be false: no field may be presented as history")
    check(isinstance(policy["sources"], list) and policy["sources"], "data_policy.sources must be a non-empty list")
    for source in policy["sources"]:
        check("id" in source and ("url" in source or "path" in source), f"source {source} needs an id and a url or path")
    check(isinstance(policy["rules"], list) and policy["rules"], "data_policy.rules must be a non-empty list")
    for rule in policy["rules"]:
        check({"field", "provenance", "rule"} <= set(rule.keys()), f"rule {rule} needs field, provenance and rule")
        check(rule["provenance"] in ALLOWED_PROVENANCE, f"rule provenance {rule['provenance']} is not an allowed tag")

    countries = document["countries"]
    check(isinstance(countries, dict), "countries must be an object keyed by tag")
    check(len(countries) == len(roster_by_tag),
          f"countries has {len(countries)} entries but the roster has {len(roster_by_tag)}")
    check(set(countries.keys()) == set(roster_by_tag.keys()),
          "countries tags must match the roster exactly; "
          f"missing {sorted(set(roster_by_tag) - set(countries))}, extra {sorted(set(countries) - set(roster_by_tag))}")

    # --- per country --------------------------------------------------------
    capitals = 0
    derived_manpower = 0
    for tag in sorted(countries):
        state = countries[tag]
        label = tag
        check(isinstance(state, dict), f"{label}: entry must be an object")
        check(set(state.keys()) == COUNTRY_KEYS,
              f"{label}: keys must be exactly {sorted(COUNTRY_KEYS)}; extra {sorted(set(state) - COUNTRY_KEYS)}, "
              f"missing {sorted(COUNTRY_KEYS - set(state))}")
        check(state["tag"] == tag, f"{label}: tag field must equal its key")
        roster_entry = roster_by_tag[tag]
        check(state["name"] == str(roster_entry["name"]), f"{label}: name must match the roster")
        check(state["continent"] == str(roster_entry["continent"]), f"{label}: continent must match the roster")

        capital = state["capital_province"]
        if capital is None:
            check(state["provenance"]["capital_province"] == "unknown:no_province_data",
                  f"{label}: a null capital must be tagged unknown:no_province_data")
        else:
            capitals += 1
            check(capital in province_parents, f"{label}: capital province {capital} is not in the province index")
            check(province_parents.get(capital) == f"cty:{tag}",
                  f"{label}: capital province {capital} belongs to {province_parents.get(capital)}")
            check(state["provenance"]["capital_province"] == "geo:province_index_v1",
                  f"{label}: a mapped capital must be tagged geo:province_index_v1")

        check(state["government"] in GOVERNMENTS, f"{label}: government {state['government']} is not an allowed value")
        in_range(state["stability"], "stability", label)
        in_range(state["war_support"], "war_support", label)
        in_range(state["political_power"], "political_power", label)
        in_range(state["manpower"], "manpower", label)

        factories = state["factories"]
        check(isinstance(factories, dict) and set(factories.keys()) == FACTORY_KEYS,
              f"{label}: factories must have exactly {sorted(FACTORY_KEYS)}")
        for key in sorted(FACTORY_KEYS):
            in_range(factories[key], f"factories.{key}", label)

        resources = state["resources"]
        check(isinstance(resources, dict) and set(resources.keys()) == RESOURCE_KEYS,
              f"{label}: resources must have exactly {sorted(RESOURCE_KEYS)}")
        for key in sorted(RESOURCE_KEYS):
            in_range(resources[key], "resources", label)

        research = state["research"]
        check(isinstance(research, dict) and set(research.keys()) == RESEARCH_KEYS,
              f"{label}: research must have exactly {sorted(RESEARCH_KEYS)}")
        in_range(research["slots"], "research.slots", label)

        army = state["army"]
        check(isinstance(army, dict) and set(army.keys()) == ARMY_KEYS,
              f"{label}: army must have exactly {sorted(ARMY_KEYS)}")
        in_range(army["divisions"], "army.divisions", label)
        in_range(army["equipment"], "army.equipment", label)

        provenance = state["provenance"]
        check(isinstance(provenance, dict), f"{label}: provenance must be an object")
        check(set(provenance.keys()) == PROVENANCE_FIELDS,
              f"{label}: provenance must cover exactly {sorted(PROVENANCE_FIELDS)}; "
              f"extra {sorted(set(provenance) - PROVENANCE_FIELDS)}, missing {sorted(PROVENANCE_FIELDS - set(provenance))}")
        for field in sorted(PROVENANCE_FIELDS):
            check(provenance[field] in ALLOWED_PROVENANCE,
                  f"{label}: provenance for {field} is not an allowed tag: {provenance[field]}")

        if provenance["manpower"].startswith("derived:"):
            derived_manpower += 1

    check(capitals == 3, f"expected the three prototype capitals, found {capitals}")
    check(derived_manpower == len(countries),
          f"every country must carry a derived manpower value, found {derived_manpower}")

    print(f"OK: {CHECKS} checks passed — {len(countries)} countries, {capitals} capitals, "
          f"schema {document['schema_version']}, policy {policy['id']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
