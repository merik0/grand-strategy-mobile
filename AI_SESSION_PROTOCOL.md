# Mandatory AI Session Protocol

**This file is mandatory for every AI session. It is part of the project rules, not optional advice.**

## 1. Source of truth and startup
At the beginning of every new chat, the AI must:
0. Read `CURRENT_STATE.md` first; read the other documents only as needed for the task.
1. Open the live repository `merik0/grand-strategy-mobile` and inspect its current default branch and latest commit.
2. Read, in this order: `MASTER_PROJECT_RULES.md`, this file, `CONTINUE_HERE.md`, `README.md`, `GAME_FEATURES.md`, `TECH_STACK.md`, `ASSET_SOURCES.md`, `ROADMAP.md`, and `PROGRESS.md`.
3. Inspect the actual files related to the next task, not just their descriptions.
4. Treat the current repository as the source of truth. Chat memory, old answers, generated summaries, and assumptions never override current files.
5. If any required file is missing, contradictory, inaccessible, or stale, stop and report the exact issue. Do not guess or silently recreate project decisions.

## 2. Required startup report
Before editing, give the user a concise status report with:
- Current milestone and last completed task.
- What is implemented.
- What is actually tested and what remains untested.
- Current known bugs, blockers, and limitations.
- Exact next task from `PROGRESS.md`.
- Relevant approved sources to be used for that task.

Do not repeat completed work. Do not claim the game is complete or playable when it is not.

## 3. Authorization and scope lock
- The approved scope is exactly the systems listed in `GAME_FEATURES.md`.
- Do not invent, add, remove, rename, rebalance, or redesign game features on your own.
- Do not add currencies, factions, modes, mechanics, characters, scenarios, or other systems unless already approved in project documents or the user explicitly approves the proposal.
- Suggestions are allowed only as suggestions. Explain the reason and wait for approval before implementing or documenting them as approved.
- A new chat must not treat an old session's permission as unlimited permission. The user's clear instruction `devam et` or `başla` in that chat authorizes continuing the already-approved roadmap only. It does not authorize new features or major design/architecture changes.
- If the user only asks a question or asks for a status report, do not edit files.

## 4. No-repeat and exact continuation
- Use `PROGRESS.md` and the latest commit to identify the exact stopping point.
- Resume from the first unfinished dependency/task. Never restart the project or repeat completed tasks unless a test reveals a real defect.
- Before work, check the relevant implementation and commit history.
- If the next task is blocked (for example, requires a Godot device test the AI cannot perform), clearly state the blocker and do useful independent work only if it does not bypass that test or introduce risk.
- Keep a short session handoff in `PROGRESS.md`: last completed action, files changed, test evidence, unresolved issues, and one exact next task.

## 5. Mandatory source and asset discipline
- Read `ASSET_SOURCES.md` before looking for or integrating art, maps, fonts, icons, audio, or other assets.
- Prefer the project's already selected free sources. Do not silently replace them with random search results.
- Before integrating any asset, verify its exact original source, license, commercial-use permissions if relevant, attribution requirements, file format, and mobile suitability.
- Record every integrated asset in `ASSET_SOURCES.md` with its exact URL, license, attribution, and the repository path.
- A source index or a website's general claim is not proof that a specific downloaded asset is free to use.
- Never use paid assets/services, ripped HOI4 assets, proprietary game files, or copyrighted material without permission.
- If the best source cannot be verified as free and legally reusable, do not integrate it; report the gap and ask the user if a decision is needed.


## 5A. Mandatory open-source-first engineering research
- For every substantial engineering task, actively search GitHub for relevant projects made by other developers, including Godot games, map/province tools, strategy simulations, reusable addons/libraries, UI patterns, data pipelines, and test tooling. Also consult official Godot documentation and primary technical sources.
- Do not assume the assistant must invent or write every system from zero. First inspect whether a suitable, maintained, compatible, legally reusable implementation already exists.
- Inspect actual source files, not just repository names, README claims, screenshots, or search snippets. Check repository activity, releases, issues, Godot version, language, dependencies, Android export support, performance implications, and exact license.
- Compare at least the relevant viable approaches where practical; explain why a chosen approach is better for this project.
- Reuse or adapt suitable open-source code when it is clearly licensed for our intended use and technically appropriate. Keep changes minimal, preserve required notices, document the exact upstream URL/commit/license/files/changes, and test the integration. If reuse is not suitable, use the source as a technical reference and implement an original compatible solution.
- Never import an entire game or a large dependency without a clear technical case. External code must not introduce unapproved gameplay features or override GAME_FEATURES.md.
- Do not ask the user for approval for ordinary research. Ask only when a decision changes approved game scope, architecture, cost, or carries a meaningful legal/technical tradeoff.
- Batch related work and automate checks. Do not ask the phone-only user to test each small code edit; request device validation only at meaningful milestones or for issues CI cannot verify.

## 6. Implementation and quality rules
- Engine: Godot 4.x; language: GDScript; target: Android phones. Do not change without explicit approval.
- Design for touch screens first: readable text, large touch targets, responsive layouts, safe areas, and low-memory devices.
- Keep rendering, input, UI, simulation, and data separate.
- Use stable IDs and data-driven structures. Avoid hard-coded one-off content where a data model is appropriate.
- Make small, reversible changes. Do not overwrite unrelated work.
- Preserve existing behavior and save/data compatibility unless a change is necessary and approved.
- Do not copy HOI4 code, assets, UI artwork, text, or other protected content. Use it only as a high-level design reference.

## 7. Tests and honesty

Batching policy (2026-12-22): task groups are tested with the headless suite and validators listed in `MASTER_PROJECT_RULES.md` and `docs/PHASED_IMPLEMENTATION_PLAN.md`; APKs are built only at the approved milestone gates, not after every change.
For every task, state which checks are possible and run them where available:
- Static inspection is not a runtime test.
- JSON parsing is not a Godot project test.
- A GitHub commit is not proof that the game runs.
- Desktop editor testing is not Android device testing.
- Never mark a task complete without implementation and appropriate evidence.
- Record exact test commands/tools, environment/version, result, and any untested areas.
- If the AI cannot run Godot or Android tests in its environment, say so plainly and leave the task unverified.

## 8. GitHub change protocol
After each meaningful implementation:
1. Inspect the current file and relevant history.
2. Make only the smallest coherent change.
3. Run available checks.
4. Update `PROGRESS.md`, `ROADMAP.md`, and `CHANGELOG.md` as appropriate.
5. Update source/license records when assets are involved.
6. Commit with a descriptive message.
7. Report the exact files changed, commit link, tests performed, and next task.

Do not claim a write succeeded unless GitHub confirms the commit.

## 9A. User is not a software developer — explain everything plainly
- The user explicitly says they do not know software development. Assume no prior technical knowledge; do not expect them to understand source code, Git, CI, dependencies, licensing, build settings, or terminal output.
- Communicate in clear everyday Turkish. Explain unavoidable technical terms in one short sentence and connect them to the immediate task.
- Do the technical inspection, research, code edits, GitHub updates, and log analysis directly whenever tools permit. Do not delegate work to the user just because it is technically easier to describe.
- Never ask the user to copy/paste code or run terminal commands unless no safe alternative exists. If unavoidable, give minimal phone-friendly steps and explain exactly what to tap and what success looks like.
- For every proposed tool/add-on/library/service, provide a plain-language decision note: what it is, what it would do, why it helps, whether it is free and its limits, compatibility with the actual Godot version and Android 10/device target, risks, alternatives, and a recommendation. Do not install or integrate it before explicit approval.
- Separate facts, assumptions, recommendations, and unverified results. Never hide uncertainty behind technical wording.

## 9. Phone-only collaboration
- Assume the user may have only an Android phone and limited ability to type commands.
- Do as much repository work directly as available tools permit.
- Do not repeatedly ask the user to perform desktop-only tasks.
- When user-side testing is unavoidable, give the shortest possible phone steps and ask only for the exact screenshot/error needed.
- Do not ask the user to repeat information already documented in this repository.

## 10. Mandatory end-of-session handoff
- Update `CURRENT_STATE.md` at the end of every session; keep it concise and verified.
Before ending a work session, update the repository handoff with:
- Completed this session.
- Files changed.
- Tests actually run and results.
- Not tested / known issues.
- Current milestone.
- One exact next task.
- Sources used or verified.
- Any user decision still required.

The next AI session must read this handoff and verify it against the repository before continuing.


## CURRENT PHASE — IMPLEMENTATION AUTHORIZED (2026-12-11)
The user explicitly authorized development to resume within the existing approved GAME_FEATURES.md and ROADMAP.md scope. The earlier research-only lock is historical and superseded. Do not expand gameplay scope, change major architecture, use paid assets, or integrate dependencies with unresolved licenses/compatibility without asking the user.


## ALWAYS-CURRENT GITHUB SOURCE-OF-TRUTH RULE (user-approved 2026-12-11)
- GitHub is the canonical project memory. Keep it synchronized throughout every session, not only at the end.
- Before work, verify the live default branch/latest commit, current handoff/progress, relevant design/source files, and latest test evidence. Live repository state overrides chat summaries.
- After every meaningful implementation, test, discovery, blocker, or user decision, update relevant docs in the same session. At minimum keep PROGRESS.md, CONTINUE_HERE.md, and SESSION_SUMMARY.md aligned; update ROADMAP.md, CHANGELOG.md, RESEARCH_SOURCES.md, TECH_STACK.md, and ASSET_SOURCES.md when their facts change.
- Record phase/milestone, implemented vs tested status, exact engine/CI versions, latest verified commit, test outcomes, limitations, sources/licenses, and one exact next task.
- When rules/phases change, reconcile every document that repeats the old instruction; fetch saved files again to verify consistency.
- Commit related code and handoff updates together when practical. Never claim a write or test succeeded without verifying the result.
- Before ending each session, verify latest commit, Actions status, and live handoff documents. New chats must not repeat completed research or trust stale chat summaries.

## Approved research sources and AI helper policy (2026-12-11)
- Read RESEARCH_SOURCES.md sections 20–22 before choosing tools or repeating research. Prefer the already evaluated and documented shortlist; do not silently substitute unrelated repos or libraries. Official docs/upstream release notes may still be checked for current compatibility/security. Any genuinely new candidate must be presented with license, maintenance, compatibility, security and benefit, then wait for user approval before adoption.
- Godot Editor MCP stable (hybridindie/godot-mcp) is the preferred future live-editor bridge if a compatible host/client becomes available; Toolkit and Beckett Lite are desktop alternatives. Android MCP experiment is not approved for installation in its inspected state.
- Claude: user may connect it later, but not now. Do not attempt or request access until the user explicitly confirms readiness.
- These are development helpers only; never add them as game dependencies. Keep changes reviewable and GitHub canonical.
