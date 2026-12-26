# Character data bridge — Godot

The Godot branch now consumes the existing character-creation save contract rather than defining a second character model.

## Source of truth
The contract and catalogues originate in PR #1, branch `feature/character-creation-foundation`:
- `docs/data/character.schema.json` — schema version 1.
- `docs/data/races.json` — Nature catalogue with evidence labels and intentionally unknown gift slots.
- `docs/data/backgrounds.json` — Earth background catalogue and explicitly original starting allocations.
- `src/character/character_creation.js` — existing draft/confirmation logic and Node tests.

The two catalogues have been copied unchanged into `godot/data/`. Do not silently diverge them from the source files in PR #1.

## Runtime bridge
`scripts/player_profile.gd` is registered as the `PlayerProfile` autoload. It loads `user://character.json`, validates the version-1 core fields, and emits `profile_changed` after a load attempt. `ui/guild_hud.gd` reads the loaded name, Nature, background, four attributes, equipment and background skills.

If no save exists or validation fails, the HUD explicitly shows that no character save is loaded; it does not invent a level, health value, Essence or equipment.

## Important integration boundary
- This is a read-only save loader. It does not yet create or edit a character in Godot.
- The existing JS character-creation flow remains in PR #1 and is not executed by the Godot runtime.
- A confirmed save must be exported/written to the exact `user://character.json` shape before the HUD can display it.
- The version-1 schema has additional properties disabled. Do not add runtime fields to the save without a schema migration.
- This script's validation is a runtime guard for the fields currently consumed; it is not a complete JSON Schema implementation.
- Godot import, GDScript parsing, scene loading, save-file loading and Android execution have not been run in this environment.

## Next steps
1. Port character draft creation and confirmation to GDScript or define a safe, tested interchange/export path.
2. Add a small test fixture save (not a real user save) and verify load/invalid-save handling in Godot.
3. Connect live health, level, inventory and resource state only when their authoritative gameplay models exist.
