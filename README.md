# Grand Strategy Mobile

**Android-first grand strategy game inspired by the strategic depth and presentation of Hearts of Iron IV (HOI4).** HOI4 is the primary design reference, not a source-code or asset source. The game must be an original project designed for touch screens.

## Current status
The repository contains an early Godot scaffold and a first world-country map prototype:
- Godot project configuration and main scene
- GDScript map renderer with country tap selection, pan, pinch zoom, and on-screen zoom controls
- Basic landscape-oriented mobile HUD
- Reduced Natural Earth country-boundary GeoJSON (177 country-level features)
- Placeholder country data

This is **not yet a playable strategy game**. Country-level boundaries are not strategic provinces, and the full simulation, AI, diplomacy, economy, military and other approved systems remain unimplemented. Godot and Android runtime tests are pending.

## Technology
- Godot 4.x and GDScript
- Android-first, landscape-oriented 2D map presentation
- JSON / Godot Resources for game data
- GitHub as the source of truth
- CI validation target: Godot 4.4.1; this is not yet confirmation of the user's installed editor version

## Current phase
The project is currently in the **implementation-authorized** phase, limited to the approved scope in GAME_FEATURES.md and ROADMAP.md. Do not add unapproved gameplay features, make major architecture changes, or integrate unverified dependencies. See MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md.

## Start
1. Open/import project.godot in the user's compatible Godot 4.x editor.
2. Run the main scene.
3. Check whether the country map appears and whether tap selection, pan, pinch zoom, and both zoom buttons work.
4. Report the exact Godot version and any errors. Do not assume the prototype is verified until it has been run.

## Continuity
Read `CURRENT_STATE.md` first; read the other documents only as needed for the task.

Every AI session must first read and obey AI_SESSION_PROTOCOL.md, including its startup report, scope lock, source rules, test requirements, and session handoff. This is mandatory.

Before making changes, every new contributor or AI session must read MASTER_PROJECT_RULES.md, PROGRESS.md, ROADMAP.md, GAME_FEATURES.md, TECH_STACK.md, and ASSET_SOURCES.md, then inspect the actual repository and diffs.

## Android test APK
A manual-only GitHub Actions workflow named **Android debug APK** built and verified the arm64 debug APK in run [#12](https://github.com/merik0/grand-strategy-mobile/actions/runs/50135318464) on 2026-12-17. Artifact: `GrandStrategyMobile-debug-apk` (~25.5 MiB; 7-day retention). This is a test build of the current country-map prototype, not a completed strategy game or Play Store release. APK signature verification passed; installation and gameplay on a physical Android device remain unverified.


### Blank-map APK fix (2026-12-18)
The first installed debug APK showed the HUD but not the world map. The Android export preset now explicitly includes `*.geojson` non-resource files, and the manual APK workflow checks that `res://data/world_countries.geojson` is present in the packaged PCK. This fix still requires a new successful APK build and phone verification.
