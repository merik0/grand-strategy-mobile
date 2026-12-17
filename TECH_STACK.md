# Technical Stack and Architecture

## Chosen direction
- Engine: Godot 4.x.
- Language: GDScript.
- Target: Android first.
- Presentation: 2D strategy map and touch-first UI.
- Screen orientation: landscape-first (horizontal), because the global strategy map needs width for legibility and side panels.
- Data: JSON for initial editable datasets; Godot Resources may be used where typed resources are more suitable.
- Version control: GitHub repository is the authoritative project record.

## Version policy
- CI currently targets Godot 4.4.1 using the official Linux release archive.
- Godot 4.4.1 is a CI validation target, not yet confirmed as the user's installed editor version.
- Record the user's exact editor/runtime version only after it is read from their Godot app.
- Do not silently upgrade the project format or engine version.

## Architecture principles
- Separate map rendering, input handling, simulation, UI, and game data.
- Use stable IDs for countries, provinces, units, technologies, and events.
- Keep game balance and scenario content data-driven.
- Avoid loading the entire world dataset into expensive per-frame operations.
- Use spatial partitioning / level-of-detail strategies when map scale requires them.
- Use deterministic simulation steps where practical so saves and debugging remain reliable.
- Build a small vertical slice before implementing every planned system.

## Mobile requirements
- Touch-first interactions with large, readable controls.
- Responsive layout for phone aspect ratios and safe areas.
- Avoid tiny desktop-style controls and hover-only interactions.
- Profile memory, frame time, battery use, and loading on actual Android devices.
- Keep map geometry and textures appropriately sized; use simplified rendering where needed.

## Current implementation
- project.godot configures a landscape-first 1280×720 reference viewport, canvas-items scaling with expand aspect handling, handheld landscape orientation, and the Compatibility renderer.
- scenes/main.tscn loads scripts/main.gd.
- scripts/main.gd draws Natural Earth country polygons, shows a basic mobile HUD, supports tap selection, one-finger pan, two-finger pinch zoom, and on-screen zoom buttons.
- data/world_countries.geojson contains the reduced 177-feature country-boundary dataset.
- data/countries.json remains placeholder country data.

## Validation status
- GitHub Actions workflow .github/workflows/godot-validation.yml installs Godot 4.4.1 from the official Godot release archive, then runs a headless editor import and JSON/GeoJSON checks.
- The first workflow attempt failed before project validation because its third-party setup action could not be resolved. The workflow was changed to use the official release archive; the rerun result must be checked.
- The user previously confirmed the main scene launched in Godot 4.8.stable before the landscape change. The post-landscape layout has not yet been visually confirmed on the phone; no Android export/runtime test has been recorded.

## Current phase lock
Research and preparation only. No implementation code, scenes, project settings, plugins, or assets may be changed until the user explicitly authorizes implementation. The research catalog and exact next research task are in RESEARCH_SOURCES.md and PROGRESS.md.


## Current phase and validation (corrected 2026-12-11)
- Implementation is authorized within the existing scope in `GAME_FEATURES.md` and `ROADMAP.md`; the earlier research-only lock above is historical and superseded.
- Current work remains Milestone 0/1 mobile map foundation. Landscape/touch appearance still needs phone validation.
- CI Godot 4.4.1 checks must be distinguished from the user's reported Godot editor version and from Android device tests.
- Read `COUNTRY_PROVINCE_SCHEMA.md` before preparing Admin-1 province data. No Admin-1 data or new runtime dependency has been integrated.

## Android export
- Added a repository Android debug export preset (`export_presets.cfg`), targeting arm64-v8a and package ID `org.grandstrategymobile.game`.
- Added a manual-only Actions workflow (`.github/workflows/android-apk.yml`) using Godot 4.4.1 export templates, Java 17, Android SDK, and an ephemeral debug keystore. It verifies the APK signature and uploads a 7-day artifact.
- Build pipeline status: verified successful in GitHub Actions run #12 (Godot 4.4.1, Java 17, Android SDK/NDK/CMake, matching export templates). APK non-empty check, apksigner verification, and artifact upload passed. Artifact `GrandStrategyMobile-debug-apk` is debug-signed arm64-v8a (~25.5 MiB), retained 7 days. Physical-device installation/runtime compatibility is still unverified.
