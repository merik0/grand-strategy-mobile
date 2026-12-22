# Roadmap

## Current phase — IMPLEMENTATION AUTHORIZED
The user authorized continuation of the existing approved roadmap on 2026-12-11. This does not permit unapproved scope expansion, major architecture changes, paid assets, or unverified dependencies. GitHub freshness protocol is mandatory; see MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md.

## Milestone 0 — Project foundation
- [x] Create repository and initial project scaffold files.
- [x] Record the HOI4 reference direction and approved system scope.
- [ ] Open/import project in target Godot 4 editor.
- [ ] Verify project parses and main scene runs.
- [ ] Pin exact Godot version.
- [ ] Verify touch input on Android.

## Milestone 1 — Mobile map foundation
- [x] Select Natural Earth 1:110m Admin-0 country-boundary data.
- [x] Add reduced country GeoJSON.
- [x] Add country polygon renderer and selection logic.
- [x] Set landscape-first 1280×720 reference viewport, expand scaling, and handheld landscape orientation.
- [x] Add mobile HUD and on-screen zoom buttons.
- [x] Add code for one-finger pan, tap selection, and two-finger pinch zoom.
- [ ] Complete Android device verification of all map controls. (Partially verified on APK #20: landscape layout, map display, country selection, pan and zoom observed; isolated zoom-button/pinch-release checks and controlled performance averages remain.)
- [ ] Improve map projection, edge cases, and small-screen layout based on tests.
- [x] Fix the country polygons that failed triangulation and rendered without a fill (SAH, TKM, ATA) — verified locally, in CI run #441, and in APK #21.
- [x] Stop packaging review-only candidate data into the APK — verified in the APK #21 artifact.
- [x] Define stable country/province data schema.
- [x] Add province/state-level geometry for a three-country prototype (TUR 81, NLD 15, CHE 26) with Turkish names, validated by `tools/validate_provinces.py` and four Godot tests.
- [ ] Scale province geometry to the remaining 174 roster countries. Deferred by owner decision (2026-12-22) until the playable core systems are finished; the prototype phone test has passed.
- [x] Province selection, province information panel and ownership state with versioned save/load (prototype scope).
- [x] Allow a deeper province zoom (8.0x) with the country map limit unchanged at 4.0x, bounded camera panning and 0.01 deg province geometry so borders stay smooth.
- [x] Phone test of the 8x province zoom build (APK #23): panning, province selection and the province layer were confirmed working by the owner on 2026-12-22.
- [ ] Record numeric Android frame time and memory at 8x on the Galaxy S9+. The owner confirmed the build works but has not reported FPS or memory numbers, so no performance claim is made.
- [ ] Add markers for the 16 roster countries that have no 1:110m polygon. (Design ready: `docs/MICROSTATE_MARKER_SOLUTION.md`; awaits user approval.)
- [ ] Profile memory and frame time on target Android hardware.

## Milestone 2 — Playable strategic slice
- [x] Basic country selection and identity panel (name, ISO3, continent) implemented and observed on Android; strategic gameplay stats are not yet present.
- [x] Simulation clock module (A1): Gregorian date, pause, 1x-5x speed, month and year transitions, damage-resistant save payload that matches the existing `game_date` field. Tested headless; not yet wired to the HUD.
- [ ] Pause and time progression wired into the scene and the HUD (task group B1).
- [x] Country state schema and data for all 177 roster countries (A2): derived, placeholder and unknown values are labelled per field, validated by 10,838 checks and a runtime loader test. Gameplay mutation and saving come later.
- [ ] Basic province ownership and AI turn/tick.
- [ ] Minimal save/load.
- [ ] First end-to-end playable scenario slice.

## Milestone 3 — Core strategy systems
- [ ] Politics and national decisions.
- [ ] Diplomacy.
- [ ] Economy, industry, construction, and production.
- [ ] Research.
- [ ] Military organization and movement.
- [ ] Fronts, combat resolution, and logistics.
- [ ] Events and intelligence.

## Milestone 4 — Content and polish
- [ ] Historical scenario data and country-specific content.
- [ ] Turkish and English localization.
- [ ] Mobile UI polish and accessibility.
- [ ] Performance, stability, and save compatibility testing.
- [ ] Android release/export preparation.

Do not mark tasks complete until implementation and evidence exist.


## 2026-12-11 — data-source decision checkpoint
- For the unfinished "Define stable country/province data schema" and "Add province/state-level geometry" tasks, the preferred source candidate is Natural Earth 1:10m Admin-1 v5.1.1. It is first-order administrative data, not final gameplay-balanced provinces. Beta status, missing tiny/disputed jurisdictions, and changing subdivisions/codes must be accounted for.
- Keep Admin-0 country polygons as the far-zoom layer; evaluate Admin-1 as a closer-zoom layer after stable IDs and parent links are defined.
- Province Map Builder remains unintegrated due unstable status and unverified exact source/Android compatibility.


## 2026-12-11 — country/province schema checkpoint
- [x] Define stable country/province project ID and parent-country schema (`COUNTRY_PROVINCE_SCHEMA.md`).
- [ ] Validate official Natural Earth Admin-1 v5.1.1 archive and source fields before import.
- [ ] Build a deterministic source-to-project ID crosswalk after validation.
- [ ] Add province/state-level geometry suitable for gameplay only after validation and review.


## 2026-12-11 — Admin-1 data validation checkpoint
- [x] Inspect the pinned Natural Earth 5.1.1 source export's version, attributes, feature count, basic geometry structure, and exact parent-code coverage against the current 177-country file.
- [ ] Verify the official ZIP archive and checksum/byte provenance (the archive download was unavailable during this inspection).
- [ ] Run full polygon topology/self-intersection/overlap validation.
- [ ] Resolve or explicitly exclude the 458 features whose 74 parent codes are not in the current project country file; never guess sovereign mappings.
- [ ] Produce a reduced mobile data candidate and measure size/memory/performance before any runtime import.
- [ ] Review the results before integrating any Admin-1 geometry. No import or architecture change is approved by the research checkpoint.


## 2026-12-11 — status reconciliation
- The stable country/province ID schema is completed as a documented baseline (`COUNTRY_PROVINCE_SCHEMA.md`); mark the earlier Milestone 1 checkbox as complete. This does not mean province geometry has been imported.
- Implemented and CI-validated: country map foundation, landscape configuration, on-screen zoom controls, pan/tap/pinch input code, country/province schema, and existing 177-country data validation.
- Still awaiting Android device visual/touch verification, full Admin-1 validation and mobile-size benchmark, then a playable strategic slice and later core systems/content/release.
- Latest verified CI run: `48814592034`, completed successfully on the documentation checkpoint.


## 2026-12-11 — Admin-1 source and schema review
- Official Natural Earth v5.1.1 Admin-1 source page and public-domain terms rechecked. Beta caveats documented: missing small/disputed jurisdictions, incomplete statistical codes, uncertain/blank names, frequent administrative changes and possible reprojection issues from insufficient vertices.
- Official archive/checksum remains unverified; full topology validation remains incomplete. Existing pinned source export still has 4,596 features, 4,138 exact parent matches and 458 unmatched parent-code features.
- Canonical ID schema confirmed as COUNTRY_PROVINCE_SCHEMA.md. Older conflicting docs/PROVINCE_DATA_SCHEMA.md marked superseded for ID decisions.
- No import or runtime/gameplay code change. Next: verify official archive and topology, then measure reduced mobile data before any integration.


## 2026-12-11 — pinch-release CI checkpoint
- [x] Verify GitHub Actions after the multi-touch pinch-release correction — run `48821642924`, conclusion `success`; Godot 4.4.1 headless import/scripts, landscape settings, country schema and JSON checks passed.
- [ ] Verify landscape layout and touch behavior on the Android device (pan, tap, zoom buttons, pinch and multi-touch release). CI does not replace this device test.
- Remaining Admin-1 gates are unchanged: official ZIP/checksum provenance, full topology/self-intersection/overlap validation, 458 unmatched parent-code handling, and reduced-data/mobile performance measurement. No province import yet.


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

## 2026-12-11 — Admin-1 exception diagnosis and handoff update
- Reopened the user-supplied archive in the current runtime and inspected the source record for `BRA-1294` (Goiás, Brazil; `iso_3166_2=BR-GO`, `adm0_a3=BRA`, `check_me=20`). It is a Polygon with 1,417 exterior coordinates and one reported self-intersection at approximately (-47.3024819, -16.0400542). Natural Earth README itself warns that some Brazil boundaries may have insufficient points on straight segments and may be problematic when reprojected; this is contextual evidence, not proof of the cause of this specific ring error.
- A diagnostic-only Shapely `make_valid` preview returns a valid Polygon with area differing only by floating-point noise (~2.5e-14 relative). This preview was NOT written back, exported, or accepted as a repair. Source geometry remains unchanged. Recommended next gate: preserve source geometry and document either an explicit reviewed exclusion for Goiás or a separately versioned derived repair only after visual comparison and topology tests; no silent repair.
- The 458 unmatched features remain distributed over 74 parent codes because the game's 177-country display dataset omits or groups various territories/special units. These are not 74 straightforward sovereign-country matches. Do not force mappings to nearest country. Next work should classify codes into (a) explicit territory/overseas parent with a documented parent mapping, (b) special/disputed/neutral unit requiring a design decision, and (c) unsupported/no matching game country requiring an explicit excluded status. Keep each original `adm0_a3`, `admin`, and feature count in the crosswalk; do not silently drop rows.
- Archive checks already completed: 14,909,524 bytes; SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; MD5 `63b322fddc41d4c6877eafe4e763c897`; ZIP test passed; embedded version 5.1.1; 4,596 features; unique/non-null `adm1_code` and `ne_id`; 4,595 valid geometries; one invalid Goiás geometry; no positive-area overlaps among valid features. Checksum matches independent published references but is not a publisher-signed checksum.
- Source README says the theme is beta, coverage excludes some small/disputed units and principalities, statistical codes are incomplete, and some Brazil/North Africa/Central Asia boundaries may be undersampled for reprojection. It identifies Natural Earth as public-domain data; retain attribution/source/version and the beta caveats in the project data provenance.
- No geometry was repaired, no crosswalk was fabricated, no source archive/province dataset was committed, and no game code/data/dependencies/architecture/gameplay scope changed.
- **Exact next task for a new session:** create a review-only CSV/table proposal for the 74 unmatched parent codes and counts using the verified source attributes plus the current 177 country codes; classify obvious parent relationships only where source evidence is explicit, label all ambiguous cases `REVIEW_REQUIRED`, and do not integrate the data. Then ask the user only for any necessary scope decision.
undefined

## 2026-12-11 — selected-country identity HUD
- [x] Show the selected country's existing ISO3 identifier in the lower map HUD (implementation commit `7971b777222f6e9ab5d752b394441320c31714b9`).
- [ ] Verify CI run `48830179937`.
- [ ] Verify updated HUD on Android alongside landscape map layout.
- No gameplay system or Admin-1 province data added.


## 2026-12-11 — map information HUD
- [x] Display existing selected-country ISO3 identifier.
- [x] Display existing selected-country continent beside ISO3 (commit `9844636246068d0e9561a98bdae6c2410aeab005`).
- [ ] Verify CI run `48830914266`.
- [ ] Confirm selected-country details fit and remain readable on Android landscape layout.
- Next milestone after HUD validation: design/implement a country information panel using only current country attributes; no new systems until approved.


## 2026-12-11 — country info panel layout
- [x] Expand selected-country HUD into a labelled country information card using only current fields (name, ISO3, continent), commit `64b848f2d44d7e50aa34a2e23c5808c9e660db01`.
- [x] Adjust map hit-test boundary for the taller panel.
- [ ] Verify CI run `48831335517`.
- [ ] Confirm panel readability and map touch area on Android landscape.
- Next: after phone confirmation, continue the map foundation with a small map navigation/layout pass. Do not invent country stats or import Admin-1 data prematurely.


## 2026-12-11 — country selection rendering
- [x] Match selected-country highlight by ISO3 identity where available; retain name fallback for missing identifiers (commit `63cf80e8f0dfecb25fc5808b6686d74840974c05`).
- [ ] Verify CI run `48833717847`.
- [ ] Verify highlight behavior on Android for a country represented by multiple map features.
- Province data remains separate and unimported.


## 2026-12-11 — mobile map controls
- [x] Align zoom-in/out hit areas with the rendered button coordinates after the country information panel height increased (commit `9d0ab740e51a1e0e2b4a8dfaad689b304d3c860f`).
- [ ] Verify CI run `48834242056`.
- [ ] Android device confirmation of both zoom buttons.
- Continue reviewing map input/layout edge cases before adding new strategy systems.


## 2026-12-11 — map rendering performance
- [x] Skip country polygons whose projected bounds do not intersect the viewport (commit `8d8a7cdf93ec8f82bd261745eaf43af6bac7d319`).
- [ ] Verify CI run `48854380818`.
- [ ] Measure Android frame rate/frame time at world view and zoomed regional view; compare before/after if baseline is available.
- Do not claim a measured performance gain until device testing. Continue with small map-foundation optimizations only; no new strategy feature without approved scope.


## 2026-12-11 — Admin-1 crosswalk review checkpoint
- [x] Reopen and verify the user's source archive (size/hash/ZIP integrity).
- [x] Recompute the 74 unmatched `adm0_a3` groups / 458 features against the game's 177 country ISO3 codes.
- [x] Add review-only CSV `data/review/admin1_unmatched_parent_crosswalk_review.csv`; all 74 rows retain `REVIEW_REQUIRED` and source fields. No automatic mapping or data import.
- [x] Verify viewport-culling CI run `48854380818` = success (headless Godot 4.4.1 only).
- [ ] Inspect Goiás `BRA-1294` repeated/consecutive/near-duplicate ring coordinates and self-intersection using unchanged source bytes; diagnosis only.
- [ ] After that, continue evidence-backed crosswalk classifications; keep ambiguous/special/disputed rows `REVIEW_REQUIRED`.


## 2026-12-11 — UI/design implementation sequence (user-confirmed)
This section clarifies the order and timing of visual design work within the existing approved scope. It does not add gameplay systems or change the approved feature list.

- **Milestone 0–1 — map foundation (current):** keep the current map/HUD readable and touch-friendly; fix verified layout/input defects only. Do not pause the map/data foundation to build a large collection of unfinished menus. The current country card is a basic prototype, not the final visual design.
- **Milestone 2 — playable strategic slice:** begin the main visual design system alongside the first playable slice. Establish a consistent mobile strategy-game visual language (typography, spacing, colors, panel hierarchy, buttons, icons and map overlays), then apply it to the country overview and the already-approved slice controls: pause/time progression, province ownership/AI tick, and save/load. Design only the controls and information required by the approved features; do not invent additional systems or unsupported country statistics.
- **Milestone 3 — system-specific screens:** design and implement the screens/panels needed for the approved politics, diplomacy, economy/industry/production, research, military/fronts/logistics, events and intelligence systems as those systems are implemented. Reuse the Milestone 2 design system for consistency; do not create all screens as disconnected mockups in advance.
- **Milestone 4 — final visual and mobile polish:** responsive layout across phone aspect ratios, safe areas, readable text, touch target sizing, accessibility, Turkish/English localization, performance and stability polish, save compatibility, and Android release preparation.

**Design quality gates:** mobile landscape first; large touch targets; readable at phone scale; low-memory/performance awareness; use only assets/resources cleared under ASSET_SOURCES.md; verify exact license and attribution before integration; keep HOI4 as high-level inspiration only and create original UI/art. CI/editor previews do not replace Android device verification. Do not mark visual work complete until it is implemented and checked at the appropriate level.

**Current status:** Milestone 0/1 remains active. Major UI design has a planned start at Milestone 2; no final visual theme or complete screen set is claimed as implemented today.


## 2026-12-11 — Goiás BRA-1294 ring diagnosis (source-only, no repair)
- Reopened the Library copy of `ne_10m_admin_1_states_provinces.zip`; current bytes: 14,909,524 bytes, SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; ZIP integrity test passed.
- Inspected Natural Earth record `BRA-1294` (Goiás, `BR-GO`): Polygon, one exterior ring, 1,417 coordinate entries. The self-touch point `(-47.30248185885068, -16.040054212431983)` occurs at zero-based indices 263 and 348.
- The path `ring[263:349]` contains 86 coordinates and forms a closed, simple loop: its first/last coordinate is the repeated point; it has no non-adjacent internal crossing except closure and no crossing with the remainder of the Goiás ring.
- **Key evidence:** this entire closed loop is geometrically identical to the sole boundary ring of Natural Earth feature `BRA-599` (Distrito Federal): Hausdorff distance 0, shared line length 2.98084809720958 degrees, equal perimeter. The loop therefore traces the Federal District boundary exactly; it is not an arbitrary duplicate-coordinate glitch. The Goiás ring encodes the DF enclave boundary as a loop attached to its outer ring at one point, which explains the reported self-intersection at the attachment.
- Diagnostic only: Shapely `make_valid` preview returns a valid Polygon, preserves the reported area to floating-point noise, and has zero positive-area intersection with the DF feature. This is evidence that the enclave/cutout interpretation is coherent, not approval to accept `make_valid` as the production repair. No output was written back and no geometry was modified or imported.
- **Decision gate remains open:** before any production repair, compare the derived result visually and run full neighboring-boundary/topology/overlap checks, then store any approved result as a separately versioned derived geometry with provenance. Preserve the original Natural Earth source unchanged.
- No game code, runtime data, gameplay scope, architecture, assets, or dependencies changed. No CI run was needed for this source-only diagnostic.


## 2026-12-11 — Goiás / Distrito Federal neighboring-boundary validation (diagnostic only)
- Reused the unchanged Natural Earth 5.1.1 archive already hash-verified in this session (14,909,524 bytes; SHA-256 efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05; ZIP test passed).
- Confirmed Goiás BRA-1294 is invalid only at the previously identified self-touch. Distrito Federal BRA-599 source geometry is valid. Its entire boundary is exactly present as the closed 86-coordinate loop in Goiás's exterior ring (Hausdorff distance 0; shared boundary length 2.98084809720958 degrees).
- Built an in-memory diagnostic candidate only: remove the attached loop from the Goiás shell and represent the identical Distrito Federal boundary as an interior ring (hole). Candidate is valid; its area equals the original Goiás polygon area to floating-point precision; candidate has zero positive-area overlap with Distrito Federal.
- Checked all source Admin-1 features spatially adjacent to Goiás. The five valid neighbors with shared boundaries are Bahia BRA-624 (2.5357524445°), Mato Grosso BRA-602 (6.9398194313°), Mato Grosso do Sul BRA-600 (3.1485366410°), Minas Gerais BRA-601 (10.2739505749°), and Tocantins BRA-596 (7.2076620354°). The candidate has zero positive-area overlap with each; shared boundaries remain exact (zero distance).
- This is a diagnostic candidate, not an approved production repair. It was not exported, committed as geometry, or imported into the game. Original Natural Earth bytes remain unchanged. A final visual review is still required before any derived geometry is approved.
- No code, gameplay, runtime data, architecture, dependency, asset, or project setting changed. No CI run required for this source-only geometry analysis.
- Next exact task: inspect the project's actual map rendering of the DF enclave/cutout and confirm the current renderer correctly paints the hole; if not, propose a minimal rendering-only fix with a test plan. Do not integrate the derived Admin-1 province geometry.


## 2026-12-12 — Milestone 1 boundary test update
- Country picking now treats all four geographic bounding-box edges as inclusive before the exact polygon/hole tests.
- A deterministic GDScript regression test is included in CI. This closes the identified rectangle maximum-edge case at source/test level; Android validation remains pending.
- After CI verification, proceed to the approved Milestone 2 UI design-system specification. Do not import Admin-1 geometry until its independent source/topology/crosswalk review is complete.


## 2026-12-12 — Spatial grid edge regression coverage
- Added `tests/test_country_spatial_grid.gd` to exercise exact 15-degree longitude/latitude cell edges, registration on both sides of maximum edges, world-extrema clamping, and out-of-world bounds clamping.
- Added the headless test to `.github/workflows/godot-validation.yml`; the existing country-bounds regression test remains separate.
- Test commit: `92477c843e4352a044c33f79de249f1a6f090cb7`; workflow commit: `53e875056398d8b8af701dfe2a34373f967f407e`.
- Actions run `48949917036` is in progress. Do not mark either regression test or the full workflow green until the run completes.
- No runtime map behavior, rendering, game features, or province data changed. Godot 4.8 Android behavior and real-device layout remain unverified.
- Exact next task: verify run `48949917036`; if green, proceed to the approved UI design-system implementation sequence (theme tokens/styles first), preserving the Admin-1 validation gate.


## 2026-12-12 — Shared UI theme foundation
- Added `scripts/ui_theme.gd` with centralized map, panel, control, text, accent, and warning color tokens plus reusable panel/control StyleBoxFlat factories.
- Updated `scripts/main.gd` to consume those shared tokens and style factories; map drawing, HUD geometry, input handling, and country selection logic were not intentionally changed.
- Added `tests/test_ui_theme.gd` and wired it into GitHub Actions.
- Commits: theme `13c8da4042757e2658885b8adfde613d547b898a`; main integration `b60586a99b7c3f69f06558bafb2e0c9f2de5d4cf`; test `c3c5c2a8e408cb3950891bf5aedb3cd887b56eb9`; workflow `10b5c35f1e8e980ae133473c73af898804663110`.
- Latest Actions run `48950108975` was queued at handoff. Do not claim the new theme test or full CI is green until that run completes.
- Android visual readability, Turkish text clipping, safe-area layout, tap target size, and touch interaction still require real-device validation. This change creates shared tokens/styles only; it does not convert the HUD to Control nodes or add gameplay features.
- Next: verify Actions run `48950108975`; then continue the approved first-pass UI sequence by adding testable reusable UI controls/panel layout without altering map interaction semantics. Preserve the Admin-1 validation gate.


## 2026-12-12 — Responsive HUD geometry extraction
- Moved the existing HUD layout calculations into `scripts/ui_layout.gd`; `scripts/main.gd` now delegates to that helper. Drawing positions and the existing input hit regions continue to consume the same returned layout keys; map rendering, country selection, pan, and pinch logic were not intentionally changed.
- Added `tests/test_ui_layout.gd` for landscape viewports (1280x720, 960x540, 800x360, 2340x1080), safe-area insets, panel bounds, and zoom-control placement/touch size. Wired it into GitHub Actions.
- Commits: layout helper `11653b33cdd58b510986b51514f86f8bf18a52f2`; main integration `36bdc73f4b8369dc2f4a70f5a2a1ea554afb01e9`; test `abf4d5de35ae3f6c2b930d7749e191a77536b94c`; workflow `e7293482d02f89fc27cefde9dd125c5d2df2a362`.
- The new workflow has been queued by the latest push; do not claim success until it completes. The existing previous workflow run was still in progress at the last check.
- This is a layout refactor, not a visual HUD redesign. No new game systems, map data, external assets, or Admin-1 runtime data were added. Real Android layout and gesture testing remain outstanding.
- Next: verify the newest CI run, then continue the country information panel's visual hierarchy/typography while keeping the map interaction layer unchanged. Full device testing can follow after the first UI pass, with incremental automated checks retained.


## 2026-12-12 — Adaptive country metadata layout
- Updated the existing country information panel so wide landscape screens place ISO3 and continent metadata in a separate right-hand column, divided from the country name; narrower screens retain a stacked metadata line.
- The country name still scales down only to the defined minimum when needed. This is presentation-only; no new country data, game mechanics, or map interaction changes.
- Commit: `f394130ff22e4350546d749bc77b5eb7056d0b1a`.
- The latest GitHub Actions run must be checked before declaring validation complete. Android display, Turkish text clipping, and touch behavior remain unverified on a physical device.
- Next: check CI and continue the approved first-pass country panel polish; keep map gestures and the Admin-1 data-validation gate intact.


## 2026-12-12 — Responsive country information layout
- Extracted country-panel column selection into `UI_LAYOUT.country_info_layout()` in `scripts/ui_layout.gd`; wide landscape panels use a separate metadata column, narrow panels keep metadata stacked below the country name.
- `scripts/main.gd` now uses the helper. Added `tests/test_country_info_layout.gd` covering narrow/wide widths and scale changes, and wired it into GitHub Actions.
- Commits: helper `503218f61406c2dc3201602e3111a8683de7c48a`; integration `9db2fe9fee753db882ae27e021e3a2a39335673b`; test `dbd273fc2f5f6851a01ac970d2d686b032a0dea0`; workflow `6ca6dfe90bf490912ad5b75b619d28e0fca97f71`.
- Full UI and map regression checks are still awaiting the newest Actions result; physical Android verification is still required. This is presentation/layout only and does not add gameplay features or Admin-1 runtime data.
- Next: verify Actions and continue first-pass country panel polish, preserving map selection, drag, pinch, and zoom behavior.


## 2026-12-12 — Map gesture region separated from HUD
- Added `UI_LAYOUT.map_interaction_rect()` and routed `_is_map_area()` through it. The map gesture rectangle explicitly excludes the top title strip and bottom country-information panel; zoom buttons remain handled by their existing dedicated hit regions.
- Added `tests/test_map_interaction_region.gd` covering landscape viewport sizes and confirming HUD boundary points are excluded from the map gesture region. Wired it into GitHub Actions.
- Commits: layout helper `ea05bdd601f37711f73f983da1f1d52b9f5fd943`; input integration `a16db9725de66765fa3616e9d9a483b96939fda7`; test `4be25f0e025dafbac26c347233f1129b9a4bc772`; workflow `c0fc4658cc9220b9392491b5e04fa32eaf9f1179`.
- This protects intended gesture ownership; physical-device drag/pinch and tap tests are still required. No gameplay features or province/state runtime data were added.
- Next: verify the newest Actions run, then continue the approved country panel polish and Android first-pass review. Preserve Admin-1 validation gate.


## 2026-12-12 — Responsive country panel text sizing
- Added `UI_LAYOUT.fit_text_font_size()` and applied it to the country name and ISO3/continent metadata in `scripts/main.gd`. Text is reduced only to the configured minimum; this does not guarantee all strings fit, so physical-device and font-coverage checks remain necessary.
- Added `tests/test_panel_text_sizing.gd` and wired it into GitHub Actions.
- Commits: helper `2f29a6d8fdbc5bf6a6922fb947acdd5fecdd6b82`; main integration `3e750f41e5437441eba2af9de83cce48ec797156`; test `1bfe94084d7f50ed308fed1a81c83ecdc0828354`; workflow `4f690cd77b8544a9b863ef425e3c141c41df5875`.
- Earlier Actions run `48957439488` was queued at last inspection; the latest push has triggered a new run. Do not claim the full suite passes until its conclusion is successful.
- No gameplay scope, country data, province data, external assets, or map gesture behavior was intentionally changed. Android runtime, Turkish font glyphs, and narrow-device readability remain unverified.
- Exact next task: verify the newest Actions run; then complete the first-pass HUD review and only request a single meaningful Android device check when the CI baseline is available.


## 2026-12-12 — Empty country panel guidance
- Updated the unselected-country state in the existing country information panel: it now prompts the player to tap the map to select a country instead of showing generic placeholder metadata. The hint appears in the metadata area on wide panels and in the stacked detail line on narrow panels.
- Commit: `13cd495d08b50c0f47192e568a63c439e4b59045`.
- This is a small usability copy change only; selection and gesture code are unchanged. Latest CI run `48957758119` was queued at last check, so validation is not yet confirmed.
- Next: verify current Actions status and inspect the rendered HUD on Android after CI. Do not claim a visual/device pass based on headless tests alone.


## 2026-12-12 — Native HUD migration progress
- [x] Move the lower country information panel to native responsive Godot Controls (implementation present; CI/device validation pending).
- [x] Move the top title strip and zoom-control visuals to native responsive Godot Controls (implementation present; CI/device validation pending).
- [ ] Verify the complete native HUD in Godot CI and on Android; confirm title, panel, zoom taps, map selection, pan, and pinch.
- These are implementation checkboxes only, not test-completion claims. Milestone 1 Android verification remains open.


## 2026-12-12 — input reliability fixes
- [x] Disable Android touch-to-mouse emulation to prevent duplicate input paths (implementation present; validation pending).
- [x] Apply a scaled tap-movement threshold while retaining one-finger pan updates (implementation present; validation pending).
- [x] Trigger redraw when viewport size changes (implementation present; validation pending).
- [x] Rename local map scale variables to avoid shadowing `Node2D.scale` (implementation present; validation pending).
- [x] Enable sensor-based reverse landscape orientation while remaining landscape-only (implementation present; validation pending).
- [ ] Verify CI and perform consolidated Android input/debugger checks. No test completion is implied by the implementation checkboxes.


## 2026-12-17 — Android export milestone evidence
- [x] Configure a manual-only Android arm64 debug APK export workflow.
- [x] Build APK with Godot 4.4.1 and matching templates; verify non-empty APK and debug signature; upload artifact (Actions run #12, success).
- [ ] Install and verify launch, landscape layout, map rendering, touch selection/pan/pinch, and zoom controls on a physical Android device.
- [ ] Complete Admin-1 source provenance, topology, and parent-code review before any province geometry import.
- Note: this APK is a debug test build of the existing map prototype. It is not a playable full grand-strategy game or Play Store release.


## 2026-12-19 — Android map foundation device evidence
- APK #20 run #20 exported successfully; artifact ID `17302167840`. User installed it and provided a landscape screenshot plus two recordings.
- Screenshot confirms landscape HUD/map composition at zoom 0.86. Overlay sample: 53 FPS static, 34.0 MB Godot static memory, 1,353 objects, 177 countries.
- Recordings show country selection/highlighting and ongoing pan/zoom; user reports no more freezing. Movement FPS still fluctuates and can reach around 20, so this is not a completed stable-performance benchmark.
- The basic country identity panel (name/ISO3/continent) is now device-observed. It is not a strategic overview with gameplay values.
- Keep APK #20 as baseline. Do not mark all touch controls or performance profiling complete; isolated zoom-button/pinch-release and repeatable pan average remain open.
- No Admin-1/province geometry imported. Next dependency for a playable province-ownership slice remains the existing Admin-1 source/topology/parent-policy gate.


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


- [ ] Complete review-only QA of 28-country + four-neighbor coordinated 1:50m package: identity/exact-copy checks passed (32/32), but multipart island-by-island and full shared-border topology checks remain before any approved whole-world simplification experiment.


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


## 2026-12-19 — Full-world topology validation tool selection (research only)
- Shapely 2.1.2 / GEOS 3.13.1 is a technically suitable independent offline validator candidate: individual geometry validity plus coverage overlap/shared-edge checks. License: Shapely BSD-3-Clause; GEOS LGPL-2.1.
- A synthetic API smoke test passed in the available analysis runtime, but the pinned 205-country Natural Earth source could not be transferred from the GitHub connector into that runtime. Full-world self-intersection, hole, overlap, and gap checks remain **not run**.
- Mapshaper remains an offline simplification candidate only (MPL-2.0); do not run automatic repairs or simplification before the source topology gate and approval.
- No runtime, dependency, workflow, or gameplay changes. The 205-country geometry QA milestone remains open.
