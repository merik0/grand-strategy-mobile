# Continue This Project in a New Chat

We are continuing **Grand Strategy Mobile**, an original Android-first grand strategy game inspired by HOI4's strategic depth. It is separate from Eternal Dusk. The user works mainly from an Android phone.

## Mandatory first steps
1. Read and obey `AI_SESSION_PROTOCOL.md`.
2. Verify the live default branch, latest commit, and GitHub Actions status.
3. Read `MASTER_PROJECT_RULES.md`, `AI_SESSION_PROTOCOL.md`, this file, `README.md`, `GAME_FEATURES.md`, `TECH_STACK.md`, `ASSET_SOURCES.md`, `ROADMAP.md`, `PROGRESS.md`, and `RESEARCH_SOURCES.md`.
4. Inspect the actual source files relevant to the next task and give the concise startup report required by the protocol.
5. Resume the first unfinished dependency/task in `PROGRESS.md`; never rely only on chat memory or repeat completed work.

## Standing user decisions
- Android-first, touch-first, **landscape/horizontal** presentation.
- Godot 4.x + GDScript; the user screenshot showed **Godot 4.8.stable**. CI currently uses Godot 4.4.1; don't assume identical behavior.
- Free sources only; verify exact asset and code licenses.
- HOI4 is inspiration only. Never copy proprietary game code, art, maps, UI, or text.
- Do not invent or implement unapproved gameplay features or major architecture changes.
- User wants substantial work to be informed by other developers' GitHub projects, real source-code inspection, official Godot documentation, and reusable open-source solutions. **Do not assume every system must be written from scratch.**
- Batch related work and automate checks. Do not ask the phone-only user to test every small edit; request a phone screenshot only at a meaningful visual/runtime milestone or when only their device can verify the issue.

## Open-source-first workflow
For every substantial task:
1. Search GitHub and official documentation for relevant game systems, GDScript libraries, map/province tools, UI frameworks, themes, art, fonts, save/data systems, and test harnesses.
2. Inspect actual source files, maintenance/release state, Godot version, dependencies, Android suitability, performance implications, and exact LICENSE.
3. Compare the strongest viable options. Reuse/adapt a small suitable component if licensing and compatibility allow; retain notices and record exact upstream source, version/commit, files, and changes.
4. If license is missing/unclear or platform compatibility is uncertain, use it as reference only. Never copy whole games or blindly add large dependencies.
5. External repositories must not expand approved game scope or override `GAME_FEATURES.md`.

## Current verified repository state
- APK #20 is the current user-tested Android debug build; workflow run #20 succeeded and artifact ID is `17302167840`.
- User screenshot confirms landscape map layout. Two recordings show visible map, country selection, pan and zoom interaction; user reports no more freezing.
- Device FPS is variable: static sample 53 FPS at zoom 0.86; movement samples can fall to around 20 FPS. This is not a controlled average or proof of a stable 2x pan improvement.
- Runtime map is still the 177-country Natural Earth 1:110m dataset. Country panel currently shows only name, ISO3 and continent.
- Godot validation #440 passed all 16 steps; Android APK #20 export succeeded. User device test confirms basic display and interaction. Isolated button/pinch edge-case and sustained-session checks remain open.
- No province geometry has been imported. The Admin-1 crosswalk candidates remain review-only; no ambiguous parent assignments are approved. The future 28-country goal is approved, but runtime data integration still requires validation and separate approval.
- This is still a map prototype, not a playable grand-strategy game.

## Research shortlist in RESEARCH_SOURCES.md
- Map/provinces: OpenGS, gs-map-editor, Province Map Builder.
- Map data/editor/serialization/testing: Crusade.
- Touch HUD/UI: GoHUD; compare against native Godot Control nodes before adoption.
- Theme/art styling: Themey.
- Menus/settings patterns: Godot Main Menu.
- Simulation/testing patterns: Sparta and Ironbound.
- Other projects such as Sovereign and AGPL-licensed references have explicit reuse restrictions recorded in the research index.
- These are research candidates, **not dependencies already integrated**. No code or art from the new UI candidates has been copied.

## Exact next task — IMPLEMENTATION
1. Preserve APK #20 as the known-good device-tested baseline; do not repeat map-cache optimizations without profiling evidence.
2. Continue the existing Admin-1 review/validation gate. Keep ambiguous 74-code parent associations review-only; do not import geometry or guess ownership.
3. Complete geometry/topology and mobile-size/performance checks before any province runtime integration.
4. Once the province/ownership foundation is validated, start the smallest playable strategic slice within GAME_FEATURES.md. The current country panel is identity-only (name/ISO3/continent); strategic stats, simulation clock, province ownership/AI tick and save/load are not implemented.
5. Keep workflows manual-only; distinguish CI Godot 4.4.1 checks from the user's Godot 4.8 editor and Android device evidence.
6. After meaningful work, update PROGRESS.md, CONTINUE_HERE.md, SESSION_SUMMARY.md, ROADMAP.md and CURRENT_STATE.md as relevant, then verify saved files and Actions.

## Authorization
Implementation is authorized only within GAME_FEATURES.md and the existing roadmap. Ask before scope expansion, major architecture changes, paid resources, or unverified dependencies.


## ALWAYS-CURRENT GITHUB RULE
GitHub is the canonical project memory. Synchronize progress, handoff, decisions, tests, sources/licenses, latest verified commit, limitations, and one exact next task after every meaningful change. Reconcile documents when rules/phases change. Verify saved files and CI before ending a session. Never leave stale instructions for a new chat.


## Latest verified implementation update — 2026-12-11
- Commit: fa40577b26c4df8aba4cf03bf46a447c576e64be.
- scripts/main.gd now prevents a multi-touch gesture's final release from triggering a country tap. Source fetch confirmed the saved code.
- GitHub Actions run 48791470497 was in progress at last check; verify before claiming success.
- Phone test still required: pinch zoom, then release both fingers; no country should become selected as a side effect.
- Next task: verify Actions, inspect any failure, and request this short device test. Do not add new gameplay features.


## 2026-12-11 — GeoJSON interior-ring selection fix
- Latest implementation commit: b6fc5d07892be8c68b9283d88b5a2789276d3940; handoff/progress follow-up commits: ff b9d600344f73b57c4dace67b2690d689fe9f16 and aa9c3017c700f8ba2ab2845772b4045955e1e324.
- scripts/main.gd now caches GeoJSON interior rings and excludes points inside holes from country hit-testing.
- CI run 48793979518 was in progress at last check; verify before claiming success.
- Renderer still draws only outer rings, so holes may still appear filled visually. No Android/Godot 4.8 runtime test has been performed for this change.
- Implementation remains authorized within the existing approved scope. README and PROGRESS were corrected to remove stale research-only instructions.
- Exact next task: verify CI, then inspect the next map edge case without changing the approved architecture or adding gameplay features.

## Latest implementation — GeoJSON interior-ring rendering (2026-12-11)
- Code commit: `98e5d1b83e4460b7c265f7ce4c15be0c3bab86cb`.
- `scripts/main.gd` now paints GeoJSON interior rings with the current map background before drawing later country features. Dataset inspection found one hole, South Africa's; Lesotho is a separate later feature and is therefore drawn over the cutout.
- This preserves the cached-polygon renderer and adds no dependency or gameplay scope.
- GitHub Actions run `48795416824` was queued at the last check; verify its result before claiming CI success.
- Still unverified: Godot 4.8 visual runtime, South Africa/Lesotho appearance, landscape phone layout, and Android performance.
- Exact next task: verify CI, then request one screenshot from the user's landscape phone view to confirm map rendering and layout. Keep scope within Milestone 0/1.


## Province data direction — researched 2026-12-11
- Best next data candidate: official Natural Earth 1:10m Admin-1 States/Provinces v5.1.1 (over 4,500 first-order subdivisions; 14.22 MB; public domain). Source: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/
- Limitations: publisher marks it beta; some tiny states/disputed areas are missing; subdivision boundaries and statistical codes change frequently. Treat as administrative source geometry, not final game-balanced strategic provinces.
- Keep the existing 177-country map for far zoom; evaluate Admin-1 as a closer-zoom layer after stable IDs and parent-country linkage are defined.
- Province Map Builder 0.3.1 is an MIT/Godot 4.6 Asset Library candidate marked unstable. Exact source and Android compatibility were not verified; do not integrate it yet.
- No new data/plugin has been imported. Exact next task: define stable IDs and country-parent schema, then validate an official Admin-1 data download before import.

## Engineering helper research — 2026-12-11
- Supplemental research is recorded in RESEARCH_SOURCES.md section 20. Do not repeat unless versions/source branches change.
- Best near-term tools: Mapshaper for offline boundary cleaning/simplification; adapt deterministic smoke-test patterns from Godot Mobile Template; profile with Profily later only after CI is aligned to Godot 4.6+.
- OpenStreetMap Racer is a streaming architecture reference only; Azgaar Map Generator is procedural-world algorithm reference only; Tippecanoe is a possible offline vector-tile pipeline, not a current runtime dependency.
- No external code or addon was copied. Current CI Godot 4.4.1 vs user editor 4.8 is a compatibility blocker for newer addons.
- Continue with official Natural Earth Admin-1 source validation and map-specific data tests. Do not add plugins or change map architecture without a measured reason.

## AI coding-agent research — 2026-12-11
- Read RESEARCH_SOURCES.md section 21 before repeating research. Candidates: Godot MCP Toolkit, Beckett Lite, OREBRON Godot MCP, godot-agent. They are developer-only editor bridges, not game dependencies.
- Current Android phone + Godot Android editor + ChatGPT mobile workflow does not provide the local desktop MCP host/client these tools generally require. Do not install them in the game yet. Continue using connected GitHub tools for repo changes and CI; keep edits small/reviewable.
- Correct engine fact: official archive lists Godot 4.8-rc3, not stable; latest stable is 4.7.2. CI currently uses EOL 4.4.1. Do not claim 4.8 stable. Next version task: verify user's exact About version, then validate 4.7.2 as stable CI baseline and optionally run a separate 4.8-rc3 compatibility check.
- No MCP addon, server, package, or game code was installed/changed during this research.

## Live Godot editor / Android MCP research — 2026-12-11
- Read RESEARCH_SOURCES.md section 22; do not repeat this research unless upstream releases materially change.
- Best future desktop/cloud bridge: hybridindie/godot-mcp stable (MIT; stable Godot 4.4–4.7; 4.8 beta2 channel separately). Match addon/server versions exactly. Godot MCP Toolkit and Beckett Lite are alternatives.
- Android-specific lead: GeorgeMee/godot-mcp-android is experimental, no verified root license, no auth/allowlist in inspected HTTP/WS code, wildcard CORS, and powerful file/scene mutation tools. Research only; never install/expose it in current state.
- Current ChatGPT session cannot attach to arbitrary localhost MCP or directly view/control user's phone Godot editor. Continue GitHub connector for repository/code/Actions work; actual phone viewport/touch tests require user-run Godot build/screenshots.
- No addon/server/package or game code installed/copied/modified. Any future bridge requires verified license, exact engine compatibility, secure localhost-only auth, allowlist/approval gates, audit log, and a proven compatible MCP host/client.

## User-approved source policy and Claude note — 2026-12-11
- User asked future chats to use the researched helper/source list and not repeatedly search for unrelated alternatives. Read RESEARCH_SOURCES.md sections 20–22 first. Prefer documented shortlist; official docs/upstream updates can be checked for compatibility/security. Propose genuinely new sources to user with rationale/license/compatibility/security and wait for approval before adopting.
- Preferred future live editor bridge: hybridindie/godot-mcp stable when a supported host/client exists. Desktop alternatives: Godot MCP Toolkit and Beckett Lite. OREBRON is fallback. Android Godot MCP experiment remains research-only; do not install/expose current version because license/security/client path are unverified.
- Claude may be connected later. User explicitly said not now; do not connect, request credentials, or change integrations until they say it is ready.
- AI helpers are development-only, not game dependencies. Keep GitHub as source of truth.


## Latest continuation — 2026-12-11
- Read `COUNTRY_PROVINCE_SCHEMA.md` before preparing province data. It defines immutable IDs, source crosswalks, parent-country references, geometry checks, and import gates.
- Existing country GeoJSON has 177 features and unique ISO3 codes; `data/countries.json` is still a placeholder. No Admin-1 data has been imported.
- Schema commit: `2d0f09ff74ef75be99b905d02fda1b0c9acc9e4b`. Source policy/Claude note is in commit `2d0a4f78943cb7dd1ec4eaa0c510b4d2e4f8dcdf`.
- Actions run 48803902120 passed on commit 2d0a4f78943cb7dd1ec4eaa0c510b4d2e4f8dcdf. It checks Godot 4.4.1 headless import and existing country data only.
- Exact next task: validate the official Natural Earth Admin-1 v5.1.1 archive: attributes, unique source keys, geometry, coverage, parent-country matches, and size. Do not import before reporting validation.
- No game code, plugin, asset, or gameplay system changed in the schema step. Landscape/touch still need phone validation.


## Latest handoff — 2026-12-11 Admin-1 source validation
- Current phase remains Milestone 0/1 mobile map foundation; this is not a playable strategy game.
- Pinned and inspected Natural Earth-maintained Admin-1 v5.1.1 GeoJSON export from upstream commit `ca96624a56bd078437bca8184e78163e5039ad19`, blob `4a8438f98ac7dfec7dc1739b1eaf91398ad33f22`. Official ZIP download/checksum was not verified.
- Structural checks: 4,596 features, unique `adm1_code`, 3,945 Polygon / 651 MultiPolygon, 1.295M coordinates, 111 interior rings, no basic coordinate/ring closure failures. Full topology validation remains outstanding.
- Parent mapping: 4,138 features match current 177 project countries; 458 features across 74 parent codes do not. Do not map these by guess or add country scope.
- 7 features lack names; 372 lack `type_en`. Do not invent data.
- Export size is ~39.96 MB (~312x current Admin-0 GeoJSON text); no full-world runtime loading or renderer change.
- Licensing: check Natural Earth's Admin-1 GADM-dependent attributes and exclude English type / valid-from / valid-to fields from derivative copy if avoiding the related attribute caveat.
- No code, game data, dependencies, addons, or gameplay features changed.
- Exact next task: official ZIP provenance/checksum verification, polygon topology/self-intersection and overlap checks, unresolved-parent report for 458 unmatched features, then an offline reduced-data/mobile-size benchmark. Do not import until reviewed.


## Latest handoff — CI passed, phone verification next (2026-12-11)
- Live repo latest commit: `e5561c7eea7375562c13b0a76e5928458c223610`.
- Latest GitHub Actions run `48813882848`: **completed / success**. Godot 4.4.1 headless import/scripts, landscape settings, country GeoJSON validator, and JSON checks all passed.
- Current `scripts/main.gd` includes cached polygon rendering/hit testing, interior-ring handling, one-finger pan/tap, two-finger pinch zoom, and a multi-touch tap-suppression guard. Source inspection confirms the code paths exist; phone runtime/visual behavior is still not verified here.
- Natural Earth Admin-1 v5.1.1 remains a candidate only. Prior pinned-export inspection found 4,596 features, 4,138 matches to current project countries, 458 unmatched features across 74 parent codes, and about 39.96 MB GeoJSON. Full topology checks, official ZIP checksum/provenance, unresolved-parent handling, and mobile-size reduction remain outstanding. No guessed country mappings.
- Official download page labels Admin-1 beta and notes tiny/disputed-country coverage gaps and frequent boundary changes. The official CDN archive could not be fetched in this environment; checksum verification remains open.
- No new game code/data/dependencies/assets were added in this checkpoint.
- **Next action:** ask the user to run the current project on the phone and verify landscape layout, zoom, pan, tap, pinch, and multi-touch release behavior. Then continue offline Admin-1 validation; do not import until the validation gates pass and results are reviewed.


## Latest handoff — current status verified 2026-12-11
- Latest documentation checkpoint commit: `3c90055b5e04f49f2bfe0e1846a7d5a2f776fa03`; latest CI run `48814592034` completed successfully.
- CI passed: Godot 4.4.1 headless import/scripts, landscape display configuration, existing country-data schema validation, and JSON/177-feature GeoJSON checks.
- Implemented foundation: 177-country world map data, country polygon renderer/selection, landscape 1280×720 reference setup, on-screen zoom controls, one-finger pan/tap and two-finger pinch gesture code, interior-ring handling, stable country/province schema.
- Research/data inspection completed: open-source source shortlist, Godot/AI helper research and safety decisions, pinned Natural Earth Admin-1 export structural review. Do not repeat broad research already recorded in `RESEARCH_SOURCES.md`.
- Still open: Android device visual/touch validation; reconcile editor/CI Godot versions; official Admin-1 ZIP checksum/provenance; full polygon topology/self-intersection/overlap checks; report/decision for 458 unmatched parent-code features; offline simplification/reduction and mobile performance benchmark.
- Later game work not started: playable strategic slice (country overview, pause/time, province ownership, AI tick, save/load), core politics/diplomacy/economy/research/military/events, scenario/content/localization/polish, Android release.
- No Admin-1 data import or gameplay code change in the latest documentation checkpoint.
- **Next exact task:** user-side Android check of landscape map, zoom buttons, pan, tap, pinch, and multi-touch release. After that continue offline data validation. Keep every meaningful result in GitHub.

## Latest handoff — AI helper research refresh (2026-12-11)
- AI helper research expanded in RESEARCH_SOURCES.md section 24. Main findings: current GitHub + Actions workflow remains the practical primary tool; GD AI Assistant is the most relevant phone-side experiment but is not approved/installed; Godot MCP Native is MIT but marked unstable and has optional HTTP auth; Godot AI is a well-documented desktop-host bridge but requires uv/Python + MCP client. Codex Cloud is not included with Free/Go.
- Targeted review of GD AI Assistant source found path guard, backups, post-write verification and local ConfigFile settings, but this is not a full security audit or proof of Android compatibility. Do not put production secrets into it or install into the main project without a separate review and user approval.
- No addon, MCP server, API key, dependency, game code, data, or gameplay feature was installed/changed.
- Latest CI before this research: run 48815931663 completed successfully.
- Existing milestone status unchanged: mobile map foundation is implemented and CI-validated; actual Android visual/touch validation and Admin-1 full topology/provenance/mobile reduction remain open; playable strategy slice and later systems have not started.
- Exact next task: continue offline Admin-1 provenance/topology and reduced-data checks; keep phone screenshot validation as a device-only gate. All meaningful discoveries remain recorded in GitHub.


## Latest handoff — Natural Earth source review (2026-12-11)
- Official Natural Earth Admin-1 v5.1.1 page and public-domain terms rechecked. See ASSET_SOURCES.md and RESEARCH_SOURCES.md for source URLs and caveats.
- The source remains beta and has coverage gaps, incomplete statistical codes, uncertain/blank names, changing administrative boundaries/codes and potential reprojection issues. Do not treat it as authoritative complete country coverage.
- Existing pinned export inspection facts: 4,596 features; 4,138 exact parent matches to current 177-country data; 458 unmatched features. No guessing/auto-assignment.
- Official ZIP/checksum could not be verified in this environment; full topology validation and mobile reduction are not done. No province import or gameplay/runtime code change.
- Canonical schema is COUNTRY_PROVINCE_SCHEMA.md. docs/PROVINCE_DATA_SCHEMA.md is retained as a historical proposal but marked superseded for ID decisions.
- Next exact task: obtain the official archive in a suitable environment and run reproducible topology validation; then create and measure a reduced mobile candidate. Keep all import gates closed until reviewed.


## Latest handoff — Admin-1 validation pipeline review (2026-12-11)
- Repository audit confirms there is no Admin-1 source file in the project yet. Existing tools/validate_world_data.py covers only the 177-country Admin-0 GeoJSON and does not prove polygon topology or province parent mapping.
- Mapshaper official docs and upstream license reviewed. MPL-2.0, offline-only candidate; exact shared coordinates are required for reliable shared-arc topology. -clean, self-intersection rollback, keep-shapes, and TopoJSON export are possible experiments, not approved pipeline decisions.
- TopoJSON size comparison remains an experiment; docs report 2–5x smaller than equivalent GeoJSON in general, but this project has no measured result.
- No source import, runtime format decision, dependency, or code change. Official source archive checksum and full Admin-1 topology remain open. Android visual/touch check remains pending.
- Next: obtain the pinned Admin-1 source in a suitable environment, preserve it untouched, run read-only topology and crosswalk diagnostics, then compare separate simplified candidates. Keep import gate closed.


## Latest handoff — tool research shortlist (2026-12-11)
- New references saved in RESEARCH_SOURCES.md and ASSET_SOURCES.md: OpenGS, OpenGS Map Tool, Civ2025, GS Map Editor, Province Map Builder, Profily, Godot SQLite.
- All are research/reference candidates only. No addons installed, no code or game data changed, and no new gameplay systems approved.
- Current CI Godot version is 4.4.1; user's phone editor was previously observed as 4.8. Version compatibility must be checked before using addons.
- Next priority remains Admin-1 source archive verification and province geometry QA. For performance, use built-in Godot profiler first; consider Profily only after compatibility testing. Consider SQLite only if save requirements justify it and Android export is verified.


## Latest handoff — strategy simulation and Android QA research (2026-12-11)
- New reference/license screening and official Godot mobile/performance findings are recorded in RESEARCH_SOURCES.md and ASSET_SOURCES.md.
- Age Of History Of Conquest is GPL-3.0: architecture reference only; no code copied or approved for reuse. SOVEREIGN has no LICENSE file found in this review: no code/assets/data reuse. Sparta is MIT but Godot 4.7 and outside current scope/baseline.
- Official guidance emphasizes renderer choice by target hardware, measuring on real devices, keeping navigation graph complexity bounded, and respecting AStar thread-safety. No renderer or simulation architecture decision changed.
- No game code/data/dependency changed. Continue Admin-1 source verification and topology QA; later build deterministic simulation tests and collect Android performance metrics.


## Latest handoff — multi-touch gesture correction (2026-12-11)
- Live repo was checked; latest pre-change CI was successful (run 48820609781).
- Fixed a verified touch-state edge case in `scripts/main.gd`: after a pinch gesture, the remaining finger no longer becomes a one-finger pan before all touches are released.
- Commit: `559afcdd3a0c0f0a5a602bdb8716228dc75ab822`.
- Not yet tested in Godot runtime or on Android. CI result for this commit must be checked before calling it validated.
- Existing scope remains unchanged. No new gameplay systems, data, assets, plugins, or dependencies added.
- Next exact task: check Actions for the commit above; then continue Milestone 0/1 map QA and keep phone validation separate from CI evidence.


## Latest handoff — pinch-release CI verified (2026-12-11)
- Latest checked default-branch commit: `2707111e143b63c681ecbf5342c8576965261b22`.
- GitHub Actions run `48821642924` completed successfully. Godot 4.4.1 headless import/scripts, landscape configuration, country map schema, and JSON validation all passed.
- Live source reinspection confirms the multi-touch gesture remains classified as multi-touch until every finger is released; tap selection is suppressed during that gesture. This is source inspection plus CI, not Android runtime proof.
- Rechecked current scene, project settings, map script, country data validator, and 177-feature GeoJSON. No confirmed new map-code defect was established in this pass.
- No code, data, assets, dependencies, architecture, or gameplay scope changed.
- **Still open:** Android landscape/touch test; Admin-1 official archive checksum/provenance; full topology/self-intersection/overlap validation; explicit handling of 458 unmatched parent-code features; reduced mobile dataset and measured Android memory/frame time.
- **Next exact task:** ask the user for one phone run/screenshot at this visual milestone and confirm landscape layout, zoom buttons, pan, tap, pinch, and multi-touch release. Then resume offline Admin-1 validation without importing data prematurely.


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


## Latest continuation checkpoint — 2026-12-11 (Goiás diagnosis)
- Reopened and inspected the uploaded archive record `BRA-1294`: Goiás, Brazil; `adm0_a3=BRA`, `iso_3166_2=BR-GO`, `ne_id=1159309897`; Polygon with 1,417 exterior coordinate entries.
- Invalidity: `Ring Self-intersection[-47.3024818588507 -16.040054212432]`. That exact vertex is repeated at exterior-ring coordinate indices 263 and 348 (zero-based). This pinpoints the ring issue, but does not yet prove whether it is an intentional retrace or bad topology.
- No geometry repair or import. Keep source untouched. Next inspect the ring path between those indices and make a non-destructive assessment; do not choose a repair/exclusion without a documented rationale.
- Province data remains blocked: 458 unmatched features / 74 parent codes; crosswalk proposal and mobile simplification/benchmark remain outstanding. No runtime or gameplay changes.
- **Next exact task:** prepare a review-only table for all 74 unmatched parent codes; use explicit evidence only and mark uncertain rows `REVIEW_REQUIRED`. Do not integrate province geometry.


## New-session verification — 2026-12-11 19:51 +03
- Default branch: `main`; latest commit verified: `aeab4a6be5012723a397d7b5c7c2341a73e15f9e`.
- Actions run `48829443552` completed successfully (Godot 4.4.1 headless/project-data checks only).
- Required project rules, scope, technical stack, asset rules, roadmap, progress, session summary, research index, and country/province schema were re-read.
- The active runtime does not currently expose the previously uploaded ZIP, so no new 74-code counts or CSV were generated. Do not fabricate the table. Attach the exact Natural Earth v5.1.1 ZIP in the next environment, or provide an attribute-only export containing `adm0_a3` and `admin`.
- Next task remains: build a review-only crosswalk for all 74 unmatched parent codes, preserving per-code feature counts; classify only explicit evidence and mark all uncertainty `REVIEW_REQUIRED`. Keep the source archive unchanged and do not import province geometry.


## 2026-12-11 — selected-country identity HUD
- Commit `7971b777222f6e9ab5d752b394441320c31714b9` adds the selected country's existing ISO3 identifier to the map HUD. Country name remains visible; no selection clears both fields.
- CI run `48830179937` was queued when this note was written; verify its final result before treating the change as CI-validated.
- No Android runtime test yet. No new gameplay feature, data, dependency, asset, or architecture change.
- Next: verify CI, then continue the approved map foundation edge-case/layout checks. Keep Admin-1 data out of runtime until its validation and parent mapping gates are resolved.


## 2026-12-11 — selected-country continent detail
- Commit `9844636246068d0e9561a98bdae6c2410aeab005` adds the existing GeoJSON continent value next to ISO3 in the selected-country HUD. Clearing selection clears all selected metadata.
- CI run `48830914266` queued; verify result. Phone-side visual test pending.
- No gameplay or province-data scope expansion.


## 2026-12-11 — country information panel layout
- Commit `64b848f2d44d7e50aa34a2e23c5808c9e660db01` expands the lower map HUD to a country info card showing the existing country name, ISO3, and continent. Empty state is labelled. The lower map hit-test boundary was adjusted for the taller panel.
- CI run `48831335517` queued; verify result. Android layout/touch confirmation pending.
- No gameplay/data/architecture expansion; Admin-1 remains unimported.


## Screenshot review — 2026-12-11
- Latest user screenshot shows the game inside Godot's embedded preview; editor docks/toolbars around it are not game UI. No clear evidence of the standalone Android app being cropped.
- Project is already configured landscape, 1280x720, stretch aspect expand. Do not alter these settings based only on embedded preview. Use the preview's four-corners maximize control; verify standalone Android separately.
- No code/settings change made for this screenshot.


## 2026-12-11 — selection highlight identity fix
- Commit `63cf80e8f0dfecb25fc5808b6686d74840974c05` highlights selected map features by ISO3 identity (with safe name fallback only when a code is missing), rather than display name alone. This supports multiple features/fragments sharing one country identity.
- CI run `48833717847` queued; verify result. Phone visual test pending.
- No province import or gameplay scope change.


## 2026-12-11 — zoom control touch alignment
- Commit `9d0ab740e51a1e0e2b4a8dfaad689b304d3c860f` aligns both zoom button hit-test rectangles with the rendered button position using the actual 112px country-panel layout, correcting the stale 86px offset.
- CI run `48834242056` queued; verify result. Android touch behavior not yet tested.
- No gameplay or data scope change.


## 2026-12-11 — responsive HUD text bounds
- Commit `d959fe1e54bab1e533f7abf39d765131df970346` constrains map header and country info text to the available panel widths, with right alignment for the header section label. Intended to reduce text overlap/clipping on narrow viewports.
- CI run `48834770249` queued; verify result. No Android visual test yet.
- No gameplay/data scope change; province geometry remains unimported.


## 2026-12-11 — map viewport culling
- Commit `8d8a7cdf93ec8f82bd261745eaf43af6bac7d319` skips country polygon draw work when the projected country bounds do not intersect the current viewport. Visible country geometry is drawn using the existing path.
- CI run `48854380818` queued; verify result. Android performance/visual test still required; no measured FPS claim.
- No gameplay or data scope change; Admin-1 remains unimported.


## 2026-12-11 — Admin-1 unmatched parent review table
- Reopened Library archive and verified SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05` and ZIP integrity.
- Recomputed 74 unmatched `adm0_a3` parent codes / 458 features against the game's current 177 ISO3 values. Added `data/review/admin1_unmatched_parent_crosswalk_review.csv` with 74 rows and source attributes (`admin`, `geonunit`, `sov_a3`, `gu_a3`, counts). Every row is explicitly `REVIEW_REQUIRED`; no speculative parent mapping.
- CSV commit `6047885d3704f409cd7a112bd00fb8630ea4526b`; committed row count verified.
- Viewport-culling CI `48854380818` = success (Godot 4.4.1 headless validation only; no Android profiling).
- No province import or gameplay/code change.
- Next exact task: inspect source Goiás `BRA-1294` repeated/consecutive/near-duplicate ring coordinates and reported self-intersection without editing geometry.


## UI/design sequence — confirmed 2026-12-11
Follow the explicit UI/design section in ROADMAP.md. In brief: Milestone 0/1 = finish and verify map/HUD foundation; Milestone 2 = start the coherent mobile visual design system and apply it to the playable strategic slice/country overview; Milestone 3 = create approved system panels alongside each strategy system; Milestone 4 = responsive mobile polish, accessibility, Turkish/English localization, performance/stability and Android release preparation. This is not permission to add gameplay scope. The current country card is only a basic prototype; no final UI theme is claimed complete. Use ASSET_SOURCES.md and existing approved research sources; verify licenses and Android suitability before adopting assets/components.

## Latest handoff — 2026-12-11 (UI plan synchronization)
- User confirmed to follow the existing milestone plan and asked that the UI timing be recorded for future chats.
- Live default branch main; latest code/docs commit before this handoff update: f67592f9f8e97c2332ef762bef2d20a53961e31d.
- Latest GitHub Actions run 48855347727 succeeded. It is Godot 4.4.1 headless/project-data validation only, not Android visual/runtime testing.
- Current milestone: 0/1 mobile map foundation. User previously reported map responsiveness and correct zoom limits; landscape visual layout and edge cases are not independently confirmed.
- UI sequence is now documented in ROADMAP.md: major visual design starts in Milestone 2, system panels are built alongside Milestone 3 systems, final mobile polish is Milestone 4. No gameplay scope or architecture changed.
- Exact next technical task remains the source-only diagnosis of the unchanged Goiás BRA-1294 ring path between repeated coordinate indices 263 and 348. Do not repair/import geometry or guess the 74 unmatched parent mappings.
- No runtime code/data/dependency/assets changed in this documentation update.


## Latest continuation checkpoint — Goiás BRA-1294 source diagnosis (2026-12-11)
- Reopened Library archive and reverified size/hash/ZIP integrity (14,909,524 bytes; SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; ZIP test passed).
- Goiás `BRA-1294` is a Polygon with one 1,417-coordinate exterior ring. The reported self-touch coordinate repeats at indices 263 and 348.
- The 86-coordinate closed path between those indices is a simple loop, with no other crossings against the remainder of the Goiás ring. Crucially, it is geometrically identical to the entire sole ring of `BRA-599` Distrito Federal (Hausdorff distance 0; shared perimeter 2.98084809720958 degrees). It represents the DF enclave boundary encoded as a loop attached to the Goiás exterior ring at one point, explaining the invalid self-touch.
- A non-destructive Shapely `make_valid` preview returns a valid Polygon with unchanged area to floating-point noise and no positive-area overlap with DF. Diagnostic evidence only; no repair/export/import accepted and source bytes unchanged.
- Before any production decision: visually compare a derived topology, run full neighboring-boundary/overlap checks, and if approved store a separately versioned derived geometry with provenance. Never overwrite the Natural Earth source.
- 74 unmatched parent-code review CSV remains at `data/review/admin1_unmatched_parent_crosswalk_review.csv`; all rows are conservatively `REVIEW_REQUIRED`. No Admin-1 province import.
- Current milestone: 0/1 map foundation. UI timing remains: main visual design system begins in Milestone 2; system panels alongside Milestone 3; final mobile polish Milestone 4.
- No code/runtime data/assets/dependencies/gameplay/architecture changed. No CI required for this source-only diagnostic.
- **Next exact task:** build a non-destructive neighboring-boundary validation report for the Goiás/DF enclave (check every touching Admin-1 feature, shared edges, positive-area overlaps, and derived validity); do not write or integrate repaired geometry.


## Latest continuation — Goiás/DF topology validation (2026-12-11)
- Source archive remains unchanged and hash/ZIP-verified. Goiás BRA-1294's repeated-point loop is exactly Distrito Federal BRA-599's complete boundary.
- In-memory diagnostic candidate with DF represented as a hole: valid; area preserved to floating-point precision; zero positive-area overlap with DF or the five shared-boundary valid neighbors (Bahia BRA-624, Mato Grosso BRA-602, Mato Grosso do Sul BRA-600, Minas Gerais BRA-601, Tocantins BRA-596). Shared boundaries remain coincident.
- No repair approved or exported; no province import, runtime changes, or CI run.
- Next exact task: inspect map rendering of the DF enclave/cutout using the current main script; determine if the renderer's existing hole drawing path correctly handles this topology. Any fix must be minimal, rendering-only, and separately validated. Keep source geometry out of runtime.


## 2026-12-11 — Current map renderer / Brazil data review
- Inspected current `scripts/main.gd` (blob SHA `793862cab2aae2e98f511f7996ee58dfc060129d`). `_build_country_shapes()` reads GeoJSON Polygon/MultiPolygon, stores interior rings as `holes`, and `_draw()` paints hole interiors with `MAP_BACKGROUND`; `_select_country_at()` also excludes points inside holes. Thus the renderer has generic hole handling in place.
- Inspected current `data/world_countries.geojson` (blob SHA `5b29760a5b410b151814b41bacc0affaec3807c8`): source is Natural Earth 1:110m Admin-0 countries. Brazil is a single Polygon with only one coordinate ring and no interior ring; Distrito Federal / Goiás Admin-1 features are not present in this runtime dataset. Therefore the Goiás/DF enclave cannot currently be visually verified in the game map, and the current Admin-0 map does not display province/state boundaries at all.
- No renderer code change is justified by this check: generic hole fill/selection paths already exist, while the target feature is absent from the active dataset. Do not introduce Admin-1 geometry or change map scope without the existing validation/approval gate.
- Current verified state: map renderer supports holes in principle; active world map is country-level only; Admin-1 work remains research/review only. Device-specific full-screen/touch verification still requires an Android run and is not proven by source inspection or headless CI.
- Next exact task: continue validating the country-level map foundation and phone layout using current scene/project settings; separately prepare the approved Milestone 2 UI design-system specification (palette, typography, panels, touch targets) in docs before implementation. Do not claim the finished UI exists yet.


## Latest implementation — first in-game HUD visual pass (2026-12-12)
- Code commit: `d5db6546e06eaffba56b0da4f810eefc4a22522b`.
- `scripts/main.gd` applies the documented dark palette and reusable rounded StyleBoxFlat panels to the top strip, country information panel, and zoom controls. Existing map drawing and input flow remain in place.
- Progress record follows in `PROGRESS.md`; verify its latest commit and the Godot CI result before claiming validation.
- Not yet verified on Android/Godot 4.8; no device screenshot has been received for the current landscape build.
- Exact next task: inspect the CI result for the code commit, then continue a narrow viewport/layout review without changing map architecture or gameplay scope.


## Latest control fix — zoom hitbox alignment (2026-12-12)
- Code commit: `2588866776bdfd792b7adabd555b3126d056139f`.
- A shared `_zoom_button_size()` now drives the visible control size and both zoom hit-test rectangles. This fixes the 58 px / 52 px mismatch found in the previous HUD pass.
- Godot 4.4.1 headless CI passed (run 48947508346). Android device behavior is still unverified.
- Next exact task: inspect viewport layout math across narrow and extra-wide landscape ratios; only make a narrowly scoped responsive adjustment if justified.


## Latest layout refactor — shared HUD geometry (2026-12-12)
- Code commit: `c3db71c300250119d754d71b1320c0b4d1fcc50a`.
- `_hud_layout(viewport)` now provides shared panel/map/button rectangles to both HUD drawing and touch hit-testing.
- Check the corresponding Godot CI result before treating the code as validated. Android safe-area and actual touch behavior remain unverified.


## Latest UI pass — country information panel hierarchy (2026-12-12)
- Code commit: `2d5c7a25169bcd3c3b5a9c2a14722e67f698a425`.
- The existing country panel now has a subtle gold side accent and clearer title / country / metadata hierarchy, using only existing country name, ISO3 and continent fields.
- Godot 4.4.1 headless CI passed (run 48948062761). Device-specific text fit and safe areas remain unverified.


## Latest responsive HUD pass — narrow landscape header (2026-12-12)
- Code commit: `d97764507baee9f059f2c4482e2b400e4e6a813e`.
- Narrow landscape widths now use a compact header without the secondary right-side label; country hint/metadata wording is shorter to reduce clipping risk.
- CI run 48948271675 was in progress when recorded; verify its final result. Real Android viewport, safe-area, and typography tests remain outstanding.


## Latest Android layout pass — safe-area-aware HUD (2026-12-12)
- Code commit: f0e365e7abb6e2da93b8ec9b1609fd70457931f7.
- _safe_area_insets(viewport) reads the display safe rectangle and converts its margins to viewport coordinates. Shared HUD layout applies safe margins independently on all four sides; map tap area respects the top inset.
- CI run 48948393838 was still running at handoff. Verify its final result. Physical Android testing is still required to confirm actual notch/system-bar behavior.


## Latest map performance pass — cached boundary outlines (2026-12-12)
- Code commit: `cfb1b3f675965bc10fd2786aa5c9c28de3c19e3a`.
- Exterior and interior ring closed-outline arrays are now built once during country-shape loading, then reused by `_draw()`; no map geometry or interaction behavior was intentionally changed.
- Check CI for this commit. Real Android frame-time/memory profiling remains outstanding; do not claim a measured speedup.


## Latest map selection fix — spatial grid edges (2026-12-12)
- Code commit: `385b9a96490680e174e999554ae77ef23ccb2599`.
- Spatial index cell coordinates are clamped to valid world-grid bounds; max-boundary registration is inclusive; empty-cell taps fall back to the full shape list so panning outside the world grid does not silently disable selection.
- CI run 48948726575 was queued at handoff; verify its result. Antimeridian edge cases and real Android interaction remain unverified.


## Latest continuation — spatial picking CI verified (2026-12-12)
- Live default branch: `main`; latest commit at verification: `5ff554a63fd2836c848700d5d5ce930c40fe46b6`.
- Spatial picking implementation: `0897c8eba6df752d7028abad1570495a4d38ca03`; grid-edge hardening: `385b9a96490680e174e999554ae77ef23ccb2599`; automated vertex coverage validator: `eec1d827ac29763b659b7575ef8387228d137023`.
- Actions run `48948852226` completed successfully. Its job confirms Godot 4.4.1 headless project/script import, landscape settings, world-data validation (including grid vertex coverage), and JSON checks all passed.
- Current code has a 15-degree geographic candidate grid; exact bounds, point-in-polygon, and hole tests remain the final selection checks. Empty-cell taps outside the indexed world range fall back to a full shape scan.
- Limits: no Android test for the latest spatial-index changes; no measured FPS/tap-latency improvement; validator vertex coverage is not a proof of all polygon-interior taps or antimeridian visual correctness.
- Exact next task: audit the source GeoJSON and renderer for longitude-wrap / antimeridian edge cases, write a deterministic regression test only if a concrete defect is demonstrated, then re-run CI. Keep Admin-1 geometry out of runtime until its separate validation/review gate is complete.


## 2026-12-12 — longitude-wrap audit
- Audited every exterior polygon ring in the live 177-country GeoJSON. Fiji/Russia multipart shapes are separate polygon parts; only one >180° adjacent-longitude segment exists, Antarctica polygon 7's seam closure (+180 to -180 at latitude -84.71338).
- This is consistent with a dateline closure in the source geometry; no proven defect was found, so no source geometry or renderer code was changed.
- The current renderer still uses direct longitude/latitude screen mapping and the active data is country-level only. Antimeridian seam appearance and tap behavior have not been validated on Android.
- Next exact task: add deterministic validation for rectangle maximum-edge / spatial-grid candidate behavior, without changing map rendering or importing Admin-1. Then proceed to the approved Milestone 2 design-system specification and country overview UI.


## Latest update — inclusive country-picking bounds (2026-12-12)
- Found and fixed a boundary-condition issue: Godot Rect2.has_point() excludes right/bottom edges, but GeoJSON-derived country bounds include their maximum vertices. scripts/main.gd now uses _bounds_contains_inclusive() for the bounds pre-check; polygon/hole tests remain the final geometry checks.
- Added tests/test_country_bounds.gd for all four edges, interior/outside points, and the documented Rect2 edge behavior. GitHub Actions now runs this regression test.
- Commits: code b93bb8fa1d775067648edeff33c957248f80f580; test f7b55de5b48af967097c36bc87008bd7c94ceb40; workflow 781684617c3ed9b496aa7ad54aac2ce25f5abc04.
- CI runs for the latest commits were still running at handoff. Verify before claiming success.
- Android/Godot 4.8 edge-tap behavior remains untested. No Admin-1 runtime import or gameplay-scope change.
- Exact next task: verify latest CI, then draft the already-approved Milestone 2 UI design-system specification.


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


## 2026-12-12 — Native country panel handoff
- The lower country-information panel has been migrated to a native `PanelContainer`/`Control` hierarchy in `scripts/country_info_panel.gd`; `scripts/main.gd` instantiates it in a `CanvasLayer` and updates its responsive geometry. The drawn map, title strip, and zoom controls remain in the existing renderer.
- Follow-up fix `12be6b16969f9bea9c8f13e919f29fea82727c5d` sets actual HBox stretch ratios to match the 66/34 wide-layout text-width calculation.
- CI runs `48967316968` and `48967301078` were queued at last check; no successful result is confirmed. No Godot runtime or Android test has been performed after the native Control migration.
- Next exact task: verify CI on the native panel commits; then continue the approved first-pass HUD migration without changing map tap, drag, pinch, zoom, or Admin-1 validation gate.


## 2026-12-12 — Native title and zoom controls handoff
- The top title strip and two zoom-control visuals have now also moved from `_draw()` to native Controls in `scripts/mobile_hud_controls.gd`. The lower country panel remains native in `scripts/country_info_panel.gd`.
- `scripts/main.gd` instantiates the overlay on CanvasLayer 2 and updates its layout from the existing `UI_LAYOUT` geometry. Zoom Buttons ignore GUI mouse handling by design; existing `_input()` tap hit-testing still owns zoom actions. Map rendering, country selection, pan, and pinch paths remain unchanged.
- Commits: `99257b7a847c08d6496c92a46c72b5d84d016cd3`, `4749a1013658457d6d43a4502f641ed41a0cf874`.
- Actions run `48967761309` (latest) and prior native panel runs remain queued. No CI success or Android runtime check is confirmed.
- Next exact task: verify native HUD parsing/layout through a successful Godot validation run; then do one meaningful Android check of panel spacing, title/subtitle, zoom taps, map tap, drag, and pinch.


## 2026-12-12 — touch-input fixes handoff
- User supplied a Claude review list and explicitly limited scope to those fixes. Read `AI_SESSION_PROTOCOL.md` and project rules before editing.
- Implemented: disable touch-to-mouse emulation; correct the misleading `[input]` comment; add a 12 logical-pixel tap-movement threshold scaled by `_ui_scale()` while preserving pan updates; redraw on viewport size changes; rename local `_map_scale()` values from `scale` to `map_scale`.
- Optional orientation was enabled as `4` = `SCREEN_SENSOR_LANDSCAPE` (supports normal and reverse landscape, not portrait). Godot 4.4 official reference: https://docs.godotengine.org/en/4.4/classes/class_displayserver.html.
- Updated CI config assertion to expect `pointing/emulate_mouse_from_touch=false` and orientation `4`. Commits: `a4fa315b3b48185152470cab5fee2db0cc30368f`, `f246203f7dc011da5e23faade8816e16fc9b6c13`, `c891ff1019f0db028d64c1089bdbfbd5ef5914cd`.
- Not tested: Godot import/parser, CI execution, Android gestures, device rotation, debugger warnings. Actions had queued runs at last inspection.
- Left untouched: `draw_colored_polygon` triangulation approach and pinch zoom-center behavior; only documented as issues to observe during the requested test.
- Next exact task: inspect Actions for the above commits. If successful, request one consolidated Android test: zoom button one tap = x1.2; 1:1 pan; jitter tap selects; pinch creates no extra pan; report exact Godot version and debugger warnings/errors including triangulation failures.


## 2026-12-12 — orientation correction and current gate
- Corrected a mismatch discovered during follow-up: actual `project.godot` had remained at orientation `6`; it is now verified as `window/handheld/orientation=4` (`SCREEN_SENSOR_LANDSCAPE`). Commit `5da5e8826951e662ab03c9a60f792b57178d3c54`.
- Verified current source still contains touch mouse-emulation disable, scaled 12 px tap threshold, viewport `size_changed` redraw connection, and renamed map scale locals.
- Actions run `48968864064` is queued; no CI pass. Android checks remain pending: one tap = x1.2, 1:1 pan, slight-jitter selection, pinch without extra pan, exact Godot version and debugger warnings/errors.
- Next: wait/check Actions; then ask user for the single consolidated phone verification. Do not continue HUD polish or add features before this gate.


## 2026-12-12 — Actions queue and input review
- Latest workflow run `48968864064`, job `validate`, remains `queued`; no runner has started it. Public GitHub Status reports Actions operational, so the specific cause is unknown.
- Reviewed zoom tap gating against `UI_LAYOUT.map_interaction_rect`: current zoom button rectangles are within the accepted vertical map band; no change needed.
- Source fixes remain present and untested. Do not add features or continue HUD polish until CI and phone validation are completed.

## 2026-12-17 — exact continuation point
- The latest manual Godot Validation run #432 (`49986703652`) passed on commit `511f4417ecf8711a9f63b57954b80375e862f982`.
- Spatial-grid typed-array assignment is fixed at all three sites with `.assign([...])`. CI test wrapper enforces output checks and 120-second timeout; all seven test steps passed.
- Workflows are intentionally manual-only. Do not restore automatic triggers without the user's explicit approval and a clear queue.
- Next user/device gate: one consolidated Android check for landscape HUD fit, zoom controls, country tap selection, one-finger pan, two-finger pinch/release, exact Godot version, and debugger warnings/errors. Android runtime and FPS/RAM are not proven by headless CI.
- After the device check, continue the approved Admin-1 validation gate (official archive provenance, topology/self-intersection/overlap, unmatched parent-code review, reduced mobile-data sizing). Do not import province geometry early.

## 2026-12-17 — Android export handoff (updated after successful build)
- Android debug APK build succeeded in Actions run #12: https://github.com/merik0/grand-strategy-mobile/actions/runs/50135318464.
- Artifact `GrandStrategyMobile-debug-apk`, ID `17155005581`, ~25.5 MiB, SHA-256 `29a9e41701b30e62eb5223119bdb640c3373b5bc486d0ecf6541c2f10f0df43a`; 7-day retention (expires 2026-12-24 19:14:16 UTC).
- APK is debug-signed arm64-v8a, not a release/Play Store package. Export, non-empty check, signature verification and upload passed.
- Still unverified: installation, first launch, landscape layout, map display, touch selection/pan/pinch, zoom controls, memory and frame time on a physical Android device.
- Exact next task: install the artifact and perform one consolidated device check; then continue Admin-1 source/topology/parent-code validation without importing province geometry early.
- Automatic push/PR triggers remain disabled.


## 2026-12-18 — Latest device finding and fix
- User installed APK #12; screenshot shows HUD but a completely blank map.
- Likely root cause verified from project settings: Android export preset had an empty non-resource `include_filter`. Official Godot docs state that non-resource files need this filter. `main.gd` reads `data/world_countries.geojson` through `FileAccess`, so it must be included explicitly.
- `export_presets.cfg` now sets `include_filter="*.geojson"` (commit `44d163e0ac3ae8e35480b7256b1297af1da70dc2`). Android workflow now asserts that the APK's `assets/main.pck` contains `res://data/world_countries.geojson` (commit `05378c38aee253ab8ee435fb91f05c387f7f6cd`).
- Existing APK #12 is old and does not contain this fix. No new APK build has run yet.
- **Exact next task:** manually dispatch Android debug APK workflow; verify PCK data assertion and apksigner; then install the new artifact and confirm map display. Keep workflows manual-only.


## User communication rule (2026-12-18)
The user does not know software development. Explain in plain Turkish, define technical words, do technical repository work directly whenever possible, and give only short phone-friendly actions when the user must do something. For any new tool/add-on/library/service, explain purpose, benefit, free limits/cost, Godot/Android/project compatibility, risks, alternatives and recommendation; do not install or integrate before explicit approval. Research and inventory findings are recorded in RESEARCH_SOURCES.md and ASSET_SOURCES.md.


## Latest APK build status — 2026-12-18
- APK workflow run #13 exported and signed the APK but failed at the verification step because it assumed a fixed PCK path (`assets/main.pck`). The GeoJSON include filter was active. No artifact was uploaded.
- CI-only repair committed as 0843f4824a8b300eee369a7e3321725ccc62f9c2: find the actual `.pck` entry in the APK and check for `world_countries.geojson`.
- Continue by manually running the Android debug APK workflow; then inspect artifact and test it on the user's Android 10 phone. Do not rewrite the existing game or add features.


## 2026-12-18 — Latest Android APK workflow diagnosis
- Run #14 (50232332185) completed as failed after APK export and debug signing succeeded. The only failing step was our CI check, which incorrectly expected a standalone `.pck` file.
- Godot Android exports project files individually into the APK's `assets` directory. Corrected the workflow to locate `world_countries.geojson` there and validate FeatureCollection content. Commit: a5cfb8ce8943299f4598b44054f0d34757bfbd6f.
- No game code or dependencies changed. No APK artifact exists from run #14.
- **Next exact task:** manually dispatch the Android debug APK workflow at the latest main commit; inspect asset check, signature and artifact upload; then install and visually verify the map on the phone. Keep automatic triggers disabled.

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


## Resume here
Next action: use `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` and `data/review/admin1_unmatched_parent_candidates.csv` to review the 43 special-policy rows and 31 no-clear-parent rows. Do not repeat the 74-code source join, direct ISO3 comparison, or CSV mechanical validation. No game changes or geometry import without explicit approval.


## 2026-12-18 — Admin-1 source-TYPE decision matrix added
- Expanded `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` with a decision matrix grouped by the exact Natural Earth `TYPE` values in the candidate CSV: Country (9 codes / 36 features), Dependency (28 / 87), Disputed (2 / 2), Geo unit (3 / 18), Lease (2 / 2), Sovereign country (28 / 311), and Indeterminate (2 / 2).
- Added exact code lists for each TYPE and a consistency rule: any future parent attachment must have an explicit, version-controlled approval mapping; source sovereign association alone is not approval.
- This is still research/documentation only. No rows were approved, no game design policy was selected, no geometry/runtime data/scripts/dependencies changed.
- Next: obtain the project owner's policy decisions for the categories/codes, then create an approved mapping only from those explicit decisions. Keep all unresolved entries review-only; do not start geometry import yet.


## Latest handoff — 2026-12-18: future 28-country expansion research
- The project owner approved the future goal of including the 28 sovereign-country entries missing from the current 177-country map. This does not authorize geometry import, runtime edits, or gameplay changes.
- Read `data/review/COUNTRY_ROSTER_EXPANSION_DECISION.md` for the decision and measured source comparison.
- Research result at pinned Natural Earth mirror commit `ca96624a56bd078437bca8184e78163e5039ad19`: current 1:110m layer has none of the 28; 1:50m contains all 28 at 798 coordinate points; 1:10m contains all 28 at 5,024 points. Current 177 map has 4,729 points. These are static geometry comparisons, not runtime benchmarks.
- Preferred research candidate is the 1:50m subset, kept separate and review-only. Do not switch the current map source, copy geometry into runtime data, or add a plugin/dependency.
- Exact next task: extract a review-only 28-feature 1:50m candidate subset and mechanically validate all codes, geometry structures/rings, and point counts. Then document Android benchmark criteria. Do not implement until a separate approval.


## 2026-12-18 — Review-only 28-country candidate is ready for deeper validation
- Candidate: `data/review/country_roster_28_candidates_50m.geojson` (outside runtime paths; not loaded by the game).
- Mechanical checks: 28/28 unique target codes, zero overlap with current 177-country ISO3 set, 73 closed rings, 798 valid finite coordinates within geographic bounds.
- Not yet checked: self-intersections/topological validity, small-island visual legibility, or Android performance.
- Current `scripts/main.gd` loads only `data/world_countries.geojson`, caches shapes, and culls draw calls by screen bounds. Do not alter that runtime path for this review.
- Next exact task: deeper geometry/topology validation and zoom-legibility review of the 28 candidate features. Do not integrate or alter gameplay without a separate approval.


## 2026-12-18 — Candidate geometry checks extended
- The 28-feature 1:50m candidate has 73 closed exterior rings; no ring self-intersections were detected. No holes are present. All exterior rings are clockwise, consistent with the dominant winding in the current 177-country dataset.
- Tiny-country visibility risk: Vatican, Monaco, Nauru, San Marino, and Liechtenstein have very small geographic extents and may require a future zoom-aware marker/inset policy to remain visible/selectable. Do not distort geometry or change UI without approval.
- Not a full GIS certification: cross-feature overlap, Godot visual rendering/tap testing, and Android performance remain unverified.
- Next exact task: review visual legibility and selection behavior at representative zoom levels, while keeping all candidate geometry outside runtime paths.


## 2026-12-18 — Small-country visibility and candidate schema findings
- Current map zoom is clamped to 0.65–4.0. Country taps require point-in-polygon; there is no minimum hit area or nearest-country assistance.
- At 846×411 viewport, max-zoom polygon bounds for microstates remain subpixel: Vatican ~0.10×0.07 px; Tuvalu ~0.18×0.58 px; Monaco ~0.51×0.33 px; Nauru ~0.43×0.52 px; San Marino ~0.99×0.80 px; Liechtenstein ~1.10×1.79 px. These are geometry-bound estimates, not rendered measurements.
- Future UI should keep geography undistorted and consider a zoom-aware inset/marker or searchable country list. Do not implement UI changes without approval.
- Schema compatibility issue: current loader reads `name`, `iso3`, `continent`, while candidate source properties are `ADMIN`, `ADM0_A3`, `CONTINENT`. A normalized review-only schema/mapping is required before integration.
- Candidate still not loaded by the game; no code/UI/data runtime changes. Next: prepare a normalization and small-country selection design proposal with explicit test cases, still review-only.


## 2026-12-18 — Normalization and small-country design proposal
- Read `data/review/COUNTRY_ROSTER_NORMALIZATION_AND_SELECTION_PROPOSAL.md` before any future implementation.
- Required schema mapping for an eventual normalized dataset: Natural Earth `ADMIN` → project `name`; `ADM0_A3` → `iso3`; `CONTINENT` → `continent`. Do not load raw candidate directly.
- 25/28 source label points fall inside their geometry; VAT, STP, and VCT do not. Do not use raw label points as hit markers without manual verification.
- Small-country UI direction: preserve actual geometry, provide searchable country access, and consider zoom-aware separated markers/insets. Never silently choose between nearby countries.
- No runtime code/data/UI change. Next: review cross-feature overlaps and antimeridian cases; keep candidate review-only.


## 2026-12-18 — Important 1:50m vs 1:110m border-scale warning
- Source label points for VAT and SMR fall inside current Italy geometry; AND falls inside current France; LIE falls inside both current Austria and Switzerland. This is a point-level warning, not a full polygon overlap result.
- Current country selection checks existing shapes in dataset order. If coarse neighbor geometry covers a new microstate, the old neighbor may be selected first. Do not append candidates without polygon-level neighbor-border checks and selection-order tests.
- Next exact task: analyze candidate polygons against neighboring current map polygons for VAT, SMR, AND, LIE; keep all data review-only.


## 2026-12-18 — Mixed-scale neighbor analysis result
- Quantified current 1:110m overlaps with 1:50m microstates (40×40 interior sampling): VAT–ITA 100%, SMR–ITA 100%, AND–FRA 59.4%, LIE–CHE 100%, LIE–AUT 45.5%. No other new country had sampled overlap in the broader 30×30 screening.
- Added review-only same-scale neighbor data: `data/review/country_roster_4_neighbors_50m_candidates.geojson` (ITA/FRA/AUT/CHE, 1,890 points). Against same-scale neighbors, all five pair checks returned zero sampled candidate-interior points inside the neighbor.
- A coordinated 1:50m replacement of these four neighbors plus the 28 new countries estimates 7,308 points total vs 4,729 current (+54.5%). Geometry size only; no FPS/RAM data yet.
- Next: formal topology/shared-boundary validation of the 32-feature candidate package and assess whether the 54.5% point increase is acceptable via Android profiling. Do not import or change runtime.


## 2026-12-18 — Full-map 1:50m feasibility result
- Read `data/review/COUNTRY_ROSTER_205_FULL_50M_FEASIBILITY.md` before resuming this line of work.
- Natural Earth 1:50m pinned source has all 205 requested IDs (current 177 + target 28); 98,705 positions / 1,535 polygons / 1,547 rings. Structural validation passed.
- Current runtime map has 4,729 positions. Raw full 50m roster is 20.87× points and estimated compact normalized JSON 17.6× current file size. Do not integrate raw 50m.
- Mixing only four 50m neighbors with remaining 1:110m map still has sampled overlap with DEU/BEL/LUX/BRA/SVN/CZE. Globally consistent map requires coordinated all-country treatment.
- Next: prepare simplification acceptance criteria and inspect offline Mapshaper workflow. No tool installation, runtime code/data changes, or dependencies without approval.


## 2026-12-18 — 32-feature coordinated 1:50m package validated (review-only)
- Revalidated the 28 new-country candidate and 4 same-scale neighbor replacement candidate files against the current 177-feature runtime roster.
- The 28 new-country features have 28 unique codes and names, with no collision against current runtime ISO3 values. The four replacement features are exactly CHE/ITA/FRA/AUT, all already present in the current map.
- Across all 32 features: Polygon/MultiPolygon only; 95 rings, all closed; all coordinate positions finite and within longitude/latitude bounds; no empty geometries or missing names/codes. Coordinate total: 2,688 (798 new-country + 1,890 neighbor replacement).
- Exact shared edge segments found for targeted pairs: VAT–ITA 5, SMR–ITA 6, AND–FRA 8, LIE–AUT 9, LIE–CHE 5. This supports compatibility for these specific shared borders but is not full GIS topology certification.
- Created normalized review-only package: data/review/country_roster_32_candidates_50m_review_only.geojson. It contains 32 features with name/iso3/continent, candidate role, source scale, and REVIEW_ONLY_NOT_RUNTIME_DATA status.
- Runtime map, scripts, UI, gameplay, dependencies, and workflows remain unchanged. No Android performance benchmark has been run. Estimated coordinated map geometry is 7,308 points (+54.5% versus 4,729), not an FPS/RAM measurement.
- Next: prepare a repeatable Android baseline-versus-candidate profiling checklist and inspect the existing manual build workflow. Do not import or switch runtime geometry without separate explicit approval.


## 2026-12-18 — Simplification acceptance checklist
- Read `data/review/COUNTRY_ROSTER_SIMPLIFICATION_ACCEPTANCE_CHECKLIST.md` before any map-data simplification work.
- Official Mapshaper caveats: topology is detected from exact shared coordinates; cleaning may alter gaps/overlaps; simplification can introduce intersections; `keep-shapes` does not guarantee every multipart island survives.
- If approved, process all 205 countries together into separate 50% / 25% / 10% retention review candidates; preserve source and test all island parts, borders, geometry validity, runtime selection, and Android performance.
- No Mapshaper run or install, no data/code/runtime/CI changes. Do not run simplification without explicit approval.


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

## Latest handoff — overlay test failure isolation (2026-12-18)
- Godot validation run #433 failed only at the new performance overlay test; preceding 11 steps passed.
- Diagnosis: test instantiated the full main map node and inspected its overlay during SceneTree initialization, before relying on the ready lifecycle. It also unnecessarily loaded and drew the map, which emitted three invalid-polygon renderer messages.
- Test-only correction committed as `7be5cd0de14b429e2448b2c6bd29afc7306b1b5e`: defer test body and invoke `_create_performance_overlay()` on an unattached main node. No runtime code, map data, workflow triggers, or dependencies changed.
- The corrected test has not been run yet. Exact next task: user manually starts one Godot project validation run. Inspect whether overlay test passes and whether polygon errors disappear. Do not build APK until validation passes; if polygon errors persist in a map-rendering test, investigate separately.

## Latest handoff — run #434 follow-up
- Run #434: project import and tests 1–11 passed; only performance overlay test step 12 failed. Root cause was the test's invalid node-path lookup on an unattached node; overlay factory assigns the Label to `main.performance_overlay`.
- Corrected only `tests/test_performance_overlay.gd` in commit `9a28d7a43cacbaea80b4aa52f190cff47c0384e8` to check that direct reference and its text. No game/runtime/map/workflow trigger/dependency changes.
- Corrected test has not been run. Next action: manually run Godot project validation once. If green, then run Android debug APK workflow. Do not build APK before validation passes.

## Latest handoff — wide-map FPS investigation (2026-12-18)
- User tested APK #16. Reported FPS drop when zooming out; screenshots show zoom 4.00 = 60 FPS, zoom 1.13 = 43 FPS, memory ~27.1 MB, objects ~1,350.
- `scripts/main.gd` draws 288 polygon parts from 177 country features; old renderer submitted one `draw_polyline` call per outer/interior outline. Updated it to batch all outline segments into one `draw_multiline` call while preserving fills and selection logic. This is a targeted, reversible rendering optimization, not a new map architecture.
- Added regression test `tests/test_map_outline_batching.gd` and manual-only workflow step. Code/test/workflow commits: `1185714008d8b554ade5cf69fec9339f643a5368`, `573e6eedccb1397469c2d3cafc65d85f6544b311`, `44f0cc55cc015242cc356a425980816798676bb2`.
- Not yet CI-validated or phone-tested. Exact next action: user manually starts Godot project validation; inspect result. If successful, create a new debug APK and compare FPS at zoom 4.00 and 1.13. Do not claim improvement until measured. Keep APK #16 as known-good baseline.

## 2026-12-18 — Pan-time redraw cost investigation
- User confirmed the latest APK improved wide-zoom idle FPS; the remaining visible slowdown occurs while dragging/panning the map. Latest screenshots show 55 FPS at zoom 4.00 and 36 FPS at zoom 0.65, but the user clarifies that the noticeable drop is during map movement; treat screenshots as indicative, not controlled benchmarks.
- Inspected `scripts/main.gd`: every redraw recomputed `_map_scale()` and `get_viewport_rect()` indirectly inside `_world_to_screen()` for every polygon vertex, hole vertex, outline vertex, and bounds corner. During panning, `camera_offset` changes and `queue_redraw()` triggers this path repeatedly.
- Committed a low-risk optimization: calculate `map_scale` and `map_center` once per `_draw()` and use `_world_to_screen_cached()` for all map vertices/bounds in that draw. No geometry, country data, selection logic, pan input, or visual styling changed.
- Commit: `10e7ad1a8ad1f71a0c7c91323cd1fd396f05e55d`.
- Pending: Godot validation and new APK; do not claim a measured FPS improvement until user compares pan movement on device. Next action: run manual Godot validation; if green, build debug APK and ask only for one short pan test.

## Latest handoff — 2026-12-18 APK #18 pan test
- Latest verified CI: validation #437 (`50336444128`) success; Android debug APK #18 (`50336608590`) success; commit `fd9bfac35b083515cd9a411ba6135654192472c3`.
- User installed APK #18. Observed screenshots: close zoom 4.00 = 60 FPS; world zoom 0.85 while moving = 26 FPS. User says dragging/panning is the main trigger.
- Previous change only hoisted map scale/center calculations out of per-vertex conversion; it did not sufficiently solve the issue. Do not repeat it.
- Inspect `scripts/main.gd::_draw`: every redraw still allocates screen-space point arrays for rings, holes, outlines, and a combined border-segment array. Next approved in-scope task is a draw-ready geometry cache invalidated on zoom/viewport change, with camera pan applied as a translation. Preserve polygon draw order, selected fill, holes, borders, culling, hit testing, and HUD. Verify Godot 4.4.1 CI and consider user's Godot 4.8 runtime. Avoid negative-scale polygon transform unless winding/triangulation is proven safe.
- No geometry-cache code or new APK exists yet. Implement carefully, run validation, then build APK and ask for one pan FPS test. Do not state a performance gain before the user's device test.

## 2026-12-18 — First map-local geometry cache implementation (validation pending)
- Continued from APK #18 pan test. Confirmed latest successful baseline remains validation #437 and Android APK #18 at commit `fd9bfac35b083515cd9a411ba6135654192472c3`; no newer workflow run exists yet.
- Implemented a conservative cache in `scripts/main.gd` (commit `99eafedc9efca3aae8301fdb1e05029381bd44fb`): project outer rings, holes, outer/hole outlines, projected bounds, and per-shape border segments into map-local screen coordinates only when map scale or viewport size changes. During pan, use `draw_set_transform(map_center, 0, Vector2.ONE)` to translate cached geometry; restore identity transform before drawing HUD. Selection fill remains dynamic; visible-shape culling and draw order remain in place.
- Added `tests/test_map_geometry_cache.gd` (commit `21a7e0e552873b83bc5ed32df1a61da026e5c4cb`) covering projected rings, positive projected bounds, hole projection, cached border segment count, pan independence, and scale rebuild.
- Added the test to `.github/workflows/godot-validation.yml` (commit `67c99be4d456ad35127babce8dd13946689a749c`). Workflow remains manual-only. No Godot runtime is available in this chat and GitHub tools expose no workflow-dispatch action, so the new code/test have NOT been executed yet. Do not build APK or claim FPS improvement until validation succeeds.
- Next: user manually starts `Godot project validation` once. Inspect its result and fix any parse/runtime/test failure. Only after green validation should Android debug APK be built; then request one comparable pan test. Do not repeat the earlier per-draw transform-hoisting optimization.


## Latest handoff — geometry cache validation is green (2026-12-18)
- Current validated commit: 8e08628f5eb76902eaf3594903f45f855e57e938.
- Godot validation run #439 (50338659752) completed successfully. All 16 validation/test steps passed.
- Run #438 failed only because the new cache test expected 12 cached outline points; the correct fixture count is 14. The test expectation was corrected; no game code change was needed to fix that failure.
- The map-local projected geometry cache is now CI-validated, but Android pan FPS and on-device rendering are not yet verified. Do not claim performance improvement.
- Next exact action: run the manual Android debug APK workflow (android-apk.yml) for current main. Inspect its run and artifact. After the user installs it, request one short far-zoom map-pan test and record the FPS. Compare with APK #18's observed ~26 FPS at zoom 0.85 while moving.
- Keep workflows manual-only. Do not change game features, map data, or gameplay; do not repeat the earlier transform-hoisting optimization.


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


## Latest handoff — 2026-12-19 Shapely validator evaluated; dataset run still pending
- Preserve APK #20 and the current 177-country runtime map. The 205-country 1:50m candidate remains review-only.
- Latest full-source structural/exact-edge screen is still the previous evidence: 205 IDs selected, 98,705 coordinate positions, 1,547 rings, and 19,232 exact shared segments with no detected direction/duplication conflicts. This is **not** full GIS topology certification.
- Shapely 2.1.2 / GEOS 3.13.1 is available in the assistant analysis environment and passed a synthetic API smoke test. Shapely is BSD-3-Clause; GEOS is LGPL-2.1. This is an offline QA candidate only, not a Godot dependency.
- The pinned source file was readable through GitHub, but the local analysis container has no outbound network and cannot receive the connector-fetched file. Therefore the 205-country Shapely validity/coverage test has **not** run.
- Mapshaper remains an MPL-2.0 offline simplification candidate; do not use `-clean` to automatically repair political borders, and do not simplify before full topology validation.
- Exact next task: establish an approved way to run Shapely on the pinned source. A dedicated manual-only QA job would add a CI-only dependency and use Actions minutes; obtain user approval before changing workflows. No runtime/data integration or simplification is authorized by this handoff.


## Latest handoff — 2026-12-22 Phase 1 fixes done; province and marker plans await approval
- Branch `fix/phase1-map-render-packaging` (pushed, not merged) contains the three approved technical fixes. `main` is still at `dcd247d`; no PR has been merged.
- Fix 1: three countries rendered without a fill because their reduced rings self-intersect (SAH, TKM) or lost the South-Pole seam (ATA polygon 7). `tools/restore_country_geometry.py` restores exactly those polygons from the pinned 1:110m source. Data 4,729 -> 5,152 coordinate positions; 177 features and IDs unchanged.
- Fix 2: `export_presets.cfg` now has `exclude_filter="data/review/*"`, so the three review-only candidate files are no longer packaged into the APK. Verified in the real APK #21 artifact.
- Fix 3: release builds no longer call `set_process(false)`; diagnostics follow `diagnostics_enabled`, so future time progression and AI ticks will run in exported builds.
- Evidence: 11/11 SceneTree tests pass headless on Godot 4.4.1; main scene 90-frame run prints no errors; `tools/validate_world_data.py` passes and fails on the old data file; Godot validation run #441 and Android APK run #21 both succeeded on the branch.
- The 2026-12-19 GIS blocker is closed: pinned 1:50m Admin-0 205-country subset is 205/205 selected, 0 invalid, `coverage_is_valid` True; pinned 1:10m Admin-1 roster subset is 4,138 provinces, 1 invalid (Brazil/Goiás, known), `coverage_is_valid` True.
- Two proposals are ready and need user decisions before any code: `docs/PROVINCE_SYSTEM_IMPLEMENTATION_PLAN.md` (3-country prototype TUR/NLD/CHE, 122 provinces) and `docs/MICROSTATE_MARKER_SOLUTION.md` (16 markers, geometry-point anchors, marker-first hit-testing).
- Not tested: APK #21 has not been installed on the phone; no province or marker code exists; Android frame time at province zoom is unknown.
- Exact next task: read the four open questions at the end of each proposal, get the user's answers, then either build the marker layer (about 4-5 sessions, touches only `main.gd`) or start the province import tool (about 1-2 sessions) depending on the answer.


## Latest handoff — 2026-12-22 Province prototype ready for the phone test
- Branch `feat/province-prototype` (from the verified Phase 1 branch) implements P1–P7 of `docs/PROVINCE_SYSTEM_IMPLEMENTATION_PLAN.md`. `main` is untouched and PR #1 is still open and unmerged.
- What the prototype does: above zoom 2.0, Turkey, the Netherlands and Switzerland are drawn from 122 simplified provinces instead of the coarse 1:110m fill; tapping a province opens an `İL BİLGİSİ` panel with the Turkish name, parent country, owner and `iso_3166_2` code; `ÜLKE` returns to country mode; `KAYDET`/`YÜKLE` write and read `user://saves/slot1.json`; a debug-only `SAHİP` button cycles the owner of the selected province.
- Data: 122 provinces, 6,879 positions, 277 adjacency pairs, 209 KB. Imported with `coverage_simplify` 0.02° from the pinned Admin-1 source; `tools/validate_provinces.py` passes 3,589 checks; the import is deterministic.
- Measured locally: index load 1.1 ms; Turkey load+bake 21.6 ms; Netherlands 3.4 ms; Switzerland 5.2 ms; memory +1.6 MB; province draw 0.74 ms/frame for 81 provinces.
- Tests: 15/15 pass headless on Godot 4.4.1, including four new province/game-state tests. CI gained four test steps and a province data assertion in the existing validation workflow. Validation run #443, APK run #22 and lint run #23 all succeeded on the branch; the APK artifact was inspected and contains the province index plus the three country files and no review data.
- Exact next task: the user installs the APK from the province branch, zooms into Turkey, taps provinces, saves, reloads, changes an owner, and reports FPS at country zoom, while panning and at province zoom, plus any visual problem (gaps, wrong colours, wrong names). P9 (scaling to 177 countries) must not start before that report.
- Microstate markers are still a separate, unapproved task (`docs/MICROSTATE_MARKER_SOLUTION.md`).


## Latest handoff — 2026-12-22 Province zoom depth ready for the phone test
- Branch `feat/province-zoom-depth`, stacked on `feat/province-prototype` (PR #2). `main` untouched; nothing merged.
- What changed: province view zooms to 8.0x while the country map keeps 4.0x and the 0.65 minimum; panning is clamped to the world once the world is bigger than the screen, and free panning at the default zoom is untouched; province geometry re-imported at 0.01 deg so the worst border sits 0.58 px from the source at 8x.
- Diagnostics overlay now prints `Zoom: current / ceiling`, which is the number to read on the phone.
- Measured headless: Turkey load+bake 31.9 ms, memory +2.0 MB, draw 1.02 ms/frame at 8x with 81 provinces visible.
- Tests: 16/16 pass; CI validation has a step for the new zoom test. Validation run #444, APK run #23 and lint run #24 succeeded; the APK artifact was inspected and contains the 0.01° province files.
- Exact next task: install the APK from this branch, zoom into Turkey to the very end, and report (a) the FPS shown at country zoom, while panning, at 4x and at 8x, (b) whether panning stops at the map edge instead of drifting into empty space, (c) whether province borders look smooth at 8x or visibly faceted, (d) whether tapping a province still selects the right one at 8x. Only then does P9 (scaling to 177 countries) start.

## Latest handoff — 2026-12-22 Working rules changed, phased plan awaiting approval
- Branch `docs/phased-plan`, stacked on `feat/province-zoom-depth`. `main` untouched. No APK was built for this step and none is expected.
- New rule (approved by the owner): no APK after every small change. Work in small dependency-ordered task groups, run the automated gates for each, and build APKs only at milestone gates M1–M4.
- Read `docs/PHASED_IMPLEMENTATION_PLAN.md` first. It contains the verified inventory, the coverage table against GAME_FEATURES.md, the phase order, the task groups with their gates and file ownership, the two-agent review split, and five decisions that need the owner.
- The five open decisions: (1) phase order A→B→C→D with E1 starting after the province phone test, (2) APK gates M1–M4, (3) Antigravity review-only, (4) Turkish/English string table starting in A3, (5) microstate markers timing.
- Do not start implementation before those decisions are answered. The first task group after approval is A1, `scripts/simulation_clock.gd` plus `tests/test_simulation_clock.gd`, new files only, no APK.
- Standing honesty rule: headless numbers are labelled headless; device FPS and touch are only reported as verified when the owner reports them with a build number.

## Latest handoff — 2026-12-22 A1 simulation clock done, A2 next
- Branch `feat/simulation-clock`, stacked on `docs/phased-plan`. `main` untouched at `dcd247d`. No APK built (milestone policy).
- Implemented: `scripts/simulation_clock.gd` (date, pause, 1x-5x, month/year transitions, stall clamp, save-payload compatibility) and `tests/test_simulation_clock.gd`.
- Evidence: 17/17 headless tests, both validators, 120-frame scene run, all clean. One CI step added.
- Deliberate decision to keep: day granularity, no hours. Progress stored as a day fraction so speed changes cannot convert time already spent.
- Not done on purpose: no scene or HUD wiring, so the game does not show a date yet. That is B1.
- Exact next task: A2 — `scripts/country_state.gd` + `data/countries_state.json` + `tools/validate_country_state.py` + `tests/test_country_state.gd`. Every roster country present, numeric ranges enforced, unknown fields rejected, no APK.

## Latest handoff — 2026-12-22 A1 review round 1 fixed, re-review requested
- Branch `feat/simulation-clock`, PR #5. `main` untouched. No APK (milestone policy).
- Antigravity's CHANGES REQUESTED findings are all addressed: pause keeps the partial day, `apply_dict` derives `elapsed_days` and rejects bad types, `advance` guards non-finite input and listener re-entrancy, the stall clamp is in days, `set_date` rejects pre-start dates and keeps the counter consistent.
- `game_state.gd` was deliberately not touched: the day clamp and the missing `speed`/`paused`/`start` fields are an A3 task, noted in the clock's docstring.
- Evidence: 17/17 tests, world and province validators, 120-frame scene, `gdlint` clean for both A1 files.
- Merge-order caution: this commit appends to `PROGRESS.md`, `CURRENT_STATE.md` and `CONTINUE_HERE.md`, which later branches also append to. Expect a trivial end-of-file conflict if #5 is merged after #6/#7; resolve by keeping both appended sections.
- Next: re-review, then A3 — save schema v2 with a migration from v1, autosave hook, and the TR/EN string table.

## Latest handoff — 2026-12-22 A1 self-check pass 2, ready for Antigravity
- Branch `feat/simulation-clock`, PR #5, still draft. `main` untouched. No APK.
- Two gaps closed beyond review round 1: the partial day is now saved (`day_progress`) so save/load cannot freeze the calendar, and fractional or textual date fields are rejected instead of silently truncated.
- If a review asks about the save format: `to_dict()` gained one key, `apply_dict()` accepts payloads without it, so no migration is needed and the `game_state.game_date` shape is unchanged.
- Evidence: 17/17 suites, 20 clock sections, 88 assertions, validators OK, 120-frame scene clean, `gdlint` clean for A1 files. Regression shown by running the new test against the previous clock: `the partial day survives the save (0.0)`.
- Next: Antigravity re-review of #5, then A3 — save schema v2 with a v1 migration, the autosave hook that persists `SimulationClock.to_dict()`, and the TR/EN string table.

## Latest handoff — 2026-12-23 A1 audit pass 3, waiting on a real second review
- Read `docs/AI_TEAM_AUTOMATION_PLAN.md` for the automation proposal and this file's A1 sections for the clock history.
- PR #5 head is the commit that adds the two verification tests; the clock itself is unchanged since `747c468`. `main` is still `dcd247d`.
- Important: GitHub has **no second Antigravity review**. Do not treat a repeated findings list as a new review; check `/pulls/5/reviews` first, then audit the code and only add what is genuinely missing.
- If a real second review arrives, map each finding to a file and line, fix only A1-scope items, and reply with a per-finding table plus regression evidence.
- A3 is next after approval: save schema v2 with a v1 migration, the autosave hook that persists `SimulationClock.to_dict()`, and the TR/EN string table. The `game_state` day clamp and the missing `speed`/`paused`/`start` fields belong to that work, not to A1.
