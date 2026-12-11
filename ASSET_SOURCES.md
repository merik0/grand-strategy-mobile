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
