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

## Exact next task
1. Check Actions run `48781722259` for the research-catalog commit; at handoff it was still in progress. Record its final result only after it finishes.
2. Review the current landscape map renderer and inspect more source code from OpenGS/Crusade for a lightweight, stable province-data and map-selection path suitable for Android.
3. Evaluate GoHUD and Themey with a minimal isolated compatibility/performance review; do not add either framework to the game until the benefit, version support, and asset licensing are confirmed.
4. Make the next small, reversible improvement within the current map milestone; run CI/headless checks and update PROGRESS/CHANGELOG.
5. Request one phone screenshot only after a meaningful landscape layout milestone. Keep country details/gameplay systems behind the existing map validation gate.

## Authorization
The user's instruction to continue authorizes work along the already approved roadmap and the open-source-first workflow. It does not authorize unapproved gameplay features, major architecture changes, paid assets/services, or license-risky code reuse.
