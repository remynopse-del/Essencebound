# Terra and dungeon asset intake — ownership, provenance and compatibility

**Reviewed:** 26 December 2026  
**Project:** Essencebound only  
**Authorization:** The user explicitly confirms they created/own the assets supplied in the two latest Gmail messages with exact subject `R` and the relevant Essencebound Library art, and authorizes their use in this project. Do not pause integration for licence confirmation. Keep original pack names and source provenance in the project manifest.

## Retrieval coverage

- The two latest exact-subject `R` threads contained 64 direct attachments and two Google Drive links.
- 60 direct attachments were retrieved and inspected at archive/image-preview level.
- Four direct attachments could not be retrieved by the current connector: `PP Interiors Pack Free Ver..rar`, `Dungeon Gathering Free Version.rar`, `DungeonTale.unitypackage`, and `isometric tileset.7z`. They remain uninspected; do not claim otherwise.
- The two Drive-linked archives, `(DEMO) Lords Of Pain - Old School Isometric Assets.zip` and `dungeon-pack-free_version.zip`, were identified in the email body but not downloaded in this pass.
- The supplied Guild Refuge JSON remains the authoritative 32×24 top-down source for that settlement. Terra is a separate 80×60 island layout.

## Selected art direction

| Area | Selected sources | Planned use |
|---|---|---|
| Terra overworld | `isometric tileset.zip`, `FL_Houses_Demo_v1.0.zip` | Isometric terrain, water, vegetation, rocks and settlement buildings |
| GUI | `UI Packs.zip` Gold/Paper sheets; `Icons.zip` | Gold/Paper are bitmap-font/glyph and small icon atlases (not ornate panel frames); `Icons.zip` supplies inventory/crafting icon families. Build panel frames with native Godot style boxes until a dedicated frame atlas is selected. |
| Wildlife | `Monster_Pack_21.zip`, `Monster_Pack_Free.zip` | Boar, rabbit and related early wildlife visual candidates |
| Dungeon creatures | `Enemy_Galore_I.zip`, `Monster_Pack_40.zip` | Bat, rat, crab, slime, skeleton, witch-doctor and golem visual candidates |
| Boss visuals | `Bosses_Badger.zip`, `Bosses_Dino_Tri.zip`, `Bosses_Dino_Rex.zip`, `Bosses_Gollux.zip`, `Bosses_Frogger.zip`, `Bosses_Pengu.zip` | Original Essencebound boss adaptations only; artwork does not establish HWFWM canon |
| Props and mounts | `Animated Chests.zip`, `PixelHorse_V1.0.zip` | Treasure interactions and later settlement/mount content |
| Biome backgrounds | Plains, Cave, Dock and Snowy Mountains parallax packs | Separate scene backdrops, not tiles in the isometric terrain atlas |
| Visual references | Selected Essencebound Library character/effect atlases and environment concepts | Composition and style reference; inspect frame grids before selecting runtime families |

Top-down kits such as Small Forest, Medieval Village Exterior, Basic Caves & Dungeons, DungeonTale and Pixel 16 Interiors remain separate scene options. Do not mix their perspective or pixel scale into Terra's isometric overworld without a deliberate conversion test.

## Starter kit and import boundary

The curated private starter kit contains 298 selected files plus its manifest and README. The generated Terra visual map is a composition study using supplied terrain and building sprites; it is not a collision-ready or engine-tested map.

The Gold/Paper atlas inspection confirms 576×480 RGBA sheets containing glyph rows and small interface icons; they are not nine-slice panel/frame textures. The public repository contains the import tool, data, source inventory and instructions—not the raw starter-kit archive or bulk source art. Import the user's private archive locally into `godot/assets/terra/`. The importer records per-file source provenance, byte size and SHA-256 in `ASSET_IMPORT_REPORT.json`.

## Source and gameplay boundaries

- User authorization permits using the supplied art in Essencebound. Provenance is retained for traceability, not as an approval gate.
- Sprite choices do not establish species identity, rank, monster abilities, Essence, or HWFWM canon. Keep all gameplay and lore records source-tagged independently.
- The native Godot TileSet, collision footprints, animation timings, pivots, sorting/occlusion and Android rendering still require implementation and runtime validation.
- Do not publish the private source archive as a standalone asset bundle. Keep the curated archive in the user's private working files and use selected files in the game.
