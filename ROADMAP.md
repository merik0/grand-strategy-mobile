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
- [ ] Verify landscape orientation, map layout, and all map controls in Godot on the Android device.
- [ ] Improve map projection, edge cases, and small-screen layout based on tests.
- [x] Define stable country/province data schema.
- [ ] Add province/state-level geometry suitable for gameplay.
- [ ] Profile memory and frame time on target Android hardware.

## Milestone 2 — Playable strategic slice
- [ ] Country selection and country overview panel.
- [ ] Pause and time progression.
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
