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
- GitHub API checked 2026-12-11: public, active (not archived), GDScript, MIT license; last push surfaced as 2026-12-10.
- README describes selectable provinces, map modes, 3D map, dynamic borders, country labels, terrain, and an in-game province editor.
- Its current project configuration advertises Godot 4.6 and Forward Plus; this differs from our Godot 4.4.1 CI target and requires compatibility/performance review before any reuse.
- Potential research value: province selection/data representation, map modes, map rendering, border generation, labels, and editor workflow.
- Status: **technical reference only; not integrated**.
- Important: preserve MIT copyright/license notices for any reused code. Inspect exact files and separately licensed assets. Its 3D/Forward Plus approach must be evaluated against this project's 2D Android-first design; do not switch rendering or engine version automatically.

### 2. Open RTS — Godot 4 real-time strategy example
- Repository: https://github.com/lampe-games/godot-open-rts
- GitHub API and repository LICENSE checked 2026-12-11: public, active, GDScript, MIT license; README describes Godot 4.3 compatibility.
- README lists example systems such as AI/player matches, fog of war, minimap, movement, UI, and effects.
- Potential research value: scene organization, input/UI patterns, simulation separation, minimap/fog concepts, and testing practices where relevant.
- Status: **technical reference only; not integrated**.
- Important: RTS mechanics are not a reason to change this project's approved grand-strategy design. Preserve MIT notices if code is reused; inspect separately licensed assets.

### 3. Conquest — Godot strategy-game example
- Repository: https://github.com/argosopentech/Conquest
- Project description: open-source Risk-like strategy game, written for Godot 3.
- Repository description states MIT or CC0 licensing.
- Potential research value: older example of turn-based strategy flow and multiplayer/server separation.
- Status: **legacy reference only; not an implementation dependency**.
- Important: Godot 3 code may not be compatible with the project's Godot 4.x stack. Verify the exact license and current repository state before any reuse.

### 3. Godot Grand Strategy Map prototype (dementive/gsg)
- Repository: https://github.com/dementive/gsg
- GitHub API checked 2026-12-11: MIT license, but repository is **archived/read-only**; C++ implementation and Godot 4.5 prototype.
- README describes province ID/lookup textures, generated borders, map labels, editor tools, selection, and pathfinding.
- Status: **archived technical reference only; not integrated**.
- Important: its C++23/engine-module approach is not our GDScript stack and is not a reason to introduce a native module.

### 4. Godot Grand Strategy Map Editor (Godot Asset Library)
- Listing: https://store.godotengine.org/asset/tycro-dev/grand-strategy-map-editor/
- Listing describes a Godot 4.5 GDExtension, MIT license, and marks the surfaced version as unstable.
- Status: **research lead only; not integrated**. Compatibility with our Godot version and Android export is unverified.

### 5. Additional map implementation reference
- Repository: https://github.com/Vercix/godot-grand-strategy-map
- Search result describes a Godot map prototype using province ID textures, lookup textures, compute shaders, and shaders.
- Status: **reference only**. Before any use, inspect the current repository license and compatibility; compute-shader support/performance on target Android devices is not established.


### 6. Sparta — Godot grand strategy + tactical battle prototype
- Repository: https://github.com/Lacaedemon/sparta
- GitHub API checked 2026-12-11: public, active, GDScript, MIT license; README describes Godot 4.7.
- README describes a playable campaign map with diplomacy joined to a real-time tactical battle layer, plus architecture and replay documentation.
- Research value: campaign/simulation separation, event handoff between game layers, replay/testing architecture, and documentation discipline.
- Status: **technical reference only; not integrated**. Its tactical combat is not automatically part of our approved design.
- Android suitability and individual asset licenses still require inspection.

### 7. Grand Strategy Map GDextension — province rendering/editor tools
- Repository: https://github.com/OneBogdan01/gs-map-editor
- GitHub API checked 2026-12-11: public, active, C++, MIT license; Godot 4.5 GDExtension according to README.
- README describes province/country data editor tooling, map lookup textures, political masks, and smooth-border rendering.
- Research value: province map data pipeline, lookup textures, map editor workflow, and border-rendering approaches.
- Status: **technical reference only; not integrated**. C++ GDExtension and target-device/Android compatibility are significant constraints; prefer learning the data/rendering concepts before considering native code.

### 8. Ironbound — expanded Godot RTS derived from Open RTS
- Repository: https://github.com/destinjones/ironbound
- GitHub API checked 2026-12-11: public, active, GDScript, MIT license; README describes Godot 4.7 and a test harness.
- Research value: data-driven content, AI/simulation organization, automated scenario tests, and long-running project maintenance.
- Status: **technical reference only; not integrated**. RTS-specific mechanics are not approved additions to our grand-strategy scope.

### 9. Medieval Economy RTS — typed GDScript and test/QA reference
- Repository: https://github.com/CubaStromek/medieval-economy-rts
- GitHub API checked 2026-12-11: public, active, GDScript, AGPL-3.0; README describes Godot 4.7.
- Research value: typed GDScript patterns, renderer/control separation, synthetic tests, QA documentation, and source provenance.
- Status: **reference-only; no code reuse planned without a separate license review**. AGPL obligations are materially different from MIT and must not be overlooked.

### 10. Sovereign — large GDScript grand-strategy prototype
- Repository: https://github.com/InvestmentMDideas/sovereign-game
- GitHub API checked 2026-12-11: public, active, GDScript; README describes Godot 4.6.2, 112 nations, 193 game provinces, and 21 simulation systems.
- Research value: modular simulation systems, country/province data, map modes, and headless simulation testing.
- Status: **reference-only**. GitHub reports no repository license, so treat all code/assets as copyrighted and do not copy or adapt code unless a clear license is added and verified.


### Source-code inspection notes — 2026-12-11
These notes are based on actual source files inspected through the repositories' Git trees and file contents, not only README descriptions.

- OpenGS province pipeline:
  - `core/database/province_importer.gd` loads province definitions and history separately, assigning stable province IDs, type, RGB color, center, terrain, owner, and controller.
  - `core/game objects/province.gd` stores province identity and ownership relationships as a Resource.
  - `map/map_texture_generator.gd` builds lookup/border textures from province-color pixels, uses packed byte arrays, caches generated data, and performs bounded/partial border-distance refreshes.
  - Research lesson: a stable province-data model and a separate visual lookup map can scale better than relying only on polygon hit-testing. Its GPU/3D implementation is not automatically suitable for our Android 2D renderer.
- gs-map-editor pipeline:
  - `demo/scripts/map_render.gd` and political/province SDF shaders demonstrate lookup textures and shader-based political map rendering.
  - `demo/scripts/province_selector.gd` maps a selected surface position back to a province-map pixel and resolves the pixel color to a province ID.
  - Research lesson: province selection can be data-driven via map pixels/IDs. However, this repository uses C++ GDExtension/3D and GPU compute concepts; treat them as design references until Android Compatibility-renderer feasibility is proven.
- Sparta:
  - README documents a turn-based campaign layer joined to a tactical battle layer, replay logs, architecture documentation, and a test suite. We should study its pure campaign-state and test design only where it fits our approved systems; tactical battle gameplay is not approved by this project's scope.
- Ironbound:
  - README describes a Godot 4.7 GDScript project with moddable JSON data and a scenario test harness. Its data-driven content and reproducible scenario tests are useful engineering references; its RTS mechanics are not scope additions.
- No code, shader, addon, or asset from these repositories has been copied into this project. Any future reuse still requires exact-file license/asset review, compatibility review, attribution, and tests.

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
- Reviewed public GitHub repository metadata, README summaries, and exact LICENSE files for OpenGS and Open RTS. Confirmed MIT licensing for both.
- Checked dementive/gsg metadata: MIT license, but archived; it is a C++/Godot 4.5 prototype and therefore reference-only.
- Reviewed Godot Asset Library listing for the Grand Strategy Map Editor; listing identifies MIT but marks the surfaced version unstable.
- Reviewed Vercix map prototype as a shader/lookup-texture research lead; its license and Android suitability remain unverified.
- No code, addon, asset, or dependency from these repositories was copied or added in this research pass.
- Next step: when the map/province implementation reaches its approved milestone, inspect OpenGS source files relevant to province geometry, map modes, and borders; compare with a lightweight 2D approach before proposing any adoption.

### 2026-12-11 — expanded open-source survey
- Searched GitHub for Godot grand-strategy, province-map, campaign simulation, and reusable strategy-game code.
- Verified repository metadata: Sparta (MIT, GDScript, Godot 4.7 per README); OneBogdan01/gs-map-editor (MIT, C++ GDExtension); Ironbound (MIT, GDScript, Godot 4.7 per README); Medieval Economy RTS (AGPL-3.0, GDScript); Sovereign (no GitHub license detected; code reuse prohibited unless licensing is clarified).
- Reviewed current GitHub README search results for these projects. No source code was copied or imported during this survey.
- Highest-priority source inspections for future tasks: OpenGS and gs-map-editor for province/map rendering concepts; Sovereign and Sparta for simulation architecture and save/replay/test patterns; Ironbound for automated scenario-test design.
- A source being MIT does not mean every bundled asset has the same license; inspect file-level asset credits and notices before reuse.
