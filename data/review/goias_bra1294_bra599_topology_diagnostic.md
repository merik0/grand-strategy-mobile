# Goiás / Distrito Federal topology diagnostic (Natural Earth 5.1.1)

**Status:** diagnostic only; not an approved geometry repair or runtime import.  
**Source:** user-supplied `ne_10m_admin_1_states_provinces.zip`; source SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; archive size 14,909,524 bytes; ZIP integrity test passed.

## Source features

- Goiás: `BRA-1294`, `BR-GO`, Polygon, one exterior ring, 1,417 coordinate entries.
- Distrito Federal: `BRA-599`, Polygon, one ring, 86 coordinate entries.
- Goiás exterior ring repeats coordinate `(-47.30248185885068, -16.040054212431983)` at zero-based indices 263 and 348.

## Diagnosis

The Goiás ring path `[263:349]` is an 86-coordinate closed simple loop. It has no crossing against the remaining Goiás ring except at its closure/attachment. This entire loop is geometrically identical to the sole Distrito Federal ring:

- Hausdorff distance: 0.
- Shared boundary length: 2.98084809720958 coordinate-degrees.
- Distrito Federal boundary length: 2.98084809720958 coordinate-degrees.

The loop is therefore the Distrito Federal enclave boundary encoded as a closed excursion in the Goiás exterior ring, attached at one point. That explains the reported self-intersection; it is not merely an accidental duplicated coordinate.

## Non-destructive topology preview

A diagnostic-only derived candidate was constructed by removing the repeated DF loop from the Goiás shell and representing the DF ring as an interior hole. This candidate:

- is a valid Polygon;
- has area 28.82668760676113 square degrees, matching the source Goiás polygon area 28.82668760676112 within floating-point noise;
- has zero positive-area intersection with the DF polygon;
- shares the complete DF boundary;
- has zero positive-area overlap with each of the five touching neighboring states: Bahia (`BRA-624`), Mato Grosso (`BRA-602`), Mato Grosso do Sul (`BRA-600`), Minas Gerais (`BRA-601`), and Tocantins (`BRA-596`).

The five neighbor shared-boundary lengths (coordinate-degrees) were respectively 2.5357524445, 6.9398194313, 3.1485366410, 10.2739505749, and 7.2076620354. All five neighboring source polygons were valid in this check.

## Limits and next gate

- This is a planar Shapely diagnostic in longitude/latitude coordinates, not a geodesic measurement or a complete national dataset certification.
- The candidate was not exported, committed as production geometry, or integrated into the game.
- Before approving any derived geometry: visually compare the candidate at regional and national scales; run the complete Admin-1 topology/overlap suite in the intended projection; verify neighboring borders and enclave rendering in Godot; preserve the original source and store any accepted output separately with reproducible provenance.
- No runtime code, game data, gameplay scope, dependencies, assets, or architecture were changed by this diagnostic.
