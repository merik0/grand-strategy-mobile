# Open-Source Research and Reference Repositories

This document is a research index for future AI sessions. Public GitHub repositories are useful technical references, but they are not automatically approved dependencies and must never be copied blindly.

## Mandatory research procedure

For every substantial implementation task, the AI must:
1. Search the web and GitHub for current Godot 4.x projects, official documentation, proven techniques, and relevant open-source implementations. Do not rely only on model memory.
2. Prefer primary sources: official Godot documentation, the original project's repository, its exact LICENSE file, releases, issues, and source files.
3. Inspect the actual implementation relevant to the task. A README or search snippet alone is not enough to adopt code.
4. Record what was learned, the exact source URL, checked date, relevant version, license status, and whether it is only a reference or an approved dependency.
5. Compare approaches against this project's Android performance, touch-first UI, chosen Godot/GDScript stack, and approved feature scope.
6. Never add a dependency, copy substantial code, import assets, or change architecture just because a public repository exists. Explain the benefit, compatibility, maintenance cost, and license implications first.
7. Do not copy HOI4 or any other commercial game's proprietary code, assets, UI artwork, maps, text, or extracted files.
8. For code under permissive licenses such as MIT, retain required copyright and license notices if code is reused. Check every repository's current license and any separately licensed assets before use.
9. If license terms are missing, ambiguous, incompatible, or do not cover the needed files, treat the material as reference-only and do not integrate it.
10. Cite sources in the session report and update this file when a new source materially informs an implementation decision.

## Initial public repositories reviewed

### 1. OpenGS — grand-strategy map in Godot
- Repository: https://github.com/Thomas-Holtvedt/opengs
- Project description: Godot grand-strategy map with selectable provinces, map modes, country labels, map editing, and dynamic borders.
- Repository listing reports an MIT license.
- Potential research value: province selection/data representation, map modes, map rendering, border generation, labels, and editor workflow.
- Status: **technical reference only; not integrated**.
- Important: inspect the current LICENSE file and individual asset provenance before reusing any code or files. Its 3D map approach must be evaluated against this project's 2D Android-first design; do not switch rendering approach automatically.

### 2. Open RTS — Godot 4 real-time strategy example
- Repository: https://github.com/lampe-games/godot-open-rts
- Project description: open-source RTS example with AI-vs-AI/player play, fog of war, minimap, unit movement, UI, and effects.
- Repository listing reports an MIT license; its README describes Godot 4 compatibility (the surfaced README lists Godot 4.3).
- Potential research value: scene organization, input/UI patterns, simulation separation, minimap/fog concepts, and testing practices where relevant.
- Status: **technical reference only; not integrated**.
- Important: RTS mechanics are not a reason to change this project's approved grand-strategy design. Check current code and separately licensed assets before reuse.

### 3. Conquest — Godot strategy-game example
- Repository: https://github.com/argosopentech/Conquest
- Project description: open-source Risk-like strategy game, written for Godot 3.
- Repository description states MIT or CC0 licensing.
- Potential research value: older example of turn-based strategy flow and multiplayer/server separation.
- Status: **legacy reference only; not an implementation dependency**.
- Important: Godot 3 code may not be compatible with the project's Godot 4.x stack. Verify the exact license and current repository state before any reuse.

## Official technical and license references

- Godot documentation: https://docs.godotengine.org/
- Godot mobile renderer overview: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- Godot performance guidance: https://docs.godotengine.org/en/stable/tutorials/performance/index.html
- Godot license: https://godotengine.org/license/
  - Godot Engine is MIT-licensed. When redistributing the engine with the game, preserve the required copyright and license notice as described by the official license page.
- Natural Earth data and terms: https://www.naturalearthdata.com/about/terms-of-use/
  - The project's existing Natural Earth map data is recorded separately in ASSET_SOURCES.md.

## Research log

### 2026-12-11
- Reviewed public repository listings and project descriptions for OpenGS, Open RTS, and Conquest.
- Reviewed the official Godot license page.
- No code, addon, asset, or dependency from these repositories was copied or added in this research pass.
- Next step: when the map/province implementation reaches its approved milestone, inspect OpenGS source files and tests relevant to province geometry, map modes, and borders; compare with a lightweight 2D approach before proposing any adoption.
