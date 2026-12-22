# Changelog

## 2026-12-22 — A2 country state for all 177 roster countries
- New `data/countries_state.json` (273 KB, schema version 1): one record per roster country with tag, name, continent, capital province, government, stability, war support, political power, factories, resources, manpower, research and army.
- New `scripts/country_state.gd`: loads, validates and exposes the data read-only. `record()` returns a copy, unknown tags return neutral values instead of failing, and a damaged file is rejected without half-loading. `to_dict()` produces the snapshot the save system will use in A3.
- New `tools/build_country_state.py`: deterministic generator with `--check`. `manpower` and factory counts are derived from the pinned Natural Earth 1:110m `POP_EST` and `GDP_MD`; everything the project has no source for is either an identical placeholder or `null`.
- New `tools/validate_country_state.py`: 10,838 offline assertions — document shape, schema version, roster completeness, per-field types and ranges, capital/province consistency, provenance coverage and vocabulary, and duplicate keys in the raw text. Eight hand-made corruptions (missing country, out-of-range value, unknown field, foreign capital, missing provenance, `historical_claims: true`, duplicate key, wrong schema) were each rejected during development.
- New `docs/COUNTRY_STATE_DATA_POLICY.md`: what each class of value means, the exact formulas, the sources and their licenses, how to replace a placeholder, and the five open limitations.
- New `tests/test_country_state.gd`: loads the committed file (177 countries, tags identical to the map roster), checks every field of every country against its range, verifies the three capitals against the province index, proves `record()` returns a copy, checks the snapshot, and rejects ten damaged payloads.
- `godot-validation.yml`: one test step, the country state validator, and the policy `--check`. Triggers and infrastructure unchanged.
- No scene, HUD, save-format or gameplay change, so no APK was built and nothing is claimed as device-verified.

## 2026-12-22 — A1 simulation clock
- New `scripts/simulation_clock.gd`: the game date, pause state and speed, with one tick per game day. Gregorian calendar with leap years, month and year rollovers, and signals `day_advanced`, `month_advanced`, `year_advanced`.
- Speeds 1x-5x map to 1.0 / 0.75 / 0.5 / 0.3 / 0.15 real seconds per day (1x is about six minutes per game year). Speed changes do not retroactively convert time already spent, because progress is stored as a fraction of a day.
- No catch-up burst: a frame delta above 0.25 s is discarded, and pausing or resuming clears the partial day, so returning from the background cannot fast-forward the game.
- Save compatibility without a format change: `date_dict()` returns exactly the `{year, month, day}` shape that `game_state.game_date` already stores and saves, and `apply_dict()` rebuilds the clock from it. Damaged payloads (month 13, day 32, year 0, speed 9, a date before the scenario start) are rejected and leave the clock untouched.
- New `tests/test_simulation_clock.gd`: 70 assertion sites, 75 executed checks (the damaged-payload loop runs six times), covering defaults, leap years, month/year transitions, pause, all five speeds, the stall clamp, frame-chunking invariance, two-run determinism, a 366-day run, JSON save round trip, damaged payloads, and the `game_state` compatibility hook. Wired into `godot-validation.yml` as one added step.
- No scene, HUD or save-format change in this step, so no APK was built. The visible date and speed bar belong to task group B1.

## 2026-12-22 — deeper province zoom, bounded camera, finer province borders
- Province view now zooms to **8.0x**; the country map keeps its phone-tested **4.0x** limit and the 0.65 minimum is unchanged. The ceiling is decided by `_zoom_ceiling(requested)`, which only returns 8.0 at or above `PROVINCE_ZOOM_THRESHOLD` and only when province data is loaded, so a build without province data cannot zoom past 4.0.
- Camera bounds: panning is clamped so the world cannot be dragged out of view once it is larger than the viewport (`_camera_limit`, `_clamp_camera_offset`, `_pan_by`). At the default zoom the world still fits, so panning stays free exactly as before; the clamp only activates on an axis where the world is wider or taller than the screen. The clamp also re-runs after zooming out and at the start of `_draw`, so a rotation or a zoom-out can never leave the camera outside the map.
- Province geometry re-imported at **0.01 deg** tolerance instead of 0.02 deg, because the maximum zoom doubled. Worst province border now deviates **0.58 px** from the unsimplified Natural Earth geometry at 8x (0.022 deg, was 1.77 px at 0.02 deg), median 0.14 px. Cost: 10,213 positions instead of 6,879, 215 KB instead of 150 KB, Turkey load+bake 31.9 ms instead of 21.6 ms, memory +2.0 MB instead of +1.6 MB. Topology-preserving simplification is unchanged, so no gaps or overlaps are introduced.
- The diagnostics overlay now shows the current zoom ceiling (`Zoom: 4.00 / 8.0`) so the phone test can read it.
- `tools/measure_provinces.gd` gained a zoom sweep (1x, 2x, 4x, 8x). Measured headless draw cost: 1.60 / 1.40 / 1.39 / 1.02 ms per frame — deeper zoom does not cost more, because fewer provinces survive culling (122 at 1x, 81 at 8x).
- New test `tests/test_province_zoom_depth.gd` (16th SceneTree test) covers the ceiling per view, the unchanged 4.0 country limit, the 4.0 fallback without province data, 40 pinch steps settling exactly at 8.0, camera clamping, free panning at the default zoom, centring and selection at 8x, selection after panning at 8x, and the ceiling returning to 4.0 after leaving province view.
- Not verified: Android frame time and touch feel at 8x; those need the phone (P8).

## 2026-12-22 — province system prototype (TUR, NLD, CHE) with Turkish names, ownership and save/load
- Added the province data pipeline: `tools/import_provinces.py` (pinned Natural Earth 1:10m Admin-1, roster filter, `coverage_simplify` at 0.02°, deterministic `prv:cty:<ISO3>:<NNNN>` ids, Turkish names from `name_tr` with source aliases kept, audited repair path for invalid source geometry) and `tools/validate_provinces.py` (3,589 checks: identifiers, ring closure, OGC validity, coverage without overlaps or gaps, adjacency symmetry and shared-edge backing, provenance).
- Imported 122 provinces: Turkey 81, Netherlands 15, Switzerland 26 — 6,879 coordinate positions, 277 adjacent pairs, 209 KB of data, all inside `data/provinces/`.
- Added `scripts/province_data.gd` (index loads once, geometry loads per country on demand), `scripts/province_layer.gd` (fills triangulated once into meshes, borders split into internal/outer buffers, viewport culling, zoom gate at 2.0), `scripts/game_state.gd` (validated ownership separate from geometry) and province mode in `country_info_panel.gd`.
- `scripts/main.gd` now loads province data, replaces the coarse country fill with the province union above the zoom threshold (approved decision), selects provinces before countries, and wires `KAYDET`, `YÜKLE`, `ÜLKE` and a debug-only `SAHİP` button.
- Save/load: `user://saves/slot1.json`, schema version 1, atomic rename, unknown province/owner ids reported instead of silently dropped, provinces missing from a save restored to their parent country.
- `export_presets.cfg` now includes `*.json` so the province index is packaged; `godot-validation.yml` gained four test steps and a province data assertion (existing workflow, triggers unchanged, no new dependencies).
- Measured on the development machine (Godot 4.4.1 headless): index load 1.1 ms, Turkey load+bake 21.6 ms, Netherlands 3.4 ms, Switzerland 5.2 ms, static memory +1.6 MB for 122 provinces, province draw 0.74 ms/frame for 81 provinces. `tools/measure_provinces.gd` reproduces these numbers.
- Tests: 15 SceneTree tests pass (4 new: province data, province layer, province selection/panel/ownership wiring, game state and saves).
- Not tested: the prototype has not run on the phone; Android FPS, memory and touch behaviour at province zoom are unmeasured.

## 2026-12-22 — three approved technical fixes, GIS validation, province and marker plans
- Fixed the three countries that rendered without a fill. Root cause was data, not renderer code: the reduced rings for SAH (Western Sahara) and TKM (Turkmenistan) self-intersect, and Antarctica's main ring lost its South-Pole seam during reduction, so all three failed `Geometry2D.triangulate_polygon`. `tools/restore_country_geometry.py` restores exactly those polygons from the pinned Natural Earth 1:110m source and refuses to touch anything else. Data: 4,729 -> 5,152 coordinate positions; 177 features and all IDs unchanged.
- Fixed APK packaging: `export_presets.cfg` `include_filter="*.geojson"` also packaged three review-only candidate files (641,387 bytes raw). Added `exclude_filter="data/review/*"`. Verified in a real export: only `assets/data/world_countries.geojson` is packaged now; APK 27,165,311 -> 27,065,177 bytes.
- Fixed a release-build trap: `_create_performance_overlay()` called `set_process(false)` outside debug builds, which would have silently stopped future time progression and AI ticks in exported APKs. Diagnostics are now controlled by an explicit `diagnostics_enabled` flag and never change frame processing.
- Tests: new `tests/test_world_geometry_validity.gd` (all 289 rings triangulate, no non-polar antimeridian jump, SAH/TKM/ATA named as regressions); `tests/test_performance_overlay.gd` rewritten to prove diagnostics can be disabled without disabling `_process`. 11/11 SceneTree tests pass headless on Godot 4.4.1.
- `tools/validate_world_data.py` now rejects self-intersecting rings and non-polar antimeridian crossings; it fails on the previous data file, so the defect cannot come back silently.
- `godot-validation.yml` gained a step for the new test and a packaging-filter assertion. Validation run #441 and Android debug APK run #21 both succeeded on the feature branch; the APK contains no review data.
- Closed the open 2026-12-19 GIS blocker: shapely 2.2.0 / GEOS 3.13 was run against the pinned sources. Pinned 1:50m Admin-0 205-country subset: 205/205 selected, 0 invalid geometries, `coverage_is_valid` True. Pinned 1:10m Admin-1 roster subset: 4,138 provinces, 1 invalid geometry (Brazil/Goiás, already recorded), `coverage_is_valid` True.
- Added planning documents only, no gameplay code: `docs/PROVINCE_SYSTEM_IMPLEMENTATION_PLAN.md` and `docs/MICROSTATE_MARKER_SOLUTION.md`, both with measured data (simplification point counts, province/country coastline mismatch, microstate polygon areas and marker anchors).

## 2026-12-11 — expanded engineering/UI/assets research and map optimization
- Expanded RESEARCH_SOURCES.md to cover Godot UI frameworks, touch HUDs, visual themes, menu patterns, map/editor tooling, save/load systems, settings patterns, and free asset discovery indexes.
- Evaluated GoHUD, Themey, GTML, Crusade, Pixel UI Free, SaveMadeEasy, Godot Save System, Settings Menu Lite, and a curated asset catalogue; recorded licenses, version constraints, risks, and reference-only/integration status.
- Updated CONTINUE_HERE.md with the expanded research shortlist and next steps.
- No third-party plugin, code, theme, or artwork was imported; this keeps the project stable until an isolated compatibility test justifies adoption.
- Precomputed country polygon rings and geographic bounds once after GeoJSON load; renderer and country hit-testing now reuse the cache. This is intended to avoid repeated GeoJSON traversal/array allocation; Android performance gain is not yet measured.

## 2026-12-11 — open-source-first workflow
- Added a standing open-source-first engineering rule to MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md: search GitHub and official docs, inspect real source files, compare alternatives, and reuse/adapt suitable licensed code where technically appropriate.
- Expanded RESEARCH_SOURCES.md with Sparta, gs-map-editor, Ironbound, Medieval Economy RTS, and Sovereign; recorded license differences and reuse restrictions.
- Inspected actual OpenGS province importer/resource/map texture generator and gs-map-editor rendering/selection scripts; recorded architecture lessons. No external code/assets/addons were copied.
- Updated CONTINUE_HERE.md and SESSION_SUMMARY.md with the user's request to avoid building everything from scratch and to batch phone checks.
- Research is mandatory for substantial engineering tasks, but external projects cannot introduce unapproved gameplay features or override our Android/Godot constraints.

## 2026-12-11 — landscape-first map layout
- Changed the base viewport from portrait 720×1280 to landscape 1280×720 and set handheld orientation to landscape (`aac0ac3`).
- Kept `canvas_items` stretching and set aspect handling to `expand` for varying screen ratios.
- Recalculated UI scale using both viewport dimensions and adjusted initial map zoom for the wider layout (`9d4b656`).
- Added a GitHub Actions assertion for landscape orientation, viewport dimensions, and expand scaling (`1e47b18`).
- Updated TECH_STACK.md, ROADMAP.md, and PROGRESS.md. Phone visual validation and the new CI run are pending; no pass is claimed yet.

## 2026-12-11 — phone layout adjustment
- Fixed touch-index variable references after the user reported the project did not launch (`c1198f6`, `c45e48c`).
- User confirmed the main scene launches in Godot 4.8.stable and supplied a screenshot of the portrait map.
- Increased the initial map zoom and adjusted HUD margins, text sizes, and zoom-button hit areas for phone readability (`740265e`).
- The updated visual layout and touch interactions still require a fresh user-side check; no Android export/runtime test is claimed.

## 2026-12-11 — documentation and validation
- Added RESEARCH_SOURCES.md with public Godot strategy-map references and mandatory license/reuse checks.
- Verified GitHub Actions run 48776393245 on commit 48f8d8a4e60cd4f739c26cb329e2e8d9196535b7 succeeded.
- Recorded the actual CI checks: Godot 4.4.1 headless editor import, JSON parsing, and GeoJSON FeatureCollection/177-feature assertions.
- Updated the handoff to identify Android Godot runtime validation as the exact next dependency.
- No external repository code or assets were copied into the project.

## Earlier mobile map prototype
- Configured a portrait-first reference viewport with canvas scaling and the Compatibility renderer.
- Added a touch-oriented map HUD and on-screen plus/minus zoom buttons.
- Added one-finger pan, tap selection, and two-finger pinch zoom logic.
- Corrected the zoom-button touch hit areas to match their visible positions.
- Added a GitHub Actions workflow to perform a Godot 4.4.1 headless editor import and JSON/GeoJSON checks.
- Replaced the workflow's unresolvable third-party Godot setup action with the official Godot release archive.
- Added reduced Natural Earth country boundary GeoJSON (177 features) and initial country polygon rendering.


## 2026-12-11 — targeted research continuation
- Inspected the current map renderer and compared its cached-polygon selection approach with OpenGS-style province-ID lookup textures. No architecture decision or code change was made.
- Compared Province Map Builder and Map Province Creator listings; exact upstream source access remains incomplete for both candidates.
- Compared native Godot Control/Theme with GoHUD and Themey; documented engine-version and per-asset license constraints.
- Checked official Godot renderer and Android editor documentation for Compatibility/RenderingDevice and GDExtension Android requirements.
- No code, scene, project settings, plugins, or assets changed.


## 2026-12-11 — research closeout
- Completed available GoHUD third-party font/icon notice checks and Themey bundled-font license checks.
- Added final candidate matrix and explicit unresolved source-access limitations to RESEARCH_SOURCES.md section 18.
- Research/preparation is complete to the extent possible with accessible sources. No game code, scenes, project settings, plugins, assets, or gameplay design changed.
- Next action: present findings and wait for explicit user authorization before implementation or dependency evaluation.
\n\n## 2026-12-11 — implementation authorization and repository freshness rule\n- User authorized development to resume within the existing approved game scope.\n- Added a mandatory always-current GitHub source-of-truth rule: synchronize progress, handoff, test evidence, sources, and exact next task after meaningful work; verify live files and Actions before ending sessions.\n- Removed the completed research-only phase lock from active handoff instructions. Research catalog remains the baseline and must not be repeated unnecessarily.\n

## 2026-12-11 — implementation resumed and continuity rule
- User authorized implementation to resume within the existing approved roadmap and GAME_FEATURES.md scope; earlier research-only lock is superseded.
- Added mandatory always-current GitHub source-of-truth rule to project instructions and handoff docs.
- Research catalog remains the completed baseline; no broad research repetition required.


## 2026-12-11 — implementation and repository continuity
- User authorized implementation to resume within the existing approved roadmap and GAME_FEATURES.md scope.
- Added the always-current GitHub source-of-truth rule; removed stale research-only handoff instructions.
- Research catalog remains the completed baseline; no broad research repetition is needed.


## 2026-12-11 — multi-touch selection guard
- Prevented pinch/multi-touch completion from being interpreted as a country-selection tap.
- No gameplay features, map architecture, assets, or plugins added.
- Commit: fa40577b26c4df8aba4cf03bf46a447c576e64be.


## 2026-12-11 — GeoJSON interior-ring selection fix
- Country hit-testing now excludes GeoJSON interior rings (holes) after confirming the point is inside the outer ring. Commit: b6fc5d07892be8c68b9283d88b5a2789276d3940.
- Updated progress/handoff documentation and corrected README's stale research-only phase statement.
- CI run 48793979518 was pending at documentation time; runtime and Android behavior remain unverified.

## 2026-12-11 — GeoJSON interior-ring rendering
- Added rendering of the current dataset's GeoJSON interior ring as a background cutout; later country features (including Lesotho) are still drawn in normal dataset order.
- Preserved the existing cached-polygon architecture; no dependency or gameplay feature added.
- Commit: `98e5d1b83e4460b7c265f7ce4c15be0c3bab86cb`. CI run `48795416824` was queued at the last check; runtime/Android visual validation remains pending.

## 2026-12-11 — engineering helper research
- Added supplemental source review and prioritized reuse shortlist to RESEARCH_SOURCES.md section 20. No game code, plugin, dependency, or data changed.

## 2026-12-11 — live editor and Android MCP research
- Added section 22 to RESEARCH_SOURCES.md and aligned handoff/progress/session notes. Documented best desktop bridge and Android experiment security/license blockers. No game code or dependency changed.

## 2026-12-11 — approved source policy and Claude handoff
- Recorded user-approved source-selection rules, no-unapproved-new-dependencies policy, and deferred Claude connection in project rules/protocol/handoff. No game code or integration changed.


## 2026-12-11 — country/province schema baseline
- Added `COUNTRY_PROVINCE_SCHEMA.md` defining immutable project IDs, country-parent relationships, upstream source crosswalks, geometry validation, and safe import gates.
- No province dataset, game code, renderer, addon, or gameplay feature was added. Next step is validation of the official Natural Earth Admin-1 source before any import.


## 2026-12-11 — pinch-release input guard
- Prevented the remaining finger in a multi-touch pinch gesture from unintentionally becoming a one-finger map pan before all touches are released.
- Runtime and Android behavior remain unverified pending CI and device checks.


## 2026-12-11 — pinch-release validation checkpoint
- Verified the latest documentation checkpoint's GitHub Actions run `48821642924` succeeded after the pinch-release input correction.
- Re-inspected current map input, scene, landscape settings and country data validator. Android runtime and visual/touch behavior remain unverified.
- No additional game code, data, asset, dependency or gameplay change in this checkpoint.


## 2026-12-11 — Android map touch/zoom user check
- User reports that the map remains responsive and the zoom-in and zoom-out limits stop correctly on their Android device. This is user-reported device testing; no screenshot was required or supplied. Do not describe it as an independently observed test.
- Phone-side check now covers basic touch response and both zoom boundaries. Landscape visual quality and edge-case map behavior are not independently confirmed.
- Next task: continue the existing Admin-1 data gate only — verify official Natural Earth archive provenance/checksum, then run full topology and parent-code validation. Do not import province geometry until all gates and review are complete.


## 2026-12-11 — Admin-1 archive provenance checkpoint
- Rechecked the official Natural Earth Admin-1 landing page: it identifies the 10m States/Provinces archive as version 5.1.1 (14.22 MB), describes it as beta, and documents coverage gaps for Antarctica, some disputed areas, tiny island nations and several principalities. It also warns that codes/names and boundaries have known completeness/maintenance issues. Official source page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/ .
- A separate third-party project publishes a claimed archive size of 14,909,524 bytes and SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05` for a 5.1.1 Admin-1 archive. This is a useful cross-check lead only; it is NOT an official Natural Earth checksum and has NOT been verified against the official CDN bytes.
- Attempted to retrieve the official archive in this environment, but the binary download endpoint was inaccessible. Therefore no archive hash, ZIP integrity, source attributes, topology, self-intersections, overlaps, or parent-country crosswalk were newly verified in this checkpoint. Do not mark those gates complete.
- Existing prior source-export inspection (4,596 features; 4,138 exact parent matches; 458 unmatched across 74 parent codes) remains a prior observation, not a substitute for revalidating the official archive bytes.
- No Admin-1 archive/data was added to the repository; no runtime code, plugin, dependency, architecture, or gameplay scope changed.
- User-reported Android check: map touch response and zoom-in/zoom-out limits work. This is user-reported device evidence; no screenshot was supplied or required. Full visual/layout and edge-case checks remain separate.
- Exact next task: obtain the official 5.1.1 archive in a suitable environment, compare its bytes with the third-party claimed digest (without treating that digest as publisher-authenticated), inspect its embedded version/fields, then run reproducible topology and parent-code diagnostics before any import.


## 2026-12-11 — selected-country identity HUD
- Added the selected country's ISO3 code to the map HUD using the existing GeoJSON property. Selection clear resets the displayed code.
- Commit: `7971b777222f6e9ab5d752b394441320c31714b9`.
- CI run `48830179937` pending at commit time; Android visual validation not yet performed.


## 2026-12-11 — map HUD continent detail
- Added continent display next to ISO3 for the selected country, sourced from the existing GeoJSON. Commit `9844636246068d0e9561a98bdae6c2410aeab005`.
- CI run `48830914266` queued; Android visual check pending.


## 2026-12-11 — country information card
- Expanded lower HUD to show a labelled country card with name, ISO3 and continent sourced from existing GeoJSON; adjusted map hit-test boundary. Commit `64b848f2d44d7e50aa34a2e23c5808c9e660db01`.
- CI run `48831335517` queued at commit time; Android visual check pending.


## 2026-12-11 — selection highlight consistency
- Updated selected-country map highlight to use ISO3 identity when available, with name fallback. Commit `63cf80e8f0dfecb25fc5808b6686d74840974c05`.
- CI run `48833717847` queued; Android visual check pending.


## 2026-12-11 — zoom button touch alignment
- Fixed zoom control hit rectangles to match rendered button positions under the 112px lower country panel. Commit `9d0ab740e51a1e0e2b4a8dfaad689b304d3c860f`.
- CI run `48834242056` queued; Android verification pending.


## 2026-12-11 — viewport culling
- Added projected-bounds viewport culling to skip off-screen country polygon conversion/drawing. Commit `8d8a7cdf93ec8f82bd261745eaf43af6bac7d319`.
- CI run `48854380818` queued; Android performance measurement pending.


## 2026-12-11 — Admin-1 review-only parent crosswalk
- Added `data/review/admin1_unmatched_parent_crosswalk_review.csv` with 74 unmatched parent-code rows and 458 total source features. Includes source parent/sovereign/geounit fields and leaves all rows `REVIEW_REQUIRED`; no province import.
- Archive SHA-256 reverified; ZIP integrity passed. CSV commit `6047885d3704f409cd7a112bd00fb8630ea4526b`.
- Verified viewport-culling CI run `48854380818` succeeded (headless validation only).
- Next: inspect Goiás `BRA-1294` ring coordinate repetition/self-intersection without modifying source geometry.


## 2026-12-11 — UI/design roadmap clarified
- Documented the user-confirmed timing for major UI design: begin the main visual system in Milestone 2, develop approved system panels alongside Milestone 3 systems, and complete mobile/accessibility/localization/performance polish in Milestone 4.
- Clarified that the current country info card is a basic prototype, not final UI; Milestone 0/1 remains focused on map/HUD foundation and verification.
- No gameplay scope, code, runtime data, assets, dependencies, or architecture changed.


## 2026-12-12 — Inclusive country picking bounds
- Fixed country hit-test prefiltering so maximum longitude/latitude edges are not discarded by Rect2.has_point() half-open semantics.
- Added a headless regression test for rectangle edges and outside points, and added it to CI.
- Commits: code b93bb8f, test f7b55de, workflow 7816846.


## 2026-12-12 — native country info panel
- Migrated the lower country information panel to a native `PanelContainer` with responsive labels, metadata columns, and existing shared theme styles. Kept map rendering and touch gesture handling in place.
- Follow-up fix aligns the actual wide-panel HBox stretch ratios with the responsive text measurement widths.
- Commits: `eab2909861f64b4c413b70c255d764a4d27f2df1`, `2f5bff7270001c8751f475d3cbb779f22e0641f8`, `12be6b16969f9bea9c8f13e919f29fea82727c5d`.
- CI and Android runtime validation are pending; no test pass is claimed.


## 2026-12-12 — native title and zoom HUD
- Replaced drawn title-strip and zoom-button visuals with native responsive Godot Controls in `scripts/mobile_hud_controls.gd`; connected them from `scripts/main.gd`.
- Kept zoom actions in existing Main input hit-testing so touch handling and map gestures retain their prior ownership.
- Commits: `99257b7a847c08d6496c92a46c72b5d84d016cd3`, `4749a1013658457d6d43a4502f641ed41a0cf874`.
- CI run `48967761309` is queued; Godot and Android validation remain pending.


## 2026-12-12 — touch and viewport reliability fixes
- Disabled touch-to-mouse emulation; added scaled 12 px tap threshold without removing one-finger pan; connected viewport resize to redraw; renamed local map scale variables; enabled sensor landscape orientation.
- Updated CI assertions for touch emulation and orientation settings.
- Commits: `a4fa315b3b48185152470cab5fee2db0cc30368f`, `f246203f7dc011da5e23faade8816e16fc9b6c13`, `c891ff1019f0db028d64c1089bdbfbd5ef5914cd`.
- Static inspection only; Godot CI and Android verification remain pending. Polygon triangulation and pinch zoom-center behavior were deliberately left unchanged.

## 2026-12-17 — spatial-grid test and CI hang protection
- Fixed all three typed-array assignments in the spatial-grid test using `Array[Dictionary].assign()`.
- Added a captured-output, 120-second timeout test runner that rejects `SCRIPT ERROR`, nonzero exit, and missing `OK:` marker; bounded all seven test steps and the overall validation job.
- Manual Godot Validation #432 completed successfully on Godot 4.4.1. Automatic push/PR triggers remain disabled.

## 2026-12-17 — Android debug export preparation
- Added Android debug export preset and manual-only APK build workflow.


## 2026-12-17 — Android debug APK export verified
- Resolved Godot 4.4.1 Android export validation by enabling ETC2/ASTC texture import for Android and adding a workflow preflight.
- GitHub Actions run #12 completed successfully. APK non-empty check, apksigner verification (v1/v2/v3), and artifact upload passed.
- Artifact: `GrandStrategyMobile-debug-apk`, ID `17155005581`, ~25.5 MiB, 7-day retention. Debug build only; physical-device runtime remains unverified.


## 2026-12-18 — plain-language collaboration and research audit
- Added a standing rule to explain technical work in everyday Turkish because the user is not a software developer; keep user actions minimal and phone-friendly.
- Added explicit approval gate and plain-language evaluation checklist for all new tools, add-ons, libraries and services.
- Audited tracked files and documented existing tools plus official source/licensing references. No dependencies or project runtime files were added.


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

## 2026-12-18 — Performance overlay test isolation
- Adjusted the overlay test to exercise the overlay factory without starting the world map scene. No runtime gameplay or map data changed.
- Validation run #433 exposed the test setup issue; the revised test still requires a new CI run.

## 2026-12-18 — Overlay test assertion correction
- Corrected the overlay test to inspect the Label reference owned by the main script instead of assuming a node path. Runtime code and map data unchanged; CI verification pending.

## 2026-12-18 — Batch map border rendering
- Changed world-map border drawing to batch disconnected outline segments into one `draw_multiline` call. Country fills and selection behavior are unchanged.
- Added a regression test for segment order/closure and registered it in the manual Godot validation workflow. Awaiting CI and Android device verification.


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
