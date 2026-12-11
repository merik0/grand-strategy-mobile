# Roadmap

## Current phase gate — RESEARCH ONLY
The roadmap below records approved future implementation milestones; it is **not** permission to start them now. The active phase is research/preparation only under MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md. Continue the exact research task in PROGRESS.md and RESEARCH_SOURCES.md. No code, scene, project setting, plugin, asset, gameplay, or architecture changes until the user explicitly authorizes implementation.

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
- [ ] Define stable country/province data schema.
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


## AUTHORITATIVE CURRENT PHASE — IMPLEMENTATION AUTHORIZED (2026-12-11)
The user authorized continuation of the existing approved roadmap. This supersedes the earlier research-only gate at the top of this file. Continue Milestone 0/1 only as appropriate; no unapproved scope expansion, major architecture change, paid asset, or unverified dependency. GitHub freshness protocol is mandatory; see MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md.
