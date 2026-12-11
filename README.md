# Grand Strategy Mobile

**Android-first grand strategy game inspired by the strategic depth and presentation of Hearts of Iron IV (HOI4).** HOI4 is the primary design reference, not a source-code or asset source. The game must be an original project designed for touch screens.

## Current status
The repository contains an early Godot scaffold and a first world-country map prototype:
- Godot project configuration and main scene
- GDScript map renderer with initial pan/zoom and country selection logic
- Reduced Natural Earth country-boundary GeoJSON (177 country-level features)
- Placeholder country data

This is **not yet a playable strategy game**. Country-level boundaries are not strategic provinces, and the full simulation, AI, diplomacy, economy, military and other approved systems remain unimplemented. Runtime tests are pending.

## Technology
- Godot 4.x (exact editor version must be recorded when selected)
- GDScript
- Android-first, 2D map-based presentation
- JSON / Godot Resources for game data
- GitHub as the source of truth

## Start
1. Open/import `project.godot` in a compatible Godot 4.x editor.
2. Run the main scene.
3. Check whether the country map appears and whether pan/zoom/selection work.
4. Report errors and the exact Godot version. Do not assume the prototype is verified until run.

## Continuity
Every AI session must first read and obey [`AI_SESSION_PROTOCOL.md`](AI_SESSION_PROTOCOL.md), including its startup report, scope lock, source rules, test requirements, and session handoff. This is mandatory.

Before making changes, every new contributor or AI session must read `MASTER_PROJECT_RULES.md`, `PROGRESS.md`, `ROADMAP.md`, `GAME_FEATURES.md`, `TECH_STACK.md`, and `ASSET_SOURCES.md`, then inspect the actual repository and diffs.
