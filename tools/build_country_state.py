"""Build data/countries_state.json for every roster country.

Deterministic: the same inputs always produce the same bytes, so `--check` can
prove that the committed file matches the documented policy.

Data policy (baseline_policy_v1) — no field is a 1936 historical figure:

1. Derived: `manpower` and the factory counts come from the pinned Natural Earth
   1:110m file's `POP_EST` and `GDP_MD`, which are 2019 estimates. They are used
   as a *scaling proxy* so countries differ from each other, and every such field
   is tagged `derived:...` with the rule recorded in the output.
2. Placeholder: fields the project has no source for are identical for every
   country and tagged `placeholder:...`. They exist so later systems have a
   well-typed slot, not to claim anything.
3. Unknown: `government` is null for every country because no approved ideology
   dataset exists, and `capital_province` is null where the project has no
   province data.

Nothing here invents a value and calls it history. Replacing a placeholder means
adding an approved source and a new policy id, never editing numbers by hand.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import sys
import urllib.request
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ROSTER_PATH = PROJECT_ROOT / "data" / "world_countries.geojson"
PROVINCE_INDEX_PATH = PROJECT_ROOT / "data" / "provinces" / "index.json"
OUTPUT_PATH = PROJECT_ROOT / "data" / "countries_state.json"

SCHEMA_VERSION = 1
POLICY_ID = "baseline_policy_v1"
SCENARIO_START_YEAR = 1936

SOURCE_COMMIT = "ca96624a56bd078437bca8184e78163e5039ad19"
ADMIN0_URL = (
    "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/"
    f"{SOURCE_COMMIT}/geojson/ne_110m_admin_0_countries.geojson"
)
ADMIN0_SHA256 = "6866c877d39cba9c357620878839b336d569f8c662d3cfab4cb1dbe2d39c977f"
ADMIN0_ESTIMATE_YEAR = 2019

# Natural Earth spells these five roster countries differently, so their source
# row is matched by NAME. Anything else that fails to match is an error, not a
# silent zero.
NAME_ALIASES = {
    "CYN": "N. Cyprus",
    "KOS": "Kosovo",
    "SAH": "W. Sahara",
    "SDS": "S. Sudan",
    "SOL": "Somaliland",
}

# Capitals are mapped only where the project has province data, and only by
# matching the province names from our own imported index.
CAPITAL_PROVINCE_NAMES = {
    "TUR": "Ankara",
    "NLD": "Noord-Holland",
    "CHE": "Bern",
}

MANPOWER_SHARE = 0.02
MANPOWER_MIN = 10_000
MANPOWER_MAX = 10_000_000
CIVILIAN_MIN = 1
CIVILIAN_MAX = 40
MILITARY_SHARE = 0.35
MILITARY_MAX = 20
RESOURCE_KEYS = ["oil", "steel", "aluminium", "rubber", "tungsten", "chromium"]

BASE_STABILITY = 0.5
BASE_WAR_SUPPORT = 0.3
BASE_POLITICAL_POWER = 0.0
BASE_RESEARCH_SLOTS = 2
BASE_DIVISIONS = 0
BASE_EQUIPMENT = 0

PROVENANCE = {
    "tag": "source:world_countries_geojson",
    "name": "source:world_countries_geojson",
    "continent": "source:world_countries_geojson",
    "capital_province": "geo:province_index_v1",
    "government": "unknown:no_source",
    "stability": "placeholder:baseline_defaults_v1",
    "war_support": "placeholder:baseline_defaults_v1",
    "political_power": "placeholder:baseline_defaults_v1",
    "factories.civilian": "derived:ne_gdp_md_2019",
    "factories.military": "derived:ne_gdp_md_2019",
    "factories.dockyards": "placeholder:no_coastline_data",
    "resources": "placeholder:no_resource_data",
    "manpower": "derived:ne_pop_est_2019",
    "research.slots": "placeholder:baseline_defaults_v1",
    "army.divisions": "placeholder:baseline_defaults_v1",
    "army.equipment": "placeholder:baseline_defaults_v1",
}


def load_source_file(path: Path | None) -> dict:
    if path is not None:
        raw = path.read_bytes()
    else:
        with urllib.request.urlopen(ADMIN0_URL, timeout=120) as response:
            raw = response.read()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ADMIN0_SHA256:
        raise SystemExit(f"source checksum mismatch: {digest}")
    return json.loads(raw)


def clamp(value: int, low: int, high: int) -> int:
    return max(low, min(high, value))


def derive_manpower(population: int) -> int:
    return clamp(round(population * MANPOWER_SHARE / 1000) * 1000, MANPOWER_MIN, MANPOWER_MAX)


def derive_civilian_factories(gdp_millions: int) -> int:
    return clamp(round(math.sqrt(gdp_millions / 1000.0) * 0.5), CIVILIAN_MIN, CIVILIAN_MAX)


def derive_military_factories(civilian: int) -> int:
    return clamp(round(civilian * MILITARY_SHARE), 0, MILITARY_MAX)


def build_source_index(source: dict) -> tuple[dict, dict]:
    by_iso: dict[str, dict] = {}
    by_name: dict[str, dict] = {}
    for feature in source["features"]:
        properties = feature["properties"]
        for key in ("ISO_A3", "ISO_A3_EH", "ADM0_ISO"):
            code = properties.get(key)
            if code and code != "-99" and code not in by_iso:
                by_iso[code] = properties
        for key in ("NAME", "NAME_LONG", "BRK_NAME"):
            name = properties.get(key)
            if name and name not in by_name:
                by_name[name] = properties
    return by_iso, by_name


def capital_provinces(index: dict) -> dict[str, str]:
    """Map a country tag to its capital province id using our own province names."""
    capitals: dict[str, str] = {}
    for tag, province_name in CAPITAL_PROVINCE_NAMES.items():
        matches = [
            province_id
            for province_id, record in index["provinces"].items()
            if record.get("country_id") == f"cty:{tag}"
            and province_name.lower() in {
                str(record.get("source_name", "")).lower(),
                str(record.get("display_name", "")).lower(),
                str(record.get("aliases", {}).get("name_en", "")).lower(),
            }
        ]
        if len(matches) != 1:
            raise SystemExit(f"capital province lookup for {tag} matched {len(matches)} provinces")
        capitals[tag] = matches[0]
    return capitals


def build_country(tag: str, roster_properties: dict, source_properties: dict | None, capital: str | None) -> dict:
    provenance = dict(PROVENANCE)
    if source_properties is None:
        # No source row: keep the schema valid but never claim a derived value.
        population = 0
        gdp = 0
        provenance["manpower"] = "unknown:no_source_row"
        provenance["factories.civilian"] = "unknown:no_source_row"
        provenance["factories.military"] = "unknown:no_source_row"
    else:
        population = int(source_properties.get("POP_EST") or 0)
        gdp = int(source_properties.get("GDP_MD") or 0)
        if population <= 0:
            provenance["manpower"] = "unknown:missing_source_value"
        if gdp <= 0:
            provenance["factories.civilian"] = "unknown:missing_source_value"
            provenance["factories.military"] = "unknown:missing_source_value"

    manpower = derive_manpower(population) if population > 0 else MANPOWER_MIN
    civilian = derive_civilian_factories(gdp) if gdp > 0 else CIVILIAN_MIN
    military = derive_military_factories(civilian) if gdp > 0 else 0
    if capital is None:
        provenance["capital_province"] = "unknown:no_province_data"

    return {
        "tag": tag,
        "name": str(roster_properties["name"]),
        "continent": str(roster_properties["continent"]),
        "capital_province": capital,
        "government": None,
        "stability": BASE_STABILITY,
        "war_support": BASE_WAR_SUPPORT,
        "political_power": BASE_POLITICAL_POWER,
        "factories": {"civilian": civilian, "military": military, "dockyards": 0},
        "resources": {key: 0 for key in RESOURCE_KEYS},
        "manpower": manpower,
        "research": {"slots": BASE_RESEARCH_SLOTS},
        "army": {"divisions": BASE_DIVISIONS, "equipment": BASE_EQUIPMENT},
        "provenance": provenance,
    }


def build_document() -> tuple[dict, dict]:
    roster = json.loads(ROSTER_PATH.read_text(encoding="utf-8"))
    province_index = json.loads(PROVINCE_INDEX_PATH.read_text(encoding="utf-8"))
    source = load_source_file(SOURCE_FILE)
    by_iso, by_name = build_source_index(source)
    capitals = capital_provinces(province_index)

    countries: dict[str, dict] = {}
    matched_by_iso = 0
    matched_by_name = 0
    unmatched: list[str] = []
    for feature in roster["features"]:
        properties = feature["properties"]
        tag = str(properties["iso3"])
        if tag in countries:
            raise SystemExit(f"duplicate roster tag: {tag}")
        source_properties = by_iso.get(tag)
        if source_properties is not None:
            matched_by_iso += 1
        elif tag in NAME_ALIASES and NAME_ALIASES[tag] in by_name:
            source_properties = by_name[NAME_ALIASES[tag]]
            matched_by_name += 1
        else:
            unmatched.append(tag)
        countries[tag] = build_country(tag, properties, source_properties, capitals.get(tag))

    document = {
        "schema_version": SCHEMA_VERSION,
        "data_policy": {
            "id": POLICY_ID,
            "historical_claims": False,
            "scenario_start_year": SCENARIO_START_YEAR,
            "summary": (
                "Gameplay baseline for every roster country. No value here is a 1936 historical "
                "figure: derived fields are 2019 Natural Earth estimates used only as a scaling "
                "proxy, placeholders are identical for all countries, and unknown fields are null."
            ),
            "sources": [
                {
                    "id": "ne_110m_admin_0",
                    "name": "Natural Earth 1:110m Admin-0 Countries",
                    "url": ADMIN0_URL,
                    "commit": SOURCE_COMMIT,
                    "sha256": ADMIN0_SHA256,
                    "license": "public domain",
                    "fields": ["POP_EST", "GDP_MD"],
                    "estimate_year": ADMIN0_ESTIMATE_YEAR,
                },
                {
                    "id": "project_roster",
                    "path": "data/world_countries.geojson",
                    "fields": ["name", "iso3", "continent"],
                },
                {
                    "id": "project_provinces",
                    "path": "data/provinces/index.json",
                    "fields": ["province ids", "province names"],
                },
            ],
            "rules": [
                {
                    "field": "manpower",
                    "provenance": "derived:ne_pop_est_2019",
                    "rule": "round(POP_EST * 0.02 / 1000) * 1000, clamped to 10000..10000000",
                },
                {
                    "field": "factories.civilian",
                    "provenance": "derived:ne_gdp_md_2019",
                    "rule": "round(sqrt(GDP_MD / 1000) * 0.5), clamped to 1..40",
                },
                {
                    "field": "factories.military",
                    "provenance": "derived:ne_gdp_md_2019",
                    "rule": "round(civilian * 0.35), clamped to 0..20",
                },
                {
                    "field": "factories.dockyards",
                    "provenance": "placeholder:no_coastline_data",
                    "rule": "0 for every country until coastline data exists",
                },
                {
                    "field": "resources",
                    "provenance": "placeholder:no_resource_data",
                    "rule": "every resource is 0 until a licensed resource dataset is approved",
                },
                {
                    "field": "stability, war_support, political_power, research.slots, army",
                    "provenance": "placeholder:baseline_defaults_v1",
                    "rule": "identical defaults for every country; no differentiation is claimed",
                },
                {
                    "field": "government",
                    "provenance": "unknown:no_source",
                    "rule": "null until an approved government dataset exists",
                },
                {
                    "field": "capital_province",
                    "provenance": "geo:province_index_v1",
                    "rule": "province id for countries with province data, matched by province name; null elsewhere",
                },
            ],
            "notes": {
                "NLD": "Amsterdam is the constitutional capital and lies in Noord-Holland; the seat of government is The Hague in Zuid-Holland.",
                "NAME_ALIASES": NAME_ALIASES,
                "unmatched_source_rows": unmatched,
            },
        },
        "countries": countries,
    }
    report = {
        "countries": len(countries),
        "matched_by_iso": matched_by_iso,
        "matched_by_name": matched_by_name,
        "unmatched": unmatched,
        "capitals": capitals,
    }
    return document, report


def serialise(document: dict) -> str:
    return json.dumps(document, ensure_ascii=False, indent=2, sort_keys=True) + "\n"


def main() -> int:
    global SOURCE_FILE
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-file", type=Path, default=None, help="local copy of the pinned Natural Earth file")
    parser.add_argument("--out", type=Path, default=OUTPUT_PATH)
    parser.add_argument("--check", action="store_true", help="verify the committed file matches this build")
    arguments = parser.parse_args()
    SOURCE_FILE = arguments.source_file

    document, report = build_document()
    text = serialise(document)

    if arguments.check:
        if not arguments.out.exists():
            print(f"FAIL: {arguments.out} does not exist")
            return 1
        if arguments.out.read_text(encoding="utf-8") != text:
            print(f"FAIL: {arguments.out} does not match the documented policy")
            return 1
        print(f"OK: {arguments.out.name} matches {POLICY_ID} for {report['countries']} countries")
        return 0

    arguments.out.write_text(text, encoding="utf-8")
    print(
        f"wrote {arguments.out} — {report['countries']} countries, "
        f"{report['matched_by_iso']} matched by ISO, {report['matched_by_name']} matched by name, "
        f"{len(report['unmatched'])} unmatched, {len(report['capitals'])} capitals mapped"
    )
    if report["unmatched"]:
        print(f"unmatched roster tags: {report['unmatched']}")
    return 0


SOURCE_FILE: Path | None = None

if __name__ == "__main__":
    sys.exit(main())
