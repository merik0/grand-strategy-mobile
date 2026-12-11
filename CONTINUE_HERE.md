# Continue This Project in a New Chat

We are continuing **Grand Strategy Mobile**, an Android-first grand strategy game whose primary reference is Hearts of Iron IV (HOI4). It should have comparable strategic depth while being original and designed for touch screens. This is not the separate Eternal Dusk project.

## Mandatory first steps
0. Read and obey AI_SESSION_PROTOCOL.md before doing anything else. It is mandatory.
1. Inspect the GitHub repository merik0/grand-strategy-mobile on its current default branch and verify the latest commit and Actions status.
2. Read MASTER_PROJECT_RULES.md, AI_SESSION_PROTOCOL.md, CONTINUE_HERE.md, README.md, GAME_FEATURES.md, TECH_STACK.md, ASSET_SOURCES.md, ROADMAP.md, PROGRESS.md, and RESEARCH_SOURCES.md.
3. Inspect the actual source files and relevant commit history. Do not rely on chat memory alone.
4. Give the required startup report: completed, implemented, tested, untested, blockers, exact next task, and relevant approved sources.
5. Resume the first unfinished task in PROGRESS.md; do not repeat completed work.

## Safety against breaking the project
- Do not rewrite or delete working files wholesale.
- Do not add unapproved features or change the approved design.
- Make one small, reversible change at a time.
- Preserve a known-good commit before risky changes.
- Inspect diffs and run the relevant tests.
- Update progress and changelog after meaningful work.
- Never claim a test passed unless it actually was run.
- Ask before major architecture, scope, or asset/license decisions.
- The user mainly works from an Android phone; do as much GitHub work directly as possible and keep any unavoidable phone test short.

## Current verified repository state
- The project has a portrait-first country-map prototype, not a playable strategy game.
- The map uses reduced Natural Earth country boundaries (177 country-level features); these are not strategic provinces.
- The mobile HUD, country tap selection, pan, pinch zoom, and plus/minus zoom controls are implemented in code but still require runtime/device validation.
- The plus/minus touch hit areas were aligned with their visible buttons in commit 9cceae4.
- GitHub Actions run 48776393245 for commit 48f8d8a4e60cd4f739c26cb329e2e8d9196535b7 completed successfully. It performed a Godot 4.4.1 headless editor import and JSON/GeoJSON checks.
- Godot 4.4.1 is the CI target only. The user's installed editor version is not yet recorded.
- CI success does not establish that the game launches or works on Android.

## Exact continuation
The next task is user-device validation: open/import the repository in the Android Godot editor, run the main scene, and check map visibility, country tap selection, one-finger pan, two-finger pinch zoom, and both zoom buttons. Record the user's exact Godot version and any errors. Do not implement the country information panel until this validation has been completed. If the user cannot run the scene, troubleshoot only the exact error they provide and do not make speculative changes.

## Authorization
A clear "devam et" or "başla" in the current chat authorizes continuing the already-approved roadmap and the open-source research/implementation workflow. It does not authorize unapproved gameplay features, major architecture changes, paid resources, or license-risky reuse.
