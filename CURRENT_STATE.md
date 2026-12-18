# CURRENT STATE — Grand Strategy Mobile

Last updated: 2026-12-18. Read this file first at the start of each session.

## Project identity and working rules
- Active project: `merik0/grand-strategy-mobile` (Godot 4.x, Android; user's device Samsung Galaxy S9+, Android 10).
- Preserve the existing repository and working game. Do not rewrite from scratch, replace working systems, or create duplicate implementations.
- User is not a programmer and works from a phone: explain technical matters in plain Turkish and perform repository work directly where possible.
- Do not add tools, plugins, libraries, dependencies, delete files, change game systems, or alter gameplay without explaining the proposal and receiving explicit approval.
- No paid sources/services. Check source licenses and Godot/Android compatibility before proposing integration.
- Research and validation first. Do not import unverified geometry or promote uncertain data mappings.
- Keep Actions workflows manual-only unless user explicitly approves changing triggers. Do not claim a workflow or device test passed unless evidence exists.
- Update this file at session end. Keep history in PROGRESS.md and SESSION_SUMMARY.md; do not repeat completed research.

## Verified current state
- Latest user-confirmed Android debug APK: workflow run #15, ID `50299674482`, commit `0720097fd916f37833e4826e632ef8f1e59f2040`.
- User installed and opened APK #15 and explicitly confirmed the app opens and everything works. Blank-map packaging issue is resolved on the user's phone. Do not ask for this test again unless a later change affects packaging/map rendering.
- APK #15's CI check confirmed `world_countries.geojson` is inside the APK and has GeoJSON FeatureCollection structure. This was a debug APK, not a release build.
- Current map source `data/world_countries.geojson`: 177 features and 177 unique `properties.iso3` values.
- Existing review table: `data/review/admin1_unmatched_parent_crosswalk_review.csv`; 74 unique unmatched Admin-1 parent codes, 458 total features. All 74 rows are still `REVIEW_REQUIRED`.
- Direct comparison of the 74 unmatched codes against current map ISO3 produced 0 matches. `sov_a3` and `gu_a3` also do not directly match current ISO3 because Natural Earth uses alternate identifiers such as GB1, FR1, NL1, US1.
- Natural Earth official Admin-0 Details 5.1.1 explains the hierarchy: sovereign state → country → map unit → map sub-unit. The official listing provides explicit parent names, but a parent relationship does not decide the game's policy on whether a territory is separately playable or merged.
- No province geometry has been imported; no gameplay code or dependencies were changed during this data review.

## Exact point where work stopped
- Research has identified the correct official Natural Earth Admin-0 hierarchy source and saved its links in `RESEARCH_SOURCES.md`.
- The next task is **not** to repeat source discovery, recalculate the 74-row table integrity, or repeat the exact ISO3 direct-join test.
- Next task: build a separate, review-only candidate crosswalk for the 74 rows using the official Natural Earth Admin-0 Details feature listing (version 5.1.1). For each row, record the explicit Sovereign State / Country / Map Unit relationship where the official listing supports it, and compare the candidate sovereign country against the existing 177 map entries.
- Classify each candidate as one of: `EXACT_PARENT_CANDIDATE`, `SPECIAL_POLICY_REVIEW`, or `NO_CLEAR_PARENT`. Include source evidence and rationale. Never convert these candidates into game mappings automatically.
- Special handling required for dependencies, overseas territories, base areas, disputed/special units, microstates absent from the current 177-country map, and rows whose source parent relationship is not explicit.
- After preparing the review-only candidate table, summarize which cases can be decided from source evidence and which require the user's game-design policy decision. Do not import Admin-1 geometry until validation and user approval are complete.

## Other remaining work (separate from current task)
1. Continue the Admin-1 parent crosswalk review described above.
2. Later, validate Admin-1 geometry topology, repeated points, feature validity, and parent attachment only after parent identities are approved.
3. Later, resume the approved roadmap's next gameplay/UI task; consult ROADMAP.md and PROGRESS.md to avoid duplicate work.
4. Android performance profiling (FPS/RAM on device) remains unverified and is separate from the current data task.
5. Keep Android export/test workflows manual-only. Do not re-open the resolved blank-map packaging issue without new evidence.

## Key continuity documents
- `AI_SESSION_PROTOCOL.md`
- `MASTER_PROJECT_RULES.md`
- `CONTINUE_HERE.md`
- `ROADMAP.md`
- `PROGRESS.md`
- `RESEARCH_SOURCES.md`
- `ASSET_SOURCES.md`
