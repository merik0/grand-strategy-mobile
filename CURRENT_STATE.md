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
- Official Godot 4.4 DisplayServer docs show `get_display_safe_area() const` (no parameters), returning `Rect2i`. Headless mode disables display/window management and returns dummy values. `scripts/main.gd` now calls `DisplayServer.get_display_safe_area()` without arguments (commit `1b2fb17`), as explicitly approved by the user; the CI target remains Godot 4.4.1.
- Local Godot 4.4.1 reproduction is unverified: no Godot executable is installed in this working environment. No test run has been claimed as passed.
- Latest inspected Actions runs for commit `278b8db9c8ecd0fb2b0f51b776fcf46ae52a68f3`: GDScript advisory lint run `48973321452` (run 19) and Godot validation run `48973321508` (run 428) are both `queued`; neither has a result yet. Do not infer queue cause. This confirms that timeout/concurrency changes do not, by themselves, prove the historic scheduling queue is fixed.


- Follow-up after safe-area fix (2026-12-12): workflow runs for code commit `1b2fb176a9c6023b4c65d50628adcc99d8718475` were advisory lint `48973554059` (run 20) and Godot validation `48973554024` (run 429). Run 429 was later canceled when a newer same-ref run superseded it; lint run 20 remained queued at the latest inspection. A docs-only state commit does not trigger validation because Markdown paths are ignored.
- Re-reviewed all seven test files and `tests/test_check.gd`: each test uses the helper, none retain `assert()`; helper emits `push_error` then `SceneTree.quit(1)`. Source review confirms map interaction rectangle begins at top HUD bottom and ends at bottom HUD top; `Rect2.has_point` includes its top edge and excludes its bottom edge. The prior map test's top-edge expectation was incorrect. The bottom HUD position is computed as `viewport.y - bottom_height - bottom_margin`, so the original test's strict floating-point equality was fragile; the updated approximate-equality assertion preserves the same boundary condition. These are source-level findings only; runtime reproduction remains unverified.

## Decisions in force
- Scope is limited to `GAME_FEATURES.md`; implementation is authorized only within that approved scope.
- Canonical country/province ID schema: `COUNTRY_PROVINCE_SCHEMA.md`; `docs/PROVINCE_DATA_SCHEMA.md` is superseded.
- Admin-1 province data remains a research/validation gate; no province geometry has been imported.
- CI validation target is Godot 4.4.1. User editor was reported as 4.8.stable, but exact version is unverified. Do not change engine/CI versions without user approval.
- Handheld orientation is currently configured as sensor landscape (`4`), not `6`.
- `project.godot` and CI engine version remain unchanged; safe-area API call is now parameterless.

## Next tasks
1. Check new Actions runs triggered by the safe-area API fix and report only completed results.
2. Reproduce tests with exact Godot 4.4.1. Until then, all local engine results remain unverified.
3. Check whether earlier queued Actions runs were canceled by same-ref concurrency; do not claim the historical scheduling queue cause is fixed without evidence.
4. Profile FPS/RAM on Android, then continue Admin-1 validation gates only in approved roadmap order.

## Document map
- Scope: `GAME_FEATURES.md`. Plan: `ROADMAP.md`. Stack and rules: `TECH_STACK.md`, `MASTER_PROJECT_RULES.md`, `AI_SESSION_PROTOCOL.md`.
- Data/licensing: `ASSET_SOURCES.md`, `COUNTRY_PROVINCE_SCHEMA.md`. Research: `RESEARCH_SOURCES.md`. History: `PROGRESS.md`, `SESSION_SUMMARY.md`, `CONTINUE_HERE.md`.
- Advisory GDScript lint workflow: `.github/workflows/gdscript-lint.yml`; pinned `gdtoolkit==4.5.0`, `gdlint scripts tests`, `continue-on-error: true`, no Godot install, `gdformat`, or auto-format. `.gdlintrc` max-line-length is 120.
- Godot validation workflow: `.github/workflows/godot-validation.yml`; now has 10-minute job timeout and same-ref concurrency cancellation. Workflow still targets Godot 4.4.1.

- CI queue follow-up (2026-12-12): added the same workflow/ref concurrency group with `cancel-in-progress: true` to `.github/workflows/gdscript-lint.yml` (commit `432ba97`). This complements the existing Godot validation workflow setting and prevents superseded advisory lint runs on the same ref from accumulating. The GitHub Actions scheduling/runner-capacity root cause remains unverified; do not report CI as passing until a run completes.

- Latest Actions check after lint concurrency change (2026-12-12): commit `432ba977ca80c67da2ecd63e017d3ce9cf7c91ef` triggered Godot validation run 430 (`48974037987`) and advisory lint run 21 (`48974038014`). Workflow status for run 430 is `pending`, but its `validate` job is still `queued`; lint run 21's `gdlint` job is also `queued`. No job has started and neither workflow has a conclusion. Runs 428 and 429 are now `cancelled` by newer same-ref runs. This demonstrates superseded Godot runs are being canceled, but does not establish why GitHub has not scheduled queued jobs.

- Queue diagnosis follow-up (2026-12-12): latest API inspection still shows Godot run 430 (`48974037987`) as `pending` with its `validate` job `queued`, and lint run 21 (`48974038014`) as `queued` with its `gdlint` job `queued`; no runner has started either job. GitHub's public status page currently reports Actions operational, so there is no public active incident explaining this snapshot. GitHub documentation says hosted-runner jobs queue when the plan's concurrent-job maximum is reached; this is a plausible cause, not confirmed for this repository. The repository owner can verify capacity at Settings → Actions → Runners → GitHub-hosted runners → All jobs usage (active jobs vs maximum). Workflow timeout cannot limit time spent waiting for a runner.

- CI follow-up (2026-12-12): latest Actions API still reports Godot validation run 430 (`48974037987`) as `pending`/job `queued`, and lint run 21 (`48974038014`) as `queued`/job `queued`; no steps or logs exist because no runner has started. Lint workflow now has workflow-level concurrency (`${{ github.workflow }}-${{ github.ref }}` with `cancel-in-progress: true`). Older lint runs (e.g. #1–#20) were created before this setting existed and therefore are not retroactively governed by it; do not assume they will be canceled. Newer runs created under the setting should supersede pending runs in the same group. GitHub-hosted runner usage/capacity is not exposed by the repository Runners page (that page lists self-hosted runners only), and available GitHub connector actions do not expose account-level Actions billing/concurrency usage. Root cause remains unverified; no code change made during this check.

- Queue snapshot (2026-12-12, latest API check): among the newest 100 repository workflow runs, 79 are `queued`, 1 is `pending`, 20 are `completed`, and 0 are `in_progress`. The latest Godot validation run 430 (`48974037987`) still has its `validate` job queued; advisory lint run 21 (`48974038014`) still has its `gdlint` job queued. No runner logs or conclusions exist. This broad backlog with no active repository runs is stronger evidence of a scheduling/capacity queue than a test hang, but it still does not identify the account-level cause. Do not change tests or game code based on this queue-only evidence. GitHub's current documentation says the GitHub-hosted runners entry (when shown) exposes both Active jobs and All jobs usage; the self-hosted runner list alone is not the hosted-runner capacity view. See https://docs.github.com/en/actions/how-tos/manage-runners/github-hosted-runners/view-current-jobs and https://docs.github.com/en/actions/reference/limits.

- User checked repository Settings → Actions → General → Actions permissions (2026-12-12): “Allow all actions and reusable workflows” is selected; Actions are not disabled. This rules out the repository Actions-permissions toggle as the cause of queued runs. The repository Runners page only showed the self-hosted runner section with no self-hosted runners configured; user did not create one.
- Current Actions diagnosis: both Godot validation run 430 and advisory lint run 21 remain queued at the job level; no runner logs exist. The repository's Godot workflow uses `runs-on: ubuntu-latest`, so it requests a GitHub-hosted standard runner. GitHub's current limits documentation lists 20 total concurrent standard GitHub-hosted jobs for the Free plan. This limit is account-wide, so jobs from other repositories may consume slots. This is a plausible explanation, not confirmed: account-wide active-job usage has not been observed. Do not ask the user to create a self-hosted runner or change Actions permissions.
