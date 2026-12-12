# Current State (read this first)
Last updated: 2026-12-12 by ChatGPT. Keep this file under ~100 lines. Update it at the end of every session. History stays in PROGRESS.md, SESSION_SUMMARY.md, ROADMAP.md and RESEARCH_SOURCES.md; those are logs, not instructions.

## What exists
- Godot 4.x / GDScript, Android-first landscape 2D world-country map prototype.
- 177 reduced Natural Earth 1:110m country features in `data/world_countries.geojson`.
- Country polygon rendering, tap selection, one-finger pan, two-finger pinch zoom, and on-screen zoom controls are present in code.
- Native Control-based country information panel (country name, ISO3, continent) and title/zoom HUD exist in `scripts/country_info_panel.gd` and `scripts/mobile_hud_controls.gd`; shared layout/theme helpers are in `scripts/ui_layout.gd` and `scripts/ui_theme.gd`.
- This is not yet a playable strategy game: province map, simulation, AI, diplomacy, economy, and save/load are not implemented.

## Verified vs unverified
- Android checks reported by user (2026-12-12): latest screenshot visibly confirms world map, selected Turkey, top title bar, zoom controls and country information panel. User confirms zoom-in/out work, one-finger map dragging works, two-finger pinch zoom works, and tapping another country updates selection/info. FPS/RAM and debugger warnings remain unverified.
- Repository verification: GeoJSON parses as a FeatureCollection with 177 features.
- `project.godot`: landscape sensor orientation is set to `4`; `emulate_mouse_from_touch=false`.
- User-reported: main scene opened in Godot 4.8.stable on 2026-12-11. Exact editor About-screen version string is unverified.
- CI hang investigation (2026-12-12): the Godot validation job now has `timeout-minutes: 10`; workflow-level concurrency group is `${{ github.workflow }}-${{ github.ref }}` with `cancel-in-progress: true`. This bounds a stuck run and cancels superseded runs on the same ref; it does not explain why the historical queued runs were not scheduled.
- Test failure handling: added `tests/test_check.gd` (`push_error` + `SceneTree.quit(1)`) and converted all seven current GDScript tests to use it instead of `assert()`. Main-map tests now use runtime `load()` and check null/instantiability before constructing the map, so a script-load failure should terminate as a failed test instead of proceeding to `new()`. Test assertions/conditions have not been removed.
- UI test diagnosis from source and Godot 4.4 docs: `Rect2.has_point()` excludes right/bottom edges, but includes the top edge; the original map-interaction test incorrectly expected the top boundary to be excluded. Updated the test to expect top inclusion and bottom exclusion. This is a test expectation error, not evidence of a headless-display safe-area issue.
- UI layout test: original bottom-panel bound compared two mathematically equivalent floating-point calculations using strict `<=`. Updated this check to accept approximate equality with `is_equal_approx`; this is a floating-point precision correction, not a relaxed layout limit. Exact original failure reproduced under Godot 4.4.1 remains unverified.
- Official Godot 4.4 DisplayServer docs show `get_display_safe_area() const` (no parameters), returning `Rect2i`. Headless mode disables display/window management and returns dummy values. Current `scripts/main.gd` still calls `get_display_safe_area(DisplayServer.SCREEN_OF_MAIN_WINDOW)`; this remains an identified compatibility issue and is deliberately unchanged pending user approval.
- Local Godot 4.4.1 reproduction is unverified: no Godot executable is installed in this working environment. No test run has been claimed as passed.
- Latest inspected Actions runs for commit `278b8db9c8ecd0fb2b0f51b776fcf46ae52a68f3`: GDScript advisory lint run `48973321452` (run 19) and Godot validation run `48973321508` (run 428) are both `queued`; neither has a result yet. Do not infer queue cause. This confirms that timeout/concurrency changes do not, by themselves, prove the historic scheduling queue is fixed.

## Decisions in force
- Scope is limited to `GAME_FEATURES.md`; implementation is authorized only within that approved scope.
- Canonical country/province ID schema: `COUNTRY_PROVINCE_SCHEMA.md`; `docs/PROVINCE_DATA_SCHEMA.md` is superseded.
- Admin-1 province data remains a research/validation gate; no province geometry has been imported.
- CI validation target is Godot 4.4.1. User editor was reported as 4.8.stable, but exact version is unverified. Do not change engine/CI versions without user approval.
- Handheld orientation is currently configured as sensor landscape (`4`), not `6`.
- No change has been made to `scripts/main.gd` or `project.godot` for the safe-area API issue.

## Next tasks
1. Await user decision on safe-area compatibility: (A) change the call to parameterless `DisplayServer.get_display_safe_area()` to retain Godot 4.4.1 CI, or (B) change CI engine version after confirming target editor/runtime compatibility. Do not implement either without approval.
2. Once approved, update `scripts/main.gd` or CI version in a separate small commit, then run the workflow.
3. Check the two current queued Actions runs and any new run; report actual result only after completion.
4. Reproduce tests with exact Godot 4.4.1. Until then, all local engine results remain unverified.
5. Profile FPS/RAM on Android, then continue Admin-1 validation gates only in approved roadmap order.

## Document map
- Scope: `GAME_FEATURES.md`. Plan: `ROADMAP.md`. Stack and rules: `TECH_STACK.md`, `MASTER_PROJECT_RULES.md`, `AI_SESSION_PROTOCOL.md`.
- Data/licensing: `ASSET_SOURCES.md`, `COUNTRY_PROVINCE_SCHEMA.md`. Research: `RESEARCH_SOURCES.md`. History: `PROGRESS.md`, `SESSION_SUMMARY.md`, `CONTINUE_HERE.md`.
- Advisory GDScript lint workflow: `.github/workflows/gdscript-lint.yml`; pinned `gdtoolkit==4.5.0`, `gdlint scripts tests`, `continue-on-error: true`, no Godot install, `gdformat`, or auto-format. `.gdlintrc` max-line-length is 120.
- Godot validation workflow: `.github/workflows/godot-validation.yml`; now has 10-minute job timeout and same-ref concurrency cancellation. Workflow still targets Godot 4.4.1.
