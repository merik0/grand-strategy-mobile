# Current State (read this first)
Last updated: 2026-12-12 by ChatGPT. Keep this file under ~100 lines. Update it at the end of every session. History stays in PROGRESS.md, SESSION_SUMMARY.md, ROADMAP.md and RESEARCH_SOURCES.md; those are logs, not instructions.

## What exists
- Godot 4.x / GDScript, Android-first landscape 2D world-country map prototype.
- 177 reduced Natural Earth 1:110m country features in `data/world_countries.geojson`.
- Country polygon rendering, tap selection, one-finger pan, two-finger pinch zoom, and on-screen zoom controls are present in code.
- Native Control-based country information panel (country name, ISO3, continent) and title/zoom HUD exist in `scripts/country_info_panel.gd` and `scripts/mobile_hud_controls.gd`; shared layout/theme helpers are in `scripts/ui_layout.gd` and `scripts/ui_theme.gd`.
- This is not yet a playable strategy game: province map, simulation, AI, diplomacy, economy, and save/load are not implemented.

## Verified vs unverified
- Android screenshot supplied 2026-12-12: world map and country information panel are visible; Turkey is highlighted/selected; on-screen zoom controls are visible. User confirms zoom-in and zoom-out work. Exact one-tap x1.2 step, pan 1:1, jitter-tap selection, pinch behavior, FPS/RAM, and debugger warnings remain unverified.
- Repository verification: GeoJSON parses as a FeatureCollection with 177 features.
- `project.godot`: landscape sensor orientation is set to `4`; `emulate_mouse_from_touch=false`.
- `scripts/main.gd`: touch input is handled directly; tap-movement threshold is 12 px multiplied by UI scale; viewport resize is connected to redraw; map-scale locals use `map_scale` in the reviewed coordinate/draw functions.
- User-reported: main scene opened in Godot 4.8.stable on 2026-12-11. Exact editor About-screen version string is unverified.
- Android device verification remains unverified: layout, native HUD, Turkish glyphs (İ Ş Ğ − •), tap reliability, pinch behavior, FPS/RAM.
- CI recheck (2026-12-12): the 10 newest Actions runs are all `queued`; none is completed. Latest run `48968864064` (run 407) targets commit `5da5e8826951e662ab03c9a60f792b57178d3c54`, not current `main` HEAD `512614ac88ec3fe6960db07b4be9e280cf13ccd1`. Current HEAD is a state-documentation update; no passing CI result for current HEAD is available.

## Decisions in force
- Scope is limited to `GAME_FEATURES.md`; implementation is authorized only within that approved scope.
- Canonical country/province ID schema: `COUNTRY_PROVINCE_SCHEMA.md`; `docs/PROVINCE_DATA_SCHEMA.md` is superseded.
- Admin-1 province data remains a research/validation gate; no province geometry has been imported.
- CI validation target is Godot 4.4.1. User editor was reported as 4.8.stable; do not change engine/CI versions without checking the exact editor version and approval.
- Handheld orientation is currently configured as sensor landscape (`4`), not `6`.

- Android screenshot received (2026-12-12): world map, HUD, country info panel and zoom +/- controls are visible; user reports zoom-in and zoom-out work. This verifies only the user's reported basic zoom functionality and visible layout in this screenshot. Exact x1.2-per-tap behavior, pan, country tap reliability, pinch behavior, Turkish glyph rendering, FPS/RAM and debugger output remain unverified.

## Next tasks
1. Check the queued GitHub Actions runs and determine whether a run validates the current HEAD.
2. User checks the native HUD and map layout on the Android phone; record results without treating CI as device testing.
3. Profile FPS/RAM on the phone, both world view and zoomed view.
4. Continue the Admin-1 validation gates and Milestone 2 planning only in the order approved by the user.

## Document map
- Scope: `GAME_FEATURES.md`. Plan: `ROADMAP.md`. Stack and rules: `TECH_STACK.md`, `MASTER_PROJECT_RULES.md`, `AI_SESSION_PROTOCOL.md`.
- Data/licensing: `ASSET_SOURCES.md`, `COUNTRY_PROVINCE_SCHEMA.md`. Research: `RESEARCH_SOURCES.md`. History: `PROGRESS.md`, `SESSION_SUMMARY.md`, `CONTINUE_HERE.md`.
