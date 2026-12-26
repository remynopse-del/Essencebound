# Essence acquisition and book-inspired progression

## Source authority

This design uses four separate evidence classes:
1. **HWFWM book canon:** facts indexed to book/chapter/line by the WAGEDATWAR compendium. The compendium labels its material Draft; primary book text wins if there is a conflict.
2. **Scofox / PROJECT-SYSTEM:** the user's system rules. The inspected repository provides an evidence-gated import model but no complete Essence catalogue was located.
3. **LAW:** the separate LAW-Dungeon rule system. Its M27 runtime registry permits execution only for records marked law_verified, verified, executable and approved_for_runtime. The inspected repository contains one Dark Essence-related Book 1 observation for Midnight Eyes, with effects unverified and execution disabled; it does not contain a complete LAW Essence catalogue.
4. **Essencebound original design:** Terra, the barren-start refuge, the every-tenth-floor boss cadence, boss-only random primary Essence offers, player choice and restoration costs.

Do not silently promote book observations, community index values or inference into LAW-verified rules. The PROJECT-SYSTEM import layer can activate original game_design rules only after human review and explicit approval; book_canon and inference remain reference-only there.

## Research catalogue

The source-indexed catalogue is stored in docs/data/hwfwm_essence_catalogue.json:
- 147 named Essence entries currently indexed.
- 67 have a book-text locator in the source table.
- 80 are community-index-only and are not eligible for runtime gacha.
- 66 book-attested names have a rarity field for the prototype candidate pool. For some, the rarity label comes from the community index rather than a direct rarity statement in the book; those entries remain marked for direct-text review.
- 32 Confluence references are recorded separately. Some have incomplete recipes or are planned/rejected examples, so the catalogue preserves those statuses.

This is not the full Magic Society living document. The source compendium explicitly says its book-attested catalogue is not the complete list of Essences in the world. The 147-entry index is the best current research register, not a claim of completeness.

### Rarity

The source notes use Common, Uncommon, Rare, Epic and Legendary terminology. Direct book-text rarity notes currently support:
- Common: Might, Shield, Magic and the named animal Essences Bear, Wolf, Snake and Rat.
- Uncommon: Growth and Life.
- Rare: Gathering.
- Epic: Rune and Renewal (Renewal is described as second-highest).
- Legendary: Sin (described as the rarest category).
- Wing is described as highly sought-after/much rarer; Vast is among the highest-rarity Essences. Their exact tier mapping is still taken from the community index and remains marked accordingly.

Other rarity labels are kept with their provenance. Rarity is a scarcity/availability signal, not a direct power multiplier. Awakening Stone rarity is especially explicit: a rarer stone narrows ability specificity; it does not simply grant a stronger ability.

## HWFWM Essence structure

The following mechanics are book-derived and must remain distinct from Essencebound's boss gacha:

- A character has three primary Essences. When the third is absorbed, a fourth, derived Confluence Essence manifests from the three already absorbed.
- A Confluence is not found loose, bought or traded. The System offers it once; the character may claim or reject it. A rejected Confluence is not available again.
- The Confluence is not a boss-gacha item. It is a separate, deterministic/combination-derived progression event.
- Each Essence provides five ability slots: one ability is awakened on absorption and four are initially unawakened. A complete four-Essence set represents twenty abilities.
- An Awakening Stone awakens one unawakened Essence ability. The stone's theme steers the ability; the held Essences and already-awakened abilities influence the result.
- Each Essence bonds to one of four attributes: Power, Speed, Spirit and Recovery. Mastering the abilities associated with an Essence advances its linked attribute.
- Ability rank, attribute rank and overall rank are separate values. Ability ranks gain effects by rank; some abilities cannot advance until all attributes reach the required rank.
- The early-series rank ladder is Normal, Iron, Bronze, Silver, Gold and Diamond. Four Essences complete the set and produce Iron rank.
- A character cannot properly progress toward Bronze until all Essence abilities have been awakened. Do not replace this with a generic XP threshold.
- Once an Essence is absorbed, it cannot be relinquished or replaced.
- The Magic Society's living document records known Essence combinations and restricted Essences. Terra's Magic Society Annex is an original adaptation of that institution.

The books later describe changes to Confluence behaviour after the Cosmic Throne restoration. Do not silently apply late-series combination changes to the starting game. Treat that as a late-game rules phase if the project timeline reaches it.

## Essencebound boss-only gacha adaptation

User-confirmed original rules:
1. The character receives one forced first primary Essence draw during creation.
2. Further primary Essence items are offered only after defeating a boss on dungeon floors 10, 20, 30, and so on.
3. Each boss victory creates one random offer from the book-attested catalogue entries with a known rarity.
4. The player chooses: accept the item, decline it, gift it to an eligible Terra NPC, or sell it to a Terra buyer.
5. Accepting stores an unabsorbed Essence item. It does not automatically absorb it or grant abilities.
6. Ordinary monsters, chests, shops and non-boss quests never grant a new player primary Essence.
7. Terra shops do not sell Essences to players. An Essence sold to an NPC is removed from player circulation and cannot be bought back.
8. The three-primary-plus-Confluence structure still applies. The Confluence event is the one book-derived exception to the boss-only primary Essence gacha; it is generated by the third absorbed Essence, not dropped by a boss.

If the player already has all three primary Essences and the Confluence, a later boss offer can still be accepted as an inventory item, gifted or sold, but cannot bypass the verified absorption/slot rules.

### Prototype gacha weights

The current browser prototype uses:
- Common: 70%
- Uncommon: 20%
- Rare: 8%
- Epic: 1.5%
- Legendary: 0.5%

These are provisional Essencebound balance values only. The books do not provide universal random gacha odds. The game must not claim these percentages are HWFWM or LAW rules.

## Other progression systems

### Awakening Stones
A stone awakens one unawakened Essence ability. Stones may be found, bought, auctioned or given as rewards. Their themes shape the ability pool. Higher rarity makes the result more specific, not automatically more powerful. A person can have only one aura ability under the book rule; a second aura attempt does not work without a special exception.

### Training, ability mastery and ranks
Training is not passive XP accumulation. The books describe conditioning attributes, fighting real danger, meditation and consolidating experience. Skill books can impart technique and knowledge, but do not supply understanding, judgement or actual combat mastery. Training services on Terra must provide practice, preparation and feedback rather than a generic XP button.

### Monster cores
Monster cores are both crafting materials and an easier advancement route. A core gives a small amount of ability progress, but each use reduces the potential of the training-based route; the cost compounds. The amount required rises with rank. This must be represented as a meaningful trade-off, not free XP or an infinitely efficient currency.

### Magic, rituals and crafting
Ritual magic is learned external magic, not an Essence ability and not limited to Essence users. It draws on ambient magic and concentrated sources such as quintessence or spirit coins. Ritual circles must be adjusted to local ambient conditions. Formations are permanent/semi-permanent ritual effects; arrays layer formations. Alchemy, magical craftsmanship, ritual work and artifice share foundations but remain distinct applications.

Terra's Smith, Carpenter, Alchemist, Enchanter/Ritualist, Tailor/Leatherworker, Cook and Herbalist are Essencebound NPC professions inspired by the books' crafts and institutions. They are not claimed to be a canonical player-class list. Recipes and item effects need source records or explicit original-design approval.

### Monster ecology and environment
- Monsters manifest from magic and dissolve back into it if not killed first; animals that are not monsters do not dissolve.
- Monsters and Essence users share rank categories, but monsters do not use Essences.
- Monster rank is a function of magical density, not player level. Rank disparity suppresses lower ranks.
- Magical saturation and magical density are distinct world variables. Saturation changes manifestation frequency and can lead to pack behaviour; density governs the rank distribution and magical conditions.
- Monsters become more aggressive near the end of their unstable lifespan. Species-specific behaviour, group patterns, lairs and terrain matter.
- Ordinary monster loot can include cores, spirit coins, materials and occasionally Awakening Stones. Essencebound overrides ordinary Essence drops: only the boss gacha can create a new player primary Essence.

## Terra progression services

Terra supports:
- Attribute conditioning and practice at the Training Ground.
- Mirage Chamber-style practice, with available training rank constrained by local magical density.
- Awakening Stone appraisal and ability awakening at the Magic Society Annex/Awakening Hall.
- Skill-book study with preparation and post-study consolidation.
- Monster-core advancement with its permanent training-potential trade-off.
- Ritual and formation training, requiring ambient magic calibration and appropriate materials.
- Equipment, alchemy, consumables and crafting.
- Adventure Society contracts, monster records, maps and expedition preparation.
- Healing, rest, food and recovery.
- Settlement restoration using returned wood, stone, fibre, food, herbs, ore, monster cores, spirit coins and other dungeon salvage.

## Boss and POI research

- 37 monster records from the book-derived bestiary have been added to docs/data/hwfwm_boss_candidates.json; 27 are marked as boss-adaptation candidates. The species/ranks/behaviours are source references; the boss forms and every-ten-floor schedule are Essencebound original.
- The boss list includes source-ranked candidates such as Trap Weaver (Iron), Marsh Hydra (Bronze), Blood Weaver (Silver), Springclaw Gorilla (Gold), Spider Mole (Gold), Smoke Dragon (Diamond), plus special constructs and apocalypse-beast references.
- Nightmare Hags are astral trial entities that cannot directly harm people in their nonphysical trial setting; do not use as ordinary physical bosses.
- World Engineers and Clockwork Kings are constructs, not ordinary spawned monsters.
- 23 book-inspired dungeon POI archetypes are stored in docs/data/hwfwm_dungeon_poi_catalogue.json. They include Adventure Society jobs halls, Magic Society records, Mirage Chambers, ritual circles, arrays, astral apertures, proto-astral pockets, transformation zones, genesis-space territories, monster-surge breaches, Awakening Stone caches, skill-book archives, monster-core caches, spirit-coin hoards, quintessence deposits, monster warrens and density/saturation anomalies.
- These are POI archetypes, not copied novel maps. Their coordinates and procedural room layouts remain original.

## Runtime implementation gate

Before native implementation:
- Every Essence record must carry its evidence class, source locator, rarity provenance and gacha eligibility.
- Community-only names stay out of the runtime gacha.
- Book-attested names with community-only rarity remain review candidates; direct book evidence takes precedence.
- Confluences stay out of the boss gacha and use the three-primary rule.
- LAW-specific mechanics execute only through the LAW registry when its LAW-verified gate is satisfied. Essencebound original mechanics need their own reviewed/approved game_design records; they must not be falsely labelled LAW.
- Record progression as append-only events: Essence offered/accepted/declined/gifted/sold/absorbed, Confluence offered/claimed/rejected, ability awakened/ranked, attribute advanced, training completed, core consumed, rank advanced, crafting completed and Terra stage advanced.
