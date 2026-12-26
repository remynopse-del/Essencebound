# Essencebound — Implementation Roadmap

## Stage 0 — Project safety and baseline

- [ ] Keep the imported GDevelop Top Down RPG example as a recoverable baseline.
- [ ] Save a named Essencebound copy in GDevelop Cloud.
- [x] Open the imported example in the Android browser editor.
- [x] Run the preview on the Android phone.
- [x] User reports movement and visible mobile controls work.
- [ ] Confirm the editor project is saved after the preview test.
- [ ] Record the GDevelop project link/export location when available.

**Gate:** Do not begin destructive template changes until a recoverable copy exists.

## Stage 1 — House interior vertical slice

- [ ] Create a separate scene named `PlayerHouse`.
- [ ] Establish scene dimensions and a consistent angled top-down layout.
- [ ] Add floor, walls, doorway, and room boundaries.
- [ ] Add collision to walls and solid furniture.
- [ ] Place player spawn.
- [ ] Configure camera framing and follow behaviour.
- [ ] Add one interactable NPC.
- [ ] Add dialogue panel and a close/continue interaction.
- [ ] Add a door transition to/from the overworld.
- [ ] Test on the Android phone in portrait and landscape where practical.

**Gate:** Player can enter, explore, collide correctly, talk to the NPC, and leave without getting stuck.

## Stage 2 — Player foundation

- [ ] Select or create an original player sprite set.
- [ ] Configure idle and movement animations for supported directions.
- [ ] Confirm animation facing follows movement.
- [ ] Add interaction range and a clear interaction prompt.
- [ ] Verify touch controls do not obscure important gameplay.

**Gate:** Movement, facing, interaction, and camera remain reliable on the phone.

## Stage 3 — Core RPG data and character creation

- [x] Create and test an engine-agnostic character-creation core against the race/background catalogues.
- [x] Add pre-save character draft validation and automated CI checks.
- [ ] Import `docs/data/races.json`, `backgrounds.json`, and `character.schema.json` into the GDevelop data layer.
- [ ] Build the race/Nature selection screen.
- [ ] Build the Earth background selection screen.
- [ ] Build appearance and character review screens.
- [ ] Calculate attributes from baseline + race allocation + background allocation.
- [ ] Display six racial-gift slots with verified/latent/unknown states.
- [ ] Persist the confirmed character before entering Initialization.
- [ ] Add save/load and schema versioning.

**Gate:** Every enabled race and every background can be selected; totals match the data; all six gift slots display correctly; save/reload preserves the character.

## Stage 4 — Essence and abilities

- [ ] Write a documented Essencebound rules specification.
- [ ] Separate source-supported inspiration from original mechanics.
- [ ] Define boss-only Essence acquisition and reward-claim persistence.
- [ ] Define ability data: name, description, cost, cooldown, targeting, effect.
- [ ] Build one test ability end-to-end.
- [ ] Add ability UI and feedback.
- [ ] Add an ability-specific tutorial after the introductory boss.
- [ ] Test edge cases: insufficient resource, cooldown, scene change, invalid target, reconnect during reward reveal.

**Gate:** One ability can be acquired, displayed, activated, and tested reliably; a boss reward cannot be rerolled by reconnecting.

## Stage 5 — Combat and enemies

- [ ] Add one test enemy.
- [ ] Add health, damage, hit feedback, and defeat state.
- [ ] Add one player ability and one enemy attack.
- [ ] Add combat UI and target readability.
- [ ] Test mobile controls and performance.

**Gate:** A complete small encounter can be played and repeated without soft-locks.

## Stage 6 — Local Wi-Fi multiplayer prototype

- [ ] Build a separate two-phone LAN test scene.
- [ ] Compare THNK/Geckos host-IP networking with other documented options.
- [ ] Test with internet disconnected on the same Wi-Fi network.
- [ ] Test host authority, reconnect, latency, Android permissions, and app pause/resume.
- [ ] Integrate only after the test passes; defer host migration.

**Gate:** Two Android devices can join a local session reliably and the host validates shared outcomes.

## Stage 7 — Content and progression

- [ ] Add progression and rank rules.
- [ ] Add loot and rewards.
- [ ] Add quests and dialogue choices.
- [ ] Expand environments only after the core loop is stable.
- [ ] Add audio and visual effects with clear licences.
- [ ] Continue race-by-race book verification before unlocking incomplete racial gift profiles.

## Stage 8 — Release preparation

- [ ] Complete device testing.
- [ ] Test save/reload and scene transitions.
- [ ] Review licences and attribution.
- [ ] Confirm GDevelop export options and account limits.
- [ ] Produce and install an Android build.
- [ ] Record version, build date, and known issues.

## Test log template

For every milestone, record:

- Device/browser:
- Project version or commit:
- Steps performed:
- Expected result:
- Actual result:
- Pass/fail:
- Screenshot or evidence:
- Follow-up:
