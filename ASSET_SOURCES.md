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
