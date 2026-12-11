# Grand Strategy Mobile

**Android-first grand strategy game inspired by the strategic depth and presentation of Hearts of Iron IV (HOI4).** HOI4 is the main design reference, not a source-code or asset source. The game must be an original project designed for touch screens.

## Current status

The repository currently contains the first technical scaffold:
- Godot project configuration
- Main scene and GDScript entry point
- Initial pan/zoom input prototype
- Placeholder country JSON

This is **not yet a playable strategy game**. A real world map, province data, country selection, simulation, AI, and the full game systems remain unimplemented and untested.

## Technology
- Godot 4.x (exact editor version must be recorded when selected)
- GDScript
- Android-first, 2D map-based presentation
- JSON / Godot Resources for game data
- GitHub as the source of truth

## Design direction
Aim for HOI4-like strategic depth: political management, diplomacy, industry, production, research, armed forces, fronts, logistics, intelligence, events, and scenarios. The agreed scope is recorded in `GAME_FEATURES.md`. Do not silently expand it.

## Start
1. Install/open a compatible Godot 4.x editor.
2. Import `project.godot`.
3. Run the main scene.
4. Treat the current screen as an input/map placeholder, not as completed gameplay.

## Continuity
Before making changes, every new contributor or AI session must read:
1. `MASTER_PROJECT_RULES.md`
2. `PROGRESS.md`
3. `ROADMAP.md`
4. `GAME_FEATURES.md`
5. `TECH_STACK.md`
6. `ASSET_SOURCES.md`

Then inspect the actual repository and current diffs. Never assume a task is complete because a document says it was planned. Keep implemented, tested, and planned work separate.
