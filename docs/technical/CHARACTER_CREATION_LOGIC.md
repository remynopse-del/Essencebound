# Character Creation Logic — Engine-Agnostic Core

This module is the first executable character-creation logic for Essencebound. It is deliberately independent of GDevelop scenes and UI so the calculations can be tested before connecting them to the Android game.

## Files

- `src/character/character_creation.js` — browser-global and CommonJS-compatible logic.
- `tests/character_creation.test.js` — Node.js built-in test suite.
- Source catalogues remain in `docs/data/`.

## API

- `calculateAttributes(baseline, raceAllocation, backgroundAllocation)`
- `createCharacterDraft(input, catalogues, createdAt)`
- `confirmCharacterDraft(draft, confirmedAt)`

The draft builder:
1. Rejects locked or unselectable Natures.
2. Calculates each attribute as baseline + race allocation + background allocation.
3. Creates exactly six racial-gift save slots without inventing unknown gifts.
4. Copies background proficiencies and mundane equipment.
5. Starts with no Essences and no boss reward claims.
6. Leaves the character unconfirmed until the review step is accepted.

## GDevelop integration status

The module exposes `globalThis.EssenceboundCharacterCreation` in browser contexts. A GDevelop scene can load it as a project JavaScript resource and call its API from JavaScript events, subject to a real editor/runtime test. This integration has **not** yet been performed because the editable GDevelop project file/link is not present in this repository.

## Run tests

```sh
node --test tests/character_creation.test.js
```

All attribute allocations are temporary ESSENCEBOUND ORIGINAL balance values. Book-derived racial traits remain descriptive until their in-game effects are deliberately designed and tested.
