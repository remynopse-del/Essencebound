# Essence acquisition, boss rewards and progression

## Separate progression axes

Essencebound tracks these independently:
- Dungeon depth: generated floor number; every tenth floor is a boss floor.
- Essence inventory and absorption: a scarce progression path with explicit player choice.
- Attributes: four named attributes are used in HWFWM; their rank/sublevel progression must not be replaced by a generic numeric XP formula.
- Individual abilities: ability rank/mastery is distinct from overall rank and dungeon depth.
- Equipment and crafting: gear, materials, recipes and item quality.
- Terra restoration: settlement development driven by returned resources.
- Knowledge and preparation: maps, monster observations, tactical training and environmental tools.

## Boss-only Essence acquisition

The following are user-confirmed Essencebound design rules:
1. One forced first Essence draw occurs during character creation.
2. Further player Essence offers are created only after defeating a boss on dungeon floors 10, 20, 30, and so on.
3. A boss creates one random Essence offer from the eligible, source-reviewed catalogue.
4. The offer is never automatically absorbed. The player may accept, decline, give it to an eligible island NPC or sell it to a Terra buyer.
5. Ordinary monsters, containers, shops and non-boss quests never grant a new player Essence.
6. Shops cannot sell Essences to players. NPC sale removes the Essence from player circulation; no buy-back route exists.

Accepting an Essence initially stores an Essence item. It does not grant abilities until absorption rules, prerequisites and slot capacity are verified. This prevents a gacha reward from bypassing HWFWM/Scofox/LAW progression rules.

## Essence catalogue and rarity

The first source-indexed candidates are stored in the Terra map JSON. Current notes identify:
- Common: Might.
- Uncommon: Dark, Feast.
- Epic: Rune, Discord.
- Legendary: Sin, Myriad, Dimension.
- Rarity unresolved or descriptive only: Blood, Doom, Renewal, Potent, Vast.

These labels come from current research notes and must be reconciled against exact primary text. The category map is not complete and may change when more chapters are reviewed.

The prototype's 70/20/8/2 Common/Uncommon/Epic/Legendary weights are an **Essencebound original tuning placeholder**. HWFWM does not provide universal random draw percentages. The Magic Society's five-star Awakening Stone convention is a different classification and must not be used as an Essence gacha rarity table.

## HWFWM progression concepts to preserve

- Four attributes: Power, Speed, Spirit and Recovery.
- Essence slots and individual ability records remain distinct.
- Ability ranks/subranks and overall/attribute ranks are tracked separately.
- Ability advancement may have gates tied to attribute rank; do not infer a universal formula from one example.
- Rank advancement/purgation is a significant process, not an ordinary level-up animation.
- Training, mastery, tactical practice and monster-core use are not interchangeable progression currencies.
- Magical saturation and magical density are distinct environmental variables: saturation influences manifestation frequency/quantity; density influences manifestation rank and other magical behaviour.
- Rank disparity, resilience, special abilities, terrain and preparation all matter in encounter difficulty. Do not scale every enemy to the player's level.

These are HWFWM observations and adaptations, not automatically LAW rules. Exact mechanics still require direct chapter-level review.

## Terra services

Terra offers original service locations inspired by the setting's professions and institutions:
- Smith: equipment, repairs and tools.
- Carpenter: timber processing, structures and furniture.
- Alchemist: potions, unguents and reagents.
- Enchanter/Ritualist: magic items and rituals, subject to verified costs and density.
- Tailor/Leatherworker: clothing, armour and bags.
- Cook: meals and preserved supplies.
- Herbalist: medicinal plants and botanical reagents.
- Adventure Society Outpost: expedition records, contracts and monster assessments.
- Magic Society Annex: research, appraisal and education.

These are not claims that the books define Essencebound's exact crafting classes. Recipe effects and costs need direct source support or an approved original design record.

## Progression ledger and LAW gate

The inspected LAW implementation uses append-only progression events and intentionally avoids a generic XP/rank formula. It also uses a fail-closed rule registry: only law_verified + verified + executable=true + approved_for_runtime=true can execute through that registry.

Therefore:
- Keep source ID, revision, chapter/page/section locator and evidence class on each rule.
- Keep book canon, LAW-verified rules, community interpretation, inference and original design separate.
- Do not promote a HWFWM book observation into LAW.
- Do not execute unknown or conflicting rules.
- Record advancement as events (Essence acquired, accepted/declined/gifted/sold, ability awakened, training completed, attribute rank changed, purgation completed, crafting completed, settlement stage advanced).
- No universal XP curve, rank threshold, ability cost or crafting formula is introduced without a verified source.

## Boss source policy

The every-tenth-floor boss schedule is original Essencebound design. Boss species and powers must come from reviewed source records or be labelled as original adaptations. Candidate references currently include the Carnivorous Mandrake family, Sanguine Horror and Night Shrikes; none is yet approved as a boss with assigned rank/powers.
