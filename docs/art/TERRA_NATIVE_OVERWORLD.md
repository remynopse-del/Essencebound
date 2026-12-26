# Terra native overworld — terrain and settlement restoration pass

This is a separate native Godot scene. It does not replace the Guild Refuge scene or its 32×24 authoritative source map.

## Import artwork

Run the curated private art-kit importer from the repository root:

```bash
python tools/import_terra_art_starter_kit.py --archive /path/to/Essencebound_Terra_Art_Starter_Kit.zip --project-root .
```

The renderer expects these imported files:

- `godot/assets/terra/Terra_Overworld/Terrain/spritesheet.png`
- `godot/assets/terra/Terra_Overworld/Buildings/ready_to_use_houses.png`

## Open the scene

Open `godot/scenes/terra_overworld.tscn` in Godot 4.7.x. The scene reads `godot/data/terra_island.layout.json`, an exact copy of the authoritative `docs/data/terra_island.layout.json`.

The first renderer draws the 80×60 island in 2:1 dimetric order, applies the six authored biome polygons, places POI labels, and supports keyboard plus drag-to-move touch input.

## Restoration-stage visuals

The scene now connects `godot/scripts/terra_restoration.gd`. It persists the current stage, resource inventory and gathered-node ledger together in `user://terra_restoration.cfg`. The HUD displays supplies and the next stage's exact material costs; the player can gather nearby authored resource nodes with **E** or the on-screen button, and request restoration from the HUD. A resource node can only be gathered once, including across reloads. Restoration checks the saved inventory, deducts the exact layout-defined costs, and writes the stage and inventory together. A failed requirement or failed save does not advance the stage or deduct resources.

- Stage 0 — barren landing: no permanent settlement buildings are shown.
- Stage 1 — Survivor Outpost: Guild Hall, Wayfarer Inn, Field Infirmary and Market Row.
- Stage 2 — Working Settlement: Blacksmith, Carpenter, Alchemist and Tailor.
- Stage 3 — Guild Town: Ritual Hall, Stables, Adventure Society, Magic Society, Watchtower and Archive.
- Stage 4 — Terra Sanctuary: Monster Research Pens.

The selected building crops are drawn from the supplied `ready_to_use_houses.png` atlas, at half source resolution, sorted by logical depth. These are visual stand-ins chosen for composition and settlement readability; they do not assert that the original art depicts the named institutions. The restoration-stage definitions and costs remain authoritative in the layout JSON.

## Dungeon expedition connection

The System Dungeon gate becomes usable after the Survivor Outpost (restoration stage 1). Interacting with the gate starts a persistent expedition; the HUD shows the current floor and unbanked salvage. Interacting with the Portal of Refuge extracts and transfers salvage into Terra's persistent inventory. Terra records each deposited expedition ID, so retrying an interrupted extraction cannot duplicate supplies.

`godot/scripts/dungeon_expedition.gd` owns the expedition state machine and saves the active run, floor, cleared-floor ledger, boss victories and unbanked salvage in `user://dungeon_expedition.cfg`. It deliberately does not simulate combat. A future combat/encounter layer must call `complete_current_floor()` only after a floor is actually cleared, and must report `boss_defeated=true` on every tenth floor. Every tenth floor is a boss gate; the schedule is Essencebound original design. Prototype salvage values are also original balance values, not HWFWM or LAW drops. Monster cores are included only on scheduled boss floors in this prototype. No Essence is granted by this salvage system.

## Current scope and limitations

- This is still a custom `Node2D` renderer, not a completed Godot TileSet/TileMap.
- POIs are labels; building sprites are stage-gated visuals. No construction UI, material deduction, restoration save persistence, building collision, NPC pathing, gathering, combat, zoom or camera bounds are implemented here.
- The scene's startup remains separate from Guild Refuge.
- The GitHub CI suite checks data parity and static references. It does not parse or run GDScript.
- Godot import, GDScript parsing, scene rendering, Android touch and APK export still require a real Godot 4.7.x runtime/device test.
