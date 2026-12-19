# Whole-world geometry simplification acceptance checklist

Status: RESEARCH / QA PLAN ONLY — NO DATA PROCESSING OR IMPLEMENTATION APPROVED
Date: 2026-12-18

## Goal

Evaluate whether one consistent 1:50m source for the 205-country roster can be simplified enough for the existing Android-first Godot map without losing microstates, islands, country identity, or reliable borders.

The raw 205-country source is too large for direct adoption:
- 98,705 coordinate positions versus 4,729 in the current live map (20.87×).
- Estimated compact normalized GeoJSON: 2,251,138 characters versus 128,258 current (17.6×).

## Tool research: Mapshaper

Mapshaper is documented as free software under MPL-2.0 and is already recorded in `RESEARCH_SOURCES.md` as an offline data-preparation candidate only. It is not an Android runtime dependency and is not approved for installation in this step.

Official documentation:
- Simplification: https://mapshaper.org/docs/guides/simplification.html
- Topology and cleaning: https://mapshaper.org/docs/guides/topology.html
- Command reference: https://mapshaper.org/docs/reference.html

Important caveats from the documentation:
1. GeoJSON does not store shared topology. Mapshaper detects shared arcs from exactly matching coordinates; near-matching borders may remain duplicated and offset.
2. `-clean` can snap near-duplicate vertices, remove small gaps/overlaps, and fix self-intersections. It must not be run blindly on politically sensitive borders; inspect every proposed repair.
3. Simplification can introduce self-intersections. Mapshaper attempts to roll back simplification where intersections occur, but the output still requires independent validation.
4. `keep-shapes` prevents polygon features from disappearing, but for a multipart feature it preserves the part with the largest original bounding box. It does not guarantee every tiny island part survives. All island parts must be checked separately.
5. The default weighted Visvalingam simplification is designed for smoother output; Douglas-Peucker can enforce a distance threshold but may create spikes at aggressive settings. The correct method/amount must be chosen by comparing actual map output, not by a generic preset.

## Proposed review-only processing matrix

If a separate approval is given to run data-preparation experiments, create three independent candidates from the complete 205-country 1:50m source, not from isolated countries:
- Conservative simplification: 50% retention.
- Medium simplification: 25% retention.
- Aggressive simplification: 10% retention.

These are experiment labels, not recommended final settings. Preserve the untouched pinned source and never overwrite it. Do not use `-clean` to auto-repair political borders before a visual/topological review. Keep every candidate outside runtime paths.

## Required acceptance gates

### A. Country identity and schema
- Exactly 205 features.
- Exactly the approved 205 unique ISO3 IDs (current 177 + 28 target).
- No missing, duplicate, or changed IDs.
- Runtime schema exactly `name`, `iso3`, `continent`.
- Every feature retains a Polygon or MultiPolygon geometry.

### B. Country and island preservation
- All 205 countries remain represented.
- Every original country polygon part is compared against the simplified output.
- No microstate disappears or collapses into an unusable point/line.
- Island chains and overseas parts are individually reviewed; `keep-shapes` alone is not accepted as proof.
- Kiribati and other antimeridian/multipart countries are checked part-by-part.

### C. Geometry validity and topology
- All rings have at least four positions and are closed.
- All coordinates are finite and within longitude/latitude bounds.
- No self-intersections, invalid holes, empty geometries, or zero-area polygons.
- No new unintended interior overlaps or gaps between neighboring countries.
- Shared borders are consistent; adjacent features must not acquire visibly different simplified versions of the same border.
- Disputed boundaries retain the source's review status and are not silently “fixed” to one side.

### D. Runtime compatibility
- The output still loads through the existing `scripts/main.gd` schema without changing the runtime loader.
- Existing country selection, pan, pinch zoom, zoom controls, and HUD remain unchanged.
- Tiny-country access is tested separately; simplification is not allowed to distort actual geography to create bigger tap areas.

### E. Performance measurement
Measure current live map and each review candidate on the same Android device and same build settings:
- APK/PCK data size.
- Map file read/parse time and time until all countries are drawn.
- FPS and frame time while idle, panning, zooming, and selecting.
- Memory after map load and after repeated pan/zoom.
- Selection reliability for the 28 added countries and existing neighbors.
- No claims of performance improvement from coordinate counts alone.

## Decision rule

- If a candidate fails any identity, island-preservation, geometry, topology, or selection gate, reject it regardless of file size.
- If a candidate passes data gates but causes poor Android load time, memory, or frame time, reject it or test a less aggressive whole-world candidate.
- Choose the least aggressive candidate that passes all data gates and measured Android performance.
- If no candidate passes, retain the current 177-country live map and defer the 28-country expansion. Do not distort borders or split the world into mixed scales just to force the addition.

## Approval boundary

No simplification was run and no candidate geometry was changed in this step. No new dependency, addon, CI step, runtime data, script, UI, or gameplay system was added. Running Mapshaper or importing any output requires separate approval.


## 2026-12-19 — Independent GIS validator evaluation (research only)
- Evaluated Shapely as an independent offline validator for the pinned 205-country source. The available analysis runtime has Shapely 2.1.2 with GEOS 3.13.1; a synthetic adjacent-polygon smoke check confirmed that individual geometry validity and the coverage-validity API are available. This was only an API smoke test, not a test of the Natural Earth dataset.
- Shapely's `is_valid` / `is_valid_reason` can check individual Polygon/MultiPolygon validity (including ring/self-intersection and hole structure). `coverage_is_valid` checks polygon coverages for overlaps and exactly matching shared edges; optional gap-width detection requires careful treatment of geographic units. `coverage_simplify` can preserve shared-edge consistency, but assumes a valid polygon coverage.
- Shapely is BSD-3-Clause; its GEOS engine is LGPL-2.1. This would be an offline QA tool only, not a Godot/Android runtime dependency. The coverage APIs used here require GEOS 3.12 or newer; the available environment's GEOS 3.13.1 meets that technical requirement.
- Mapshaper remains the previously researched MPL-2.0 offline candidate-generation tool. Its `-clean` command can alter gaps, overlaps, and boundaries, so it must not be applied automatically to disputed or politically sensitive borders. Simplification output still needs independent validation and per-island preservation checks.
- **Dataset validation was not run:** the GitHub connector could read the pinned source file (3,048,728 characters), but this session's local analysis container has no outbound network access and cannot receive/mount the connector-fetched bytes. Therefore there are no new self-intersection, hole, overlap, gap, or coverage-validity results for the 205 countries.
- Next: establish an approved way to run the validator against the exact pinned source. A manual-only isolated QA job would require a CI-only Python/Shapely dependency and consume Actions minutes; do not add it or alter workflows without explicit user approval. Do not simplify or integrate any geometry before the full topology gate passes.
