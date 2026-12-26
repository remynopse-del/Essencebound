# Essencebound — Character Creation Foundation

**Status:** Design specification / not yet implemented in GDevelop  
**Branch:** `feature/character-creation-foundation`  
**Scope:** Race/Nature, Earth background, attributes, racial gifts, Essence progression, character save data, and future local-Wi-Fi multiplayer.

## 1. Core decisions

1. Character creation has two independent choices: **Race/Nature** and **Earth Background**.
2. Race determines innate nature, appearance options, racial traits, and six racial-gift slots.
3. Background represents the player's life before System Initialization. It grants learned proficiencies, starting equipment, social knowledge, and a small attribute allocation.
4. Background never grants an Essence or supernatural power.
5. No fixed classes. Any race/background combination can absorb any eligible boss-awarded Essence.
6. Essence abilities and racial gifts are separate progression systems.
7. A player begins without an Essence. The first Essence is awarded by the introductory boss, using the previously specified boss-only reward system.
8. Race and background are permanent character identity choices. A future respec system, if any, must be an explicit world mechanic rather than a reconnect/restart exploit.
9. The six-gift structure is supported by book research, but individual gift lists must be verified race by race. Unknown gifts remain unknown rather than being invented.
10. All numeric starting-stat values and balance modifiers in this document are **ESSENCEBOUND ORIGINAL**, not HWFWM canon.

## 2. Race and Nature model

The research index contains these candidate Natures: Celestine, Draconian, Elf, Goblin, Human, Lehenik, Leonid, Merfolk, Runic, Smoulder, and Valash. Outworlder is a special cross-world Nature/adaptation, not simply another ordinary biological race. The list is secondary-source discovery material; every entry must be checked against the supplied books before being marked fully verified.

### Initial playable roster recommendation

Build the data model to support the full candidate list, but initially expose only races with sufficient art, descriptions, and verified gameplay data. The recommended first playable set is Human, Elf, Leonid, Smoulder, and Celestine. Draconian may join once its specific nature and gifts are verified. Other candidates remain in the database as locked/research-pending entries rather than being presented as complete.

This launch roster is a production recommendation, not a canon statement.

### Evidence-backed profiles

- **Human — CANON:** Humans have an affinity for special attacks and faster Essence ability advancement than other races. Remaining human gifts are described as latent and adapting to the user's Essences. Human gifts can evolve; a specific blessing changed Clive's special-attack affinity into a spell affinity. Book 2 also records human gifts evolving into utility capabilities such as Adventurer's Tools and Quick Learner for Belinda.
- **Leonid — CANON:** Gary's leonid Nature gives greater strength and speed than humans, among other advantages. A racial gift makes leonids require substantially more exertion before becoming tired. This is not a complete six-gift list.
- **Elf — CANON:** Elves are described as powerful spellcasters with exceptional healing-magic skill. This is a broad racial comparison, not a complete gift list.
- **Celestine — CANON, Book 2 example:** Sophie's Celestine racial gifts are described as utility-power aptitude, reduced ongoing mana costs, faster mana recovery, increased speed, Astral affinity, and holy affinity. Verify the exact scope and availability before turning these descriptions into six selectable player gifts.
- **Smoulder — CANON, individual example:** A Smoulder adventurer's Earth affinity evolved into Air after gaining the Wind Essence. This demonstrates possible affinity evolution; it does not define all Smoulder gifts.
- **Outworlder — CANON, special case:** Outworlders are people brought from another world and changed by the crossing, receiving adaptation abilities. Jason's displayed gifts are Interface, Quest System, Inventory, Map, Astral Affinity, and Mysterious Stranger. This is one individual's set, not a universal Outworlder template. A prior elf Outworlder retained some original racial abilities while others were replaced.

### Unverified race entries

Draconian, Goblin, Lehenik, Merfolk, Runic, and Valash are retained as research candidates from the secondary index. Their full racial profiles and gifts are not yet verified in the available codex. Do not assign invented abilities, stat bonuses, or lore to these entries.

## 3. Six racial-gift slots

Every Nature record has exactly six gift slots. Each slot has:

- Stable gift ID.
- Evidence label and exact source location.
- Unlock state: innate, latent, Essence-triggered, or unknown.
- Current definition and optional evolution history.
- Eligibility conditions and trigger conditions.
- Gameplay effect, resource cost, cooldown, targeting and limitations, once verified.

The game must not assume that all six gifts are active at character creation. Some gifts are innate; others manifest after Essence acquisition. Character creation previews known traits and the existence of six gift slots without fabricating hidden gift descriptions.

### Gift evolution

Evolution can be triggered by:
- A documented Essence affinity or combination.
- Repeated behaviour that becomes central to the character.
- A major survival/trauma event, where the narrative and rules justify it.
- A blessing or other explicit world event.

These triggers are inspiration from documented examples. Exact probabilities and thresholds are ESSENCEBOUND ORIGINAL and must be designed/tested separately. Evolution is evaluated by the host in multiplayer and written to the character's permanent save.

## 4. Earth backgrounds

Background is the character's pre-Initialization life, not a fantasy class. Each background defines:
- Four-attribute point allocation.
- Two or three starting proficiencies.
- A small set of starting non-magical equipment.
- One or more context tags for dialogue, recognition, or interaction.
- Optional background narrative prompt.

Recommended background set is in `docs/data/backgrounds.json`. All background benefits are ESSENCEBOUND ORIGINAL. No background grants magic, an Essence, a racial gift, or a guaranteed combat victory.

## 5. Attribute allocation

Use the four HWFWM attribute names as the inspiration: Power, Speed, Spirit, Recovery. The game-facing descriptions below are an adaptation for this game's combat and exploration.

- **Power:** physical force, melee impact, carrying capacity, and some physical checks.
- **Speed:** movement, evasion, initiative, precision and reflex-based checks.
- **Spirit:** magical capacity/control, supernatural perception and Essence ability potency.
- **Recovery:** endurance, resilience, recovery and sustained exertion.

Do not claim these are the exact universal definitions of the attributes in every book passage. Individual Essence-to-attribute bonds and exact progression rules must be researched separately.

### Starting budget

Use a neutral baseline of 10 in each attribute, plus 4 race allocation points and 4 background allocation points. Race contributes its own four-point allocation, based on verified broad traits where available. These allocations are ESSENCEBOUND ORIGINAL balancing choices, not canon numerical stats. Unverified race candidates remain disabled until their profile can be researched. This ensures race and background both affect starting stats without inventing attributes for unverified races.

The 10 baseline and each +4 budget are temporary ESSENCEBOUND ORIGINAL tuning values. Store the budget in configuration, not hard-coded event logic. After a vertical slice, run controlled tests to ensure no background is a strict upgrade.

## 6. Character creation flow

1. **Choose Nature:** race cards show silhouette, appearance, verified natural traits, known racial gifts, and unknown/latent slots clearly marked.
2. **Choose Background:** cards show attribute allocation, proficiencies, equipment, and example dialogue interactions.
3. **Appearance:** configure supported sprite parts, palette and cosmetic options. Appearance must not alter stats unless a future trait explicitly says so.
4. **Review:** display final four attributes, racial traits, gift-slot states, background skills, equipment, and a warning that race/background are permanent choices.
5. **Confirm:** create the character save and enter the Initialization sequence.
6. **First boss:** defeat the Initialization boss; the host rolls the guaranteed introductory Essence from its eligible pool, records the result before the reveal, and prevents rerolls on reconnect.
7. **Ability tutorial:** explain the actual acquired ability's activation, target, cost, cooldown, limitations and tactical use. Do not show generic instructions that contradict the ability data.

The player can inspect every available detail before confirmation. Hidden racial gifts are not disclosed as fake previews.

## 7. Character save schema

The canonical structured examples are in `docs/data/character.schema.json`. Required principles:

- Save uses a schema version and stable IDs, never display names as keys.
- Race and background are immutable after character creation unless an explicit respec event is recorded.
- Gift slots persist state and evolution history.
- Attribute values are derived from baseline + race allocation + background allocation + verified modifiers + progression; retain the inputs or a reproducible snapshot.
- Boss reward claims are idempotent and stored by encounter/player so reloads cannot reroll.
- Store timestamps and last-known host/session metadata for recovery, but do not trust client-provided reward results.

## 8. Multiplayer direction — local Wi-Fi

The requested multiplayer model is host-phone plus joining phones on the same Wi-Fi network. Character creation and progression must work in solo mode first, then be authoritative in co-op.

Recommended authority model:
- Host owns world state, encounter outcomes, boss reward rolls, Essence claim records, racial-gift evolution decisions, and party/session state.
- Each client sends player intent (movement, interaction, ability activation); host validates it and broadcasts accepted state changes.
- Each character keeps an individual save. The host keeps the shared world/session save.
- Reconnect restores the existing character and claim state; it never resets a boss reward or character creation decision.
- If the host leaves, the session pauses or ends cleanly in the first version. Host migration is deferred.

GDevelop's built-in Multiplayer feature uses GDevelop-managed lobbies/authentication and is not the same thing as a pure LAN host/join flow. GDevelop's P2P extension is documented as experimental, exposes peer IP addresses, and is not authoritative against cheating. THNK is a more promising research path because its architecture is server-authoritative and its adapters include IP-based networking, but it requires a separate LAN prototype and Android testing. Do not integrate any multiplayer extension into the live game until the same-Wi-Fi host/join, reconnect, latency, Android permissions, and host-authority tests pass.

Sources:
- GDevelop Multiplayer: https://wiki.gdevelop.io/gdevelop5/all-features/multiplayer/
- GDevelop P2P limitations: https://wiki.gdevelop.io/gdevelop5/all-features/p2p/
- THNK architecture overview: https://gdevelop.io/blog/make-multiplayer-games-easily

## 9. GDevelop implementation order

1. Keep the existing imported Top Down RPG example recoverable.
2. Create character data as scene/global structures or JSON-backed data, with stable IDs.
3. Build race/background selection UI with placeholder silhouette cards first.
4. Add review screen and character creation confirmation.
5. Persist/load the character before adding combat.
6. Add one verified racial trait and one background proficiency as test cases.
7. Add the introductory boss reward transaction and ability tutorial after boss combat exists.
8. Build a separate local-Wi-Fi networking test scene before wiring multiplayer into the RPG.

## 10. Acceptance tests

- Every race record has exactly six gift slots.
- Every displayed canon claim has an evidence label and source location.
- Unverified gifts never appear as confirmed powers.
- Every selectable race and background has the same four-point starting allocation budget.
- Every race/background combination can be selected.
- Background cannot grant Essence or supernatural powers.
- The four attributes and race/background modifiers are visible on the review screen.
- Character choice survives app restart and scene transition.
- First boss reward is generated once by the host and cannot be rerolled by disconnect/reconnect.
- A client cannot edit another player's race, background, attributes, gifts or Essence reward.
- Character creation remains usable on phone-sized screens in portrait and landscape.
