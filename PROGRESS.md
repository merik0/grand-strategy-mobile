# Progress Log

## Current snapshot
**Status:** mobile-oriented world-country map prototype. This is not yet a playable strategy game.

### Implemented in repository
- Godot project configuration and main scene.
- GDScript country polygon renderer and initial country selection.
- Country polygon rings and geographic bounding rectangles are now precomputed once after GeoJSON loading; drawing and selection reuse cached shapes instead of rebuilding ring arrays from raw GeoJSON on every selection. Selection first rejects shapes whose bounds do not contain the point.
- Reduced Natural Earth 1:110m Admin-0 GeoJSON with 177 country-level features.
- Landscape-first 1280×720 reference viewport with canvas_items scaling, expand aspect handling, handheld landscape orientation, and Compatibility renderer.
- Basic mobile HUD and on-screen plus/minus zoom buttons; latest sizing is based on landscape viewport dimensions.
- One-finger map drag, one-finger tap selection, and two-finger pinch zoom code.
- Mouse drag/wheel remains available for desktop editor testing.
- Corrected the plus/minus button hit areas to match the visible controls.

### Checks actually performed
- Commit `760897e` adds cached country geometry and bounds. The GitHub Actions run for this commit must be checked before marking the optimization validated; no Android frame-time benchmark has been run.
- GitHub Actions run **48776393245**, commit **48f8d8a4e60cd4f739c26cb329e2e8d9196535b7**, completed with conclusion **success** on 2026-12-11.
- Workflow used the official Godot 4.4.1 Linux release archive, ran `godot --headless --editor --path . --quit`, parsed JSON files, and checked that the GeoJSON is a FeatureCollection with 177 features.
- The prior setup failure was resolved by replacing the unavailable third-party Godot setup action.
- **Not runtime-tested in the user's Godot app or on Android.** CI headless import is not proof that the game launches correctly or that touch controls work on a phone.

### Not implemented
Province/state-level map, strategic simulation clock, country management panels, AI, diplomacy, economy, production, research, military systems, logistics, intelligence, events, save/load, localization, Android export and release.

### Current limitations
- Country boundaries are low-detail global overview data, not playable provinces.
- Country hit testing currently uses polygon outer rings; holes are not handled.
- Map projection is a simple equirectangular display approximation.
- Pinch gesture handling and touch controls require Godot/Android runtime tests.
- HUD currently provides only basic map status and zoom controls, not full strategy menus.
- The user reports that the main scene launches in Godot **4.8.stable** (2026-12-11 screenshot). This is a user-observed editor run, not a verified Android export/runtime test.
- The user said the map remained too small and explicitly requested landscape orientation. The project has now been switched to landscape; the resulting layout has not yet been checked on the phone.

### Last completed task
- Expanded the research catalog with UI/HUD frameworks, themes, map/editor systems, save/load references, settings patterns, and a curated free-asset index (`RESEARCH_SOURCES.md`). No external plugins or art were imported.
- Refactored country map geometry handling to precompute polygon rings and geographic bounds once after loading; drawing and hit-testing reuse this cache (`760897e`). This is a code-level optimization hypothesis; performance gain is not yet measured on Android.
- Fixed touch index errors reported by the user (`c1198f6`, `c45e48c`).
- User confirmed the main scene launches in Godot 4.8.stable.
- Changed project orientation and base viewport to landscape 1280×720; retained canvas_items scaling and added expand aspect handling (`aac0ac3`).
- Recalculated HUD scale from both landscape dimensions and adjusted initial map zoom (`9d4b656`).
- Added a CI assertion for landscape settings (`1e47b18`).
- Updated the technical stack and roadmap to make landscape-first presentation explicit.

### Exact next task — SOURCE-DRIVEN LANDSCAPE MAP MILESTONE
1. Inspect the latest landscape commits and Actions run; confirm the project settings and current main.gd behavior.
2. Study actual OpenGS source files for province definitions/import, province resources, map texture generation, caching, borders, and map selection. Compare gs-map-editor's lookup texture/render pipeline, while treating its C++ GDExtension and GPU-compute requirements as a mobile compatibility risk.
3. Study Sparta's pure campaign-state/test approach and Ironbound's scenario harness as references for later simulation testing; do not add their gameplay features.
4. Based on the source review, propose and implement only a small Android-friendly improvement within the current approved map milestone. Do not import a large dependency or change renderer/architecture without approval.
5. Run the available Godot 4.4.1 CI/headless import and data checks. Request one phone screenshot only after a meaningful batch, not after each edit.
6. Keep country details/gameplay systems blocked until the landscape map/layout validation gate is satisfied.

### Progress measurement
Do not invent a completion percentage. Track verified milestones; the current work is still an early prototype.
