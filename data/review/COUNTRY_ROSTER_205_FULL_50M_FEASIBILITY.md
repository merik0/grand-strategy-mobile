# 205-country 1:50m full-map feasibility audit

Status: REVIEW / FEASIBILITY ONLY — NOT APPROVED FOR RUNTIME INTEGRATION
Date: 2026-12-18

## Executive result

A complete 1:50m alternative can provide geometry for all 177 current game countries plus the 28 missing sovereign countries. However, using the unsimplified 1:50m source across the whole map is much heavier than the current reduced 1:110m map. Do not replace the live map with raw 1:50m data without simplification and Android profiling.

## Source and reproducibility

- Source: Natural Earth 1:50m Admin-0 Countries GeoJSON.
- Pinned source commit: `ca96624a56bd078437bca8184e78163e5039ad19`.
- Source file: `geojson/ne_50m_admin_0_countries.geojson`.
- Selected roster: current 177 ISO3 IDs plus the approved-for-research 28 missing sovereign IDs.
- Result: all 205 requested IDs found exactly once in the source; no missing or duplicate IDs.
- The 28 new countries are available in the same 1:50m layer; the 1:110m source contains none of those 28.

## Size comparison

| Metric | Current live map | 205-country 1:50m candidate |
|---|---:|---:|
| Country features | 177 | 205 |
| Coordinate positions | 4,729 | 98,705 |
| Polygon groups | 289 | 1,535 |
| Rings | 289 (existing validator baseline) | 1,547 |
| Compact normalized JSON characters | 128,258 current file | 2,251,138 candidate estimate |
| Coordinate increase | baseline | 20.87× |
| Compact JSON text increase | baseline | 17.6× |

The 205-country candidate uses the existing runtime property names: `name`, `iso3`, `continent`. It was measured in memory only; no 2.25 MB candidate file was added to runtime or repository.

The 1:50m source has 242 features and 99,613 coordinate positions overall. The selected 205-country roster contains 98,705 positions. The selected roster is large because many current large countries (Canada, Russia, USA, Antarctica, Indonesia, China, Greenland, Chile, Norway, Brazil, Australia, India) have much more detailed coastlines at 1:50m.

## Structural validation of the selected 205-country source subset

Performed on the selected in-memory source features:
- 205 features; 205 unique requested ISO3 IDs.
- 1,535 polygon groups and 1,547 rings.
- 98,705 coordinate positions.
- No missing or duplicate IDs.
- No unsupported geometry types, empty polygons/rings, short rings, unclosed rings, non-finite coordinates, or longitude/latitude range violations.

This is structural validation, not full GIS topology certification. It does not certify that all neighboring boundaries are crack-free or non-overlapping.

## Focused 32-feature microstate package checks

The 28-country candidate plus four same-scale neighbors (ITA, FRA, AUT, CHE) was checked:
- 32 features, 93 polygons, 95 rings, 2,688 positions.
- No duplicate IDs, short/unclosed rings, invalid coordinates, zero-length edges, proper ring self-crossings, or holes whose first point lies outside the exterior ring.
- For VAT–ITA, SMR–ITA, AND–FRA, LIE–AUT and LIE–CHE, 100×100 candidate-interior sampling found no sampled overlap in either direction; 50×50 reverse sampling also found no overlap.
- Segment tests found zero proper boundary crossings for those five pairs.

These checks are focused and computational. They are not a replacement for a full topology-aware GIS validation of the entire world layer.

## Why replacing only four neighbors is insufficient

When the 1:50m ITA/FRA/AUT/CHE subset is compared against the remaining current 1:110m map, some interior sample points still overlap other old-scale countries:
- CHE candidate overlaps sampled DEU interior points.
- FRA candidate overlaps sampled BEL, LUX, DEU, and BRA interior points (BRA is the French Guiana / overseas-border scale interaction to inspect).
- AUT candidate overlaps sampled SVN and CZE interior points.

This confirms that mixing four 1:50m neighbor geometries with the rest of the 1:110m map does not provide a globally consistent border layer. A true all-50m alternative would need to replace all relevant country geometries together, not only the four microstate neighbors.

## Recommendation

Do not integrate raw 1:50m data as-is. The estimated 20.87× coordinate increase and 17.6× compact JSON text increase are too large to accept without measurement on the target Android device.

Safer research path:
1. Use an offline topology-aware simplification process on the complete 205-country 1:50m source, not on isolated countries.
2. Preserve small-country shapes; do not drop microstates or enlarge their actual geography.
3. Produce several review-only simplification candidates with different point budgets, while retaining the unsimplified source as immutable reference.
4. Validate all 205 IDs, rings, holes, shared borders, and representative small-country geometry after simplification.
5. Compare candidate coordinate count and file size with the current 4,729-position baseline.
6. Only after the data checks pass, run the existing Godot headless tests and a manual Android build/profile. Measure map-load time, FPS/frame time, memory, pan/zoom responsiveness, and small-country selection on the same device/build settings.
7. Do not add an Android runtime dependency or change live game data without separate approval.

Mapshaper is already documented in `RESEARCH_SOURCES.md` as an offline-only candidate for topology-aware data preparation; its documented caveats still apply. Do not install or add it as a project/runtime dependency in this step.

## Approval boundary

This is a feasibility audit only. No runtime GeoJSON, GDScript, UI, gameplay systems, project dependencies, or CI workflows were changed. The existing 177-country map remains the runtime source. All 28-country and four-neighbor data remain review-only.


## Next-step QA checklist

See `COUNTRY_ROSTER_SIMPLIFICATION_ACCEPTANCE_CHECKLIST.md`. Official Mapshaper documentation was reviewed. Important: exact coordinate matching is required for shared-arc detection; automatic cleaning can alter gaps/overlaps; simplification may introduce intersections; `keep-shapes` does not guarantee every multipart island part survives. Any experiment must process all 205 countries together, preserve the original source, validate all island parts and shared borders, and be benchmarked on Android. No simplification has been run.
