# Continue This Project in a New Chat

We are continuing **Grand Strategy Mobile**, an Android-first grand strategy game whose primary reference is Hearts of Iron IV (HOI4). It should have comparable strategic depth while being original and designed for touch screens. This is not the separate Eternal Dusk project.

## Mandatory first steps
0. Read and obey AI_SESSION_PROTOCOL.md before doing anything else. It is mandatory.
1. Inspect the GitHub repository merik0/grand-strategy-mobile on its current default branch and verify the latest commit and Actions status.
2. Read MASTER_PROJECT_RULES.md, AI_SESSION_PROTOCOL.md, CONTINUE_HERE.md, README.md, GAME_FEATURES.md, TECH_STACK.md, ASSET_SOURCES.md, ROADMAP.md, and PROGRESS.md.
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
- The CI workflow was changed to install Godot from the official release archive in commit 92e55be; check the latest Actions run before relying on it.
- Godot 4.4.1 is the CI target only. The user's installed Godot version is not yet recorded.
- The first CI attempt failed at setup because a third-party setup action could not be resolved; that attempt did not validate the project.

## Exact continuation
Check the new CI run for commit 92e55be. If CI passes, record that evidence, then continue with the documented Godot/Android runtime validation. If CI fails, inspect its logs and fix only the reported issue. Do not implement the country information panel until the map prototype's required validation has been completed.

## Authorization
A clear "devam et" or "başla" in the current chat authorizes continuing the already-approved roadmap only. It does not authorize new features or major redesign.
