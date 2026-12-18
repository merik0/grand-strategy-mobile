# Future country-roster expansion — approved direction, not an import approval

Date: 2026-12-18

## Project-owner decision

The project owner approved the **future goal of including the 28 sovereign-country entries** currently absent from the 177-feature world map. This is a scope direction for future planning and research.

This decision does **not** authorize immediate geometry import, runtime-data edits, code changes, or gameplay changes. The 28 countries remain review-only until a separate implementation step is proposed and approved.

Codes: AND, BHR, BRB, COM, CPV, DMA, FSM, GRD, KIR, KNA, LCA, LIE, MCO, MDV, MHL, MLT, MUS, NRU, PLW, SGP, SMR, STP, SYC, TON, TUV, VAT, VCT, WSM.

## Geometry availability audit

All source files below are from the Natural Earth Vector mirror pinned at commit `ca96624a56bd078437bca8184e78163e5039ad19`.

| Dataset | Source features | Target 28 found | Target geometry points | Target subset serialized size |
|---|---:|---:|---:|---:|
| Natural Earth 1:110m Admin-0 Countries | 177 | 0 / 28 | 0 | — |
| Natural Earth 1:50m Admin-0 Countries | 242 | 28 / 28 | 798 | 111,266 characters |
| Natural Earth 1:10m Admin-0 Countries | 258 | 28 / 28 | 5,024 | 204,991 characters |

Current game map baseline: 177 features, 4,729 coordinate points, 128,258 characters in `data/world_countries.geojson`.

The 1:50m subset adds about 16.9% to the current map's raw coordinate-point count (798 / 4,729), before any simplification or runtime overhead. The 1:10m subset would add about 106.2% (5,024 / 4,729). These are geometry-size comparisons, **not FPS or memory benchmarks**.

## Recommendation for mobile performance

1. Keep the existing 1:110m country map as the current baseline; do not replace it wholesale.
2. For a future approved expansion, prefer testing the 28 target geometries from the 1:50m layer first. It contains all 28 with substantially fewer points than the 1:10m layer.
3. Keep the added countries in a separately versioned data layer or file during validation. Do not mix them into runtime data until stable IDs, feature validity, and rendering behavior are checked.
4. Consider zoom-aware detail and geometry simplification only after measuring the existing renderer. Avoid drawing unnecessarily detailed island geometry at far zoom.
5. Benchmark on the target Android phone and compare startup/load time, FPS, and memory before and after. CI/import checks alone do not prove device performance.
6. Do not introduce a new library, plugin, or map architecture for this task without a separate proposal and approval.

## Source provenance

- Current game baseline: `data/world_countries.geojson`, Natural Earth 1:110m Admin-0 Countries, Public Domain.
- Natural Earth official Admin-0 Countries download page: https://www.naturalearthdata.com/downloads/50m-cultural-vectors/50m-admin-0-countries/
- 1:50m source file: https://github.com/nvkelso/natural-earth-vector/blob/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ne_50m_admin_0_countries.geojson
- 1:10m comparison source file: https://github.com/nvkelso/natural-earth-vector/blob/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ne_10m_admin_0_countries.geojson
- Source mirror commit: `ca96624a56bd078437bca8184e78163e5039ad19`.

## Status and next action

- Decision status: future inclusion goal approved.
- Geometry status: researched only; not imported.
- Code/runtime status: unchanged.
- Next: prepare a review-only 1:50m candidate subset and validate all 28 IDs, geometry types, rings, bounding boxes, and vertex counts against the existing map. Keep it outside runtime paths until separately approved. Then propose a controlled implementation and Android benchmark plan.


## Review-only candidate subset created and validated

Created `data/review/country_roster_28_candidates_50m.geojson` from the pinned 1:50m source. It is outside the runtime data path and is explicitly marked `REVIEW_ONLY_NOT_RUNTIME_DATA`.

Mechanical checks passed:
- Exactly 28 features and 28 unique target ISO3/ADM0_A3 codes.
- No missing target code, duplicate target code, or ISO3 overlap with the existing 177-country game map.
- All geometries are Polygon or MultiPolygon; 73 rings checked; every ring has at least four coordinate positions and closes exactly.
- All 798 coordinate positions are finite and within longitude/latitude bounds.
- Candidate file is 215,128 characters when pretty-printed.

Not yet checked: polygon self-intersections, ring winding/topology validity, visual fit at game zoom levels, and Android runtime performance. The candidate file is not loaded by the game. Current `scripts/main.gd` reads only `data/world_countries.geojson`, builds cached shapes once, and culls drawing by screen bounds. The new review file has no runtime effect.

Next: run deeper geometry/topology checks on the 28 candidates and compare their small-island visibility at the game's zoom levels. Do not change the runtime data path or import these features without separate approval.


## Deeper ring and polygon checks

A second geometry pass on the 28-feature candidate completed:
- No self-intersection was detected within any of the 73 rings.
- No polygon hole exists in this subset; all 73 rings are exterior rings.
- All exterior rings are clockwise. This matches the dominant winding in the current map (288 clockwise rings and one counter-clockwise ring), so no winding conversion is proposed.
- A point-in-ring check found no hole-containment issue (there are no holes to attach).
- Smallest geographic extents include Vatican (0.012° longitude × 0.009° latitude), Monaco (0.061° × 0.039°), Nauru (0.051° × 0.061°), San Marino (0.118° × 0.096°), and Liechtenstein (0.131° × 0.213°). These are likely difficult to see or tap at far zoom; a future visual design may need zoom-aware visibility or a non-distorting marker/inset policy.

This remains a bounded geometry check, not a complete GIS topology certification. Cross-feature overlaps, visual appearance in Godot, tap-target behavior, and Android performance remain untested. Keep the candidate review-only.


## Mobile map legibility and loader-compatibility audit

Inspected the existing map renderer and selection path in `scripts/main.gd` without changing it:
- Map scale is `min(viewport_width / 360, viewport_height / 180) * 0.92 * zoom_level`; zoom is clamped to 0.65–4.0.
- The renderer draws actual country polygons and culls by their screen bounds.
- Country selection converts the tap back to world coordinates and uses polygon containment. There is no minimum hit target or nearest-country assist.
- At an 846×411 viewport (the current phone viewport used for this estimate), scale is about 2.10 pixels/degree at zoom 1.0. At current initial zoom 0.95 it is about 2.0 pixels/degree; at maximum zoom 4.0 it is about 8.4 pixels/degree.
- Approximate largest single-polygon bounds at max zoom: Vatican 0.10×0.07 px; Tuvalu 0.18×0.58 px; Monaco 0.51×0.33 px; Nauru 0.43×0.52 px; San Marino 0.99×0.80 px; Liechtenstein 1.10×1.79 px. These are bounding-box estimates from the candidate geometry, not rendered screenshots. At normal zoom they are smaller still.
- Therefore several microstates cannot be reliably tapped through their raw polygon, even at maximum zoom. Increasing geometry detail alone will not solve this. Recommendation for a future approved UI design: retain undistorted geography and add a zoom-aware small-country selection aid (for example, a clearly marked inset/marker and/or searchable country list), with hit targets separated from neighboring countries. No such UI has been implemented.
- Important integration issue: the 1:50m source properties use `ADMIN`, `ADM0_A3`, and `CONTINENT`; the current game loader reads `name`, `iso3`, and `continent`. Directly loading this review file would therefore produce fallback names and empty ISO3 identifiers. A controlled field-normalization step is mandatory before any future integration.
- The candidate remains review-only and outside runtime paths. No code, gameplay, map data, or UI changed.


## Normalization and selection proposal

See `COUNTRY_ROSTER_NORMALIZATION_AND_SELECTION_PROPOSAL.md` for the required field mapping, validation gates, mobile small-country selection approach, and Android benchmark plan. This remains a proposal only; no implementation is approved. Source label points are outside their own geometry for VAT, STP, and VCT, so they must not be used blindly as hit markers.


## Existing-map overlap warning at representative label locations

Compared the 28 candidate source label points with the current 177-country 1:110m polygons using point-in-polygon:
- VAT (Vatican) label point falls inside current Italy geometry.
- SMR (San Marino) label point falls inside current Italy geometry.
- AND (Andorra) label point falls inside current France geometry.
- LIE (Liechtenstein) label point falls inside both current Austria and Switzerland geometries.

This is a point-level overlap warning caused by differing source scales/generalization; it is not proof that the entire candidate polygons overlap those countries. It does show that the current coarse map cannot be assumed to provide accurate borders for all new microstates. Before import, compare actual candidate polygon areas against neighboring existing country polygons and decide whether affected border areas need coordinated geometry updates. Do not simply append these features and assume draw/tap behavior will be correct.


## Polygon-level neighbor sampling: mixed-scale conflict confirmed

A grid-sampling check was run for the four affected microstates against their current 1:110m neighbor polygons. It samples points inside each candidate polygon; it is an approximation, not a formal GIS overlay certification.

| Candidate | Current 1:110m neighbor | Candidate interior samples inside neighbor |
|---|---|---:|
| VAT | ITA | 1,225 / 1,225 (100%) |
| SMR | ITA | 1,090 / 1,090 (100%) |
| AND | FRA | 680 / 1,145 (59.4%) |
| LIE | CHE | 942 / 942 (100%) |
| LIE | AUT | 429 / 942 (45.5%) |

No other candidate country showed sampled interior overlap with the current 177-country map in the broader 30×30-per-polygon screening. The overlap is therefore concentrated in these four microstates and their neighbors.

### Same-scale alternative tested

Created `data/review/country_roster_4_neighbors_50m_candidates.geojson` with 1:50m geometry for Italy, France, Austria, and Switzerland (1,890 coordinate positions). Repeated 40×40 interior sampling of each microstate against its corresponding 1:50m neighbor found 0 sampled points inside the neighbor for all five pair checks (VAT–ITA, SMR–ITA, AND–FRA, LIE–AUT, LIE–CHE). This is consistent with the same-scale layers separating the country interiors correctly; shared border topology still needs a formal GIS validation.

### Mobile data-size trade-off

Current map: 4,729 coordinate positions. Current 1:110m geometry for ITA/FRA/AUT/CHE totals 109 points. Their 1:50m replacements total 1,890 points. Combining those four replacements with the 798 new-country points would result in an estimated 7,308 total positions, an increase of 2,579 points or about 54.5% over the current map. This is a geometry-size estimate only, not a measured FPS or memory result.

Recommendation: do not append only the 28 microstates to the current 1:110m map. For these four microstates, evaluate a coordinated same-scale 1:50m update to their four neighbors as a separate review-only package. Then benchmark the full candidate on Android. If the +54.5% point increase is too costly, investigate a non-distorting small-country marker/list approach while keeping the current map geometry, but it will not by itself fix inaccurate country borders.


## Full-map 1:50m alternative: performance warning

See `COUNTRY_ROSTER_205_FULL_50M_FEASIBILITY.md`. All 205 IDs are available in the pinned 1:50m source, but the full selected roster has 98,705 coordinate positions versus 4,729 in the current map (20.87×). Estimated compact normalized JSON is 17.6× the current file. Four-neighbor replacement alone still produces mixed-scale overlap samples with other existing neighbors. Recommendation: do not integrate raw 1:50m or the four-neighbor-only patch; investigate whole-world topology-aware simplification and Android profiling first.


## 2026-12-18 — 32-feature coordinated 1:50m package validated (review-only)
- Revalidated the 28 new-country candidate and 4 same-scale neighbor replacement candidate files against the current 177-feature runtime roster.
- The 28 new-country features have 28 unique codes and names, with no collision against current runtime ISO3 values. The four replacement features are exactly CHE/ITA/FRA/AUT, all already present in the current map.
- Across all 32 features: Polygon/MultiPolygon only; 95 rings, all closed; all coordinate positions finite and within longitude/latitude bounds; no empty geometries or missing names/codes. Coordinate total: 2,688 (798 new-country + 1,890 neighbor replacement).
- Exact shared edge segments found for targeted pairs: VAT–ITA 5, SMR–ITA 6, AND–FRA 8, LIE–AUT 9, LIE–CHE 5. This supports compatibility for these specific shared borders but is not full GIS topology certification.
- Created normalized review-only package: data/review/country_roster_32_candidates_50m_review_only.geojson. It contains 32 features with name/iso3/continent, candidate role, source scale, and REVIEW_ONLY_NOT_RUNTIME_DATA status.
- Runtime map, scripts, UI, gameplay, dependencies, and workflows remain unchanged. No Android performance benchmark has been run. Estimated coordinated map geometry is 7,308 points (+54.5% versus 4,729), not an FPS/RAM measurement.
- Next: prepare a repeatable Android baseline-versus-candidate profiling checklist and inspect the existing manual build workflow. Do not import or switch runtime geometry without separate explicit approval.
