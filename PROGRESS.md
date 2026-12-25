# Progress Log

## Current snapshot
**Status:** mobile-oriented world-country map prototype. This is not yet a playable strategy game.

### Implemented in repository
- Godot project configuration and main scene.
- GDScript country polygon renderer and initial country selection.
- Country polygon rings and geographic bounding rectangles are now precomputed once after GeoJSON loading; drawing and selection reuse cached shapes instead of rebuilding ring arrays from raw GeoJSON on every selection. Selection first rejects shapes whose bounds do not contain the point.
- Reduced Natural Earth 1:110m Admin-0 GeoJSON with 177 country-level features.
- Landscape-first 1280×720 reference viewport with canvas_items scaling, expand aspect handling, handheld landscape orientation, and Compatibility renderer.
- Basic mobile HUD and on-screen plus/minus zoom buttons; latest sizing is based on landscape viewport dimensions.
- One-finger map drag, one-finger tap selection, and two-finger pinch zoom code.
- Mouse drag/wheel remains available for desktop editor testing.
- Corrected the plus/minus button hit areas to match the visible controls.

### Checks actually performed
- Commit `760897e` adds cached country geometry and bounds. The GitHub Actions run for this commit must be checked before marking the optimization validated; no Android frame-time benchmark has been run.
- GitHub Actions run **48776393245**, commit **48f8d8a4e60cd4f739c26cb329e2e8d9196535b7**, completed with conclusion **success** on 2026-12-11.
- Workflow used the official Godot 4.4.1 Linux release archive, ran `godot --headless --editor --path . --quit`, parsed JSON files, and checked that the GeoJSON is a FeatureCollection with 177 features.
- The prior setup failure was resolved by replacing the unavailable third-party Godot setup action.
- **Not runtime-tested in the user's Godot app or on Android.** CI headless import is not proof that the game launches correctly or that touch controls work on a phone.

### Not implemented
Province/state-level map, strategic simulation clock, country management panels, AI, diplomacy, economy, production, research, military systems, logistics, intelligence, events, save/load, localization, Android export and release.

### Current limitations
- Country boundaries are low-detail global overview data, not playable provinces.
- Country hit testing now checks GeoJSON interior rings (holes) as well as outer rings; verify rendering/selection edge cases in Godot runtime.
- Map projection is a simple equirectangular display approximation.
- Pinch gesture handling and touch controls require Godot/Android runtime tests.
- HUD currently provides only basic map status and zoom controls, not full strategy menus.
- The user reports that the main scene launches in Godot **4.8.stable** (2026-12-11 screenshot). This is a user-observed editor run, not a verified Android export/runtime test.
- The user said the map remained too small and explicitly requested landscape orientation. The project has now been switched to landscape; the resulting layout has not yet been checked on the phone.

### Last completed task
- Expanded the research catalog with UI/HUD frameworks, themes, map/editor systems, save/load references, settings patterns, and a curated free-asset index (`RESEARCH_SOURCES.md`). No external plugins or art were imported.
- Refactored country map geometry handling to precompute polygon rings and geographic bounds once after loading; drawing and hit-testing reuse this cache (`760897e`). This is a code-level optimization hypothesis; performance gain is not yet measured on Android.
- Fixed touch index errors reported by the user (`c1198f6`, `c45e48c`).
- User confirmed the main scene launches in Godot 4.8.stable.
- Changed project orientation and base viewport to landscape 1280×720; retained canvas_items scaling and added expand aspect handling (`aac0ac3`).
- Recalculated HUD scale from both landscape dimensions and adjusted initial map zoom (`9d4b656`).
- Added a CI assertion for landscape settings (`1e47b18`).
- Updated the technical stack and roadmap to make landscape-first presentation explicit.

### Current phase gate
Implementation is authorized within the existing GAME_FEATURES.md and ROADMAP.md scope. The earlier research-only restriction is historical and superseded. Do not expand gameplay scope or change major architecture without user approval.

### Current research findings (2026-12-11)
- Inspected the live `scripts/main.gd`: current selection uses cached polygon rings and geographic bounding rectangles; it still loops through candidate shapes and uses point-in-polygon. GeoJSON interior holes are not represented. No province map or raster ID lookup exists.
- Compared cached polygons with an OpenGS-style province-ID lookup texture. Current recommendation is to retain cached polygons for the existing 177-country prototype and revisit only with a representative province dataset plus Android profiling. No architecture change approved.
- Province Map Builder is the more documented province-authoring candidate, but exact GitLab source/license audit remains incomplete. Map Province Creator has an MIT/Godot 4.4 Asset Library listing, but Codeberg source could not be inspected; not enough evidence to select either.
- Native Godot Control/Theme is the lowest-risk UI baseline. GoHUD 1.3.0 is MIT and declares Godot 4.7+, creating a mismatch with CI Godot 4.4.1. Themey has MIT code, CC0 images except Apache-2.0 MaterialIcons, and a bundled font license still to verify.
- Official Godot docs confirm Compatibility is the broadest low-end/mobile renderer and does not expose RenderingDevice; GDExtension Android manifest entries require actual native binaries and device validation.

### Research closeout — 2026-12-11
- Completed the targeted source/license checks available for GoHUD and Themey, including bundled fonts and icon notices.
- Recorded the final candidate matrix and unresolved source-access limitations for Province Map Builder and Map Province Creator in RESEARCH_SOURCES.md section 18.
- Research-only conclusion: native Godot Control/Theme is the lowest-risk UI baseline; cached polygons remain the map baseline until province-scale data and Android profiling justify a change. These are recommendations only, not approved architecture changes.
- No third-party code, plugins, assets, fonts, or map data were integrated. No game code, scenes, project settings, or gameplay design were changed.

### Exact next task — IMPLEMENTATION
1. Continue Milestone 0/1 by validating the current map foundation and fixing only verified defects.
2. Do not add gameplay features or change major architecture without user approval.
3. Keep CI 4.4.1 evidence separate from Godot 4.8.stable phone/editor evidence.
4. Update handoff and test evidence after meaningful changes; verify latest commit and Actions.

### Progress measurement
Do not invent a completion percentage. Track verified milestones; the current work is still an early prototype.


## AUTHORITATIVE CURRENT STATUS — 2026-12-11
- User has explicitly authorized implementation to resume within the existing approved scope. This supersedes earlier research-only / wait-for-authorization wording above.
- Research catalog sections 14–18 are the completed baseline; do not repeat broad discovery.
- Current milestone: 0/1 foundation. Existing country map, cached polygon geometry, country selection, touch pan/pinch code, zoom buttons, and landscape project settings are implemented. Landscape/touch behavior is not yet verified on the user's Android device.
- CI runs Godot 4.4.1; user's editor was reported as Godot 4.8.stable. Keep these test contexts separate.
- Exact next task: inspect and improve the existing mobile map foundation only, using the smallest verified fix; then run CI and update this handoff. No new gameplay features or major architecture changes.
- GitHub freshness rule: update this file, CONTINUE_HERE.md, SESSION_SUMMARY.md and CHANGELOG.md after meaningful work; verify latest commit, saved files and Actions before ending.


## ALWAYS-CURRENT GITHUB SOURCE-OF-TRUTH RULE (user-approved 2026-12-11)
- GitHub is the canonical project memory. Keep it synchronized throughout every session, not only at the end.
- Before work, verify the live default branch/latest commit, current handoff/progress, relevant design/source files, and latest test evidence. Live repository state overrides chat summaries.
- After every meaningful implementation, test, discovery, blocker, or user decision, update relevant docs in the same session. At minimum keep PROGRESS.md, CONTINUE_HERE.md, and SESSION_SUMMARY.md aligned; update ROADMAP.md, CHANGELOG.md, RESEARCH_SOURCES.md, TECH_STACK.md, and ASSET_SOURCES.md when their facts change.
- Record phase/milestone, implemented vs tested status, exact engine/CI versions, latest verified commit, test outcomes, limitations, sources/licenses, and one exact next task.
- When rules/phases change, reconcile every document that repeats the old instruction; fetch saved files again to verify consistency.
- Commit related code and handoff updates together when practical. Never claim a write or test succeeded without verifying the result.
- Before ending each session, verify latest commit, Actions status, and live handoff documents. New chats must not repeat completed research or trust stale chat summaries.


## 2026-12-11 implementation update — touch gesture guard
- Updated scripts/main.gd to track whether a multi-touch gesture occurred and suppress country selection for the remainder of that gesture. The flag resets after all active fingers are released.
- This prevents the final finger release after pinch/pan from being interpreted as a single-tap country selection.
- Change committed as fa40577b26c4df8aba4cf03bf46a447c576e64be.
- Verification: fetched the saved source and confirmed the multi-touch flag, tap guard, and reset logic are present. GitHub Actions run 48791470497 was still in progress at the last check; no pass/fail claim yet.
- Not verified: actual Android multi-touch behavior on the user's phone. CI is not a substitute for device testing.
- Exact next task: wait for/check Actions result, then review any failure. If CI passes, ask user to test pinch zoom and ensure releasing fingers does not select a country. Keep the current map architecture and approved feature scope.

## 2026-12-11 — strict country GeoJSON validation
- Inspected all 177 live GeoJSON country features: 177 unique three-character ISO3 IDs, 289 polygon rings, 4,729 coordinate pairs; no missing names/IDs/geometries, unsupported geometry types, duplicate IDs, unclosed/undersized rings, non-finite coordinates, or out-of-range longitude/latitude values were found.
- Added `tools/validate_world_data.py`, a reusable structural validator for country IDs, Polygon/MultiPolygon rings, ring closure, and coordinate bounds.
- Added the validator to `.github/workflows/godot-validation.yml`. Workflow run after this commit is pending; no CI pass is claimed yet.
- This is data-quality validation only. It does not validate polygon topology, visual rendering, touch input, or Android performance.
- Current phase remains Milestone 0/1 mobile map foundation. Country map, touch pan/pinch, selection, zoom controls and landscape config are implemented; the user reports the touch behavior works. The post-landscape visual layout and Android performance remain unverified.
- Exact next task: verify the new Actions run; inspect and fix any validator/engine errors. Then continue only with verified map-foundation work. Do not add gameplay features or change map architecture without approval.


## 2026-12-11 — GeoJSON interior-ring selection fix
- Commit: b6fc5d07892be8c68b9283d88b5a2789276d3940.
- Updated scripts/main.gd to cache each polygon's interior rings and exclude points inside those holes from country hit-testing. The change preserves the cached-polygon architecture and does not add gameplay features.
- Source review after commit confirmed the new outer-ring and hole checks are present.
- GitHub Actions run 48793979518 was in progress at the last check; do not claim CI success until it completes.
- Not yet tested: Godot 4.8 editor runtime, Android selection behavior, map drawing of holes, and performance impact. The renderer still fills only outer rings, so this fix addresses selection correctness only; visual hole rendering remains a limitation.
- Current milestone: 0/1 mobile map foundation.
- Exact next task: verify Actions run 48793979518; if successful, next review rendering/hit-testing edge cases without changing architecture, then schedule one meaningful landscape phone check.

## 2026-12-11 — GeoJSON hole rendering fix
- Commit: 98e5d1b83e4460b7c265f7ce4c15be0c3bab86cb.
- Updated `scripts/main.gd` to render the existing GeoJSON interior ring as a map-background cutout. The dataset inspection found one such hole: South Africa's interior ring, with Lesotho represented as a separate country feature later in draw order; this lets Lesotho render over the cutout.
- This is a focused rendering correction using the existing cached polygon data and draw pipeline; no new dependency, feature, or architecture was introduced.
- Source was fetched after commit and the new cutout drawing block was confirmed. GitHub Actions run 48795416824 was queued at the last check; CI result is not yet known.
- Not tested: Godot 4.8 runtime rendering, visual coastline/outline quality, and Android performance. The cutout approach uses the current flat map background, so it is suitable for the present uniform background; revisit if the map background becomes textured.
- Current milestone remains 0/1 mobile map foundation. Exact next task: verify CI; if it passes, arrange one landscape phone screenshot to visually confirm the South Africa/Lesotho area and overall map layout. Do not move to province data until the current map foundation is visually verified.


## 2026-12-11 — province-data source evaluation
- Reviewed the official Natural Earth 1:10m Admin-1 States/Provinces source and the Province Map Builder candidate against the live project engine/CI constraints.
- Recommended data candidate: official Natural Earth 5.1.1 Admin-1 (over 4,500 first-order subdivisions; 14.22 MB package). It is public-domain Natural Earth data, but the publisher labels the theme beta, documents small-country/disputed-area coverage gaps, and warns that subdivision boundaries/codes change frequently.
- Province Map Builder 0.3.1 is listed MIT and Godot 4.6, but is marked unstable; user's editor is reported 4.8 and CI remains 4.4.1. Exact source and Android runtime compatibility remain unverified. Do not integrate it.
- No province data or plugin was copied into the game. No code or game behavior changed in this research/documentation step.
- Next exact task: define stable country/province IDs and parent-country linkage using current country ISO3 IDs, then download and validate the official Admin-1 source in a separate data-preparation step before committing any gameplay data.

## 2026-12-11 — engineering helper research
- Inspected actual upstream README/source/license material for Profily, Godot Mobile Template save/smoke code, OpenStreetMap Racer parser/tile pipeline, Azgaar map generator, plus Mapshaper and Tippecanoe docs.
- Recommendations, links, licenses, version compatibility, and reuse decisions are in RESEARCH_SOURCES.md section 20.
- No code, plugin, dependency, art, or data was imported. CI remains Godot 4.4.1 while user editor is 4.8; plugin compatibility must be reconciled before adoption.
- Exact next task remains controlled Natural Earth Admin-1 data validation; apply offline geometry cleanup/simplification and deterministic data tests, then benchmark on Android before selecting runtime architecture.

## 2026-12-11 — AI coding-agent research
- Researched Godot MCP Toolkit, Beckett Godot MCP Lite, OREBRON Godot MCP, godot-agent, and lifeiscontent/godot-mcp. Exact links, features, host requirements, version notes, and adoption decision are in RESEARCH_SOURCES.md section 21.
- Important correction: official Godot archive currently lists 4.8-rc3 (8 Dec 2026), not 4.8 stable; latest stable is 4.7.2 (18 Aug 2026). Existing CI is 4.4.1 (EOL). Do not silently use an RC as production baseline.
- User workflow is Android phone + Godot Android editor + ChatGPT mobile; researched MCP bridges generally need a local desktop host/client. No agent addon was installed or code changed.
- Next: verify exact Godot About/version string if user can share it; plan stable CI baseline migration from 4.4.1 to 4.7.2 with a separate optional/manual 4.8-rc3 compatibility run. Continue GitHub-based review until a supported local host exists.

## 2026-12-11 — live editor / Android MCP research
- Deep-inspected hybridindie/godot-mcp (MIT; stable Godot 4.4–4.7, beta verified 4.8-beta2; live editor scene/script/run/debug/screenshot/profile tools with safety gates) and GeorgeMee/godot-mcp-android (Android editor plugin experiment with Termux/PC transport).
- Android experiment source confirms localhost HTTP/WS servers, but no auth in current handlers, wildcard CORS, file-write and scene-mutation tools, README lists auth/allowlist as future work, and no root LICENSE was found. Do not install or expose it.
- ChatGPT in this conversation cannot connect directly to arbitrary localhost MCP or see/control the phone's Godot viewport. Connected GitHub integration can continue repo edits and Actions checks.
- Full decision and links recorded in RESEARCH_SOURCES.md section 22. No game code/addon/server/package changed.

## 2026-12-11 — user-approved source and Claude policy
- User asked future AI sessions to use the already researched sources/helpers rather than repeat broad searches or silently switch to unrelated repositories. Policy is now in MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md; handoff points to RESEARCH_SOURCES.md sections 20–22.
- New candidates require user-facing rationale and approval before adoption; official docs/upstream updates remain allowed for compatibility/security checks.
- User mentioned Claude may be connected later but explicitly said not now. No connection or credential request is authorized until the user says ready.
- No game code, dependencies, or integrations changed.


## 2026-12-11 — stable country/province schema baseline
- Created `COUNTRY_PROVINCE_SCHEMA.md` (commit `2d0f09ff74ef75be99b905d02fda1b0c9acc9e4b`).
- Defined immutable project IDs, source-code crosswalks, country/province record shapes, parent-country links, geometry validation, import gates, and explicit non-decisions.
- The schema is a documented design baseline only. No Admin-1 dataset has been downloaded/imported; no game code, renderer, plugin, or gameplay feature changed.
- Existing `data/countries.json` remains a placeholder. Existing GeoJSON contains 177 country features with unique ISO3 identifiers, which can seed country project IDs.
- Exact next task: validate the official Natural Earth Admin-1 v5.1.1 download against the schema (fields, IDs, coverage, parent-country matches, geometry, size). Do not import it until validation results are reviewed.
- Latest verified checks: GitHub Actions run 48803902120 succeeded on commit 2d0a4f78943cb7dd1ec4eaa0c510b4d2e4f8dcdf. This validates CI Godot 4.4.1 headless import and existing country data only; it does not test Admin-1, Godot 4.8 runtime, or Android behavior.
- Current milestone remains 0/1 mobile map foundation. Landscape/touch visual validation on the user's phone is still pending.


## 2026-12-11 — pinned Admin-1 source-data validation
- Inspected Natural Earth Admin-1 v5.1.1 from a version-pinned Natural Earth-maintained GitHub source export (upstream commit `ca96624a56bd078437bca8184e78163e5039ad19`; GeoJSON blob `4a8438f98ac7dfec7dc1739b1eaf91398ad33f22`). The official ZIP could not be downloaded in this environment, so archive checksum/byte equivalence is not verified.
- 4,596 features; 4,596 unique `adm1_code`; 3,945 Polygon / 651 MultiPolygon; 1,295,319 coordinate positions; 111 interior rings across 94 features.
- Basic geometry checks: no empty/other geometries, non-finite/out-of-range coordinates, unclosed rings, or undersized rings. This is not a full topology/self-intersection validation.
- Seven features have no name; 372 lack `type_en`. Do not invent missing metadata.
- Exact parent matching: 4,138 features map to the existing 177 project countries; 458 features across 74 parent codes are absent from the current Admin-0 country file. No automatic sovereign-code fallback is approved.
- GeoJSON export is about 39.96 MB versus about 128 KB for the current country file (~312x). Full-world runtime loading is not approved; prepare/reduce offline and benchmark.
- Natural Earth calls the theme beta and notes coverage gaps. Licensing clarification requires reviewing/excluding GADM-dependent Admin-1 attributes (English type and valid-from/valid-to) from derivative copies if avoiding that concern.
- No dataset, code, addon, renderer, or gameplay feature was imported or changed.
- Exact next task: complete official ZIP provenance/checksum verification when accessible, perform polygon topology/self-intersection and overlap checks, and produce an unresolved-parent report for the 458 unmatched features. Do not import until these gates and mobile-size testing are reviewed.


## 2026-12-11 — latest CI verification and device-test handoff
- Latest default-branch commit checked: `e5561c7eea7375562c13b0a76e5928458c223610` (documentation checkpoint).
- GitHub Actions run `48813882848` completed with conclusion `success`. All steps passed: checkout, official Godot 4.4.1 installation, headless project import/script validation, landscape settings, `tools/validate_world_data.py`, and JSON/177-feature GeoJSON validation.
- Re-fetched `scripts/main.gd` and confirmed the current touch gesture guard, pinch zoom path, tap suppression after multi-touch, and reset after all fingers release are present. This is source inspection, not Android runtime proof.
- Official Natural Earth download landing page confirms Admin-1 v5.1.1 is a beta dataset with documented coverage gaps and frequently changing subdivisions. The official ZIP/CDN archive could not be retrieved in this environment, so no archive checksum or byte-level provenance is claimed.
- No game code, map data, plugin, asset, or gameplay design changed in this checkpoint.
- **Next exact task:** user verifies the current landscape build in the Godot Android editor: map layout, zoom buttons, one-finger pan/tap, two-finger pinch, and that releasing a multi-touch gesture does not select a country. Ask for one screenshot if layout/rendering needs visual review. After that, resume offline Admin-1 archive/topology and reduced-data checks; do not import Admin-1 yet.


## 2026-12-11 — session status and handoff refresh
- Latest documentation-only checkpoint commit: `3c90055b5e04f49f2bfe0e1846a7d5a2f776fa03`.
- GitHub Actions run `48814592034` completed successfully after the progress/handoff refresh. Godot 4.4.1 headless import/scripts, landscape settings, existing country data schema validator, and JSON/177-feature GeoJSON validation passed.
- Current work focus: close the mobile map foundation verification gap, then continue offline Admin-1 source/topology and mobile-size validation. This session did not change game code or gameplay.
- **Done:** project scaffold; 177-country GeoJSON; country polygon rendering/selection; landscape reference viewport and on-screen zoom controls; touch pan/tap/pinch code; stable country/province ID schema; pinned Admin-1 candidate structural review; source/license/helper research; CI validation.
- **Not yet verified/done:** Android visual/touch runtime check; exact production Godot version alignment (CI 4.4.1 vs user's reported editor version); official Natural Earth ZIP checksum; full polygon topology/self-intersection/overlap checks; handling of 458 unmatched parent features; offline reduction and Android memory/frame-time benchmark; playable strategic slice and later strategy systems/content/release.
- No Admin-1 province data has been imported. No gameplay systems have been implemented yet.
- Next exact task: verify the current build on the Android device (landscape, pan, tap, zoom buttons, pinch, multi-touch release). Then resume offline Admin-1 validation; do not import until all data gates are reviewed.

## 2026-12-11 — AI helper research refresh
- Researched additional phone/desktop AI development helpers and current OpenAI Codex availability; findings are recorded in RESEARCH_SOURCES.md section 24.
- New phone-side research lead: MASTE2REZVE/gd-ai-assistant (MIT, Android-first claim, Godot 4.7.2 tested, API key required). Targeted source inspection found project path guard, local backups, post-write verification, and a 20-backup retention cap; not a full security or Android test. Not installed.
- New native plugin lead: yurineko73/Godot-MCP-Native (MIT, 155 tools, no external Node/Python dependency, but Asset Store labels v1.0.8 unstable and HTTP auth is optional). Not installed.
- Desktop bridge lead: hi-godot/godot-ai (MIT, Godot 4.7+ recommended, uv/Python + MCP client, authenticated local bridge; telemetry opt-out documented). Does not solve phone-only hosting. Not installed.
- Codex Cloud is currently not included with Free/Go; no account upgrade or new service is required for the current connected-GitHub workflow.
- Official Android editor docs still describe early-access/phone UX limitations. Keep current workflow GitHub + Actions; Android editor is for on-device run and visual/touch proof.
- No plugin, API key, server, dependency, game code, or data was added. No project architecture or gameplay scope changed.
- Latest CI before this research: run 48815931663 completed successfully (Godot 4.4.1 headless validation, landscape config, current country data checks).
- Next: continue offline Admin-1 topology/provenance/reduction validation and prepare a deterministic map smoke test; request device screenshot only at the next meaningful visual checkpoint.


## 2026-12-11 — source validation status
- Completed: rechecked official Natural Earth Admin-1 v5.1.1 source description and public-domain terms; captured beta/coverage/attribute/geometry caveats; detected and resolved a documentation precedence conflict by marking the older proposal superseded.
- Still open: official ZIP checksum/byte verification, full topology/self-intersection/overlap validation, review/exclusion policy for 458 unmatched features, mobile simplification and measured size/performance, Android device visual/touch validation.
- Existing pinned export counts are research facts only; no data has been imported. No gameplay/runtime code changed.


## 2026-12-11 — Admin-1 validation pipeline review
- Audited existing repository files: Admin-1 source is not present in the repo. The current tools/validate_world_data.py validates only the 177-country Admin-0 GeoJSON (feature count, IDs, Polygon/MultiPolygon structure, ring closure, finite/ranged coordinates). It does not test Admin-1 topology, self-intersections, shared-edge consistency, overlaps or province-parent crosswalks.
- Reviewed Mapshaper official topology/simplification documentation and upstream license. It is MPL-2.0 and remains an offline-only candidate; its topology detection depends on exact shared coordinates. -clean, keep-shapes and simplification intersection rollback can assist but do not replace independent validation.
- TopoJSON is worth a measured offline size comparison; docs report typical 2–5x smaller than GeoJSON, but no project-specific result exists and runtime format is not selected.
- No Admin-1 source/archive exists in this repo, so topology/simplification tests were not run. Official archive checksum remains unverified. No game code/data/dependency changed.
- Next: obtain the pinned source archive in a suitable environment, run read-only diagnostics, then create separate derived candidates and compare metrics. Android map visual/touch validation remains a separate device gate.


## 2026-12-11 — grand-strategy tool research
- Added source-reviewed references: OpenGS (MIT, Godot 4.6/Forward+, map algorithms reference), OpenGS Map Tool (MIT, desktop Python procedural province authoring only), Civ2025 (MIT, Godot 4.3 Android strategy reference), GS Map Editor (MIT, Godot 4.5 C++ editor extension; Android not verified).
- Evaluated candidates: Province Map Builder (MIT but unstable and Godot 4.6–4.6.3 only), Profily (MIT, Godot 4.6+), Godot SQLite (MIT, v4.9 marked unstable, minimum Godot 4.7.1, 72.10 MB). None approved or installed.
- Compatibility warning: CI baseline Godot 4.4.1 differs from user's previously observed Godot 4.8 editor. No candidate should be added before CI and Android export testing.
- Built-in Godot profiler remains first choice. No gameplay scope, architecture, renderer, save format or project code changed.


## 2026-12-11 — strategy simulation and mobile performance review
- Reviewed Age Of History Of Conquest (GPL-3.0) as a data-driven province-map/turn/economy/AI/diplomacy architecture reference; no code copied and GPL reuse not approved.
- Reviewed SOVEREIGN README as a high-level Godot simulation architecture example; no LICENSE file found, so code/assets/data are not reusable on current evidence. It targets Godot 4.6.2/Forward+ and is not a direct mobile/CI match.
- Reviewed Sparta MIT/Godot 4.7; not adopted due engine and scope mismatch.
- Added official Godot renderer, profiling, navigation-performance, thread-safety and 2026 mobile QA references. Key direction: measure on actual Android hardware; do not select renderer/addons based on desktop assumptions; keep simulation adjacency separate from visual geometry.
- No code, asset, data, dependency, renderer setting, architecture or gameplay scope changed.


## 2026-12-11 — multi-touch gesture correction
- Inspected the live mobile input flow and found a verified interaction edge case: after a two-finger pinch, releasing one finger could let the remaining finger continue as a one-finger pan before the gesture ended.
- Updated `scripts/main.gd` so a gesture that has involved multiple fingers remains classified as multi-touch until all fingers are released. This prevents an unintended pan during pinch release; normal single-finger pan remains available for gestures that began with one finger.
- Commit: `559afcdd3a0c0f0a5a602bdb8716228dc75ab822`.
- Test status: source-level change committed; Godot/Android runtime behavior is **not yet tested**. Run CI and request a phone check at the next visual milestone.
- Exact next task: verify the latest CI run, then continue map-foundation QA. Do not begin Admin-1 import until archive provenance, topology, parent crosswalk and mobile-size gates pass.


## 2026-12-11 — latest pinch-release CI verification and map-foundation handoff
- Rechecked live default branch and latest commit: `2707111e143b63c681ecbf5342c8576965261b22` (documentation handoff checkpoint).
- GitHub Actions run `48821642924` for that commit completed successfully. The single `validate` job passed checkout, official Godot 4.4.1 installation, headless project import/script validation, landscape settings, country map schema, and JSON validation.
- Re-fetched `scripts/main.gd`, `project.godot`, `scenes/main.tscn`, and `tools/validate_world_data.py`. Source confirms cached country polygons, outer-ring rendering, interior-ring cutouts and hole-aware selection, pinch zoom, one-finger pan/tap, zoom buttons, and multi-touch tap/pan suppression until all fingers are released.
- Read-only scan of the live 177-feature GeoJSON found one 360-degree longitude seam edge in Antarctica's world-spanning polygon; no additional antimeridian-crossing edge was found. This is a map-seam observation, not a confirmed defect or a geometry/topology certification.
- No game code, map data, dependencies, assets, gameplay scope, or architecture changed in this checkpoint.
- **Still unverified:** Android runtime/touch behavior, post-landscape visual layout, exact user editor/runtime version alignment (reported Godot 4.8.stable vs CI 4.4.1), Admin-1 official ZIP checksum, full topology/self-intersection/overlap validation, 458 unmatched parent records, and mobile reduction/performance.
- **Next exact task:** user runs the current project on the Android phone and checks landscape layout, zoom buttons, one-finger pan/tap, two-finger pinch, and release of both fingers without unintended country selection. Then continue offline Admin-1 provenance/topology/crosswalk validation; do not import Admin-1 until all gates pass.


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


## 2026-12-11 — Admin-1 checksum cross-reference and parent-layer correction
- Additional independent public project records were found for the exact Natural Earth 5.1.1 Admin-1 archive URL and byte size (14,909,524). One project reports SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; another publishes MD5 `63b322fddc41d4c6877eafe4e763c897` and says it pins the publisher's untouched ZIP plus VERSION.txt. These are independent reproducibility references, not a publisher-signed checksum. We have not downloaded/hash-checked the official CDN bytes in this environment.
- Important parent mapping distinction: an independent frozen Natural Earth 5.1.1 snapshot reports 4,596 Admin-1 records and a complete parent join against its 258-feature Admin-0 layer. This does not contradict the earlier 4,138 exact matches / 458 unmatched result against this game's separate 177-feature 1:110m country layer. Do not assume the game's 177 display features are a complete administrative parent reference. Preserve a separate authoritative source crosswalk and explicitly review unmatched codes; do not guess or silently discard them.
- Source references: official Natural Earth Admin-1 page https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/ ; independent checksum/provenance record https://tvwatch.su/google/birdview/blob/main/river/requirements/imported/naturalearthdata.com/naturalearth/PROVENANCE.md ; frozen 5.1.1 dataset/checksum manifest https://github.com/yuiseki/ne-admin0-10m .
- Status unchanged: no archive bytes verified locally, no topology/self-intersection/overlap run, no project crosswalk generated, and no Admin-1 data imported. Keep all import gates closed until the exact source archive and full parent-layer reconciliation are tested.


## 2026-12-11 — latest checkpoint verification
- Latest default-branch commit checked: `c53019ba6916ed12d3fcd6c481cc39cd1f9030b0` (`Clarify Admin-1 checksum evidence and parent mapping`). GitHub Actions run `48823546941` completed successfully; Godot 4.4.1 headless project/script import, landscape settings, country-map schema and JSON validation all passed.
- Re-attempted official Natural Earth archive retrieval using the publisher's linked download URL. The web fetch endpoint reports the binary URL inaccessible, and the direct download attempt failed. No bytes were obtained; do not claim a checksum or topology test.
- No game source, assets, dependencies, province data, architecture or gameplay rules changed. The next blocker is still acquisition of the exact official 5.1.1 archive in an environment that can retrieve binary files; then perform checksum, ZIP/version, geometry/topology and full parent-layer crosswalk validation.


## 2026-12-11 — one-step official archive retrieval retry
- Official Natural Earth Admin-1 v5.1.1 page was re-opened and its direct download link inspected. Publisher lists the standard archive as 14.22 MB and explicitly marks the theme beta; it documents missing Admin-1 coverage for Antarctica, some disputed areas, tiny island nations and several principalities, plus incomplete statistical codes and known boundary/reprojection concerns.
- One focused retrieval attempt was made against the publisher's linked ZIP URL from the available runtime; it failed before any bytes were obtained. Therefore no ZIP integrity, SHA-256/MD5, embedded VERSION.txt, or byte-equivalence result can be claimed.
- No code/data/dependency was changed and no archive was added. Existing 4,596-feature pinned-export inspection remains separate from official ZIP verification. Import gates remain closed.
- Latest default-branch commit before this note: c53019ba6916ed12d3fcd6c481cc39cd1f9030b0. Its Actions run 48823546941 completed successfully (Godot 4.4.1 headless import/scripts, landscape config, country-map schema, and JSON checks). This CI does not validate Admin-1 or Android runtime.
- Next one-step task: obtain the official ZIP bytes through an environment that can download the publisher's binary file, then record its exact byte count and SHA-256 before doing any geometry work.


## 2026-12-11 — exact official ZIP link retrieval retry
- Opened the official Natural Earth Admin-1 v5.1.1 page and extracted its publisher-linked archive URL: https://www.naturalearthdata.com/http/www.naturalearthdata.com/download/10m/cultural/ne_10m_admin_1_states_provinces.zip . The publisher page identifies the archive as 14.22 MB and labels the theme beta, with documented coverage and maintenance caveats.
- Tried that exact publisher URL through the available web retrieval and direct binary-download paths. Both failed before any file bytes were obtained. No ZIP file exists in the project workspace; no hash, ZIP integrity, embedded version, or topology result is claimed.
- No source/game code, data, dependency, architecture, or gameplay scope changed. Keep the Admin-1 import gate closed.
- Latest checked commit before this note: dfa7434a838fb1720f6e7b256029e96582fa80a9. GitHub Actions run 48827461679 completed successfully; this validates only the existing Godot 4.4.1 headless/project-data checks, not the Admin-1 archive or Android runtime.
- Next exact task: resume archive-byte verification only when a suitable download-capable environment is available; then hash the untouched ZIP before extracting or transforming it. Do not repeat broad source research or claim the data gate is complete.


## 2026-12-11 — NACIS CDN archive retrieval attempt
- Found a second distribution URL for the same named Natural Earth 10m Admin-1 v5.1.1 archive: https://naciscdn.org/naturalearth/10m/cultural/ne_10m_admin_1_states_provinces.zip . A third-party provenance record identifies this as the download URL for the 14,909,524-byte archive and records a claimed SHA-256; that record is a reproducibility lead, not publisher-authenticated proof.
- Attempted browser open, the available file-download path, and direct curl. The browser endpoint returned inaccessible; the container could not resolve naciscdn.org (DNS error). No archive bytes were obtained, so no checksum, ZIP, version, topology, or crosswalk validation was performed.
- No game code/data/dependency/settings or gameplay scope changed. Keep Admin-1 import blocked until the exact archive bytes are obtained and independently hashed.
- Next exact task: obtain the untouched archive in a network-enabled environment and verify byte count plus SHA-256 against the independent claim; then inspect ZIP integrity and embedded VERSION.txt before any geometry processing.

## 2026-12-11 — uploaded Admin-1 archive verified; geometry exception found
- User supplied the untouched `ne_10m_admin_1_states_provinces.zip` archive for local inspection. Exact file size: 14,909,524 bytes. SHA-256: `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; MD5: `63b322fddc41d4c6877eafe4e763c897`. Both match previously located independent checksum references. These are byte-identity cross-checks, not a publisher-signed checksum or cryptographic proof of download origin.
- ZIP integrity test passed (no corrupt member); embedded VERSION.txt is exactly `5.1.1`. The archive contains the expected SHP/SHX/DBF/PRJ/CPG/README/VERSION components.
- Loaded all 4,596 features in EPSG:4326: 3,945 Polygon and 651 MultiPolygon; no null or empty geometries. Attribute IDs `adm1_code` and `ne_id` are both populated and unique.
- Geometry validity audit found 4,595 valid features and one invalid polygon: `BRA-1294`, Goiás, Brazil. Shapely reports a ring self-intersection near (-47.3024819, -16.0400542). Do not silently repair or import this geometry; it needs a documented source-level decision.
- Spatial-index candidate checks examined 15,334 feature pairs. No positive-area polygon overlaps were found among the 4,595 valid features; boundary/point contacts are not counted as area overlaps. This does not prove complete coverage/no gaps or validate the invalid Goiás feature.
- Compared Admin-1 `adm0_a3` against the game's current 177 unique Admin-0 `iso3` codes: 4,138 exact parent matches; 458 unmatched features across 74 parent codes. Unmatched groups include small island states/territories and other special/disputed areas. Do not guess mappings or silently discard them; maintain an explicit reviewed crosswalk/exclusion policy.
- Data gate status: archive byte/hash/ZIP/version checks passed; feature/schema and unique-ID checks passed; geometry validation is NOT clean because of the Goiás self-intersection; positive-area overlap check passed for valid features; parent crosswalk remains unresolved for 458 features/74 codes. Mobile reduction, size/memory/frame-time benchmark, and integration review are not done.
- No Admin-1 source archive or province geometry was added to the repository. No runtime code, project data, dependency, architecture, or gameplay scope changed. Import remains blocked pending Goiás handling and explicit unmatched-parent policy, then mobile reduction/benchmark and review.
- Next exact task: inspect the Goiás source record and choose a documented non-destructive treatment; separately prepare a full 74-code parent crosswalk proposal without guessing. Ask the user only if a design/scope decision is required.

## 2026-12-11 — Admin-1 exception diagnosis and handoff update
- Reopened the user-supplied archive in the current runtime and inspected the source record for `BRA-1294` (Goiás, Brazil; `iso_3166_2=BR-GO`, `adm0_a3=BRA`, `check_me=20`). It is a Polygon with 1,417 exterior coordinates and one reported self-intersection at approximately (-47.3024819, -16.0400542). Natural Earth README itself warns that some Brazil boundaries may have insufficient points on straight segments and may be problematic when reprojected; this is contextual evidence, not proof of the cause of this specific ring error.
- A diagnostic-only Shapely `make_valid` preview returns a valid Polygon with area differing only by floating-point noise (~2.5e-14 relative). This preview was NOT written back, exported, or accepted as a repair. Source geometry remains unchanged. Recommended next gate: preserve source geometry and document either an explicit reviewed exclusion for Goiás or a separately versioned derived repair only after visual comparison and topology tests; no silent repair.
- The 458 unmatched features remain distributed over 74 parent codes because the game's 177-country display dataset omits or groups various territories/special units. These are not 74 straightforward sovereign-country matches. Do not force mappings to nearest country. Next work should classify codes into (a) explicit territory/overseas parent with a documented parent mapping, (b) special/disputed/neutral unit requiring a design decision, and (c) unsupported/no matching game country requiring an explicit excluded status. Keep each original `adm0_a3`, `admin`, and feature count in the crosswalk; do not silently drop rows.
- Archive checks already completed: 14,909,524 bytes; SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; MD5 `63b322fddc41d4c6877eafe4e763c897`; ZIP test passed; embedded version 5.1.1; 4,596 features; unique/non-null `adm1_code` and `ne_id`; 4,595 valid geometries; one invalid Goiás geometry; no positive-area overlaps among valid features. Checksum matches independent published references but is not a publisher-signed checksum.
- Source README says the theme is beta, coverage excludes some small/disputed units and principalities, statistical codes are incomplete, and some Brazil/North Africa/Central Asia boundaries may be undersampled for reprojection. It identifies Natural Earth as public-domain data; retain attribution/source/version and the beta caveats in the project data provenance.
- No geometry was repaired, no crosswalk was fabricated, no source archive/province dataset was committed, and no game code/data/dependencies/architecture/gameplay scope changed.
- **Exact next task for a new session:** create a review-only CSV/table proposal for the 74 unmatched parent codes and counts using the verified source attributes plus the current 177 country codes; classify obvious parent relationships only where source evidence is explicit, label all ambiguous cases `REVIEW_REQUIRED`, and do not integrate the data. Then ask the user only for any necessary scope decision.


## 2026-12-11 — Goiás invalid-ring source diagnosis
- Reopened the user-supplied Natural Earth 5.1.1 ZIP and inspected the exact `BRA-1294` record directly (not just the earlier summary). Attributes identify `Goiás`, Brazil (`adm0_a3=BRA`, `iso_3166_2=BR-GO`, `ne_id=1159309897`); geometry is one Polygon with 1,417 exterior-ring coordinate entries.
- Shapely validity reason: `Ring Self-intersection[-47.3024818588507 -16.040054212432]`. The same exact coordinate occurs twice in the exterior ring at zero-based coordinate indices 263 and 348, confirming a repeated ring vertex at the reported self-intersection. This diagnostic explains the failure location but does not establish whether it is an intentional boundary retrace or a source topology defect.
- No repair, buffer operation, coordinate deletion, geometry replacement, or import was performed. Preserve the source record unchanged; next compare the two ring paths between indices 263 and 348 and assess whether the source polygon can be represented safely without altering its boundary. Any repair/exclusion requires an explicit, documented decision.
- Current data gate remains blocked: one invalid Goiás geometry; 458 unmatched features across 74 parent codes; mobile reduction/benchmark and integration review not started. No game code/data/dependencies/architecture/gameplay scope changed.
- Next exact task: build a review-only parent-code crosswalk proposal for all 74 unmatched codes using source attributes and the game's 177 country codes; classify only evidence-backed relationships and mark ambiguity `REVIEW_REQUIRED`. Do not import.


## 2026-12-11 — new-session repository verification and crosswalk handoff
- Re-read the live project protocol and required design/technical/source documents on default branch `main`; latest commit at session start was `aeab4a6be5012723a397d7b5c7c2341a73e15f9e` (`docs: record Goiás Admin-1 topology diagnosis`).
- Verified GitHub Actions push run `48829443552` for that commit: completed successfully. This is the existing Godot 4.4.1 headless/project-data validation only; it does not validate Admin-1 topology or Android runtime.
- Reconfirmed the saved Admin-1 audit and Goiás diagnosis. The project handoff already records the exact repeated ring coordinate at zero-based indices 263 and 348; no source geometry was repaired or imported.
- The original uploaded ZIP is not mounted/available in this session's active file workspace. Therefore this session did not recompute the 74-code feature counts or produce a CSV; do not invent or infer missing counts from summaries. The prior archive audit remains recorded, but a reproducible code-by-code table requires the source archive bytes or an exported attribute-only table.
- No game code, runtime data, dependency, architecture, or gameplay scope changed. No new feature was added.
- Exact next task: make the review-only 74-code crosswalk CSV from the original v5.1.1 archive's `adm0_a3`, `admin`, and feature counts against the current 177 country ISO3 set. Mark every uncertain parent `REVIEW_REQUIRED`; only classify a territory parent when the source fields/documentation explicitly support it. Do not import any geometry. To complete this task in a new environment, the archive must be attached/mounted there.


## 2026-12-11 — selected-country identity HUD
- Implemented a small map-foundation improvement in `scripts/main.gd`: each cached country shape now retains its existing `iso3` property; when a country is selected, the lower HUD displays its ISO3 code beneath the country name. Clearing the selection clears the code as well.
- This is presentation of existing source data only; no gameplay system, country data, province data, architecture, asset, or dependency was added.
- Commit: `7971b777222f6e9ab5d752b394441320c31714b9`.
- GitHub Actions run `48830179937` was queued at handoff time; result pending. No runtime/Android device test has been performed for this change.
- Current milestone remains Milestone 1 mobile map foundation. User-reported pan/touch and zoom-boundary checks remain the available device evidence; landscape visual layout and this new ISO3 HUD label still need phone confirmation.
- Admin-1 remains a separate blocked data gate: Goiás source ring issue and 74 unmatched parent codes; do not import province geometry or change its source.
- Next exact task: verify run `48830179937`; then continue Milestone 1 by checking map rendering/input edge cases and existing mobile layout without expanding scope.


## 2026-12-11 — selected-country continent detail
- Added the existing GeoJSON `continent` property to the cached country shape and display it beside the selected country's ISO3 code in the lower HUD. Selection clear resets continent metadata too.
- Commit: `9844636246068d0e9561a98bdae6c2410aeab005`.
- CI run `48830914266` was queued at documentation time; verify its conclusion. No Android test yet for this HUD detail.
- No new gameplay feature, country data, province data, dependency, asset, or architecture change. Admin-1 import remains blocked pending its separate validation.


## 2026-12-11 — country information panel layout
- Expanded the lower map HUD into a clearer country-information card: section label, country name, ISO3, and continent. Empty-state copy explains that selecting a country fills the card. This only presents existing GeoJSON fields; no population/economy/army or other unsupported values were invented.
- Increased the map tap/select area's lower boundary to avoid selecting through the taller panel.
- Commit: `64b848f2d44d7e50aa34a2e23c5808c9e660db01`.
- CI run `48831335517` queued at handoff time; verify its conclusion. Android visual/touch test still required for the new panel height and map hit area.
- No gameplay system, country/province data, dependency, asset, or architecture change. Admin-1 import remains blocked by the existing data-validation and crosswalk gates.


## 2026-12-11 — Android editor screenshot review
- User supplied a screenshot of the project running inside the Godot editor's embedded game/remote preview toolbar. The surrounding Scene/FileSystem docks and editor chrome are not part of the game viewport; the screenshot does not demonstrate a clipped standalone Android game window.
- Existing project settings remain landscape orientation (0), 1280x720 viewport and `stretch/aspect=expand`. Do not change aspect/orientation solely based on this editor-embedded screenshot.
- User can use the four-corners maximize/fullscreen control on the embedded game toolbar to expand the preview. A separate standalone Android export/runtime check is still needed to verify actual device fullscreen behavior.
- No code or project settings changed from this screenshot review.


## 2026-12-11 — country selection highlight identity fix
- Changed selected-country fill comparison from display-name equality to ISO3 equality when both selected and feature ISO3 are present; retains name fallback only when an ISO3 value is absent. This ensures every polygon/fragment belonging to a selected country is highlighted consistently when the source uses multiple features with the same ISO3.
- Commit: `63cf80e8f0dfecb25fc5808b6686d74840974c05`.
- CI run `48833717847` queued at handoff time; verify conclusion. Android visual test not performed in this session.
- No new gameplay feature, data, dependency, asset, or architecture change. Province data remains unimported.


## 2026-12-11 — zoom button hit-area alignment
- Fixed the zoom-in and zoom-out hit-test rectangles in `scripts/main.gd` to use the same 112px bottom-panel height used by the rendered HUD. Previously the input hit areas were calculated using 86px, so they did not align with the drawn buttons after the country panel grew.
- Commit: `9d0ab740e51a1e0e2b4a8dfaad689b304d3c860f`.
- CI run `48834242056` queued at handoff time; verify conclusion. Android runtime touch verification is not yet performed.
- No game design, gameplay system, map data, province data, dependency, asset, or architecture changes.


## 2026-12-11 — responsive HUD text bounds
- Updated the map header and country-information text draw calls to use available panel widths instead of unlimited text width. The map title and section title now use bounded alignment/width, and country name/detail lines are constrained to the information card's inner width to reduce overlap/clipping on narrower viewports.
- Commit: `d959fe1e54bab1e533f7abf39d765131df970346`.
- CI run `48834770249` was queued at handoff time; verify final result. No Godot executable/Android runtime test was performed in this environment; visual layout on device remains unverified.
- No gameplay, country data, province data, dependency, asset, or architecture change. Admin-1 remains unimported.


## 2026-12-11 — viewport culling for country polygons
- Added a screen-space bounding-rectangle check in `_draw()` before building/drawing each country's polygon points. Country shapes whose projected bounds do not intersect the viewport are skipped for that frame; visible shapes retain the existing polygon, hole and border drawing path.
- Commit: `8d8a7cdf93ec8f82bd261745eaf43af6bac7d319`.
- CI run `48854380818` queued at handoff time; verify final result. No Android FPS benchmark or visual device test performed; performance benefit is expected to be most noticeable while zoomed/panned into a region and must be measured on device.
- No game design, gameplay feature, source map data, province data, dependency, asset, or architecture changes.


## 2026-12-11 — Admin-1 unmatched parent review table
- Reopened the user's Library archive `ne_10m_admin_1_states_provinces.zip` (14,909,524 bytes). SHA-256 verified as `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; ZIP integrity test passed.
- Compared source `adm0_a3` values against the current game's 177 country ISO3 values. Reproduced exactly 74 unmatched parent codes covering 458 Admin-1 features.
- Added review-only CSV `data/review/admin1_unmatched_parent_crosswalk_review.csv` (74 rows). It preserves each unmatched `adm0_a3`, feature count, source `admin`, `geonunit`, `sov_a3`, and `gu_a3` values. All rows are `REVIEW_REQUIRED`; Natural Earth sovereign codes such as GB1/US1/FR1 are not game ISO3 codes, so no automatic mapping was asserted. No province data was imported.
- CSV commit: `6047885d3704f409cd7a112bd00fb8630ea4526b`. Verified committed file contains 74 data rows.
- Separately verified viewport-culling CI run `48854380818` completed successfully on code commit `8d8a7cdf93ec8f82bd261745eaf43af6bac7d319`. This is headless Godot 4.4.1 validation, not Android FPS/device profiling.
- No game runtime code, design, architecture, gameplay feature, dependency, or asset changed during this data-review task.
- Exact next task: inspect the Goiás (`BRA-1294`) ring's repeated/consecutive/near-duplicate coordinates and self-intersection location against the unchanged source geometry; document diagnosis only, do not repair or import.


## 2026-12-11 — UI/design roadmap clarified and user-confirmed
- User confirmed that development should follow the existing milestone plan and asked that the UI/design timing be written into GitHub for future chats.
- ROADMAP now explicitly defines the sequence: keep Milestone 0/1 focused on verified map/HUD foundation; begin the main mobile visual design system alongside the Milestone 2 playable strategic slice; build system-specific panels as Milestone 3 systems are implemented; complete responsive/accessibility/localization/performance polish in Milestone 4.
- This is sequencing clarification only. It adds no gameplay feature, does not change GAME_FEATURES.md, and does not authorize scope expansion or a major architecture change. Current country info card remains a basic prototype, not final UI.
- Current milestone remains Milestone 0/1. Latest live repository commit before this documentation update: f67592f9f8e97c2332ef762bef2d20a53961e31d; latest Actions run 48855347727 completed successfully (Godot 4.4.1 headless/project-data validation only).
- Latest source-data handoff remains: inspect the unchanged Goiás BRA-1294 exterior-ring path between repeated coordinate indices 263 and 348; diagnosis only, no repair/import. Province integration remains blocked by the existing review gates.
- No game code, runtime data, assets, dependencies, or project settings changed in this update.


## 2026-12-11 — Goiás BRA-1294 ring diagnosis
- Completed source-only inspection of the repeated coordinate path at ring indices 263 and 348.
- The 86-coordinate closed loop is exactly the full Distrito Federal (`BRA-599`) boundary (Hausdorff distance 0; identical perimeter 2.98084809720958 degrees). It is a DF enclave/cutout loop attached to the Goiás exterior ring at one point, explaining the self-intersection.
- A diagnostic Shapely `make_valid` preview is valid, preserves area to floating-point noise and has zero positive-area overlap with DF. Preview was not exported or adopted; source archive remains unchanged.
- Archive reverified: 14,909,524 bytes, SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`, ZIP integrity passed.
- No code/data import or runtime change. No CI run needed for source-only analysis.
- Next exact task: validate all neighboring Admin-1 boundaries around Goiás/DF, shared edges and positive-area overlaps, using a non-destructive report only.


## 2026-12-11 — Goiás / DF neighboring-boundary validation
- Diagnostic candidate: Goiás outer shell with the DF loop represented as a hole. Valid geometry, original area preserved to floating-point precision, zero positive-area overlap with DF.
- Exact source DF boundary is fully identical to Goiás's 86-coordinate loop. The five valid shared-boundary neighbors are Bahia BRA-624, Mato Grosso BRA-602, Mato Grosso do Sul BRA-600, Minas Gerais BRA-601, and Tocantins BRA-596. Candidate overlap area with every neighbor is zero; shared boundaries remain coincident.
- No geometry written, exported, imported, or committed. Original source archive unchanged. Visual renderer review still required.
- Next exact task: inspect whether the current map renderer correctly paints the DF enclave as a hole; if not, propose a minimal rendering-only fix. Do not integrate Admin-1 geometry.


## 2026-12-11 — Current map renderer / Brazil data review
- Inspected current `scripts/main.gd` (blob SHA `793862cab2aae2e98f511f7996ee58dfc060129d`). `_build_country_shapes()` reads GeoJSON Polygon/MultiPolygon, stores interior rings as `holes`, and `_draw()` paints hole interiors with `MAP_BACKGROUND`; `_select_country_at()` also excludes points inside holes. Thus the renderer has generic hole handling in place.
- Inspected current `data/world_countries.geojson` (blob SHA `5b29760a5b410b151814b41bacc0affaec3807c8`): source is Natural Earth 1:110m Admin-0 countries. Brazil is a single Polygon with only one coordinate ring and no interior ring; Distrito Federal / Goiás Admin-1 features are not present in this runtime dataset. Therefore the Goiás/DF enclave cannot currently be visually verified in the game map, and the current Admin-0 map does not display province/state boundaries at all.
- No renderer code change is justified by this check: generic hole fill/selection paths already exist, while the target feature is absent from the active dataset. Do not introduce Admin-1 geometry or change map scope without the existing validation/approval gate.
- Current verified state: map renderer supports holes in principle; active world map is country-level only; Admin-1 work remains research/review only. Device-specific full-screen/touch verification still requires an Android run and is not proven by source inspection or headless CI.
- Next exact task: continue validating the country-level map foundation and phone layout using current scene/project settings; separately prepare the approved Milestone 2 UI design-system specification (palette, typography, panels, touch targets) in docs before implementation. Do not claim the finished UI exists yet.


## 2026-12-12 — First in-game HUD visual pass
- Applied the initial UI design-system palette to the existing map renderer and HUD in `scripts/main.gd`: updated map/panel/text colors, added reusable rounded `StyleBoxFlat` panel/control styles, and applied them to the top status strip, country information panel, and zoom controls.
- Preserved the existing Node2D scene, GeoJSON country geometry, country selection, pan/pinch logic, and zoom input logic. No gameplay system, dependency, asset, or province data was added.
- GitHub code commit: `d5db6546e06eaffba56b0da4f810eefc4a22522b`. Source was fetched again after write; the style helper and rounded panel styles are present.
- Not yet verified: Godot parse/import after this change, visual result on Godot 4.8 Android, touch-target feel, and safe-area/full-screen behavior. Headless CI cannot replace phone testing.
- Next exact task: verify the new commit's Godot CI result. If successful, continue a focused layout pass only after checking viewport math and safe-area limitations; request a phone screenshot only at the next meaningful visual checkpoint.


## 2026-12-12 — Zoom control hitbox alignment
- Found a mismatch after the HUD styling pass: the visible zoom controls used a 58 px scaled size, zoom-in hit testing used 58 px, but zoom-out hit testing still used 52 px.
- Added one shared `_zoom_button_size()` helper and used it for drawing and both zoom hit-test rectangles. This removes the size mismatch without changing pan, pinch, country selection, or zoom behavior.
- Code commit: `2588866776bdfd792b7adabd555b3126d056139f`.
- Godot 4.4.1 headless CI for the code commit passed (run 48947508346, conclusion success). Actual Android touch accuracy remains unverified until a device run.


## 2026-12-12 — Shared responsive HUD layout geometry
- Added `_hud_layout(viewport)` as the single source for top/bottom panel dimensions, map interaction bounds, and zoom button rectangles.
- HUD drawing and touch hit-testing now read the same computed rectangles. This reduces the chance of controls appearing in one place while responding somewhere else when viewport dimensions change.
- Preserved the existing map renderer, country data, selection logic, pan/pinch gestures, and gameplay scope.
- Code commit: `c3db71c300250119d754d71b1320c0b4d1fcc50a`.
- Validation pending: check the Godot 4.4.1 CI run for this commit. No Android device test has been performed; safe-area insets are not yet explicitly queried from the OS.


## 2026-12-12 — Country information panel visual hierarchy
- Refined the existing country information panel only: added a restrained gold side accent, clearer section label / country-name / metadata hierarchy, and secondary text color for the metadata line.
- Kept the same existing data fields (country name, ISO3, continent); no new gameplay or country data was introduced. Panel dimensions, shared HUD geometry, map selection, pan/pinch, and zoom hit-testing remain unchanged.
- Code commit: `2d5c7a25169bcd3c3b5a9c2a14722e67f698a425`.
- Godot 4.4.1 headless CI passed for this code commit (run 48948062761, conclusion success). Actual Android typography/clipping and safe-area behavior still require an on-device landscape run.


## 2026-12-12 — Narrow landscape header adaptation
- Updated the existing HUD header to use a compact mode below a 900-scaled-pixel viewport width: the secondary "DÜNYA HARİTASI" label is hidden and the title receives the available width, preventing the two labels from colliding on narrower landscape screens.
- Shortened the empty country-panel hint and simplified the selected-country metadata labels to reduce unnecessary clipping risk. No new country fields or gameplay features were introduced.
- Code commit: `d97764507baee9f059f2c4482e2b400e4e6a813e`.
- Godot 4.4.1 CI run 48948271675 was still in progress at the time of this note. Actual Android layout and text fit remain unverified.


## 2026-12-12 — Android display safe-area-aware HUD layout
- Added _safe_area_insets(viewport) using Godot DisplayServer screen size and display safe-area rectangle, converting screen-pixel insets into viewport coordinates.
- Updated shared _hud_layout(viewport) to apply independent left, right, top, and bottom safe margins to the top strip, country panel, and zoom controls. The map interaction boundary now uses the updated top safe margin. Added the missing TEXT_SECONDARY color token used by the country metadata line.
- Existing map rendering, country data, selection, pan/pinch and zoom behavior were not redesigned.
- Code commit: f0e365e7abb6e2da93b8ec9b1609fd70457931f7.
- Godot 4.4.1 CI run 48948393838 was still in progress when this note was written. Android safe-area behavior remains unverified on a physical device; CI is not a device test.


## 2026-12-12 — Cache closed GeoJSON boundary rings
- During map drawing review, found that country exterior and interior ring outlines were being closed by duplicating the first vertex on every redraw.
- Now each exterior ring and hole outline is closed once while building country shapes during data load; `_draw()` transforms and draws the cached outlines instead of rebuilding the closed arrays each frame.
- Fill polygons, viewport culling, source GeoJSON coordinates, country selection and pan/pinch/zoom behavior remain unchanged. This is a narrow allocation/repeated-work reduction; no performance percentage is claimed.
- Code commit: `cfb1b3f675965bc10fd2786aa5c9c28de3c19e3a`.
- Verify Godot CI for this commit. Android frame-time and memory effects have not been profiled on device.


## 2026-12-12 — Spatially indexed country picking
- Added a 15-degree longitude/latitude grid index built once after country shapes load. Each shape index is registered in every grid cell touched by its geographic bounds.
- Country picking now converts the tap to world coordinates and checks only shapes indexed in that cell before running the existing bounds, point-in-polygon, and hole tests.
- Selection identity, GeoJSON geometry, rendering, pan/pinch/zoom and HUD behavior are unchanged. This reduces candidate scans for typical taps; no measured speedup is claimed.
- Code commit: `0897c8eba6df752d7028abad1570495a4d38ca03`.
- Validate with Godot CI and review antimeridian / grid-edge cases before calling it complete. Android tap latency is not device-profiled.


## 2026-12-12 — Spatial picking grid-edge hardening
- Clamped spatial grid registration to the supported longitude/latitude cell range (x 0–24, y 0–12). Inclusive maximum-bound registration intentionally keeps shapes available on both sides of exact cell boundaries.
- Added a full country-shape candidate fallback when the tapped cell has no indexed candidates, preserving selection behavior when the user pans outside the indexed world grid.
- Existing exact bounds, point-in-polygon, and hole tests remain the final selection checks. No geometry or country data was changed.
- Code commit: `385b9a96490680e174e999554ae77ef23ccb2599`.
- Godot CI run 48948726575 was queued when recorded; check final result. Antimeridian-specific geometry correctness and Android tap behavior still need dedicated verification.


## 2026-12-12 — Automated spatial-picking grid coverage check
- Extended `tools/validate_world_data.py` to mirror the runtime 15-degree grid registration and verify every exterior-ring vertex is present in the cell that a tap at that vertex would query, including exact cell-edge coordinates and clamped world-edge cells.
- This checks index candidate coverage for source vertices; it does not prove all polygon-interior taps, antimeridian topology, visual hit-testing, or Android touch behavior.
- Validator commit: `eec1d827ac29763b659b7575ef8387228d137023`.
- Godot CI run 48948827073 was queued at the time of handoff; await its result.


## 2026-12-12 — Spatial picking validation result
- Latest code change under review: `eec1d827ac29763b659b7575ef8387228d137023` (grid-cell coverage validator).
- Follow-up handoff commit: `5ff554a63fd2836c848700d5d5ce930c40fe46b6`.
- GitHub Actions run `48948852226` completed successfully. Verified steps: Godot 4.4.1 headless editor/project import, GDScript parse/import, landscape display settings, country-map schema validator including spatial-grid vertex coverage, and JSON data validation.
- This confirms the CI checks only. It does not verify all interior tap locations, antimeridian visual behavior, Android touch response, or frame time.
- Exact next task: perform a focused source/data audit of the map's longitude-wrap and country-picking edge cases, then add only a reproducible regression check for a demonstrated defect. Do not start province import or new gameplay systems.


## 2026-12-12 — Longitude-wrap source audit
- Audited the active 177-feature country GeoJSON at polygon/ring level against the 15-degree runtime picking grid.
- Fiji and Russia have widely separated multipart geometry, but their individual polygon parts do not contain a longitude jump greater than 180 degrees. The only such segment found is Antarctica polygon 7's intentional seam closure from longitude +180 to -180 at latitude -84.71338; the remaining ring follows the Antarctic coastline and returns to +180.
- No reproducible source-data defect was established, so no geometry or runtime code was changed. This audit does not prove the rendered seam or Antarctic point-picking is visually correct on device.
- Exact next task: finish Milestone 1's map foundation with deterministic tests for bounds/grid edge behavior (including the half-open edge semantics of rectangle containment), then move to the already approved Milestone 2 UI design-system specification and country overview panel. Keep province geometry out of runtime until its separate data gates pass.


## 2026-12-12 — Inclusive country-picking bounds regression
- Source review identified a concrete edge case: Godot Rect2.has_point() excludes the right and bottom edges, while country bounds are calculated from inclusive GeoJSON minimum/maximum vertices. A tap exactly on a maximum edge could therefore be rejected before point-in-polygon testing.
- Added _bounds_contains_inclusive() in scripts/main.gd and used it for the country bounds pre-check. The helper includes all four rectangle edges; the existing exact polygon and hole checks remain unchanged.
- Added tests/test_country_bounds.gd covering all four edges, interior points, points just outside each edge, and the engine's half-open Rect2.has_point() behavior. Added the test to GitHub Actions.
- Code commit: b93bb8fa1d775067648edeff33c957248f80f580; regression-test commit: f7b55de5b48af967097c36bc87008bd7c94ceb40; CI workflow commit: 781684617c3ed9b496aa7ad54aac2ce25f5abc04.
- Latest Actions runs for the code/test and workflow commits were still in progress at handoff; do not mark the test passed until their results are checked.
- Not tested: Godot 4.8 runtime, Android edge taps, map visual layout, frame time. No province geometry or gameplay feature was added.
- Exact next task: verify the two latest CI runs; if green, proceed to the approved Milestone 2 UI design-system specification, while preserving the separate Admin-1 validation gate.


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


## 2026-12-12 — Country information panel visual hierarchy
- Refined the existing drawn HUD in `scripts/main.gd`: compact title strip with a restrained accent marker; country information panel now has a clear section label, divider, larger selected-country name, and supporting ISO3/continent metadata.
- Added a width-aware country-name font-size reduction down to a readable floor to reduce clipping on narrow landscape viewports. Existing panel geometry, zoom hit regions, map rendering, and selection/pan/pinch input paths were not changed.
- Commit: `64d6f2d8f062c5303946187493e4c66e14073e57`.
- This is the first visual hierarchy pass only; no new gameplay data or mechanics were added. Turkish glyph coverage and actual clipping/readability still need Android device review.
- The prior Actions run `48953315868` was queued when last checked; the new HUD commit triggers another run. Do not mark CI green until the latest run completes.
- Next: verify CI for the latest commit, then review panel fit and interaction exclusion on narrow landscape layouts; continue the planned country panel polish without importing Admin-1 data.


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


## 2026-12-12 — CI queue investigation and workflow noise reduction
- Inspected Actions run `48957977087` and its job `validate`: both were still `queued`, not running or failed. The workflow is enabled and uses `ubuntu-latest`; the available run/job response does not expose a more specific runner-side cause, so this is reported as a GitHub Actions queue delay rather than a code failure.
- Identified avoidable queue amplification: each separate Markdown progress-document commit triggers the same Godot validation workflow even though those commits do not change project code.
- Updated `.github/workflows/godot-validation.yml` so push and pull-request events consisting only of Markdown/doc changes are ignored; manual `workflow_dispatch` remains available. Workflow commit: `bb278c87b8096fb6c4123c71c6b9e1a774cfb89c`.
- This is a CI efficiency adjustment, not evidence that tests pass. Existing queued runs are not cancelled by this change; the next non-documentation code push or a manual run will provide a meaningful validation attempt.
- No game code, features, map data, or UI behavior changed. Next: wait for/trigger one relevant code-validation run, inspect its actual job result, then resume the planned UI refactor.


## 2026-12-12 — Unselected country panel copy refinement
- Changed the default country-name line from `Haritadan bir ülke seç` to `Ülke seçilmedi`. The secondary hint remains `Seçmek için haritaya dokun`, avoiding two nearly identical instructions while keeping the next action explicit.
- Code commit: `4c54940b3e41eeed6f8762d36b4522c57a7c68a9`.
- This is a copy-only HUD adjustment. No map selection, camera, zoom, country data, or game rules changed. A code push has triggered a fresh GitHub Actions validation run; its result must be checked before calling the change validated.


## 2026-12-12 — Native country panel column allocation fix
- Added actual HBox stretch ratios to `scripts/country_info_panel.gd` so the wide panel's name/metadata columns use the same 66/34 allocation assumed by the responsive text-width calculation; narrow layouts retain a single expanding name column.
- Code commit: `12be6b16969f9bea9c8f13e919f29fea82727c5d`.
- This is a focused layout correction; map rendering and touch input were not changed. No Godot runtime or Android test has been run for this commit. Actions runs for the preceding native-panel commits remain queued.
- Next: obtain a meaningful CI run/result for the native panel, then inspect the panel at multiple landscape widths and verify map tap/drag/pinch behavior on device.


## 2026-12-12 — Native title and zoom HUD controls
- Added `scripts/mobile_hud_controls.gd` with native `PanelContainer`, `Label`, and `Button` controls for the top title strip and both zoom visuals. `scripts/main.gd` now creates this overlay and updates it from the existing responsive HUD layout; the former title/zoom drawing calls were removed.
- Zoom buttons intentionally use `MOUSE_FILTER_IGNORE`; tap handling remains in `Main._input` using the same `zoom_in_rect`/`zoom_out_rect` geometry. Map selection, pan, pinch, and zoom calculations were not changed.
- Commits: integration `99257b7a847c08d6496c92a46c72b5d84d016cd3`; native controls `4749a1013658457d6d43a4502f641ed41a0cf874`.
- Validation: GitHub Actions run `48967761309` is queued; previous related runs also remain queued. No Godot runtime, CI pass, or Android visual/touch test is confirmed.
- Next exact task: validate the complete native HUD scripts in Godot CI, then review visual spacing and touch interaction on Android. Keep Admin-1 validation gate unchanged.


## 2026-12-12 — user-reported input and touch fixes
- Reviewed each reported issue against live `project.godot` and `scripts/main.gd` before editing. Confirmed the touch-to-mouse emulation setting was absent; `InputEventScreenTouch`/`InputEventScreenDrag` and mouse branches were both active; the one-finger touch drag set `touch_moved` on every drag; `touch_start_positions` was stored but not used for the tap threshold; viewport resize was not connected to redraw; `_world_to_screen`, `_screen_to_world`, and `_draw` used a local `scale` name.
- Fixed by adding `[input_devices] pointing/emulate_mouse_from_touch=false`, replacing the misleading input comment, adding `TAP_MOVE_THRESHOLD := 12.0`, keeping per-event pan and redraw while setting `touch_moved` only beyond `12.0 * _ui_scale()`, connecting viewport `size_changed` to `queue_redraw`, and renaming the three local `_map_scale()` variables to `map_scale`.
- Set `window/handheld/orientation=4` (`SCREEN_SENSOR_LANDSCAPE`) so both landscape orientations are allowed while portrait remains locked. This is the documented sensor-landscape value; `6` would allow portrait too. Official Godot 4.4 reference: https://docs.godotengine.org/en/4.4/classes/class_displayserver.html.
- Updated CI config validation to require the touch-emulation setting and sensor-landscape value. Code/config commits: `a4fa315b3b48185152470cab5fee2db0cc30368f`, `f246203f7dc011da5e23faade8816e16fc9b6c13`; CI check commit: `c891ff1019f0db028d64c1089bdbfbd5ef5914cd`.
- Static repository inspection only; no Godot executable was available in this session. Actions runs were queued at last inspection; no parse/test pass or Android behavior is claimed.
- Explicitly not changed: polygon triangulation/render strategy and pinch zoom-center behavior. Recorded only as unverified follow-up observations, per user request.
- Phone verification still required: one zoom-button tap = one x1.2 step; 1:1 pan; slight-finger-jitter tap selects; pinch does not cause extra pan; capture exact Godot version and debugger errors/warnings, especially `draw_colored_polygon` triangulation failures.
- Next exact task: inspect the latest Actions result for these commits; if it passes, ask for one consolidated Android check using the list above. Do not resume UI expansion until these reported fixes are validated.


## 2026-12-12 — orientation setting correction
- Follow-up inspection found `project.godot` still contained `window/handheld/orientation=6` even though the prior session note and CI assertion said `4`. Corrected the actual project file to `window/handheld/orientation=4` (`SCREEN_SENSOR_LANDSCAPE`); verified the live file now contains `4` and still has `pointing/emulate_mouse_from_touch=false`. Commit: `5da5e8826951e662ab03c9a60f792b57178d3c54`.
- Rechecked `scripts/main.gd`: 12 px scaled tap threshold exists, viewport resize redraw connection exists, and no `var scale := _map_scale()` shadow remains.
- Latest Actions run `48968864064` for the correction is still `queued`; all five phone checks and debugger/version capture remain unverified. Do not resume feature/UI expansion until CI and the consolidated Android check are completed.


## 2026-12-12 — validation queue recheck
- Rechecked latest Actions run `48968864064`: its `validate` job is still `queued` with no start time or runner assigned. Multiple earlier runs are also queued. GitHub's public status page currently reports Actions operational; this does not identify the repository-specific queue cause. No test success is claimed.
- Re-inspected `_input()` and `UI_LAYOUT.map_interaction_rect()` against zoom-button rectangles: zoom controls sit inside the map interaction vertical band, so the `_is_map_area()` guard does not exclude the zoom tap positions in the current layout. No additional code change was justified.
- Current source checks remain present: touch-to-mouse emulation disabled, scaled 12 px tap threshold, viewport resize redraw, `map_scale` naming, sensor-landscape orientation `4`.
- Next: wait for/obtain a started CI run, then complete Android touch/debugger checks. Do not resume HUD feature work before validation.

## 2026-12-17 — Manual CI recovery and spatial-grid regression fix
- Fixed the three typed-array assignments in `tests/test_country_spatial_grid.gd` using `map.country_shapes.assign([...])`; the user's local Godot 4.4.1 reproduction confirmed this resolves the runtime assignment error and lets the test print its `OK:` line and exit.
- Scanned the other six current GDScript test files; no other `country_shapes` typed-property assignment pattern was found.
- Added `tools/run_godot_test.sh`: captures output, applies a 120-second timeout, requires exit status 0 and an `OK:` line, and fails if `SCRIPT ERROR` appears. All seven test steps have `timeout-minutes: 2`; overall validation job timeout is 20 minutes. Test assertions were not weakened.
- Manual Godot Validation run #432 (`49986703652`) on commit `511f4417ecf8711a9f63b57954b80375e862f982` completed `success`; all seven GDScript tests and the remaining validation steps passed under Godot 4.4.1.
- Both workflows remain `workflow_dispatch` only. Automatic triggers stay disabled.
- Not yet tested: current Android runtime/export, landscape HUD readability, debugger warnings, and on-device frame time/RAM.
- Exact next task: request one consolidated Android device check; after that, resume Admin-1 source/archive provenance and topology/parent-code validation. No province geometry import before all gates pass.

## 2026-12-17 — Android debug APK export setup
- Added `export_presets.cfg` with an Android debug APK preset, arm64-v8a only, package ID `org.grandstrategymobile.game`, and version 0.1.0. No release keystore or signing credentials are stored in the repository.
- Added `.github/workflows/android-apk.yml`, manual-only. It installs Java 17, Android SDK packages, Godot 4.4.1 and matching official export templates; creates an ephemeral debug keystore; exports and verifies the APK; then uploads a 7-day artifact.
- This workflow is configured but not yet executed. Do not claim an APK exists until a successful workflow run and artifact are confirmed.
- APK is a test build of the existing country-map prototype only; the full grand-strategy simulation remains unimplemented.
- Existing Godot Validation #432 remains the last confirmed green code-validation run. Existing workflows remain manual-only.
- Next: run the Android APK workflow manually; inspect failure logs if it fails. On success, install and check the APK on the user's Android device.


## 2026-12-17 — Android debug APK built and verified
- Run #12: https://github.com/merik0/grand-strategy-mobile/actions/runs/50135318464 — completed successfully on commit `88bde8558395999b42af717ddf3cae691f22cf62`.
- Android SDK/NDK/CMake, Godot 4.4.1/templates, project import, debug export, APK non-empty check, apksigner verification, and artifact upload all passed.
- Artifact `GrandStrategyMobile-debug-apk`, ID `17155005581`, 26,752,614 bytes (~25.5 MiB), SHA-256 `29a9e41701b30e62eb5223119bdb640c3373b5bc486d0ecf6541c2f10f0df43a`; expires 2026-12-24 19:14:16 UTC.
- Build/signature verified; physical Android installation, launch, touch/layout, gameplay and performance are not yet tested. This remains a debug APK, not a release package.
- Next exact task: install the artifact on the user's Android phone and perform one consolidated launch/map/touch check. After that, resume the Admin-1 data validation gate; do not import province geometry before provenance/topology/parent mapping review.


## 2026-12-18 — Blank Android map diagnosis and export fix
- User installed APK #12 and supplied a screenshot showing the HUD but no country polygons.
- Inspected `scripts/main.gd`, `data/world_countries.geojson`, `export_presets.cfg` and the Android workflow. The data file exists and parses as a FeatureCollection with 177 features, 29 MultiPolygon + 148 Polygon geometries, 288 valid outer rings.
- Found Android preset `include_filter=""`. Godot official export docs explain that non-resource files need the non-resource include filter. Since the map opens GeoJSON via `FileAccess`, missing exported data explains the blank map.
- Fixed `export_presets.cfg` to `include_filter="*.geojson"` (commit `44d163e0ac3ae8e35480b7256b1297af1da70dc2`). Added workflow validation that extracts `assets/main.pck` from the APK and checks for `res://data/world_countries.geojson` before signature verification (commit `05378c38aee253ab8ee435fb91f05c387f7f6cd`).
- Not yet tested: new APK export, PCK assertion, installation, and map rendering. Existing APK #12 predates this fix and will still show the old behavior.
- Next exact task: manually run Android debug APK workflow and inspect the new artifact; after successful build, install it and confirm the world map appears.


## 2026-12-18 — User-friendly development rule and source audit
- User explicitly stated they do not know software development and asked for this to become a standing rule. Added plain-language, no-jargon, phone-first collaboration and explicit tool approval requirements to MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md.
- Audited live tracked repository: 43 files; three Actions workflows; eight GDScript tests; Python world-data validator; no addons directory/plugin.cfg/external runtime package manifest found. Existing GitHub, Actions, Godot and Natural Earth tools/data documented; no installation or code changes made.
- Reviewed official Godot Android/export/Asset Library/license docs, GitHub Actions and Codespaces docs, Natural Earth terms, OpenStreetMap ODbL, and Android API levels. Findings and links recorded in RESEARCH_SOURCES.md and ASSET_SOURCES.md.
- Key cautions: Asset Library entries have varying licenses; OSM is ODbL and is not equivalent to Natural Earth's public domain data; Codespaces Free quota is limited and excess use can be billed if billing is enabled; Android 10 is API 29 and still requires real-device checks.
- No tool or dependency was added. This was documentation/research only; no runtime tests were run.


## 2026-12-18 — APK run #13 verification failure and CI check repair
- Run #13 (50230395776) reached Android export and APK signing, but failed after export because the PCK check assumed the archive was at `assets/main.pck`. The log confirms `include_filter: *.geojson` was active; the project icon warning was non-fatal.
- Replaced the brittle fixed-path check with Python ZIP inspection that locates `.pck` entries and checks for `world_countries.geojson`; this changes only the build verification, not game code. Commit 0843f4824a8b300eee369a7e3321725ccc62f9c2.
- Not yet verified: new APK run, successful archive inspection, artifact upload, and phone map rendering. Run #13 did not provide a downloadable artifact.


## 2026-12-18 — Android APK run #14 diagnosis and corrected verification
- Run #14 (50232332185, commit b29d4bb) completed with failure after Godot successfully exported and signed the APK. The failure was solely the CI assertion: it searched for a standalone `.pck` entry, but standard Godot Android exports place project files individually in the APK's `assets` directory.
- Confirmed against official Godot Android documentation: project files are exported to the generated APK's `assets` directory. The prior PCK-only assertion was therefore incorrect for this export mode.
- Replaced the PCK assumption with a ZIP inspection that looks for the exported `world_countries.geojson` asset inside the APK and verifies its content resembles a GeoJSON FeatureCollection. Workflow-only commit a5cfb8ce8943299f4598b44054f0d34757bfbd6f.
- No game source, scene, map logic, dependencies, or features changed. The missing project icon warning remains non-fatal.
- Next: manually run the Android debug APK workflow at the new commit; if successful, install that artifact and confirm map rendering on the phone. Run #14 produced no artifact.

## 2026-12-18 — Android APK #15 verified on user's phone
- Android workflow run #15 (`50299674482`) completed successfully on commit `0720097fd916f37833e4826e632ef8f1e59f2040`: Godot 4.4.1 setup, Android export, APK asset verification, and artifact upload all passed.
- APK artifact: `GrandStrategyMobile-debug-apk`, artifact ID `17227147513`, 26,800,182 bytes (~25.6 MiB), SHA-256 `0a1410cff60116b4fe994fd83b81d1c4b3cc0206af0e1670e2c9e93a58c57061`; expires 2026-12-25 12:57:01 UTC.
- APK verification found `world_countries.geojson` in the Android package and validated its GeoJSON FeatureCollection content.
- User installed and launched this new APK on their Android phone and explicitly confirmed: “açıldı hersey çalışıyor” (it opened; everything works). This verifies the blank-map packaging fix on the user's device. Do not ask them to repeat this check.
- This was a debug APK, not a release/Play Store build. No game features or gameplay source were changed in this packaging fix; automatic workflow triggers remain manual-only.
- Next: resume the approved roadmap at the next pending task. Preserve the Admin-1 source/geometry/parent-code validation gate; do not import unverified province geometry. Performance profiling (FPS/RAM) remains a separate unverified task.


## 2026-12-18 — Admin-1 unmatched crosswalk review-table integrity check
- Located the existing review-only file `data/review/admin1_unmatched_parent_crosswalk_review.csv`; no need to recreate it.
- Independently checked its CSV rows: 74 data rows, 74 unique `adm0_a3_unmatched` codes, feature_count sum 458, all feature counts positive integers, and every row remains `REVIEW_REQUIRED`.
- Largest feature groups in the current table: MLT 68, SYC 26, CPV 22, MDV 21, HKG 18, MUS 16, PLW 16, AIA 15. These are counts only, not parent-country decisions.
- Important limitation: `data/countries.json` is still an example placeholder, not the authoritative 177-country code list; therefore this session did not claim a fresh exact crosswalk against that file and did not assign any parent mappings.
- The current CSV contains source attributes `admin`, `geonunit`, `sov_a3`, and `gu_a3`; these support manual review but do not alone settle sovereignty, game-country representation, or territory policy.
- No source geometry was imported, no province data or game code changed, and no ambiguous row was promoted out of `REVIEW_REQUIRED`.
- Next gate: compare the 74 rows against the actual `properties.iso3` values in `data/world_countries.geojson` and the approved game-country identity list; only propose a mapping when the parent relationship is explicit and the game's country model represents it. Keep territories, dependencies, disputed/special units, and absent microstates separately flagged for user policy decisions.


## 2026-12-18 — Admin-1 crosswalk vs current map ISO3 codes
- Parsed the current tracked `data/world_countries.geojson`: 177 features and 177 unique `properties.iso3` values.
- Compared all 74 `adm0_a3_unmatched` values in `data/review/admin1_unmatched_parent_crosswalk_review.csv` against those 177 ISO3 values: **0 direct code matches**; all 74 are absent from the current map's ISO3 set. This confirms they cannot be attached by a simple exact-code join.
- Also checked the review CSV's `sov_a3` and `gu_a3` fields against the same ISO3 set: neither field produced a direct match. The source uses alternate Natural Earth codes (for example GB1, FR1, NL1, US1) and multiple special-unit codes; these must not be silently treated as ISO3.
- Therefore no parent-country assignments are justified by the current repository data alone. All 74 rows remain `REVIEW_REQUIRED`; feature counts and source fields remain unchanged. This is a validation result, not a failed import.
- Next evidence gate: obtain a versioned, authoritative Natural Earth Admin-0 code crosswalk (or the matching Admin-0 source attributes containing the relevant sovereign-code mapping), validate its provenance/version, then map only explicit sovereign relationships to the project's ISO3 values. Keep special/disputed/neutral units separate for policy review. No game code, runtime data, province geometry, or dependencies changed.


### 2026-12-18 — Natural Earth Admin-0 hierarchy source clarified
- Official Natural Earth **Admin-0 Details** page for version 5.1.1 distinguishes four different layers: Sovereign States (209), Countries, Map Units (298), and Map Sub-units (360). It explicitly explains that sovereign states do not distinguish metropolitan and semi-independent portions, while map units distinguish cases such as the four constituent countries of the UK. This is the correct conceptual source for interpreting Admin-1 `sov_a3` and `adm0_a3`; they must not be treated as interchangeable ISO3 identifiers.
- Official feature listing provides explicit sovereign-state → country → map-unit → map-subunit name relationships. Examples visible in the listing include Aruba → Netherlands, Anguilla → United Kingdom, Åland → Finland, American Samoa → United States of America, Hong Kong S.A.R. → China, and Macau S.A.R. → China. These are source-backed examples only, not a completed 74-row crosswalk.
- Natural Earth Admin-0 Countries page states that its 258 features distinguish metropolitan and independent/semi-independent portions and use standard ISO/FIPS codes; it also warns that default boundaries are de facto. The project's current 177-feature map is a simplified 1:110m countries layer, so a parent-country match does not by itself decide whether a territory should be separately playable or merged into a parent in game.
- A frozen community mirror of the 5.1.1 Admin-0/Admin-1 archives is available with checksum metadata, but it is not the publisher. Use it only as a reproducibility aid; verify archive checksums/version against Natural Earth before relying on it.
- Sources: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-details/ ; https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-countries/ ; https://github.com/yuiseki/ne-admin0-10m
- No repository data, gameplay code, geometry, or dependencies changed. All 74 rows remain `REVIEW_REQUIRED`.
- Next: use the official Admin-0 feature listing as the evidence source to prepare a review-only candidate parent-name table; join to current map ISO3 only when a unique exact country-name/code match exists. Keep special cases (dependencies, disputed units, overseas territories, base areas, neutral territories) flagged for explicit game-policy review.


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


## 2026-12-18 — Admin-1 source-TYPE decision matrix added
- Expanded `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` with a decision matrix grouped by the exact Natural Earth `TYPE` values in the candidate CSV: Country (9 codes / 36 features), Dependency (28 / 87), Disputed (2 / 2), Geo unit (3 / 18), Lease (2 / 2), Sovereign country (28 / 311), and Indeterminate (2 / 2).
- Added exact code lists for each TYPE and a consistency rule: any future parent attachment must have an explicit, version-controlled approval mapping; source sovereign association alone is not approval.
- This is still research/documentation only. No rows were approved, no game design policy was selected, no geometry/runtime data/scripts/dependencies changed.
- Next: obtain the project owner's policy decisions for the categories/codes, then create an approved mapping only from those explicit decisions. Keep all unresolved entries review-only; do not start geometry import yet.


## 2026-12-18 — 28-country future scope and geometry-size comparison
- User approved the future goal of adding the 28 sovereign-country entries absent from the current 177-country map; this is not approval to import data or change gameplay/code.
- Added `data/review/COUNTRY_ROSTER_EXPANSION_DECISION.md` with source provenance, decision boundary, geometry counts, and a mobile-safe recommendation.
- Pinned Natural Earth comparison: 1:110m has 0/28 target countries; 1:50m has 28/28 and 798 coordinate points; 1:10m has 28/28 and 5,024 points. Current game map has 4,729 points. The 1:50m subset is approximately +16.9% raw points vs current map; 1:10m is +106.2%. Not a device performance benchmark.
- Recommendation: preserve current 1:110m baseline and validate a separate 1:50m review-only subset first. No runtime geometry, code, dependencies, or gameplay changed.
- Next: prepare and validate that 28-feature review-only subset, outside runtime paths; afterward define an Android before/after FPS, memory, and load-time benchmark.


## 2026-12-18 — 1:50m 28-country candidate subset mechanically validated
- Added `data/review/country_roster_28_candidates_50m.geojson` from the pinned Natural Earth 1:50m source, kept outside runtime paths and marked review-only.
- Validation: 28 features / 28 unique target codes; no missing or duplicate codes; no overlap with the current 177 map ISO3 values; 73 rings all closed; 798 coordinates finite and within geographic bounds. Candidate file is 215,128 characters pretty-printed.
- This is not a complete topology validation: self-intersections, ring winding, and visual rendering have not yet been checked.
- Inspected `scripts/main.gd`: runtime currently loads only `data/world_countries.geojson`, builds cached shapes once, and screen-bounds-culls drawing. The candidate file is not loaded; no gameplay/runtime behavior changed.
- Next: perform deeper topology checks and assess island visibility at intended zoom levels. Do not import or modify runtime data without separate approval.


## 2026-12-18 — 28-country candidate ring/topology screening
- Checked all 73 rings in the 1:50m review-only candidate: no within-ring self-intersections detected; no holes; all rings closed and clockwise. Current map rings are predominantly clockwise (288 CW / 1 CCW), so no winding conversion is planned.
- Tiny-country extent risk noted for Vatican, Monaco, Nauru, San Marino, and Liechtenstein; these may be invisible or difficult to tap at far zoom. Any marker/inset/zoom policy requires later design approval.
- Cross-feature overlap, Godot rendering/tap behavior, and Android performance remain unverified. Candidate remains outside runtime paths.
- Next: assess visual legibility and selection behavior at representative zoom levels without importing the data.


## 2026-12-18 — Small-country visibility and source-schema audit
- Renderer/selection inspection: zoom clamp 0.65–4.0; drawing uses polygon bounds; tap selection uses world-space point-in-polygon with no minimum hit area.
- At 846×411, approximate max-zoom microstate bounds remain subpixel: Vatican 0.10×0.07 px, Tuvalu 0.18×0.58 px, Monaco 0.51×0.33 px, Nauru 0.43×0.52 px, San Marino 0.99×0.80 px, Liechtenstein 1.10×1.79 px. Geometry estimates only, not device screenshots.
- Direct source integration is not schema-compatible: game loader expects `name`, `iso3`, `continent`; candidate has `ADMIN`, `ADM0_A3`, `CONTINENT`. A deliberate normalization step is needed.
- Recommendation: do not distort polygons; propose zoom-aware inset/marker or searchable country list for tiny-country selection. No UI or runtime changes made.
- Next: prepare a normalization and selection design proposal with test cases, still review-only.


## 2026-12-18 — Country normalization and small-country access proposal
- Added `data/review/COUNTRY_ROSTER_NORMALIZATION_AND_SELECTION_PROPOSAL.md` with schema mapping, validation gates, selection approach, Android benchmark plan, and explicit no-implementation boundary.
- Confirmed candidate source label points: 25/28 inside their own geometry; VAT, STP, VCT outside. Source label points are not automatically safe hit markers.
- Proposed preserving true polygons and using searchable country access plus optional separated zoom-aware markers/insets, with disambiguation for nearby states. Not implemented.
- Next: cross-feature overlap and antimeridian review. No runtime code, map data, UI, or gameplay changed.


## 2026-12-18 — Neighbor-border compatibility warning
- Point-in-polygon check found four microstate label locations inside current 1:110m neighbor polygons: VAT and SMR in Italy, AND in France, LIE in both Austria and Switzerland.
- This is not a full overlap calculation, but warns that mixing 1:50m microstates with 1:110m neighbors may create visual/selection conflicts. Existing selection checks shapes in dataset order, so an old neighbor may win first.
- Next: polygon-level border/overlap analysis for these four microstates and neighbors. No runtime changes.


## 2026-12-18 — Same-scale neighbor alternative prepared
- Confirmed mixed-scale interior overlap via 40×40 sampling: VAT inside current ITA 100%; SMR inside ITA 100%; AND inside FRA 59.4%; LIE inside CHE 100% and AUT 45.5%.
- Added review-only 1:50m neighbor geometry for ITA/FRA/AUT/CHE at `data/review/country_roster_4_neighbors_50m_candidates.geojson` (1,890 points). Against same-scale 1:50m neighbor polygons, no sampled interior points from the four microstates fell inside those neighbors.
- Estimated coordinated update: current 4,729 points → 7,308 points after replacing four neighbor geometries and adding 28 new countries (+54.5%). This is not a runtime benchmark.
- Recommendation: do not append only the 28; evaluate coordinated same-scale borders and benchmark on Android before any import. No runtime code/data changed.


## 2026-12-18 — Full 205-country 1:50m map feasibility
- Added `data/review/COUNTRY_ROSTER_205_FULL_50M_FEASIBILITY.md`.
- All 205 target/current ISO3 IDs exist in pinned Natural Earth 1:50m source. Selected subset structural validation: 205 features, 1,535 polygons, 1,547 rings, 98,705 positions; no missing/duplicate IDs, malformed rings, or invalid coordinates.
- Raw 1:50m map would be 20.87× current coordinate count (98,705 vs 4,729) and estimated compact normalized JSON 17.6× current file size. Too large to adopt without simplification and Android profiling.
- Updating only four microstate neighbors does not solve all mixed-scale overlaps; other old-scale countries remain affected.
- Next: define whole-world topology-preserving simplification acceptance criteria and inspect Mapshaper offline workflow. No runtime changes.


## 2026-12-18 — 32-feature coordinated 1:50m package validated (review-only)
- Revalidated the 28 new-country candidate and 4 same-scale neighbor replacement candidate files against the current 177-feature runtime roster.
- The 28 new-country features have 28 unique codes and names, with no collision against current runtime ISO3 values. The four replacement features are exactly CHE/ITA/FRA/AUT, all already present in the current map.
- Across all 32 features: Polygon/MultiPolygon only; 95 rings, all closed; all coordinate positions finite and within longitude/latitude bounds; no empty geometries or missing names/codes. Coordinate total: 2,688 (798 new-country + 1,890 neighbor replacement).
- Exact shared edge segments found for targeted pairs: VAT–ITA 5, SMR–ITA 6, AND–FRA 8, LIE–AUT 9, LIE–CHE 5. This supports compatibility for these specific shared borders but is not full GIS topology certification.
- Created normalized review-only package: data/review/country_roster_32_candidates_50m_review_only.geojson. It contains 32 features with name/iso3/continent, candidate role, source scale, and REVIEW_ONLY_NOT_RUNTIME_DATA status.
- Runtime map, scripts, UI, gameplay, dependencies, and workflows remain unchanged. No Android performance benchmark has been run. Estimated coordinated map geometry is 7,308 points (+54.5% versus 4,729), not an FPS/RAM measurement.
- Next: prepare a repeatable Android baseline-versus-candidate profiling checklist and inspect the existing manual build workflow. Do not import or switch runtime geometry without separate explicit approval.


## 2026-12-18 — Whole-map simplification QA gates
- Added `data/review/COUNTRY_ROSTER_SIMPLIFICATION_ACCEPTANCE_CHECKLIST.md` with identity/schema, microstate/island, topology, runtime, and Android performance acceptance gates.
- Mapshaper docs review: exact-coordinate shared-topology detection; `-clean` may alter gaps/overlaps; simplification may cause intersections; `keep-shapes` may retain only the largest multipart part. All parts require independent checks.
- No simplification run, installation, dependency, runtime data, code, UI, gameplay, or CI change. Next: wait for explicit approval before any source-derived geometry processing.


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

## 2026-12-18 — Performance overlay test isolation fix
- GitHub Actions Godot validation run #433 failed at the new overlay test; prior steps 1–11 passed.
- Root cause in test setup: it inspected the overlay immediately after adding the main game node during SceneTree._initialize, before relying on the node's ready lifecycle. It also launched the full map loader/renderer unnecessarily.
- Changed only tests/test_performance_overlay.gd (commit 7be5cd0de14b429e2448b2c6bd29afc7306b1b5e) to defer the test body and invoke the overlay factory on an unattached main node. This prevents the test from loading/rendering country geometry.
- The three invalid-polygon renderer messages appeared during the old test because it instantiated the map scene; whether any independent map geometry issue exists remains unverified.
- No gameplay code, map data, workflow triggers, or dependencies changed. Revised test not yet run.
- Next: one manual Godot validation run; if it passes, proceed to debug APK build. If polygon errors remain in a map-rendering test, investigate separately.

## 2026-12-18 — Run #434 overlay test assertion correction
- Run #434 completed with failure at step 12 only; project import and steps 1–11 passed. The test attempted to find the label by node path even though it can directly inspect the owning script's `performance_overlay` reference.
- Changed only `tests/test_performance_overlay.gd` in commit `9a28d7a43cacbaea80b4aa52f190cff47c0384e8` to assert the direct label reference and its text. The test does not instantiate the map scene.
- No gameplay/runtime code, map data, workflow triggers, or dependencies changed. Not yet CI-verified.
- Next: manual Godot validation once; APK workflow only after validation passes.

## 2026-12-18 — Wide-map FPS optimization: batch border segments
- User-device evidence: zoom 4.00 measured 60 FPS; zoom 1.13 measured 43 FPS. Godot memory stayed about 27.1 MB and object count about 1,350. Treat as an initial observation, not controlled profiling.
- Source inspection: 177 country features expand to 288 drawable polygon parts and 4,717 outer-ring vertices. The previous `_draw()` issued a separate `draw_polyline` call for every outer/hole outline.
- Changed `scripts/main.gd` to aggregate all outline line segments and draw them in one `draw_multiline` call. Fills, selection, map data, and architecture are unchanged. Godot 4.4 docs confirm `draw_multiline` is intended for many disconnected lines and is faster than individual line calls.
- Added `tests/test_map_outline_batching.gd` plus a manual-only workflow step. Commits: `1185714008d8b554ade5cf69fec9339f643a5368`, `573e6eedccb1397469c2d3cafc65d85f6544b311`, `44f0cc55cc015242cc356a425980816798676bb2`.
- Validation and device performance comparison are pending. Next: manually run Godot validation; if green, build a new debug APK and compare FPS at zoom 4.00 and 1.13 using the same phone and view.

## 2026-12-18 — Pan-time redraw cost investigation
- User confirmed the latest APK improved wide-zoom idle FPS; the remaining visible slowdown occurs while dragging/panning the map. Latest screenshots show 55 FPS at zoom 4.00 and 36 FPS at zoom 0.65, but the user clarifies that the noticeable drop is during map movement; treat screenshots as indicative, not controlled benchmarks.
- Inspected `scripts/main.gd`: every redraw recomputed `_map_scale()` and `get_viewport_rect()` indirectly inside `_world_to_screen()` for every polygon vertex, hole vertex, outline vertex, and bounds corner. During panning, `camera_offset` changes and `queue_redraw()` triggers this path repeatedly.
- Committed a low-risk optimization: calculate `map_scale` and `map_center` once per `_draw()` and use `_world_to_screen_cached()` for all map vertices/bounds in that draw. No geometry, country data, selection logic, pan input, or visual styling changed.
- Commit: `10e7ad1a8ad1f71a0c7c91323cd1fd396f05e55d`.
- Pending: Godot validation and new APK; do not claim a measured FPS improvement until user compares pan movement on device. Next action: run manual Godot validation; if green, build debug APK and ask only for one short pan test.

## 2026-12-18 — APK #18 pan-performance result
- Validation #437 (`50336444128`) and Android debug APK #18 (`50336608590`) succeeded at commit `fd9bfac35b083515cd9a411ba6135654192472c3`.
- User tested APK #18: screenshot readings include 60 FPS at zoom 4.00 and 26 FPS at zoom 0.85 while moving the full-world map. User confirms the main remaining slowdown is during map movement, not simply zooming out.
- The prior per-redraw transform reuse optimization was not sufficient. Current `_draw()` still constructs transformed point arrays for every visible ring/hole/outline and rebuilds border segments every redraw.
- Next task: introduce draw-geometry caching keyed by zoom/viewport and translate cached geometry during pan. Preserve render order, hole cutouts, selection, borders, culling, input, and HUD. Validate Godot compatibility and tests before APK. No cache code has been written yet; no measured improvement may be claimed.

## 2026-12-18 — First map-local geometry cache implementation (validation pending)
- Continued from APK #18 pan test. Confirmed latest successful baseline remains validation #437 and Android APK #18 at commit `fd9bfac35b083515cd9a411ba6135654192472c3`; no newer workflow run exists yet.
- Implemented a conservative cache in `scripts/main.gd` (commit `99eafedc9efca3aae8301fdb1e05029381bd44fb`): project outer rings, holes, outer/hole outlines, projected bounds, and per-shape border segments into map-local screen coordinates only when map scale or viewport size changes. During pan, use `draw_set_transform(map_center, 0, Vector2.ONE)` to translate cached geometry; restore identity transform before drawing HUD. Selection fill remains dynamic; visible-shape culling and draw order remain in place.
- Added `tests/test_map_geometry_cache.gd` (commit `21a7e0e552873b83bc5ed32df1a61da026e5c4cb`) covering projected rings, positive projected bounds, hole projection, cached border segment count, pan independence, and scale rebuild.
- Added the test to `.github/workflows/godot-validation.yml` (commit `67c99be4d456ad35127babce8dd13946689a749c`). Workflow remains manual-only. No Godot runtime is available in this chat and GitHub tools expose no workflow-dispatch action, so the new code/test have NOT been executed yet. Do not build APK or claim FPS improvement until validation succeeds.
- Next: user manually starts `Godot project validation` once. Inspect its result and fix any parse/runtime/test failure. Only after green validation should Android debug APK be built; then request one comparable pan test. Do not repeat the earlier per-draw transform-hoisting optimization.


## 2026-12-18 — Map geometry cache validation passed
- Validation run #439 (50338659752) succeeded on commit 8e08628f5eb76902eaf3594903f45f855e57e938.
- Run #438's only failure was a wrong test fixture expectation: cached outline points should total 14, not 12. Updated the assertion in the test; no runtime renderer change was needed for this correction.
- All 16 validation/test steps passed, including project import/scripts, map geometry cache, batched outlines, touch/landscape settings, country data schema, and JSON validation.
- This is CI validation only; it does not establish FPS improvement on Android. Next: manually run the Android debug APK workflow on current main, inspect artifact, then compare far-zoom pan FPS on the user's phone against APK #18 (~26 FPS observed at zoom 0.85 while moving). No performance claim until measured.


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


## 2026-12-19 — APK #20 device verification and next milestone handoff
- Latest Android debug build is APK #20, workflow run #20 / ID `50469207026`, successful export on commit `20361dc4322d27c3f730b708f9475f41b13ff82b`. Artifact `GrandStrategyMobile-debug-apk`, ID `17302167840`, 26,905,422 bytes; expires 2026-12-26 09:12:47 UTC.
- User supplied a landscape screenshot at zoom 0.86: 177 countries, 53 FPS while static, Godot static memory 34.0 MB, 1,353 objects. This is one instantaneous static sample, not a pan benchmark.
- User supplied two screen recordings. Map remained visible; country selection/highlighting (including Niger and Brazil) worked; pan/zoom interaction continued without an obvious full app freeze. User explicitly reports the game feels better and no longer freezes.
- Interaction FPS still fluctuates and reached roughly 20 FPS in sampled far-zoom movement; other samples were higher. No controlled average or proof of a stable 2x pan FPS gain. Do not make further renderer changes blindly; preserve APK #20 as the current device-tested build.
- The country identity panel is implemented and visibly shows selected country name, ISO3 and continent. It is not yet a full strategic overview with gameplay stats.
- Android evidence now confirms landscape presentation and basic map display/selection/pan/zoom interaction. Exact isolated checks for zoom-button taps, pinch-release edge cases, full-session stability, and controlled performance averages remain incomplete.
- No province geometry has been imported. The 74 unmatched Admin-1 parent-code rows remain review-only; candidate mappings are not approved. The 28-country future roster goal is approved as a direction, but geometry integration still requires its separate validation/approval gate.
- Next safe task: reconcile Milestone 1 device evidence in the roadmap and continue the existing Admin-1 review/validation gate without importing data or changing gameplay. The next playable-slice dependency remains province/ownership data; do not invent a scenario date, country stats, ownership, or policy for ambiguous territories.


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


## 2026-12-19 — Independent GIS validator evaluated; full dataset run blocked
- Continued from the pinned Natural Earth 1:50m 205-country structural/shared-edge screen. No previous geometry or country roster research was repeated.
- Evaluated Shapely 2.1.2 / GEOS 3.13.1 as an offline independent validator. The available environment supports per-geometry validity checks and coverage checks; a synthetic two-polygon API smoke test passed.
- Shapely is BSD-3-Clause and GEOS is LGPL-2.1. The intended use is review-only validation, not a Godot/Android dependency. Mapshaper remains the separate MPL-2.0 offline simplification candidate; its automatic repair command is not safe to apply blindly to political borders.
- Blocker: although the GitHub connector fetched the exact pinned Natural Earth source (3,048,728 characters), this session's local analysis container has no outbound network and cannot mount connector-fetched bytes. The 205-feature source therefore could not be passed to Shapely. No target-dataset topology test was run; no claim of full topology validation is made.
- No game code, runtime geometry, candidate geometry, dependency, workflow, or gameplay changed. APK #20 remains the known-good user-tested baseline; Actions workflows remain untouched/manual-only.
- Next exact task: obtain an approved execution path for Shapely against the pinned 205-feature source. A dedicated/manual-only QA job would add a CI-only Python/Shapely dependency and use Actions minutes, so ask the user before creating it. After the dataset checks pass, and only then, prepare simplification candidates under the existing review-only acceptance checklist.


## 2026-12-22 — Three approved technical fixes implemented and verified
- Fixed the three reported technical problems. All three were real and reproduced before the fix.
- Problem 1 — three countries drawn without a fill. Running the main scene printed three `Invalid polygon data, triangulation failed` errors. Root cause is data, not renderer code: in `data/world_countries.geojson` the reduced rings for SAH (Western Sahara) and TKM (Turkmenistan) self-intersect, and Antarctica's main ring (ATA polygon index 7) had its South-Pole seam moved north during reduction, so the ring crosses itself in the equirectangular plane. The pinned Natural Earth 1:110m source (commit `ca96624a56bd078437bca8184e78163e5039ad19`) holds the same countries at the same scale with valid rings. New tool `tools/restore_country_geometry.py` copies only those three polygons, verifies source simplicity, bounding-box containment and the polar-seam rule, refuses to overwrite a healthy ring, and aborts if any other feature would change. Result: 4,729 -> 5,152 coordinate positions, 177 features and all ISO3/name/continent values unchanged, file 128,258 -> 138,159 characters.
- Problem 2 — review-only data inside the APK. `export_presets.cfg` had `include_filter="*.geojson"`, so the three `data/review/` candidate files (641,387 bytes raw) were packaged into the app. Added `exclude_filter="data/review/*"`. Verified by a local PCK export and by downloading the real APK from Actions: only `assets/data/world_countries.geojson` remains; APK size 27,165,311 -> 27,065,177 bytes. Review files stay in git for review work.
- Problem 3 — release builds disabled frame processing. `_create_performance_overlay()` called `set_process(false)` when `OS.is_debug_build()` was false, so an exported APK would never run `_process`. Since time progression and country AI will run there, this was a trap waiting to break the game. Diagnostics now follow an explicit `diagnostics_enabled` flag; frame processing is never disabled.
- Tests: new `tests/test_world_geometry_validity.gd` asserts every map ring triangulates, rejects non-polar antimeridian jumps, and names SAH/TKM/ATA as regressions. `tests/test_performance_overlay.gd` rewritten to prove diagnostics can be disabled without disabling `_process` and that a missing overlay is a safe no-op. `tools/validate_world_data.py` now rejects self-intersecting rings and non-polar antimeridian crossings, and it fails on the previous data file (verified by running it against the old file).
- Evidence: 11/11 SceneTree tests pass headless on Godot 4.4.1 locally; main scene 90-frame headless run prints no errors; `tools/validate_world_data.py` passes (177 countries, 288 polygons, 289 rings, 5,152 positions, ring topology OK); GitHub Actions Godot validation run #441 succeeded (all steps, including the two new ones); Android debug APK run #21 succeeded and the artifact contains no `data/review` entries.
- Branch `fix/phase1-map-render-packaging`; `main` untouched. APK #20 remains the last user-tested build; the new APK has not been installed on the phone yet.

## 2026-12-22 — Open GIS validation blocker closed
- The 2026-12-19 entry recorded that shapely could not be run against the pinned dataset because the analysis container had no outbound network. This session had network access, so the blocked check was completed instead of repeated.
- Pinned 1:50m Admin-0 205-country subset (177 runtime ISO3 + 28 review candidates): 205 requested, 205 selected, 205 unique IDs, none missing; 0 OGC-invalid geometries; `shapely.coverage_is_valid` **True** (edge-matched, non-overlapping coverage).
- Pinned 1:10m Admin-1 restricted to the 177-country roster: 4,138 province features, 1,280,400 coordinate positions; `coverage_is_valid` **True**; exactly **1** OGC-invalid geometry — Brazil / Goiás, ring self-intersection at `-47.302482, -16.040054`, which is the defect already recorded in `data/review/`. The 74 unmatched parent codes remain out of scope and unapproved.
- Simplification measurement (offline, shapely 2.2.0 / GEOS 3.13, not a game dependency): independent per-polygon simplification of 122 test provinces at 0.02° creates 0.194 deg² of overlap between neighbours, while `coverage_simplify` at the same tolerance creates none. Whole roster with `coverage_simplify`: 0.02° -> 410,776 points, 0.05° -> 190,872 points (14.9% of raw), 0.1° -> 107,341 points.
- Province/country outline mismatch measured: 1:10m province unions differ from the 1:110m country outlines by 5.5% (TUR), 7.2% (NLD), 7.6% (CHE), 9.2% (BEL) of country area. This is why the province plan derives the visible country area from the province union above the province zoom threshold.
- No runtime data, code, or dependency changed by this validation work.

## 2026-12-22 — Province system plan and microstate marker research delivered
- `docs/PROVINCE_SYSTEM_IMPLEMENTATION_PLAN.md`: data pipeline with validation gates, ID crosswalk per `COUNTRY_PROVINCE_SCHEMA.md`, additive runtime architecture (province data loader, province layer with baked meshes and zoom gate, province selection, province panel), game-state and save/load design with schema versioning, read-only AI contract, performance targets, risk table, nine milestones with effort estimates, and four questions that need user approval. Proposed first slice: TUR + NLD + CHE (122 provinces, 6,879 points at 0.02°).
- `docs/MICROSTATE_MARKER_SOLUTION.md`: measured the 16 roster countries without polygons (Tuvalu 10 km² up to Samoa 2,709 km²; about 2 px wide at maximum zoom), verified all 16 are present in the pinned 1:50m tiny-countries file, established that the geometry point (not `LABEL_X`/`LABEL_Y`) is the correct anchor because 16/16 geometry points fall inside their own review polygon while São Tomé's label point does not, and designed a screen-space marker layer with marker-first hit-testing, 24 dp minimum tap radius, deconfliction, and six validation gates.
- Both documents are proposals. No province or marker code was written; nothing was integrated.


## 2026-12-22 — Province system prototype implemented (P1–P7)
- The user approved the province plan with these final decisions: prototype countries TUR/NLD/CHE; the province union replaces the coarse country fill at province zoom; `coverage_simplify`; Turkish province names; microstate markers kept as a separate task.
- Branch `feat/province-prototype`, created from the verified Phase 1 branch; `main` untouched; PR #1 remains open and unmerged.
- P1 data: `tools/import_provinces.py` reads the pinned 1:10m Admin-1 file (checksum verified on every run), restricts it to the 177-country runtime roster, sorts by `adm1_code`, repairs invalid geometry only through an audited path (area drift < 0.1%), simplifies with `shapely.ops.coverage_simplify` at 0.02°, and refuses to write anything if a post-simplification gate fails. Output is deterministic (`--check-determinism` compares two full runs).
- P2 validation: `tools/validate_provinces.py` passes 3,589 checks on the committed data (identifiers and sequencing, ring closure on the raw file, OGC validity, per-country coverage with no overlaps or gaps, cross-country overlap, adjacency symmetry and shared-edge backing, provenance). A deliberately broken ring was caught (`ring is not closed`, exit code 1).
- P3 loading: `scripts/province_data.gd` loads the index once (1.1 ms) and one country's geometry on demand (Turkey 21.6 ms including triangulation bake, Netherlands 3.4 ms, Switzerland 5.2 ms). Loaded countries can be unloaded individually.
- P4 rendering: `scripts/province_layer.gd` triangulates each province once into an `ArrayMesh` (4,794 triangles for Turkey) and draws it with a per-frame transform; borders are classified once into internal (shared edge) and outer (single edge) buffers; provinces and countries are culled by projected bounds; nothing is triangulated per frame. Country fill and outline are skipped for prepared province countries above the zoom threshold, so the two disagreeing coastlines never show together.
- P5 selection and panel: taps resolve province-first above zoom 2.0, with the existing grid + bounding box + point-in-polygon approach and hole support. The panel switches to `İL BİLGİSİ` and shows the Turkish province name, parent country, owner and `iso_3166_2` code; `ÜLKE` returns to country mode; below the threshold country selection is unchanged.
- P6 ownership: `scripts/game_state.gd` keeps `province id -> country id` separate from geometry, rejects unknown province or owner ids, and exposes the approved API (`get_province_owner`, `set_province_owner`, `get_provinces_of_country`). A debug-only `SAHİP` button cycles the owner to prove ownership is state.
- P7 save/load: `user://saves/slot1.json`, schema version 1, atomic rename over the previous slot, unknown ids reported, missing provinces restored to their parent country, future schema versions refused. Round-trip and tampered-save cases are covered by `tests/test_game_state.gd`.
- Tests: 15 SceneTree tests pass headless on Godot 4.4.1 (new: `test_province_data`, `test_province_layer`, `test_province_selection`, `test_game_state`). The province layer test picks all 122 provinces at interior points and runs the real draw path on a canvas node.
- Packaging: `export_presets.cfg` include filter is now `*.geojson,*.json`, so `data/provinces/index.json` cannot be left out of an APK.
- Not verified yet: nothing has run on the phone. P8 (Android FPS/memory/touch at province zoom) and P9 (scaling to all 177 countries) are blocked until the user tests the prototype APK.

## 2026-12-22 — Province prototype CI and APK verified
- Godot validation run #443 succeeded on `feat/province-prototype`, including the four new province/game-state test steps and the province data assertion. GDScript advisory lint run #23 succeeded.
- Android debug APK run #22 succeeded. The artifact was downloaded and inspected: it contains `assets/data/provinces/index.json` (58,897 B), `TUR.geojson` (110,483 B), `NLD.geojson` (15,843 B), `CHE.geojson` (24,083 B) and `assets/data/world_countries.geojson`, and still contains **no** `data/review` entry. APK size 27,169,210 B.
- The packaging check was necessary: the export preset previously included only `*.geojson`, so the province index (`.json`) would have been missing from the APK even though every test passed on desktop.
- APK #22 is ready for the user's phone test (P8). It has not been installed yet, so APK #20 remains the last user-tested build.

## 2026-12-22 — Province zoom depth 8.0x, camera bounds, finer borders
- User decision: raise the maximum zoom only in province view; keep the world map's current limit.
- `scripts/main.gd`: named zoom limits (`MIN_ZOOM` 0.65, `MAX_ZOOM` 4.0, `PROVINCE_MAX_ZOOM` 8.0) and `_zoom_ceiling(requested)`. Below the province threshold the ceiling is 4.0 (unchanged); at or above it, and only with province data loaded, it is 8.0. A build where province data fails to load still stops at 4.0.
- Camera bounds: `_camera_limit` / `_clamp_camera_offset` / `_clamp_camera_to_world` / `_pan_by`. The world may not be panned off screen on an axis where it is larger than the viewport; where it fits, panning stays free exactly as in APK #20. The clamp re-runs after zoom-out and at the start of `_draw`, so a rotation cannot strand the camera.
- Geometry: re-imported the three prototype countries at 0.01 deg (was 0.02 deg) because the deepest zoom doubled. Worst deviation from the unsimplified source drops from 1.77 px to 0.58 px at 8x; median 0.33 px to 0.14 px. Data grows from 6,879 to 10,213 positions (215 KB), Turkey load+bake 21.6 to 31.9 ms, memory +1.6 to +2.0 MB. `coverage_simplify` still keeps shared borders edge-matched, and `tools/validate_provinces.py` still passes 3,589 checks.
- Measurement tool: `tools/measure_provinces.gd` now sweeps 1x/2x/4x/8x. Headless draw cost 1.60 / 1.40 / 1.39 / 1.02 ms per frame; provinces drawn 122 / 119 / 119 / 81. Deeper zoom is not more expensive because culling removes the countries that left the screen.
- Tests: 16/16 SceneTree tests pass, including the new `tests/test_province_zoom_depth.gd`. CI validation gained a step for it.
- Still unverified: Android frame time, touch feel and visual quality at 8x. That is the user's phone test.

## 2026-12-22 — Zoom depth CI and APK verified
- Validation run #444 (16 test steps), Android debug APK run #23 and lint run #24 all succeeded on `feat/province-zoom-depth`.
- The APK artifact was downloaded and inspected (27,198,061 B): `assets/data/provinces/index.json` records tolerance 0.01 and 122 provinces, `TUR.geojson` is 153,620 B, `NLD.geojson` 24,717 B, `CHE.geojson` 36,926 B, `world_countries.geojson` is present, and there is no `data/review` entry. The finer geometry is what ships, not the previous 0.02° files.
- Device measurement is still open: the Galaxy S9+ / Android 10 run cannot be executed from this environment. The diagnostics overlay now prints `Zoom: current / ceiling`, so the owner can read FPS at country zoom, while panning, at 4x and at 8x in one pass.

## 2026-12-22 — Working rules changed, phased plan written (docs only)
- Owner decision: stop building an APK after every small change. Work in small, dependency-ordered task groups with automated gates, and build APKs only at milestones and for the comprehensive test phase.
- Recorded the new policy in `MASTER_PROJECT_RULES.md` ("TEST BATCHING AND MILESTONE APK POLICY") and pointed `AI_SESSION_PROTOCOL.md` section 7 at it, so future sessions do not revert to per-change APKs.
- New `docs/PHASED_IMPLEMENTATION_PLAN.md`: verified inventory of what exists, a GAME_FEATURES.md coverage table, the dependency order (A simulation core → B playable slice → C depth → D content, with E data scale branching off B), task groups with file ownership, automated gates per group, milestone APK gates M1–M4, the two-agent review split, risks, and the five owner decisions still open.
- Verified inventory (not from chat memory): map, pan/zoom with camera bounds, country selection and info panel, three-country province prototype with selection/ownership/save, 8x province zoom, HUD, diagnostics overlay, 16 SceneTree tests, 2 data validators, CI validation/APK/lint all green on `feat/province-zoom-depth`. Nothing exists yet for time, AI, diplomacy, economy, research, production, military, war, logistics, events, scenarios, country selection, victory or localization.
- No code changed in this step, so no APK and no device claim. Open PRs remain draft: #1 (Phase 1 fixes), #2 (province prototype), #3 (province zoom depth), plus this docs branch.

## 2026-12-22 — A1 simulation clock implemented (no APK, by policy)
- New `scripts/simulation_clock.gd` (`RefCounted`, no scene dependency): one tick per game day, Gregorian calendar with leap years, month/year rollovers, signals `day_advanced` / `month_advanced` / `year_advanced`, pause, speeds 1x-5x at 1.0 / 0.75 / 0.5 / 0.3 / 0.15 real seconds per day, scenario start date via `set_start_date()`.
- Progress is stored as a fraction of a day, not as real seconds, so raising or lowering the speed mid-run cannot retroactively convert time already spent.
- No catch-up burst: `advance()` discards any part of a frame delta above 0.25 s, and pausing or resuming clears the partial day. A ten second stall at 1x simulates zero days; at 5x it simulates exactly one.
- Save compatibility: `date_dict()` returns the exact `{year, month, day}` shape `game_state.game_date` already stores, so the existing save payload needs no format change; `apply_dict()` rebuilds the clock from that payload. Damaged payloads (month 13, day 32, year 0, speed 9, date before scenario start, non-numeric year) are rejected and leave the clock untouched.
- Deliberate scope decision: day granularity, no hours. Hours would multiply every later system's state churn by 24 for no gain at this scope; the accumulator can be extended later without changing the public API.
- New `tests/test_simulation_clock.gd`: 70 assertion sites, 75 executed checks. Covers defaults, leap years (1936/1900/2000), month and year rollovers including the 1936 leap day, pause/resume/toggle, all five speeds, the stall clamp, frame-chunking invariance (200x0.01 s vs 100x0.02 s), two-run determinism, a 366-day run landing on 1937-01-01, JSON save round trip, rejected payloads, and the `game_state` compatibility hook in both directions.
- Automated gate evidence (headless, Godot 4.4.1): 17/17 SceneTree tests pass (16 existing + the new one), `validate_world_data.py` OK (177 countries, 289 rings, picking grid), `validate_provinces.py` OK (3,589 checks), 120-frame scene run with no script error.
- `godot-validation.yml` gained one test step. Triggers and infrastructure unchanged.
- No APK: this step changes no scene, HUD, export or packaging file. The visible date and speed bar is task group B1.
- Not verified on device, and not claimed: nothing in this step is visible in the game yet.

## 2026-12-22 — A1 review round 1 addressed (no APK, by policy)
- Antigravity returned CHANGES REQUESTED on PR #5 with three high and four medium findings plus a test-gap list. All of them were addressed in the same branch; nothing was force-pushed and no file outside A1's scope was touched.
- High 1 — pause wiped the partial day: `set_paused()` no longer touches `day_progress`, and a new `discard_pending_progress()` is the only way to drop it. Test: 0.9 s at 1x, pause, resume, 0.2 s completes the day.
- High 2 — `apply_dict()` kept a stale `elapsed_days` and coerced bad types: `elapsed_days` is now always derived from the dates, a stored value is only validated, and `paused` must be a real boolean because `bool("false")` is true in GDScript. Test: a stale `elapsed_days = 425` on a 1936-02-01 payload yields 31.
- High 3 — `advance()` had no non-finite guard, no re-entrancy stop and reported `days_last_advance` too late: it now ignores NaN/INF/negative deltas, breaks when a listener pauses or moves the date (generation counter), and updates the day counter before each signal.
- Medium 4 — the stall clamp was in seconds, so 5x turned one hitch into 1.67 days: it is now `MAX_DAYS_PER_FRAME = 1.0` in days, leaving no residual progress at any speed.
- Medium 5 — `set_date()` allowed dates before the scenario start and left `elapsed_days` stale: it now rejects them and recomputes the counter, so `set_date()` and `apply_dict()` agree.
- Medium 6 — the `game_state` contract difference (day clamped to 1..31, speed/paused/start not persisted) is recorded as an A3 note in the class docstring instead of being patched here, because the save schema belongs to A3.
- Medium 7 — signal order is documented in the class docstring; the PR-stack merge order is recorded in the PR body.
- Test gaps closed: 2x and 4x are asserted explicitly, the speed-change test no longer depends on the clamp, the pause test now proves progress survives, and new sections cover `days_last_advance`, NaN/INF/negative deltas, listener re-entrancy, `1937-02-29`, `paused: "false"`, bad `elapsed_days`, `start_year > year`, the 5x stall residue, and 60 Hz versus 10 Hz chunking at 4x.
- Lint: both files are clean under `gdtoolkit==4.5.0`; the project total dropped from 47 findings to 39, none of them in A1 files.
- Gate evidence (headless, Godot 4.4.1): 17/17 tests on this branch, `validate_world_data.py` OK, `validate_provinces.py` OK (3,589 checks), 120-frame scene run clean. The A2 validators live on the A2 branch and are not part of this branch's gate.
- No APK: no scene, HUD, export or packaging file changed.

## 2026-12-22 — A1 self-check pass 2: save/load and bad time values
- Antigravity has not posted a second review yet, so I re-read the four areas the owner named — pause/resume, save/load, time accumulation and invalid time values — against the reviewed code and found two real gaps that the first round did not cover.
- Gap 1 (save/load): `to_dict()` did not carry the partial day, so a player who saved and reloaded every second never advanced a day. This is the round-1 pause bug reached through save/load. `day_progress` is now saved and restored, validated as a finite fraction in `[0, 1)`, and a payload without the key still loads with no partial day, so older saves stay readable.
- Gap 2 (bad time values): `int(data.get("year", year))` silently truncated `1942.5` to 1942 and accepted the string `"1942"`; only `"abc"` was caught, and only because it became 0. Every date field and `speed` must now be a whole number, otherwise the payload is rejected.
- New regression evidence: with the previous clock restored, the new test fails with `the partial day survives the save (0.0)`; with the fix it passes.
- New test sections: `_test_pause_resume_cycles` (fifty pause/resume cycles add fifty days, a ten minute pause adds nothing, resuming adds exactly one day), `_test_partial_day_survives_save` (0.9 day pending, JSON round trip, 0.1 s finishes the day), `_test_bad_time_values` (eleven damaged payloads rejected, legacy payload still accepted).
- Gate: 17/17 suites, 20 clock sections and 88 assertion sites, world and province validators OK, 120-frame scene clean, `gdlint` clean for both A1 files.
- No APK, no merge, `main` untouched.

## 2026-12-23 — A1 audit pass 3: no new review, three verification gaps closed
- Checked GitHub before touching anything: PR #5 has exactly one review (`6482600498`, 2026-12-22, CHANGES REQUESTED) and no second review exists. The twelve items in the latest instruction are that same first review's list, so nothing was redone; each item was audited against the current code instead.
- Audit result: items 1, 2, 3, 6 and 7 of the list are implemented and already covered by tests. Three items were implemented but only partly proven, so tests were added rather than code changed.
- Item 4 (pause or set_date inside `day_advanced`): only the `set_date` variant had a test. New `_test_pause_inside_signal` pauses from inside the signal and asserts the clock stays paused, no stray progress remains, the next frame is ignored and the date advanced once.
- Item 5 (`days_last_advance` seen by listeners): only the post-call value was tested. The same new section reads the counter inside the listener and expects the running count. Proven against the old ordering: with the counter assigned after the loop the test fails with `the listener sees days_last_advance for the day being applied ([0])`; with the current code it passes.
- Item 7 (`set_date()`/`apply_dict()` consistency): both were tested separately, never against each other. New `_test_date_rule_consistency` feeds the same dates to both paths and requires identical accept/reject decisions and identical `elapsed_days`, including a custom scenario start.
- No production code changed in this pass: `git diff` on `scripts/simulation_clock.gd` is empty against `747c468`.
- Gate: Godot 4.4.1.stable.official.49a5bc7b6, 17/17 suites, clock test 22 sections and 99 assertion sites, world validator OK, province validator OK (3,589 checks), 120-frame scene clean, `gdlint` clean for both A1 files.
- No APK, no merge, `main` untouched.
