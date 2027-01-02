# Dungeon Combat Browser Playtest v0.2

**Status:** Implemented on the browser-playtest branch; runtime and Android validation pending.
**Classification:** Original Essencebound prototype rules. No combat statistic, damage value, enemy behaviour, drop amount or boss ability in this test is claimed as HWFWM canon or LAW/Scofox-authoritative.

## Included in this slice

- Seeded, connected room layout for each floor.
- Keyboard and on-screen directional movement.
- Basic enemy pursuit and melee attacks.
- Player health and defeat state.
- Chests that award ordinary materials and Spirit Coins.
- Floor-clear gate that opens only after all enemies are defeated.
- Guardian on every tenth floor.
- Optional boss Essence decision: accept, decline, gift or sell.
- Unbanked expedition salvage; extraction deposits it into the current browser session's Terra stores.
- Restart after defeat.

## Manual test checklist

- [ ] Open the page on desktop and Android Chrome.
- [ ] Confirm the room layout renders and the player starts inside the first room.
- [ ] Move with WASD and arrow keys.
- [ ] Move with each on-screen direction control on a touch device.
- [ ] Confirm enemies pursue the player and stop at room boundaries.
- [ ] Attack from within range; confirm an out-of-range attack does not damage an enemy.
- [ ] Take enemy damage and confirm health decreases.
- [ ] Open each chest once; confirm the materials and coins increase once only.
- [ ] Defeat all enemies; confirm the descent gate unlocks only after the final enemy is defeated.
- [ ] Descend and confirm the floor number increases and a new seeded layout appears.
- [ ] Test a boss floor (floor ten): confirm the guardian is stronger and the descent gate remains locked until its reward choice is resolved.
- [ ] Test all four boss reward choices.
- [ ] Extract with salvage and confirm it moves into Terra's banked session totals.
- [ ] Confirm extraction resets the expedition to floor one and clears unbanked salvage.
- [ ] Confirm defeat discards unbanked salvage and restart returns to floor one.
- [ ] Reload the page and confirm the prototype's session-only state resets as documented.

## Known limitations

- Browser-only prototype; not connected to the native Godot project or its save system.
- Geometric placeholder art; no supplied sprite packs have been imported into this scene.
- Combat values and loot quantities are provisional original test values.
- Enemy movement uses simple pursuit, not full pathfinding or tactical AI.
- No abilities, equipment, status effects, healing, ranged combat, party play, multiplayer or persistent save.
- The sample boss Essence list is illustrative and is not the full source-verified catalogue.
- Gift eligibility is simplified; the test does not yet model named NPC relationships or buyer inventories.
- No browser automation, real-device, Godot runtime or Android APK validation has been performed yet.

## Next implementation gate

Run the checklist in a real browser, fix control/combat defects, then design a deterministic encounter/action resolver and connect it to the native Godot expedition manager. Preserve the rule boundary: only an actual encounter victory may clear a boss floor; never expose a simulated victory button as a production mechanic.
