# Continue This Project in a New Chat

We are continuing **Grand Strategy Mobile**, an original Android-first grand strategy game inspired by HOI4's strategic depth. It is separate from Eternal Dusk. The user works mainly from an Android phone.

## Mandatory first steps
1. Read and obey `AI_SESSION_PROTOCOL.md`.
2. Verify the live default branch, latest commit, and GitHub Actions status.
3. Read `MASTER_PROJECT_RULES.md`, `AI_SESSION_PROTOCOL.md`, this file, `README.md`, `GAME_FEATURES.md`, `TECH_STACK.md`, `ASSET_SOURCES.md`, `ROADMAP.md`, `PROGRESS.md`, and `RESEARCH_SOURCES.md`.
4. Inspect the actual source files relevant to the next task and give the concise startup report required by the protocol.
5. Resume the first unfinished dependency/task in `PROGRESS.md`; never rely only on chat memory or repeat completed work.

## Standing user decisions
- Android-first, touch-first, **landscape/horizontal** presentation.
- Godot 4.x + GDScript; the user screenshot showed **Godot 4.8.stable**. CI currently uses Godot 4.4.1; don't assume identical behavior.
- Free sources only; verify exact asset and code licenses.
- HOI4 is inspiration only. Never copy proprietary game code, art, maps, UI, or text.
- Do not invent or implement unapproved gameplay features or major architecture changes.
- User wants substantial work to be informed by other developers' GitHub projects, real source-code inspection, official Godot documentation, and reusable open-source solutions. **Do not assume every system must be written from scratch.**
- Batch related work and automate checks. Do not ask the phone-only user to test every small edit; request a phone screenshot only at a meaningful visual/runtime milestone or when only their device can verify the issue.

## Open-source-first workflow
For every substantial task:
1. Search GitHub and official documentation for relevant game systems, GDScript libraries, map/province tools, UI frameworks, themes, art, fonts, save/data systems, and test harnesses.
2. Inspect actual source files, maintenance/release state, Godot version, dependencies, Android suitability, performance implications, and exact LICENSE.
3. Compare the strongest viable options. Reuse/adapt a small suitable component if licensing and compatibility allow; retain notices and record exact upstream source, version/commit, files, and changes.
4. If license is missing/unclear or platform compatibility is uncertain, use it as reference only. Never copy whole games or blindly add large dependencies.
5. External repositories must not expand approved game scope or override `GAME_FEATURES.md`.

## Current verified repository state
- Early world-country map prototype; **not yet a playable grand-strategy game**.
- Reduced Natural Earth 1:110m GeoJSON with 177 country-level features; these are not strategic provinces.
- Main renderer is GDScript polygon drawing; basic country selection, touch pan/pinch code, and zoom buttons exist.
- Landscape configuration is 1280×720 reference viewport, handheld landscape, canvas_items stretch with expand, Compatibility renderer.
- User successfully launched the earlier main scene in Godot 4.8.stable before the landscape change. The landscape result has not yet been confirmed by a new phone screenshot.
- No province/state-level map, strategic simulation, economy, diplomacy, military systems, save/load, localization, or Android release yet.
- CI headless import and data checks are not Android runtime or touch tests.

## Research shortlist in RESEARCH_SOURCES.md
- Map/provinces: OpenGS, gs-map-editor, Province Map Builder.
- Map data/editor/serialization/testing: Crusade.
- Touch HUD/UI: GoHUD; compare against native Godot Control nodes before adoption.
- Theme/art styling: Themey.
- Menus/settings patterns: Godot Main Menu.
- Simulation/testing patterns: Sparta and Ironbound.
- Other projects such as Sovereign and AGPL-licensed references have explicit reuse restrictions recorded in the research index.
- These are research candidates, **not dependencies already integrated**. No code or art from the new UI candidates has been copied.

## Exact next task — RESEARCH ONLY
1. Treat the comprehensive research snapshot and source-level deep dive in RESEARCH_SOURCES.md as completed baseline; do not repeat broad discovery.
2. Continue only with targeted source/license verification for the named gaps: Province Map Builder package, GoHUD/Themey exact source/assets, and GS Map Editor extension requirements.
3. Compare cached polygons versus a province ID lookup map, and native Godot Control versus one minimal UI candidate. Keep findings separate from approved design.
4. Give the user a concise evidence-based research report and identify decisions requiring approval.
5. Keep the research-only lock active. No code, scene, project setting, plugin, asset, gameplay, or architecture changes until explicit implementation authorization.

## Authorization and phase gate
The user's instruction to continue authorizes the current research/preparation task only. The active phase lock in MASTER_PROJECT_RULES.md and AI_SESSION_PROTOCOL.md overrides any implementation-oriented wording in older notes. Do not edit game code, scenes, project settings, import plugins/assets, or change approved gameplay/architecture until the user explicitly authorizes implementation. Open-source-first research and documentation updates are allowed.
