# Terra and dungeon asset intake — licence and compatibility review

Checked the two latest Gmail messages with exact subject R on 26 Dec 2026 and the Essencebound Library map references. The attached map JSON and annotated map image are used as source references; the new Terra layout is a separate, larger island map.

## Reviewed archives

| Asset | Visual/technical fit | Embedded terms | Decision |
|---|---|---|---|
| FL_Houses_Demo_v1.0.zip | Isometric-style exterior houses and interior sheets; suitable for later Terra settlement buildings after tile-scale checks | Commercial/personal use and modification allowed; standalone resale/redistribution prohibited; credit appreciated | Approved for in-game use; do not commit or redistribute the raw pack in the public source repo |
| RF_Catacombs_v1.0.zip | 2D dungeon props, traps, candles and animated objects; suitable as a separate dungeon/interior scene | Public licence allows personal/commercial use and editing; asset pack cannot be resold; credit optional | Approved for in-game use in a compatible 2D scene; keep source pack out of public repo |
| basic caves and dungeons 32x32 standard - v1.0.zip | Top-down 32px cave/dungeon tile sheets; useful for a separate top-down dungeon scene, not the isometric Terra overworld | Commercial/non-commercial use and edits allowed; no redistribution/resale; creator asks for credit | Approved for in-game use in a separate 32px top-down scene; include attribution in game credits |
| isometric tileset.zip | Small separated isometric terrain tiles; visually compatible with the map direction | No licence file found inside archive | Hold from integration until the source licence/terms are confirmed |
| Small Forest Asset Pack.zip | Small top-down forest props; perspective and scale do not match the isometric overworld | No licence file found inside archive | Hold; do not integrate until licence and a compatible scene are confirmed |
| Enemy_Animations_Set.zip | Skeleton and vampire sprite-sheet animations; useful dungeon candidates | No licence file found inside archive | Hold from integration until licence terms are confirmed |
| 2D Pixel Dungeon Asset Pack v2.0.zip | Top-down purple dungeon tiles and character/monster sheets; distinct art direction from Terra | No licence file found inside archive | Reserve for a separate experiment; do not integrate until licence and art direction are approved |
| Dungeon Gathering Free Version.rar | Archive not inspected in this pass | Not verified | Hold |
| Pixel_16_interiors_v2_free.zip | 16px interior art; likely separate scale | Not verified in this pass | Hold |

## Email links

The newest R email body also contains two Google Drive links labelled “Lords Of Pain - Old School Isometric Assets.zip” and “dungeon-pack-free_version.zip”. No connected Google Drive file action was available in this pass, so those linked archives were not downloaded or inspected. Do not claim they were used.

## Updated user authorization — 26 Dec 2026

The user states they are the creator/owner of all supplied assets and explicitly authorizes using any of them in Essencebound. Proceed with in-game integration without asking for additional licence confirmation. Preserve source pack names and provenance in the asset manifest. Keep the project repository focused on selected game-ready exports rather than indiscriminately copying every source archive.

## Public repository handling

- Do not commit original asset packs or raw atlases to the public GitHub repository.
- The browser preview uses procedural graybox geometry and contains no embedded third-party sprites.
- The Terra layout and POI data are authored original project data, informed by the supplied annotated map and asset compatibility review.
- Once a pack is approved, use extracted sprites only in the actual game build or a private asset store as permitted by its licence; keep creator attribution where requested.
