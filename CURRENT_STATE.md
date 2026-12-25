# CURRENT STATE — Grand Strategy Mobile

Last updated: 2026-12-22 (province zoom depth). Read this file first at the start of each session.

## Project identity and working rules
- Active project: `merik0/grand-strategy-mobile` (Godot 4.x, Android; user's device Samsung Galaxy S9+, Android 10).
- Preserve the existing repository and working game. Do not rewrite from scratch, replace working systems, or create duplicate implementations.
- User is not a programmer and works from a phone: explain technical matters in plain Turkish and perform repository work directly where possible.
- Do not add tools, plugins, libraries, dependencies, delete files, change game systems, or alter gameplay without explaining the proposal and receiving explicit approval.
- No paid sources/services. Check source licenses and Godot/Android compatibility before proposing integration.
- Research and validation first. Do not import unverified geometry or promote uncertain data mappings.
- Keep Actions workflows manual-only unless user explicitly approves changing triggers. Do not claim a workflow or device test passed unless evidence exists.
- Update this file at session end. Keep history in PROGRESS.md and SESSION_SUMMARY.md; do not repeat completed research.

## Verified current state
- Latest user-tested Android debug APK: #20, workflow run ID `50469207026`, successful export; artifact `GrandStrategyMobile-debug-apk` (ID `17302167840`). APK #20 remains the known-good baseline and is still the newest build installed on the phone.
- Newer builds exist on branch `fix/phase1-map-render-packaging` only: Godot validation run #441 and Android debug APK run #21 both succeeded on 2026-12-22. APK #21 contains the three fixes but has **not** been installed on the phone yet; it is not a replacement baseline until the user confirms it.
- APK #20 is installed and tested on the user's Android phone. User reports the game no longer freezes during map interaction.
- Device screenshot: landscape layout, 177 countries visible, zoom 0.86, 53 FPS while static, Godot static memory 34.0 MB, 1,353 objects. Static FPS is not a pan benchmark.
- Two device recordings show the map remains visible, country selection/highlighting works, and pan/zoom interaction continues. Sampled movement FPS still fluctuates and can reach around 20; no controlled average or stable 2x improvement is established.
- Existing runtime map remains `data/world_countries.geojson` with 177 country features. On 2026-12-22 three rings (SAH, TKM, ATA polygon 7) were restored from the pinned Natural Earth 1:110m source because the reduced versions self-intersected and failed triangulation; the file now has 5,152 coordinate positions (was 4,729), same 177 features and IDs. The country information panel currently shows name, ISO3, and continent only; no strategic country stats are implemented.
- The renderer optimization and tests are in place; Godot validation run #440 passed all 16 checks. Run #441 (2026-12-22, branch) passed all checks including the new world-geometry test and the packaging-filter assertion; 11/11 SceneTree tests pass locally on Godot 4.4.1.
- APK packaging is fixed: `export_presets.cfg` now excludes `data/review/*`, and the APK #21 artifact contains only `assets/data/world_countries.geojson` (previously three review-only files, 641,387 bytes raw, were shipped).
- Release builds no longer disable `_process`; diagnostics follow an explicit `diagnostics_enabled` flag.
- GIS validation (offline, shapely 2.2.0 / GEOS 3.13, not a game dependency) closed the 2026-12-19 blocker: pinned 1:50m Admin-0 205-country subset is 205/205 selected, 0 invalid geometries, `coverage_is_valid` True; pinned 1:10m Admin-1 roster subset is 4,138 provinces with exactly 1 invalid geometry (Brazil/Goiás, already recorded) and `coverage_is_valid` True.
- Two proposals await user approval: `docs/PROVINCE_SYSTEM_IMPLEMENTATION_PLAN.md` (province system, 3-country prototype: TUR/NLD/CHE) and `docs/MICROSTATE_MARKER_SOLUTION.md` (16 markers for countries without polygons). No province or marker code exists yet. APK #20 export succeeded. Android interaction is user-tested, but exact isolated zoom-button/pinch-release and sustained-session tests remain incomplete.
- A three-country province prototype now exists on branch `feat/province-prototype`: 122 provinces (Turkey 81, Netherlands 15, Switzerland 26) with Turkish names, province selection, ownership display and save/load. It has passed headless tests only; it has **not** run on the phone.
- The 74 unmatched Admin-1 parent-code rows remain review-only and unapproved. The remaining 174 roster countries are not imported; scaling is blocked until the phone test passes.
- CI uses Godot 4.4.1; user has previously reported Godot 4.8.stable in their editor. Keep these contexts distinct.

## Exact point where work stopped
- APK #20 is the current device-tested build; preserve it as the known-good baseline and do not make another renderer optimization without profiling evidence.
- The map foundation is visibly working in landscape: world map, country selection, country identity panel, pan and zoom interaction.
- Next task: the user installs the province prototype APK, zooms into Turkey/Netherlands/Switzerland, taps provinces, saves, reloads and changes an owner, and reports FPS and behaviour. Only then does P9 (scaling to all 177 countries) start. Microstate markers remain a separate, unapproved task.
- Do not repeat the 74-code source join, candidate CSV validation, map-local geometry cache work, or APK #20 build/test.

## Remaining work
1. Complete explicit Admin-1 parent/territory policy review; no ambiguous mapping may be guessed. (The 74 unmatched parent codes remain unapproved.)
2. Complete province geometry topology and mobile-size/performance validation before any runtime import.
3. After a validated province/ownership foundation exists, begin the smallest playable strategic slice: country overview, simulation time, province ownership/AI tick, and save/load, staying within GAME_FEATURES.md.
4. Continue Android profiling only with repeatable, comparable measurements; preserve APK #20.
5. Keep all GitHub Actions workflows manual-only.
 
## Key continuity documents
- `AI_SESSION_PROTOCOL.md`
- `MASTER_PROJECT_RULES.md`
- `CONTINUE_HERE.md`
- `ROADMAP.md`
- `PROGRESS.md`
- `RESEARCH_SOURCES.md`
- `ASSET_SOURCES.md`


## 2026-12-18 — Evidence-based Admin-1 parent candidate crosswalk created
- Retrieved the Natural Earth 10m Admin-0 Map Units and Sovereignty GeoJSON layers from the Natural Earth Vector GitHub mirror, pinned at commit `ca96624a56bd078437bca8184e78163e5039ad19`. Verified feature counts: 298 map units and 209 sovereignty features. Natural Earth official page identifies these downloads as version 5.1.1.
- Joined all 74 existing unmatched Admin-1 parent codes to the source map-unit layer by exact `ADM0_A3`. All 74 had a source feature; no name-based guessing was used for this join.
- Created `data/review/admin1_unmatched_parent_candidates.csv` with source sovereign name/code, source TYPE/LEVEL, source ISO_A3, candidate game-country name/ISO3 where the sovereign name exactly matches a current map country (plus explicit canonical aliases United States of America→USA and United Kingdom→GBR), status, decision note, and pinned source evidence.
- Candidate table covers 74 rows / 458 Admin-1 features: 43 `SPECIAL_POLICY_REVIEW` rows have a parent candidate among the current 177 map countries (Netherlands NLD, United Kingdom GBR, Finland FIN, USA, Australia AUS, France FRA, New Zealand NZL, Denmark DNK, China CHN, Kazakhstan KAZ, Cuba CUB); 31 `NO_CLEAR_PARENT` rows have no corresponding parent in the current 177-country game map or are explicitly indeterminate. These are review candidates, not approved game mappings.
- Important: the source layer's `TYPE` includes Country, Dependency, Disputed, Lease, Geo unit, Indeterminate, and Sovereign country. Even when a sovereign parent matches an existing game country, do not attach the geometry until the user/game design decides whether that territory is a separate playable unit, merged, excluded, or specially handled. Independent microstates absent from the 177-country map must not be assigned to a different state.
- Original `data/review/admin1_unmatched_parent_crosswalk_review.csv` remains unchanged; no source geometry, game runtime data, scripts, or dependencies changed. No rows were approved or imported.
- Source provenance: official Natural Earth 10m Admin-0 Details page https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-details/ ; pinned source files in https://github.com/nvkelso/natural-earth-vector/tree/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ .
- Next: validate the new candidate CSV mechanically (74 unique codes, 458 summed features, every candidate has source evidence, only known statuses), then review special cases and prepare a short user decision summary. Do not repeat the source discovery, exact join, or direct ISO3 comparison. Do not import Admin-1 geometry without explicit validation and approval.


## 2026-12-18 — Admin-1 parent review guide prepared
- Added `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` as a review-only explanation of the 74 unmatched codes. It groups all 43 candidate associations (137 features) by current game-country candidate and all 31 no-clear-parent codes (321 features) by Natural Earth source TYPE.
- The 31 no-clear-parent rows consist of 28 source `Sovereign country` entries (311 features) absent from the current 177-country candidate-parent set, one `Geo unit` (ATG, 8 features), and two `Indeterminate` entries (KAS and PGA, 2 features total). No sovereignty or parent assignment is inferred for the indeterminate entries.
- The 43 candidate associations are split by source TYPE: 28 `Dependency`, 9 `Country`, 2 `Disputed`, 2 `Geo unit`, and 2 `Lease`. These TYPE labels are source classifications, not approved game ownership rules.
- Mechanical totals were checked against `admin1_unmatched_parent_candidates.csv`: 74 unique codes, 458 features total; 43 / 137 in `SPECIAL_POLICY_REVIEW`, 31 / 321 in `NO_CLEAR_PARENT`. All rows remain review-only; no geometry was attached or imported.
- Next: review the proposed treatment choices for the 43 special-policy rows and decide whether the current game map should omit or later add the 28 sovereign-country entries missing from the 177-country map. Do not alter game data or import geometry until the user explicitly approves the policy decisions.


## Immediate next step
Current project state updated: the Admin-1 candidate CSV has been validated and the review guide is now committed. Continue with the 43 special-policy rows and the 31 no-clear-parent rows using the guide; no mappings are approved.


## 2026-12-18 — Admin-1 source-TYPE decision matrix added
- Expanded `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` with a decision matrix grouped by the exact Natural Earth `TYPE` values in the candidate CSV: Country (9 codes / 36 features), Dependency (28 / 87), Disputed (2 / 2), Geo unit (3 / 18), Lease (2 / 2), Sovereign country (28 / 311), and Indeterminate (2 / 2).
- Added exact code lists for each TYPE and a consistency rule: any future parent attachment must have an explicit, version-controlled approval mapping; source sovereign association alone is not approval.
- This is still research/documentation only. No rows were approved, no game design policy was selected, no geometry/runtime data/scripts/dependencies changed.
- Next: obtain the project owner's policy decisions for the categories/codes, then create an approved mapping only from those explicit decisions. Keep all unresolved entries review-only; do not start geometry import yet.


## 2026-12-18 — Future 28-country expansion direction and mobile geometry audit
- User approved the future goal of including the 28 sovereign-country entries missing from the current 177-country map. This is a planning decision only, not permission to import geometry or change runtime/gameplay code.
- Recorded the decision and evidence in `data/review/COUNTRY_ROSTER_EXPANSION_DECISION.md`.
- Pinned Natural Earth source audit: 1:110m Admin-0 Countries has 177 features and none of the 28 target codes; 1:50m has all 28 with 798 coordinate points (selected subset 111,266 serialized characters); 1:10m has all 28 with 5,024 points (selected subset 204,991 characters).
- Existing game map baseline: 177 features, 4,729 coordinate points, 128,258 characters. The 1:50m target subset is about +16.9% raw coordinate points; the 1:10m subset is about +106.2%. These are data-size comparisons, not FPS/RAM benchmarks.
- Recommendation: retain the current 1:110m map as baseline and evaluate a separate review-only 1:50m subset for the 28 countries; do not replace the whole map or import anything yet. Validate geometry, IDs, topology, then profile FPS/load time/memory on Android before implementation.
- No geometry, runtime data, scripts, dependencies, or gameplay systems changed. The 28-country future goal is approved; actual data integration still requires a separate approval.
- Exact next task: create and validate a review-only 1:50m candidate subset for the 28 codes, outside runtime paths. Do not import it into the game.


## 2026-12-18 — 1:50m candidate subset prepared (review-only)
- Created `data/review/country_roster_28_candidates_50m.geojson` from the pinned Natural Earth 1:50m Admin-0 Countries source. The file is outside runtime paths and marked review-only.
- Mechanical validation passed: 28 features, 28 unique target codes, no missing/duplicate codes, no overlap with the existing 177 ISO3 values; 73 closed rings; all 798 coordinate positions finite and within longitude/latitude bounds.
- Candidate file is 215,128 characters pretty-printed. Polygon self-intersection/topology, visual quality, and Android performance remain unverified.
- Inspected `scripts/main.gd`: current runtime loads only `data/world_countries.geojson`, precomputes cached country shapes, and culls drawing by screen bounds. The new candidate file is not loaded and has no effect on the game.
- No runtime code/data, geometry import, dependencies, or gameplay changed.
- Exact next task: deeper topology/geometry validation of the 28 review candidates, then assess visual legibility at zoom levels. Keep candidate review-only; no runtime integration without separate approval.


## 2026-12-18 — Deeper geometry checks for 28-country candidate
- Checked all 73 candidate rings: no within-ring segment self-intersections detected; all rings are exterior rings (no holes); all are closed and clockwise.
- Existing map winding is also predominantly clockwise (288 CW, 1 CCW), so no winding transformation is proposed.
- Small-country visibility risk recorded: Vatican, Monaco, Nauru, San Marino, and Liechtenstein have very small geographic extents and may be hard to see/tap at far zoom.
- This is not full GIS certification: cross-feature overlap, Godot visual rendering, tap behavior, and Android FPS/RAM/load-time remain unverified.
- Next: assess visual legibility/selection at representative zoom levels without changing runtime data; maintain review-only status.


## 2026-12-18 — Small-country screen-size and loader-compatibility audit
- Inspected existing `scripts/main.gd`: map zoom range is 0.65–4.0; rendering draws polygons; selection requires point-in-polygon and has no minimum hit radius/nearest-country assist.
- At 846×411 viewport, approximate scale is 2.10 px/degree at zoom 1.0 and 8.4 px/degree at max zoom 4.0. Largest single polygon at max zoom remains tiny: Vatican ~0.10×0.07 px, Tuvalu ~0.18×0.58 px, Monaco ~0.51×0.33 px, Nauru ~0.43×0.52 px, San Marino ~0.99×0.80 px, Liechtenstein ~1.10×1.79 px. Estimates from geometry bounds, not rendered tests.
- Raw polygon tap selection is therefore not reliable for several microstates. Future solution should avoid distorting geometry and consider zoom-aware inset/marker selection or a searchable country list; requires UI design approval.
- Found data integration mismatch: current loader expects properties `name`, `iso3`, `continent`; Natural Earth 1:50m candidate provides `ADMIN`, `ADM0_A3`, `CONTINENT`. Direct load would result in fallback/empty identifiers. A deliberate field-normalization step is required before integration.
- Candidate remains review-only; no runtime or UI changes. Next: document a safe normalization/selection design proposal and verify it with tests before requesting implementation approval.


## 2026-12-18 — Normalization and small-country selection proposal
- Created `data/review/COUNTRY_ROSTER_NORMALIZATION_AND_SELECTION_PROPOSAL.md`. It defines required field mapping (`ADMIN → name`, `ADM0_A3 → iso3`, `CONTINENT → continent`), data/interaction/Android test gates, and a non-distorting small-country access approach.
- Verified all 28 source label coordinates exist, but only 25 are inside their corresponding geometry; VAT, STP, VCT label points are outside. Do not blindly use source label coordinates as hit markers.
- Proposed future approach: preserve true polygon geometry, provide searchable country access and consider separated zoom-aware markers/insets; ambiguous nearby microstates must require a clear choice. No UI/code change is approved or made.
- Next: review cross-feature geometry overlaps and dateline edge cases; then update final import/test checklist. Keep all candidate files review-only.


## 2026-12-18 — Existing-map neighbor compatibility warning
- Compared all 28 Natural Earth label points against current 177-country polygons. VAT and SMR label points fall inside current Italy; AND inside current France; LIE inside both current Austria and Switzerland.
- This is a point-level scale/generalization warning, not proof of full polygon overlap. It means the 1:50m microstate polygons cannot safely be appended without checking neighbor borders.
- Existing selection iterates country shapes in dataset order, so if current coarse neighbor geometry covers a new microstate, it may select the old neighbor first. Future integration must test border geometry and selection order.
- Next: perform polygon-level overlap/border analysis around these four countries and neighbors. Keep candidate review-only; no runtime edits.


## 2026-12-18 — Polygon-level mixed-scale overlap check
- Current 1:110m neighbor geometry contains sampled portions of the new 1:50m microstate polygons: VAT inside ITA 100%; SMR inside ITA 100%; AND inside FRA 59.4%; LIE inside CHE 100% and AUT 45.5% (40×40 interior sampling). Other 24 candidate countries had no sampled overlap in the broader 30×30-per-polygon scan.
- Added review-only same-scale neighbor candidate file `data/review/country_roster_4_neighbors_50m_candidates.geojson`: ITA/FRA/AUT/CHE, 1,890 coordinate positions. Sampling candidate interiors against 1:50m neighbors found 0 interior points inside each neighbor for all five affected pairs.
- Same-scale 50m neighbor borders appear more compatible, but formal GIS topology and shared-boundary validation remain outstanding.
- Replacing the four 1:110m neighbor geometries (109 points) with 1:50m equivalents (1,890 points), plus 798 new country points, yields estimated total 7,308 vs current 4,729 (+54.5%). This is not an FPS/RAM benchmark.
- Recommendation: do not append the 28 alone; test a coordinated same-scale neighbor update as review-only, then benchmark Android. No runtime changes.


## 2026-12-18 — Full 205-country 1:50m feasibility audit
- Created `data/review/COUNTRY_ROSTER_205_FULL_50M_FEASIBILITY.md`.
- Pinned Natural Earth 1:50m source contains all 177 current country IDs plus all 28 target IDs: 205 unique features, no missing IDs.
- Selected 205-feature raw 1:50m subset: 98,705 coordinate positions, 1,535 polygons, 1,547 rings. Structural checks found no missing/duplicate IDs, unsupported geometries, short/unclosed rings, invalid coordinates, or empty polygons/rings.
- Current live map: 4,729 coordinate positions. Full 205-country 1:50m selection is 20.87× the points; estimated compact normalized JSON 2,251,138 chars vs current file 128,258 chars (17.6×).
- 1:110m source contains none of the 28 missing sovereign IDs, so adding them while keeping the old-scale roster creates mixed-scale border conflicts. Updating only four neighbors also leaves overlap samples against DEU/BEL/LUX/BRA/SVN/CZE.
- Recommendation: do not load raw 1:50m. Investigate whole-world topology-aware simplification of all 205 countries, preserve microstates, then validate and benchmark on Android. Mapshaper remains offline-only research; no new runtime dependency.
- No runtime data, scripts, UI, gameplay, project dependencies, or CI workflows changed. All candidates remain review-only.
- Next: prepare a simplified-data acceptance checklist and review Mapshaper's documented topology/keep-shapes workflow; no installation or integration without approval.


## 2026-12-18 — 32-feature coordinated 1:50m package validated (review-only)
- Revalidated the 28 new-country candidate and 4 same-scale neighbor replacement candidate files against the current 177-feature runtime roster.
- The 28 new-country features have 28 unique codes and names, with no collision against current runtime ISO3 values. The four replacement features are exactly CHE/ITA/FRA/AUT, all already present in the current map.
- Across all 32 features: Polygon/MultiPolygon only; 95 rings, all closed; all coordinate positions finite and within longitude/latitude bounds; no empty geometries or missing names/codes. Coordinate total: 2,688 (798 new-country + 1,890 neighbor replacement).
- Exact shared edge segments found for targeted pairs: VAT–ITA 5, SMR–ITA 6, AND–FRA 8, LIE–AUT 9, LIE–CHE 5. This supports compatibility for these specific shared borders but is not full GIS topology certification.
- Created normalized review-only package: data/review/country_roster_32_candidates_50m_review_only.geojson. It contains 32 features with name/iso3/continent, candidate role, source scale, and REVIEW_ONLY_NOT_RUNTIME_DATA status.
- Runtime map, scripts, UI, gameplay, dependencies, and workflows remain unchanged. No Android performance benchmark has been run. Estimated coordinated map geometry is 7,308 points (+54.5% versus 4,729), not an FPS/RAM measurement.
- Next: prepare a repeatable Android baseline-versus-candidate profiling checklist and inspect the existing manual build workflow. Do not import or switch runtime geometry without separate explicit approval.


## 2026-12-18 — Whole-world simplification QA plan
- Created `data/review/COUNTRY_ROSTER_SIMPLIFICATION_ACCEPTANCE_CHECKLIST.md`.
- Reviewed current Mapshaper official docs: shared topology is detected from exactly matching coordinates; `-clean` can snap/repair gaps and overlaps but must not be blindly applied to political borders; simplification may introduce intersections; `keep-shapes` does not guarantee every multipart island survives (it retains the part with the largest original bounding box).
- Checklist requires three review-only simplification levels (50%, 25%, 10% retention) only after separate approval, with all 205 countries processed together, original source preserved, all island parts checked, independent geometry/topology validation, and Android profiling.
- No Mapshaper processing, install, code, data, UI, gameplay, CI, or dependency changes performed. Next: hold at research checkpoint; any actual simplification run needs explicit approval because it modifies source-derived geometry.


## 2026-12-18 — Android map profiling plan prepared
- Inspected the live project map renderer and all three GitHub Actions workflows. The renderer currently loads only `data/world_countries.geojson`; `scripts/main.gd` has no FPS/memory monitor or performance logging.
- All three workflows (`android-apk.yml`, `gdscript-lint.yml`, `godot-validation.yml`) are manual-only via `workflow_dispatch`; no trigger or workflow change was made. Latest user-confirmed APK remains run #15 / commit `0720097fd916f37833e4826e632ef8f1e59f2040`; it is not a baseline benchmark.
- Added `data/review/ANDROID_MAP_PERFORMANCE_PROFILE_PLAN.md` describing repeatable baseline/candidate measurements for launch time, FPS, memory, pan, zoom, selection, and five-minute sustained use on the same Android device.
- Measuring an exported APK accurately will require a temporary debug-only in-game readout; this is a code change and has not been made. The candidate APK also requires a separate approved runtime integration step.
- Next: wait for explicit approval before adding temporary instrumentation or integrating the review-only 32-feature map package. Until then, preserve the working 177-country runtime map.


## 2026-12-18 — Temporary debug performance overlay implemented
- Added a non-interactive overlay to `scripts/main.gd` for debug builds only. It updates every 0.5 seconds and displays FPS, Godot static memory (MB), object count, loaded country count, and zoom level. Release builds do not create the overlay and disable the update loop.
- The memory value is Godot's static-memory monitor, not total Android process RAM or GPU memory. The overlay is set to ignore pointer/touch input to preserve map gestures.
- Added `tests/test_performance_overlay.gd` and inserted it into the existing manual-only `godot-validation.yml` workflow. Workflow triggers remain `workflow_dispatch`; no automatic Actions trigger was enabled.
- Commits: code `c164dc4261c951238aabd1c005e855850e6108a8`; test `d5a4029615021859d2f2ea53dc8ec0f891462ffb`; workflow step `2b8c23b0bf3dc7fcbac3a1ef618efa29fa460520`; profiling plan `a45c0385e83482a4e05a615bd8efb780c756a8cc`.
- Validation: static source inspection only. No Godot executable/gdtoolkit is available in this environment and no workflow-dispatch action is exposed by the connected GitHub tools. The new test and APK have not yet been run/built. Do not claim CI/device validation.
- Runtime country geometry remains the existing 177-country map; the 32-feature candidate remains review-only. Exact next task: execute Godot 4.4.1 manual validation, then build/install a debug APK and collect repeatable baseline metrics on the target Android phone. Do not import the candidate map in this task.


## 2026-12-18 — Follow-up review of debug performance overlay
- Reviewed the new overlay against the existing Godot 4.4.1 project structure. There is only one `_process(delta)` in `scripts/main.gd`; the diagnostics update at 0.5-second intervals and the overlay controls ignore mouse/touch input.
- Confirmed the displayed memory metric is `Performance.MEMORY_STATIC` (Godot static memory), not total Android process RAM or GPU memory. The FPS value is Godot's current FPS monitor; use repeated observations during the same scripted pan/zoom workload.
- Confirmed the new test checks debug overlay creation, required labels, and release-build absence; the validation workflow invokes it. All workflows remain manual-only. The APK workflow exports a debug APK, so the overlay should appear in that APK if the export preserves debug-build status.
- Reformatted newly added long lines in the test and metrics formatting to reduce lint noise.
- Local environment check: no Godot/Godot4 executable, gdtoolkit, or gdlint is installed. The connected GitHub tools expose read-only workflow inspection but no workflow-dispatch action. Consequently, the new test has not executed and no APK has been built from the instrumentation commit. The most recent Actions run remains the earlier successful Android APK run #15, not this code.
- Next: a manual run of `Godot project validation` and `Android debug APK` is still required. After installation, record at least three runs for idle, pan, zoom, selection, and five-minute combined use. Keep the 32-feature candidate outside runtime until those measurements and separate approval.

## 2026-12-18 — Performance overlay validation failure diagnosed and isolated
- Manual Godot validation run #433 failed only at step 12, Test debug-only performance overlay; steps 1–11 passed. Run used Godot 4.4.1 and commit c0780a6cb8d07128245ca1f1100d535a775bbaa9.
- Job log shows the test instantiated the full main.gd node and immediately inspected its overlay before the node's ready lifecycle had completed. That made the overlay assertion fail. The same test also unnecessarily loaded/drew the world map, producing three Invalid polygon data, triangulation failed renderer errors.
- Updated tests/test_performance_overlay.gd in commit 7be5cd0de14b429e2448b2c6bd29afc7306b1b5e to defer its test body and call only _create_performance_overlay() on an unattached main node. This isolates overlay behavior from world-data loading and map rendering; no gameplay/runtime code or map data changed.
- This is a source-level correction only. The revised test has NOT yet been rerun. Do not conclude that the polygon errors are resolved until the next run confirms they no longer appear; if they persist in a map-rendering test, investigate them separately.
- Exact next task: rerun the manual-only Godot project validation once, inspect the new result, and only then decide whether any map polygon issue remains. Do not build an APK until validation passes.

## 2026-12-18 — Overlay test assertion corrected after run #434
- Run #434: project import and tests 1–11 passed; step 12 failed because the test searched for the Label by a node path on an unattached main node. The overlay factory assigns the created Label directly to `main.performance_overlay`; the failing lookup was an invalid test assumption, not evidence that the overlay failed to create.
- Corrected `tests/test_performance_overlay.gd` to assert the script-owned `performance_overlay` reference and inspect its text. Commit: `9a28d7a43cacbaea80b4aa52f190cff47c0384e8`.
- The test remains isolated from world map loading. No runtime/gameplay/map data/workflow trigger/dependency changes. Revised test not yet run.
- Next: one manual Godot project validation run. Only if all steps pass, run Android debug APK workflow. Polygon errors were absent from run #434 logs for this isolated test; this does not yet constitute a full in-game map render validation.

## 2026-12-18 — First wide-map rendering optimization committed (not yet validated)
- User tested debug APK #16 on a Samsung Galaxy S9+ and reported FPS falls when zooming out. Screenshots show zoom 4.00 at 60 FPS and zoom 1.13 at 43 FPS; both show ~27.1 MB Godot memory and ~1,350 objects. This is consistent with increased world-map draw load, but is not yet a controlled benchmark.
- Inspected `scripts/main.gd` and `data/world_countries.geojson`: renderer expands 177 country features into 288 polygon parts and processes 4,717 outer-ring vertices. At wide zoom nearly all map parts are visible. Each part previously issued a separate border `draw_polyline` call (plus fills).
- Implemented a focused batching optimization in `scripts/main.gd`: collect all outer and interior-hole outline segments and submit them in one `draw_multiline` call. Country fill calls, selection logic, source geometry, and map architecture remain unchanged. Godot 4.4 CanvasItem docs explicitly state `draw_multiline` is faster than individual line calls for large amounts of disconnected segments.
- Added `tests/test_map_outline_batching.gd` and a manual-only workflow step to validate segment order, closure, and empty input. Commits: code `1185714008d8b554ade5cf69fec9339f643a5368`; test `573e6eedccb1397469c2d3cafc65d85f6544b311`; workflow `44f0cc55cc015242cc356a425980816798676bb2`.
- Not yet run in Godot/CI and not yet tested on device. Do not claim FPS improved until a new APK is installed and compared at the same zoom levels. If the test passes, build a new debug APK and request a comparable phone screenshot. Keep the previous APK as known-good until then.

## 2026-12-18 — Pan-time redraw cost investigation
- User confirmed the latest APK improved wide-zoom idle FPS; the remaining visible slowdown occurs while dragging/panning the map. Latest screenshots show 55 FPS at zoom 4.00 and 36 FPS at zoom 0.65, but the user clarifies that the noticeable drop is during map movement; treat screenshots as indicative, not controlled benchmarks.
- Inspected `scripts/main.gd`: every redraw recomputed `_map_scale()` and `get_viewport_rect()` indirectly inside `_world_to_screen()` for every polygon vertex, hole vertex, outline vertex, and bounds corner. During panning, `camera_offset` changes and `queue_redraw()` triggers this path repeatedly.
- Committed a low-risk optimization: calculate `map_scale` and `map_center` once per `_draw()` and use `_world_to_screen_cached()` for all map vertices/bounds in that draw. No geometry, country data, selection logic, pan input, or visual styling changed.
- Commit: `10e7ad1a8ad1f71a0c7c91323cd1fd396f05e55d`.
- Pending: Godot validation and new APK; do not claim a measured FPS improvement until user compares pan movement on device. Next action: run manual Godot validation; if green, build debug APK and ask only for one short pan test.

## 2026-12-18 — APK #18 pan-performance test and next optimization
- Latest verified validation run #437 (`50336444128`) completed successfully; Android debug APK run #18 (`50336608590`) completed successfully at commit `fd9bfac35b083515cd9a411ba6135654192472c3`.
- User installed and tested APK #18. Screenshots show 60 FPS at zoom 4.00 (close view) and 26 FPS at zoom 0.85 (full-world view while moving). User's explicit conclusion: zooming out alone is not the primary issue; moving/panning the map causes the FPS drop. Treat these as observed snapshots, not controlled averages.
- The previous change (`_world_to_screen_cached`, calculate map scale/center once per `_draw`) was validated by CI but did not sufficiently resolve pan-time slowdown. Do not repeat this optimization.
- Current renderer still allocates and fills screen-space `PackedVector2Array` objects for each visible country's outer ring, holes, hole outlines, and outlines on every `_draw`; it also rebuilds a large `border_segments` array each redraw. This is the next likely source of avoidable CPU/allocation cost.
- Next planned optimization: cache draw-ready geometry per zoom/viewport (or store local projected geometry once and use a CanvasItem transform for camera translation), rebuilding only when zoom or viewport changes. Preserve country order, fill/selection colors, hole cutouts, border appearance, culling, touch picking, and HUD transform. Inspect Godot 4.4.1/4.8 compatibility and add tests before changing renderer. Avoid negative-scale polygon transforms unless winding/triangulation is verified.
- No geometry-cache implementation has been committed yet. Do not claim improvement until a new APK is tested on the user's phone. Next action: implement cache conservatively, validate in CI, then create a new debug APK and request one short pan test.

## 2026-12-18 — First map-local geometry cache implementation (validation pending)
- Continued from APK #18 pan test. Confirmed latest successful baseline remains validation #437 and Android APK #18 at commit `fd9bfac35b083515cd9a411ba6135654192472c3`; no newer workflow run exists yet.
- Implemented a conservative cache in `scripts/main.gd` (commit `99eafedc9efca3aae8301fdb1e05029381bd44fb`): project outer rings, holes, outer/hole outlines, projected bounds, and per-shape border segments into map-local screen coordinates only when map scale or viewport size changes. During pan, use `draw_set_transform(map_center, 0, Vector2.ONE)` to translate cached geometry; restore identity transform before drawing HUD. Selection fill remains dynamic; visible-shape culling and draw order remain in place.
- Added `tests/test_map_geometry_cache.gd` (commit `21a7e0e552873b83bc5ed32df1a61da026e5c4cb`) covering projected rings, positive projected bounds, hole projection, cached border segment count, pan independence, and scale rebuild.
- Added the test to `.github/workflows/godot-validation.yml` (commit `67c99be4d456ad35127babce8dd13946689a749c`). Workflow remains manual-only. No Godot runtime is available in this chat and GitHub tools expose no workflow-dispatch action, so the new code/test have NOT been executed yet. Do not build APK or claim FPS improvement until validation succeeds.
- Next: user manually starts `Godot project validation` once. Inspect its result and fix any parse/runtime/test failure. Only after green validation should Android debug APK be built; then request one comparable pan test. Do not repeat the earlier per-draw transform-hoisting optimization.


## Latest verified state — map geometry cache validation passed (2026-12-18)
- Godot project validation run #439 (50338659752) completed successfully on commit 8e08628f5eb76902eaf3594903f45f855e57e938.
- Run #438 failed only because the new geometry-cache test expected 12 outline points; the fixture actually produces 14. Corrected the test expectation in commit 8e08628f5eb76902eaf3594903f45f855e57e938; run #439 passed.
- All 16 validation/test steps passed, including Godot 4.4.1 import/scripts, country picking, spatial grid, UI/layout, map interaction, performance overlay, batched outlines, cached projected geometry, landscape/touch settings, country map schema, and JSON validation.
- The map-local geometry cache is now CI-validated. This does NOT prove improved Android FPS or guarantee visual correctness on the user's device. No new APK has yet been built from this commit.
- Exact next task: start the manual Android debug APK workflow for current main (android-apk.yml), inspect its result/artifact, then ask the user to install and do one comparable far-zoom pan test. Compare with APK #18's observed ~26 FPS while moving at zoom 0.85. Do not claim a gain before device measurement.
- Keep workflows manual-only; do not change triggers. Preserve the existing 177-country runtime map and all gameplay. No new features or map-data integration.


## 2026-12-18 — Android debug APK #19 built successfully; device pan test pending
- Android debug APK workflow run #19 (`50382836147`) completed successfully on commit `ccebaea21c0b04d948943f98ec753ab452fe6f1b`.
- Export job passed all steps: Java 17, Android SDK tools, Godot 4.4.1/export templates, project import/export, and artifact upload.
- Artifact: `GrandStrategyMobile-debug-apk`, artifact ID `17264382571`, 26,905,329 bytes (~25.7 MiB), SHA-256 `a5ce6e2d2cd1002986f3e8045bddffb37167325e644fcf0f97f62e5d063b1776`; expires 2026-12-25 20:35 UTC. Download it from the run page's Artifacts section.
- This APK contains the map-local geometry cache at validated commit ccebaea. CI export success is not a phone rendering/performance result.
- Exact next task: user installs APK #19 and checks that the map opens, then pans the full-world map at zoom about 0.85 and reports the FPS shown by the debug overlay. Compare with APK #18's prior observed ~26 FPS while panning at zoom 0.85. Also confirm no missing map, holes, borders, or touch issues. Do not claim improvement until this device test is reported.


## 2026-12-18 — APK #19 on-device recording reviewed
- User supplied a 26.5-second Android screen recording after installing APK #19. Map loads and remains visible; 177 countries are reported by the debug overlay. Country highlighting/selection and zoom interaction appear to work; no obvious missing-map or broken-border artifact is visible in the sampled frames.
- Debug overlay memory stayed around 33.9–34.0 MB; object count around 1,354–1,376.
- FPS samples in the recording varied widely: about 59 at the opening, 34–55 through early interactions, 35 around 11–13 s, then 23 at 13.5–14 s and 19 at 14.5–15 s, 21 at 17–17.5 s, rising again to 40–60 later. The overlay at 14.5 s showed zoom 0.65 and 19 FPS. These are instantaneous samples, not a controlled average; recording shows map movement/zoom but the exact gesture intervals are not isolated.
- Prior APK #18 reference was about 26 FPS while panning at zoom 0.85. APK #19's lowest observed far-zoom interaction sample (19–23 FPS at zoom 0.65) does not demonstrate an improvement and may be worse, but this is not a fair apples-to-apples benchmark because zoom and gesture duration differ.
- Next: do not make another optimization blindly. Ask user to confirm whether the 19–23 FPS segment was while continuously dragging the map. If yes, plan a controlled same-zoom/same-motion comparison or inspect draw/cache invalidation and rendering path before further code changes. Preserve current working build; no regressions reported so far.


## 2026-12-18 — Follow-up pan optimization committed; validation pending
- User confirmed the 19–23 FPS segment in APK #19 occurred while actively dragging the map, not during zooming. Treat pan-time slowdown as confirmed.
- Inspected `scripts/main.gd`: despite cached per-shape geometry, `_draw()` recreated a large `border_segments` PackedVector2Array and appended each visible shape's cached border segments on every redraw/pan frame.
- Implemented a focused follow-up: add `draw_border_segments`, aggregate all cached border segments once inside `_rebuild_draw_geometry_cache()`, and draw that stable combined buffer directly during `_draw()`. This removes the per-pan-frame border-array allocation/copy loop. CanvasItem clipping handles offscreen border segments; per-country fill culling, order, holes, selection, touch/picking, HUD, source geometry, and zoom/viewport cache rebuild behavior remain unchanged.
- Runtime code commit: `eea55eea756ae80c913d008e1f3b2be67822cc3b`. Added a test assertion that the combined border buffer is aggregated to the expected size when the geometry cache rebuilds; test commit: `657bcd95b46e04647476b27f92f5856d896a8ab4`.
- This change is not yet Godot-validated or device-tested. Do not build another APK until the manual Godot validation workflow passes. Next exact action: user manually starts `.github/workflows/godot-validation.yml` once; inspect result. If green, manually run Android APK workflow and compare pan FPS at the same zoom (~0.85) against APK #18 (~26 FPS) and APK #19 (19–23 FPS at zoom 0.65 during pan). Do not claim improvement until measured.
- Keep workflows manual-only; no new features or map-data changes.


## 2026-12-19 — Pan-time border-buffer optimization validation passed
- Godot validation run #440 (`50469113113`) completed with `success` on main at `bebff54561b2276df9e0bd0cebc01cd5f46397f4`.
- All 16 validation/test steps passed, including Godot 4.4.1 project import/scripts, map outline batching, cached projected geometry, and the new combined border-buffer cache assertion.
- The follow-up optimization (`eea55ee`) now builds a single combined border-segment buffer when the geometry cache rebuilds, instead of allocating/appending a large temporary border array on each pan redraw. Test assertion added in `657bcd9`.
- CI success confirms parsing/import and test invariants only; Android rendering and FPS improvement remain unverified. Next: manually start Android debug APK workflow (`android-apk.yml`) for latest main, inspect artifact, then have user install and test continuous far-zoom panning at a comparable zoom around 0.85. Compare against APK #18 (~26 FPS at zoom 0.85) and APK #19 (19–23 FPS while panning at zoom 0.65). No performance claims until same-condition device measurement.
- Preserve manual-only workflows and all existing gameplay/map data; no additional optimization until APK #20 is measured.


## 2026-12-19 — Android debug APK #20 built successfully
- Android debug APK workflow run #20 (`50469207026`) completed with `success` on commit `20361dc4322d27c3f730b708f9475f41b13ff82b`.
- All export steps passed: Java 17, Android SDK tools, Godot 4.4.1 and Android export templates, temporary debug signing, project import/APK export, and artifact upload.
- Artifact: `GrandStrategyMobile-debug-apk`, artifact ID `17302167840`, size 26,905,422 bytes (~25.7 MiB), expires 2026-12-26 09:12:47 UTC. Download from the workflow run page's Artifacts section: https://github.com/merik0/grand-strategy-mobile/actions/runs/50469207026
- This confirms APK packaging/export only. No phone installation, rendering, or FPS improvement has yet been verified.
- Next exact task: user installs APK #20 and performs one continuous far-zoom pan test around zoom 0.85, recording the FPS. Compare with APK #18 (~26 FPS at zoom 0.85 while moving) and APK #19 (19–23 FPS while moving at zoom 0.65; not directly comparable). Also check map visibility, borders/holes, selection, and touch. Do not claim a performance gain until device results are available.


## 2026-12-19 — APK #20 first on-device video reviewed
- User installed/tested APK #20 and supplied a ~37.9-second screen recording.
- Map loads and remains visible; 177 countries are shown. Country selection/highlighting visibly works in the recording (Niger and Brazil selected); no obvious missing-map or major border-rendering regression is visible in sampled frames.
- The prior still screenshot at zoom 0.86 showed 53 FPS, ~34.0 MB Godot static memory, 1,353 objects, and 177 countries.
- FPS samples read from the video overlay at roughly one-second intervals varied substantially: approximately 17–58 FPS, with several movement/zoom interaction samples in the low 20s and several samples in the 40s–50s. These are instantaneous overlay readings, not a controlled average. The recording includes changing zoom and map movement, so it is not an apples-to-apples continuous pan benchmark.
- Do not claim a stable 2× pan improvement from the 53 FPS still image. Current evidence suggests improved high-FPS moments but persistent frame-time drops during interaction.
- Next: request one controlled test at zoom about 0.85: hold zoom constant, continuously drag the map for 8–10 seconds, then stop for 3–5 seconds. Capture FPS during both phases. Compare with APK #18 (~26 FPS while panning at zoom 0.85). Avoid another code optimization until this controlled result is available.


## 2026-12-19 — APK #20 follow-up continuous interaction video
- User supplied a second ~39.3-second screen recording and reports that the game feels better because it no longer freezes during map interaction.
- Sampled frames show the map remains rendered and responsive while its position/zoom changes; no obvious full-screen hang or map disappearance is visible. The debug overlay continues updating.
- FPS samples visible in the recording include about 58 at zoom 0.65 initially, around 20 during some interaction intervals, 30–48 at other points, and 53–54 near the end after interaction. Static memory remains about 34.1 MB and object count about 1,384–1,385.
- Around the later continuous movement segment, zoom is approximately 0.83 and the overlay reads around 20 FPS for several seconds; the map nevertheless continues moving without an obvious freeze. This is a meaningful subjective responsiveness improvement reported by the user, but not a measured high-FPS pan result.
- Conclusion: APK #20 appears functionally responsive and the user reports no more freezing; pan FPS can still fall to ~20 in the sampled segment. Do not claim that the pan optimization doubled FPS or that the slowdown is fully solved. Preserve APK #20 as the current tested build.
- Next: no further rendering changes immediately. If continuing, inspect profiling opportunities only after preserving this working state; ask user before any broader changes.


## 2026-12-19 — Admin-1 review crosswalk consistency audit; no runtime changes
- Re-read the mandatory session protocol and live handoff. APK #20 remains the latest user-tested build; the user reports no obvious freezing during map interaction. Keep it as the known-good build.
- Audited `data/review/admin1_unmatched_parent_candidates.csv` against `data/review/admin1_unmatched_parent_crosswalk_review.csv` programmatically:
  - Candidate table: 74 rows, 74 unique unmatched parent codes, 458 total Admin-1 features.
  - Candidate classifications: 43 `SPECIAL_POLICY_REVIEW` and 31 `NO_CLEAR_PARENT`.
  - Review crosswalk: 74 rows, same 74-code set, every row still `REVIEW_REQUIRED`; no missing or extra codes.
- The consistency check confirms the review table is complete and no row has been silently approved. It does not resolve sovereignty, ownership, or province-parent policy.
- Reconciled device evidence: Android screenshot confirms landscape map, 177 countries, selection panel, zoom 0.86 and a 53 FPS idle sample. User videos show working map pan/zoom and country selection without an obvious full-app freeze. Interaction FPS still dips to around 20 in sampled intervals; this is not a controlled benchmark. Exact zoom-button and pinch-release edge cases remain unverified.
- The 28-country 1:50m candidate and four-neighbor coordinated package remain review-only. The full 205-country 1:50m source has 98,705 positions (20.87x current 4,729); whole-world simplification and Android candidate profiling have not been performed. Do not import candidate geometry or alter runtime scripts.
- No code, runtime map data, candidate mapping, workflow, or dependency changed in this audit.
- Next exact task: continue review-only data QA by checking the 28-country + four-neighbor package's identity/geometry acceptance evidence against the documented checklist, then determine which full-world topology checks are still missing. Preserve APK #20; do not run simplification or integrate data without the separate approval required by the project docs.


## 2026-12-19 — 28+4 coordinated 1:50m package identity/geometry QA
- Re-read the acceptance checklist, 205-country feasibility audit, and normalization/selection proposal before inspecting data. No simplification or runtime import was performed.
- Recomputed structural metrics from `country_roster_28_candidates_50m.geojson`:
  - 28 features / 28 unique IDs; no collisions with the current 177-country runtime roster.
  - 15 Polygon + 13 MultiPolygon features; 73 polygon parts/rings and 798 coordinate positions.
  - All coordinates finite and within longitude/latitude bounds; all rings closed and at least four positions.
  - Kiribati (KIR) has 19 polygon parts. Its overall longitude span is ~349.32° because the country crosses the antimeridian; this is not treated as a single continuous polygon. Each part remains separately represented and must be retained/checked during any future simplification.
- Compared the 28-country candidate and four-neighbor candidate against `country_roster_32_candidates_50m_review_only.geojson` by ISO3 and exact geometry JSON:
  - Combined package: 32 features, 32 unique ISO3 IDs.
  - All 28 new-country geometries match their source candidate exactly.
  - All four coordinated neighbor geometries (CHE, ITA, FRA, AUT) match their source candidate exactly.
  - No missing IDs or geometry mismatches in the combined review package.
- This confirms package identity and source-copy consistency, not full topology certification. It does not yet prove all island parts survive simplification, shared borders are gap-free, or the package is Android-ready.
- Important remaining gates: inspect multipart/island parts individually (especially KIR's 19 parts, FSM/MHL/CPV/PLW and Caribbean archipelagos); run topology-aware validation across the full coordinated package and all relevant adjacent borders; verify normalized schema/selection behavior; only then consider whole-world 205-country simplification experiments, which require separate approval.
- No scripts, live map data, dependencies, workflows, or runtime features changed. APK #20 remains the known-good user-tested build.


### Multipart island-part audit addendum (2026-12-19)
- Enumerated every Polygon part in all 13 MultiPolygon countries in the 28-country candidate: 55 parts total (including Kiribati's 19).
- Every enumerated part's exterior ring is closed and has at least four positions; no individual part has a longitude span remotely near 180°. Kiribati's ~349° aggregate span comes from separated island groups, not one part spanning the dateline.
- This is a preservation baseline inventory only. It does not prove cartographic completeness against the original Natural Earth source or guarantee survival after future simplification. Every one of these 55 parts must be compared against any future candidate.


## 2026-12-19 — Exact shared-edge topology screen of 32-feature review package
- Ran a coordinate-exact shared-segment screen across all exterior and interior rings in `country_roster_32_candidates_50m_review_only.geojson`.
- Screened 2,319 unique undirected segments. Found 274 exact shared segments across 11 feature pairs:
  - CHE–ITA 74; CHE–FRA 60; FRA–ITA 52; AUT–ITA 34; AUT–CHE 16; AUT–LIE 9; AND–FRA 8; ITA–SMR 6; ITA–VAT 5; FRA–MCO 5; CHE–LIE 5.
- Every shared segment is represented in opposite directions on the two country features (274/274); no same-direction shared-segment conflict and no repeated segment within a single feature was found.
- This is positive evidence that shared boundaries are coordinate-identical for the 11 detected pairs. It is not a complete adjacency/topology certification: the review package intentionally contains only 32 features, so borders to omitted countries (e.g. DEU, BEL, LUX, SVN, CZE and others) cannot be checked in this package. Exact segment matching also does not detect all near-miss gaps, overlaps, self-intersections, or holes.
- Required next data QA before any full-world experiment: run a single-source 205-feature adjacency/topology validation against the complete pinned 1:50m roster, including all shared boundaries and multipart islands; preserve disputed-boundary review status. No Mapshaper simplification, runtime import, or code change performed.


## 2026-12-19 — Full 205-country 1:50m source structural/shared-edge audit
- Retrieved the pinned Natural Earth source directly from `nvkelso/natural-earth-vector`, commit `ca96624a56bd078437bca8184e78163e5039ad19`, file `geojson/ne_50m_admin_0_countries.geojson`. No newer source was substituted.
- Rebuilt the selected roster in memory from the current 177 runtime ISO3 IDs plus the 28 review-only additions. Result: 205 requested IDs, 205 selected features, 205 unique IDs; no missing or duplicate IDs.
- Structural validation across the selected full-world subset:
  - 101 Polygon + 104 MultiPolygon features.
  - 1,535 polygon parts; 1,547 rings; 98,705 coordinate positions.
  - Zero invalid/non-finite/out-of-range coordinates.
  - Zero short or unclosed rings.
- Exact shared-edge screen across the selected 205 features:
  - 77,926 unique undirected edge keys; 19,232 exact shared edge segments detected.
  - Zero detected shared-edge direction/duplication conflicts (no segment represented by more than two country features; no same-direction pair; no repeated same-feature segment in the shared-edge set).
- This is a strong structural and exact-edge consistency screen, but not a complete GIS topology certification. It does not detect every near-miss gap, polygon overlap, self-intersection, invalid hole containment, or cartographic/political boundary issue. The Natural Earth source itself is a generalized world dataset, not an authoritative legal boundary record.
- No simplification, runtime data replacement, GDScript, workflow, dependency, or gameplay changes. APK #20 remains the known-good user-tested build. Full 205-country data remains in-memory/review only.
- Next: run a robust topology validation (self-intersection, hole containment, overlaps/gaps using a GIS engine) on the pinned full 205-feature subset, then evaluate candidate simplification only after all topology checks and user-approved scope gates. Do not integrate raw 1:50m geometry.


## 2026-12-19 — Overall completion estimate and next milestone
- Overall game completion estimate (subjective, weighted by actual gameplay scope): approximately 15% complete / 85% remaining. This is not a measured metric and must not be confused with the ROADMAP checkbox ratio (34 checked / 52 open = 39.5% of checklist items; items have very different sizes and many checked items are foundational sub-tasks).
- Current foundation is materially ahead of gameplay: Android map prototype exported and user-tested as APK #20; 177-country runtime map, country selection, pan/zoom and responsive HUD are present. User reports the map no longer freezes during interaction, although FPS still dips during movement.
- Full game systems in GAME_FEATURES.md remain largely unimplemented: province ownership/control, time progression, AI country behavior, diplomacy, economy/industry, research, production, military/war/fronts, logistics, events, scenarios, save/load, and full localization/polish.
- Latest checked Actions baseline: Android debug APK run #20 succeeded; Godot project validation run #440 succeeded. These confirm export and headless validation, not full gameplay completeness.
- Recommended next milestone sequence: finish review-only 205-country geometry QA and simplification feasibility; close Android map foundation controls/performance checks; then begin a small playable strategic slice (time progression, selected-country state, province ownership/control, and a minimal AI turn) before expanding to diplomacy/economy/military. Keep every feature within GAME_FEATURES.md and preserve APK #20.


## 2026-12-19 — Latest session handoff: GIS validator research
- APK #20 remains the known-good user-tested Android baseline. Runtime map remains 177 countries; the 205-country 1:50m source and all 28 additions remain review-only.
- Shapely 2.1.2 / GEOS 3.13.1 was evaluated as an offline validator; a synthetic API smoke test passed. Shapely is BSD-3-Clause and GEOS LGPL-2.1. No game dependency was added.
- The exact pinned Natural Earth source was fetched through GitHub, but the local analysis container cannot receive connector-fetched bytes and has no outbound network. Consequently, no new full-world self-intersection, hole, overlap, gap, or coverage-validity result exists.
- No code, runtime geometry, candidate geometry, dependency, workflow, or gameplay changed. Existing Actions workflows were not triggered or modified.
- Exact next task: obtain approval for an isolated manual-only QA execution path (CI-only Python/Shapely dependency and Actions minutes) or another way to provide the pinned source to the analysis runtime; then run full 205-country validity/coverage checks before any simplification experiment.


## 2026-12-22 — Phase 1 fixes, GIS validation, province and marker plans
- Implemented the three approved technical fixes on branch `fix/phase1-map-render-packaging`; `main` is untouched and no PR is merged.
- Fix 1 (three countries without fill): root cause was data. Reduced rings for SAH and TKM self-intersect and ATA's main ring lost its South-Pole seam. `tools/restore_country_geometry.py` restores exactly those polygons from the pinned 1:110m source with guard checks. 4,729 -> 5,152 coordinate positions; 177 features and all IDs unchanged.
- Fix 2 (review data inside APK): `export_presets.cfg` gained `exclude_filter="data/review/*"`. Verified in the APK #21 artifact: only `assets/data/world_countries.geojson` is packaged; APK 27,165,311 -> 27,065,177 bytes.
- Fix 3 (release builds disabled `_process`): diagnostics now use `diagnostics_enabled` and never touch frame processing.
- New regression tests: `tests/test_world_geometry_validity.gd` (all 289 rings triangulate, no non-polar antimeridian jump, SAH/TKM/ATA named) and a rewritten `tests/test_performance_overlay.gd`. `tools/validate_world_data.py` now rejects self-intersecting rings and non-polar antimeridian crossings and fails on the old data file.
- Workflow changes limited to the existing `godot-validation.yml`: one new test step and one packaging-filter assertion. Triggers remain manual-only; no new workflow, no paid infrastructure.
- Closed the 2026-12-19 GIS blocker with real numbers (see PROGRESS.md 2026-12-22 entries).
- Delivered two proposals with measured evidence and open questions: `docs/PROVINCE_SYSTEM_IMPLEMENTATION_PLAN.md`, `docs/MICROSTATE_MARKER_SOLUTION.md`.
- Not tested: the new APK has not been installed on the phone; province and marker features are not implemented; Android frame-time at province zoom is unknown because no province layer exists.


## 2026-12-22 — Province prototype implemented (P1–P7), phone test pending (P8)
- Branch `feat/province-prototype` from the Phase 1 branch. `main` untouched, PR #1 open and unmerged.
- Data: `data/provinces/index.json` + `TUR.geojson` + `NLD.geojson` + `CHE.geojson` — 122 provinces, 6,879 coordinate positions, 277 adjacent pairs, 209 KB, imported from the pinned Natural Earth 1:10m Admin-1 file with `coverage_simplify` at 0.02° and deterministic ids.
- Code: `scripts/province_data.gd` (on-demand loading), `scripts/province_layer.gd` (baked meshes, border classification, culling, zoom gate 2.0), `scripts/game_state.gd` (validated ownership), province mode in `country_info_panel.gd`, and `main.gd` wiring for province selection, the province-union country fill and the `KAYDET` / `YÜKLE` / `ÜLKE` / debug `SAHİP` buttons.
- Tools: `tools/import_provinces.py` (deterministic, checksum-verified), `tools/validate_provinces.py` (3,589 checks), `tools/measure_provinces.gd` (performance probe).
- Measured locally (Godot 4.4.1 headless): index 1.1 ms, Turkey load+bake 21.6 ms, Netherlands 3.4 ms, Switzerland 5.2 ms, memory +1.6 MB, province draw 0.74 ms/frame for 81 provinces. Android numbers are still unknown.
- Tests: 15/15 SceneTree tests pass. `godot-validation.yml` gained four test steps and a province data assertion; triggers unchanged; no new dependency.
- CI on the branch: validation run #443, APK run #22 and lint run #23 all succeeded. The APK artifact was inspected and contains the province index plus the three country files, and no review data (27,169,210 B).
- Not done: P8 (Android FPS/memory/touch measurements) and P9 (all 177 countries) are blocked until the user tests the APK.


## 2026-12-22 — Province zoom depth (branch `feat/province-zoom-depth`, stacked on the province prototype)
- Province view now reaches 8.0x; the country map keeps 4.0x and the 0.65 minimum. The ceiling is computed per request, so a build without province data still stops at 4.0.
- Camera bounds added: the world cannot be panned off screen on an axis where it is larger than the viewport; free panning is unchanged at the default zoom where the world fits.
- Province geometry re-imported at 0.01 deg because the deepest zoom doubled: worst border deviation from the unsimplified source is 0.58 px at 8x (was 1.77 px), 10,213 positions, 215 KB, Turkey load+bake 31.9 ms, memory +2.0 MB.
- `tools/measure_provinces.gd` sweeps 1x/2x/4x/8x: draw cost 1.60 / 1.40 / 1.39 / 1.02 ms per frame headless, provinces drawn 122 / 119 / 119 / 81.
- Tests: 16/16 pass, including the new `tests/test_province_zoom_depth.gd`; the validation workflow gained a step for it.
- CI: validation run #444 (16 steps), APK run #23 and lint run #24 all succeeded. The APK artifact was inspected (27,198,061 B) and ships the 0.01° geometry with tolerance 0.01 recorded in `index.json`.
- Not verified: Android frame time, touch feel and border appearance at 8x. That run needs the physical device and is the remaining gate.

## 2026-12-22 — Working rules: task groups, milestone APKs, phased plan (docs only)
- Owner decision: no APK per small change. Development now runs in dependency-ordered task groups with automated gates; APKs only at milestone gates M1–M4.
- `MASTER_PROJECT_RULES.md` has the new "TEST BATCHING AND MILESTONE APK POLICY" section; `AI_SESSION_PROTOCOL.md` section 7 points at it.
- `docs/PHASED_IMPLEMENTATION_PLAN.md` holds the verified inventory, the GAME_FEATURES.md coverage table, the phase/task-group breakdown with gates and file ownership, the two-agent review split, risks, and five open owner decisions (phase order, APK gates, Antigravity scope, localization timing, microstate markers).
- Implemented today and unchanged: map, camera bounds, country and province selection, province ownership with saves, 8x province zoom. Still missing: time, AI, economy, research, production, military, war, logistics, events, scenarios, country selection, victory, localization.
- Nothing implemented in this step; it is a planning and rules change only. `main` untouched at `dcd247d`.
- Next: owner approval of the five decisions, then task group A1 (simulation clock).

## 2026-12-22 — A1 simulation clock (branch `feat/simulation-clock`, stacked on the plan branch)
- `scripts/simulation_clock.gd` is the new simulation time source: Gregorian date with leap years, one tick per day, pause, 1x-5x speeds (1.0 / 0.75 / 0.5 / 0.3 / 0.15 s per day), month/year signals, scenario start date, stall clamp of 0.25 s per frame, and a damage-resistant save payload that reuses the existing `game_state.game_date` shape.
- `tests/test_simulation_clock.gd` adds 70 assertion sites (75 executed checks). Suite is now 17 tests, all passing headless, plus both data validators and a clean 120-frame scene run.
- Not wired yet: the clock does not run in the scene and no date is drawn on screen. That is task group B1 (pause/speed bar and country selection), per the approved plan.
- No APK for this step (policy: milestone gates only). Nothing device-verified, and nothing claimed as device-verified.
- Owner confirmed on 2026-12-22 that APK #23 (8x province zoom) works on the phone. Numeric FPS and memory at 8x were not reported, so no performance numbers are recorded.
- Next: task group A2, `scripts/country_state.gd` plus `data/countries_state.json` schema, validator and test.

## 2026-12-22 — A1 review round 1 addressed (branch `feat/simulation-clock`)
- PR #5 received CHANGES REQUESTED from Antigravity: three high findings (pause wiping the partial day, `apply_dict` keeping a stale `elapsed_days` and coercing `paused`, `advance` missing non-finite and re-entrancy guards), four medium findings (stall clamp in seconds, `set_date`/`apply_dict` inconsistency, `game_state` contract, signal order) and a test-gap list.
- All code findings are fixed in `scripts/simulation_clock.gd`; the `game_state` contract difference is documented as an A3 note because the save schema belongs to A3.
- `tests/test_simulation_clock.gd` was restructured into 17 sections so no function exceeds six returns, and it now covers 2x/4x, pause-keeps-progress, NaN/INF/negative deltas, re-entrancy, twelve damaged payloads, a stale `elapsed_days`, and 60 Hz versus 10 Hz chunking.
- Gate: 17/17 tests on this branch, world and province validators OK, 120-frame scene clean, `gdlint` clean for both A1 files (project total 47 → 39).
- No APK. Nothing device-verified.
- Next: Antigravity re-review of PR #5, then A3 (save schema v2 plus the TR/EN string table) once #5 is approved.

## 2026-12-22 — A1 self-check pass 2 (save/load partial day, strict time values)
- `scripts/simulation_clock.gd`: `to_dict()` now carries `day_progress` and `apply_dict()` restores it, so saving and reloading mid-day no longer throws the partial day away. A payload without the key still loads with zero progress, so older saves remain readable.
- Validation is stricter: every date field and `speed` must be a whole number, so `1942.5` or `"1942"` is rejected instead of truncated, and `day_progress` must be a finite fraction in `[0, 1)`.
- `tests/test_simulation_clock.gd`: 20 sections, 88 assertion sites. New sections cover fifty pause/resume cycles, a partial day surviving save and load, and eleven rejected damaged time values.
- Regression proof: with the previous clock the new test fails with `the partial day survives the save (0.0)`; with the fix it passes.
- Gate: 17/17 suites, world and province validators OK, 120-frame scene clean, `gdlint` clean for both A1 files. No APK, `main` untouched.

## 2026-12-23 — A1 audit pass 3 (verification gaps only, no production change)
- GitHub check first: PR #5 still has a single review (CHANGES REQUESTED, 2026-12-22) and no second review. The listed items are that review's list; none was redone.
- Three items were implemented but only partly proven, so two test sections were added and no production code changed (`scripts/simulation_clock.gd` is identical to `747c468`).
- `_test_pause_inside_signal`: a listener pausing inside `day_advanced` leaves the clock paused with no stray progress, the next frame is ignored, the date advanced once, and the listener sees `days_last_advance == 1`.
- `_test_date_rule_consistency`: `set_date()` and `apply_dict()` accept and reject the same dates and derive the same `elapsed_days`, including a custom scenario start and 29 February in a non-leap year.
- Clock test is now 22 sections and 99 assertion sites. Regression proven twice: the partial-day test fails against the pre-fix clock, and the listener-counter test fails against the post-loop ordering.
- Gate: Godot 4.4.1, 17/17 suites, both validators OK, 120-frame scene clean, `gdlint` clean for A1 files (39 pre-existing findings remain in other files). No APK, `main` untouched.
