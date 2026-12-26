# Essencebound — Race and Racial-Gift Verification

**Status:** Active research; not a complete series-wide race catalogue.  
**Purpose:** Separate confirmed racial rules and examples from individual character gifts and unverified reference-index entries.  
**Adaptation rule:** HWFWM canon is inspiration/reference only. All playable stats, balance values, unlock rules and UI behaviour remain **ESSENCEBOUND ORIGINAL** unless explicitly marked otherwise.

## Evidence from the supplied book research

### General racial-gift rules

- **CANON — Book 1, Chapter 15:** Farrah describes six racial gifts per race. Some are innate; others only manifest after Essence acquisition. This supports six slots in the data model, not six fully named gifts available at character creation.
- **CANON — Book 1, Chapter 85:** Humphrey explains that humans have a special-attack affinity and faster Essence advancement. The remaining human gifts are latent and adapt to the user's Essences. The book's examples show that racial gifts can evolve through significant experiences, repeated behaviour, or a blessing.
- **Implementation consequence — ESSENCEBOUND ORIGINAL:** keep all six slots visible, but represent unknown or latent slots honestly. Do not grant a player an unverified power merely to fill the UI.

## Race evidence matrix

| Nature | Book-supported observation | What is not established |
|---|---|---|
| Human | Special-attack affinity; faster Essence ability advancement; four latent Essence-adaptive gifts. (Book 1, Ch. 85) | Exact fixed names/effects for all four latent gifts; evolution outcome for a new character. |
| Leonid | Greater natural strength and speed than humans; a racial gift substantially increases exertion before fatigue. (Book 1, Ch. 15) | Complete six-gift list; exact gift name and numerical magnitude. |
| Elf | Described as powerful spellcasters with exceptional healing-magic skill. (Book 1, Ch. 15) | Complete six-gift list; whether the broad aptitudes map one-to-one to named gifts. |
| Celestine | Astral affinity is associated with Celestines. Sophie's profile describes utility-power aptitude, reduced ongoing mana costs, faster mana recovery, increased speed, Astral affinity and holy affinity. Holy affinity improves healing magic and holy boons used on her. (Book 1, Ch. 15; Book 2, Ch. 67) | The six Book 2 profile descriptors are not verified as six exact gift names or a universal fixed slot order. Do not assume Sophie's profile exhausts every Celestine's gifts. |
| Smoulder | A particular Smoulder adventurer's Earth affinity evolved into Air after gaining the Wind Essence. (Book 1, Ch. 85) | This is an individual evolution example, not proof that every Smoulder begins with Earth affinity or the same gift. |
| Outworlder | Jason's displayed individual set: Interface, Quest System, Inventory, Map, Astral Affinity and Mysterious Stranger. (Book 1, Ch. 1) | Not a standard biological race template; Rufus says Outworlder guides differ. Jason's six gifts must not be assigned to all Outworlders. |

## Secondary index only — not yet selectable

The supplied wiki/reference index identifies Draconian, Goblin, Lehenik, Merfolk, Runic and Valash in addition to the races above. These entries remain **SECONDARY / UNVERIFIED** for Essencebound selection until primary book passages establish their relevant traits and gifts.

## Character-specific examples are not universal racial defaults

- **CANON — Book 2, Ch. 67–68:** Belinda's human Essence Gift evolves into different outcomes, including Adventurer's Tools and Quick Learner. These are character-specific manifestations, not universal human gift names.
- **CANON — Book 1, Ch. 85:** Clive's special-attack affinity changes after a blessing from the Celestial Book. This is a specific blessing-triggered evolution, not an ordinary elf starting gift.
- **CANON — Book 1, Ch. 1:** Jason's Outworlder list is his individual set, not a universal Outworlder template.

## Essencebound implementation safeguards

1. Keep exactly six racial-gift slots in each race record.
2. Separate **natural traits** (for example, leonid strength/speed) from named racial gifts.
3. Distinguish innate, latent, unknown, individual-example and evolved states.
4. Never convert a descriptive profile trait into a named gift without direct evidence.
5. Do not unlock a race solely because a secondary index lists it.
6. Do not copy HWFWM character-specific gifts into every player of the same nature.
7. Numeric attribute allocations and all gameplay effects are **ESSENCEBOUND ORIGINAL** and require playtesting.

## Next research queue

- Reconcile Book 1, Chapters 16–113 for additional racial comparisons and gift explanations.
- Finish Book 2, Chapters 67–76; Chapter 67 has useful Celestine evidence, but the volume is not complete.
- Search Books 3, 4 and 6 for Draconian, Goblin, Lehenik, Merfolk, Runic and Valash descriptions and explicit gift lists.
- Add exact chapter references and distinguish later changes from earlier descriptions.
- Keep Book 5 marked missing in the current research inventory until its source file is confirmed and reviewed.
