# Changelog

## Unreleased — mobile map prototype
- Configured a portrait-first reference viewport with canvas scaling and the Compatibility renderer.
- Added a touch-oriented map HUD and on-screen plus/minus zoom buttons.
- Added one-finger pan, tap selection, and two-finger pinch zoom logic.
- Corrected the zoom-button touch hit areas to match their visible positions.
- Added a GitHub Actions workflow to perform a Godot 4.4.1 headless editor import and JSON/GeoJSON checks.
- Replaced the CI workflow's unresolvable third-party Godot setup action with the official Godot release archive.
- Godot and Android runtime validation remains pending.

## Earlier map foundation
- Added reduced Natural Earth country boundary GeoJSON (177 features).
- Added initial country polygon rendering and selection code.
