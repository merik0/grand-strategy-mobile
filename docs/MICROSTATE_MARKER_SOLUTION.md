# Microstates on the Map — Marker-Based Solution (Phase 3)

Status: **research and design proposal; nothing implemented, no asset integrated.**
Date: 2026-12-22.
Scope guard: this solves a rendering/selection problem for countries that already belong to the approved roster. It adds no gameplay feature.

## 1. The problem, measured

The runtime country layer is Natural Earth 1:110m. Sixteen roster countries have no polygon in that file and therefore cannot be seen, tapped, or owned:

`BHR, BRB, COM, FSM, KIR, MDV, MHL, MLT, MUS, NRU, PLW, SGP, STP, TON, TUV, WSM`

Their real areas explain why polygons alone cannot solve this. Using the 1:50m candidate polygons already in `data/review/` (area converted at the country's latitude):

| Country | Polygon area | Country | Polygon area |
| --- | --- | --- | --- |
| TUV | 10 km² | NRU | 28 km² |
| MDV | 67 km² | MLT | 275 km² |
| MHL | 238 km² | PLW | 341 km² |
| BRB | 390 km² | TON | 431 km² |
| SGP | 486 km² | FSM | 526 km² |
| BHR | 543 km² | KIR | 941 km² |
| STP | 988 km² | COM | 1,590 km² |
| MUS | 1,883 km² | WSM | 2,709 km² |

The map scale is `min(width/360, height/180) × 0.92 × zoom`. On a 1080p landscape phone that is about 5.5 px per degree at zoom 1.0 and about 22 px per degree at the maximum zoom of 4.0. Tuvalu is roughly 0.1° wide, so its polygon is about **2 px wide at maximum zoom** — far below the ~48 dp touch target a finger needs.

Conclusion: a marker is not a cosmetic improvement; for these countries it is the only way to show and select them.

## 2. Data source (verified)

- File: `geojson/ne_50m_admin_0_tiny_countries.geojson` from `nvkelso/natural-earth-vector`, pinned commit `ca96624a56bd078437bca8184e78163e5039ad19`.
- Content: 76 features, 86 distinct country codes, `Point` geometry, plus `LABEL_X`/`LABEL_Y`, `MIN_ZOOM`, `MIN_LABEL`, `MAX_LABEL`, `TINY`, `POP_EST`.
- License: Natural Earth public domain (same terms already recorded in `ASSET_SOURCES.md`).
- Coverage check performed today: **all 16 missing roster countries are present** in this file; no gaps.
- The file is point-only, so it adds no geometry that could conflict with the existing map.

## 3. Which coordinate to use as the marker anchor (measured)

Two candidate coordinates exist per feature: the geometry point and `LABEL_X`/`LABEL_Y`.

Point-in-polygon test against each country's own 1:50m candidate polygon:

| Test | Result |
| --- | --- |
| Geometry point inside own polygon | **16 / 16 inside** |
| Label point inside own polygon | 15 / 16 (São Tomé and Príncipe's label point falls outside) |

So the **geometry point** is the correct anchor. This also explains the earlier note in `data/review/` about label points falling outside polygons (VAT, STP, VCT): the label coordinates are typographic placement hints, not geographic anchors.

Additional checks on the 16 anchors:

- No anchor falls inside another roster country's polygon, so a plain polygon hit-test cannot silently select the wrong country at the anchor itself.
- Neighbour proximity is tight in three cases: **SGP 0.13° from Malaysia**, **BHR 0.26° from Saudi Arabia**, **MLT 0.95° from Italy**. A finger-sized marker will overlap the neighbour's polygon, so marker hit-testing must run **before** polygon hit-testing.

## 4. Proposed design

### 4.1 Marker data file

`data/country_markers.json`, generated from the pinned source and validated like the map data:

```json
{
  "source": "Natural Earth 1:50m Admin-0 tiny countries",
  "license": "Public domain; Natural Earth terms of use",
  "markers": [
    {
      "iso3": "TUV",
      "country_id": "cty:TUV",
      "lon": 179.203974,
      "lat": -8.499724,
      "label_rank": 5,
      "tiny": 5,
      "population_est": 11646
    }
  ]
}
```

Rules: one marker per roster country that has no polygon; `country_id` follows `COUNTRY_PROVINCE_SCHEMA.md`; the file is data only, so it can be regenerated and diffed.

### 4.2 Rendering

- Markers are drawn in **screen space** at a constant size (proposed 10–12 dp radius), never scaled with zoom, so they stay tappable at every zoom level.
- Visibility: always visible above a small zoom (proposed `zoom_level >= 0.9`) so the world view is not littered at the default zoom; below that they are hidden and the country is simply not selectable, which matches how a paper map treats them.
- Shape: a small filled circle with a thin outline in the owner's colour, plus the existing selection highlight ring when selected. A distinct shape (circle vs. country fill) tells the player "this is a small country, not a dot artifact".
- Deconfliction: markers closer than 24 dp to each other are offset with a short leader line, ordered by `label_rank`; no two markers may overlap their own tap areas. This matters for the Caribbean cluster (BRB, GRD, LCA, VCT, DMA, KNA) and the Pacific cluster (TUV, KIR, MHL, FSM, PLW, NRU).
- Markers respect the existing HUD interaction region, so taps near the panel are ignored exactly as today.

### 4.3 Selection

- Tap resolution order becomes: **marker → province → country**.
- Marker tap radius is at least 24 dp (48 dp diameter), independent of zoom.
- Selecting a marker selects the country (`cty:TUV`) and opens the existing country panel, so no new panel type is needed.
- Below the marker zoom threshold, taps fall through to the country layer as today.

### 4.4 Interaction with the province phase

- A country with a marker has no 1:110m polygon; if province data exists for it later, provinces are drawn normally and the marker stays as the tap target for the whole country.
- Marker rendering is a separate layer, so it cannot disturb the province layer or the country layer.

## 5. Validation gates before integration

1. Generate `data/country_markers.json` from the pinned file only; record URL, date, checksum in `ASSET_SOURCES.md`.
2. Assert exactly 16 markers, one per missing roster country, no duplicates, no marker for a country that already has a polygon.
3. Assert every marker coordinate is inside the country's own review polygon (already true for 16/16; keep it as a permanent check).
4. Assert every marker coordinate is inside the map's longitude/latitude bounds and not inside another roster country's polygon (documented exception list if a future source change breaks it).
5. New test: marker hit-test priority — a tap inside a marker's radius must select the microstate, not the neighbouring country (SGP/MYS, BHR/SAU, MLT/ITA are the named regression cases).
6. New test: marker visibility threshold, marker tap radius independent of zoom, and no marker drawn outside the HUD interaction region.

## 6. Effort

| # | Task | Effort |
| --- | --- | --- |
| M1 | Marker data generator + validation + data file | 1 session |
| M2 | `country_marker_layer.gd`: screen-space drawing, zoom gate, deconfliction | 1–2 sessions |
| M3 | Selection priority integration in `main.gd` + panel wiring | 1 session |
| M4 | Tests (data, priority, threshold) + phone check | 1 session + user check |

Total: about 4–5 sessions. This is independent of the province phase and can be done before or after it; doing it first is cheaper because it touches only `main.gd`.

## 7. Risks

| Risk | Mitigation |
| --- | --- |
| Markers hide neighbouring small countries | Deconfliction with leader lines, minimum 24 dp separation, `label_rank` ordering. |
| Tap near a border selects the wrong country | Marker hit-test runs first; regression tests for SGP/BHR/MLT. |
| Marker coordinates are political statements | Use Natural Earth's point as-is, keep the source caveat, never invent coordinates for disputed cases. |
| Marker layer slows panning | 16 markers drawn in screen space; cost is negligible compared with 288 country polygons. |
| Marker and province layers disagree | Markers are only for countries with no polygon; the two sets are disjoint by construction and asserted by test. |

## 8. Open questions for the user

1. Approve adding `data/country_markers.json` (16 markers) as a runtime data file?
2. Marker size: 10–12 dp radius (about a fingertip), or larger for readability at the cost of hiding neighbours?
3. Show markers from the default zoom (0.95) or only after zooming in (≥ 0.9 currently equals "always")? Recommendation: always show, because a hidden country cannot be selected.
4. Order of work: markers first (cheap, 4–5 sessions) or provinces first (larger, 9–14 sessions)?

No implementation starts until these are answered.
