# Phased implementation plan (2026-12-22)

Status: **proposal for owner approval.** Nothing in this document is implemented yet.
Owner decisions requested are listed at the end; do not start a phase before its row is approved.

## 1. What the repository actually contains today

Verified on `feat/province-zoom-depth` (`629062f`) against `main` (`dcd247d`).

| Area | State | Evidence |
| --- | --- | --- |
| World map, 177 countries, 1:110m | working | `data/world_countries.geojson`, `scripts/main.gd` |
| Pan, pinch, zoom buttons, camera bounds | working | `main.gd` `_pan_by`, `_clamp_camera_to_world` |
| Country selection + info panel | working | `country_info_panel.gd`, `test_country_info_layout.gd` |
| Province layer (TUR 81, NLD 15, CHE 26) | prototype, phone test pending | `province_data.gd`, `province_layer.gd`, `test_province_layer.gd` |
| Province selection, ownership, save/load | prototype, phone test pending | `game_state.gd`, `test_game_state.gd` |
| Province zoom depth 8x | implemented, device numbers unmeasured | `test_province_zoom_depth.gd` |
| HUD controls (`KAYDET`, `YÜKLE`, `ÜLKE`, `SAHİP`) | working | `mobile_hud_controls.gd` |
| Diagnostics overlay (FPS, memory, zoom ceiling) | working, debug builds only | `test_performance_overlay.gd` |
| Automated tests | 16 SceneTree tests + 2 data validators | `tests/`, `tools/validate_*.py` |
| CI | validation, APK, advisory lint (manual dispatch) | runs #444 / #23 / #24 |

**Not present at all:** time progression, pause/speed, country AI, diplomacy, economy, industry,
construction, production, research, military units, war state, fronts, logistics, intelligence,
events, decisions, scenarios, country selection screen, victory conditions, localization, and a
save format that stores anything beyond province ownership.

## 2. GAME_FEATURES.md coverage

| # | Approved system | Status | Phase |
| --- | --- | --- | --- |
| 1 | World map, provinces, sea zones, ports, terrain, map modes | map + province prototype only | E (data), C (modes) |
| 2 | Politics, government, stability, war support, focus trees | missing | C |
| 3 | Diplomacy, alliances, guarantees, peace | missing | C |
| 4 | Economy, factories, construction, resources, trade | missing | B |
| 5 | Production lines, equipment stockpiles | missing | B |
| 6 | Research and doctrines | missing | B |
| 7 | Military organization, commanders, units | missing | C |
| 8 | War, fronts, province control, peace conference | missing | B (control), C (fronts) |
| 9 | Logistics, supply hubs, fuel | missing | C |
| 10 | Intelligence estimates | missing | C |
| 11 | Events, decisions, crises | missing | C |
| 12 | Leaders, ministers, advisors, portraits | missing | C |
| 13 | Start dates, scenarios, country selection, victory | missing | B |
| 14 | Pause, speed, save/load, difficulty, AI, TR/EN | missing | A (core), D (TR/EN) |

## 3. Dependency order (why this sequence, not another)

```
        ┌──────────────────────────────────────────────┐
        │ A. Simulation core: clock, state, save schema │
        └───────────────┬──────────────────────────────┘
                        │ every later system reads and writes this
        ┌───────────────▼──────────────┐
        │ B. Playable slice: economy →  │  needs A + province data where
        │ research → production → AI →  │  ownership is simulated
        │ war control → save → victory  │
        └───────────────┬──────────────┘
        ┌───────────────▼──────────────┐
        │ C. Depth: politics, diplomacy,│  each system plugs into A's tick
        │ military, fronts, logistics,  │  and B's war state
        │ events, intelligence          │
        └───────────────┬──────────────┘
        ┌───────────────▼──────────────┐
        │ D. Content and polish: TR/EN, │
        │ scenarios, balance, release   │
        └──────────────────────────────┘

E. Data scale (province geometry for the full roster) is a side branch of B:
   war and ownership need provinces everywhere, but the 3-country prototype must
   pass the phone test first.
```

Rules that follow from this order:

- Nothing in B is testable without A. A is small but must land first.
- B's war system needs province ownership for **every** country that can be conquered, so E must
  finish before war is more than a prototype over three countries.
- C's systems are independent of each other; each is a separate task group and can be reordered
  after B without breaking anything.
- Localization (D) is cheap now and expensive later: every new UI string must come from one string
  table starting in A, or the English pass becomes a rewrite of every panel.

## 4. Phases, task groups and gates

Effort is expressed in task groups (TG). One TG is a self-contained change set with its own tests,
its own commit and its own PR review. Rough wall-clock is for this agent working alone with
automated tests; it excludes owner phone tests.

### Phase A — simulation core (3 TG, ~2 sessions)

| TG | Work | Automated gate | Files (owner of these files) |
| --- | --- | --- | --- |
| A1 | `simulation_clock.gd`: game date, pause, 1–5 speed, day/hour tick, deterministic advance, no drift, no catch-up burst after pause | new `test_simulation_clock.gd`: tick counts per speed, pause stops, date arithmetic across months/leap years, determinism across two identical runs | new file only |
| A2 | `country_state.gd` + `data/countries_state.json` schema: per-country fields (tag, name, capital province, government, stability, war support, political power, factories, resources, manpower, research, army) with a versioned schema and a validator | new `test_country_state.gd` + `tools/validate_country_state.py`: every roster country present, ranges enforced, unknown fields rejected | new files only |
| A3 | Save schema v2 with migration from v1 (province ownership only), autosave hook on a configurable interval, string table for UI text (`scripts/localization.gd` + `data/strings_tr.json`, `strings_en.json` stub) | extend `test_game_state.gd`: v1 save loads as v2, corrupted/foreign saves rejected, autosave triggers at the configured day | `game_state.gd`, new files |

**APK gate M1** at the end of A: one APK with the clock running and the date visible, because a
broken tick loop is invisible in headless tests. Nothing else ships at M1.

### Phase B — playable strategic slice (6 TG, ~4–6 sessions)

| TG | Work | Automated gate |
| --- | --- | --- |
| B1 | Country selection screen and start-date stub, pause/speed bar wired to A1 | `test_country_selection.gd`, layout test at 4 viewports |
| B2 | Economy: factories, infrastructure, resources, budget, monthly tick | `test_economy.gd`: income/expense arithmetic, deficit behaviour, no negative stockpiles |
| B3 | Research: technology data file, slots, progress, unlocks | `test_research.gd`, `tools/validate_technology_data.py` |
| B4 | Production: lines, allocation, equipment stockpiles, shortages | `test_production.gd`: throughput, efficiency ramp, shortage reporting |
| B5 | Country AI: deterministic build/research/produce decisions, war declaration rules | `test_country_ai.gd`: same seed → same decisions, never exceeds budget, no war on self/allies |
| B6 | War state and province control: declare war, occupation flips owner, peace restores or transfers | `test_war_state.gd`: ownership changes only through the war API, save/load keeps war state |

**APK gate M2** at the end of B: the first genuinely playable build. Phone test with the documented
measurement plan (`data/review/ANDROID_MAP_PERFORMANCE_PROFILE_PLAN.md`) and a short play script.

### Phase C — strategy depth (7 TG, ~6–8 sessions)

Politics and decisions → diplomacy → military units and commanders → fronts and combat → logistics
and supply → events and intelligence → leaders/advisors/portraits. Each TG is independent; the order
inside C can change after B without breaking earlier work. Two APK gates: **M3a** after diplomacy,
**M3b** after fronts.

### Phase D — content, localization, release (4 TG, ~3–4 sessions)

Turkish/English pass over the string table, historical scenario data, balance and difficulty, Android
release export preparation. **APK gate M4** (release candidate) and then the comprehensive test phase.

### Phase E — data scale (2 TG, ~2–3 sessions, blocked)

| TG | Work | Gate |
| --- | --- | --- |
| E1 | Province geometry for the remaining roster countries, same pipeline and validator, batched so each batch stays reviewable | validator passes for every batch; per-country load+bake stays under 150 ms; APK size and memory recorded |
| E2 | Microstate markers for the 28 countries with no 1:110m polygon (`docs/MICROSTATE_MARKER_SOLUTION.md`) | marker hit-testing test; owner approval already pending |

E1 is blocked on the province prototype passing the owner's phone test. It is also the largest
single data task, so it should start as soon as that gate passes, in parallel with A/B code work.

## 5. Test policy for every task group

1. `godot --headless --editor --quit` on a clean copy: no parse errors.
2. The full SceneTree suite (`tools/run_godot_test.sh` per test): all tests pass, old and new.
3. Data validators (`tools/validate_world_data.py`, `tools/validate_provinces.py`, and new ones).
4. The scene runs headless for 120 frames with no script error.
5. CI validation and lint on the branch.
6. Nothing merges while a step above fails. A failing gate is fixed before the next TG starts.

Android build is **not** run per task group. `android-apk.yml` stays manual-dispatch and is used
only at M1–M4, plus once per phase if a change touches export settings, data packaging, or input.

## 6. Honesty rules for tests

- Headless numbers are labelled "headless on the development machine". They are not phone numbers.
- FPS, touch feel, battery and thermal behaviour are only ever reported as measured after the owner
  reports them from the phone, with the build number attached.
- "Implemented" and "verified on device" are separate columns in PROGRESS.md, always.

## 7. Two-agent collaboration (Antigravity + OpenHands)

- **Default split:** Antigravity reviews, OpenHands implements. A reviewer that also commits
  invalidates the independence of the review.
- One branch per task group. Never both agents on the same branch, and never both agents on the
  same file in the same window.
- File ownership per task group is written in the PR body (the "Files" column above is the starting
  map). If Antigravity needs to change a file OpenHands owns, it opens a separate branch and PR.
- Review handoff: each PR is opened as a draft with a review checklist (tests run, evidence,
  known gaps, files touched) and the owner asks Antigravity to review that PR. Findings come back as
  PR comments; OpenHands fixes them in the same branch, then the owner decides on merge.
- Nothing merges without the owner's explicit approval, and `main` is never a working branch.

## 8. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Province data for 177 countries is large and slow to bake | batch by continent, measure each batch, keep the 150 ms per-country budget, cull by viewport |
| Save format churn breaks old saves | schema version + migration function from the first gameplay save, tested with a v1 fixture |
| UI text added in Turkish only becomes a rewrite | string table from A3 onward |
| AI turns make the frame budget unpredictable | AI runs on a day tick with a per-frame work budget, measured headless |
| Two agents overwriting each other | branch + file ownership rule above |
| Phone-only defects found late | APK gates at M1–M4 with a fixed measurement plan |

## 9. Decisions requested from the owner

1. **Approve the phase order** A → B → C → D, with E1 starting as soon as the province phone test
   passes (in parallel with code work). Alternative: run E1 before A/B, which delays any playable
   gameplay by several sessions.
2. **Approve the APK gates**: M1 end of A, M2 end of B, M3a/M3b inside C, M4 release candidate.
   No APK for anything else except export/packaging changes.
3. **Approve Antigravity as review-only.** If it should also write code, say so and I will split file
   ownership explicitly before the next task group.
4. **Localization timing**: start the Turkish/English string table in A3 (recommended, cheap) or add
   English at the end (cheaper now, expensive later).
5. **E2 microstate markers**: still awaiting approval from the earlier proposal; confirm whether they
   are part of the world map milestone or can wait.
