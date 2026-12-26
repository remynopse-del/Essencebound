# Terra — Island Sanctuary, Dungeon and Restoration Design

**Status:** User-directed design foundation.  
**Classification:** Essencebound original design with source-tagged HWFWM references and LAW/Scofox verification gates.

## World premise

After Earth's Integration, most of Earth becomes uninhabitable through environmental transformation and monster manifestations. The System preserves one island: **Terra**. It opens a portal that allows surviving humans to reach the island and begin again. The System's protection creates a place to rest, recover, trade, train and rebuild, but it does not instantly create a functioning town.

Terra starts barren. The Portal of Refuge, System Beacon, First Landing Camp and Clearwater Spring are the only active infrastructure. Everything else begins as a ruin, wild site, damaged structure or construction plot. The Guild Hall and its services are built over time as players return from dungeon expeditions with usable resources.

This revises the earlier Guild Refuge premise: the Guild is no longer the only surviving human sanctuary on Earth. **Terra is the one System-preserved island sanctuary; the Guild becomes its developing central settlement.**

## Terra island map

- Logical map: **80 × 60 isometric tiles (4,800 cells)**, about 3.03× the tile area of the previous 44 × 36 Guild Refuge experiment.
- Projection: 2:1 dimetric/isometric, based on the supplied isometric terrain direction.
- Six regions: Northwood, Crown Ridge, Greenheart, Mire Coast, Southreach and the Broken Crown ruins.
- 33 authored POIs include the portal, beacon, camp, water source, settlement sites, crafting stations, training, research institutions, dungeon gate, ruins, caves, dock and watchtower.
- 20 authored resource nodes cover wood, stone, fibre, herbs, food and ore.
- POIs have explicit initial states and restoration unlock stages. The map can show future locations without pretending buildings already exist.

The prior supplied Guild Refuge map is retained as a later central-settlement layout reference; it is not treated as Terra's entire island map. Its source geography and POI relationships remain preserved.

## Restoration loop

1. Arrive through the Portal of Refuge.
2. Secure water, temporary shelter and basic food.
3. Explore Terra's surface and open the System Dungeon.
4. Clear dungeon floors, collect materials, monster parts, monster cores and spirit coins.
5. Return through the portal and contribute supplies to construction projects.
6. Restore the Guild Hall, market, inn, infirmary and first crafting stations.
7. Unlock specialist crafters, training, research, institutions, transport and stronger defences.
8. Expand the island's usable area and expedition support as restoration stages advance.

Restoration costs in the map JSON are **provisional Essencebound balance values**, not HWFWM or LAW rules. They remain configurable and need pacing tests.

## Services and crafting professions

The planned service network includes a Smith, Carpenter, Alchemist, Enchanter/Ritualist, Tailor/Leatherworker, Cook and Herbalist. These are **Essencebound profession roles**, not claims that HWFWM provides this exact player-class list. Recipes, materials and outputs must be backed by source-verified rules or separately approved original designs.

The island market buys ordinary salvage and crafted goods. It may buy an Essence from a player, but does not resell Essences to players. This keeps the boss-only player-acquisition rule intact.

## Progression services on Terra

- Attribute conditioning and practice.
- Ability training and mastery, with no invented use-to-XP formula.
- Awakening Stone services only where exact requirements and effects are verified.
- Rank advancement/purgation only when prerequisites, risks and sequence are sourced.
- Equipment crafting, repair and enhancement.
- Ritual and magic-item services subject to materials and magical-density requirements.
- Tactical training, monster research, maps and expedition preparation.

HWFWM distinguishes attributes, individual ability ranks, overall rank, Essences and magical resources. These must not be collapsed into one generic character-level or XP bar. Dungeon floor number is its own progression axis.

## Procedural dungeon map expansion

Each dungeon floor targets an **80 × 60** logical map and 12–18 POIs. Room/corridor generation is seed-stable, but authored constraints ensure routes, optional discoveries and floor progression remain readable.

POI families include entrances/exits, safe rooms, monster nests/lairs, resource veins, herb patches, monster-core caches, spirit-coin caches, ritual sites, magical-density anomalies, saturation surges, archives, hidden vaults, trap/puzzle rooms, faction camps, rescue events, merchant encounters, boss gates and boss arenas. The expanded 23-entry source-tagged POI catalogue adds Adventure Society jobs halls, Magic Society living documents, Mirage Chambers, astral apertures, proto-astral pockets, transformation zones, genesis-space territories, skill-book archives, Awakening Stone caches, quintessence deposits and more.

Every tenth floor (10, 20, 30, ...) guarantees a boss arena and one floor boss. This is an **Essencebound original schedule**. Bosses are selected from a source-tagged candidate pool. Book creatures can inspire or supply a species reference, but any boss variant, new ability, rank, arena mechanic or loot rule is marked as an adaptation unless the exact source establishes it.

Initial HWFWM creature candidates for later review include the Carnivorous Mandrake family, the Sanguine Horror and Night Shrikes. They are not yet approved as boss encounters, and no unverified rank or ability is assigned. User-supplied boss art packs are visual candidates only; an asset filename never establishes lore or mechanics.

## Native dungeon expedition bridge — prototype

The native Terra scene now connects the restored System Dungeon Gate to a persistent expedition state manager. The gate unlocks at Survivor Outpost (restoration stage 1). An expedition records its ID, current floor, cleared-floor ledger, boss victories and unbanked salvage. The Portal of Refuge is the extraction point; salvage is deposited into Terra's persistent stores, and Terra keeps an expedition receipt ledger so a retried extraction cannot duplicate the same rewards.

- Every tenth floor is a boss floor in this Essencebound design. The manager refuses to mark one cleared unless the encounter layer reports a boss victory.
- The manager does not create or simulate combat, choose a canonical creature, or award an Essence. Boss-floor completion is only a gate for future combat integration.
- Prototype salvage bands are original GAME_DESIGN balance values. Early floors return common settlement supplies; deeper floors add ore; scheduled boss floors add monster cores. These are not HWFWM or LAW drop tables.
- Salvage remains unbanked until extraction. Abandoning an expedition discards it.
- Floor completion and reward transfer have persistence/duplicate-receipt protections. The combat layer must call `complete_current_floor()` only after a genuine encounter/floor-clear event and pass `boss_defeated=true` only after the scheduled boss is defeated.
- Prototype depth is capped at floor 100 pending pacing and performance tests.

This bridge makes the Terra supply economy's dungeon dependency explicit, but it is not yet a playable dungeon. A native dungeon map, procedural room generator, encounter simulation, combat, death/retreat rules, floor-clear interaction and actual dungeon artwork remain future milestones.

## Art/resource intake

The two most recent Gmail messages with exact subject R were checked. The earlier message contains the annotated Guild Refuge map, its JSON and map pack. The newer message contains dungeon, interior, enemy-animation and forest assets.

Current direction:
- FL Houses Demo is approved for in-game commercial use by its embedded licence (no standalone resale; credit appreciated).
- RF Catacombs is approved for commercial use in a compatible dungeon/interior scene (no standalone resale; credit optional).
- Basic Caves and Dungeons 32px is approved for a separate top-down dungeon scene (no redistribution; creator requests credit).
- The isometric tileset, Small Forest Asset Pack, Enemy Animations Set and 2D Pixel Dungeon pack have no embedded licence file in the inspected archives; hold them from integration until terms are confirmed. The top-down forest and dungeon art also remain separate from the isometric overworld until projection/scale is validated.
- Dungeon Gathering RAR and Pixel 16 interiors were not fully reviewed; hold.
- The newest R email contains two Google Drive links for Old School Isometric Assets and a dungeon pack; these were not downloaded because no connected Drive file action was available.
- The browser preview uses procedural graybox shapes only. No third-party sprite files or raw asset packs were committed to the public repo.
- Preserve included licences and attribution; do not redistribute raw asset packs.

## Source boundaries

### HWFWM book canon / direct observations
Current indexed Essence candidates include Might (Common), Dark (Uncommon), Feast (Uncommon), Rune (Epic), Discord (Epic), Sin (Legendary), Myriad (Legendary), Dimension (Legendary), plus Blood, Doom, Renewal, Potent and Vast where rarity mapping remains unresolved. Source locators are recorded in the JSON.

The available HWFWM research compendium is explicitly a draft and its book-attested Essence catalogue is not the full Magic Society living document. The current index has 147 names: 67 with book locators and 80 community-index-only candidates. The 66 gacha candidates are book-attested names with a known rarity field; some rarity labels remain community-derived and need direct-text review. See docs/data/hwfwm_essence_catalogue.json.

### Scofox / LAW
The inspected LAW-Dungeon M27 registry executes only law_verified + verified + executable=true + approved_for_runtime=true. Its progression ledger records append-only events and deliberately contains no generic XP or rank formula. The repository has one Dark Essence-related Book 1 observation for Midnight Eyes, but its effects are unverified and it is reference-only.

The repository inspection did **not** locate a complete LAW codex. PROJECT-SYSTEM's separate import layer permits original game_design rules only after review and explicit approval; book_canon and inference remain reference-only. Therefore no detailed Essence, boss, rank threshold, ability, crafting recipe or numerical progression rule is claimed LAW-verified here. No complete Scofox Essence catalogue was located. Book canon and community material remain separate from LAW.

### Original game design
Terra, its protection/portal, barren-start premise, restoration stages, POI layout, dungeon floor dimensions, every-tenth-floor boss schedule, optional boss Essence offer, NPC gift/sale choices and provisional gacha weights are Essencebound design decisions.

## Boss Essence offer

- The first Essence remains the one-time forced starting draw.
- No normal monster, chest, merchant, quest or non-boss event grants a new player Essence.
- A defeated boss on floors divisible by ten creates one random Essence offer.
- The offer is an item/choice, not automatic absorption.
- The player can accept it into inventory, decline it, gift it to an eligible Terra NPC or sell it to an island buyer.
- Vendors do not sell Essences to players; an Essence sold to an NPC cannot be bought back by the player.
- Absorption, number of slots, Confluence formation, awakening and ability unlocks are blocked behind exact source verification. An accepted item does not grant unverified abilities.

The current prototype uses Common 70%, Uncommon 20%, Rare 8%, Epic 1.5% and Legendary 0.5% as **provisional original balance weights only**. The research registry currently indexes 147 Essence names (67 book-locator entries, 80 community-only); 66 book-attested names with known rarity are gacha candidates, although some rarity labels remain community-derived pending direct-text review. The books do not provide universal gacha percentages. These weights are not canon, not LAW and not final balance. The five-star Awakening Stone convention must not be confused with Essence rarity.

## Next research and implementation gates

1. Complete the HWFWM Essence/ability catalogue with exact book/chapter locators and contradictions.
2. Locate and inspect the actual Scofox/LAW Essence, rank, boss, crafting and progression sources; keep unknown rules blocked.
3. Validate the map JSON and browser playtest; import approved art into Godot only after asset/licence and perspective checks.
4. Implement persistent Terra restoration, dungeon seed/floor state, boss schedule and reward-choice history.
5. Add a deterministic rules registry and append-only progression events. Do not add generic XP or invented rank thresholds.
6. Add native Godot scenes and Android tests after the browser design is reviewed.
