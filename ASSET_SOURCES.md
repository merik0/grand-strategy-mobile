# Asset Sources and Licensing Rules

Use free, legally reusable resources only unless the user explicitly approves otherwise. Verify the license of each individual asset and record the exact source, license, and attribution requirements.

## External data licensing reference checked — 2026-12-18
- Natural Earth terms: https://www.naturalearthdata.com/about/terms-of-use/ — official terms state vector/raster datasets are public domain.
- OpenStreetMap license: https://www.openstreetmap.org/copyright — ODbL data requires attribution; adapted databases can carry share-alike obligations. OSM has not been integrated.
- Always verify the exact downloaded file/version and record provenance before import.

## Integrated geographic data
- **Natural Earth 1:110m Admin-0 country boundaries** — https://www.naturalearthdata.com/downloads/110m-cultural-vectors/110m-admin-0-countries/
- Source GeoJSON used: https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_110m_admin_0_countries.geojson
- Natural Earth datasets are public domain. The project stores a reduced copy at `data/world_countries.geojson`.
- The current file contains 177 country-level features with reduced coordinate density. It is a low-detail world overview, not province/state-level game data.
- Three rings were restored from the pinned 1:110m source on 2026-12-22 because the reduced versions were not simple polygons (see "Runtime geometry repair" below).
- Attribution is not required for public-domain data, but source provenance is recorded here.

## Other candidate sources (not integrated)
- Overture Maps — https://overturemaps.org/ — inspect the applicable data license and attribution requirements.
- Kenney — https://kenney.nl/assets — verify each pack's license.
- OpenGameArt — https://opengameart.org/ — licenses vary by asset.
- Quaternius — https://quaternius.com/ — verify each pack's terms.
- Google Fonts — https://fonts.google.com/ — select fonts with suitable open licenses.
- Tabler Icons — https://tabler.io/icons — MIT-licensed icons; retain required notices.
- Wikimedia Commons — https://commons.wikimedia.org/ — verify each file's license.
- Library of Congress — https://www.loc.gov/ — verify rights statements per item.
- Freesound — https://freesound.org/ — use only individually verified permissive/CC0 sounds.
- Free Game Dev Assets index — https://github.com/TMHSDigital/Free-Game-Dev-Assets — index only; verify original source licenses.
- Godot — https://godotengine.org/ and https://docs.godotengine.org/

## Art direction
Aim for a clean, information-rich HOI4-inspired strategy map: legible country colors, province borders, terrain cues, clear labels, restrained iconography, and polished panels. Create original UI and map styling; do not copy HOI4 artwork or interface assets.

## Asset manifest
No external art, portrait, font, or sound asset has been integrated yet.


## Candidate geographic data — not integrated (2026-12-11)
- **Natural Earth 1:10m Admin-1 States/Provinces**, official source: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/
- Official page lists version 5.1.1, over 4,500 first-order subdivisions, 14.22 MB download, and public-domain Natural Earth data. It also labels the theme beta and notes coverage gaps for some small states/disputed areas and that subdivision data changes frequently.
- Proposed use: closer-zoom administrative layer only, linked to existing country features through stable ISO3/adm0_a3 mapping. It is not yet downloaded or included in the project. Validate fields, geometry, coverage, licensing provenance, and mobile size before integration.


## Natural Earth Admin-1 validation checkpoint — 2026-12-11
- Candidate: Natural Earth 1:10m Admin-1 States/Provinces v5.1.1. Official page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/
- Official listing: over 4,500 first-order divisions; 14.22 MB ZIP; public-domain Natural Earth data; theme is explicitly beta and has small/disputed-jurisdiction coverage gaps.
- Inspected version-pinned Natural Earth-maintained source export from https://github.com/nvkelso/natural-earth-vector at commit `ca96624a56bd078437bca8184e78163e5039ad19`.
- Version file content: `5.1.1`; GeoJSON export blob SHA: `4a8438f98ac7dfec7dc1739b1eaf91398ad33f22`; export size: 39,959,249 UTF-8 characters.
- Inspection results: 4,596 features; 4,596 unique `adm1_code`; 3,945 Polygon / 651 MultiPolygon; 1,295,319 coordinate positions; 111 interior rings; 7 unnamed features; 372 missing `type_en`.
- Exact parent match to current 177 Admin-0 project countries: 4,138 features. Another 458 features across 74 parent codes are not represented by the current project country file. Do not guess or attach them to a sovereign country.
- Basic coordinate/ring checks passed, but full topology/self-intersection/overlap validation remains outstanding.
- The official ZIP archive was not successfully downloaded in this environment; do not claim its checksum or byte-for-byte verification. The pinned maintained source export was inspected instead.
- Natural Earth licensing clarification: review and exclude GADM-dependent Admin-1 attributes (English type and valid-from/valid-to fields) from any derivative copy if avoiding that attribute licensing concern. Official terms: https://www.naturalearthdata.com/about/terms-of-use/
- Not imported. Keep as research/preparation candidate only until all remaining gates pass.


## Natural Earth Admin-1 official-source review — 2026-12-11
- Rechecked the official 10m Admin-1 page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/ . It lists v5.1.1, over 4,500 divisions, 14.22 MB ZIP and explicitly marks the theme beta.
- Official caveats are more specific than the earlier summary: Antarctica, some disputed areas, tiny island nations and principalities (including Monaco, Andorra, Liechtenstein and San Marino) may lack Admin-1; subdivision boundaries/codes change frequently; roughly half the dataset still needs statistical codes added; a few features are unnamed; some names are flagged uncertain; some boundaries have insufficient points along straight segments and may be problematic when reprojected.
- The official page says the dataset includes first-order administrative boundaries and polygons, but does not promise complete, current or politically neutral coverage. It shows de facto boundaries by default. This must remain a caveat in game data and any future map UI.
- Official terms: https://www.naturalearthdata.com/about/terms-of-use/ . Natural Earth raster/vector data on its site is public domain and can be modified/used commercially; attribution is not required. Keep source provenance anyway. Previously recorded GADM-dependent attributes (English type and valid-from/valid-to) remain excluded from derivatives until their separate licensing is resolved.
- The official ZIP could not be downloaded in the current analysis environment; no checksum or byte-for-byte archive verification is claimed. Existing pinned source-export inspection remains the available structural evidence (4,596 features; 4,138 parent matches; 458 unmatched). Full topology validation and reduced mobile artifact are still pending.
- **Important schema-document conflict found:** `COUNTRY_PROVINCE_SCHEMA.md` defines canonical immutable IDs `cty:<ISO3>` and `prv:<country-project-id>:<four-digit-sequence>`; `docs/PROVINCE_DATA_SCHEMA.md` still contains an older competing `province_000001` / source-mapping proposal. The master rules/roadmap reference `COUNTRY_PROVINCE_SCHEMA.md`; treat that as canonical. The older doc is now explicitly marked superseded for ID decisions, not an alternative schema.
- No province data imported, no gameplay/runtime code changed, and no architecture decision made.


## Mapshaper — offline preparation candidate (2026-12-11)
- Official docs: https://mapshaper.org/docs/ ; topology: https://mapshaper.org/docs/guides/topology.html ; simplification: https://mapshaper.org/docs/guides/simplification.html .
- Upstream: https://github.com/mbloch/mapshaper . Its LICENSE was inspected and is Mozilla Public License 2.0 (MPL-2.0), not MIT.
- Potential offline-only uses: topology inspection/cleanup, simplification candidate generation, preserving small shapes with keep-shapes, and exporting TopoJSON for a measured size comparison. Mapshaper docs say TopoJSON quantization/shared arcs can often make output 2–5x smaller than equivalent GeoJSON; this is a general tool claim, not a measurement on this project's data.
- Important caveat: Mapshaper only detects shared arcs from exactly matching coordinates; near-matching boundaries may remain duplicated. -clean and simplification intersection rollback are aids, not proof that boundaries are correct. Keep untouched source and validate every derived artifact independently.
- Not installed or integrated. No Godot runtime dependency selected.


## Godot grand-strategy / Android development references (2026-12-11)
- OpenGS (MIT): https://github.com/Thomas-Holtvedt/opengs — Godot grand-strategy map reference (selectable provinces, map modes, smooth borders, labels, province editor). Current project is Godot 4.6 / Forward Plus; reference only, not a direct fit for this project's existing mobile map architecture.
- OpenGS Map Tool (MIT): https://github.com/Thomas-Holtvedt/opengs-maptool — desktop Python province/territory map generator with density/terrain/lake support. Can inform offline authoring only; it procedurally generates regions and does not replace real Admin-1 boundaries.
- Civ2025 (MIT): https://github.com/Gamowy/Civ2025 — Godot 4.3 Android strategy game reference; turn loop, resources, generated maps, fog of war and mobile implementation patterns. Study code patterns only; no content/assets copied.
- GS Map Editor (MIT): https://github.com/OneBogdan01/gs-map-editor — Godot 4.5 C++ editor extension for province/country map editing and smooth-border experiments. Android compatibility not verified; reference only.
- Province Map Builder (MIT, unstable, Godot 4.6–4.6.3): https://godotengine.org/asset-library/asset/4973 . Not compatible with current CI Godot 4.4.1 as a drop-in and its procedural Voronoi workflow is not our real-world Admin-1 dataset.
- Profily (MIT, zero dependencies, Godot 4.6+): https://github.com/nodlag/profily . Future profiling candidate; current CI baseline 4.4.1 means don't install until engine compatibility is deliberately resolved. Built-in profiler remains first choice.
- Godot SQLite (MIT): https://github.com/2shady4u/godot-sqlite . Android arm64 listed, but Asset Library v4.9 requires Godot 4.7.1, is marked unstable and is 72.10 MB. Not suitable for immediate adoption; reconsider only if a database is justified by save requirements and Android export is tested.
- No candidate is installed or approved. Verify exact license, release, platform, dependencies, source and CI compatibility before any integration.


## Grand-strategy architecture and mobile performance references (2026-12-11)
- Age Of History Of Conquest: https://github.com/exgg1453/Age-Of-History-Of-Conquest — GPL-3.0; Android/desktop, JSON scenarios, province map, turn loop/economy/AI/diplomacy milestone reference. Architecture study only; no code copied; GPL obligations require separate review before reuse.
- SOVEREIGN: https://github.com/InvestmentMDideas/sovereign-game — Godot 4.6.2/Forward+ README describes a 193-province/112-nation prototype with 21 monthly systems. No LICENSE file found during this review; do not reuse code/assets/data unless a valid license is confirmed. Desktop/engine-version mismatch also prevents direct adoption.
- Sparta: https://github.com/Lacaedemon/sparta — MIT but Godot 4.7 and includes tactical battle scope; not a fit for current 4.4.1 baseline, no integration.
- Official renderer guidance: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html — Compatibility targets broadest/older mobile, Mobile for newer devices, Forward+ desktop-focused. No renderer switch approved.
- Official profiling: https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html — measure on target devices, identify bottlenecks, optimize, measure again; CPU profiling alone may miss GPU/OS issues.
- Navigation performance: https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html — overly complex nav polygons/edges cost performance; keep simulation adjacency separate from visual border geometry.
- Thread safety: https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html — NavigationServer queries support threading; AStar instances must not be concurrently accessed from multiple threads.
- Godot mobile update (11 Apr 2026): https://godotengine.org/article/godot-mobile-update-apr-2026/ — Android driver diversity, 4.6 instrumented tests and Perfetto tracing.
- No tool installed or approved. No renderer, data format, save system, simulation architecture or gameplay feature changed.


## 2026-12-11 — Admin-1 archive provenance checkpoint
- Rechecked the official Natural Earth Admin-1 landing page: it identifies the 10m States/Provinces archive as version 5.1.1 (14.22 MB), describes it as beta, and documents coverage gaps for Antarctica, some disputed areas, tiny island nations and several principalities. It also warns that codes/names and boundaries have known completeness/maintenance issues. Official source page: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-1-states-provinces/ .
- A separate third-party project publishes a claimed archive size of 14,909,524 bytes and SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05` for a 5.1.1 Admin-1 archive. This is a useful cross-check lead only; it is NOT an official Natural Earth checksum and has NOT been verified against the official CDN bytes.
- Attempted to retrieve the official archive in this environment, but the binary download endpoint was inaccessible. Therefore no archive hash, ZIP integrity, source attributes, topology, self-intersections, overlaps, or parent-country crosswalk were newly verified in this checkpoint. Do not mark those gates complete.
- Existing prior source-export inspection (4,596 features; 4,138 exact parent matches; 458 unmatched across 74 parent codes) remains a prior observation, not a substitute for revalidating the official archive bytes.
- No Admin-1 archive/data was added to the repository; no runtime code, plugin, dependency, architecture, or gameplay scope changed.
- User-reported Android check: map touch response and zoom-in/zoom-out limits work. This is user-reported device evidence; no screenshot was supplied or required. Full visual/layout and edge-case checks remain separate.
- Exact next task: obtain the official 5.1.1 archive in a suitable environment, compare its bytes with the third-party claimed digest (without treating that digest as publisher-authenticated), inspect its embedded version/fields, then run reproducible topology and parent-code diagnostics before any import.

## 2026-12-11 — Admin-1 exception diagnosis and handoff update
- Reopened the user-supplied archive in the current runtime and inspected the source record for `BRA-1294` (Goiás, Brazil; `iso_3166_2=BR-GO`, `adm0_a3=BRA`, `check_me=20`). It is a Polygon with 1,417 exterior coordinates and one reported self-intersection at approximately (-47.3024819, -16.0400542). Natural Earth README itself warns that some Brazil boundaries may have insufficient points on straight segments and may be problematic when reprojected; this is contextual evidence, not proof of the cause of this specific ring error.
- A diagnostic-only Shapely `make_valid` preview returns a valid Polygon with area differing only by floating-point noise (~2.5e-14 relative). This preview was NOT written back, exported, or accepted as a repair. Source geometry remains unchanged. Recommended next gate: preserve source geometry and document either an explicit reviewed exclusion for Goiás or a separately versioned derived repair only after visual comparison and topology tests; no silent repair.
- The 458 unmatched features remain distributed over 74 parent codes because the game's 177-country display dataset omits or groups various territories/special units. These are not 74 straightforward sovereign-country matches. Do not force mappings to nearest country. Next work should classify codes into (a) explicit territory/overseas parent with a documented parent mapping, (b) special/disputed/neutral unit requiring a design decision, and (c) unsupported/no matching game country requiring an explicit excluded status. Keep each original `adm0_a3`, `admin`, and feature count in the crosswalk; do not silently drop rows.
- Archive checks already completed: 14,909,524 bytes; SHA-256 `efc59726337323058f9446210adc96673179cd344e053666ee3d28cb58ba2b05`; MD5 `63b322fddc41d4c6877eafe4e763c897`; ZIP test passed; embedded version 5.1.1; 4,596 features; unique/non-null `adm1_code` and `ne_id`; 4,595 valid geometries; one invalid Goiás geometry; no positive-area overlaps among valid features. Checksum matches independent published references but is not a publisher-signed checksum.
- Source README says the theme is beta, coverage excludes some small/disputed units and principalities, statistical codes are incomplete, and some Brazil/North Africa/Central Asia boundaries may be undersampled for reprojection. It identifies Natural Earth as public-domain data; retain attribution/source/version and the beta caveats in the project data provenance.
- No geometry was repaired, no crosswalk was fabricated, no source archive/province dataset was committed, and no game code/data/dependencies/architecture/gameplay scope changed.
- **Exact next task for a new session:** create a review-only CSV/table proposal for the 74 unmatched parent codes and counts using the verified source attributes plus the current 177 country codes; classify obvious parent relationships only where source evidence is explicit, label all ambiguous cases `REVIEW_REQUIRED`, and do not integrate the data. Then ask the user only for any necessary scope decision.

## Runtime geometry repair — 2026-12-22
- Source: pinned `nvkelso/natural-earth-vector` commit `ca96624a56bd078437bca8184e78163e5039ad19`, file `geojson/ne_110m_admin_0_countries.geojson` (Natural Earth public domain, same terms as above).
- Reason: three reduced rings in `data/world_countries.geojson` were not simple polygons in the equirectangular plane, so Godot's `Geometry2D.triangulate_polygon` failed and the countries were drawn without a fill: Western Sahara (SAH), Turkmenistan (TKM) and Antarctica's main ring (ATA polygon index 7, whose South-Pole seam had been moved north during reduction).
- Tool: project code `tools/restore_country_geometry.py`. It copies only the affected polygons from the pinned source and refuses to run unless the source ring is simple, the source bounding box contains the current one, the current ring is actually broken, and no other feature changes.
- Result: `data/world_countries.geojson` 128,258 -> 138,159 characters; 4,729 -> 5,152 coordinate positions; 177 features, all ISO3 identifiers, names, continents and every other ring unchanged.
- Offline analysis tools used for validation and planning only — **not shipped with the game and not runtime dependencies**: shapely 2.2.0 (BSD-3-Clause) with GEOS 3.13 (LGPL-2.1). mapshaper remains the separate MPL-2.0 simplification candidate.
- Not yet integrated, recorded for future work: Natural Earth 1:50m Admin-0 tiny countries (`geojson/ne_50m_admin_0_tiny_countries.geojson`, same pinned commit) is the proposed marker source for the 16 roster countries without 1:110m polygons. See `docs/MICROSTATE_MARKER_SOLUTION.md`.

## Integrated province data — 2026-12-22
- Source: Natural Earth 1:10m Admin-1 States/Provinces, pinned `nvkelso/natural-earth-vector` commit `ca96624a56bd078437bca8184e78163e5039ad19`, file `geojson/ne_10m_admin_1_states_provinces.geojson`. Natural Earth public domain (terms: https://www.naturalearthdata.com/about/terms-of-use/).
- Source file SHA-256: `22d0e3ad85eb3e27f17cabf8ba2d50e554fbc27a87796ff891d958185da62fb5` (4,596 features, 40,726,851 bytes). Turkish country names come from the same pinned repository, `geojson/ne_110m_admin_0_countries.geojson`, SHA-256 `6866c877d39cba9c357620878839b336d569f8c662d3cfab4cb1dbe2d39c977f`.
- Tool: `tools/import_provinces.py` (project code). Simplification is `shapely.ops.coverage_simplify`, so shared borders are simplified once and stay edge-matched. The tolerance is **0.01°** since the province zoom limit was raised to 8x (0.02° allowed a 1.77 px border deviation at that zoom; 0.01° gives 0.58 px). shapely 2.2.0 / GEOS 3.13 is used **offline only** and is not a game dependency.
- Output (3-country prototype, 0.01° tolerance): `data/provinces/index.json` plus `TUR.geojson` (153,620 B, 81 provinces), `NLD.geojson` (24,717 B, 15 provinces), `CHE.geojson` (36,926 B, 26 provinces). 122 provinces, 10,213 coordinate positions, 277 adjacent pairs.
- Validation: `tools/validate_provinces.py` (3,589 checks: identifiers, rings, validity, coverage with no overlaps or gaps, adjacency symmetry and shared-edge backing, provenance) plus the Godot tests `tests/test_province_data.gd` and `tests/test_province_layer.gd`.
- Attribution is not required for public-domain data; provenance is recorded in `index.json` and here.
- Not yet imported: the remaining 174 roster countries, and the 74 Admin-1 parent codes that have no approved mapping (see `data/review/admin1_unmatched_parent_candidates.csv`).
