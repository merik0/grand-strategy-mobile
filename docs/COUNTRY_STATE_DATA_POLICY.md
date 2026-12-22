# Country state data policy (baseline_policy_v1)

Applies to `data/countries_state.json`, which holds one record for each of the 177
roster countries in `data/world_countries.geojson`.

## The rule this file obeys

**No value in this file is a 1936 historical figure, and no value is invented and
presented as one.** Every field carries a provenance tag, and the file itself
declares `"historical_claims": false`. A reviewer, a later system or the UI can
always tell where a number came from.

## Three classes of value

| Class | Tag prefix | Meaning |
| --- | --- | --- |
| Derived | `derived:` | Computed by a documented formula from a real, checksum-pinned source. Used as a *scaling proxy*, not as history. |
| Placeholder | `placeholder:` | Identical for every country. Exists so later systems have a well-typed slot. Claims nothing. |
| Unknown | `unknown:` | `null` (or the schema minimum) because the project has no source. Deliberately not filled in. |

## Rules

| Field | Class | Rule |
| --- | --- | --- |
| `manpower` | derived | `round(POP_EST × 0.02 / 1000) × 1000`, clamped to 10,000..10,000,000 |
| `factories.civilian` | derived | `round(sqrt(GDP_MD / 1000) × 0.5)`, clamped to 1..40 |
| `factories.military` | derived | `round(civilian × 0.35)`, clamped to 0..20 |
| `factories.dockyards` | placeholder | 0 everywhere: the project cannot yet tell a coastal country from a landlocked one |
| `resources` (oil, steel, aluminium, rubber, tungsten, chromium) | placeholder | 0 everywhere until a licensed resource dataset is approved |
| `stability`, `war_support`, `political_power`, `research.slots`, `army.divisions`, `army.equipment` | placeholder | 0.5 / 0.3 / 0.0 / 2 / 0 / 0 for every country |
| `government` | unknown | `null` everywhere: no approved ideology dataset |
| `capital_province` | geo | Province id for TUR, NLD and CHE only, matched by province name in `data/provinces/index.json`; `null` for the other 174 |
| `tag`, `name`, `continent` | source | Copied from `data/world_countries.geojson` |

## Sources

| Id | Source | License | Fields | Year |
| --- | --- | --- | --- | --- |
| `ne_110m_admin_0` | Natural Earth 1:110m Admin-0 Countries, commit `ca96624a…`, SHA-256 `6866c877…` | public domain | `POP_EST`, `GDP_MD` | 2019 estimate |
| `project_roster` | `data/world_countries.geojson` | project data | `name`, `iso3`, `continent` | — |
| `project_provinces` | `data/provinces/index.json` | project data | province ids and names | — |

Five roster tags (`CYN`, `KOS`, `SAH`, `SDS`, `SOL`) are spelled differently by
Natural Earth, so their source row is matched by `NAME` through the documented
alias table. Anything else that fails to match is an error, never a silent zero.

## What this deliberately does not do

- It does not claim that Turkey had 14 civilian factories in 1936. The number is
  a function of 2019 GDP, and the file says so.
- It does not assign governments, ideologies, resources or dockyards, because
  inventing them would be exactly the mistake this policy exists to prevent.
- It does not differentiate stability, war support, political power, research or
  army size between countries. Those are placeholders awaiting an approved source.

## How to change a value

1. Find or approve a source, and record it in `ASSET_SOURCES.md` / `RESEARCH_SOURCES.md`.
2. Add a new policy id (`baseline_policy_v2`) and a rule in `tools/build_country_state.py`.
3. Regenerate with `python3 tools/build_country_state.py`, never by hand.
4. `python3 tools/validate_country_state.py` must pass, and `--check` must confirm
   the committed file matches the policy.

## Validation

- `tools/validate_country_state.py` — offline structural check: 10,838 assertions
  covering document shape, schema version, roster completeness, per-field types
  and ranges, capital/province consistency, provenance coverage and vocabulary,
  and raw-text duplicate keys.
- `tools/build_country_state.py --check` — proves the committed bytes are exactly
  what the documented formulas produce from the pinned source.
- `tests/test_country_state.gd` — the runtime loader accepts the real file and
  rejects ten classes of damaged payload without half-loading.

## Known limitations and open questions

1. **2019 data used for a 1936 scenario.** The proxy keeps countries relative to
   each other but is not period-correct. Alternative: identical placeholders for
   every country, which is honest but removes all differentiation. Owner decision.
2. **No coastline data**, so dockyards are 0 for naval powers too.
3. **No resource locations**, so trade and logistics cannot be tested yet.
4. **Only three capitals**, because only three countries have province data.
   Capital city names for the other 174 would need a sourced dataset.
5. **Non-sovereign roster entries** (`ATA` Antarctica, `ATF` French Southern
   Territories, `FLK` Falklands and similar) get the same treatment as countries.
   They are in the roster, so the schema must cover them.
