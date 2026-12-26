# Terra art starter-kit import

The user has confirmed ownership of the supplied assets and authorized their use in Essencebound.

1. Download `Essencebound_Terra_Art_Starter_Kit.zip` from the ChatGPT conversation.
2. Place it anywhere accessible on the development machine.
3. From the repository root run:

```bash
python tools/import_terra_art_starter_kit.py --archive /path/to/Essencebound_Terra_Art_Starter_Kit.zip --project-root .
```

The script imports the curated files under `godot/assets/terra/` and writes `ASSET_IMPORT_REPORT.json`.

The import is not a finished engine integration. The isometric tiles still need a Godot TileSet atlas definition, FL Houses objects need footprints and collision shapes, and character/enemy sheets need frame slicing, animation timing and pivots. Preserve nearest-neighbour filtering and test at phone resolution. The top-down dungeon/forest kits are intentionally separate from Terra's isometric overworld.
