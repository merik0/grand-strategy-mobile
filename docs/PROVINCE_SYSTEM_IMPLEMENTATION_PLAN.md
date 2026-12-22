# Province System — Implementation Plan (Phase 2)

Status: **approved and implemented for a three-country prototype on 2026-12-22 (P1–P7 done, P8 awaiting the phone test, P9 blocked until that test passes).**
Date: 2026-12-22.

## Implementation status

| Step | State | Evidence |
| --- | --- | --- |
| P1 import tool | done | `tools/import_provinces.py`, deterministic output verified by `--check-determinism` |
| P2 validation | done | `tools/validate_provinces.py` 3,589 checks pass; `tests/test_province_data.gd`, `tests/test_province_layer.gd` |
| P3 data loading | done | `scripts/province_data.gd`, on-demand per-country loading (1.1 ms index, 21.6 ms Turkey load+bake) |
| P4 rendering | done | `scripts/province_layer.gd`, baked meshes, zoom gate 2.0, culling, batched borders |
| P5 selection + panel | done | `_select_at` marker/province/country order, `İL BİLGİSİ` panel mode, `ÜLKE` back button |
| P6 ownership state | done | `scripts/game_state.gd`, validated owner/province IDs, debug owner cycle |
| P7 save/load | done | `user://saves/slot1.json`, atomic rename, schema version, unknown-ID reporting |
| P8 Android validation | pending | APK build dispatched; FPS/memory must be measured on the phone |
| P9 scale to 177 countries | blocked | waiting for the user's phone test of the prototype |

Measured on the development machine (Godot 4.4.1 headless), after the 0.01 deg re-import: index load 1.1 ms, Turkey load+bake 31.9 ms, Netherlands 5.3 ms, Switzerland 7.8 ms, static memory +2.0 MB for 122 provinces, province draw 1.60 / 1.40 / 1.39 / 1.02 ms per frame at 1x / 2x / 4x / 8x. Targets are 150 ms load, 100 ms first draw, 8 MB per country.

### Zoom depth (approved 2026-12-22)

- Province view may zoom to **8.0x**. The country map keeps the existing **4.0x** ceiling and the 0.65 minimum, so nothing about the world map changes.
- `_zoom_ceiling(requested)` in `main.gd` returns 8.0 only at or above `PROVINCE_ZOOM_THRESHOLD` and only when province data is loaded; otherwise 4.0.
- Panning is clamped to the world once the world is larger than the viewport, so the camera cannot be lost at deep zoom. Where the world still fits, panning stays free, exactly as in the phone-tested builds.
- Because the deepest zoom doubled, the province tolerance was halved to 0.01 deg: the worst border now deviates 0.58 px from the unsimplified source at 8x (was 1.77 px). Shared borders remain edge-matched through `coverage_simplify`.
Scope guard: this plan implements only what `GAME_FEATURES.md` already lists (countries, provinces and ownership; province selection; province-level ownership change). It adds no new gameplay feature, no paid asset, and no third-party runtime dependency.

## 1. Goal of this phase

Make provinces the first playable map layer:

- every country in the roster can own one or more provinces;
- a province can be selected on the map and shows its own information panel;
- a province's owner can differ from the map's parent country (ownership is game state, not geometry);
- the country layer keeps working exactly as today at far zoom.

Nothing about the current country renderer, selection, HUD, or the tested APK #20 baseline is removed.

## 2. What exists today (inspected, not assumed)

| Area | Current state | File |
| --- | --- | --- |
| Map data | 177 Natural Earth 1:110m Admin-0 countries, 288 polygons, 289 rings, 5,152 coordinate positions | `data/world_countries.geojson` |
| Renderer | Per-frame `draw_colored_polygon` + batched outline segments, geometry cache rebuilt on zoom change | `scripts/main.gd` |
| Selection | Bounding-box reject, then point-in-polygon over cached rings, plus interior-ring (hole) handling; spatial grid for candidates | `scripts/main.gd` |
| UI | Country info panel, HUD controls, theme, responsive layout | `scripts/country_info_panel.gd`, `scripts/mobile_hud_controls.gd`, `scripts/ui_theme.gd`, `scripts/ui_layout.gd` |
| Identity schema | `cty:<ISO3>` and `prv:cty:<ISO3>:<0001>` defined, crosswalk rules defined | `COUNTRY_PROVINCE_SCHEMA.md` |
| Game state | None. No clock, no owner data, no save/load. | — |
| Tests | 11 SceneTree tests, all passing headless on Godot 4.4.1 | `tests/` |

Consequence: provinces need three genuinely new pieces — province data, a province render/selection layer, and a state/save container. They can all be added beside the country code without rewriting it.

## 3. Data pipeline (measured on the real dataset, 2026-12-22)

Source: Natural Earth 1:10m Admin-1 States/Provinces (v5.1.x, per project records), pinned commit `ca96624a56bd078437bca8184e78163e5039ad19` (public domain). Already recorded in `RESEARCH_SOURCES.md` and `ASSET_SOURCES.md`.

### 3.1 Measured facts

- Whole Admin-1 file: 4,596 features, 8,535 polygons, 1,295,319 coordinate positions.
- Restricted to the 177-country runtime roster: **4,138 province features, 1,280,400 coordinate positions**; 74 parent codes in the source do not match the roster and stay out of scope.
- OGC validity: **1 invalid geometry** in the roster subset — Brazil / Goiás, ring self-intersection at `-47.302482, -16.040054`. This is the same defect already recorded in `data/review/`.
- `shapely.coverage_is_valid` (shapely 2.2.0 / GEOS 3.13) on the 4,138 roster provinces: **True** — the roster subset is edge-matched and non-overlapping, which is the precondition for topology-preserving simplification.
- Also closed the open 2026-12-19 blocker: the pinned 1:50m Admin-0 205-country subset (177 runtime + 28 review candidates) is **205/205 selected, 0 invalid geometries, `coverage_is_valid` True**.

### 3.2 Simplification: independent vs topology-preserving

Measured on 122 provinces (Turkey, Netherlands, Switzerland):

| Method | Tolerance | Points | Overlap between neighbours |
| --- | --- | --- | --- |
| per-polygon `simplify(preserve_topology=True)` | 0.02° | 3,946 | **0.194 deg²** |
| `coverage_simplify` (shared edges simplified once) | 0.02° | 6,879 | 0.000 deg² |
| `coverage_simplify` | 0.05° | 3,391 | 0.000 deg² |

Whole roster, `coverage_simplify` (about 3 s of processing):

| Tolerance | Points | Share of raw | Overlap |
| --- | --- | --- | --- |
| 0.02° | 410,776 | 32.1% | 0 |
| 0.05° | 190,872 | 14.9% | 0 |
| 0.10° | 107,341 | 8.4% | 0 |

Decision: **simplify with a topology-preserving tool only.** Per-polygon simplification is rejected because it opens gaps and overlaps along shared borders, which would show as double-coloured slivers and break province picking at borders.

### 3.3 Country outline vs province outline mismatch

The runtime country layer is 1:110m; provinces are 1:10m. Their coastlines do not agree:

| Country | Area outside the country outline | Area of country not covered by provinces |
| --- | --- | --- |
| TUR | 5.46% | 5.8% |
| NLD | 7.18% | 13.9% |
| CHE | 7.64% | 17.6% |
| BEL | 9.23% | 7.5% |

Consequence: drawing 1:10m provinces on top of the 1:110m country fill would show provinces spilling into the sea and country fill showing where no province exists. The plan therefore **derives the visible country area from the province union at province zoom** (see §5.3) instead of stacking two disagreeing outlines.

### 3.4 Import gates (all must pass before any runtime integration)

1. Download only the pinned Natural Earth file; record URL, date, checksum in `ASSET_SOURCES.md`.
2. Restrict to roster parent codes; report every unmatched parent code instead of guessing.
3. Repair the single known invalid geometry (Goiás) — either by `make_valid` with a before/after area check or by a documented review decision; never silently drop it.
4. Simplify with `coverage_simplify`; assert zero overlap and zero self-intersection afterwards.
5. Run the existing `tools/validate_world_data.py` ring checks (closed rings, coordinate bounds, no self-intersection, no non-polar antimeridian jump) on the province file.
6. Build the ID crosswalk `prv:cty:<ISO3>:<NNNN>` deterministically (sorted by source `adm1_code`), store `adm1_code` and `iso_3166_2` as provenance aliases.
7. Emit a data report: features, points, file size, and the count of provinces per country.
8. Only then wire the file into the game.

### 3.5 Size budget

At 0.05° the full world is 190,872 points (about 2.5 MB of JSON). That is too large to load and triangulate eagerly on an entry-level Android phone, so:

- Province geometry ships **per country** (`data/provinces/<ISO3>.geojson`) and loads on demand.
- Only countries near the current view are loaded; the rest stay on disk.
- A prototype milestone (see §8) ships 3 countries and must stay under 15,000 points total.

## 4. Data model

Follows `COUNTRY_PROVINCE_SCHEMA.md` exactly; nothing new is invented.

```
data/
  world_countries.geojson          (unchanged, far-zoom country layer)
  provinces/
    TUR.geojson                    (province geometry, one file per country)
    NLD.geojson
    ...
  provinces_index.json             (province records: id, country_id, names, source ids, geometry file)
```

- `province.id` = `prv:cty:TUR:0001`, immutable, assigned once.
- `province.country_id` = `cty:TUR`, always present.
- Ownership is **not** stored in the geometry file. It lives in game state (§6), because ownership changes at runtime while geometry does not.

## 5. Runtime architecture

### 5.1 New pieces, all additive

| Piece | Responsibility |
| --- | --- |
| `scripts/province_data.gd` | Loads `provinces_index.json` and per-country geometry; validates IDs and parent links; exposes province records and rings. |
| `scripts/province_layer.gd` | Draws province fills and borders for the visible area above a zoom threshold; owns baked meshes and the province spatial grid. |
| `scripts/province_selection.gd` (or a function set in `main.gd`) | Picks the province under a tap, falling back to the country layer below the zoom threshold. |
| `scripts/game_state.gd` | Holds the game date/tick, province owners, and country-level placeholders; single source of truth for save/load. |
| `scripts/province_info_panel.gd` | Reuses the existing panel layout rules and theme; shows province name, parent country, owner, and future stats. |

`main.gd` keeps its current responsibilities and gains only: a province layer instance, a zoom-threshold check, and the selection order (marker → province → country).

### 5.2 Rendering

- Province fill and border geometry is triangulated **once** when a country's provinces are loaded, stored in an `ArrayMesh`/`PackedVector2Array` cache, and redrawn from the cache. No per-frame triangulation (the current country layer triangulates per frame; provinces must not repeat that).
- Province borders are drawn from a pre-built segment array, reusing the batching approach already tested in `test_map_outline_batching.gd`.
- Provinces are drawn only when `zoom_level >= PROVINCE_ZOOM_THRESHOLD` (proposed 2.0, i.e. about twice the current default zoom) **and** when their bounding box intersects the visible rectangle.
- Fill colour comes from the owner's colour; borders use the existing theme outline colour at a thinner width than country borders.

### 5.3 Country layer at province zoom

To avoid the mismatch measured in §3.3:

- Above the province threshold, countries that have province data are drawn from the province union (the province layer already covers that area), and the 1:110m country fill is skipped for them.
- Countries without province data keep the 1:110m fill, so the map never shows holes.
- Below the threshold nothing changes: today's country rendering stays byte-identical in behaviour.

This keeps one visible outline per country instead of two disagreeing ones. It is the only place where the plan touches existing rendering, and it is gated by zoom.

### 5.4 Selection

- Tap resolution order: country markers (Phase 3) → province → country.
- Province picking reuses the existing spatial grid + bounding-box reject + point-in-polygon code, with hole support.
- The info panel switches to province mode when a province is selected and shows a "back to country" action.
- Below the province threshold, taps select countries exactly as today.

### 5.5 Performance targets (to be measured on device)

| Metric | Target |
| --- | --- |
| Load of one country's provinces (≤ 81 provinces) | < 150 ms |
| First draw after entering province zoom | < 100 ms |
| Pan at province zoom, mid-range phone | no worse than the current country-layer pan |
| Added memory for one loaded country | < 8 MB |

If the targets are missed, the fallback is to reduce the province point budget (0.1° tolerance) before changing architecture.

## 6. Game state and save/load compatibility

- `game_state.gd` is introduced **with** the province layer, not later, so ownership never lives in rendering code.
- Minimal state for this milestone:
  ```
  schema_version: 1
  game_date: { year, month, day }
  province_owners: { "prv:cty:TUR:0001": "cty:TUR", ... }
  ```
- Save path `user://saves/slot1.json`, written atomically (write temp file, then rename) to avoid corrupting the only slot on a phone that loses power.
- Loading validates `schema_version`, unknown province IDs, and unknown owner IDs; unknown entries are reported, never silently dropped.
- Every future system adds its own top-level key; the loader ignores unknown keys so old saves keep loading.

## 7. AI and future systems: read-only contract

Country AI will need "who owns this province" and "which provinces are adjacent". This milestone therefore exposes:

- `game_state.get_province_owner(province_id)`,
- `game_state.set_province_owner(province_id, country_id)` with validation,
- `province_data.get_provinces_of_country(country_id)`,
- `province_data.get_neighbours(province_id)` built from shared border segments during import.

No AI behaviour is implemented here; the API exists so AI work does not have to rewrite the data layer.

## 8. Smallest playable prototype (first implementation step)

Deliberately small, so it can be validated on the phone before scaling:

- 3 countries with very different shapes: **TUR** (81 provinces, compact), **NLD** (15, small and dense), **CHE** (26, landlocked, canton borders).
- Total: 122 provinces, 6,879 points at 0.02° tolerance (measured), well inside the budget.
- Features: province layer above the zoom threshold, province tap selection, province panel, owner display, and one hard-coded ownership change (a debug action) to prove that ownership is state, not geometry.
- Explicitly **not** in the prototype: all 177 countries, AI, economy, province-level combat, borders editing.

Acceptance criteria for the prototype:

1. Map still runs with zero errors in a headless 90-frame run.
2. All existing tests still pass; new tests for province data, picking, ownership, and save round-trip pass.
3. Province borders show no gaps or overlaps at 0.02° simplification.
4. Selecting a province on the phone shows the right name and owner.
5. A save/load round-trip restores the same owner map.
6. APK still builds and installs; frame time at province zoom does not collapse (user-visible check).

## 9. Milestones and effort

Effort is expressed in focused agent sessions (one session ≈ 1–2 hours of work including tests and documentation). Estimates assume the pipeline above and no unexpected data defect.

| # | Milestone | Deliverable | Effort |
| --- | --- | --- | --- |
| P1 | Import tooling | `tools/import_provinces.py`: roster filter, Goiás repair, coverage simplification, ID crosswalk, per-country output, data report | 1–2 sessions |
| P2 | Data validation | Province validator + tests; report for 3 prototype countries | 1 session |
| P3 | Province data loading | `province_data.gd`, index + per-country loader, ID/parent validation, tests | 1 session |
| P4 | Province rendering | `province_layer.gd`, baked meshes, zoom threshold, visible-area culling, border batching | 2 sessions |
| P5 | Province selection + panel | Picking, panel mode, back action, tests | 1–2 sessions |
| P6 | Ownership state | `game_state.gd`, owner map, debug ownership change, tests | 1 session |
| P7 | Save/load | Atomic save, schema validation, round-trip tests | 1–2 sessions |
| P8 | Phone validation | APK build, user-visible checks at province zoom | 0.5 session + user check |
| P9 | Scale-up to all countries | Import all 177 countries at 0.05°, on-demand loading, memory checks | 2–3 sessions |

Roughly 9–14 sessions to a fully scaled province layer, with a playable prototype after about 6.

## 10. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Data defect beyond Goiás appears after simplification | Validation gate fails the import; nothing reaches the game. |
| Android frame time collapses at province zoom | Mesh baking, visible-area culling, zoom threshold, 0.1° fallback. |
| Two disagreeing coastlines (country vs province) | Province union replaces the country fill above the threshold (§5.3). |
| 190k points too large for low-memory phones | Per-country files, on-demand loading, point budget per country. |
| Ownership stored in geometry by accident | Geometry files are read-only data; ownership only in `game_state.gd`. |
| Save corruption on phone power loss | Atomic write + schema validation + unknown-ID reporting. |
| Political sensitivity of disputed provinces | Keep source caveats, do not invent owners for disputed areas, keep review status in the data report. |

## 11. Open questions for the user

1. Approve the 3-country prototype (TUR, NLD, CHE) as the first province slice, or prefer different countries?
2. Approve replacing the 1:110m country fill with the province union above the province zoom threshold (§5.3)? This is the only visible change to the current map behaviour.
3. Approve `coverage_simplify` (shapely, BSD-3, offline import-time only) as the simplification tool? It is not shipped with the game.
4. Province display language for the prototype: English source names only, or Turkish where Natural Earth provides `name_tr`?

No implementation starts until these are answered.
