# Android map performance profile plan

Status: debug-only instrumentation implemented; validation and physical-device measurements pending. Candidate geometry remains review-only.
Date: 2026-12-18

## Purpose

Determine whether a coordinated 1:50m map candidate (28 new countries plus 1:50m replacements for ITA/FRA/AUT/CHE) is acceptable on the target Android phone before any runtime integration.

## Compared builds

- Baseline: current approved runtime map, 177 features / 4,729 coordinate positions.
- Candidate: only after separate approval, same project/code with 32-feature package applied as 28 additions + 4 geometry replacements. Expected map total: 7,308 coordinate positions (+54.5%). This is a geometry-size estimate, not a performance prediction.
- Keep Godot version, renderer, export settings, screen orientation, and all non-map files identical. Record the exact Git commit and APK for each build.

## Measurement conditions

1. Use the same physical Android device and the same display resolution/orientation for both builds.
2. Keep brightness, power mode, and background conditions consistent; close unrelated apps and allow the device to cool between runs.
3. Run each build at least three times. Separate first-launch/import effects from subsequent warm launches.
4. Do not compare builds if their code, renderer, Godot version, or export settings differ.
5. Save the raw observations and build identifiers; do not report a single best run as the result.

## Test sequence for each build

- Launch: measure from tapping the app icon until the map is fully drawn and responsive.
- Idle: leave the map untouched for 60 seconds.
- Pan: perform a repeatable left/right/up/down map-drag sequence for 30 seconds.
- Zoom: perform the same zoom-in/zoom-out sequence for 30 seconds.
- Selection: select the same set of large countries and nearby small countries repeatedly; note missed or wrong selections.
- Combined use: repeat pan, zoom, and selection for five minutes to detect progressive slowdown or memory growth.
- Close and relaunch; repeat the warm-launch measurement.

## Metrics and interpretation

Record per run:
- Startup-to-responsive time (seconds).
- Average FPS and lowest sustained FPS during idle, pan, and zoom; note visible stutter separately.
- Memory after load, peak memory during the five-minute sequence, and memory after returning to idle.
- Country-selection correctness and responsiveness.
- Any crash, freeze, missing geometry, border artifact, or touch issue.

Use the same measurement source for both builds. Prefer a temporary debug-only in-game readout based on Godot's runtime performance monitors for exported APK measurements, and remove it after the profile. The current checked `scripts/main.gd` contains no FPS/memory monitor or performance logging. Godot editor remote-debugger counters are useful for editor runs but must not be presented as measurements from the exported APK. The user approved a temporary debug-only in-game monitor on 2026-12-18. It now reports FPS, Godot static memory, object count, loaded country count, and zoom in debug builds only. Release builds skip creating the overlay and disable its update loop. The memory value is Godot's static-memory monitor, not total Android process RAM or GPU memory.

## Decision gates

- Do not integrate the candidate solely because its JSON/geometry checks pass.
- First verify visual borders and tiny-country access at far, medium, and maximum zoom.
- Compare repeated-run measurements, not theoretical vertex counts alone.
- If candidate performance regresses materially or stutters become visible, stop and evaluate simplification or a lower-detail strategy before import. Do not distort country geometry to enlarge microstates.
- A successful CI import/export is not proof of smooth gameplay on the phone.

## Current evidence and limits

- Current map: 177 features / 4,729 coordinate positions.
- Review-only 32-feature package: 2,688 coordinate positions (798 new-country + 1,890 replacement-neighbor).
- Estimated coordinated result: 7,308 positions, +54.5%.
- The current three GitHub workflows are manual-only (`workflow_dispatch`). Do not enable push/PR triggers or run repeated exports for this profile without explicit approval.
- Latest user-confirmed APK #15 (workflow run 15, commit `0720097fd916f37833e4826e632ef8f1e59f2040`) opened and worked on the user's phone. It is a baseline confirmation, not a benchmark.
- No comparable baseline-versus-candidate Android FPS, memory, or startup benchmark has been performed.

## Next action

Before a candidate APK is built, request approval for a temporary debug-only performance readout and the controlled candidate build. Until then, keep all 32 features review-only and leave runtime files unchanged.


## Instrumentation implementation checkpoint — 2026-12-18

- Added a small, non-interactive overlay to `scripts/main.gd`. It updates twice per second and is guarded by `OS.is_debug_build()`; release builds do not create the overlay and disable the node's per-frame update processing.
- Displayed values: FPS, Godot static memory in MB, object count, loaded country feature count, and zoom level. The overlay ignores pointer/touch input so it should not intercept map gestures.
- Added `tests/test_performance_overlay.gd` and wired it into the existing manual-only Godot validation workflow.
- Commits: overlay `c164dc4261c951238aabd1c005e855850e6108a8`; test `d5a4029615021859d2f2ea53dc8ec0f891462ffb`; workflow test step `2b8c23b0bf3dc7fcbac3a1ef618efa29fa460520`.
- Validation status: static source inspection only. This environment has no Godot executable or gdtoolkit, and no workflow-dispatch action is available through the connected GitHub tools. The new test has not run in Godot 4.4.1 CI yet; no APK has been built for this instrumentation commit.
- Next: run the manual Godot validation workflow when available, then manually export/install the debug APK and collect three repeat runs on the user's Android device. Do not integrate candidate country geometry as part of this step.


## 2026-12-18 — Follow-up review of debug performance overlay
- Reviewed the new overlay against the existing Godot 4.4.1 project structure. There is only one `_process(delta)` in `scripts/main.gd`; the diagnostics update at 0.5-second intervals and the overlay controls ignore mouse/touch input.
- Confirmed the displayed memory metric is `Performance.MEMORY_STATIC` (Godot static memory), not total Android process RAM or GPU memory. The FPS value is Godot's current FPS monitor; use repeated observations during the same scripted pan/zoom workload.
- Confirmed the new test checks debug overlay creation, required labels, and release-build absence; the validation workflow invokes it. All workflows remain manual-only. The APK workflow exports a debug APK, so the overlay should appear in that APK if the export preserves debug-build status.
- Reformatted newly added long lines in the test and metrics formatting to reduce lint noise.
- Local environment check: no Godot/Godot4 executable, gdtoolkit, or gdlint is installed. The connected GitHub tools expose read-only workflow inspection but no workflow-dispatch action. Consequently, the new test has not executed and no APK has been built from the instrumentation commit. The most recent Actions run remains the earlier successful Android APK run #15, not this code.
- Next: a manual run of `Godot project validation` and `Android debug APK` is still required. After installation, record at least three runs for idle, pan, zoom, selection, and five-minute combined use. Keep the 32-feature candidate outside runtime until those measurements and separate approval.
