# Country and Province Data Schema

Status: **implemented for a three-country prototype (TUR, NLD, CHE)** on 2026-12-22; the rest of the 177-country roster is not imported yet.
Date: 2026-12-11 (schema), 2026-12-22 (implementation note).

## Goals
- Preserve the existing 177-feature Natural Earth Admin-0 map as the far-zoom country layer.
- Add first-order administrative geometry only as a closer-zoom source layer after validation.
- Separate permanent project identities from names and upstream source codes, which may change.
- Keep geometry, display metadata, ownership/game state, and upstream provenance separate.
- Do not add gameplay systems or alter the approved feature scope.

## Identity rules
- Country project ID: `cty:<ISO3>`, initialized from the existing `properties.iso3` field. The ID is a project key, not a display name. If an ISO3 code ever changes, preserve the existing project ID and record the new code as an alias.
- Province project ID: `prv:<country-project-id>:<four-digit-sequence>` (example: `prv:cty:FJI:0001`). Assign once when a province is accepted into the project. Never derive this ID from a translated name, polygon order, or a mutable upstream code.
- Maintain an explicit source crosswalk for each imported province. Natural Earth `adm1_code`, `iso_3166_2`, and other source identifiers are provenance/aliases, not the permanent project ID.
- IDs are unique and immutable after first release. Removed or merged provinces are retired, not silently reassigned to another territory.

## Country record (logical JSON shape)
```json
{
  "id": "cty:FJI",
  "iso3": "FJI",
  "name": { "en": "Fiji", "tr": "Fiji" },
  "continent": "Oceania",
  "capital_id": null,
  "source": {
    "dataset": "Natural Earth Admin-0",
    "source_id": "FJI",
    "version": "110m-current"
  }
}
```
Names and optional gameplay fields may be incomplete initially. Do not invent capital IDs or gameplay values to fill gaps.

## Province record (logical JSON shape)
```json
{
  "id": "prv:cty:FJI:0001",
  "country_id": "cty:FJI",
  "parent_province_id": null,
  "name": { "en": "Example subdivision", "tr": null },
  "admin_level": 1,
  "source": {
    "dataset": "Natural Earth Admin-1",
    "dataset_version": "5.1.1",
    "source_id": null,
    "iso_3166_2": null
  },
  "geometry_ref": "geometry/provinces/FJI.geojson"
}
```
The example province is illustrative only and must not be imported as real data. Actual names, IDs, source codes, and geometry must come from the validated source dataset.

## Geometry and relationship rules
- Keep GeoJSON geometry in separate files/data assets; records refer to geometry by stable project ID or a deterministic geometry path.
- Accept Polygon and MultiPolygon; validate closed rings, finite longitude/latitude coordinates, valid coordinate ranges, non-empty geometry, and all interior rings.
- Every province must reference exactly one existing country project ID. Parent province is null for the initial Admin-1 layer.
- Keep source properties and project metadata; do not discard the source crosswalk during simplification.
- Never assume every country's subdivisions are complete or politically uncontested. Preserve source caveats and gaps.
- Simplification is a derived geometry artifact; retain the original source download and record the simplification settings/tool version.

## Import and validation gates
1. Download only from the official Natural Earth Admin-1 source recorded in `RESEARCH_SOURCES.md` and `ASSET_SOURCES.md`.
2. Inspect actual fields, null rates, duplicate source IDs, country-code coverage, geometry types, invalid rings, and country-parent matches before conversion.
3. Build a deterministic crosswalk from source records to permanent project IDs; report unmatched/ambiguous rows instead of guessing.
4. Run automated checks for unique project IDs, valid country references, valid geometry, expected feature counts, and deterministic output.
5. Compare the derived dataset size and geometry complexity with the existing 177-country layer. Do not integrate until the import passes and the user-visible map can be tested.
6. Record exact dataset version, download URL/date, license/public-domain status, processing commands, simplification settings, and checksums in `ASSET_SOURCES.md`.

## Explicit non-decisions
- This schema does not select a new runtime renderer, tile system, shader, plugin, or province editor.
- Cached country polygons remain the current far-zoom baseline. Province rendering/selection architecture must be decided only after real Admin-1 data is validated and representative Android profiling is available.
- No third-party code, addon, or new gameplay feature is authorized by this document.


## Implementation note (2026-12-22)

The schema above is now used by real data for Turkey, the Netherlands and Switzerland:

```
data/provinces/index.json     province records, country display names, provenance, adjacency
data/provinces/TUR.geojson    81 provinces
data/provinces/NLD.geojson    15 provinces
data/provinces/CHE.geojson    26 provinces
```

- `id` follows `prv:cty:<ISO3>:<NNNN>`, assigned in `adm1_code` order, so the same source always produces the same IDs (the importer verifies determinism).
- `name.tr` is the Natural Earth `name_tr` field; the source `name`, `name_en`, `name_local`, `name_alt`, `adm1_code` and `iso_3166_2` are kept under `aliases`. A province without a Turkish name falls back to its source name, and the importer reports it.
- `geometry_ref` is realised as one file per country (`data/provinces/<ISO3>.geojson`); the index record carries the country's file name.
- Ownership is **not** stored in these files. It lives in `scripts/game_state.gd` and in the save file, because ownership changes at runtime while geometry does not.
- `parent_province_id` remains null: this is still the Admin-1 layer only.
- Simplification is `shapely.ops.coverage_simplify` at 0.02°, recorded in `index.json` together with the pinned source commit and checksum.
