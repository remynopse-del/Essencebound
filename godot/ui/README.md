# Guild HUD — Godot UI shell

This folder contains the first reusable Godot `Control`-based exploration HUD for Essencebound.

## Included
- Dark wood / antique-gold framing and parchment-coloured text surfaces.
- Compact identity, health and Essence status header.
- Party portrait placeholders.
- Navigation buttons for Character, Inventory, Journal, Map and Abilities.
- Bottom contextual hotbar.
- Responsive modal panel sizing for narrow and wide viewports.
- Signals for panel requests and interaction requests.

## Integration
`scenes/main.tscn` instances `ui/guild_hud.tscn` under a `CanvasLayer` while retaining the existing Guild Refuge world script.

## Current limits
- All displayed values and descriptions are placeholders. They are not yet connected to the character save, resource dictionary, inventory, quest state or combat.
- Portraits and ability glyphs are text placeholders, not final art.
- The HUD is an exploration shell; tactical combat, dialogue choices, inventory item actions and character editing are not implemented.
- The HUD has not been imported or run by Godot in this environment. GDScript parsing, scene loading, layout, Android touch sizing and APK export remain unverified.
- The HTML browser studies are separate and do not test this native scene.

## Next integration steps
1. Connect health and resource labels to a typed player-state model.
2. Connect Character and Inventory to the existing character creation/save schema.
3. Replace text glyphs with approved original/licensed icons and portrait art.
4. Add keyboard/controller focus and Android safe-area handling.
5. Test the scene in Godot 4.7.x at 360–430 px widths and on the actual Android device.
