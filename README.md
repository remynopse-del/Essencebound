# Essencebound

A phone-first 2D fantasy RPG. The active native development track is **Godot 4.7.x + GDScript + GL Compatibility**, with Android as the primary target.

## Current development tracks

- **Native game:** `godot/` — Godot project, mobile-oriented HUD, character profile/creation, Guild Refuge graybox, gathering, and the first Guild Steward dialogue/objective slice.
- **Browser playtests:** `playtest/guild-refuge/` — standalone HTML prototypes for quick iteration and feedback. They are not the native Godot runtime and do not share native save data.
- **Character creation foundation:** PR #1 — existing schema, catalogue and tests remain authoritative.
- **Guild Refuge map foundation:** PR #2 — supplied 32×24 top-down JSON remains the source geography; the 44×36 isometric layout is an alternate projection experiment.
- **Godot foundation:** PR #3 — current native branch and HUD work. All three PRs remain reviewable; do not assume they are merged.

## Latest browser playtest

[**Open Combined Guild Refuge Playtest 0.5**](https://raw.githack.com/remynopse-del/Essencebound/feature/godot-mobile-foundation/playtest/guild-refuge/combined-v05.html)

Includes movement, gathering, Guild Steward dialogue, an optional supply request that requires returning to the Steward to complete, and Character / Inventory / Abilities / Journal / Map panels. Browser state is temporary and resets on reload.

## Dungeon combat playtest

[**Open Dungeon Combat Playtest v0.2**](https://raw.githack.com/remynopse-del/Essencebound/playtest/dungeon-combat-browser-v01/playtest/terra-island/dungeon-combat-v02.html)

A separate playable combat slice with keyboard and touch movement, pursuing enemies, melee attacks, chests, floor-clear gates, every-tenth-floor guardians, optional boss Essence choices, unbanked salvage and extraction to session stores. This is a browser-only mechanics test with original placeholder combat values and geometric art; it is not native Godot combat or HWFWM/LAW canon. See [the manual test checklist](docs/playtests/DUNGEON_COMBAT_V02_CHECKLIST.md); none of its runtime/device checks are marked complete yet.

## Terra island and progression preview

[**Open Terra Island + Procedural Dungeon Playtest v0.1**](https://raw.githack.com/remynopse-del/Essencebound/feature/terra-island-progression/playtest/terra-island/index-v01.html)

Terra is an 80×60 island layout with 33 authored POIs, 20 resource nodes, five restoration stages and an 80×60 procedural dungeon preview. Every tenth dungeon floor has a boss reward offer with accept / decline / gift / sell choices. The preview is a browser-only graybox; its gacha weights and restoration costs are provisional original balance values, and it is not connected to Godot saves.

Design and data records:
- `docs/design/TERRA_ISLAND_AND_RECLAMATION.md`
- `docs/design/ESSENCE_ACQUISITION_AND_PROGRESSION.md`
- `docs/design/HWFWM_PROGRESSION_SOURCE_MAP.md`
- `docs/data/terra_island.layout.json`
- `docs/data/hwfwm_essence_catalogue.json` (147 indexed names; 67 book-locator entries, 80 community-only; 66 gacha candidates)
- `docs/data/hwfwm_boss_candidates.json` (37 monster records, 27 boss-adaptation candidates)
- `docs/data/hwfwm_dungeon_poi_catalogue.json` (23 source-tagged POI archetypes)
- `docs/art/TERRA_ASSET_LICENSE_REVIEW.md`
- `docs/art/ESSENCEBOUND_COMPLETE_ASSET_INTAKE.md` (60 retrieved email attachments, four failed retrievals, two Drive links pending)
- `docs/art/TERRA_ART_IMPORT_GUIDE.md` and `tools/import_terra_art_starter_kit.py`

## Native Terra rendering scene

A separate first-pass isometric Terra scene is available at `godot/scenes/terra_overworld.tscn`. It uses the 80×60 design layout and the supplied 32×32 isometric terrain atlas, with biome dressing, POI labels and keyboard/drag-touch movement. It does not replace the configured Guild Refuge startup scene.

Before opening it, import the private art starter kit:

```bash
python tools/import_terra_art_starter_kit.py --archive /path/to/Essencebound_Terra_Art_Starter_Kit.zip --project-root .
```

Then open `godot/scenes/terra_overworld.tscn` from the Godot editor. The renderer includes restoration-stage building visuals from the supplied house atlas, a first-pass native HUD, one-time gathering from the 20 authored resource nodes, and a persistent manager (`godot/scripts/terra_restoration.gd`) that saves the inventory, gathered-node ledger and restoration stage together. The HUD shows the exact next-stage material costs and triggers restoration. This remains an early scene prototype, not a finished TileSet or full gameplay implementation; The Survivor Outpost unlocks the System Dungeon gate. A persistent expedition manager tracks floors, boss gates, unbanked salvage and extraction back through the Portal of Refuge; deposited expedition IDs prevent duplicate rewards. The combat layer and dungeon map are still pending, so floor completion is currently an integration contract rather than a player action. NPC services, construction placement, building collision and crafting are also pending.

## Run the native project

Open `godot/project.godot` in Godot 4.7.x and run the configured main scene (Guild Refuge). To inspect Terra separately, open `godot/scenes/terra_overworld.tscn`.

## Current limitations

- Native Godot parsing, scene import, runtime, Android touch behaviour and APK export have not yet been verified in this environment.
- The Guild Refuge startup map remains a graybox. The separate Terra scene uses the supplied terrain atlas but is still a first renderer with visual POI markers, no building collisions, and no full gameplay loop.
- The first Guild Steward supply objective is a prototype and is not yet saved across sessions.
- The browser playtest is a separate HTML implementation; it is not evidence that the native Godot project works.
- The supplied top-down map JSON remains authoritative for source geography. Any isometric conversion must preserve and document its points of interest and resource relationships.

## Project principles

1. Build small, reviewable milestones on feature branches.
2. Preserve existing character schema and source catalogues.
3. Keep established design facts distinct from original implementation decisions.
4. Preserve asset licences, attribution and provenance.
5. Provide a browser playtest whenever feasible, and clearly report what was actually tested.
6. Never claim device compatibility or successful runtime tests without evidence.
7. Do not merge pull requests without explicit approval.
