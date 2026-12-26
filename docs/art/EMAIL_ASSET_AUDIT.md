# Essencebound — latest Gmail asset audit

**Source:** the user's two latest Gmail messages, both with exact subject `R`, dated 26 December 2026.  
**Scope:** Essencebound only. The assets are not to be mixed into Shattered System Dungeon, PROJECT SYSTEM or other projects.

## Selected for the current isometric direction

| Resource | What it contains | Decision |
|---|---|---|
| `isometric tileset.zip` | 32×32 isometric terrain sprites: grass, dirt, vegetation, logs, rocks and water forms | **Primary overworld terrain** |
| `FL_Houses_Demo_v1.0.zip` | Angled house/building sprites and interior components | **Primary settlement buildings**; included licence permits commercial/personal use and modifications, but not resale of the pack |
| `Tiny Blocks_1.0.zip` | 48 isometric 18×18 block tiles | **Secondary construction kit** for market stalls, camp details, small sheds and props; README says commercial use requires the paid commercial licence |
| `2D HD Character Knight.zip` | 8-direction character animation sheets, including idle and multiple combat/movement actions | **Temporary player animation base/reference**; the preview uses one idle frame and should be adapted/replaced for the selected race and appearance |

## Monster and animation candidates

| Resource | Contents | Fit / use |
|---|---|---|
| `Monster_Pack_21.zip` | Boar, pig and piglet with idle/movement/attack spritesheets | One boar idle frame is included at the forest edge in the map preview. The complete boar/pig animation sets are good candidates for early wildlife; check frame mapping, shadows and in-world scale in GDevelop before shipping. |
| `Enemy_Animations_Set.zip` | Skeleton 1, Skeleton 2 and vampire idle, movement, attack, take-damage and death strips | Strong dungeon enemy candidates. The strips are 32px high and need frame/orientation validation for the isometric camera. |
| `Animated Chests.zip` | Animated chest spritesheet and GIF preview | A closed chest frame is included near the Guild-to-plaza route. Implement the full open/close animation and interaction in GDevelop. |
| `Monster_Pack_83.zip` | Christmas ghost/human/reindeer content | Seasonal event content only, not normal world ecology. |

## Other dungeon/interior packs

- `RF_Catacombs_v1.0.zip`: Szadi Art catacomb walls, floors, torches, candles and animated spikes. Its supplied public licence allows commercial/personal use and editing, but prohibits reselling the pack. It is top-down and should not be dropped directly into the isometric overworld.
- `2D Pixel Dungeon Asset Pack v2.0.zip`: 16px-style top-down dungeon tiles, traps, items and monster/character animations. Keep for a separate compatible dungeon scene or reference; do not mix the complete environment with the isometric world.
- `DungeonTale.zip`: top-down hero, torch, spikes, coin and effects. Selective use only after perspective/scale checks.
- `Pixel_16_interiors_v2_free.zip`: 16px interior tiles/items; use only where the scene style supports it.
- `PixelPack_Tiles.zip`: 32px terrain themes (fire/lava, earth/wood, grass, water/ice, stone/metal, alien). Useful palette references or separate biomes, but perspective compatibility needs testing.

## Not yet inspected / retrieval blocked

The first `R` email also links to:
- `(DEMO) Lords Of Pain - Old School Isometric Assets.zip`
- `dungeon-pack-free_version.zip`

Those are Google Drive links rather than Gmail attachments. The page fetch required Google sign-in and the connected browser automation could not start because its wallet balance was below zero. These two linked packs have **not** been downloaded, inspected or used. Resume retrieval after the wallet is topped up; do not claim their contents or licence terms.

## Licence and redistribution handling

The user states they own the rights to the supplied assets and authorizes their use in Essencebound. Still retain each included licence/readme and preserve attribution where requested or appreciated. Do not commit raw third-party archives or redistribute them as standalone packs. Only include selected original game-ready derivatives in the public repository after the applicable licence/rights check.

Specific licence notes observed:
- **FL Houses:** commercial and personal use plus modification allowed; resale of the pack/derivatives as an asset pack prohibited; credit appreciated, not required.
- **Tiny Blocks:** personal use free; commercial use requires the paid commercial licence stated in its README; modifications allowed, but no redistribution/resale.
- **RF Catacombs:** public-domain/free commercial and personal use, editing allowed; do not resell the pack; credit appreciated.
- Some other archives contained no licence/readme file. The user's rights statement is recorded, but do not invent missing creator terms.

## Integration status

- The isometric map prototype uses the terrain tiles, FL Houses building sprites, Tiny Blocks props, a knight idle frame, a boar idle frame and a chest frame.
- Skeleton/vampire animations have been audited but are not yet integrated into a GDevelop scene.
- No editable GDevelop project was available, so no engine import, animation playback, collision, APK or Android runtime test is claimed.
