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


## Open-source-first development rule (user-approved)
- Do not develop the game in isolation or assume that every system must be invented from scratch. For every substantial task, actively search GitHub and the web for relevant open-source Godot projects, reusable libraries/addons, technical examples, and official documentation.
- Prefer studying mature, relevant repositories and their real source code before designing a new implementation. Compare multiple candidates when useful; inspect architecture, data formats, algorithms, UI/input patterns, tests, performance constraints, maintenance activity, Godot version, and Android suitability.
- Reuse suitable existing code or libraries when this is legally permitted and technically safer/better than writing an equivalent system. Adapt only the smallest relevant parts; do not import an entire game or add a large dependency without a clear reason.
- Before any code reuse, inspect the exact repository LICENSE and the license of the specific files/assets. Record the source URL, commit/tag/version, license, required notices/attribution, files reused, and modifications in RESEARCH_SOURCES.md (and asset records where applicable). If no clear compatible license exists, use it for ideas only; do not copy code/assets.
- External projects are references, not authority over our approved game design. Never import their features just because they exist. Keep GAME_FEATURES.md and user-approved scope in control.
- The user explicitly wants open-source research to materially help development and does not want the assistant to limit itself to writing everything alone. This is a standing project rule, not permission for unapproved gameplay features, architecture changes, paid services, or license violations.
- Batch related work and use CI/headless tests where possible. Do not ask the user for screenshots or manual checks after every tiny change; request a concise phone check only at meaningful visual/runtime milestones or when only the user's device can verify the issue.

## Mandatory AI session protocol
`AI_SESSION_PROTOCOL.md` is mandatory for every AI session. Read and follow it before any project work. It defines startup inspection, exact continuation, approved scope, source/license discipline, testing honesty, GitHub updates, and end-of-session handoff. If it conflicts with a casual assumption or an old chat summary, follow the live repository documents and ask the user when a real requirement conflict remains.


## Research-first phase lock (user-approved — 2026-12-11)
- The current phase is **research and preparation only**. Do not write, modify, refactor, or add game implementation code; do not import plugins/assets; do not change scenes or project settings until the user explicitly says to begin implementation.
- During this phase, research the whole project needs: grand-strategy systems, province/map pipelines and editors, simulation/data architecture, UI/HUD, graphic themes/icons/fonts, mobile touch UX, save/load, settings, localization, performance, automated testing, and free asset sources.
- Search GitHub and official/primary documentation broadly. Inspect real source files and exact license terms; distinguish verified facts from README claims and unverified compatibility.
- Build and maintain a ranked research catalog with source URL, checked date, relevant files/features, license and attribution, engine/version, Android suitability, maintenance status, risks, and status (reference-only / candidate / approved / integrated).
- Look for better alternatives before settling on a candidate. Do not assume the current shortlist is exhaustive or that a popular/starred repository is automatically best.
- Do not copy entire repositories into our game. If later implementation is authorized, select only the smallest useful, license-compatible components and document provenance/notices.
- Suggestions that would alter gameplay scope or architecture must be presented to the user first. Do not add them to approved design docs until the user approves.
- End the research phase with a concise report of what was researched, strongest candidates, unresolved gaps, and whether meaningful further research remains. Only resume game implementation after explicit user authorization.


## Current phase override — implementation authorized (2026-12-11)
The user explicitly authorized development to resume on 2026-12-11. This supersedes the earlier research-only phase lock below. Continue only the already approved scope in GAME_FEATURES.md and ROADMAP.md. This does not authorize scope expansion, new unapproved gameplay features, major architecture changes, paid resources, or dependencies with unresolved licenses/compatibility. Ask before those decisions.


## Always-current GitHub source-of-truth rule (user-approved 2026-12-11)
- GitHub is the canonical project memory. Keep it synchronized during every session, not just at the end.
- Before work, verify the live default branch/latest commit and read the current handoff, progress, relevant design/source files, and latest test evidence. Live repository state overrides chat summaries.
- After every meaningful implementation, test, discovery, blocker, or user decision, update the relevant documentation in the same session. At minimum keep PROGRESS.md, CONTINUE_HERE.md, and SESSION_SUMMARY.md aligned; update ROADMAP.md, CHANGELOG.md, RESEARCH_SOURCES.md, TECH_STACK.md, and ASSET_SOURCES.md when their facts change.
- Always record current phase/milestone, implemented vs tested status, exact engine and CI versions, latest verified commit, test outcomes, limitations, sources/licenses, and one exact next task.
- When a rule or phase changes, search and reconcile every handoff/status document that repeats the old rule. Fetch the saved files again to verify the final content is consistent.
- Commit related code and handoff updates together when practical. Never claim a file update or test succeeded without checking the live saved file or result.
- Before ending a session, verify latest commit, Actions status, and live handoff documents. New chats must not repeat completed research or trust stale chat summaries.
