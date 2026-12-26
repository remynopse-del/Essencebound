# The Guild Refuge — isometric map foundation

**Project:** Essencebound  
**Engine target:** GDevelop  
**Platform target:** Android  
**Status:** visual prototype; not a playable scene or collision-ready tilemap

## Current visual direction

The earlier top-down Guild Refuge composition is superseded as the primary art-direction reference. The current prototype rebuild uses the newly supplied isometric terrain tiles, the FL Houses building sprites, Tiny Blocks for smaller structures/props, and an eight-direction knight sprite as a scale/perspective test.

The new image is named `Essencebound_Guild_Refuge_Isometric_Prototype.png` in the current working deliverables. It is a composition/layout study, not a GDevelop scene.

## Map dimensions and grid

- Presentation image: 1400 × 860 px.
- Logical world grid: 36 columns × 28 rows.
- Terrain source tile sprites: 32 × 32 px.
- Isometric projection step: 16 px horizontally and 8 px vertically per grid step.
- Projection: 2:1 diamond grid.
- Suggested player spawn: grid (15, 18), on the south-west approach to the System Beacon plaza.

Coordinate conversion for the terrain grid:
- `screen_x = origin_x + (column - row) * 16`
- `screen_y = origin_y + (column + row) * 8`

The flattened prototype should be treated as a visual reference only. Rebuild the ground, structures, collision and interactions as separate GDevelop objects/layers.

## Settlement layout

1. **The Guild Hall** — large sanctuary, onboarding, bounties and quest hub; grid (17, 8).
2. **The Wayfarer Inn** — rest and social hub; grid (9, 12).
3. **Field Infirmary** — medical services and recovery; grid (25, 14).
4. **Blacksmith** — equipment and crafting; grid (10, 19).
5. **Stables** — future mounts and transport; grid (23, 19).
6. **System Beacon** — Initialization focal point; grid (17, 15).
7. **Market Row** — trade and supplies; grid (17, 20).
8. **Survivor Camp** — survivor NPCs and temporary shelters; around grid (13, 23).
9. **Community Fields** — food production and gathering; around grid (6, 22).
10. **River Bridge** — only safe crossing over the river; grid (29, 14).
11. **System Scar / Dungeon Rift** — gated dungeon entrance on the far bank; grid (32, 5).

The settlement remains a refuge surrounded by dense forest, a river crossing, nearby resources and unexplored danger. The first playable region should communicate that the Guild is a sanctuary and the forest beyond its boundaries is not yet safe.

## Resource nodes

The current prototype marks these resource categories and grid positions:

| Resource | Grid |
|---|---:|
| Stone | (6, 4) |
| Stone | (25, 4) |
| Wood | (5, 21) |
| Herbs | (25, 22) |
| Stone | (26, 20) |
| Wood | (32, 20) |
| Forage | (8, 24) |
| Herbs | (4, 17) |

These are layout markers, not a finished harvesting system. Before implementation, validate each node against walkability and define harvest duration, tool requirements, respawn/persistence and multiplayer authority.

## Art asset decisions

### Primary overworld assets
- **Isometric tileset.zip:** 32 × 32 isometric terrain, grass, dirt, vegetation, rocks and water forms. This is the terrain foundation.
- **FL_Houses_Demo_v1.0.zip:** use the angled house sprites for the Guild Hall, inn, infirmary, blacksmith and stables. Its supplied licence allows commercial/personal use and modifications, while prohibiting resale of the pack itself; credit is optional but appreciated.
- **Tiny Blocks_1.0.zip:** 48 isometric 18 × 18 block tiles. Use for market stalls, survivor-camp details, small sheds, retaining walls and custom map props—not as the main building style where the FL Houses sprites are better. Its README says commercial use requires the paid commercial licence; retain proof of the applicable rights. Do not redistribute the pack.
- **2D HD Character Knight.zip:** eight-direction character animation sheet. A frame is used as a player-scale preview. Treat it as a temporary character base/animation reference, not the final race-agnostic player design.

### Monster and animation candidates
- **Monster_Pack_21.zip:** boar, pig and piglet sprites with idle/movement/attack sheets. Good candidates for low-danger forest wildlife, subject to a GDevelop in-world scale and directional test. The current map does not bake them into the terrain image.
- **Enemy_Animations_Set.zip:** skeleton and vampire idle, movement, attack, damage and death strips. Candidate dungeon enemies. Validate facing directions and scale before placing them in the isometric overworld.
- **Monster_Pack_83.zip:** Christmas-themed ghost/human/reindeer content. Reserve for an optional seasonal event; not part of the standard monster ecology.
- **Animated Chests.zip:** candidate animated loot container. Integrate only after frame timing and pixel scale are checked.
- **RF_Catacombs_v1.0.zip** and **2D Pixel Dungeon Asset Pack v2.0.zip:** top-down dungeon art. Do not mix their full environment sheets directly into the isometric overworld. Keep them as references or for a separate compatible dungeon scene if that visual mode is deliberately chosen.
- **DungeonTale.zip**, **Pixel_16_interiors_v2_free.zip**, and **PixelPack_Tiles.zip:** secondary top-down/interior/terrain resources. Use selectively where the perspective and pixel scale match; do not force them into the overworld.

### Asset handling and rights
The user states they own the rights to the supplied resources and authorizes their use in Essencebound. Preserve each pack's included licence and attribution notes anyway. Do not commit or publicly redistribute raw third-party asset archives. Commit only original game-ready derivatives and the project's own metadata once the relevant rights and licence conditions are confirmed.

## GDevelop scene structure

Recommended layers:
- `Ground`: isometric grass, dirt paths, plaza and field ground.
- `Water`: river surface and shoreline.
- `TerrainProps`: rocks, vegetation, logs and resource nodes.
- `Buildings`: building sprites and their static shadows.
- `Actors`: player, NPCs, wildlife and monsters.
- `Occlusion`: foreground canopies and roof/overhang elements.
- `Interactables`: doors, beacon, resource nodes, bridge and dungeon entrance.
- `Effects`: spell, environmental and combat effects.
- `HUD`: Android touch controls, interaction prompt and minimap.

### Movement and collision rules
- Water is non-walkable except at the bridge.
- Building collision should use compact footprints, not the transparent sprite rectangle.
- Doors and service entrances are explicit interaction points.
- Tree collision should normally cover trunks; canopies belong on the occlusion layer.
- The bridge is walkable and is a tactical choke point.
- The System Beacon has an interaction radius; the crystal visual itself should not block the player.
- The System Scar is a gated interaction/transition, not a walk-through background.
- Resource nodes need explicit collision, harvest and respawn state.
- Use a Y-sort or equivalent depth rule for actors and props so characters pass behind/foreground of objects correctly.

### Android camera
- Use a camera dead-zone around the player.
- Clamp the camera to the isometric map bounds.
- Verify touch target sizes and interaction reach at phone resolution.
- Test foreground occlusion and label readability on a small screen.
- Avoid scaling pixel art with non-integer blur; use nearest-neighbour scaling.

## Implementation sequence

1. Import the selected terrain tiles and house sprites as separate GDevelop assets.
2. Rebuild the 36 × 28 isometric ground grid and river.
3. Add bridge deck and verify path continuity.
4. Place buildings and define compact collision footprints/door triggers.
5. Add depth sorting, tree canopy occlusion and player movement.
6. Test the knight animation at final in-world scale, then replace/adapt it for character creation races.
7. Add Guild, inn, infirmary, blacksmith and stable NPC/service interactions.
8. Add resource nodes and persistent harvesting.
9. Add forest wildlife and dungeon enemy animations only after perspective validation.
10. Add the System Scar transition and Android camera/touch tests.

## Known limitations

- No editable GDevelop project was available in this task.
- The map is a flattened visual prototype, not a playable GDevelop scene.
- Collision polygons, navigation, NPC schedules, harvesting, doors, transitions, save/load and multiplayer authority are not implemented.
- Monster animation sheets have not yet been imported or tested in GDevelop.
- The Google Drive links for the Lords Of Pain old-school isometric demo and the additional dungeon pack could not be downloaded because the connected browser automation wallet had insufficient funds. Do not claim those linked packs were inspected or used.
