# Terra native overworld — first renderer

This scene is an additional native Godot scene. It does not replace the Guild Refuge scene or its 32×24 top-down authoritative source map.

## Import artwork

Run the curated asset importer from the repository root:

```bash
python tools/import_terra_art_starter_kit.py --archive /path/to/Essencebound_Terra_Art_Starter_Kit.zip --project-root .
```

## Open the scene

Open `godot/scenes/terra_overworld.tscn` in Godot 4.7.x. The scene loads `godot/data/terra_island.layout.json` and the supplied 352×352 terrain atlas. It draws the 80×60 island in back-to-front isometric order, applies the authored biome polygons, places POI labels and a movable player marker, and accepts keyboard or drag-to-move touch input.

## Scope and limitations

- This is the first native terrain-rendering pass, not a finished TileMap/TileSet.
- Terrain variants and vegetation placement are deterministic visual dressing. They do not alter the authoritative map data or create gameplay resources.
- POI markers are labels, not collision shapes or functional buildings. Settlement construction, player collision, gathering, NPCs, combat, persistence, zoom and camera bounds are future milestones.
- The Guild Refuge scene remains intact and is still the configured startup scene.
- Godot import, parsing, rendering, Android touch and APK export have not been tested in this environment. The Python tests validate data/asset references only.
