# Current State (read this first)
Last updated: 2026-12-18 by ChatGPT. Keep this file under ~100 lines. Update it at the end of every session. History stays in PROGRESS.md, SESSION_SUMMARY.md, ROADMAP.md and RESEARCH_SOURCES.md; those are logs, not instructions.

## What exists
- Godot 4.x / GDScript, Android-first landscape 2D world-country map prototype.
- 177 reduced Natural Earth 1:110m country features in `data/world_countries.geojson`.
- Country polygon rendering, tap selection, one-finger pan, two-finger pinch zoom, and on-screen zoom controls are present in code.
- Native Control-based country information panel (country name, ISO3, continent) and title/zoom HUD exist in `scripts/country_info_panel.gd` and `scripts/mobile_hud_controls.gd`; shared layout/theme helpers are in `scripts/ui_layout.gd` and `scripts/ui_theme.gd`.
- This is not yet a playable strategy game: province map, simulation, AI, diplomacy, economy, and save/load are not implemented.

## Verified vs unverified
- Android device verification (2026-12-18): user installed and launched APK #15; explicitly confirmed the app opened and everything works. The blank-map packaging issue is resolved on the user's device. APK #15's workflow also verified `world_countries.geojson` inside the APK. Earlier 2026-12-12 checks confirmed map interactions. User confirms zoom-in/out work, one-finger map dragging works, two-finger pinch zoom works, and tapping another country updates selection/info. FPS/RAM and debugger warnings remain unverified.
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
1. Resume the next pending task in the approved roadmap; preserve the Admin-1 validation gate and do not import unverified province geometry.
2. Profile FPS/RAM on the Android device when appropriate; current device performance benchmark remains unverified.
3. Keep Android and Godot validation workflows manual-only; do not restore automatic triggers without explicit approval.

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

- Android manual interaction follow-up (2026-12-12): user confirms on their phone that tapping another country updates the selected country/info panel; zoom-in and zoom-out buttons work; dragging the map with one finger works. Together with the prior screenshot, this verifies basic map display and these interaction paths on the user's current build. Two-finger pinch zoom, FPS/RAM, debugger warnings, and CI runtime results remain unverified. No project code changed during this manual test.

- Android/Godot editor monitor readings reported by user (2026-12-12): FPS 40; Static memory 73.62 MB; Static Max 73.83 MB; Objects 1,704. After being asked to inspect Draw Calls, user reported 1,169; recorded provisionally as Draw Calls = 1,169 based on that prompt. These are editor-session readings, not a verified exported Android APK benchmark. No repeated measurement is required for this initial baseline unless scene/load conditions change.

## Actions queue and usage containment (2026-12-17)

- User-observed GitHub Billing → Usage screenshots: Actions Linux usage was 14,503 minutes (gross $87.02) on 2026-12-12 and 14,080 minutes (gross $84.48) on 2026-12-13. For 2026-12-01 through 2026-12-07, the daily usage was below a few dollars and the displayed “Billed amount” was $0. These are user-observed usage-screen values, not independently verified billing records.
- The “Billed amount” for 2026-12-12 and 2026-12-13 and the Actions budget/limit status have not been verified. No conclusion about the final invoice or payment is recorded.
- Unverified hypothesis only: long-running test jobs may have remained active for up to the default 360-minute job limit and consumed concurrent-job slots, leaving later runs queued. This has not been established as the cause. Older queued runs execute the workflow revision from their own commit; changing the current workflow does not retroactively add a timeout or cancel those older runs.
- Temporary containment committed: both `.github/workflows/godot-validation.yml` and `.github/workflows/gdscript-lint.yml` now retain only `workflow_dispatch`; `push` and `pull_request` triggers are temporarily disabled. Each file contains the comment: “temporarily manual-only until queue is cleared and a manual run succeeds”. Commit: `9ba53e6f14114393fb65218c2e0864bbbe1d6be4`.
- This trigger change prevents new automatic runs from pushes/PRs after this commit, but it does not affect already queued or running workflow runs created from earlier commits.
- The available GitHub connection tools in this session do not expose a cancel-workflow-run action. I cannot cancel queued or running runs with this tool. The user must manually cancel existing queued/running runs in GitHub Actions when they can access it.
- Scope lock: do not restore `push` or `pull_request` triggers until the existing queue is cleared and a manual workflow run has completed successfully. Do not report a workflow as passed while it is queued or running.
- The spatial-grid test fix is present in commit `ee26f008ebb6ea15d57b9099cc716fedfc70979d`: explicitly type the local key as `String` because `map` is dynamically typed and Godot 4.4.1 cannot infer the type. The current test file contains `var key: String = map._spatial_cell_key(cell_x, cell_y)`. Execution against Godot 4.4.1 has not been verified in this session; no passing result is claimed.

- Verification snapshot after containment commit: the advisory lint run #22 on commit `ee26f008ebb6ea15d57b9099cc716fedfc70979d` completed with conclusion `success`. Godot validation run #431 for the same earlier commit was still `in_progress` at the latest check: Godot installation, project import, and country-bounds test had succeeded; the spatial-grid test was still running and the remaining steps were pending. This run started before the manual-only trigger commit, so the trigger change does not stop it. No overall Godot validation pass is claimed.

- Follow-up status check (2026-12-17): Godot validation run #431 (`49982370507`) remains `in_progress`; job `validate` still reports step 6, “Test country spatial-grid edge coverage”, as `in_progress`, with all later steps pending. The job-log endpoint returned 404/BlobNotFound, so there is no additional log evidence to diagnose whether the step is actively executing or stalled. Do not call this a pass or assume the manual-only workflow change canceled it. The advisory lint run #22 remains completed successfully. Current workflow files were re-read and confirmed to contain only `workflow_dispatch`.


## Spatial-grid test and bounded CI execution (2026-12-17)

- Root cause confirmed by a local Godot 4.4.1 reproduction supplied by the user: `scripts/main.gd` declares `country_shapes: Array[Dictionary]`, while `tests/test_country_spatial_grid.gd` assigned untyped array literals at three sites. The typed-array assignment raises a runtime script error; the test's `TestCheck` helper does not catch that assignment error, so its final `quit()` is never reached and the headless process hangs until timeout.
- Applied the locally verified fix at all three sites: use `map.country_shapes.assign([...])` to populate the existing typed array without replacing its type. The spatial-grid assertions and coverage are unchanged.
- Scanned all seven current GDScript test files for assignments to `country_shapes`; only the spatial-grid test contains such assignments. No similar typed-property/untyped-array assignment was found in the other six tests.
- Added `tools/run_godot_test.sh` as a common CI runner for all seven GDScript tests. It captures combined output, enforces a 120-second process timeout, fails on nonzero exit, fails if `SCRIPT ERROR` appears, and requires an output line beginning `OK:`. This catches runtime script errors even when Godot returns exit code 0 and prevents a hung test from blocking the workflow indefinitely.
- Each GDScript test step now has `timeout-minutes: 2`; the overall validation job timeout is 20 minutes so all seven individually bounded test steps can finish even in a slow/failing run. Test assertions and coverage were not weakened.
- Both Actions workflows remain manual-only (`workflow_dispatch`); automatic `push` and `pull_request` triggers have not been restored. Do not dispatch validation until the queue is clear; do not report success until a manually dispatched validation run completes green.
- Prior run #431 was later observed as `cancelled`, not passed. The earlier stuck-step diagnosis is consistent with the user's local reproduction, but the old CI log was unavailable, so that run's precise failure cause is not independently proven.


## Manual CI verification after spatial-grid fix (2026-12-17)

- Manually dispatched Godot project validation run #432 on commit `511f4417ecf8711a9f63b57954b80375e862f982`.
- Run completed with conclusion `success` (green). All 14 workflow steps completed successfully.
- Godot 4.4.1 project import/script validation passed.
- All seven GDScript test steps passed, including `Test country spatial-grid edge coverage`.
- Landscape/touch settings, country map schema, and JSON validation passed.
- Automatic `push` and `pull_request` triggers remain disabled. Do not restore them without explicit approval.
- Run URL: https://github.com/merik0/grand-strategy-mobile/actions/runs/49986703652

## Manual validation checkpoint — 2026-12-17
- GitHub Actions Godot Validation run #432 (`49986703652`) for commit `511f4417ecf8711a9f63b57954b80375e862f982` completed with conclusion `success`. The manually dispatched run completed all workflow steps, including Godot 4.4.1 import/script validation and all seven GDScript tests; spatial-grid edge coverage passed.
- Both workflows remain manual-only (`workflow_dispatch`); automatic `push`/`pull_request` triggers have not been restored.
- No Android APK export or current-device runtime/performance test has been completed. The next gate is one consolidated Android check of landscape HUD readability, zoom buttons, country tap selection, one-finger pan, two-finger pinch/release, and debugger errors/warnings. Record the exact installed Godot version. Do not ask for repeated small checks.
- After the device gate, resume the first unfinished roadmap dependency: Admin-1 source/archive provenance and full topology/parent-code validation. Do not import province geometry until all data gates are satisfied.

## Android debug APK export preparation (2026-12-17)
- Added a versioned Android debug export preset and a separate manual-only GitHub Actions workflow to build a debug APK with Godot 4.4.1, Java 17, Android SDK, and official Godot Android export templates.
- The workflow creates an ephemeral CI-only debug keystore, verifies the APK signature, and uploads `GrandStrategyMobile-debug-apk` as a 7-day Actions artifact. No signing secret or keystore is committed.
- This is an early world-map prototype APK, not a completed/playable grand-strategy game and not a Play Store release.
- The Android workflow has not yet been run. APK existence, installability, and on-device runtime remain unverified until a manual workflow run completes successfully and the user installs/tests the artifact.
- Automatic triggers remain disabled in both existing validation workflows. The new APK workflow is also `workflow_dispatch` only.
- Next exact task: manually run the Android debug APK workflow and inspect its artifact/build logs. If successful, install the APK and perform one consolidated phone check; then resume the unfinished Admin-1 data validation gate.


## Android APK build attempt 1 and SDK installer correction (2026-12-17)
- Manual Android APK workflow run `49988650666` failed in the `Set up Android SDK` action before Godot installation/export. Job log shows that the action invoked `sdkmanager tools`, which returned "Failed to find package 'tools'". No APK was exported or uploaded.
- Corrected `.github/workflows/android-apk.yml` in commit `9ae09dfbf8868f99a78f0ad35d54e5df4aa6d087`: removed the failing setup-android action and install Android command-line tools directly from Google's command-line tools archive, then install platform-tools, Android 35, and build-tools 35.0.0 with sdkmanager.
- This correction is committed but has not yet been tested by another manual workflow run. APK is still unavailable/unverified.
- Workflow remains manual-only (`workflow_dispatch`). Existing Godot Validation #432 remains green; do not confuse that code-validation run with Android APK export.

## Android debug APK export follow-up (2026-12-17)

- Manual Android debug APK run #2: GitHub Actions run `49988954916`, commit `76ad2f174a7fcdbaabf734f5378f8c97c4bebd7d`, failed during Godot Android export. Java 17, Android command-line tools, SDK platform 35, build-tools 35.0.0, Godot 4.4.1 and matching export templates all installed successfully. The failure was `Cannot export project with preset "Android" due to configuration errors`; APK upload was skipped. No APK was produced.
- Follow-up workflow fix committed as `af9d4da6915e4d79d62f6dc0ac80ffbbdd94ce29`: explicitly configure the temporary CI debug keystore path, alias and password through Godot EditorSettings and the documented `GODOT_ANDROID_KEYSTORE_DEBUG_*` environment variables; enable verbose export logging and preflight-check SDK/build-tools paths.
- The new workflow commit has not yet been run. The available GitHub connection can read workflow runs and rerun failed jobs but does not expose workflow_dispatch. A new manual run is therefore required from Actions → Android debug APK → Run workflow.
- Do not claim APK success until a new run completes successfully, the APK exists, signature verification succeeds, and the artifact is present.

## Android APK export follow-up #2 (2026-12-17)

- Manual Android debug APK run #3: run `50126245080`, commit `72524168d17fcd37b873787f1bc44a96a2928f8e`, failed during Godot export. SDK installation, Godot 4.4.1/templates, and temporary debug keystore generation all completed. Export still reported generic Android preset configuration errors; no APK artifact was produced.
- Diagnosis: the prior workflow populated Godot EditorSettings and environment variables, but left the Android preset's own `keystore/debug`, `keystore/debug_user`, and `keystore/debug_password` fields empty. This is the leading cause, not yet independently confirmed.
- Workflow commit `7511947b8096f78c4b5dfc93575a43b9d41a229c` now generates a temporary CI debug keystore and injects its path/alias/password directly into the checked-out `export_presets.cfg` during the job (not committed to the repository), then prints the configured preset fields before export.
- Next: manually run Android debug APK workflow again. Only call it successful after APK exists, apksigner verification passes, and artifact upload succeeds. Workflow remains manual-only.



## Android APK export follow-up #3 (2026-12-17)

- Manual Android debug APK run #4: run `50126569817`, head commit `52a91b0c5e93ec7c1f8187e3ab8953d9dfe9a584`, completed with conclusion `failure`. Android SDK installation, Godot 4.4.1/export templates, and temporary debug-keystore configuration all succeeded. The Android export step failed with Godot's generic preset configuration error; APK upload was skipped and no artifact exists.
- The run log confirms the temporary keystore fields were populated in `export_presets.cfg`, so the previous signing-field diagnosis was insufficient. The log also shows no configured Android SDK/Java SDK paths in the workflow's Godot EditorSettings setup. Godot 4.4 Android export requires both `export/android/android_sdk_path` and `export/android/java_sdk_path` in Editor Settings (official docs: https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html).
- Workflow fix committed as `19fa14efebeb8c1afbc3401cf58bd6e743b7020e`: create the Godot 4.4 editor settings resource in the runner's config directory with the installed Android SDK and Java 17 paths. This is a CI-only environment configuration; no project feature or game code was changed.
- Next step: manually run the Android debug APK workflow again. Workflow remains `workflow_dispatch` only; no automatic triggers were enabled. Do not claim APK success until export, signature verification, and artifact upload all pass.


## Android APK export follow-up #4 (2026-12-17)

- Manual Android debug APK run #5: run `50126967338`, head commit `c76bad8ed67eea76dd08809b9a22dfe61c469ab2`, failed at the Godot Android export step. Android SDK, Java 17, Godot 4.4.1/templates, and temporary signing setup completed; export again reported generic preset configuration errors. No APK artifact was uploaded.
- Workflow commit `fd1b71e6cd8b321a4b8d0377736f6df95b1e1a3d` corrects the Godot 4 editor settings filename from `editor_settings-4.4.tres` to `editor_settings-4.tres`, so the configured Android SDK and Java paths are loaded by Godot 4.4. This is a CI-only configuration change.
- Workflow remains manual-only. Next step is one new manual run on the latest commit; do not claim success until export, apksigner verification, and artifact upload all pass.


## Android APK export follow-up #5 (2026-12-17)

- Manual Android debug APK run #6: run `50127606030`, head commit `d1b28203ef0a37d3269983bdd59531c1a384dbc2`, completed with failure. SDK, Java, Godot 4.4.1/templates, editor settings load, and temporary debug keystore all succeeded. No APK artifact was created.
- The verbose export log still gives only Godot's generic preset configuration error; it does not enumerate the invalid setting. The committed preset has `package/signed=true` but no release keystore configured; only the debug keystore is populated by CI. Leading hypothesis: release signing is being required/validated for this debug job. This is not proven by the log.
- Workflow commit `c13cdf868794a4473f0d339e1af000d0c3143a33` changes `package/signed=true` to `package/signed=false` only in the temporary runner copy of `export_presets.cfg`, leaving the repository's preset untouched. Debug export should use the debug keystore configured above. The workflow remains manual-only.
- Next: manually run latest Android debug APK workflow. Do not claim success until export, APK non-empty check, apksigner verification, and artifact upload all pass.


## Android APK export follow-up #6 (2026-12-17)

- Manual Android debug APK run #7: run `50128137781`, head commit `679a1dfc07bd5134f960b47c7fded51e049b384c`, completed with failure. Java 17, Android SDK/platform 35/build-tools 35.0.0, Godot 4.4.1/templates, and temporary debug-keystore generation all succeeded. Godot's Android export preset validation still failed; APK export and artifact upload were skipped. No APK exists.
- The run log confirms Godot loads `~/.config/godot/editor_settings-4.4.tres`, while the workflow had been writing `editor_settings-4.tres`. Therefore the configured Android SDK and Java paths were not being written to the file Godot actually loads. This is a concrete CI configuration mismatch, replacing the earlier unproven signing hypothesis.
- Workflow fix committed as `8d940e3c078f0beeacc839fae42635fbb401bb16`: write the settings to `editor_settings-4.4.tres`, print that file for diagnostics, and print the effective `package/signed` field alongside the temporary debug-keystore fields. Only the runner's temporary preset is changed; the repository's project preset and game code are untouched.
- Workflow remains manual-only (`workflow_dispatch`). A new manual run on this commit is required to verify the fix. Do not claim APK success until export, APK non-empty check, signature verification, and artifact upload all pass.


## Android APK export follow-up #7 (2026-12-17)

- Manual Android debug APK run #8: run `50128650429`, head commit `ec9ad2d5a9e00a9e04e1261ab8123cdd49afa302`, completed with failure. The log confirms Godot 4.4.1 successfully loaded `~/.config/godot/editor_settings-4.4.tres` (`EditorSettings: Load OK!`) and printed the expected Android SDK and Java paths. Temporary debug keystore fields were also injected. No artifact was uploaded.
- Run #8 installed only platform-tools, Android platform 35, and build-tools 35.0.0. The official Godot 4.4 Android export guide lists additional SDK components: CMake 3.10.2.4988404 and NDK r23c (23.2.8568313), as well as platform-tools, build-tools, and an Android platform. This is the next concrete missing dependency to test; the run log itself did not print the individual validation error.
- Workflow commit `8bfca85d0ab17584924eb5ffa531b28fe770cb03` adds those exact CMake and NDK packages and asserts their directories exist before export. It also keeps the temporary debug export signing enabled (reverts the prior unverified `package/signed=false` experiment). No game code or committed project export preset was changed.
- Official reference: Godot 4.4 Android export setup https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html.
- Workflow remains manual-only. A new manual run is required to verify this change. Do not claim success until APK export, non-empty file check, apksigner verification, and artifact upload all pass.


## Android APK export diagnosis — ETC2/ASTC setting (2026-12-17)

- Root cause of the repeated blank Android preset validation error is now identified in Godot 4.4.1 source: `EditorExportPlatformAndroid::has_valid_project_configuration()` rejects Android export when `ResourceImporterTextureSettings::should_import_etc2_astc()` is false. In headless command-line mode, this version does not append a useful explanatory message, which matches the blank error in run #9. The check is implemented in Godot 4.4.1 source files `platform/android/export/export_plugin.cpp` and `editor/import/resource_importer_texture_settings.cpp`.
- The project was using the default host-dependent behavior; the Ubuntu CI runner does not prefer ETC2/ASTC, so the setting evaluated false. This explains why SDK, Java, NDK, CMake, templates, and signing setup all succeeded while the preset still failed.
- Applied project setting in `project.godot`: `rendering/textures/vram_compression/import_etc2_astc=true`. This enables Android-compatible ETC2/ASTC texture import; it does not change gameplay logic or the game feature scope.
- Added a workflow preflight check in `.github/workflows/android-apk.yml` to fail clearly if that setting is missing, before Godot export begins.
- Commits: project setting `106f9dd1a2ecd1bec56c68c6965514b8dbeccbd5`; workflow preflight `e5ccf4f88927d3a196887cf1b4484cdf505be1c1`.
- Next: manually run the Android debug APK workflow on the latest main commit. If it succeeds, confirm APK non-empty check, apksigner verification, and uploaded artifact before treating the APK as available. Until then, APK is still unverified and no successful export is claimed.

- Workflow integrity follow-up: while adding the ETC2/ASTC preflight, a malformed shell line was detected during read-back before any new workflow run. The Android export step was rewritten cleanly and read back to verify the full command sequence and artifact-upload block. Repair commit: `143c2d08d07d01fab675d2dbae5bace9c0059704`. Latest main now includes both the project setting and the corrected preflight; no workflow has yet run against this commit.


## Android debug APK export SUCCESS (2026-12-17)

- Run #12 completed successfully: `50135318464`, commit `88bde8558395999b42af717ddf3cae691f22cf62`.
- All workflow steps passed, including Android SDK/NDK/CMake setup, Godot 4.4.1 and Android templates, temporary debug signing, project import, Android debug export, APK non-empty check, signature verification, and artifact upload.
- APK: `GrandStrategyMobile-debug-apk`, artifact ID `17155005581`, size 26,752,614 bytes (~25.5 MiB), SHA-256 `29a9e41701b30e62eb5223119bdb640c3373b5bc486d0ecf6541c2f10f0df43a`. Artifact expires 2026-12-24 19:14:16 UTC.
- apksigner output: `Verifies`; v1, v2, and v3 signatures true; one signer. v3.1, v4 and SourceStamp false (not required for this debug APK).
- Artifact is a CI debug APK, not a Play Store/release-signed build. It has not yet been installed or visually/gameplay tested on a device. APK generation and signature are verified; in-device launch and gameplay remain unverified.
- Download through the run's Actions artifacts section: https://github.com/merik0/grand-strategy-mobile/actions/runs/50135318464 .


## Session handoff — 2026-12-17 22:17 +03

- Confirmed latest successful Android debug APK: Actions run #12 `50135318464`, commit `88bde8558395999b42af717ddf3cae691f22cf62`; export, APK non-empty check, apksigner verification, and artifact upload all passed.
- Artifact `GrandStrategyMobile-debug-apk`, ID `17155005581`, 26,752,614 bytes (~25.5 MiB), SHA-256 `29a9e41701b30e62eb5223119bdb640c3373b5bc486d0ecf6541c2f10f0df43a`; expires 2026-12-24 19:14:16 UTC. Debug-only arm64 APK, not Play Store/release signed.
- Reconciled stale status in README, TECH_STACK, PROGRESS, ROADMAP, CHANGELOG, CONTINUE_HERE, and SESSION_SUMMARY. No game feature/code changes in this documentation pass.
- Tests actually confirmed: Godot Validation #432 success (seven GDScript tests with Godot 4.4.1); Android export run #12 success including signature verification. Not tested: install/launch on device, map rendering, landscape layout, touch controls, performance, full game simulation.
- Current phase: Milestone 0/1 map foundation. The repository is still an early country-map prototype, not yet a playable grand-strategy game.
- Exact next task: install the APK on the Android phone and perform one consolidated launch/map/touch check. After that, continue the Admin-1 provenance/topology/parent-code validation gate; do not import province geometry before review.
- No user decision required for the next verification step. Keep CI workflows manual-only; do not re-enable automatic triggers.


## Session handoff — 2026-12-18 08:09 +03

- User installed Android debug APK #12 and supplied a screenshot: HUD appears, but the world-map area is blank.
- Source inspection found `data/world_countries.geojson` exists in the repository (177 features; 288 valid outer polygon rings), and `main.gd` loads it through `FileAccess.open()` using a path string.
- Root cause identified in the Android export configuration: `export_presets.cfg` had `include_filter=""`. Godot's official export documentation says non-resource files require the non-resource include filter. GeoJSON is accessed as a file, so it was not guaranteed to be included in the APK.
- Fix committed: `export_presets.cfg` now has `include_filter="*.geojson"`. Android workflow now inspects `assets/main.pck` and fails unless `res://data/world_countries.geojson` is present.
- Commits: `44d163e0ac3ae8e35480b7256b1297af1da70dc2` (preset), `05378c38aee253ab8ee435fb91f05c387f7f6cd` (workflow).
- Tests: source-level GeoJSON parse/count verified via repository data; no new Android export has run yet. Physical-device fix remains unverified until a new APK is built and installed.
- Exact next task: manually dispatch **Android debug APK** workflow; confirm the new PCK content check and signature pass; then install that artifact and verify map rendering on the phone. Keep workflows manual-only.


## 2026-12-18 user workflow preference
- User says they do not know software development. Explain all technical matters in plain Turkish, define jargon, perform repository work directly where possible, and give only short phone-friendly actions when user input is unavoidable.
- Before any new tool/addon/library/service, explain purpose, benefit, cost/free limits, compatibility, risks, alternatives and recommendation; wait for explicit approval before adding it.
- Source-site review and tracked repository inventory recorded in MASTER_PROJECT_RULES.md, AI_SESSION_PROTOCOL.md, RESEARCH_SOURCES.md and ASSET_SOURCES.md. No new tools/dependencies installed.


## Android APK run #13 result and follow-up — 2026-12-18
- User triggered Android APK workflow run #13 (run ID 50230395776) at commit 20226f65. Godot exported and signed the APK, but the workflow ended in failure at the added PCK verification step. Log confirms include filter `*.geojson` was active. The old verification assumed a fixed archive path `assets/main.pck`; that assumption failed before upload. The log also contains a non-fatal warning that no project icon is specified.
- Updated only the CI verification logic (not game code) to locate any `.pck` entry inside the APK and verify that its bytes contain `world_countries.geojson`; diagnostic errors now list PCK entries if verification fails. Commit: 0843f4824a8b300eee369a7e3321725ccc62f9c2.
- Next: manually run Android debug APK workflow again; verify map-data assertion, signature, and artifact upload. Then install new APK and confirm map display on device. No fresh APK is available from run #13.


## Latest Android APK status — 2026-12-18
- APK #12 showed the HUD but a blank map. The Android preset now includes non-resource GeoJSON files via `include_filter="*.geojson"` (commit 44d163e0ac3ae8e35480b7256b1297af1da70dc2).
- APK run #14 (50232332185) exported and signed successfully but failed at the CI content check. The check incorrectly assumed a standalone `.pck` file. Godot Android places project files in the APK's `assets` directory.
- Corrected the workflow to locate `world_countries.geojson` in the APK assets and verify FeatureCollection content. Workflow-only commit a5cfb8ce8943299f4598b44054f0d34757bfbd6f.
- No new APK artifact is available yet. The map fix is not confirmed until a new APK passes, is installed, and the map is visible on the phone.
- Next: manually run the Android debug APK workflow at latest main; then install and perform one consolidated map/touch check. Keep workflows manual-only.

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
