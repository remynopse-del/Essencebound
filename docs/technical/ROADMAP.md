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

## Stage 3 — Core RPG data

- [ ] Define player data structure and variable naming.
- [ ] Add health and resource values.
- [ ] Add attributes and character panel.
- [ ] Add inventory data and a basic inventory screen.
- [ ] Add equipment slots only after inventory data works.
- [ ] Add save/load only after data structures are stable.

**Gate:** Values persist correctly across scene changes and a save/reload test.

## Stage 4 — Essence and abilities

- [ ] Write a documented Essencebound rules specification.
- [ ] Separate source-supported inspiration from original mechanics.
- [ ] Define essence acquisition and combination rules.
- [ ] Define ability data: name, description, cost, cooldown, targeting, effect.
- [ ] Build one test ability end-to-end.
- [ ] Add ability UI and feedback.
- [ ] Test edge cases: insufficient resource, cooldown, scene change, invalid target.

**Gate:** One ability can be acquired, displayed, activated, and tested reliably.

## Stage 5 — Combat and enemies

- [ ] Add one test enemy.
- [ ] Add health, damage, hit feedback, and defeat state.
- [ ] Add one player ability and one enemy attack.
- [ ] Add combat UI and target readability.
- [ ] Test mobile controls and performance.

**Gate:** A complete small encounter can be played and repeated without soft-locks.

## Stage 6 — Content and progression

- [ ] Add progression and rank rules.
- [ ] Add loot and rewards.
- [ ] Add quests and dialogue choices.
- [ ] Expand environments only after the core loop is stable.
- [ ] Add audio and visual effects with clear licences.

## Stage 7 — Release preparation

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
