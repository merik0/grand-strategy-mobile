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
- A review-only candidate crosswalk now exists at `data/review/admin1_unmatched_parent_candidates.csv`.
- It joins all 74 unmatched codes to the pinned Natural Earth 10m Admin-0 Map Units 5.1.1 source (298 map units; 209 sovereignty records), with 43 `SPECIAL_POLICY_REVIEW` and 31 `NO_CLEAR_PARENT` rows.
- Parent candidates are explicit source sovereign names matched to existing map countries; these are NOT approved mappings. No province geometry or game code has been changed.
- Next task: mechanically validate the new CSV (74 unique codes, 458 total features, source evidence on every row, allowed status values), then prepare the remaining game-design policy questions. Do not repeat the source search, 74-row join, or exact ISO3 direct-join test.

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


## 2026-12-18 — Evidence-based Admin-1 parent candidate crosswalk created
- Retrieved the Natural Earth 10m Admin-0 Map Units and Sovereignty GeoJSON layers from the Natural Earth Vector GitHub mirror, pinned at commit `ca96624a56bd078437bca8184e78163e5039ad19`. Verified feature counts: 298 map units and 209 sovereignty features. Natural Earth official page identifies these downloads as version 5.1.1.
- Joined all 74 existing unmatched Admin-1 parent codes to the source map-unit layer by exact `ADM0_A3`. All 74 had a source feature; no name-based guessing was used for this join.
- Created `data/review/admin1_unmatched_parent_candidates.csv` with source sovereign name/code, source TYPE/LEVEL, source ISO_A3, candidate game-country name/ISO3 where the sovereign name exactly matches a current map country (plus explicit canonical aliases United States of America→USA and United Kingdom→GBR), status, decision note, and pinned source evidence.
- Candidate table covers 74 rows / 458 Admin-1 features: 43 `SPECIAL_POLICY_REVIEW` rows have a parent candidate among the current 177 map countries (Netherlands NLD, United Kingdom GBR, Finland FIN, USA, Australia AUS, France FRA, New Zealand NZL, Denmark DNK, China CHN, Kazakhstan KAZ, Cuba CUB); 31 `NO_CLEAR_PARENT` rows have no corresponding parent in the current 177-country game map or are explicitly indeterminate. These are review candidates, not approved game mappings.
- Important: the source layer's `TYPE` includes Country, Dependency, Disputed, Lease, Geo unit, Indeterminate, and Sovereign country. Even when a sovereign parent matches an existing game country, do not attach the geometry until the user/game design decides whether that territory is a separate playable unit, merged, excluded, or specially handled. Independent microstates absent from the 177-country map must not be assigned to a different state.
- Original `data/review/admin1_unmatched_parent_crosswalk_review.csv` remains unchanged; no source geometry, game runtime data, scripts, or dependencies changed. No rows were approved or imported.
- Source provenance: official Natural Earth 10m Admin-0 Details page https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-details/ ; pinned source files in https://github.com/nvkelso/natural-earth-vector/tree/ca96624a56bd078437bca8184e78163e5039ad19/geojson/ .
- Next: validate the new candidate CSV mechanically (74 unique codes, 458 summed features, every candidate has source evidence, only known statuses), then review special cases and prepare a short user decision summary. Do not repeat the source discovery, exact join, or direct ISO3 comparison. Do not import Admin-1 geometry without explicit validation and approval.
