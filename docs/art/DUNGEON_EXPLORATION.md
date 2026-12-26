# Native dungeon exploration slice

## Source assets

The dungeon slice uses the user's supplied **2D Pixel Dungeon Asset Pack v2.0** from the two latest Gmail messages with exact subject `R` (26 Dec 2026). The selected pack is deliberately kept outside the public repository as binary art. Install the local kit with:

```bash
python tools/import_dungeon_art_starter_kit.py /path/to/Essencebound_Dungeon_Art_Starter_Kit.zip
```

The importer verifies every included file against its SHA-256 manifest before writing to `godot/assets/dungeon/pixel_dungeon/`. It rejects path traversal, unmanifested entries and duplicate destinations. See the kit README for provenance and rights notes.

## Scene

- `godot/scenes/dungeon_expedition.tscn` is a separate native dungeon scene.
- Terra's System Dungeon Gate starts a new expedition or resumes an active one.
- The first exploration slice generates connected rooms and corridors on a 40×28 grid.
- Player movement supports keyboard and on-screen directional controls. Adjacent enemies can be attacked; skeleton idle frames animate.
- A floor only completes after its enemies are defeated. Every tenth floor has a guardian placeholder and requires the boss-victory flag before the expedition manager accepts the clear.
- The HUD displays floor, vitality and unbanked salvage. Returning to Terra preserves the run; interacting with the Portal of Refuge deposits salvage.
- The dungeon uses the supplied pack's 16×16 dungeon atlas enlarged to 32×32 logical cells. Nearest-neighbour filtering is expected.

## Source authority and limitations

- Art: user-supplied visual assets; art does not establish creature lore.
- Boss cadence: ESSENCEBOUND ORIGINAL, every ten floors.
- Dungeon rooms, basic combat, guardian placeholder and salvage are ESSENCEBOUND ORIGINAL prototype systems.
- Skeleton sprite use is a visual placeholder, not a statement that a particular HWFWM creature appears on a given floor.
- No Essence is awarded by ordinary monsters, treasure, or this dungeon salvage loop.
- No book-canon creature powers, Essence abilities, skill effects or rarity rules are invented here.

This is a first playable gameplay slice, not a completed dungeon system. Procedural room variety, collision polish, line-of-sight/fog-of-war, loot containers, traps, environmental hazards, ranged combat, richer monster AI, animations for attack/death, boss-specific art and encounter source verification remain future work. Godot import/parser/runtime, Android touch and APK export have not been run in this environment.
