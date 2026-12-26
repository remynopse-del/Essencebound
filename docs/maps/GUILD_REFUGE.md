# The Guild Refuge — fortified isometric starting region

**Project:** Essencebound  
**Engine target:** Godot 4.7.x (GDScript, GL Compatibility)  
**Platform target:** Android  
**Status:** visual prototype + structured map data; initial native Godot graybox scaffold added in PR #3, not yet Godot-runtime-tested

## Current art direction

The supplied `Essencebound_Guild_Refuge_Map.json` identifies the source concept as a 32×24 top-down map (1536×1152 px, 48 px reference grid) with its own POI and resource coordinates. Preserve that source layout as the settlement-design reference. The 44×36 isometric v2 is a separate projection/art exploration using the 32×32 dimetric terrain tiles from `isometric tileset.zip` and angled settlement buildings from `FL_Houses_Demo_v1.0.zip`; it must not silently replace the source map's geography. Any final isometric conversion should map the original POI/resource relationships deliberately and document coordinate changes.

The v2 map deliberately does **not** use Tiny Blocks in the main settlement. Their glossy voxel cubes are individually isometric, but they clash with the textured terrain and hand-detailed buildings at gameplay scale. Keep them available for a separate voxel-style construction experiment or a deliberately distinct sub-area.

Preview deliverables created in the working session:
- `Essencebound_Guild_Refuge_Isometric_v2.png` — labelled presentation map.
- `Essencebound_Guild_Refuge_Isometric_v2_Raw.png` — clean raw composite.
- `Essencebound_Guild_Refuge_Isometric_v2.layout.json` — complete layout manifest including the tile grid, POIs, resources and collision hints.
- `Essencebound_Enemy_Boss_Asset_Review.png` — monster/boss visual review sheet.

## World premise and map intent

**USER-DEFINED ESSENCEBOUND PREMISE:** The Guild is the only remaining human sanctuary after Initialization. The survivors have not explored beyond its walls. The dense forest immediately outside is the first dangerous region, with low-tier wildlife; danger increases as players travel farther away.

The v2 layout therefore shows:
- A fortified Guild compound with a single guarded east gate.
- The Guild Hall, Wayfarer Inn, Field Infirmary, Blacksmith, Stables, Market Row, Survivor Camp, Community Fields, Old Well and System Beacon.
- A river and guarded crossing beyond the east gate.
- Dense forest beyond the walls, a few low-tier wildlife candidates and nearby gathering resources.
- A faint distant anomaly as visual foreshadowing only; it is not an accessible dungeon entrance.

The starting-zone level 1–2 wildlife band is an **ESSENCEBOUND ORIGINAL implementation target**, not a claim about book canon. The broader world and progression still need their own source/evidence review.

## Grid and projection

- Presentation image: 1800 × 1320 px.
- Raw composite: 1800 × 1280 px.
- Logical grid: 44 columns × 36 rows.
- Source terrain sprite: 32 × 32 px.
- Projection: 2:1 dimetric/isometric; grid step 16 px horizontally and 8 px vertically.
- Origin: (900, 135) px in the raw composite.
- Suggested player spawn: grid (21, 23), inside the walls and south of the System Beacon.

Coordinate conversion:
- `screen_x = origin_x + (column - row) * 16`
- `screen_y = origin_y + (column + row) * 8`

Tile source pattern:
`isometric tileset/separated images/tile_{index:03d}.png`

Repository data files:
- `guild_refuge_v2.layout.json` — POIs, object anchors, resource nodes and integration metadata.
- `guild_refuge_v2.tiles.csv` — 44×36 tile-index grid, one row per logical map row.
- `guild_refuge_v2.blocked.csv` — coarse water/wall blocked-cell hints.

## Points of interest

| Location | Grid | Purpose |
|---|---:|---|
| The Guild Hall | (22, 10) | Sanctuary administration, bounties and quests |
| The Wayfarer Inn | (13, 15) | Rest and social hub |
| Field Infirmary | (30, 15) | Medical aid and recovery |
| Blacksmith | (14, 25) | Equipment repair and crafting |
| Stables | (29, 25) | Future mounts and transport |
| System Beacon | (21, 19) | Initialization focal point |
| Old Well | (18, 20) | Settlement landmark and water source |
| Market Row | (21, 24) | Trade and supplies |
| Survivor Camp | (11, 26) | Temporary shelter and survivor NPCs |
| Community Fields | (12, 24) | Food production and gathering |
| East Gate | (35, 19) | Guarded exit from the sanctuary |
| River Bridge | (41, 19) | Crossing beyond the gate |
| Distant System Scar | (43, 7) | Obscured visual foreshadowing only |

Suggested door/interaction anchors are in the JSON manifest and must be verified against the final sprite placements.

## Resources and wildlife

Resource marker positions:
- Wood: (5, 22), (39, 27)
- Stone: (4, 10), (38, 8)
- Herbs: (4, 27), (38, 31)
- Forage: (6, 17), (38, 22)

These are layout markers, not a completed harvesting system. Harvest duration, tool requirements, respawn, persistence and host authority are still to be designed and tested.

Wildlife visual candidates:
- Boar: `Monster_Pack_21.zip`; suitable as a forest wildlife candidate, but verify scale, facing and animation in Godot.
- Brown rabbit: `Monster_Pack_Free.zip`; ambient wildlife candidate, not hostile by default.

Skeletons, vampires, bats, rats, slimes and other dungeon creatures are reserved for separate encounter/dungeon tests. Do not place high-tier boss sprites near the starting sanctuary.

## Asset decisions

- **Primary terrain:** `isometric tileset.zip`.
- **Primary settlement buildings:** `FL_Houses_Demo_v1.0.zip`.
- **Tiny Blocks:** reviewed, not used in v2's main map due to style mismatch.
- **Player preview:** one frame from `2D HD Character Knight.zip`; temporary scale/facing reference only.
- **Wildlife previews:** boar and rabbit; full animation integration remains outstanding.
- **Chest:** `Animated Chests.zip`; preview frame only, animation not wired.

See `docs/art/EMAIL_ASSET_AUDIT.md` for the complete review of terrain, wildlife, dungeon enemies, bosses, seasonal assets, backgrounds, UI packs and licence/rights notes.

## Godot scene structure

Recommended layers:
- `Ground`: isometric grass, dirt paths, plaza and field ground.
- `Water`: river and shoreline.
- `Walls`: perimeter walls, towers and gate.
- `WorldProps`: trees, rocks, logs and gathering nodes.
- `Buildings`: building sprites and shadows.
- `Interactables`: doors, beacon, resource nodes and bridge trigger.
- `Actors`: player, NPCs and wildlife.
- `Foreground`: canopy/roof occlusion.
- `HUD`: Android controls, interaction prompt and minimap.

### Collision, movement and depth

- Water is blocked except at the bridge; the CSV is a coarse starting hint.
- The perimeter wall blocks movement except at the east gate.
- Building footprints must use compact custom collision polygons, not transparent sprite rectangles.
- Doors are explicit interaction points.
- Tree collision should cover trunks; canopies belong on the foreground/occlusion layer.
- Use Y-sort/depth sorting for actors and props.
- The beacon is interactable but should not block movement.
- The distant scar is not accessible in this starting map.
- Resource nodes need explicit harvest and persistence state.

### Android camera

- Use a player camera dead-zone and clamp to map bounds.
- Test at the phone's actual aspect ratio and minimum supported resolution.
- Keep interaction targets large enough for touch.
- Use nearest-neighbour scaling and avoid sub-pixel shimmer.
- Check roof/canopy occlusion and label/HUD readability on a small screen.

## Implementation order

1. Import the selected isometric terrain tiles and FL Houses sprites into the Godot project.
2. Rebuild the 44×36 ground grid from the tile CSV.
3. Add the river, bridge, perimeter wall, towers and east gate.
4. Place buildings and define their footprints and door triggers.
5. Implement player movement, Y-sort, camera bounds and touch controls.
6. Verify the knight animation at gameplay scale; replace/adapt it for the chosen player race and appearance.
7. Add Guild/inn/infirmary/blacksmith/stable service NPC interactions.
8. Add resource nodes and persistent harvesting.
9. Integrate low-tier wildlife and test their full animations.
10. Build a separate dungeon test scene for skeleton/vampire/Enemy Galore sprites.
11. Add the distant System Scar transition only when progression is ready.
12. Test on Android.

## Browser playtest prototype

A separate browser graybox is available at `playtest/guild-refuge/index-v02.html`. It is a lightweight interaction test, not the Godot runtime or final art. It currently exercises:
- Isometric map rendering and player movement (keyboard and touch-pad controls).
- Basic blocking at the wall perimeter, buildings and river.
- Nearby POI interaction panels.
- One-time collection of wood, stone, herbs and forage with HUD counters.

Live browser preview: https://raw.githack.com/remynopse-del/Essencebound/feature/guild-refuge-map-foundation/playtest/guild-refuge/index-v02.html

Browser checks performed: canvas renders; keyboard movement; touch-pad movement simulation; System Beacon and East Gate interaction panels; resource HUD displays a separate forage counter; the browser harness reported no horizontal overflow in its mobile viewport check. The automated browser harness reported no runtime errors. This is a graybox smoke test only; it does not verify Godot import, Android device performance, or the full 44×36 collision model.

## Known limitations

- No editable GDevelop project was available in this task.
- The map image is a flattened visual prototype; the CSV and JSON are engine-friendly data, not a Godot scene.
- Collision polygons, NPC schedules, harvesting, doors, transitions, save/load and multiplayer authority are not implemented.
- Monster and boss animation sheets have been inspected but not imported or tested in GDevelop.
- The two Google Drive links in the first `R` email have not yet been retrieved; their assets and licence terms remain unknown.
\n\n## Native Godot foundation\n\nThe first Godot 4.7.x scaffold is in `godot/` on [PR #3](https://github.com/remynopse-del/Essencebound/pull/3). It contains a graybox scene, basic movement, approximate collision, POI interactions, gathering counters and first-pass touch input. It has not yet been opened or run in Godot; do not treat it as runtime-verified. The browser build is a separate HTML smoke-test prototype and does not test the GDScript project.\n