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

## Official tool and data-source references checked — 2026-12-18
These are documentation/reference sites, not new project dependencies. Consult version-matched documentation; do not blindly follow latest-version instructions.
- Godot Android export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html — CI currently uses Godot 4.4.1; pin instructions to that version for pipeline changes. The workflow already uses Java 17.
- Godot export filters: https://docs.godotengine.org/en/4.6/tutorials/export/exporting_projects.html — non-resource files such as JSON/CSV/TXT need the export include filter. This informed the GeoJSON blank-map fix; Android preset now includes *.geojson.
- Godot Asset Library: https://docs.godotengine.org/en/stable/community/asset_library/what_is_assetlib.html — assets are free to download but licenses vary; inspect each exact asset and included files.
- Godot license compliance: https://docs.godotengine.org/en/stable/about/complying_with_licenses.html — retain third-party notices/attribution where required.
- GitHub Actions workflow syntax/security: https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax — use least-privilege token permissions; keep workflows manual-only unless user approves trigger changes.
- GitHub Codespaces billing: https://docs.github.com/en/billing/concepts/product-billing/github-codespaces — personal Free accounts currently include 120 compute hours and 15 GB-month storage monthly; usage beyond quota may be billed if billing is enabled. Do not create/start one without checking billing controls and obtaining approval.
- Natural Earth terms: https://www.naturalearthdata.com/about/terms-of-use/ — official terms state vector/raster data is public domain.
- OpenStreetMap license: https://www.openstreetmap.org/copyright — ODbL requires attribution and may impose share-alike obligations on adapted databases. Not interchangeable with Natural Earth public-domain data; review before use.
- Android API table: https://developer.android.com/guide/topics/manifest/uses-sdk-element — Android 10 is API level 29. Check min/target SDK and actual device behavior; a newer target alone does not prove compatibility.

## Repository inventory audit — 2026-12-18
- Live tree contains 43 tracked files: Godot/GDScript project; three GitHub Actions workflows (Android APK, GDScript lint, Godot validation); eight GDScript test files; one shell test runner; one Python world-data validator; GeoJSON and JSON game data.
- No addons/ directory, plugin.cfg, or external runtime package manifest/dependency lockfile was found in the tracked tree.
- Existing tools: GitHub version control; Actions CI/lint/Android debug APK workflows; Godot 4.4.1 headless validation target; Python world-data validator; test runner; Natural Earth country data. Do not recommend installing these again.
- Codespaces, Colab, external Godot addons, and third-party runtime libraries are not currently part of the tracked project. Their absence is not a problem by itself; evaluate only when a concrete task needs them.
- This is a tracked-file/configuration inventory, not a full historical security audit or physical-device compatibility certification.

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


## 11. Broader UI, graphics, and reusable Godot code research — 2026-12-11

This section expands the research scope beyond strategy-map repositories. These are candidates/reference projects, not automatically approved dependencies. No source code, plugin, theme, or artwork from this section has been copied into our game.

### UI framework and touch-first HUD

#### GoHUD — broad Godot 4.7+ game UI toolkit
- Repository: https://github.com/thruthesky/gohud
- Checked 2026-12-11: active public repository; GitHub metadata and LICENSE report MIT; README says Godot 4.7+, pure GDScript, touch/safe-area aware; current README describes version 1.3.0 and 14 themes.
- Relevant features: menus, dialogs, sheets, forms, HUD bars, lists, tabs, quick slots, virtual joystick, icons, responsive behavior, localization, accessibility.
- Why it matters: the closest researched candidate for a coherent touch-friendly UI toolkit rather than hand-drawing every HUD element.
- Risks: broad toolkit may be more than this map prototype needs; user project CI currently targets Godot 4.4.1 while the user has shown Godot 4.8.stable. Asset Store currently marks the surfaced version unstable. Check release stability, exact package size, performance, and individual icon/art licenses before adoption.
- Status: **high-priority evaluation candidate; not integrated**. First make a minimal isolated test with only required widgets and verify on Godot 4.8 / Android before deciding whether to add it.

#### Themey — Godot UI themes and artwork
- Repository: https://github.com/wadlo/Themey
- Checked 2026-12-11: active public Godot 4.x project; MIT LICENSE for code/non-image files. README states graphics are CC0 except `src/material`, which is Apache 2.0.
- Includes .tres themes and associated graphics; surfaced styles include Clashy vector UI and Spacey clean/sci-fi UI.
- Why it matters: reusable theme resources and visual skinning may improve consistency without building every button/panel texture ourselves.
- Risks: inspect individual font licenses and all artwork provenance; Material icon files retain Apache 2.0 requirements. The available styles may need adaptation to the approved grand-strategy visual direction.
- Status: **high-priority visual reference; selected files not yet integrated**.

#### GTML — HTML/CSS-like Godot UI authoring
- Repository: https://github.com/Niekvdm/godot-plugins-gtml
- GitHub repository metadata reports MIT; README describes a Godot 4 plugin with reactive bindings, CSS/flexbox, live reload, and examples for HUDs, inventory, and settings.
- Why it matters: a possible way to build complex panels with declarative layout and reduce repetitive GDScript UI wiring.
- Risks: adds a UI framework and parsing/runtime layer; exact license file and minimum Godot version must be verified before reuse. Not automatically better than native Godot Control nodes or GoHUD.
- Status: **comparison reference only; not integrated**.

#### dot-ui — screen stack and settings/HUD components
- Repository: https://github.com/modcommunity/dot-ui
- Search result describes Godot 4 screens/HUD/menus, screen stack, settings panel, rebinding, and data-driven HUD. GitHub repository metadata did not expose a license and a LICENSE file was not verified during this pass.
- Status: **reference-only; no code reuse until a clear license and exact version are verified**.

### Visual theme / main menu reference

#### Godot Main Menu template
- Repository: https://github.com/jackboyman01/Godot-Main-Menu
- Checked 2026-12-11: public, active, MIT LICENSE; README describes Godot 4.6, start/options/credits/exit, fade transitions, audio settings, and settings saved to user://.
- README identifies bundled Manrope font under SIL Open Font License and includes the font license file.
- Why it matters: practical reference for menu navigation, transitions, audio sliders, settings persistence, and typography.
- Status: **reference only; not integrated**. It is a template, not a complete game UI; inspect exact font notice if font is ever reused.

### Map rendering, editor workflow, and persistence

#### Crusade — 2D Godot map/editor engineering
- Repository: https://github.com/saman-mb/crusade-rts
- Checked 2026-12-11: active public GDScript project; MIT LICENSE; README identifies Godot 4.4.1 and headless-tested core.
- Actual source tree includes map schema/validator/serializer/migrator/file I/O, coordinate and camera math, navigation graph, terrain rendering, and an in-game editor with undo/redo.
- Why it matters: strong code-level reference for versioned JSON map data, validation/migration, crash-safe save patterns, coordinate picking, editor commands, and headless tests.
- Risks: it is an isometric RTS, not a geographic grand-strategy map. Its art assets may have separate provenance/licenses; do not copy bundled textures until their individual terms are verified.
- Status: **high-priority engineering reference; not integrated**.

#### Godot Inventory System
- Repository: https://github.com/CodingQuests/godot-inventory-system
- Checked 2026-12-11: active public GDScript repository; MIT LICENSE; README says Godot 4.7+ and Compatibility renderer.
- Actual source tree separates inventory data/logic from GUI scenes and includes item resources, slot UI, and save/load demo.
- Why it matters: later reference for data/UI separation and reusable data-driven panels if an already-approved game system needs it.
- Status: **future reference only; not relevant to current map milestone**. Demo artwork comes from Kenney Tiny Dungeon and must retain its separate attribution/license terms.

### Research decision — what to evaluate first
1. **Map/province pipeline:** OpenGS + Province Map Builder + gs-map-editor, while preferring a 2D/GDScript/mobile-compatible route over 3D/GDExtension/GPU-compute dependencies.
2. **Touch HUD and menus:** GoHUD first, Themey for theme resources, and the simple Main Menu template for navigation/settings patterns. Compare with native Godot Control nodes before adopting any framework.
3. **Map data, serialization, and testing:** Crusade's schema/validator/migrator/serializer and headless-tested pure-core patterns.
4. **Simulation architecture:** Sparta, Ironbound, and Sovereign as documented earlier, with strict license checks.
5. **Art and fonts:** evaluate exact files, not just source sites; record asset-level license and attribution separately.

No project listed here is being copied wholesale. Any integration must be a minimal, isolated, tested selection and must not add unapproved game features or change the approved architecture.


### 12. Additional code, save/load, settings, graphics and asset research — 2026-12-11

#### Pixel UI Free — ready-made Godot theme and icons
- Asset Library: https://godotengine.org/asset-library/asset/5494
- Asset page checked 2026-12-11: Godot 4.3–4.7; tested with Forward+, Mobile, and Compatibility renderers; plain Theme resource, no scripts.
- License: CC BY 4.0. Required credit: `Pixel UI Free by heyheythere - https://heyheythere.itch.io/pixel-ui-free - CC BY 4.0`.
- Includes a pixel-style wood UI theme, buttons, tabs, sliders, fields, panels, popups, 20 icons and pixel font.
- Status: **visual reference only; not integrated**. Its pixel-art appearance may not fit the intended grand-strategy visual direction without restyling.

#### SaveMadeEasy — compact Godot save/load plugin
- Repository: https://github.com/AdamKormos/SaveMadeEasy
- GitHub metadata and LICENSE checked 2026-12-11: public GDScript, MIT, active.
- README describes nested Dictionary values, Resources, arrays, automatic loading, and encrypted save files.
- Caution: README notes dictionary-key/type-casting limitations; encryption tied to OS ID may make save portability/backups less convenient.
- Status: **save-system reference only; not integrated**.

#### CodingQuests Godot Save System — versioned slot saves
- Repository: https://github.com/CodingQuests/godot-save-system
- Checked 2026-12-11: public GDScript, MIT. README requires Godot 4.7+ and reports testing on Godot 4.7.2 Windows only; Compatibility renderer.
- README describes slot metadata, atomic temporary-file writes, persistent-node state, removed-object tracking, migration hooks, and error reporting.
- Status: **high-priority future save architecture reference; not integrated**. Adapt versioned/atomic serialization principles, not necessarily its node-persistence pattern; desktop-only test evidence is insufficient for Android claims.

#### Settings Menu Lite — settings panel and persistence
- Repository: https://github.com/godot-forge/settings-menu-lite-godot
- Checked 2026-12-11: public GDScript, MIT LICENSE.txt.
- README describes a settings screen with master volume, fullscreen, VSync, resolution, and ConfigFile persistence.
- Status: **reference only; not integrated**. Fullscreen/resolution are desktop-centric and should not be copied as-is into Android UI.

#### GTML — declarative UI plugin
- Repository: https://github.com/Niekvdm/godot-plugins-gtml
- Checked 2026-12-11: public GDScript, GitHub metadata reports MIT; exact LICENSE.md checked and is MIT.
- README describes HTML/CSS-like UI authoring, reactive state bindings, flexbox, transitions, and live reload.
- Status: **comparison reference only**. It adds a UI runtime/parser; compare against native Godot Control nodes and GoHUD before adoption.

#### Free Game Dev Assets — curated asset catalogue
- Repository: https://github.com/TMHSDigital/Free-Game-Dev-Assets
- GitHub metadata checked 2026-12-11: public, CC0-1.0 catalog dataset, active. It links to external assets and records their licenses; it does not rehost those assets.
- Status: **research/discovery index only; not game content**. The catalog's CC0 license applies to catalog data, not automatically to linked assets. Verify every original asset license and credit line independently.

#### GoHUD and Themey follow-up compatibility notes
- GoHUD: official GitHub/Asset Store descriptions specify Godot 4.7+; surfaced package is 1.3.0 / 2.52 MB and marked unstable in the Asset Store. It advertises touch/safe-area support, 14 presets and many widgets. Docs say physical Android/iOS devices were not part of the surfaced test run. Promising disposable compatibility-test candidate, **not a confirmed Android-ready dependency**.
- Themey: code/non-image files MIT; most graphics CC0; `src/material` graphics Apache 2.0. Inspect font licenses individually.
- User editor screenshot: Godot 4.8.stable; CI: Godot 4.4.1. GoHUD's 4.7+ floor aligns more closely with the user's editor, but CI compatibility must be decided before integration.

### 13. Current research-based selection guidance
- **Map:** OpenGS and Province Map Builder remain top province-map candidates; use Crusade for data schema, serialization, editor/undo, coordinate math and automated-test patterns. Avoid C++ GDExtension or GPU-compute dependency until Android Compatibility-renderer testing proves it worthwhile.
- **UI:** compare native Godot Control nodes, GoHUD, and Themey. Prefer individual Themey theme resources or a small subset over a broad framework if that achieves the visual goal. Do not install GoHUD solely because it has many widgets; test exact controls, package size, version and touch behavior first.
- **Graphics:** inspect CC0/CC BY asset packs for grand-strategy icons, map symbols, terrain, flags and UI ornamentation. Record per-asset credits and licenses. Pixel UI Free is a style reference, not necessarily the final art direction.
- **Save/settings:** study CodingQuests Save System for versioned/atomic writes, SaveMadeEasy for nested-data convenience, and Settings Menu Lite for ConfigFile patterns. Build the game's save schema around country/province/simulation state rather than assuming every world entity is a scene node.
- **No wholesale imports:** do not add whole sample games, sample scenes, demo assets, unrelated inventories or RTS gameplay. Integrate only a specific reviewed component after it proves value.
- **Research boundary:** a public repository, MIT label, or asset-catalog listing does not prove every bundled font, icon, texture, or third-party file has the same license. Inspect exact files and preserve required notices.


## 14. Comprehensive research pass — 2026-12-11 (research-only; no game changes)

This is a dated research snapshot for future chats. Treat this section and the earlier sections as the completed baseline; do not repeat broad discovery unless a source is stale, a specific task needs deeper inspection, or a better alternative has appeared. The current research-only phase remains locked: no implementation code, scenes, project settings, plugins, or assets were changed by this research pass.

### 14.1 Strategic map and province pipeline

**Current strongest research candidates**
1. **Province Map Builder** — https://godotengine.org/asset-library/asset/4973  
   Asset Library listing: version 0.3.1, Godot 4.6, MIT, dated 2026-04-21. It builds province maps from a source image, divides it into region layers, stores metadata per region, and renders an interactive map at runtime. This is the closest concept match for a 2D province authoring pipeline. Before adoption, inspect the downloadable source, exact file tree, map format, hit-testing, and actual mobile runtime behavior. Candidate, not integrated.
2. **OpenGS** — https://github.com/Thomas-Holtvedt/opengs  
   Previously inspected GDScript MIT project; province importer, stable IDs, Resource model, lookup/border texture generation and cache are useful source-level references. Its 3D/Forward+ direction is not a reason to switch our 2D Android project. Candidate/reference, not integrated.
3. **Crusade** — https://github.com/saman-mb/crusade-rts  
   Previously inspected MIT/GDScript/Godot 4.4.1 source. Useful map schema validation, serialization/migration, coordinate math, editor/undo, navigation graph and headless tests. Isometric RTS architecture is reference-only.
4. **GS Map Editor** — https://store.godotengine.org/asset/tycro-dev/grand-strategy-map-editor/  
   Asset Store lists MIT, Godot 4.4 minimum, 30.95 MB, C++ GDExtension, unstable version. Lookup textures and smooth border pipeline are useful ideas, but native extension/compute requirements and unstable status make it a risky Android dependency. Reference-only.
5. **dementive/gsg** — https://github.com/dementive/gsg  
   Archived C++/Godot 4.5 MIT prototype. Useful province ID/lookup texture and borders research; not an adoption candidate for our GDScript stack.

**Architecture conclusion (research recommendation, not approved implementation):** Keep province metadata/data independent from map pixels and rendering. Evaluate a 2D image-based region ID map with stable integer IDs, a separate province metadata database, and precomputed selection/bounds/indexing. Benchmark polygon hit-testing vs image/ID lookup on representative Android hardware before choosing. Avoid compute shaders/GDExtension as baseline because the current project uses Compatibility renderer; Godot's renderer comparison says Compatibility does not support compute shaders.

### 14.2 Simulation and strategy architecture

- **Sparta** — https://github.com/Lacaedemon/sparta — MIT/GDScript, Godot 4.7 claim; campaign-state/replay and test architecture are useful, but tactical layer is outside our approved scope unless already documented.
- **Ironbound** — https://github.com/destinjones/ironbound — MIT/GDScript, Godot 4.7 claim; JSON data-driven content and scenario test harness are useful engineering patterns, not gameplay additions.
- **Sovereign** — https://github.com/InvestmentMDideas/sovereign-game — public GDScript prototype, license not verified; inspect ideas only, no code reuse.
- **Open RTS** — https://github.com/lampe-games/godot-open-rts — MIT/GDScript, Godot 4.3 claim; scene/input/AI/minimap/fog examples are generic references only.
- **Medieval Economy RTS** — https://github.com/CubaStromek/medieval-economy-rts — AGPL-3.0; no reuse without a deliberate legal review.
- **Grand Strategy Maker** — https://github.com/SamTheBlow/grand-strategy-maker — MIT was previously reported; use as a data/editor reference only after current source/version verification.
- **Conquest** — https://github.com/argosopentech/Conquest — Godot 3-era legacy; not suitable as a direct Godot 4 dependency.

**Architecture conclusion:** A deterministic, testable simulation core separated from Godot Nodes/UI is the strongest general direction to evaluate. Keep content in validated data files/resources with stable IDs and explicit schema versions. Use reproducible scenario tests for country/province state transitions. These are engineering recommendations, not new game features.

### 14.3 UI, HUD, themes and menus

1. **GoHUD** — https://github.com/thruthesky/gohud  
   README says Godot 4.7+, pure GDScript, MIT, 14 presets, touch targets, safe area, RTL, localization and 1,287 icons. Strongest all-in-one UI toolkit candidate. Physical Android device compatibility/performance is not proven by the README; test a tiny isolated sample before adoption. Do not assume all bundled icons/skins share code license without checking asset notices.
2. **Them​​ey** — https://github.com/wadlo/Themey  
   Godot 4.x themes. Repository states code/non-image files MIT; graphics mostly CC0 except `src/material` under Apache 2.0. Strong modular visual-theme candidate; inspect exact theme and fonts individually.
3. **GTML** — https://github.com/Niekvdm/godot-plugins-gtml  
   MIT; HTML/CSS-like reactive UI authoring and flexbox. Interesting but introduces a parser/runtime layer; compare against native Control nodes before adoption.
4. **Godot Main Menu** — https://github.com/jackboyman01/Godot-Main-Menu  
   MIT template; Godot 4.6 claim. Useful navigation/settings persistence example; not a complete UI system.
5. **Settings Menu Lite** — https://github.com/godot-forge/settings-menu-lite-godot  
   MIT. ConfigFile/settings UI reference; desktop-only options such as resolution/fullscreen must not be copied blindly to mobile.
6. **Pixel UI Free** — https://godotengine.org/asset-library/asset/5494  
   Asset Library page states CC BY 4.0, Godot 4.3–4.7, tested on Forward+, Mobile and Compatibility; plain Theme resource with buttons, panels, tabs and 20 icons. Its pixel look may not match the game's eventual visual direction; credit line is required if used.
7. **Theme Assist** — https://store.godotengine.org/asset/undiscovered-entertainment/theme-assist/  
   Asset Store lists MIT, Godot 4.4+, 526 KB, version 2.3.0-beta, explicitly marked unstable. Worth a later quick comparison with Themey, but not a dependency until stability and source are checked.

**UI conclusion:** First compare native Godot Control/Theme with a small Themey theme subset and GoHUD's exact required widgets. Avoid adopting multiple overlapping UI frameworks. Prioritize landscape safe-area layout, large touch targets, scalable text, responsive side/top panels, and low draw-call/texture overhead. Do not settle the visual art direction from a generic demo theme.

### 14.4 Save/load, settings and persistence

- **CodingQuests Godot Save System** — https://github.com/CodingQuests/godot-save-system — MIT, Godot 4.7+ claim; versioned slots, metadata, atomic temp-file writes, migrations and error handling. README reports Windows testing; Android remains unverified.
- **SaveMadeEasy** — https://github.com/AdamKormos/SaveMadeEasy — MIT; convenient nested data/Resource save patterns, but README notes limitations and OS-ID-bound encryption tradeoffs.
- **Settings Menu Lite** — above; ConfigFile settings patterns only.
- **Crusade** — above; map schema, serializer, validator and migrator examples.

**Conclusion:** Research a versioned save schema for simulation state (world date, country/province IDs, ownership/state, approved economic/military data) rather than serializing the whole scene tree. Use atomic writes, backups/slot metadata, schema migrations, validation and corruption/error handling. Exact save fields must follow GAME_FEATURES.md and are not being designed/implemented in this research phase.

### 14.5 Art, icons, fonts, maps and asset discovery

- **Kenney** — https://kenney.nl/assets — strong CC0 source for UI/icon packs and generic game art; verify each pack page and include source record.
- **Quaternius** — https://quaternius.com/ — useful free stylized 3D assets; verify pack-specific license and mobile polygon/texture budgets.
- **Poly Haven** — https://polyhaven.com/ — CC0 textures/HDRIs/models; likely more relevant if a 3D visual layer is later approved.
- **ambientCG** — https://ambientcg.com/ — CC0 PBR materials; use selectively, likely not a priority for a 2D strategy map.
- **Tabler Icons** — https://tabler.io/icons — MIT icon library; verify package/version and preserve license notice.
- **Google Fonts** — https://fonts.google.com/ — check each font family’s license (often OFL, but do not assume); retain OFL text with redistributed fonts.
- **OpenGameArt** — https://opengameart.org/ — mixed licenses; per-asset verification mandatory.
- **Free Game Dev Assets catalog** — https://github.com/TMHSDigital/Free-Game-Dev-Assets — curated catalog links to external resources and records licenses. The catalog data license does not relicense the linked assets. Strong discovery index; verify the original asset page for every candidate.
- **Natural Earth** — https://www.naturalearthdata.com/ — current world-country data source in project; verify exact dataset scale/version and terms when replacing/updating.
- **Classic Dark Fantasy RPG UI Kit** — https://amompharetus.itch.io/classic-dark-fantasy-rpg-ui-kit — surfaced as CC0 with OFL fonts, but it is an RPG kit and not a confirmed fit for grand strategy; treat as an optional visual inspiration only, not a selected asset.
- **Neon Harbor** — https://github.com/chmod36/neon-harbor — active Godot 4.7 sample with useful documented Kenney CC0 and OFL font provenance, but its own code/content licenses are noncommercial; do not reuse its code/content. Its credits layout is a useful example of vendor-license documentation.

**Asset conclusion:** Prefer clean, readable, restrained strategy-map visual language over unrelated fantasy RPG inventory art. Prioritize map labels, terrain, country/province symbols, neutral/selected/contested state palettes, UI frame assets, and readable fonts. Every actual asset must have its own exact license and credit record. Do not download/import assets during the research-only phase.

### 14.6 Official Godot mobile and renderer findings

- Official renderer overview: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html  
  Compatibility is intended for older/low-end mobile and 2D; Mobile is intended for newer Vulkan-capable mobile devices; Forward+ is desktop-focused and not the default choice for this Android-first project. Compatibility has widest reach and does not support compute shaders. This supports keeping current Compatibility as the conservative baseline until actual device benchmarks justify a change.
- Official system requirements: https://docs.godotengine.org/en/stable/about/system_requirements.html  
  Godot's editor requirements are separate from exported-game requirements. Its current stable page lists minimum Android editor hardware and OS by renderer; do not infer the user's phone runtime capability from the editor running. Target exported game performance must be tested separately.
- Godot mobile update: https://godotengine.org/article/godot-mobile-update-apr-2026/  
  Mobile GPU/driver diversity is a real stability issue; test on actual target devices and avoid assuming a single renderer result generalizes.
- Official docs should be rechecked against the project's actual Godot version before a future implementation decision.

### 14.7 Ranked candidate decisions (research ranking only)

| Area | First candidate to evaluate | Alternative | Current decision |
|---|---|---|---|
| 2D provinces | Province Map Builder | OpenGS data pipeline; Crusade editor/data patterns | No adoption yet |
| Province renderer | Native 2D ID-map or polygon benchmark | GS Map Editor lookup/shader concepts | Keep Compatibility-friendly baseline |
| Simulation/testing | Pure GDScript state core + scenario tests inspired by Ironbound/Sparta | Crusade validators | Architecture recommendation only |
| Touch UI | Native Godot Control vs GoHUD sample | Themey theme subset | No framework selected |
| Visual themes | Themey | Pixel UI Free / Theme Assist | No art direction locked |
| Save/load | Versioned/atomic save principles from CodingQuests | SaveMadeEasy patterns | No plugin selected |
| Asset discovery | Free Game Dev Assets catalog + Kenney/Tabler/Google Fonts | OpenGameArt per-asset | No assets imported |

### 14.8 Explicit exclusions and open gaps
- No source repository was copied wholesale; no code, shader, plugin, font, theme, texture, sound or other asset from this research pass was imported into the game.
- Public visibility does not mean open source. Missing license = no copying.
- MIT on repository code does not automatically license bundled fonts, artwork, sound or third-party libraries.
- AGPL and noncommercial licenses require separate legal review and are not assumed compatible.
- GDExtension, compute shaders, Forward+ and large UI frameworks require real Android build/performance evidence before use.
- The current map dataset is 177 country-level Natural Earth features, not a playable province map. No province source dataset has yet been selected for actual integration.
- No verified Android FPS, RAM, battery, APK size, input latency, save reliability, or low-end device benchmark exists.
- Exact final visual direction and asset selection remain open; do not silently turn these research references into approved design requirements.

### 14.9 New-chat no-repeat contract
A new AI session must:
1. Read this entire RESEARCH_SOURCES.md and CONTINUE_HERE.md before searching broadly.
2. Treat this dated research snapshot as the completed baseline and not repeat the same general repository discovery.
3. Verify the latest repo commit and source status. Only search again when a specific implementation question requires deeper file inspection, a listed source has changed, or a demonstrably better candidate is needed.
4. Continue from the explicit next step in CONTINUE_HERE.md.
5. Keep the research-only lock in place until the user explicitly authorizes implementation.


## 15. Source-level deep dive — 2026-12-11 (research only)

This pass inspected actual source files at pinned upstream commits. No source code, assets, scenes, project settings, or dependencies were copied into Grand Strategy Mobile.

### 15.1 OpenGS — province IDs, lookup map, rendering pipeline
- Repository: https://github.com/Thomas-Holtvedt/opengs
- Inspected upstream commit: 8cf999c27912b22ca629811b6811e714ec7f1f99 (2026-11-26); exact LICENSE inspected: MIT, copyright Thomas-Holtvedt 2025.
- Actual files inspected: core/database/province_importer.gd, core/game objects/province.gd, map/map.gd, map/map_texture_generator.gd, map/map_texture_cache.gd.
- Confirmed patterns: province definitions populate stable ID-to-province and color-to-province dictionaries; province metadata is held in a Resource class (ID, type, color, center, terrain, owner/controller); map pixel colors are converted into a compact lookup texture; province/territory/country border masks and SDF textures are generated; source-map bytes are hashed for disk-cache identity; map selection samples the province image and resolves its color through the lookup mapping.
- Platform risk: the renderer uses a 3D map scene, shader materials, GPU Jump Flooding SDF generation, and texture operations. It is not a drop-in match for this project's 2D GDScript + Compatibility baseline. Do not inherit this rendering stack without a separately approved and measured Android case.
- Conclusion: stable IDs and the lookup-table/data separation are useful references. The full texture/SDF pipeline remains reference-only. No code reuse approved.

### 15.2 Crusade — data schema, validation, migration, persistence, tests
- Repository: https://github.com/saman-mb/crusade-rts
- Inspected upstream commit: e4929c8a5c48748b2d7905089b908393a2820966; repository LICENSE exists and was recorded as MIT in the earlier license review.
- Actual files inspected: src/core/map_schema.gd, map_validator.gd, map_migrator.gd, map_file_io.gd, map_loader.gd, map_serializer.gd, and src/core/tests/test_map_roundtrip.gd.
- Confirmed patterns: central versioned JSON schema; stable field constants; deep-copy migration that preserves future schema versions for rejection; guarded validation that drops malformed cells with diagnostics before mutating live map nodes; validation of referenced tile/source IDs and coordinate bounds; temp-file + backup + rename save pattern; and round-trip tests that compare loaded map data to source data.
- Scope/platform caveat: this code is centered on isometric TileMapLayer/TileSet data, not a geographic country/province polygon map. Tile-specific schema/editor code should not be copied. General patterns (schema versioning, defensive validation, migrations, diagnostics, atomic-write strategy, deterministic tests) are concepts only; Android filesystem semantics need device validation.
- The test file and infrastructure were inspected, but no Crusade test suite was executed during this research pass.

### 15.3 Updated research-only next step
1. Reconcile stale implementation-oriented handoff text in CONTINUE_HERE.md and PROGRESS.md with the research-only phase lock.
2. Complete targeted source/license review of remaining gaps: Province Map Builder source package, GoHUD/Themey exact source/assets, and GS Map Editor native extension requirements.
3. Prepare an evidence-based comparison of cached polygons vs ID-map lookup and native Control vs one minimal UI sample, separating Android risks from verified facts.
4. Report unresolved choices to the user. Do not modify game code, scenes, project settings, imported assets, or approved gameplay/architecture documents until explicit implementation authorization.

Status: source-level research expanded; no implementation authorization inferred.


## 16. Targeted add-on and editor-source verification — 2026-12-11

### 16.1 Province Map Builder — exact package/source discovery
- Official Godot Asset Store page: https://store.godotengine.org/asset/oskar-unn/province-map-builder/
- Source repository: https://gitlab.com/OskarUnn/province-map-builder
- Asset page identifies v0.3.1, MIT, 71.63 KB download, minimum Godot 4.6 and maximum 4.6.3; publisher marks it **unstable** and there are no reviews. The page describes editable land outline polygons, hierarchical layers, Voronoi/Lloyd subdivision, typed metadata, paint/inspect editor modes, runtime click signals and pathfinding.
- The GitLab project landing page was opened, but its full source tree/package and Android runtime behavior were not verified in this pass. This remains a high-priority *evaluation candidate*, not an approved dependency. Important version caution: user's observed editor is 4.8.stable, while the listed package range ends at 4.6.3; do not assume compatibility.

### 16.2 Additional province authoring candidate — Map Province Creator
- Official Asset Library listing: https://godotengine.org/asset-library/asset/4733
- Listing says v0.2.0, MIT, Godot 4.4, community support, updated 2026-07-14. A secondary listing describes it as a Godot add-on for designing provinces. Exact source code, maintenance, data export, and Android suitability have not yet been inspected.
- Status: **new discovery; unverified candidate only**. Compare it against Province Map Builder before selecting a province-authoring workflow.

### 16.3 GoHUD — refreshed source, license and test evidence
- Repository: https://github.com/thruthesky/gohud
- Inspected current repository tree at commit `bb04e49a0bf30303d23f2e884c6a34ce1d118b1c`; `LICENSE` inspected: MIT, copyright 2026 JaeHo Song. `plugin.cfg` identifies version 1.3.0 and Godot 4.7+ as the supported floor.
- Current official docs/search surfaced 14 presets, pure GDScript, safe-area and virtual-keyboard handling, 48 dp touch targets, RTL/localization, and a substantial headless test suite. A recent project page reports 2,080 checks per viewport and other suite checks, but explicitly says physical Android/iOS devices were not tested; this is upstream-reported test evidence, not independently run by this project.
- Compatibility implication: the user's Godot 4.8 editor meets the stated minimum, but CI remains on Godot 4.4.1 and therefore cannot parse/use GoHUD 1.3.0. Adopting it would require an engine/CI version decision or a separate isolated compatibility sample. No adoption recommended before that is resolved.
- Status: **strong UI candidate for isolated evaluation only; not integrated**. Check exact bundled font/icon notices before redistribution even though the repository describes MIT coverage for code/artwork and OFL for bundled fonts.

### 16.4 Themey — exact asset-license separation
- Repository: https://github.com/wadlo/Themey
- Inspected current tree at commit `678c5574b3a9274437c0c1e0ac15395056b5fc5f`; exact `LICENSE` inspected: MIT for code/non-image files. Exact `IMAGES_LICENSE` inspected: CC0 for image files except the MaterialIcons folder. MaterialIcons carries its own Apache 2.0 notice.
- The package includes themed `.tres` resources and image files; a bundled font appears in the Clashy theme, so its own font license still needs inspection before use.
- Status: **modular visual-theme candidate; not integrated**. The Spacey and Clashy styles need visual fit review; do not assume every file inherits MIT or CC0.

### 16.5 GS Map Editor — verified native extension and compute dependency
- Repository: https://github.com/OneBogdan01/gs-map-editor
- Inspected current tree at commit `77fbbdd49af5d8a0e20bed5758049910d69e0ce4`; exact `LICENSE.md` inspected: MIT, copyright 2025 Bogdan Mocanu.
- Actual `addons/map_editor/map_editor.gdextension` lists Android ARM64 and x86_64 shared-library targets as well as desktop targets. `src/include/compute_helper.hpp` uses Godot RenderingDevice compute APIs and GPU resources. Asset Store listing identifies the project as a 30.95 MB unstable Godot 4.5 GDExtension and describes compute-based map texture generation.
- Updated assessment: Android binaries are declared in the extension manifest, so it is inaccurate to say it has no Android target. However, a manifest entry does not prove a working Android build or compatibility with this project's Compatibility renderer/devices. The explicit compute path remains a substantial risk and must be verified from release artifacts and device tests before any use.
- Status: **reference-only / high-risk dependency; not integrated**.

### 16.6 Updated research priorities
1. Inspect Province Map Builder's downloadable source and Map Province Creator source/export format; compare them against the existing 177-country GeoJSON and the actual need for hand-authored strategic provinces.
2. Resolve the engine-version/testing mismatch before any UI dependency decision: project CI is Godot 4.4.1, user editor is 4.8.stable, GoHUD 1.3.0 requires 4.7+.
3. Compare a small native Godot Control/Theme sample with GoHUD and Themey without modifying the game project. Verify the individual assets and fonts.
4. Keep GS Map Editor as a technical reference unless its Android compute/renderer path is proven on target devices.
5. Keep all project implementation, asset imports, project setting changes, and dependency decisions blocked until the user explicitly authorizes implementation.


## 17. Map authoring and rendering trade-offs — 2026-12-11

### 17.1 Inspecting the project's actual current map implementation
- Inspected `scripts/main.gd` and `project.godot` at the live project head. The current map is a 2D GDScript renderer using Natural Earth GeoJSON (177 country features), one cached outer ring per polygon part, cached geographic bounding rectangles, `Geometry2D.is_point_in_polygon` for selection, and direct `draw_colored_polygon`/`draw_polyline` calls.
- The cache avoids rebuilding coordinate arrays during each selection and drawing pass. It does **not** spatially index countries: selection still loops through all cached shapes and performs bounding-box rejection before point-in-polygon. There is no province-ID raster, province geometry, or adjacency graph in the current project.
- The current importer reads only `polygon[0]` (outer ring), so GeoJSON interior holes are not represented. This is a known limitation to retain in future map-format evaluations, not a change to implement during research.

### 17.2 Cached polygons vs province-ID lookup texture — comparison, not a decision
- Cached polygons (current approach): keeps source geometry editable and compact for the existing low-detail 177-country overview; no texture-generation pipeline or GPU compute is required; selection cost depends on candidate polygon count and vertex count, with the current bounding-rectangle early rejection. It will need spatial partitioning/LOD or another strategy if the map grows to many thousands of provinces.
- Province-ID lookup raster (OpenGS reference): can make point selection a pixel/color lookup and support region/border masks, but requires a canonical raster resolution, stable ID-to-color mapping, texture memory, import/bake tooling, and careful handling of coastlines, narrow regions, antialiasing, and IDs. OpenGS's inspected border/SDF pipeline relies on rendering/texture processing and GPU Jump Flooding; it is not directly suitable for the current Compatibility renderer baseline.
- A hybrid is technically possible (polygon source of truth + generated ID raster for hit testing), but adds pipeline complexity and duplicated representations. No evidence yet proves that this is necessary for the project's actual province count or target Android devices.
- Research conclusion: **retain cached polygons as the baseline reference for the current prototype; do not switch architecture now.** Re-evaluate only after a representative province dataset and measurable Android profiling exist. This is a technical recommendation, not an approved architecture change.

### 17.3 Province authoring candidates — current evidence
- Province Map Builder official Asset Library entry: https://godotengine.org/asset-library/asset/4973 — v0.3.1, MIT, Godot 4.6, Community, listed 2026-04-21. The associated project documentation describes image-outline import, hierarchical layers (e.g. continent/country/province), Voronoi subdivision with Lloyd relaxation, typed region metadata, editor paint/inspect modes, runtime click/query/mutation API and region pathfinding. The project is associated with https://gitlab.com/OskarUnn/province-map-builder and docs at https://oskarunn.gitlab.io/province-map-builder/.
- Exact GitLab repository package/source and its current license file could not be fetched in this environment. The MIT status above is the Asset Library listing, not an independent source-file license audit. The listing's Godot 4.6 floor and Community support status make it a candidate for a separate copy-only evaluation, not an approved dependency for the user's 4.8 editor/4.4.1 CI mix.
- Map Province Creator official Asset Library entry: https://godotengine.org/asset-library/asset/4733 — v0.2.0, MIT, Godot 4.4, Community, author VoxelChicken, listed 2026-07-14; no ratings surfaced. The listing's View files link resolves to https://codeberg.org/VoxelChicken/Godot-MapProvinceCreator, but the source host was inaccessible in this research environment. Capabilities beyond “design map provinces”, package internals, export format, maintenance and Android suitability remain unverified.
- Comparison: Province Map Builder has substantially more documented workflow detail and runtime functionality; Map Province Creator has a lower stated engine floor but too little verified technical evidence to recommend it. Neither is selected or integrated.

### 17.4 Native Godot UI vs GoHUD/Themey
- Native Godot Control + Theme: no third-party dependency, naturally aligned with the project's GDScript/engine baseline, and enough built-in controls to build a strategy HUD. It requires project-specific layout/styling work but minimizes version and plugin risk. No native UI prototype has been built in this research-only phase.
- GoHUD: MIT code; inspected plugin.cfg at upstream tree commit `bb04e49a0bf30303d23f2e884c6a34ce1d118b1c`; version 1.3.0 declares Godot 4.7+ support. Stronger ready-made mobile features (safe area, keyboard awareness, touch targets, RTL) but it conflicts with the current Godot 4.4.1 CI floor unless engine/CI compatibility is resolved. Its Android device support is not verified here.
- Themey: MIT code and CC0 image files except MaterialIcons, which has a separate Apache 2.0 notice; bundled font license remains to be checked. It offers theme assets more than a complete strategy UI system. Individual asset licenses must be honored.
- Recommendation for later evaluation: use native Control/Theme as the compatibility baseline; test GoHUD in a separate throwaway project only if the team first resolves the engine version floor. Use Themey selectively as a visual reference or individual asset candidate after font/asset license checks. No dependency is approved.

### 17.5 Official Godot Android/rendering facts
- Official renderer docs state Compatibility supports low-end/mobile hardware and 2D, while RenderingDevice is unavailable in Compatibility; Mobile renderer uses RenderingDevice and supports compute shaders, with a performance caveat on older devices. This supports keeping compute-heavy GDExtension paths out of the current Compatibility baseline unless separately justified and tested.
- Official Android editor docs say GDExtension plugins require the developer to provide native Android binaries. A manifest declaring Android library paths is therefore not proof that binaries exist, load, or work on the target device.
- Sources: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html and https://docs.godotengine.org/en/4.7/tutorials/editor/using_the_android_editor.html.

### 17.6 Research status and next exact task
- Broad discovery and the main source-level comparisons are complete enough to avoid repeating them. Remaining meaningful research is narrow: inspect Province Map Builder downloadable package/source and Map Province Creator Codeberg source if access becomes available; inspect GoHUD bundled icon/font notices and Themey's bundled font license; then produce a final candidate matrix with confidence labels.
- Do not build a test project inside the game repository, import add-ons/assets, change the engine/CI version, or change architecture during the research-only phase.


## 18. Final targeted license checks and research closeout — 2026-12-11

### 18.1 GoHUD bundled fonts and icon notices
- Inspected `THIRD_PARTY_NOTICES.md` at GoHUD commit `bb04e49a0bf30303d23f2e884c6a34ce1d118b1c`.
- GoHUD code and original artwork are MIT. The notice identifies 84 default icons as original package artwork under MIT; 171 of 187 game icons and all 1,000 library icons use Tabler Icons 3.46.0 path data under MIT with Paweł Kuna's notice; remaining game icons are original GoHUD drawings under MIT.
- Bundled Cinzel, Roboto, Nunito, Baloo 2 and Noto Sans CJK fonts are separately SIL Open Font License 1.1. The notice says the relevant OFL text files must accompany redistributed font files. The Noto CJK fonts are subset/re-metricked and keep their font names; the notice says none uses the Reserved Font Name.
- The notice also documents third-party logos (Apple/Discord/Google) and their trademark/brand-guideline constraints. These are not recommended for this project; avoid those brand-specific sign-in icons unless a relevant official integration is intentionally approved.
- This resolves the previous bundled-font-license uncertainty for GoHUD. It does not resolve Android device compatibility or the Godot 4.4.1 CI vs 4.7+ plugin support mismatch.

### 18.2 Themey bundled font license checks
- Inspected Themey's exact font paths in its current tree at commit `678c5574b3a9274437c0c1e0ac15395056b5fc5f`.
- Spacey theme's Nunito Sans and Share font folders contain OFL 1.1 notices. The Clashy theme's Acme font is identified in Google's official `google/fonts` OFL file as SIL OFL 1.1, with reserved font name "Acme". The project must retain each font's copyright/license notice if bundling those font files; modified font files must observe OFL reserved-name rules.
- Themey's own license split remains: MIT for code/non-image files, CC0 for images except MaterialIcons, which carries a separate Apache 2.0 license. Its bundled fonts have their own OFL terms and are not covered by MIT/CC0 merely because they ship in the same repository.
- This resolves the prior font-license uncertainty. No Themey files were copied.

### 18.3 Candidate matrix — research result, not integration approval
| Candidate | Best use | License evidence | Version/platform evidence | Current status |
|---|---|---|---|---|
| Native Godot Control + Theme | Baseline strategy HUD and panels | Godot engine built-in | Matches the existing Godot 4.x/GDScript project without an extra plugin; still requires phone layout testing | **Lowest-risk baseline recommendation** |
| GoHUD 1.3.0 | Ready-made touch HUD widgets, dialogs, safe-area and localization patterns | MIT code/artwork; bundled OFL fonts; Tabler MIT icon portions; trademarked sign-in marks require care | plugin.cfg says Godot 4.7+; project CI remains 4.4.1; no physical Android device test confirmed | **Strong isolated evaluation candidate; not approved** |
| Themey | Individual theme resources and visuals | MIT code, CC0 images except Apache-2.0 MaterialIcons; included fonts OFL 1.1 | Godot 4.x project; actual 4.8 runtime/phone behavior not verified | **Selective visual candidate; not approved** |
| Province Map Builder | Province authoring, region metadata and runtime region queries | Godot Asset Library listing says MIT; exact GitLab source/license not independently inspected | Listing says Godot 4.6, Community support, unstable; user's editor is 4.8, CI 4.4.1 | **Best documented province-authoring candidate; source audit incomplete** |
| Map Province Creator | Alternative province authoring | Asset Library listing says MIT | Listing says Godot 4.4; source host unavailable in this environment; capabilities/export unverified | **Unverified alternative; do not select yet** |
| OpenGS | Stable province IDs and map lookup/border architecture reference | Exact upstream LICENSE inspected: MIT | Its 3D/shader/SDF/RenderingDevice path does not directly match current 2D Compatibility renderer | **Reference-only; reuse only selected data concepts if later approved** |
| GS Map Editor | Map-editor/lookup pipeline reference | Exact LICENSE inspected: MIT | GDExtension manifest lists Android ABI paths, but this does not prove binaries/device compatibility; compute path uses RenderingDevice | **Reference-only/high risk** |
| Crusade | Versioned schema, validation, migrations, save safety and tests | Repository LICENSE recorded as MIT | Isometric TileMap editor/data model, not a geographic province map; Android behavior not independently verified | **Patterns-only reference** |

### 18.4 Research conclusions and remaining blockers
- Broad discovery, actual source inspection for OpenGS/Crusade/GoHUD/Themey/GS Map Editor, the live map renderer review, and the principal license checks are now complete enough for a handoff. Do not repeat these searches without a concrete new question or changed version/source.
- The exact Province Map Builder GitLab source package and Map Province Creator Codeberg source could not be inspected in this environment. Their Asset Library metadata is not a substitute for a full source audit. Do not integrate either until exact source, export format, version behavior, and Android suitability are checked.
- No external source code, plugins, themes, fonts, maps, or art were copied into the game. No gameplay design or architecture was changed.
- Recommended technical direction for any later approval: keep the existing cached-polygon renderer as the baseline until representative province geometry and Android profiling justify another approach; use native Godot Control/Theme as the lowest-risk UI baseline; treat GoHUD/Themey as optional isolated candidates rather than dependencies.
- Before any implementation authorization, the user still needs to decide whether to approve a separate compatibility evaluation (without modifying the game project) for GoHUD and/or a province-authoring tool. This is optional, not a blocker to closing the research phase.

### 18.5 Research phase status
Research and preparation pass is complete to the extent possible with accessible source material. Unavailable upstream source packages are explicitly recorded as unresolved; no unsupported compatibility claims are made. Wait for explicit user authorization before any implementation or dependency evaluation that changes project files.


## 19. Province/state-level map data — targeted source review (2026-12-11)

### 19.1 Natural Earth 1:10m Admin-1 — recommended data candidate, not yet integrated
- Official source: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/
- Official dataset page describes more than 4,500 first-order administrative subdivisions and provides the 5.1.1 download (14.22 MB). It includes names, name variants, and some statistical codes (FIPS, ISO, HASC).
- Official page explicitly labels this theme beta and notes that some tiny countries/principalities, Antarctica, and disputed areas lack Admin-1 coverage. It also warns that first-order subdivisions change frequently and codes may be incomplete.
- Public-domain status is consistent with the project's existing Natural Earth data provenance; the dataset page says no permission or credit is required. Preserve provenance in ASSET_SOURCES.md if imported.
- Independent versioned mirror for cross-checking only: https://github.com/yuiseki/ne-admin0-10m — lists 4,596 Admin-1 features at Natural Earth 5.1.1 and reports all features link to an Admin-0 country via adm0_a3. This is a mirror, not the primary source; prefer official Natural Earth release data for the actual game.
- Suitability: promising global first-order subdivision layer for a strategy-map prototype, but not equivalent to game-designed strategic provinces. It may have gaps, disputed-territory choices, uneven granularity, and rapidly changing administrative boundaries. It should not be treated as a finished HOI4-like province set.
- Recommendation: use it as the next data candidate after defining stable internal IDs and country-parent mapping. Keep the current 177-country overview as the far-zoom layer; load Admin-1 only at closer zoom. Before import, download the official 5.1.1 package, inspect exact attributes/geometries, compare adm0_a3 linkage against current country ISO3 IDs, validate geometry/topology and memory size, then simplify/partition for mobile.
- Status: researched and recommended for controlled evaluation; not yet downloaded, transformed, committed, or tested in Godot/Android.

### 19.2 Province Map Builder — do not integrate yet
- Official Asset Library listing: https://godotengine.org/asset-library/asset/4973
- Listing describes version 0.3.1, MIT, Godot 4.6, marked unstable; current user's editor is reported as Godot 4.8.stable while CI uses Godot 4.4.1.
- Publisher documentation: https://oskarunn.gitlab.io/province-map-builder/ describes image-derived landmass, hierarchical layers, Voronoi subdivision, typed region schemas, runtime region queries, pathfinding, and region mutation.
- The listing's license/version metadata and documentation are useful for evaluation, but exact source tree and Android runtime behavior were not verified in this session. Do not copy or integrate it yet.
- Its procedural Voronoi workflow is not automatically a match for real-world administrative borders. It may be useful as an editor workflow reference, but Natural Earth Admin-1 is a better first candidate for real administrative geometry.

### 19.3 Rendering reference
- Official Godot Geometry2D docs: https://docs.godotengine.org/en/stable/classes/class_geometry2d.html — documents polygon triangulation and polygon boolean operations.
- Official CanvasItem docs: https://docs.godotengine.org/en/stable/classes/class_canvasitem.html — recommend precomputing triangulation for frequently redrawn large polygons and using draw_mesh/draw_multimesh/triangle arrays.
- This supports future profiling and precomputed mesh evaluation if province count makes per-frame polygon redraw expensive. It is not a reason to change the current renderer before representative data and Android profiling exist.

### 19.4 Research conclusion and exact next task
- The broad UI/plugin research remains closed; do not repeat it.
- Next implementation dependency: define a stable country/province identity and parent-country schema, then perform a separate controlled import/validation of official Natural Earth 1:10m Admin-1 data. Do not add Province Map Builder as a runtime dependency.
- Keep source data, normalized game data, and runtime rendering separate. Preserve current country map as the zoomed-out layer.

## 20. Engineering helpers and reusable code — supplemental research (2026-12-11)

This is a targeted expansion of the existing open-source-first research rule. It does not replace sections 1–19 and does not authorize importing dependencies. Upstream files were inspected from default branches during this session; pin an exact commit/release and re-check its license before reuse.

### 20.1 Highest-value candidates

| Candidate | Source inspected | License / engine | Useful parts | Decision |
|---|---|---|---|---|
| Profily | https://github.com/nodlag/profily — README, plugin.cfg, plugin tree, LICENSE | MIT; plugin metadata says Godot 4.6+ | FPS/frame-time, RAM/VRAM, draw calls, node counts, safe-area overlay, performance graph, debug packets | Top candidate for a later dev-only profiling build. User editor is 4.8, but CI currently runs 4.4.1; do not add until CI/editor compatibility is reconciled. Keep out of release builds if adopted. |
| Godot Mobile Template | https://github.com/AlparslanSemiz/godot-mobile-template — README, LICENSE, autoload/save_service.gd, smoke driver | MIT; README states Godot 4.7.2, Android/iOS | Versioned JSON saves, temp-file then rename, corrupt-save preservation, migration hook, seeded smoke test, simulated touch input, warning/error logger, capture workflow | Patterns-only reference. Do not replace our project with the template. Adapt selected save/test patterns when those roadmap systems are implemented. |
| OpenStreetMap Racer | https://github.com/egore/openstreetmap-racer — README, scripts/osm_parser.gd, scripts/osm_tile_manager.gd, tools/bake_osm_tiles.py | Root license not verified in this pass | Disk tile cache, worker-thread parsing, bounded per-frame main-thread instancing, staged feature queues, load/unload radius, self-contained tile baking | Architecture reference only. It is a 3D OSM driving game, not a political map; streaming is excessive for the current 177-country layer. Revisit only if province profiling proves whole-map loading too expensive. |
| Fantasy Map Generator for Godot | https://github.com/hongshen-yang/azgaar_map_generator — README, map_generator.gd, add-on LICENSE and NOTICE | Apache-2.0; README claims Godot 4.2+ | GeoJSON serializer, Voronoi/Delaunay examples, territory growth, polygon merging, map-data pipeline and CLI | Algorithm reference, not a candidate for current Earth map data. It generates fictional/procedural worlds. Preserve LICENSE/NOTICE and mark modifications if code is ever reused. |
| Mapshaper | https://mapshaper.org/docs/guides/geojson-for-web-maps.html | Offline tool; verify exact package/license before bundling (no bundling planned) | Data cleaning, field filtering, topology cleanup, projection, simplification, precision reduction, GeoJSON/TopoJSON export | Strong offline data-preparation tool. Use outside Android runtime to validate/simplify geography. Preserve source geometry; test antimeridian and ring winding. |
| Tippecanoe | https://github.com/mapbox/tippecanoe | BSD-2-Clause; command-line vector tile builder | Multi-zoom vector tiles; country layer at low zoom and states/provinces at high zoom | Future data-pipeline option only. Project has no MVT reader/runtime yet; do not add until needed and a reader is selected. |
| Province Map Builder | https://godotengine.org/asset-library/asset/4973 | MIT; listing says Godot 4.6, marked unstable | Region layers, editor authoring, metadata, click queries, pathfinding | Do not integrate now. Image/Voronoi authoring is not a drop-in renderer for real-world Admin-1 boundaries; unstable and narrow compatibility range. |

### 20.2 Engineering practices to borrow
- Map geometry preparation: Mapshaper cleaning, WGS84 validation, field pruning, topology-aware simplification, precision control, and explicit antimeridian checks. Keep a high-detail source copy; create separately versioned mobile render data.
- Zoom-level data: Tippecanoe demonstrates countries at low zoom and states/provinces at higher zoom. Adopt the data principle without MVT immediately: current country data remains far zoom; Admin-1 is a candidate close-zoom layer.
- Large-map loading: OpenStreetMap Racer's parse-worker/main-thread-instancing split and per-frame work budget are useful only if profiling shows spikes. Scene-tree mutation remains on main thread. Do not copy 3D-specific classes.
- Automated quality: Mobile Template's seeded smoke driver, simulated touch events, warning/error capture, and deterministic tests are useful patterns for our CI. Add a map-specific smoke scenario before major systems accumulate.
- Save safety: its versioned JSON migration, temp-file write + rename, and preserving corrupt saves are useful when Milestone 2 save/load begins. Adapt ownership/state IDs to docs/PROVINCE_DATA_SCHEMA.md; do not copy demo score fields.
- Profiling: Profily can measure FPS/frame-time, RAM/VRAM, draw calls, and scene counts on actual devices. Optimize from measurements, not guesses.

### 20.3 Compatibility and licensing blockers
- Main CI currently installs Godot 4.4.1; user has reported Godot 4.8.stable. Profily metadata says 4.6+ and Mobile Template says 4.7.2. Do not add either until the CI version strategy is deliberately reconciled and tested.
- OpenStreetMap Racer root license was not verified; architecture reference only until exact license review.
- Azgaar add-on uses Apache-2.0 and includes NOTICE. Any future code reuse must preserve LICENSE/NOTICE and mark modified files.
- No candidate code, addon, runtime dependency, art, or data was copied into the game in this research pass.

### 20.4 Prioritized shortlist and next step
1. Immediate: use Mapshaper offline to prepare and validate Natural Earth Admin-1 once the source archive is available.
2. Next testing improvement: design a deterministic map smoke test (GeoJSON load, feature count, geometry validity, country tap, pan/pinch release) using existing headless CI; keep device-only checks distinct.
3. Before province integration: benchmark current 177-country map, then Admin-1 candidate data on the lowest practical Android device; choose whole-file, spatial-index, or tile strategy from measured results.
4. Later: evaluate Profily in a separate development-only test branch after Godot CI is aligned to 4.6+.
5. When save/load enters roadmap: adapt versioned atomic-save/migration patterns from the mobile template.

No implementation or dependency integration was performed by this research entry.

## 21. AI coding assistants that can operate Godot — research (2026-12-11)

The user asked for helpers that let an AI inspect and work with the actual Godot project, not merely more code libraries. These are editor bridges / MCP servers. They are optional developer tools, not runtime game dependencies.

| Candidate | Source | Verified claims from upstream docs | Compatibility / deployment note | Decision |
|---|---|---|---|---|
| Godot MCP Toolkit | https://github.com/NPGameDev/godot-mcp-toolkit | MIT; editor plugin + companion npm bridge; scene/node/script/resource tools, playtest/runtime inspection, screenshots, logs, project-specific extension API; docs state 4.2–4.7 tested and 4.8+ not blocked by capability checks | Bridge requires Node.js 22+ and Windows/macOS/Linux desktop. 4.8 is not blocked, but documented tested matrix currently stops at 4.7. Android phone-only workflow is not a practical supported host for the full bridge. | Best broad feature candidate for a future desktop workflow; do not install in this phone-only project yet. |
| Beckett Godot MCP (Lite) | https://github.com/beckettlab/beckett-godot-mcp | MIT Lite; embedded GDScript EditorPlugin; 56 tools; inspect/author/run/see, screenshot, live scene tree, performance monitors and logs | Requires a compatible local MCP client/host and running Godot editor. Verify exact Godot 4.8 support and client compatibility before adoption. Full playtesting features are paid; Lite is enough for inspect/run/observe. | Promising lighter candidate; no install until local host/client is available and compatibility is proven. |
| OREBRON Godot MCP | https://github.com/OREBRON/godot-mcp | Godot 4.4+ stated; script checks, run project, logs, runtime input, screenshots, scene/editor tools; server can work without editor for some project checks | Needs a local binary/server and editor addon for full live editor operations; documented development/testing is 4.7.2. | Technically relevant but not a phone-only integration today. |
| godot-agent | https://github.com/dannroda/godot-agent | Runs ACP coding agents inside Godot with editor tools, plans, permission modes, checks, review and playtests | Requires Godot 4.7+; docs mention tested 4.7.2 and 4.8-rc1. Requires an ACP agent runtime/client. | Strong future desktop option; do not assume ChatGPT mobile can host it. |
| lifeiscontent/godot-mcp | https://github.com/lifeiscontent/godot-mcp | GDScript MCP addon for scene tree, scripts/resources, project settings and editor control | Exact 4.8 compatibility and current maintenance/security posture need review. | Lower priority; no install. |

### Important engine-version correction
- Official Godot archive, checked 2026-12-11, lists Godot 4.8 as release candidate 3 (dated 8 Dec 2026), not stable. Latest stable is Godot 4.7.2 (18 Aug 2026). Sources: https://godotengine.org/download/archive/ and https://godotengine.org/download/archive/4.8-rc3/.
- Therefore do not describe 4.8 as stable or silently set the production CI baseline to 4.8 RC. Existing CI's 4.4.1 is end-of-life. Recommended policy: move stable CI baseline to 4.7.2 after controlled validation; optionally add a separate non-blocking/manual 4.8-rc3 compatibility job. Recheck official archive before updating versions.
- User's earlier editor screenshot/version description is not enough to establish exact installed build. Confirm About/version string before claiming local 4.8 compatibility.

### Practical limitation for this project
- Current workflow is Android phone + Godot Android editor + ChatGPT mobile. These MCP projects generally expect a local desktop host (Node/Go/Python/ACP client) and a local editor connection. ChatGPT's connected GitHub integration can inspect/change repository files and check CI, but it does not expose the user's live Godot editor, local filesystem, or viewport automatically.
- Do not add a large MCP addon merely to claim AI assistance. First choose a supported host/client, confirm exact Godot version, inspect permissions/security (local bridge tokens, arbitrary code execution/editor mutation), then test in a separate branch. Never expose a bridge to the public network.
- For now continue using existing GitHub integration for repository inspection, focused edits, and CI; use occasional device screenshots only for visual checks that cannot be inferred from code. Keep every edit reviewable and reversible.

### Decision
- No AI agent addon, external server, package, or dependency was installed or copied into the game.
- Top desktop candidates: Godot MCP Toolkit (broad toolkit) and Beckett Lite (embedded, inspect/run/observe). OREBRON is another capable alternative. Do not integrate multiple MCP bridges simultaneously.
- The game itself should remain independent of all these developer-only helpers.

## 22. Live Godot editor control and Android-hosted MCP — deeper research (2026-12-11)

This section answers whether an AI assistant can inspect/control the actual editor, including the user's Android-only workflow. It adds an Android-hosted experiment to section 21's desktop options; it does not approve installation.

### 22.1 Best overall live-editor bridge: Godot Editor MCP
- Repository: https://github.com/hybridindie/godot-mcp (MIT; upstream default branch inspected; repository updated 2026-12-09).
- Stable channel 2026.11.04: Godot 4.4–4.7, validated on 4.7; beta channel 2026.11.04b2: verified against Godot 4.8-beta2. README requires Python 3.11+, uv, an in-editor addon and a local MCP server.
- Inspected capabilities: live scene tree/project settings, scene/node/script/signal editing through editor APIs, GDScript parse checks, play/run, runtime input, logs, screenshots, performance profiling, export/build, static analysis and cross-scene refactors. It documents dry-run/confirm/precondition gates, mutation persistence verdicts, audit history and project-defined tools.
- Stable branch: https://github.com/hybridindie/godot-mcp/tree/stable. Main is beta; never mix server/addon versions. MIT license: https://github.com/hybridindie/godot-mcp/blob/stable/LICENSE.
- Host limitation: requires a local Python/uv MCP host and compatible MCP client, plus enabling the Godot addon. Strongest general candidate if a supported desktop/cloud development host becomes available. This ChatGPT conversation cannot directly attach to an arbitrary localhost MCP server just because the Godot addon is installed.
- Decision: top overall candidate, not installed. Prove exact user's Godot build compatibility and a supported MCP client/host path first. The 4.8 beta channel does not prove support for every 4.8 stable/custom build.

### 22.2 Android-specific experiment: Godot MCP Android
- Repository: https://github.com/GeorgeMee/godot-mcp-android (main; last pushed 2026-06-29; small project, 4 stars / 1 fork at inspection; no root LICENSE file found).
- README describes an experimental Godot editor plugin for AI agents running in Termux or on a PC. It starts HTTP JSON-RPC on 127.0.0.1:8765 and WebSocket on 127.0.0.1:8766 from inside the Android editor. Initial tools include project info, scene tree, add node, set node property, save scene, list/read/write files, scan filesystem, resource validation and editor log.
- Inspected actual plugin.gd, mcp_http_server.gd, mcp_websocket_server.gd and mcp_dispatcher.gd. Code confirms localhost binding by default, but current HTTP/WS handlers do not authenticate requests; HTTP response sends Access-Control-Allow-Origin: *. README itself lists token-based access and allowlist as future work before exposing beyond localhost. Dispatcher exposes write_file/add_node/set_node_property/save_scene. No root license was found. Latest commit inspected: 5df91076250ece38ab182b2ca8b8a4a5d9a2d938 (2026-06-29).
- This is a genuine phone-side experiment and worth tracking, but it is not approved for installation/use: experimental, no verified license, no auth/allowlist, broad write/editor mutation tools, and no demonstrated secure bridge into this ChatGPT session. Keep bound to loopback; never expose it to LAN/public internet or use a tunnel/port-forward with this version.
- Decision: research-only; do not install or copy. Revisit only after a license is added/verified, authentication + per-tool permissions + request limits are implemented and reviewed, compatibility is tested on the user's exact Android editor build, and a real supported AI client connection is demonstrated.

### 22.3 Other editor bridges revisited
- Godot MCP Toolkit: https://github.com/NPGameDev/godot-mcp-toolkit — MIT, broad editor/playtest API, but documented bridge requires desktop Node.js 22+ and Windows/macOS/Linux. Good desktop alternative, not Android-native.
- Beckett Godot MCP Lite: https://github.com/beckettlab/beckett-godot-mcp — MIT Lite, embedded editor server with inspect/run/screenshot/runtime tree/logs/performance monitor; still requires a compatible local MCP client. Promising, but not proven as an Android-hosted ChatGPT bridge.
- OREBRON: https://github.com/OREBRON/godot-mcp — Godot 4.4+, binary plus editor addon; local AI client required. Good desktop fallback.

### 22.4 What ChatGPT can and cannot do in the current setup
- Available today: connected GitHub integration can inspect repository files, make controlled file/commit updates, and read GitHub Actions. This is real project assistance, but not a live connection to the Godot app on the phone.
- Not available in this conversation: direct access to the phone's Godot editor viewport, touch input, local filesystem, or arbitrary MCP endpoint at 127.0.0.1. Installing an addon alone does not grant ChatGPT mobile that access.
- Termux may be able to act as a same-device local client for an Android plugin, but that would be a separate local agent/client workflow, not this ChatGPT session. Do not claim otherwise.
- If a desktop/cloud host is later available, prefer Godot Editor MCP stable with exact matching addon/server version, or Toolkit; keep it on localhost, use explicit approval gates, review every diff, and keep GitHub as source of truth.

### 22.5 Final decision and exact next step
1. Do not install any editor bridge or modify game code now.
2. For current phone-only work, continue GitHub-based code review/edit/test. Use the user's Godot app for actual on-device visual/touch checks only when needed.
3. Keep hybridindie/godot-mcp as the first desktop/cloud-host candidate; keep GeorgeMee/godot-mcp-android as an experimental research lead only.
4. Before any bridge integration, require: verified license, exact engine/editor compatibility, secure authentication, localhost-only binding, least-privilege tool allowlist, dry-run/confirm for mutations, audit trail, and a tested ChatGPT-compatible MCP host/client path.
5. This research changed documentation only. No addon, server, package, or game code was installed/copied/modified.


## 23. Natural Earth Admin-1 v5.1.1 — pinned source-data validation (2026-12-11)

This is a data-inspection checkpoint, not an import approval. No game code, project data, renderer, dependency, or gameplay scope was changed.

### 23.1 Exact source inspected
- Official dataset page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/
- Official dataset page lists version 5.1.1, over 4,500 internal first-order divisions, and a 14.22 MB archive. It explicitly labels the theme beta and documents missing coverage for Antarctica, some disputed areas, tiny island nations, and principalities.
- Official maintained source repository inspected: https://github.com/nvkelso/natural-earth-vector
- Pinned upstream repository commit: `ca96624a56bd078437bca8184e78163e5039ad19`.
- Pinned version file: `10m_cultural/ne_10m_admin_1_states_provinces.VERSION.txt`, content `5.1.1`, blob SHA `ac14c3dfaa865ea332c62348d1bca867bdbbd1cf`.
- Inspected GeoJSON export: `geojson/ne_10m_admin_1_states_provinces.geojson`, blob SHA `4a8438f98ac7dfec7dc1739b1eaf91398ad33f22`, 39,959,249 UTF-8 characters.
- Important provenance limitation: the official Natural Earth ZIP archive was not successfully downloaded in this environment. Inspection used the version-pinned Natural Earth-maintained GitHub source/export. Do not claim archive checksum or byte-for-byte equivalence to the official ZIP.

### 23.2 Structural results from the pinned GeoJSON
- 4,596 features; 4,596 unique `adm1_code` values; no duplicate `adm1_code` values.
- 4,501 distinct non-empty `iso_3166_2` values; this field is not unique across all features and must not be used as the permanent project ID.
- Geometry types: 3,945 Polygon and 651 MultiPolygon; no other or empty geometry types.
- 1,295,319 coordinate positions; 8,646 rings; 111 interior rings across 94 features.
- Basic checks found 0 non-finite/out-of-range coordinates, 0 unclosed rings, and 0 rings shorter than four positions.
- These checks do not prove polygon topology, absence of self-intersections, overlap correctness, or political completeness. Those remain separate validation gates.
- `name` and `name_en` are empty for 7 features. Do not invent names.
- `type_en` is empty for 372 features; administrative type labels are inconsistent across countries and should be optional metadata, not a gameplay rule.

### 23.3 Parent-country matching against current project data
- Current project Admin-0 file: `data/world_countries.geojson`, 177 features with `iso3` project-country codes.
- Exact match on Admin-1 `adm0_a3` to project `iso3`: 4,138 of 4,596 Admin-1 features.
- All 177 current project country codes have at least one exact-matching Admin-1 feature.
- Remaining 458 features use 74 distinct `adm0_a3` values absent from the current 177-country file. No safe automatic fallback to `sov_a3` was found for those unmatched features.
- Do not silently attach those 458 features to a sovereign state, add new countries, or discard them. Keep them in an unresolved-parent report until the user-approved project scope and a deterministic mapping policy resolve them.
- Parent links must use the project's stable `cty:<ISO3>` IDs only after an exact validated crosswalk exists.

### 23.4 Mobile-size implication
- The inspected GeoJSON export is about 39.96 MB text, versus about 128 KB for the current 177-country GeoJSON (roughly 312 times as large).
- The official ZIP listing is 14.22 MB compressed; compressed size is not a runtime-memory estimate.
- Do not load the full Admin-1 GeoJSON into the current Android map just because the archive is downloadable. Keep the existing Admin-0 layer; perform data reduction/partitioning experiments offline and benchmark before any runtime architecture decision.

### 23.5 Licensing and data caveats
- Natural Earth's official Terms of Use state that its vector/raster data is public domain and may be used commercially or modified: https://www.naturalearthdata.com/about/terms-of-use/
- Natural Earth's Admin-1 page warns the theme is beta, that some tiny/disputed jurisdictions are absent, and that subdivision boundaries/codes change frequently.
- Natural Earth licensing clarification discusses GADM-dependent Admin-1 attributes (English type and valid-from/valid-to fields) and recommends removing those columns if avoiding the related licensing concern. Before any derivative export, inspect the actual source attributes and exclude those GADM-dependent fields from the project copy; do not assume public-domain status resolves third-party attribute caveats.
- Keep provenance, source codes, source version, and processing history. Do not treat names/statistical codes as permanent identity.

### 23.6 Decision and remaining gates
- Candidate accepted for further offline preparation only; not approved for runtime import.
- Keep current 177-country map as the far-zoom baseline.
- Still required: official ZIP download/checksum verification when available; polygon topology/self-intersection and overlap checks; explicit resolution/reporting of 458 unmatched-parent features; a reduced mobile data artifact and size/memory benchmark; meaningful Android visual/touch test.
- No Province Map Builder, tile reader, new renderer, addon, or other dependency is selected by this checkpoint.

## 24. Additional AI helpers and phone-only workflow review (2026-12-11)

Research only. No plugin, server, API key, dependency, or project code was installed or changed. Existing source-policy rules remain in force: these are candidates, not approvals.

### 24.1 Android-first in-editor assistant candidate: GD AI Assistant
- Repository: https://github.com/MASTE2REZVE/gd-ai-assistant — root LICENSE is MIT; latest visible release is v1.1.0 (2026-10-21); latest inspected commit is unsigned (c248ea8b21ff834bf0cea4f332ee341dd777000c).
- README claims Android-first design, tablet testing, Godot 4.4+ requirement, and testing on Godot 4.7.2 stable. It includes an in-editor chat/agent, project/scene/script/editor tools, scene run/error retrieval, and ASK/PLAN/AGENT/AUTO modes. AGENT is described as asking for approval before each edit.
- Source inspection confirmed a user://gd_ai_assistant.cfg ConfigFile settings store, project path guard (blocks .., project.godot, .godot, .git, .import, .uid, and the add-on's own source from writes), local backup/restore code, post-write script/scene/resource verification, and an editor run/error tool. Backup retention is capped at 20 files. This was a targeted code review, not a full security audit or independent Android test.
- The plugin requires a provider API key for remote services; README lists providers with varying free tiers. ConfigFile storage under user:// is not a reason to assume keys are encrypted or free API use is unlimited. It is not a ChatGPT/GitHub bridge, and the README's advertised safeguards have not been independently tested on this project.
- Decision: most relevant new phone-side experiment, but research-only. Before any trial, audit provider/network handling, all file-write/delete/scene-save paths, tool approval flow, backup rollback and Android UI/performance. Test only in a disposable branch/copy with no production secrets. Do not install into the main game yet.

### 24.2 Native Godot MCP candidate: Godot MCP Native
- Repository: https://github.com/yurineko73/Godot-MCP-Native — MIT; current Asset Store listing version 1.0.8, minimum Godot 4.6, last updated 2026-07-30, explicitly marked unstable.
- Native Godot implementation; no Node.js/Python runtime dependency in the plugin; Asset Store advertises 155 tools for scene/script/node/editor/runtime/debug operations. It supports HTTP or stdio transport. HTTP authentication is optional in its configuration, while the publisher's own security guidance says to enable authentication, use a strong token, never commit tokens, and use HTTPS for remote access.
- It may be easier to install in an Android editor than desktop-host bridges, but the source does not prove Android editor operation or a supported ChatGPT mobile client path. HTTP mode is not permission to expose an unauthenticated editor server to a network.
- Decision: research-only fallback, not approved to install. Require an Android smoke test, exact editor-version test, authentication-on default, least-privilege toolset, loopback-only access unless a secure reviewed tunnel is explicitly designed, and a working MCP client path.

### 24.3 Desktop/cloud bridge update: Godot AI
- Repository: https://github.com/hi-godot/godot-ai — MIT; upstream README currently states Godot 4.5+ (4.7+ recommended), uv/Python server, MCP client, 46 tools / 120+ operations, authenticated local connections, loopback-only editor WebSocket, and signed releases. It sends limited anonymous usage metadata; the project documents opt-out using GODOT_AI_DISABLE_TELEMETRY=true or DISABLE_TELEMETRY=true.
- Strong security/documentation posture and useful live scene/script/run/test/screenshot access. However it requires a local Python/uv host and a separate MCP client. No Android-hosted ChatGPT connection was demonstrated.
- Decision: desktop/cloud-host candidate only. It does not solve the current phone-only workflow; no install.

### 24.4 Codex and ChatGPT cloud task availability
- OpenAI Help Center: Codex is included across ChatGPT plans, but Codex Cloud is not included with Free or Go; eligible paid/workspace plans can create/publish an environment on web or desktop and then continue cloud tasks on mobile. Sources: https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan and https://help.openai.com/en/articles/20001545-using-codex-cloud.
- This project can already be inspected, edited in controlled batches, committed, and CI-checked through the currently connected GitHub tools in this session. Therefore no plan change or extra service is needed for the current repository workflow. Codex Cloud is a possible future workflow only if the account/workspace becomes eligible and an environment can be prepared.
- The regular GitHub connector documented by OpenAI is primarily read/search; Codex is the product path for code-writing/pushing in that standard experience. The active GitHub tool connection available in this project session currently exposes repository write actions, which have been used and verified.

### 24.5 Official Android editor constraints
- Godot's official Android editor documentation describes the editor as early access; it notes no external script editor support and phone UX not optimized. It also says Forward+ is not recommended due to severe performance issues. Source: https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html.
- These limitations reinforce the project's approach: keep code/review/CI work in GitHub where possible; use the Android editor primarily for project import, running, and device-specific visual/touch verification. Do not assume an editor plugin or MCP server is Android-compatible solely because it is written in GDScript.

### 24.6 Recommendation for this project
1. Use now: current ChatGPT + connected GitHub tools + GitHub Actions. This already permits controlled repository work and repeatable headless validation.
2. Best phone-side candidate to investigate later: GD AI Assistant, only in a disposable copy after a full source/security/Android compatibility check. Its API-key/provider model is separate from ChatGPT and may incur provider usage limits/costs.
3. Potential native bridge experiment: Godot MCP Native, only after its unstable status, auth defaults, Android support, and client connectivity are resolved.
4. Desktop/cloud future: Godot Editor MCP or Godot AI with a compatible host/client; neither should be installed in the game runtime.
5. Never install two editor agents/MCP bridges together for the first test. Keep main branch clean, ask before enabling any tool with write/execute permissions, and review every diff.

No helper was installed or approved by this research.


## 2026-12-11 — Admin-1 official-source and schema consistency review
- Rechecked the official Natural Earth 10m Admin-1 v5.1.1 page and terms of use. The dataset is beta; coverage gaps include Antarctica, disputed areas, tiny island states and principalities; codes are incomplete; some names are uncertain/blank; boundaries may have insufficient vertices for reprojection; administrative units/codes change frequently. Official data is public domain, but source provenance remains recorded.
- Official source page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/ . Terms: https://www.naturalearthdata.com/about/terms-of-use/ .
- Official ZIP/checksum could not be verified in this environment. Do not claim archive checksum or full topology validation. Existing pinned source export facts remain 4,596 features, 4,138 parent matches and 458 unmatched; the latter remain excluded/unresolved.
- Found and documented a conflicting older province ID proposal in docs/PROVINCE_DATA_SCHEMA.md. COUNTRY_PROVINCE_SCHEMA.md remains canonical per master rules and roadmap; the old proposal is marked superseded for ID decisions.
- No geometry import, runtime/gameplay code change, dependency, or architecture change. Next: obtain/verify the official source archive in a suitable environment, then run topology validation and generate a measured mobile reduction candidate before import.


## 25. Admin-1 topology validation and mobile reduction tool review (2026-12-11)

### Mapshaper review (official docs + upstream repository)
- Official docs: https://mapshaper.org/docs/guides/topology.html ; simplification: https://mapshaper.org/docs/guides/simplification.html ; formats: https://mapshaper.org/docs/examples/basics.html . Upstream: https://github.com/mbloch/mapshaper .
- Upstream LICENSE inspected: Mozilla Public License 2.0 (MPL-2.0), not MIT. It is a standalone offline data-preparation tool, not a Godot runtime dependency or an addon to install into the game.
- Mapshaper detects shared topology on import only where coordinates are exactly shared. Its docs warn that near-matching but non-identical edges can create duplicate arcs and cause simplification/dissolve/clip problems. Its -clean operation is the general topology cleanup entry point; snapping alone may not fix complex gaps/overlaps.
- Its simplification workflow can roll back simplification where it detects self-intersections; keep-shapes is available to avoid deleting small polygon features. This still requires inspecting output and independently validating the result; no automated cleanup is accepted as proof of geographic correctness.
- TopoJSON output with quantization and shared-arc encoding can be 2–5x smaller than equivalent GeoJSON according to Mapshaper docs. This is a candidate for an offline experiment only; not selected as the game's runtime format. The renderer currently consumes GeoJSON and the schema explicitly defers runtime format/renderer decisions.
- The current repository contains only the 177-country GeoJSON and its structural validator; it does not contain the 4,596-feature Admin-1 source/export. Therefore no new topology or simplification test can honestly be run against the province layer in this environment. Existing validator checks country Admin-0 rings and coordinate bounds, not polygon self-intersections or cross-feature overlaps.

### Proposed reproducible offline validation sequence (not executed)
1. Obtain the official Natural Earth Admin-1 v5.1.1 archive or the already pinned upstream export; record exact source URL, date, version, byte size and SHA-256. Keep archive outside the Godot runtime assets until accepted.
2. Preserve the untouched source. Run a read-only inspection first: required attributes/null rates, duplicate source identifiers, geometry type, ring closure, coordinate range, parent-country exact matches and unresolved parent codes.
3. Run topology diagnostics on the untouched input before any repair. Save a machine-readable report of invalid/self-intersecting polygons, overlaps/gaps if detectable, and feature IDs. Never silently repair or drop source records.
4. Make a separate derived copy. Use Mapshaper only as a candidate for shared-topology inspection/cleaning and multiple simplification levels. Keep-shapes, check islands and small territories, and compare boundaries to source. Do not overwrite original geometry.
5. Re-run validation on each derived candidate; compare feature count, unique project IDs, parent references, geometry validity, feature area/shape deviations, coordinate count, output bytes and compressed bytes.
6. Compare GeoJSON and TopoJSON as offline measurements only. Select no runtime representation until Android compatibility and renderer tests are measured.
7. Keep all 458 currently unmatched parent-code records in an explicit unresolved report. No guessed parent mapping, no silent omission and no country-scope expansion.
8. Only after source provenance, topology, deterministic IDs, output-size and device performance gates pass, present the candidate for review. Import remains closed until approved.

### Current gate status
- Source structural inspection: recorded in section 23.
- Official ZIP/checksum: not verified in this environment.
- Admin-1 topology validity: not run; source file is not in the project repository.
- Mobile simplification/TopoJSON comparison: not run.
- Android visual/touch check: still pending from the device.
- No game data import, code change, new dependency, or architecture decision made by this review.


## 26. Grand-strategy and Android tool scan — 2026-12-11

This is a source-review shortlist only. No addon, code, project data, or architecture was changed.

### Strong reference projects
- **OpenGS** — https://github.com/Thomas-Holtvedt/opengs — MIT. Open-source Godot grand-strategy map with selectable provinces, map modes, smooth borders, country labels and an in-game province editor. Its current project configuration targets Godot 4.6 and Forward Plus (https://github.com/Thomas-Holtvedt/opengs/blob/main/project.godot). Use as an architecture/algorithm reference for map modes, province selection and border rendering; do not copy its 3D/Forward+ architecture into this project's existing 2D/mobile design without approval.
- **OpenGS Map Tool** — https://github.com/Thomas-Holtvedt/opengs-maptool — MIT. Standalone Python desktop tool for generating province/territory maps and metadata, with density images, terrain assignment, lakes and jagged boundaries. It generates new procedural divisions from images; it is not a substitute for the project's real administrative-boundary source. Useful only for understanding offline map-authoring workflows or optional test fixtures.
- **Civ2025** — https://github.com/Gamowy/Civ2025 — MIT, Godot 4.3 Android strategy-game reference. README lists generated maps, turn system, resources, city expansion, fog of war and units. Inspect for mobile UI/input, turn-loop and save/export patterns only; do not copy assets or game content and do not add its features to this project's scope.
- **GS Map Editor** — https://github.com/OneBogdan01/gs-map-editor — MIT, Godot 4.5 C++ GDExtension. Has province/country editing, smooth borders and map texture pipeline experiments. It is a desktop/editor-oriented reference, with no verified Android build for this project; do not integrate binaries or change the renderer based on it.

### Candidate addons and performance tools
- **Province Map Builder** — https://github.com/oskarunn/province-map-builder and https://godotengine.org/asset-library/asset/4973 — MIT, version 0.3.1, marked unstable, supports Godot 4.6–4.6.3. Provides layered regions, Voronoi subdivision, region metadata, selection and pathfinding. This project's CI is currently Godot 4.4.1, so it is not a compatible drop-in. Also procedural subdivision differs from our official Admin-1 geography. Keep as a design/code reference only unless compatibility and data workflow are proven.
- **Profily** — https://github.com/nodlag/profily — MIT, zero dependencies, Godot 4.6+. Reports FPS/1% lows, RAM/VRAM, draw calls, scene stats and includes tests/demo. Good future profiling candidate, but not compatible with current Godot 4.4.1 CI baseline without a deliberate engine upgrade; first use Godot's built-in profiler. Do not add it now.
- **Godot SQLite** — https://github.com/2shady4u/godot-sqlite — MIT, Android arm64 support is listed. Current Asset Library v4.9 is marked unstable and requires Godot 4.7.1; listed download is 72.10 MB. This is too large/version-sensitive for immediate adoption. Re-evaluate only when save-game requirements justify a database and test actual Android export. JSON/resource-based save design may be enough initially; no storage architecture chosen here.

### Compatibility and decision rule
- Current CI baseline is Godot 4.4.1; the user's phone editor was previously observed as Godot 4.8.stable. These are not interchangeable. Any addon must be tested against the CI engine and Android export target before approval.
- For every candidate, verify license file, exact release, engine version, platform binaries, source code, dependencies, maintenance/tests, project fit and measured performance. Prefer source/algorithm reuse and isolated experiments over copying full projects or adding dependencies.
- No tool from this scan is approved for integration. No gameplay feature, renderer, database, map format or architecture decision was changed.


## 27. Strategy simulation architecture and Android performance research (2026-12-11)

### Grand-strategy reference codebases reviewed
- **Age Of History Of Conquest** — https://github.com/exgg1453/Age-Of-History-Of-Conquest — repository README states GPL-3.0, Android + desktop, JSON scenario data, moddable province-map architecture, and milestones covering map selection, turn loop, economy, country AI and diplomacy. This is a useful architecture/QA reference for data-driven scenarios and milestone separation. **Do not copy code into this project without a separate GPL-3.0 compatibility decision**; license obligations can affect distribution. Its own README says its code was written from scratch and map data generated from public-domain Natural Earth. No files copied.
- **SOVEREIGN** — https://github.com/InvestmentMDideas/sovereign-game — README describes a Godot 4.6.2 / Forward+ prototype with 193 provinces, 112 nations, 21 monthly simulation systems and 22 autoloads. Its repository LICENSE file was not found during this review, so **no code/assets/data may be reused** until a valid license is confirmed. Also its Forward+ target is desktop-oriented and not a drop-in for our Godot 4.4.1 CI/mobile baseline. Treat only the public README as a high-level architecture example, not as a proven performance target.
- **Sparta** — https://github.com/Lacaedemon/sparta — MIT, but Godot 4.7 and includes a real-time tactical battle layer. Not a fit for this project's current engine baseline or map-first scope; do not import its battle layer or assets. At most, its published documentation can be consulted for general project organization; no tactical mechanics were studied or copied.

### Godot mobile rendering and profiling — official guidance
- Renderer overview: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html . Godot distinguishes Forward+, Mobile and Compatibility. Official docs describe Compatibility as broadest for older/low-end mobile hardware; Mobile for newer mobile devices; Forward+ is desktop-focused and poorly optimized on mobile. The right choice depends on the actual device and required rendering features. **This is not approval to switch the project's renderer**; test a separate build first.
- General optimization: https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html . Measure before optimizing; compare on target devices; CPU-only profiling can miss GPU and OS bottlenecks; profile -> identify bottleneck -> optimize -> profile again. Keep performance-oriented data structures and compact access patterns in mind, but avoid premature micro-optimization.
- Navigation performance: https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html . Large navigation meshes and excessive polygon edges can cause costly synchronization/path queries. This supports keeping province adjacency/pathfinding data separate and compact rather than treating detailed drawn borders as a navigation mesh. No pathfinding implementation is selected here.
- Thread safety: https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html . NavigationServer queries can be thread-friendly; AStar2D/AStar3D/AStarGrid2D instances are not safe for simultaneous use from multiple threads. This is a future implementation constraint, not a reason to add multithreading now.
- Godot mobile update (11 Apr 2026): https://godotengine.org/article/godot-mobile-update-apr-2026/ . Official update describes Android GPU/driver diversity, Android instrumented testing support in Godot 4.6, and Perfetto tracing. These are useful future QA options, but require suitable build/device infrastructure and do not replace our phone test.

### Project-specific decisions (research only)
1. Keep Godot 4.4.1 CI compatibility as the immediate baseline; separately record the user's editor version. Do not install a plugin requiring 4.6/4.7 or upgrade engine solely for a tool.
2. Keep map display geometry, administrative data, province adjacency, and simulation state as distinct layers. Do not derive game logic from visual polygon edges every frame.
3. Prefer deterministic, data-driven turn/month simulation with explicit update order and tests; no new game systems are approved by this research.
4. For AI, begin with bounded, explainable decision scoring and deterministic test scenarios; avoid heavyweight ML/runtime services on Android unless a measured need appears.
5. For save data, start with the simplest tested project-compatible format; database plugins remain unapproved until save size/query needs justify them and Android exports pass.
6. Device QA should record target device, OS, renderer, resolution, frame-time/FPS, memory, loading time, crash logs and repeatability. Never claim mobile performance from desktop CI alone.
7. Reuse source only after checking the exact repository LICENSE, dependencies, engine version and Android platform support. GPL and unlicensed projects are references only unless legal compatibility is reviewed.

### Status
- Completed: reference project/license screening and official Godot mobile/performance documentation review.
- Not done: full source audit of external projects, engine/renderer experiments, province dataset import, Android profiling, or gameplay-system implementation.
- No code, assets, data, dependencies, renderer settings, architecture or gameplay scope changed.


## 2026-12-11 — Admin-1 archive provenance checkpoint
- Rechecked the official Natural Earth Admin-1 landing page: it identifies the 10m States/Provinces archive as version 5.1.1 (14.22 MB), describes it as beta, and documents coverage gaps for Antarctica, some disputed areas, tiny island nations and several principalities. It also warns that codes/names and boundaries have known completeness/maintenance issues. Official source page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/ .
- A separate third-party project publishes a claimed archive size of 14,909,524 bytes and SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05` for a 5.1.1 Admin-1 archive. This is a useful cross-check lead only; it is NOT an official Natural Earth checksum and has NOT been verified against the official CDN bytes.
- Attempted to retrieve the official archive in this environment, but the binary download endpoint was inaccessible. Therefore no archive hash, ZIP integrity, source attributes, topology, self-intersections, overlaps, or parent-country crosswalk were newly verified in this checkpoint. Do not mark those gates complete.
- Existing prior source-export inspection (4,596 features; 4,138 exact parent matches; 458 unmatched across 74 parent codes) remains a prior observation, not a substitute for revalidating the official archive bytes.
- No Admin-1 archive/data was added to the repository; no runtime code, plugin, dependency, architecture, or gameplay scope changed.
- User-reported Android check: map touch response and zoom-in/zoom-out limits work. This is user-reported device evidence; no screenshot was supplied or required. Full visual/layout and edge-case checks remain separate.
- Exact next task: obtain the official 5.1.1 archive in a suitable environment, compare its bytes with the third-party claimed digest (without treating that digest as publisher-authenticated), inspect its embedded version/fields, then run reproducible topology and parent-code diagnostics before any import.

## 2026-12-11 — Admin-1 exception diagnosis and handoff update
- Reopened the user-supplied archive in the current runtime and inspected the source record for `BRA-1294` (Goiás, Brazil; `iso_3166_2=BR-GO`, `adm0_a3=BRA`, `check_me=20`). It is a Polygon with 1,417 exterior coordinates and one reported self-intersection at approximately (-47.3024819, -16.0400542). Natural Earth README itself warns that some Brazil boundaries may have insufficient points on straight segments and may be problematic when reprojected; this is contextual evidence, not proof of the cause of this specific ring error.
- A diagnostic-only Shapely `make_valid` preview returns a valid Polygon with area differing only by floating-point noise (~2.5e-14 relative). This preview was NOT written back, exported, or accepted as a repair. Source geometry remains unchanged. Recommended next gate: preserve source geometry and document either an explicit reviewed exclusion for Goiás or a separately versioned derived repair only after visual comparison and topology tests; no silent repair.
- The 458 unmatched features remain distributed over 74 parent codes because the game's 177-country display dataset omits or groups various territories/special units. These are not 74 straightforward sovereign-country matches. Do not force mappings to nearest country. Next work should classify codes into (a) explicit territory/overseas parent with a documented parent mapping, (b) special/disputed/neutral unit requiring a design decision, and (c) unsupported/no matching game country requiring an explicit excluded status. Keep each original `adm0_a3`, `admin`, and feature count in the crosswalk; do not silently drop rows.
- Archive checks already completed: 14,909,524 bytes; SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; MD5 `63b322fddc41d4c6877eafe4e763c897`; ZIP test passed; embedded version 5.1.1; 4,596 features; unique/non-null `adm1_code` and `ne_id`; 4,595 valid geometries; one invalid Goiás geometry; no positive-area overlaps among valid features. Checksum matches independent published references but is not a publisher-signed checksum.
- Source README says the theme is beta, coverage excludes some small/disputed units and principalities, statistical codes are incomplete, and some Brazil/North Africa/Central Asia boundaries may be undersampled for reprojection. It identifies Natural Earth as public-domain data; retain attribution/source/version and the beta caveats in the project data provenance.
- No geometry was repaired, no crosswalk was fabricated, no source archive/province dataset was committed, and no game code/data/dependencies/architecture/gameplay scope changed.
- **Exact next task for a new session:** create a review-only CSV/table proposal for the 74 unmatched parent codes and counts using the verified source attributes plus the current 177 country codes; classify obvious parent relationships only where source evidence is explicit, label all ambiguous cases `REVIEW_REQUIRED`, and do not integrate the data. Then ask the user only for any necessary scope decision.

## Code-quality tooling for GDScript — checked 2026-12-12

This section records research only. No dependency was installed and no workflow was changed.

### gdtoolkit (gdparse, gdlint, gdformat, gdradon)
- Sources: https://github.com/Scony/godot-gdscript-toolkit ; https://pypi.org/project/gdtoolkit/
- Latest PyPI release observed: **4.5.0** (2025-10-09). The repository's current `setup.py` on master reports version **4.5.1**, which does not match the latest PyPI release shown; whether 4.5.1 has been published as a PyPI release is **unverified**. For a reproducible CI proposal, pin the PyPI version explicitly rather than install an unpinned latest.
- License: MIT. The repository's complete `LICENSE` file was fetched and inspected on 2026-12-12 (Pawel Lampe, 2019).
- Runtime: Python package; its documented install path requires Python/pip and does not require launching Godot. Suitable in principle for a GitHub Actions job without installing Godot.
- Godot compatibility: README documents separate toolkit major versions for Godot 3 and Godot 4; it does not provide a precise Godot 4.4.1/4.8 compatibility matrix. The parser's support for every syntax construct in this project's 4.8-editor code is **unverified by this session**.
- External test report (not independently reproduced here): another AI reports gdtoolkit 4.5.0 parsed all 12 project GDScript files in `scripts/` and `tests/`; default gdlint reported 19 findings; setting max-line-length=120 left 4 findings; gdformat --check would reformat all 12 files because of the repository's four-space indentation versus gdformat tabs. Treat these counts and formatting-diff estimates as **unverified external results** until reproduced against the current commit. Do not run gdformat or auto-format files.
- Recommendation: if approved, use only `gdlint` with `.gdlintrc` setting `max-line-length: 120`, scoped to `scripts/` and `tests/`. Treat it as advisory/non-blocking initially.

### gdUnit4
- Sources: https://github.com/MikeSchulze/gdUnit4 ; https://godotengine.org/asset-library/asset/4390
- Latest release observed: **v6.2.3** in the release listing; the Godot Asset Library page supplied for this task lists v6.2.0, marked unstable, with minimum Godot 4.5 and maximum 4.7.x. Version details differ by source/page snapshot; check the exact selected release before adoption.
- License: MIT is shown by the Asset Library and the repository LICENSE page; exact LICENSE text was surfaced on the official repository page, but the GitHub API contents request redirected and did not return the file body in this session. Full-file/API verification is therefore **partially unverified**.
- Compatibility: official compatibility table says v6.2.x requires Godot 4.5–4.7.1, so it is not compatible with this repository's Godot 4.4.1 CI target. The v5.x line lists Godot 4.3, 4.4 and 4.4.1; exact latest v5 patch and its behavior in this project are **unverified**. Do not use v6.2.x with CI 4.4.1.
- Status: research only; no addon installed.

### GUT (Godot Unit Test)
- Source: https://github.com/bitwes/Gut
- Latest release observed through GitHub Releases API: **v9.6.1**; repository README also lists a 9.7.1 branch for Godot 4.7.x. For the repository's Godot 4.4.1 CI target, the README compatibility table identifies **GUT 9.4.0** as the 4.3.x–4.4.x line.
- License: MIT. The complete addon license at `addons/gut/LICENSE.md` was fetched and inspected on 2026-12-12 (Tom "Butch" Wesley, 2018).
- Godot compatibility: version-specific; do not install the latest release blindly on Godot 4.4.1. The 9.4.0 line is the documented compatible choice for 4.4.x.
- Status: research only; existing custom headless tests remain adequate for current needs. Migrating to GUT is not urgent.

### gdmutant (mutation testing)
- Source: https://pypi.org/project/gdmutant/
- Latest PyPI version observed: **0.1.4** (2026-10-04).
- License: PyPI metadata declares MIT (© 2026 kphutt); exact source-repository LICENSE file was not independently inspected in this session (**unverified**).
- Compatibility: PyPI lists Godot 4.7.0 as release-verified and 4.3+ as expected to work; runners include GUT 9.x and gdUnit4 6.x. It requires Godot and an already installed/enabled GUT or gdUnit4 runner when using those runners.
- Status: research note only; not suitable for the proposed Godot-free static-check job and not recommended now.

### CI and adoption decision
- Inspected current `.github/workflows/godot-validation.yml` on 2026-12-12. It runs one `validate` job on `ubuntu-latest`, installs Godot 4.4.1, then runs headless import, custom GDScript tests and data/config checks. It contains neither a top-level `concurrency` group nor `timeout-minutes`.
- The Actions API returned 50 of 407 total workflow runs; all 50 returned runs were `queued`, with zero `in_progress` and zero `completed`. The inspected run's `validate` job itself was queued. This proves a queue backlog exists in the observed API snapshot, but does **not** establish why: runner capacity/availability, account or repository concurrency limits, service-side scheduling, and the volume of pushes cannot be distinguished from the available evidence. Cause: **unknown / unverified**.
- A same-branch concurrency group with `cancel-in-progress: true` could reduce stale duplicate runs after rapid pushes, but it would not prove or necessarily resolve an account/runner capacity issue. Consider only after reviewing queue cause; do not apply automatically.
- Proposed optional change (await user approval): add a separate `static-checks` workflow/job that installs pinned gdtoolkit in Python only and runs `gdlint` over `scripts/` and `tests/` with `.gdlintrc` max-line-length 120. Set `continue-on-error: true`; do not install Godot, do not run `gdformat --check`, do not auto-format or commit source files. Report lint findings, including parser errors, as advisory. The first run must actually complete before any pass/fail statement is made.
- Current custom headless tests already cover country bounds, spatial grid, UI theme/layout, country info layout, map interaction region and panel text sizing. GUT/gdUnit4 migration is not urgent; do not replace these tests as part of this proposal.



### 2026-12-18 — Natural Earth Admin-0 hierarchy source clarified
- Official Natural Earth **Admin-0 Details** page for version 5.1.1 distinguishes four different layers: Sovereign States (209), Countries, Map Units (298), and Map Sub-units (360). It explicitly explains that sovereign states do not distinguish metropolitan and semi-independent portions, while map units distinguish cases such as the four constituent countries of the UK. This is the correct conceptual source for interpreting Admin-1 `sov_a3` and `adm0_a3`; they must not be treated as interchangeable ISO3 identifiers.
- Official feature listing provides explicit sovereign-state → country → map-unit → map-subunit name relationships. Examples visible in the listing include Aruba → Netherlands, Anguilla → United Kingdom, Åland → Finland, American Samoa → United States of America, Hong Kong S.A.R. → China, and Macau S.A.R. → China. These are source-backed examples only, not a completed 74-row crosswalk.
- Natural Earth Admin-0 Countries page states that its 258 features distinguish metropolitan and independent/semi-independent portions and use standard ISO/FIPS codes; it also warns that default boundaries are de facto. The project's current 177-feature map is a simplified 1:110m countries layer, so a parent-country match does not by itself decide whether a territory should be separately playable or merged into a parent in game.
- A frozen community mirror of the 5.1.1 Admin-0/Admin-1 archives is available with checksum metadata, but it is not the publisher. Use it only as a reproducibility aid; verify archive checksums/version against Natural Earth before relying on it.
- Sources: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-details/ ; https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-countries/ ; https://github.com/yuiseki/ne-admin0-10m
- No repository data, gameplay code, geometry, or dependencies changed. All 74 rows remain `REVIEW_REQUIRED`.
- Next: use the official Admin-0 feature listing as the evidence source to prepare a review-only candidate parent-name table; join to current map ISO3 only when a unique exact country-name/code match exists. Keep special cases (dependencies, disputed units, overseas territories, base areas, neutral territories) flagged for explicit game-policy review.


## 2026-12-18 — Evidence-based Admin-1 parent candidate crosswalk created
- Retrieved the Natural Earth 10m Admin-0 Map Units and Sovereignty GeoJSON layers from the Natural Earth Vector GitHub mirror, pinned at commit `ca96624a56bd078437bca8184e78163e5039ad19`. Verified feature counts: 298 map units and 209 sovereignty features. Natural Earth official page identifies these downloads as version 5.1.1.
- Joined all 74 existing unmatched Admin-1 parent codes to the source map-unit layer by exact `ADM0_A3`. All 74 had a source feature; no name-based guessing was used for this join.
- Created `data/review/admin1_unmatched_parent_candidates.csv` with source sovereign name/code, source TYPE/LEVEL, source ISO_A3, candidate game-country name/ISO3 where the sovereign name exactly matches a current map country (plus explicit canonical aliases United States of America→USA and United Kingdom→GBR), status, decision note, and pinned source evidence.
- Candidate table covers 74 rows / 458 Admin-1 features: 43 `SPECIAL_POLICY_REVIEW` rows have a parent candidate among the current 177 map countries (Netherlands NLD, United Kingdom GBR, Finland FIN, USA, Australia AUS, France FRA, New Zealand NZL, Denmark DNK, China CHN, Kazakhstan KAZ, Cuba CUB); 31 `NO_CLEAR_PARENT` rows have no corresponding parent in the current 177-country game map or are explicitly indeterminate. These are review candidates, not approved game mappings.
- Important: the source layer's `TYPE` includes Country, Dependency, Disputed, Lease, Geo unit, Indeterminate, and Sovereign country. Even when a sovereign parent matches an existing game country, do not attach the geometry until the user/game design decides whether that territory is a separate playable unit, merged, excluded, or specially handled. Independent microstates absent from the 177-country map must not be assigned to a different state.
- Original `data/review/admin1_unmatched_parent_crosswalk_review.csv` remains unchanged; no source geometry, game runtime data, scripts, or dependencies changed. No rows were approved or imported.
- Source provenance: official Natural Earth 10m Admin-0 Details page https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-details/ ; pinned source files in https://github.com/nvkelso/natural-earth-vector/tree/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ .
- Next: validate the new candidate CSV mechanically (74 unique codes, 458 summed features, every candidate has source evidence, only known statuses), then review special cases and prepare a short user decision summary. Do not repeat the source discovery, exact join, or direct ISO3 comparison. Do not import Admin-1 geometry without explicit validation and approval.


## 2026-12-18 — Admin-1 parent review guide prepared
- Added `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` as a review-only explanation of the 74 unmatched codes. It groups all 43 candidate associations (137 features) by current game-country candidate and all 31 no-clear-parent codes (321 features) by Natural Earth source TYPE.
- The 31 no-clear-parent rows consist of 28 source `Sovereign country` entries (311 features) absent from the current 177-country candidate-parent set, one `Geo unit` (ATG, 8 features), and two `Indeterminate` entries (KAS and PGA, 2 features total). No sovereignty or parent assignment is inferred for the indeterminate entries.
- The 43 candidate associations are split by source TYPE: 28 `Dependency`, 9 `Country`, 2 `Disputed`, 2 `Geo unit`, and 2 `Lease`. These TYPE labels are source classifications, not approved game ownership rules.
- Mechanical totals were checked against `admin1_unmatched_parent_candidates.csv`: 74 unique codes, 458 features total; 43 / 137 in `SPECIAL_POLICY_REVIEW`, 31 / 321 in `NO_CLEAR_PARENT`. All rows remain review-only; no geometry was attached or imported.
- Next: review the proposed treatment choices for the 43 special-policy rows and decide whether the current game map should omit or later add the 28 sovereign-country entries missing from the 177-country map. Do not alter game data or import geometry until the user explicitly approves the policy decisions.


## 2026-12-18 — Admin-1 source-TYPE decision matrix added
- Expanded `data/review/ADMIN1_PARENT_REVIEW_GUIDE.md` with a decision matrix grouped by the exact Natural Earth `TYPE` values in the candidate CSV: Country (9 codes / 36 features), Dependency (28 / 87), Disputed (2 / 2), Geo unit (3 / 18), Lease (2 / 2), Sovereign country (28 / 311), and Indeterminate (2 / 2).
- Added exact code lists for each TYPE and a consistency rule: any future parent attachment must have an explicit, version-controlled approval mapping; source sovereign association alone is not approval.
- This is still research/documentation only. No rows were approved, no game design policy was selected, no geometry/runtime data/scripts/dependencies changed.
- Next: obtain the project owner's policy decisions for the categories/codes, then create an approved mapping only from those explicit decisions. Keep all unresolved entries review-only; do not start geometry import yet.


## 2026-12-18 — Natural Earth 28-country expansion geometry audit
- Pinned source commit: `ca96624a56bd078437bca8184e78163e5039ad19`.
- 1:110m Admin-0 Countries: 177 features; none of the 28 target sovereign-country codes are present.
- 1:50m Admin-0 Countries: 242 features; all 28 target codes present; selected subset totals 798 coordinate points and 111,266 serialized characters.
- 1:10m Admin-0 Countries: 258 features; all 28 target codes present; selected subset totals 5,024 coordinate points and 204,991 serialized characters.
- Current project map: 177 features, 4,729 coordinate points, 128,258 serialized characters.
- Official Natural Earth page: https://www.naturalearthdata.com/downloads/50m-cultural-vectors/50m-admin-0-countries/
- Pinned 1:50m file: https://github.com/nvkelso/natural-earth-vector/blob/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ne_50m_admin_0_countries.geojson
- Pinned 1:10m comparison: https://github.com/nvkelso/natural-earth-vector/blob/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ne_10m_admin_0_countries.geojson
- Research recommendation: test a separate 1:50m subset before considering 1:10m; geometry-point totals are not FPS/RAM benchmarks. Keep the existing map unchanged until explicit implementation approval.


## 2026-12-18 — 1:50m country candidate subset validation
- Created review-only file `data/review/country_roster_28_candidates_50m.geojson` from the pinned Natural Earth 1:50m Admin-0 Countries source.
- Mechanical validation passed for 28 unique codes, 73 closed rings, and 798 finite in-range coordinate positions. No target code overlaps the existing 177-country map.
- The subset remains outside runtime paths. Topological validity and Android performance are not yet established.
- Current runtime loader/draw path inspected in `scripts/main.gd`: it reads only `data/world_countries.geojson`, caches shapes, and culls by screen bounds.


## 2026-12-18 — Additional 1:50m candidate geometry screening
- All 73 rings across the 28 target features passed ring closure and within-ring self-intersection screening; all are exterior rings, clockwise. Current 177-country geometry is predominantly clockwise (288 CW, 1 CCW).
- No cross-feature overlap, full GIS topology certification, Godot visual/tap test, or Android performance benchmark has been performed.
- Tiny-country extent/selection risk flagged for Vatican, Monaco, Nauru, San Marino, and Liechtenstein.


## 2026-12-18 — Runtime compatibility and map legibility review
- Reviewed project renderer and selection implementation in `scripts/main.gd` (project source, not an external source): zoom clamp 0.65–4.0; point-in-polygon selection; no minimum hit target.
- 1:50m Natural Earth source schema uses `ADMIN`, `ADM0_A3`, `CONTINENT`, whereas project loader expects `name`, `iso3`, `continent`. Direct load is incompatible without normalization.
- Pixel-size estimates are based on the pinned candidate geometry and current map-scale formula; not device-rendered measurements or performance benchmarks. See `COUNTRY_ROSTER_EXPANSION_DECISION.md` for values and recommendation.


## 2026-12-18 — Normalization and selection proposal evidence
- Added `data/review/COUNTRY_ROSTER_NORMALIZATION_AND_SELECTION_PROPOSAL.md` to capture the loader schema mapping, selection design options, and test/benchmark gates.
- Candidate Natural Earth `LABEL_X/Y` coordinates: all 28 present; 25 inside their own geometry; VAT, STP, VCT outside. These are not automatically suitable hit points.


## 2026-12-18 — Cross-scale neighbor point check
- Candidate label locations compared with current game map: Vatican/San Marino inside current Italy; Andorra inside current France; Liechtenstein inside current Austria and Switzerland. This is a point-level warning only, not a polygon overlay certification.
- Full polygon-level overlap/border validation is required before integrating the 1:50m candidate with the existing 1:110m roster.


## 2026-12-18 — Same-scale 50m neighbor geometry comparison
- Pinned Natural Earth 1:50m source commit remains `ca96624a56bd078437bca8184e78163e5039ad19`.
- Created review-only 1:50m neighbor subset `data/review/country_roster_4_neighbors_50m_candidates.geojson` for ITA/FRA/AUT/CHE (1,890 coordinate positions).
- Current 1:110m map had sampled interior overlap with VAT/SMR/AND/LIE candidates; same-scale 1:50m neighbor sampling showed zero candidate interior samples inside those neighbors. See `COUNTRY_ROSTER_EXPANSION_DECISION.md` for sample counts and estimated point-count trade-off.
- Sampling is not formal GIS topology validation; do not treat it as final geometry approval.


## 2026-12-18 — Full-map 1:50m source size and structural check
- Pinned Natural Earth 1:50m Admin-0 Countries source at `ca96624a56bd078437bca8184e78163e5039ad19`.
- Selected 205 features (current 177 + target 28): 98,705 coordinate positions, 1,535 polygons, 1,547 rings. Structural checks passed.
- Compared with current map: 4,729 positions / 128,258 text chars vs estimated compact 1:50m normalized 2,251,138 chars; 20.87× positions, 17.6× compact text.
- Raw 1:50m is not approved for runtime. Whole-world topology-aware simplification and Android profiling are required. Mapshaper remains offline-only candidate; do not add as runtime dependency.


## 2026-12-18 — 32-feature coordinated 1:50m package validated (review-only)
- Revalidated the 28 new-country candidate and 4 same-scale neighbor replacement candidate files against the current 177-feature runtime roster.
- The 28 new-country features have 28 unique codes and names, with no collision against current runtime ISO3 values. The four replacement features are exactly CHE/ITA/FRA/AUT, all already present in the current map.
- Across all 32 features: Polygon/MultiPolygon only; 95 rings, all closed; all coordinate positions finite and within longitude/latitude bounds; no empty geometries or missing names/codes. Coordinate total: 2,688 (798 new-country + 1,890 neighbor replacement).
- Exact shared edge segments found for targeted pairs: VAT–ITA 5, SMR–ITA 6, AND–FRA 8, LIE–AUT 9, LIE–CHE 5. This supports compatibility for these specific shared borders but is not full GIS topology certification.
- Created normalized review-only package: data/review/country_roster_32_candidates_50m_review_only.geojson. It contains 32 features with name/iso3/continent, candidate role, source scale, and REVIEW_ONLY_NOT_RUNTIME_DATA status.
- Runtime map, scripts, UI, gameplay, dependencies, and workflows remain unchanged. No Android performance benchmark has been run. Estimated coordinated map geometry is 7,308 points (+54.5% versus 4,729), not an FPS/RAM measurement.
- Next: prepare a repeatable Android baseline-versus-candidate profiling checklist and inspect the existing manual build workflow. Do not import or switch runtime geometry without separate explicit approval.


## 2026-12-18 — Mapshaper simplification and topology documentation review
- Official Mapshaper docs reviewed:
  - Simplification: https://mapshaper.org/docs/guides/simplification.html
  - Topology/cleaning: https://mapshaper.org/docs/guides/topology.html
  - Command reference: https://mapshaper.org/docs/reference.html
- Docs confirm exact-coordinate topology detection, possible near-matching border misalignment, cleaning behavior, simplification intersection rollback, and `keep-shapes` multipart caveat.
- See `data/review/COUNTRY_ROSTER_SIMPLIFICATION_ACCEPTANCE_CHECKLIST.md` for QA gates. Mapshaper remains offline-only research; no install or runtime dependency.


## 2026-12-18 — Android map profiling plan prepared
- Inspected the live project map renderer and all three GitHub Actions workflows. The renderer currently loads only `data/world_countries.geojson`; `scripts/main.gd` has no FPS/memory monitor or performance logging.
- All three workflows (`android-apk.yml`, `gdscript-lint.yml`, `godot-validation.yml`) are manual-only via `workflow_dispatch`; no trigger or workflow change was made. Latest user-confirmed APK remains run #15 / commit `0720097fd916f37833e4826e632ef8f1e59f2040`; it is not a baseline benchmark.
- Added `data/review/ANDROID_MAP_PERFORMANCE_PROFILE_PLAN.md` describing repeatable baseline/candidate measurements for launch time, FPS, memory, pan, zoom, selection, and five-minute sustained use on the same Android device.
- Measuring an exported APK accurately will require a temporary debug-only in-game readout; this is a code change and has not been made. The candidate APK also requires a separate approved runtime integration step.
- Next: wait for explicit approval before adding temporary instrumentation or integrating the review-only 32-feature map package. Until then, preserve the working 177-country runtime map.


## 2026-12-19 — Independent geometry validation reference: Shapely / GEOS
- Shapely: https://github.com/shapely/shapely — BSD 3-Clause. Official API reference: https://shapely.readthedocs.io/en/2.1.2/reference/shapely.coverage_is_valid.html and https://shapely.readthedocs.io/en/2.1.2/reference/shapely.coverage_simplify.html .
- GEOS engine: LGPL 2.1 (license link: https://libgeos.org). Shapely 2.1 coverage validation/simplification APIs require GEOS 3.12.0 or newer.
- Intended use: offline/review-only validation of the pinned 205-country Natural Earth 1:50m subset. Use individual `is_valid` / `is_valid_reason` checks and coverage checks for overlaps/shared-edge matching; interpret gap-width checks carefully because longitude/latitude degrees are not uniform physical distances. Do not add Shapely or GEOS to the Godot/Android runtime.
- Session environment check: Shapely 2.1.2 + GEOS 3.13.1 available; a synthetic adjacent-polygon smoke test passed. The pinned Natural Earth dataset itself was not tested in this session because the local analysis container had no outbound network and could not receive the GitHub connector's fetched file bytes.
- Mapshaper remains the existing MPL-2.0 offline candidate for topology-aware simplification, not a validator substitute. Its automatic `-clean` repair can change boundaries and must not be run blindly.
