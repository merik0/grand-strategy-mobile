# Technical Stack and Architecture

## Chosen direction
- Engine: Godot 4.x.
- Language: GDScript.
- Target: Android first.
- Presentation: 2D strategy map and touch-first UI.
- Data: JSON for initial editable datasets; Godot Resources may be used where typed resources are more suitable.
- Version control: GitHub repository is the authoritative project record.

## Version policy
The exact Godot editor/runtime version is **not yet verified or pinned**. Before selecting a version, check the current stable Godot 4 release and Android export compatibility. Record the exact tested version here and in PROGRESS.md. Do not silently upgrade project format.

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

## Current scaffold
The current initial project has project.godot, scenes/main.tscn, scripts/main.gd, and data/countries.json. It draws a placeholder background/grid and supports basic drag plus mouse-wheel zoom. Actual Android touch testing and Godot editor validation have not yet been recorded.
