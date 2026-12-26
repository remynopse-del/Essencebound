# Essencebound — Guild Refuge Godot foundation

Native project target: **Godot 4.7.x**, GDScript, **GL Compatibility**, Android-first.

## Current scope

- 44×36 isometric graybox projection experiment. The supplied 32×24 top-down JSON remains the authoritative source geography; this drawing is not a replacement.
- Keyboard movement and first-pass screen-area touch input.
- Approximate wall, building and river blocking.
- Nearby POI interaction and one-time resource gathering.
- Guild HUD with character creation, profile summary, inventory, journal, map and abilities panels.
- Player profile reads and writes version-1 `user://character.json` saves; the current validator checks fields consumed by the game and is not a full JSON Schema implementation.
- Guild Steward dialogue with refuge/forest responses.
- Optional first supply request: gather at least one wood and one herb, then return to the Guild Steward to complete it. The request and its progress are currently session-only and do not survive reloads.

## Run

Open this folder's `project.godot` in Godot 4.7.x and run the main scene.

## Browser playtest

[Combined Guild Refuge Playtest 0.5](https://raw.githack.com/remynopse-del/Essencebound/feature/godot-mobile-foundation/playtest/guild-refuge/combined-v05.html)

The browser version is a separate HTML implementation with temporary local state. It is useful for trying the map, movement, gathering, Steward dialogue and UI flow, but it does not read or write the native Godot character save.

## Important limitations

This project has not yet been imported or executed by Godot in this environment. GDScript parsing, scene import, native runtime, dialogue and save behaviour, Android touch input, performance and APK export are **not verified**. The map, buildings and player are temporary graybox drawings; there are no production sprite sheets, final animation pipeline, authored collision grid, enemy AI, combat, audio or persistent world-state save yet.

The current touch controls are a first-pass screen-area input and require testing on an actual Android device. The 44×36 isometric scene is a projection experiment: preserve the supplied top-down map JSON and its POI/resource relationships when authoring a final map.
