# Admin-1 unmatched parent review guide

Date: 2026-12-18

## Scope and safety

This is a review aid for `admin1_unmatched_parent_candidates.csv`, not an approval list. It classifies the 74 unmatched Admin-1 parent codes (458 Admin-1 features) using the Natural Earth 10m Admin-0 Map Units 5.1.1 attributes already recorded in the candidate CSV.

- 43 codes / 137 features have a candidate sovereign association with one of the current 177 map countries (`SPECIAL_POLICY_REVIEW`).
- 31 codes / 321 features have no clear parent represented in the current game map (`NO_CLEAR_PARENT`).
- No geometry is approved for import or attachment by this guide.
- A source sovereign association is not automatically the same thing as a game ownership, playable-country, or province-parent decision.
- `NO_CLEAR_PARENT` means no parent can be safely assigned within the current 177-country game map; it does not mean that the real-world entity has no sovereign status.

## 1. Candidate sovereign associations (43 codes / 137 features)

These rows must remain policy-review items. The source TYPE is included to make the reason for review visible.

| Current map country | ISO3 | Codes in candidate table | Source TYPE notes |
|---|---|---|---|
| United Kingdom | GBR | AIA, BMU, CYM, ESB, GGY, GIB, IMN, IOT, JEY, MSR, PCN, SGS, SHN, TCA, VGB, WSB | Dependencies, Country, Disputed |
| France | FRA | BLM, CLP, MAF, PYF, SPM, WLF | Dependencies |
| United States of America | USA | ASM, GUM, MNP, UMI, VIR | Dependencies, Geo unit |
| Australia | AUS | ATC, CSI, HMD, IOA, NFK | Dependencies, Geo unit |
| Netherlands | NLD | ABW, CUW, SXM | Country |
| China | CHN | HKG, MAC | Country |
| New Zealand | NZL | COK, NIU | Dependencies |
| Finland | FIN | ALD | Country |
| Denmark | DNK | FRO | Dependency |
| Kazakhstan | KAZ | KAB | Lease |
| Cuba | CUB | USG | Lease |

The 43 candidate associations are evidence for review only. In particular, source TYPE values such as Dependency, Disputed, Lease, Geo unit, and Country must not be collapsed into one automatic ownership rule.

## 2. No clear parent in the current game map (31 codes / 321 features)

### Source TYPE = Sovereign country (28 codes / 311 features)

AND Andorra; BHR Bahrain; BRB Barbados; COM Comoros; CPV Cape Verde; DMA Dominica; FSM Federated States of Micronesia; GRD Grenada; KIR Kiribati; KNA Saint Kitts and Nevis; LCA Saint Lucia; LIE Liechtenstein; MCO Monaco; MDV Maldives; MHL Marshall Islands; MLT Malta; MUS Mauritius; NRU Nauru; PLW Palau; SGP Singapore; SMR San Marino; STP Sao Tome and Principe; SYC Seychelles; TON Tonga; TUV Tuvalu; VAT Vatican; VCT Saint Vincent and the Grenadines; WSM Samoa.

These are represented by Natural Earth as sovereign countries but are absent from the current 177-country map's candidate-parent matches. Do not assign them to a neighboring or otherwise unrelated game country. They need a separate decision about whether the game map should include them, omit them, or represent them through a later approved data expansion.

### Other source TYPE values (3 codes / 10 features)

- ATG — Antigua and Barbuda (Geo unit; 8 features): no exact current-map parent candidate was produced. Review the source identity and whether the current game country list intentionally omits it.
- KAS — Siachen Glacier (Indeterminate; 1 feature): do not assign sovereignty or a parent country from this row.
- PGA — Spratly Islands (Indeterminate; 1 feature): do not assign sovereignty or a parent country from this row.

## 3. Required decision gate before geometry work

For each code, the project owner must decide one of: separate playable country, attach to an existing country, represent as a non-playable/special territory, or exclude from the game map. The choice must be explicit and recorded. For disputed or indeterminate entities, do not infer a sovereign parent.

After those decisions only:
1. validate the relevant Admin-1 geometry and topology;
2. check feature IDs and parent attachment against the approved mapping;
3. run deterministic data validation;
4. import only the approved rows.

## Sources and reproducibility

- Natural Earth official Admin-0 Details (5.1.1): https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-details/
- Pinned Natural Earth Vector mirror commit used by the candidate CSV: https://github.com/nvkelso/natural-earth-vector/tree/ca96624a56bd078437bca8184e78163e5039ad19/geojson/
- Row-level evidence and exact source TYPE / sovereign fields: `data/review/admin1_unmatched_parent_candidates.csv`

No runtime data, game code, geometry, or dependencies were changed while preparing this guide.


## 4. Review matrix by Natural Earth source TYPE

This matrix describes what must be decided before the game can attach any feature. It does not prescribe a geopolitical outcome.

| Source TYPE | Codes | Features | Required game-design check |
|---|---:|---:|---|
| Country | 9 | 36 | Decide whether the unit is a separate playable country, a non-playable territory, or part of its associated sovereign country in this game's model. Do not treat the label alone as proof of ordinary province status. |
| Dependency | 28 | 87 | Decide whether dependencies are represented at all; if yes, choose separate special territory vs parent-country attachment consistently. |
| Disputed | 2 | 2 | Keep out of automatic ownership mapping. Define a neutral/disputed representation policy first; do not infer a single owner from this candidate table. |
| Geo unit | 3 | 18 | Inspect the actual map-unit composition and current game map coverage. A source feature may be a geographic grouping rather than a normal sovereign country. |
| Lease | 2 | 2 | Decide whether leased/base areas belong in the game map. Do not attach them as ordinary provinces based only on the source sovereign association. |
| Sovereign country | 28 | 311 | Decide whether to expand the game's country roster to include these sovereign states or intentionally omit them. Never redirect them to a neighboring country. |
| Indeterminate | 2 | 2 | No sovereignty or owner assignment. Exclude from automatic parent resolution until a separate, explicit design policy exists. |

### Codes grouped by source TYPE

- **Country (9):** ABW, ALD, CUW, GGY, HKG, IMN, JEY, MAC, SXM.
- **Dependency (28):** AIA, ASM, ATC, BLM, BMU, CLP, COK, CSI, CYM, ESB, FRO, GUM, HMD, MAF, MNP, MSR, NFK, NIU, PCN, PYF, SGS, SHN, SPM, TCA, VGB, VIR, WLF, WSB.
- **Disputed (2):** GIB, IOT.
- **Geo unit (3):** ATG, IOA, UMI.
- **Lease (2):** KAB, USG.
- **Sovereign country (28):** AND, BHR, BRB, COM, CPV, DMA, FSM, GRD, KIR, KNA, LCA, LIE, MCO, MDV, MHL, MLT, MUS, NRU, PLW, SGP, SMR, STP, SYC, TON, TUV, VAT, VCT, WSM.
- **Indeterminate (2):** KAS, PGA.

### Consistency rule

If the project later chooses to attach any subset to a parent country, record the exact code-to-parent mapping and the reason in a version-controlled approval file first. Apply the same policy to all records of the same class unless an explicit exception is documented. A candidate sovereign association is not sufficient approval.


## 5. Future inclusion decision for the 28 sovereign-country entries

The project owner approved the **future goal** of including the 28 sovereign-country entries absent from the current map. This does not approve immediate geometry import or automatic province-parent assignment. See `COUNTRY_ROSTER_EXPANSION_DECISION.md` for the separate decision record and source audit.

The preferred next research candidate is a separate 1:50m Admin-0 country subset: all 28 target codes are available with 798 coordinate points. The 1:10m subset contains the same 28 but has 5,024 points. The existing 1:110m map has 4,729 points total. This supports evaluating 1:50m first, but does not prove device performance. Keep all 28 out of runtime data until geometry validation and a separate implementation approval.


## 6. 28-country geometry candidate prepared

The project-owner-approved future inclusion direction is now supported by a review-only candidate file: `country_roster_28_candidates_50m.geojson`. It contains all 28 target countries from the pinned Natural Earth 1:50m layer and remains outside runtime paths. Mechanical coordinate/ring checks passed (28 unique codes, 73 closed rings, 798 valid coordinate positions); topology and device performance remain unverified. See `COUNTRY_ROSTER_EXPANSION_DECISION.md`.
