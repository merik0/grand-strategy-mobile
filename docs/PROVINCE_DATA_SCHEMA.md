> **Superseded proposal (2026-12-11):** This file is retained as historical design research only. For current project IDs and import decisions, use the canonical `/COUNTRY_PROVINCE_SCHEMA.md` referenced by `MASTER_PROJECT_RULES.md` and `ROADMAP.md`. In particular, do not use the older `province_000001` ID example as a competing identity scheme.

# Geographic Province Data Schema

Status: proposed internal data contract for evaluation; not yet applied to imported province geometry or runtime code.

## Goals
- Preserve the existing country-level map as the far-zoom layer.
- Add first-order administrative geometry as a closer-zoom data layer only after source validation.
- Keep source provenance separate from stable game identity.
- Permit source updates without silently changing saved-game ownership references.
- Avoid coupling simulation code to Natural Earth field names.

## Identity rules
1. Every game country uses the existing three-character ISO3 identity where available. Keep a separate alias/exception mapping for disputed or unmatched source records; never silently guess a parent country.
2. Every province receives an opaque, immutable internal ID such as `province_000001`. The exact ID is assigned once during import and stored in a persistent mapping file.
3. Never derive the permanent province ID from a display name, translated name, polygon order, row number, or mutable external code.
4. Store Natural Earth identifiers/codes as source metadata only. A source update must match records to existing internal IDs using reviewed source identifiers and geography/name checks; ambiguous matches require manual review.
5. Removed, split, or merged source regions must not cause IDs to be recycled. Record replacements/retirements in an explicit migration map.

## Normalized record shape
```json
{
  "id": "province_000001",
  "country_id": "USA",
  "admin_level": 1,
  "name": "Example State",
  "name_local": null,
  "source": {
    "dataset": "Natural Earth Admin-1",
    "version": "5.1.1",
    "feature_id": "source-specific-id",
    "codes": {}
  },
  "geometry_ref": "geometry/province_000001"
}
```

The example is illustrative only; it is not a real province record and must not be imported as game data.

## Geometry and rendering separation
- Keep normalized attributes/identity separate from geometry payloads.
- Geometry is stored in a separate file or indexed geometry collection keyed by `geometry_ref`.
- Keep source geometry in longitude/latitude until the import pipeline has validated it; projection is a renderer concern.
- Polygon and MultiPolygon must both be supported, including interior rings.
- Do not simplify source geometry destructively. Generate a mobile-rendering representation with recorded tolerance and preserve a source/high-detail copy for future reprocessing.
- Country far-zoom geometry and Admin-1 closer-zoom geometry are separate layers. Zoom thresholds and visual transition are implementation decisions to be tested, not fixed by this schema.

## Parent-country mapping
- `country_id` must resolve to a known country record.
- Use the source's parent-country code as a candidate mapping only after verifying it against the current country dataset.
- Missing, disputed, or mismatched parent codes go into an explicit exception report. Do not assign them automatically.
- Validate that each province has exactly one parent country in this first schema. Multi-country or cross-border special cases need an explicit approved design rather than an implicit workaround.

## Required import validation
- Unique, non-empty internal IDs.
- Unique source feature keys within a dataset version.
- Every province parent resolves to a country.
- Supported geometry types only; valid rings, finite coordinates, valid longitude/latitude ranges.
- Detect empty/invalid geometries, duplicate features, suspicious overlaps/gaps, and unlinked parent records.
- Report source coverage gaps; do not invent missing administrative regions.
- Record source dataset/version, download date, license/provenance, transform version, feature counts, and validation results.

## Save compatibility and migrations
- Saved ownership/state references use internal province IDs, never source codes or names.
- When source updates split/merge/rename a region, add a reviewed migration mapping from old internal IDs to new IDs. Never silently rewrite a released save.
- Keep retired IDs reserved permanently.

## Current boundaries and non-goals
- This contract describes data identity and ingestion, not gameplay province balance.
- Natural Earth Admin-1 is administrative first-order subdivision data, not a finished strategic-province layout.
- No Admin-1 data, plugin, or new runtime dependency is integrated by this document.
- Do not implement zoom-layer switching, simulation ownership, or province gameplay until geometry has been downloaded, inspected, validated, and the resulting dataset size/performance assessed.
