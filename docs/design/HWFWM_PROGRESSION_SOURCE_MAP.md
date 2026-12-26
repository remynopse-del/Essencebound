# HWFWM, Scofox and LAW source map for Essencebound

## What has been inspected

### He Who Fights with Monsters
The public WAGEDATWAR HWFWM compendium is a draft research index with book/chapter/line references. It contains dedicated notes for Essences, Confluences, Abilities and Attributes, Awakening Stones, Ranks and Advancement, Monster Cores and Training, Monsters, Rituals/Arrays/Formations, Skill Books and Learning, and Astral Spaces/Zones/Surges.

Important source files and revisions:
- Essence catalogue: 03_Magic_and_Adventuring/Essence_Catalogue.md (SHA 7454a377fc0f0c19652df7bc2cfa9968812f4407).
- Essence wiki index: src/tools/wiki_essence_table.md (SHA d577287ad1b72afa8e1dfe846d21568111da0e12).
- Confluences: 03_Magic_and_Adventuring/Confluences.md (SHA 3703a31bf6bbafe4f4979da2f01bdc88216291b2).
- Abilities and attributes: 03_Magic_and_Adventuring/Abilities_and_Attributes.md (SHA 2071bf59575000eb787caa42813a0b9542c407e9).
- Awakening Stones: 03_Magic_and_Adventuring/Awakening_Stones.md (SHA 1114629089c60ab22bc4d6f95309c84121af4ad3).
- Ranks and Advancement: 03_Magic_and_Adventuring/Ranks_and_Advancement.md (SHA bd9206be10174303320a7ccad20c7cd96d1d5b4a).
- Monster Cores and Training: 03_Magic_and_Adventuring/Monster_Cores_and_Training.md (SHA 260a2f9414f12d4a555a69b71bd20fabe63a1bf7).
- Monsters: 03_Magic_and_Adventuring/Monsters.md (SHA 248a72e6b4d8b1b19fb52fbeb86ce79b42ccd619).
- Rituals, Arrays and Formations: 03_Magic_and_Adventuring/Rituals_Arrays_and_Formations.md (SHA a4f2653418354777fe69690cb51cfd7844c1b272).
- Skill Books and Learning: 03_Magic_and_Adventuring/Skill_Books_and_Learning.md (SHA 12115484ecb95fa0c835ff62490b6859732ac24c).

The compendium says its book-attested Essence catalogue is not the full list of Essences known to the Magic Society. Its wiki index is broader but secondary. Essencebound therefore keeps book locators and community-only entries separate.

### Scofox / PROJECT-SYSTEM
The inspected repository has an evidence-gated rule import module. It distinguishes LAW_VERIFIED, BOOK_CANON, INFERENCE, GAME_DESIGN and UNVERIFIED. Its import layer allows only reviewed, approved LAW_VERIFIED or GAME_DESIGN records to activate; book-canon and inference remain reference-only. No complete Scofox Essence catalogue was found in the accessible repository tree or current Notion context.

### LAW-Dungeon
The inspected LAW M27 rule registry is stricter: executable rules must be LAW-verified, status verified, executable=true and approved_for_runtime=true. Book observations, inference, game design and unverified records are reference-only by default. The repo has a single Dark Essence-related observation for Midnight Eyes (Book 1, Chapter 8), but it is explicitly book_canon/reference_only, effects unverified and executable=false. No full LAW Essence catalogue or complete LAW codex was found.

## Research counts in the current Essencebound registry

- 147 named Essence entries indexed from the wider community table.
- 67 have a book-text locator in that table.
- 80 have no book locator and remain community-index-only.
- 66 book-attested names have a known rarity field for the prototype gacha; some rarity labels remain community-derived and are marked for direct-text review.
- 32 Confluence references are separate from the primary Essence list; some recipes are incomplete or proposed/rejected.
- 37 book-derived monster records are indexed; 27 are candidate species for original Essencebound boss adaptations.
- 23 HWFWM-inspired procedural dungeon POI archetypes are available.

These are research-index counts, not a claim that the full HWFWM universe has been catalogued.

## Implementation boundary

The game can implement user-confirmed original Essencebound rules after review and approval, but those rules are not LAW-verified. HWFWM rules remain tagged book_canon and must not be promoted into LAW. Scofox-specific rules remain blocked until their exact source records are located and reviewed. The native game should store source IDs and chapter locators, not copied book prose.
