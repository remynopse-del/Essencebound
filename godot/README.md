# Essencebound — Guild Refuge Godot foundation

This is the first native-engine scaffold for the Guild Refuge. Target: Godot 4.7.x, GDScript, GL Compatibility renderer, Android-first.

## Current scope
- 44×36 isometric graybox map, based on the current Guild Refuge v2 layout direction.
- Keyboard movement plus basic touch-screen directional input.
- Basic wall/building/river blocking.
- Nearby POI interaction and one-time resource gathering.
- Simple HUD and camera-centering on the player.

## Run
Open this folder's `project.godot` in Godot 4.7.x and run the main scene.

## Important limitations
This is an initial GDScript scaffold, not yet imported or executed by Godot in this environment. The drawing is temporary graybox art; no production sprites, animation sheets, tile atlas, proper Y-sort nodes, save/load, NPC AI, combat or audio are wired. The touch controls are a first-pass screen-area input and need a real Android device pass. The current collision checks are approximate, not the final authored collision grid.

The browser playtest remains available separately at:
https://raw.githack.com/remynopse-del/Essencebound/feature/guild-refuge-map-foundation/playtest/guild-refuge/index.html
