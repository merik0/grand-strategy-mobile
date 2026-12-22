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


## User technical-experience and plain-language rule (user-approved 2026-12-18)
- The user has explicitly said they do not know software development. Never assume they understand programming, Git, CI, APIs, dependencies, licenses, build errors, or developer terminology.
- Explain decisions in clear everyday Turkish. If a technical term is necessary, define it briefly the first time and explain why it matters to this game.
- Do not ask the user to edit code, run terminal commands, inspect logs, resolve merge conflicts, or make desktop-only changes when the assistant can do the repository work directly.
- When user action is unavoidable, provide the shortest possible phone-friendly steps, one action at a time, and say exactly what screen/button/result to look for.
- Before recommending any tool, plugin, library, service, or workflow change, explain what it is, what it does here, practical benefit, free limits/costs, Godot/Android/project compatibility, risks, simpler alternatives, and whether it is recommended. Clearly separate recommendation from installation/adoption.
- Never make the user responsible for technical decisions they are not equipped to evaluate. Give a clear recommendation and explain the trade-off; ask for approval only where the user's authorization is required.
- Do not overwhelm the user with raw logs or unexplained code. Summarize the result, evidence, remaining uncertainty, and next action.

## Open-source-first development rule (user-approved)
- Do not develop the game in isolation or assume that every system must be invented from scratch. For every substantial task, actively search GitHub and the web for relevant open-source Godot projects, reusable libraries/addons, technical examples, and official documentation.
- Prefer studying mature, relevant repositories and their real source code before designing a new implementation. Compare multiple candidates when useful; inspect architecture, data formats, algorithms, UI/input patterns, tests, performance constraints, maintenance activity, Godot version, and Android suitability.
- Reuse suitable existing code or libraries when this is legally permitted and technically safer/better than writing an equivalent system. Adapt only the smallest relevant parts; do not import an entire game or add a large dependency without a clear reason.
- Before any code reuse, inspect the exact repository LICENSE and the license of the specific files/assets. Record the source URL, commit/tag/version, license, required notices/attribution, files reused, and modifications in RESEARCH_SOURCES.md (and asset records where applicable). If no clear compatible license exists, use it for ideas only; do not copy code/assets.
- External projects are references, not authority over our approved game design. Never import their features just because they exist. Keep GAME_FEATURES.md and user-approved scope in control.
- The user explicitly wants open-source research to materially help development and does not want the assistant to limit itself to writing everything alone. This is a standing project rule, not permission for unapproved gameplay features, architecture changes, paid services, or license violations.
- Batch related work and use CI/headless tests where possible. Do not ask the user for screenshots or manual checks after every tiny change; request a concise phone check only at meaningful visual/runtime milestones or when only the user's device can verify the issue.

## TEST BATCHING AND MILESTONE APK POLICY (user-approved 2026-12-22)
- Do not build an APK for every small change. The owner does not want to install a build after each task.
- Development proceeds in small, dependency-ordered task groups defined in `docs/PHASED_IMPLEMENTATION_PLAN.md`. A failing gate is fixed before the next group starts.
- Every task group must run, in this order: headless parse/import check, the full SceneTree test suite, the data validators, a 120-frame headless scene run, then CI validation and lint. Record exactly what ran.
- APKs are produced only at the milestone gates M1–M4 in the phased plan, or when a change touches export settings, data packaging, or input handling. `android-apk.yml` stays manual-dispatch.
- Performance, frame time, touch feel, battery and visual quality are never reported as verified unless the owner measured them on the physical phone with the build number attached. Headless numbers are always labelled as such.
- Two agents must not edit the same files at the same time. One branch per task group; the reviewing agent (Antigravity) reviews PRs and does not commit to the branch under review unless the owner says otherwise.
- `PROGRESS.md` and `CURRENT_STATE.md` are updated at the end of every task group, not only at the end of a session.
- Decisions that need the owner's approval are asked, not assumed: phase order, milestone gates, new systems, new dependencies, and anything that changes approved scope.
- No paid resources, services, or assets. Open-source and free tooling only.

## Mandatory AI session protocol
`AI_SESSION_PROTOCOL.md` is mandatory for every AI session. Read and follow it before any project work. It defines startup inspection, exact continuation, approved scope, source/license discipline, testing honesty, GitHub updates, and end-of-session handoff. If it conflicts with a casual assumption or an old chat summary, follow the live repository documents and ask the user when a real requirement conflict remains.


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

## APPROVED AI / GODOT DEVELOPMENT HELPERS AND SOURCE POLICY (user-approved 2026-12-11)
- For AI-assisted Godot editor integration, use the evaluated shortlist in RESEARCH_SOURCES.md sections 21–22 as the approved research baseline. First choice for a future supported desktop/cloud MCP host: https://github.com/hybridindie/godot-mcp (stable branch, exact matching addon/server versions). Desktop alternatives: https://github.com/NPGameDev/godot-mcp-toolkit and https://github.com/beckettlab/beckett-godot-mcp (Lite). https://github.com/OREBRON/godot-mcp is a fallback.
- Android experiment https://github.com/GeorgeMee/godot-mcp-android is research-only and MUST NOT be installed or exposed unless its license, authentication, permissions, security, exact Godot compatibility, and supported client connection are independently verified. Current inspected version is not approved.
- Reuse the researched tools, codebases, and sources already documented in RESEARCH_SOURCES.md for applicable work. Do not repeat completed research or casually introduce unrelated alternatives. If a genuinely better/new dependency or source is needed, explain its benefit, license, compatibility, security, maintenance, and project impact to the user and obtain approval before adopting it. This is a source-selection policy, not a ban on consulting official documentation or checking upstream updates for compatibility/security.
- Claude connection is a future option. The user may connect it later but explicitly said NOT NOW. Do not request credentials, attempt connection, change integrations, or design an active Claude workflow until the user explicitly says it is ready. When authorized, evaluate the least-privilege supported connection and update this document first.
- All editor agents/MCP bridges are development-only tools, never game runtime dependencies. Keep GitHub as canonical source of truth, use reviewable changes and approval gates, and never expose unauthenticated editor/file mutation endpoints to a network.
