# Current State (read this first)
Last updated: 2026-12-12 by ChatGPT. Keep this file under ~100 lines. Update it at the end of every session. History stays in PROGRESS.md, SESSION_SUMMARY.md, ROADMAP.md and RESEARCH_SOURCES.md; those are logs, not instructions.

## What exists
- Godot 4.x / GDScript, Android-first landscape 2D world-country map prototype.
- 177 reduced Natural Earth 1:110m country features in `data/world_countries.geojson`.
- Country polygon rendering, tap selection, one-finger pan, two-finger pinch zoom, and on-screen zoom controls are present in code.
- Native Control-based country information panel (country name, ISO3, continent) and title/zoom HUD exist in `scripts/country_info_panel.gd` and `scripts/mobile_hud_controls.gd`; shared layout/theme helpers are in `scripts/ui_layout.gd` and `scripts/ui_theme.gd`.
- This is not yet a playable strategy game: province map, simulation, AI, diplomacy, economy, and save/load are not implemented.

## Verified vs unverified
- Android checks reported by user (2026-12-12): latest screenshot visibly confirms world map, selected Turkey, top title bar, zoom controls and country information panel. User confirms zoom-in/out work, one-finger map dragging works, two-finger pinch zoom works, and tapping another country updates selection/info. Exact one-tap x1.2 step, 1:1 pan ratio, jitter-tap threshold behavior, Turkish glyph rendering, FPS/RAM and debugger warnings remain unverified.
- Repository verification: GeoJSON parses as a FeatureCollection with 177 features.
- `project.godot`: landscape sensor orientation is set to `4`; `emulate_mouse_from_touch=false`.
- `scripts/main.gd`: touch input is handled directly; tap-movement threshold is 12 px multiplied by UI scale; viewport resize is connected to redraw; map-scale locals use `map_scale` in the reviewed coordinate/draw functions.
- User-reported: main scene opened in Godot 4.8.stable on 2026-12-11. Exact editor About-screen version string is unverified.
- Remaining Android verification: exact zoom step, pan movement ratio, light-finger-jitter tap threshold, Turkish glyphs (İ Ş Ğ − •), FPS/RAM and debugger warnings. Basic pan, pinch and country selection are user-reported working.
- CI inspection (2026-12-12): `.github/workflows/godot-validation.yml` has no `concurrency` or `timeout-minutes`. Actions API returned 50/410 runs, all 50 queued; inspected `validate` job is queued. Queue cause is unknown; runner/capacity limits, service scheduling and push volume cannot be distinguished from available evidence. Do not claim a cause or apply concurrency without approval.

## Decisions in force
- Scope is limited to `GAME_FEATURES.md`; implementation is authorized only within that approved scope.
- Canonical country/province ID schema: `COUNTRY_PROVINCE_SCHEMA.md`; `docs/PROVINCE_DATA_SCHEMA.md` is superseded.
- Admin-1 province data remains a research/validation gate; no province geometry has been imported.
- CI validation target is Godot 4.4.1. User editor was reported as 4.8.stable; do not change engine/CI versions without checking the exact editor version and approval.
- Handheld orientation is currently configured as sensor landscape (`4`), not `6`.

- Code-quality research note added to `RESEARCH_SOURCES.md` (2026-12-12). gdtoolkit 4.5.0, gdUnit4, GUT and gdmutant versions/licenses/compatibility are documented with unverified items called out. Another AI's local gdtoolkit parse/lint/format results are recorded as unverified, not reproduced here.

## Next tasks
1. Check the queued GitHub Actions runs and determine whether a run validates the current HEAD.
2. User checks the native HUD and map layout on the Android phone; record results without treating CI as device testing.
3. Profile FPS/RAM on the phone, both world view and zoomed view.
4. Continue the Admin-1 validation gates and Milestone 2 planning only in the order approved by the user.

## Document map
- Scope: `GAME_FEATURES.md`. Plan: `ROADMAP.md`. Stack and rules: `TECH_STACK.md`, `MASTER_PROJECT_RULES.md`, `AI_SESSION_PROTOCOL.md`.
- Data/licensing: `ASSET_SOURCES.md`, `COUNTRY_PROVINCE_SCHEMA.md`. Research: `RESEARCH_SOURCES.md`. History: `PROGRESS.md`, `SESSION_SUMMARY.md`, `CONTINUE_HERE.md`.
- Advisory GDScript lint workflow added with user approval: `.github/workflows/gdscript-lint.yml`; installs pinned `gdtoolkit==4.5.0` with Python only and runs `gdlint scripts tests`. Job uses `continue-on-error: true`; no Godot install, `gdformat`, auto-format, or game-code changes. Existing `.gdlintrc` sets `max-line-length: 120`.
- Workflow commit: `1e2380c054fc18cb9a062de41cec0d769db30432`. Rechecked 2026-12-12 15:10 +03: advisory lint run `48971128032` (run 1) remains `queued`; its `gdlint` job is queued, so no lint result exists yet. Godot validation run `48971128019` for the same commit also remains `queued` (`validate` job queued). Both runs target commit `1e2380c054fc18cb9a062de41cec0d769db30432`; current `main` HEAD is documentation-only commit `e14f450f1767c0f775da11c04cf88cb85d8b2415`. These runs do not validate the current HEAD; do not report either as passed.
