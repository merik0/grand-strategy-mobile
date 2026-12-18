# 28-country normalization and small-country selection proposal

Status: RESEARCH / DESIGN PROPOSAL ONLY — NOT APPROVED FOR IMPLEMENTATION
Date: 2026-12-18

## 1. Why this proposal is needed

The 28-country 1:50m geometry candidate is not directly compatible with the current game loader. The project loader in `scripts/main.gd` expects each feature to expose:
- `properties.name`
- `properties.iso3`
- `properties.continent`

The Natural Earth 1:50m candidate instead exposes:
- `properties.ADMIN`
- `properties.ADM0_A3`
- `properties.CONTINENT`

Directly feeding the raw candidate into the existing loader would produce fallback names and empty ISO3 values. It must be normalized before any runtime integration.

## 2. Proposed normalized fields

For an eventual approved data import, create a review-verified normalized copy with only the fields required by the existing game schema:
- `name` ← Natural Earth `ADMIN`
- `iso3` ← Natural Earth `ADM0_A3`
- `continent` ← Natural Earth `CONTINENT`

Preserve the existing project's three-field convention. Do not change the runtime loader just to accommodate a second schema. Keep source provenance and source commit in the review documentation, not as extra per-feature runtime properties unless a future need is approved.

Validation gates before any runtime import:
1. Exactly 28 features and 28 unique ISO3 codes.
2. Each `name`, `iso3`, and `continent` is non-empty.
3. Each ISO3 is exactly one of the approved 28 target codes.
4. No ISO3 duplicates or collisions with the existing 177-country roster.
5. Polygon/MultiPolygon structure, closed rings, coordinate ranges, and topology checks pass.
6. MultiPolygon parts remain associated with the same country ID; do not split them into separate country identities.
7. Antimeridian-crossing countries (especially Kiribati) are checked per polygon part, not with one global bounding box.

## 3. Small-country selection: recommended direction

The current map uses raw polygon point-in-polygon selection and does not provide a minimum tap target. Several microstates are smaller than one screen pixel even at the current maximum zoom on an 846×411 viewport. Enlarging their real polygons would distort geography and create overlaps, so that is not recommended.

Preferred design to investigate:
- Keep all country polygons at their true geographic coordinates.
- Add a small-country access aid at appropriate zoom levels: a searchable country list and, if needed, non-distorting map markers/insets with clear visual separation.
- Marker tap targets should be sized in screen/UI units rather than by changing geographic geometry.
- If multiple small countries are close together (e.g. Vatican and San Marino regionally, or Monaco near France), do not silently select the nearest country. Present a disambiguation choice.
- Keep markers hidden or subdued at far zoom if they clutter the map; make them appear at a tested zoom threshold.
- Keep search/list selection available regardless of zoom so every country remains accessible.

## 4. Label-point caution

The 1:50m source provides `LABEL_X` / `LABEL_Y` for all 28 countries, but a point-in-polygon check found only 25 of 28 label points inside their corresponding country geometry. The three outside points are:
- VAT — Vatican
- STP — São Tomé and Principe
- VCT — Saint Vincent and the Grenadines

Therefore source label coordinates must not automatically be used as country hit markers. For any marker/inset, choose and validate a representative point per country (or use a country-list-only fallback) and test that it does not fall in water or another country's territory.

## 5. Test plan required before implementation

Data tests:
- Required-field/schema test for all 28 features.
- Unique ISO3 and no-collision test against current roster.
- Geometry validity and antimeridian per-part bounds.
- Country identity preserved across all MultiPolygon parts.
- Representative marker point verified inside its country, or explicitly designated as a visual locator that is not used for geographic hit-testing.

Interaction tests:
- Every new country can be selected at far, medium, and maximum zoom.
- Tiny-country taps have an accessible hit target without changing actual polygon geometry.
- Neighboring countries cannot be accidentally selected from an ambiguous marker tap.
- Search/list selection and map selection resolve to the same ISO3.
- Existing 177 countries remain selectable and unchanged.

Performance tests on Android:
- Record baseline and after-change FPS, memory, startup/map-load time, and interaction responsiveness on the same device/build settings.
- Compare current map with candidate integration; do not infer FPS from vertex count alone.
- Test repeated zoom/pan and selection, not only initial map display.

## 6. Approval boundary

This document proposes a safe path only. It does not authorize:
- importing the 28 features into `data/world_countries.geojson`;
- changing `scripts/main.gd` or other runtime scripts;
- adding markers, search UI, insets, or new gameplay behavior;
- adding libraries, plugins, or dependencies.

The candidate remains at `data/review/country_roster_28_candidates_50m.geojson`, outside runtime paths. Implementation requires a separate explicit approval after the review and test plan are accepted.


## 7. Existing 1:110m neighbor geometry compatibility warning

A point-in-polygon comparison of source label locations against the current 177-country map found:
- Vatican and San Marino label locations inside the current Italy geometry.
- Andorra label location inside the current France geometry.
- Liechtenstein label location inside both current Austria and Switzerland geometries.

This is a point-level warning, not a full polygon-overlap calculation. It reflects the mismatch between current 1:110m geometry and proposed 1:50m geometry. Before any integration, perform polygon-level overlap/border checks for these four countries and their neighbors. If the coarse neighbor polygons cover the new countries, an isolated append may render on top but selection may still resolve to the existing country first because current selection iterates the existing shapes. A future approved integration may need coordinated border geometry for affected neighbors or a carefully tested selection-priority rule. Do not implement either without approval.


## 8. Quantified mixed-scale border conflict and same-scale candidate

A 40×40 interior grid sampling check against current 1:110m neighbors found candidate-country interior points inside:
- VAT in ITA: 1,225/1,225 (100%)
- SMR in ITA: 1,090/1,090 (100%)
- AND in FRA: 680/1,145 (59.4%)
- LIE in CHE: 942/942 (100%)
- LIE in AUT: 429/942 (45.5%)

A broader 30×30-per-polygon screening did not find sampled overlaps for the other 24 new countries.

A review-only same-scale alternative was added at `country_roster_4_neighbors_50m_candidates.geojson` (ITA, FRA, AUT, CHE; 1,890 coordinate positions). Against these 1:50m neighbors, 40×40 interior sampling found zero candidate interior points inside the neighbor for all five pairs above. This is sampling evidence, not formal topology certification.

Replacing the four current neighbor geometries (109 points total) with their 1:50m equivalents (1,890 points), together with the 798 new-country points, raises the estimated map point count from 4,729 to 7,308 (+54.5%). This is not an FPS/RAM benchmark. Keep both candidate files outside runtime paths until formal geometry checks and Android profiling are complete.
