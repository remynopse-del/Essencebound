# Essencebound GUI direction — BG3-inspired, mobile-first

## Goal
Give Essencebound a premium party-based fantasy RPG interface inspired by the visual hierarchy and tactile presentation of Baldur's Gate 3, while retaining original Essencebound branding, iconography, layouts, art and interaction design. This is inspiration, not a recreation of BG3 assets or a pixel-for-pixel UI.

## Visual language
- Dark carved-wood / aged-metal frames, restrained antique-gold edging and warm parchment content surfaces.
- High-contrast readable labels, serif display headings paired with a clean UI sans-serif for dense data.
- Character portraits and party status along the left edge; compact health/resource status at the top.
- Contextual action hotbar near the bottom; distinct icon silhouettes, cooldown/availability states and touch-sized hit targets.
- Right-side access to Character, Inventory, Journal, Map and Abilities.
- Dialogue uses a framed lower panel with clearly separated selectable responses.
- Combat adds turn order, target information, movement/action economy and contextual action bar without obscuring the battlefield.

## Android adaptation
- Keep primary movement and interaction reachable by thumbs; menus open as full or near-full panels on narrow screens.
- Minimum touch targets 44 dp where practical; no hover-only affordances.
- Collapsible party portraits and side navigation on narrow displays.
- Safe-area padding, scalable text, no horizontal overflow, and clear close/back behaviour.
- Keep exploration HUD quiet; reveal contextual prompts only near interactable objects.

## Screen families
1. Exploration HUD: party portraits, health/Essence state, compact resources, contextual hotbar, location prompt.
2. Character: attributes, race/background, equipment, progression and Essence status.
3. Inventory: grid/list toggle, item detail, compare/equip/use actions.
4. Abilities: category tabs, ability detail, requirements, cooldown/cost.
5. Journal/quests: objectives, discovered lore, faction notes.
6. Map: fog of war, known POIs, player marker and route notes.
7. Dialogue: portrait/name, conversation text, response choices and contextual checks.
8. Tactical combat: turn order, initiative, target panels, action economy, movement preview and combat log.

## Implementation sequence
- Prototype visual shell and navigation in browser playtest.
- Translate approved layout into Godot Control scenes with reusable theme resources and components.
- Test at 360–430 px widths, landscape tablets and desktop; then verify on physical Android hardware.
- Replace placeholders with owned/licensed Essencebound assets and original icons.
- Accessibility pass: scalable text, contrast, remappable controls and non-colour-only status cues.

## Current scope boundary
The companion browser UI study is a static interaction/layout prototype. It does not validate the Godot runtime, game logic, actual character data, touch gameplay or Android export.