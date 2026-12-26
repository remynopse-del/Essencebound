# Character creation — Godot implementation

Godot now has an initial native character-creation path built against the existing version-1 contract from PR #1.

## Flow
1. The PlayerProfile autoload loads the Nature and background JSON catalogues.
2. Only Nature records with `selection_enabled=true` and a starting allocation appear in the picker.
3. The player enters a display name, chooses a Nature and Earth-life background, and reviews the calculated attributes.
4. Attribute totals are baseline + Nature allocation + background allocation, using the existing catalogue values.
5. Six racial-gift slots are copied in order. Catalogue states that are not valid save states map to `unknown`; unknown gifts are not invented.
6. Background proficiencies and mundane equipment are copied from the selected background.
7. Essence and boss reward claims start empty, as required by the character-creation foundation.
8. Confirmation validates the draft and writes `user://character.json`.

## Save safety
- Existing confirmed saves are not overwritten by the initial create flow.
- An absent save is distinct from an invalid or unconfirmed save.
- The loader checks the required consumed fields, six ordered gift slots and valid gift states.
- The runtime validator is not a complete JSON Schema implementation; the authoritative schema remains `docs/data/character.schema.json` in PR #1.

## Source authority
- The JavaScript creation core and Node tests in PR #1 remain the reference implementation.
- The Nature and background catalogues in `godot/data/` are copied from PR #1.
- Nature selection locks, evidence labels, and gift-state handling are preserved. Starting numerical balance is the existing Essencebound-original proposal, not book canon.

## Not yet verified
No Godot executable was available here. Scene import, GDScript parse, OptionButton metadata, mobile layout, JSON file write/read, restart persistence and Android export are all untested. Run the existing 13 Node tests and add equivalent Godot tests when a Godot 4.7.x environment is available.
