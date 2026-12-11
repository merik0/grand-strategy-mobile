# Mobile UI Design System — Grand Strategy Mobile

Status: **Design specification / proposed visual direction**  
Scope: Milestone 2 foundation only. This document defines presentation rules for the already-approved game scope; it does not authorize new gameplay systems.

## Product and layout constraints
- Android-first, landscape-first strategy game; design for a phone held horizontally.
- Keep the world map as the primary surface. UI overlays must not permanently consume most of the map area.
- Respect Android safe areas and viewport changes. Use anchors/containers for layout rather than hard-coded screen coordinates wherever practical.
- Prioritize legibility at common phone resolutions. Avoid tiny labels, dense desktop-style tables, and hover-only interactions.
- Touch targets should be at least 48 dp where practical, with spacing between adjacent actions.
- Maintain map drag, pinch zoom, tap-to-select, and zoom controls. UI input must not steal gestures intended for the map.
- No paid fonts, textures, icons, plugins, or asset packs. Check each free asset's license and attribution requirements before use.

## Visual direction (proposal)
- Tone: restrained dark-fantasy / grand-strategy presentation; original identity, not a copy of another game's interface.
- Primary surfaces: deep charcoal/navy panels with subtle separation from the map.
- Text: warm off-white for primary information; muted cool gray for secondary labels.
- Accent: muted antique gold for selected states, important headings, and focus indicators only.
- Map remains visually dominant; country borders and selection highlight must remain distinguishable from panel accents.
- Avoid excessive glow, gradients, ornamental frames, and high-frequency animation that can hurt mobile readability/performance.

## Palette tokens (initial values; tune only after an in-device readability check)
| Token | Hex | Use |
|---|---:|---|
| `map_background` | `#101820` | Ocean / empty map background |
| `map_land` | `#293640` | Unselected country fill |
| `map_border` | `#71808A` | Country outlines |
| `map_selected` | `#9A7845` | Selected country fill |
| `panel` | `#18232C` | HUD and information panels |
| `panel_edge` | `#35434D` | Panel separation |
| `text_primary` | `#E8E4DA` | Main labels |
| `text_secondary` | `#AAB4BA` | Supporting labels |
| `accent` | `#C5A46A` | Headings and selected/focus details |
| `warning` | `#D39A58` | Non-destructive warnings only |

These are design tokens, not a locked final palette. Check contrast and visibility on a real Android display before declaring them final.

## Typography
- Prefer one readable, open-license sans-serif family with full Turkish character support (İ, ı, Ş, ş, Ğ, ğ, Ç, ç, Ö, ö, Ü, ü).
- Use a clear hierarchy: screen/section heading, selected country name, supporting metadata, compact labels.
- Avoid all-caps for long text. Use tabular numerals for dates, counts, and other changing numeric values if the chosen font supports them.
- Keep primary text comfortably readable at phone scale; never shrink text simply to fit a crowded panel.

## Milestone 2 screen composition
1. **Map workspace:** full-bleed world map behind all other elements; selected country remains clearly highlighted.
2. **Top status strip:** compact title/context area. Only show already-approved time/date and pause controls when their corresponding game state exists; do not fabricate placeholder gameplay data.
3. **Country information panel:** retain the current selected-country name and existing metadata. Present it as a compact, readable overlay that can be expanded only if a later approved information requirement needs it.
4. **Map controls:** zoom in/out remain easy to reach and do not overlap the country information panel or Android gesture areas.
5. **Touch feedback:** visible pressed/focused/selected states; no hover-only affordances.

## Implementation sequence (do not skip validation)
- First, create reusable theme/color/font tokens and a small set of reusable panel/button styles.
- Convert the current drawn HUD to scalable UI controls only after the current map interactions are protected by input-region tests.
- Keep map rendering separate from UI controls. UI layout changes must not rewrite country geometry or selection logic.
- Test landscape viewport sizes and safe-area insets, including narrow phone aspect ratios.
- Validate tap targets, Turkish text clipping, map drag/pinch behavior, selected-country panel overlap, and frame-time/memory on a real Android device.
- Use headless Godot checks for syntax/project integrity, but never treat them as proof of Android layout, touch usability, or performance.

## Explicit non-goals
- No new gameplay mechanics, currencies, menus, diplomacy/economy/military systems, or extra map layers are introduced by this document.
- No Admin-1 province/state data is imported as part of UI work.
- No paid or license-unclear assets are added.
- No large-scale rewrite of the map renderer or input handling for cosmetic reasons.

## Acceptance criteria for the first UI pass
- Map remains the dominant usable area.
- Top and bottom panels fit within the viewport and safe areas without clipping.
- Primary labels are readable on a phone in landscape.
- Zoom controls are reachable and do not collide with the information panel.
- Country selection, map drag, and pinch zoom still work after UI conversion.
- No unapproved game feature or external dependency is introduced.
