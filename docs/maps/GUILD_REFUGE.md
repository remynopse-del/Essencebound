# The Guild Refuge — map foundation

**Project:** Essencebound  
**Status:** visual/layout prototype; not a playable GDevelop scene  
**Target engine:** GDevelop  
**Target platform:** Android

## Purpose

The Guild Refuge is the first settlement/starting-area map concept. It gives the player a safe hub, essential services, a visible route to the surrounding wilderness, and an early dungeon threat. It is deliberately a compact first-region layout rather than a complete world map.

## Prototype dimensions

- Reference image: 1536 × 1152 px.
- Logical layout: 32 × 24 cells.
- Reference cell size: 48 px.
- Suggested player spawn: (744, 680) px, on the southern approach to the central plaza.
- The map image used a top-down pixel-art composition because the supplied village and forest packs are top-down assets. This is a prototype and does not yet satisfy the intended angled/isometric final-art direction.

## Places represented

1. **The Guild Hall** — sanctuary, onboarding, bounties and quest hub.
2. **The Wayfarer Inn** — rest and social hub.
3. **Field Infirmary** — recovery and medical NPCs.
4. **Blacksmith** — equipment repair and crafting services.
5. **Stables** — future transport and animal-service location.
6. **System Beacon** — visual focal point for the Initialization event.
7. **Old Well** — central landmark and settlement utility.
8. **Market Row** — merchants and supplies.
9. **Survivor Camp** — tents and early noncombatant NPCs.
10. **System Scar / Dungeon Rift** — dangerous encounter entrance; gate until its gameplay loop is ready.
11. **River Bridge** — the principal crossing and a natural choke point.
12. **Community Fields** — food production and gathering area.

The settlement is surrounded by river, forest edges, farmland and a route toward the dungeon scar. The map concept includes resource-marker categories for **stone, wood, herbs and forage**. Exact marker coordinates should be imported from the authored map manifest rather than guessed.

## GDevelop implementation plan

Do not import the flattened map as the final collision model. Use it as a visual reference/background while rebuilding gameplay geometry from separate tile/object layers.

Recommended scene layers:
- `Ground`: grass, paths, plaza and field ground.
- `Water`: river and non-walkable water surface.
- `WorldProps`: trees, rocks, fences, crops and decorative props.
- `Buildings`: building art and roof/occlusion elements.
- `Interactables`: doors, well, beacon, resource nodes, bridge trigger and dungeon entrance.
- `Actors`: player and NPC instances.
- `Foreground`: canopies/roofs/trees that should draw over actors.
- `HUD`: touch controls, interaction prompt and minimap.

### Collision and navigation rules

- Water is non-walkable except at the bridge crossing.
- Building footprints and solid props block movement; doors are explicit interaction/transition points.
- The bridge is walkable and should be a narrow navigation choke point.
- The System Beacon should have an interaction radius but no blocking collision unless the final art requires a pedestal.
- The System Scar entrance is an interactable transition, not a walk-through background decoration.
- Keep collision shapes simple and aligned to the gameplay grid; do not derive them from decorative pixels.
- Place NPC navigation points on walkable ground, not on the flattened image's visual centre of buildings.
- Resource nodes need explicit respawn rules and persistence before harvesting is enabled.

### Android camera and controls

- Use a camera dead-zone around the player rather than snapping the camera to every movement.
- Clamp camera bounds to the map edges.
- Keep interaction targets large enough for touch selection.
- Verify the map at the phone's actual aspect ratio and at minimum supported resolution.
- Keep foreground occlusion and interaction prompts readable on a small screen.

## Suggested implementation order

1. Create the GDevelop scene and import the source tiles as individual assets.
2. Rebuild the ground and water layout; test player movement.
3. Add collision/navigation geometry and test all paths, corners and bridge crossing.
4. Add building silhouettes, entrances and foreground occlusion.
5. Add the Guild Hall, inn and infirmary interaction points.
6. Add remaining NPC/service points and resource nodes.
7. Add the System Scar transition behind a progression gate.
8. Test on Android: camera bounds, touch reachability, frame rate, scene loading and save persistence.

## Asset provenance and use

The prototype composition used:
- **Medieval Village Exterior RPG Tileset v1.0** by Hypnobius for village ground, building and settlement props.
- **Edinnu: Small Forest** by rowdy41 for forest, vegetation, rocks and outdoor details.
- **Basic Caves & Dungeons Tileset 32x32 v1.0** for the bridge element.
- Original drawn additions: the System Beacon and survivor tents.

The supplied asset archives are not copied into this repository by this documentation commit. Keep the original packs in their existing source location and import only the assets needed by the game. Do not redistribute the packs as standalone archives.

### Licence notes checked for the prototype

- Hypnobius Medieval Village Exterior: commercial/personal use and modification permitted; pack redistribution/resale prohibited; credit optional but appreciated.
- rowdy41 Edinnu: Small Forest: commercial/personal use and modification permitted; credit preferred; asset resale prohibited. Official page: https://rowdy41.itch.io/small-forest
- Basic Caves & Dungeons: commercial/non-commercial use and modification permitted; redistribution/resale prohibited; credit requested.

Re-check the original licence files before shipping. Preserve author attribution in the game's credits and retain the licence files alongside the original asset archives.

## Known limitations / honest status

- This document does not make the map playable.
- The previous map is a flattened visual composition, not a GDevelop tilemap or scene.
- The exact original PNG, annotated PNG and coordinate manifest are not included in this commit because those generated files were not available in the current working session. Add them as source assets once recovered; do not recreate or invent their coordinates from memory.
- Walkability, collision, NPC routes, harvesting, doors, dungeon transitions, save/load and Android performance remain unimplemented and untested.
- Final visual direction remains angled/isometric; this top-down prototype is a layout and asset-composition experiment only.
