# Changelog

## 2026-12-11 — phone layout adjustment
- Fixed touch-index variable references after the user reported the project did not launch (`c1198f6`, `c45e48c`).
- User confirmed the main scene launches in Godot 4.8.stable and supplied a screenshot of the portrait map.
- Increased the initial map zoom and adjusted HUD margins, text sizes, and zoom-button hit areas for phone readability (`740265e`).
- The updated visual layout and touch interactions still require a fresh user-side check; no Android export/runtime test is claimed.

## 2026-12-11 — documentation and validation
- Added RESEARCH_SOURCES.md with public Godot strategy-map references and mandatory license/reuse checks.
- Verified GitHub Actions run 48776393245 on commit 48f8d8a4e60cd4f739c26cb329e2e8d9196535b7 succeeded.
- Recorded the actual CI checks: Godot 4.4.1 headless editor import, JSON parsing, and GeoJSON FeatureCollection/177-feature assertions.
- Updated the handoff to identify Android Godot runtime validation as the exact next dependency.
- No external repository code or assets were copied into the project.

## Earlier mobile map prototype
- Configured a portrait-first reference viewport with canvas scaling and the Compatibility renderer.
- Added a touch-oriented map HUD and on-screen plus/minus zoom buttons.
- Added one-finger pan, tap selection, and two-finger pinch zoom logic.
- Corrected the zoom-button touch hit areas to match their visible positions.
- Added a GitHub Actions workflow to perform a Godot 4.4.1 headless editor import and JSON/GeoJSON checks.
- Replaced the workflow's unresolvable third-party Godot setup action with the official Godot release archive.
- Added reduced Natural Earth country boundary GeoJSON (177 features) and initial country polygon rendering.
