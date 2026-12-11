# Master Project Rules

## Project identity
Grand Strategy Mobile is an original Android-first grand strategy game. Hearts of Iron IV (HOI4) is the primary reference for strategic depth, systems thinking, map presentation, and broad gameplay feel. It is a reference only: do not copy HOI4 source code, proprietary assets, text, UI artwork, or protected content.

## Non-negotiable workflow
1. Read this file, README, PROGRESS, ROADMAP, GAME_FEATURES, TECH_STACK, ASSET_SOURCES, and relevant source files before editing.
2. Inspect the current branch, latest commit, file contents, and diffs. Never work from assumptions or stale chat summaries.
3. Do not remove, rename, replace, or broadly rewrite working files without explicit approval.
4. Make small, focused, reversible changes. One coherent milestone per commit with a descriptive message.
5. Preserve the last known-good state. Before risky work, use a branch or a checkpoint commit.
6. Run the available checks after each change. Record exactly what ran and its result. Never label something tested if it was only read or reasoned about.
7. Keep **planned**, **implemented**, and **tested** status distinct.
8. Update PROGRESS.md, ROADMAP.md, and CHANGELOG.md when meaningful work is completed.
9. If requirements conflict or a design change is needed, stop and ask the user. Do not invent features.
10. The user primarily works from an Android phone. Give short, phone-friendly steps and avoid requiring a desktop workflow where possible.

## Design scope
Follow GAME_FEATURES.md. The user approved the listed grand-strategy systems and asked not to add more systems without asking first. Multiplayer, mod support, and achievements are future evaluation only, not approved implementation scope.

## Technical guardrails
- Godot 4.x and GDScript unless the user approves a change.
- Android-first touch UI; never assume keyboard/mouse is the primary input.
- Optimize for mobile memory, battery, rendering, and readable touch targets.
- Keep data-driven content separate from simulation logic.
- Avoid premature complexity; build and test in layers.
- No paid assets or services unless the user explicitly approves.
- Verify the license of every individual asset before inclusion and record attribution/requirements.

## Session authorization
A new chat must not assume permission to make changes. It should inspect and report the current state, then ask before editing unless the user explicitly authorizes work in that chat. Authorization in one chat does not automatically authorize future sessions.

## Completion definition
A feature is complete only when its implementation exists, relevant checks pass, and its status/test evidence is recorded. A placeholder, mockup, plan, or unverified script is not a completed feature.


## Mandatory AI session protocol
`AI_SESSION_PROTOCOL.md` is mandatory for every AI session. Read and follow it before any project work. It defines startup inspection, exact continuation, approved scope, source/license discipline, testing honesty, GitHub updates, and end-of-session handoff. If it conflicts with a casual assumption or an old chat summary, follow the live repository documents and ask the user when a real requirement conflict remains.
