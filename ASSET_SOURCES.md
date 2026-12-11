# Asset Sources and Licensing Rules

Use free, legally reusable resources only unless the user explicitly approves otherwise. Verify the license of each individual asset and record the exact source, license, and attribution requirements.

## Integrated geographic data
- **Natural Earth 1:110m Admin-0 country boundaries** — https://www.naturalearthdata.com/downloads/110m-cultural-vectors/110m-admin-0-countries/
- Source GeoJSON used: https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_110m_admin_0_countries.geojson
- Natural Earth datasets are public domain. The project stores a reduced copy at `data/world_countries.geojson`.
- The current file contains 177 country-level features with reduced coordinate density. It is a low-detail world overview, not province/state-level game data.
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
