# Ember Street — visual reference and asset pipeline

## Authoritative visual reference

**Primary reference:** the user-uploaded video `videoplayback.mp4` in the project conversation (39.27 seconds, 360×640, 30 fps). It is a montage whose opening identifies **Core Keeper**. Keep this video as the visual target during future art, map, animation, lighting, camera and UI work. Do not replace it with generic RPG art.

The montage shows several distinct Core Keeper environments and systems:
- Warm orange/brown underground tunnels and rooms, dark unexplored edges, torches and small bright pools of light.
- A small readable top-down/three-quarter pixel character, centered in a camera-follow view.
- Rich tile variation, chunky cave walls/floors, rocks, debris, props and resource nodes.
- Blue/cyan ancient machine/core structures with luminous runic geometry and strong bloom.
- Bright blue crystal caverns with cyan/green vegetation and particles.
- Green forest/grass areas with dense foliage, flowers, creatures and warm light.
- Wooden home interiors, furniture, chests, workstations and orange firelight.
- Farming rows and machinery/automation layouts.
- Enemy encounters with readable silhouettes, bright spell effects, damage feedback and boss-scale enemies.
- A compact hotbar and unobtrusive game HUD.

The video is a **style and gameplay reference**, not an asset pack. Recreate the broad visual language with original art; do not copy Core Keeper's proprietary sprites, maps, UI artwork, logos, or exact machine/creature designs.

## Ember Street adaptation

The current first playable area remains one ordinary residential street, as originally requested. Apply the reference's pixel-art language to that setting:
- 16 px tile logic, crisp nearest-neighbour rendering, chunky pixel silhouettes and a restrained coherent palette.
- Road, sidewalk, lawns, fences, houses, parked cars, mailboxes, lamps and garden props rendered as tiles/sprites with texture variation.
- Camera follows the player; player remains clearly readable and occupies a small portion of the screen.
- Warm lamp/torch pools and a darkened edge vignette; later zones can introduce cool blue/cyan magical lighting.
- The first anomaly should feel like an ancient underground presence breaking into a familiar street, with blue/cyan light and particles.
- Use layered props and y-sorting so trees, buildings and objects provide depth.
- Combat should use readable telegraphs, committed attacks, dodge windows, impact flashes and hit feedback.

## Repository/tool inventory and intended roles

Only bring in code/assets after checking compatibility and each repository's licence. A repository being forked is not proof that every file is ready or compatible.

| User repository | Relevant use |
|---|---|
| `godot-2d-topdown-template` | Godot 4.4+ gameplay scaffolding: character, interactions, inventory, state machines, save/load. README says tested on Godot 4.7.2. |
| `TopdownStarter` | Pixel-art top-down reference for levels, NPCs, quests, coins, lighting, enemy/player state machines and tweening. README targets Godot 4.2+. |
| `godot-top-down-controller` | 8-way movement, follow camera, dash i-frames, afterimage and camera feedback. README says tested on Godot 4.7.2; verify project version before porting. |
| `godot-enemy-ai` | Shared enemy state machine, chase/telegraph/attack/recovery/death, enemy variants and readable attack telegraphs. README says Godot 4.7+. |
| `game-assets-maker` | Video-to-transparent-frame workflow, background removal, alignment/cropping, sprite cleanup and Godot export. Check its current release/platform constraints. |
| `video2spritesheet` | RVM-based matting and post-processing pipeline; useful for extracting animation frames from permitted footage. GPL-3.0 project; generated assets are separately licensed per its README. |
| `sprite-tools` | Sheet linting, pivots, collision shapes, atlas packing, palette pixelation, outlines, shadows, normal maps and Godot export. |
| `sprite-sheet-helper` | Blender-to-sprite atlas workflow with directional captures, stable framing and Godot export. |
| `sprite-pose-agent` | Character-consistent pose planning, frame editing, timing and sprite-sheet export. |
| `Pixelorama` | Pixel-art authoring, tilemaps, palettes and frame animation. |
| `emberglass` | Optional reference for procedural world building, lighting, foliage, props and pixel characters; it is Godot 4.6 .NET/3D HD-2D and is not a drop-in 2D project. |
| `PROJECT-SYSTEM` | Separate research/simulation system. Keep it separate from the Godot game and integrate only through a documented interface. |

## Latest browser visual pass — December 2026

The browser-native street scene now has an additional original-art pass:
- Layered house façades with shingled roof rows, chimneys, timber siding, recessed doors and warm lit windows.
- Garden fence runs and individual path stones linking the lots toward the pavement.
- More dimensional bushes, flowers and parked cars.
- Existing nearest-neighbour 320×200 pixel canvas, street tile texture, camera follow, combat and mobile touch controls remain in place.

This is still a procedural prototype, not a finished hand-authored atlas or a frame-by-frame reconstruction of Core Keeper. The browser source is updated on `playtest/ember-street-04`. The browser preview host may show a one-time third-party-content confirmation before serving the page.

## Visual acceptance checklist

Before calling the style pass complete, compare actual screenshots side by side with the uploaded video:
1. Pixel density and silhouette readability at the same display scale.
2. Tile palette, material texture, edge treatment and shadow depth.
3. Character scale, directional facing, walk cycle and idle cadence.
4. Layered prop occlusion and consistent ground contact.
5. Warm local light pools, cool anomaly bloom and restrained vignette.
6. Scene composition and camera framing.

Do not claim a match based only on code review. Capture and compare rendered frames, then iterate on the largest visible differences first.

## Essence-awakening cutscene visual direction

The browser and Godot playtests now use the ten First Order Essence names supplied in the research brief:
Aqua, Pyros, Anemos, Terra, Metallum, Viriditas, Rubedo, Albedo, Nigredo and Citrinitas.

The awakening sequence is staged as:
1. Green terminal boot output and player/world diagnostics.
2. Increasing code density and speed as readable English fragments give way to unfamiliar glyph-like strings.
3. A brief blackout.
4. A bright point of light expands into the awakening.
5. The selected First Order Essence appears as a colour-coded geometric sigil with orbiting motes.
6. A blue System message names the Essence and displays its thematic descriptor.

The browser implementation has a distinct original motif for each of the ten entries. Godot has the matching ten-entry pool and an animated geometric crystal reveal. The current selection is random and equally weighted in this prototype; that is a temporary gameplay decision, not a claim about canonical acquisition odds.

Canon and implementation boundaries:
- The ten names are treated as the supplied First Order list.
- Descriptors are concise visual/gameplay interpretations of the supplied research brief.
- Pneuma, Fulgor, Blood Essence and Bonefire are not included in the random First Order pool. They are retained as separate precursor/derived/extreme-expression concepts for later research and implementation.
- Solar, Lunar, Balanced, Mercurial, Extreme, Admixture and Character are variation axes or states, not additional entries in the ten-name First Order pool.
- No unsupported combination catalogue, rarity odds, or canon ability list is asserted.

## Essence crystal materialisation refinement

The latest browser and Godot pass replaces the flat centre emblem with an original faceted crystal:
- Dark core, coloured facets, bright edge lines and an internal light seam.
- Slow subtle tilt and pulse.
- The crystal scales out of the central light over approximately 2.2 seconds.
- Orbiting motes expand with the materialisation.
- Continue input is held until the reveal animation completes.

The geometry is still procedural prototype art, intended to be replaced with polished hand-authored sprite/VFX assets. The browser page is browser-native, and the Godot implementation has not yet been run in-engine during this session.

## Provenance and status

- `videoplayback.mp4`: user-supplied visual reference.
- Core Keeper visual characteristics listed above: observed in that video.
- Ember Street street layout: user-requested game adaptation.
- All newly drawn placeholder tiles/sprites: original procedural game-design art, not extracted Core Keeper assets.
- Repository capabilities above: README-level inspection; not a claim that every repository has been merged into Ember Street.
- Integration status: the browser playtest is a separate browser-native prototype; the Godot branch remains a separate project. No repository's entire codebase should be copied wholesale.

## Next asset workflow

1. Build an original Ember Street palette and tile atlas from the reference's lighting and pixel density.
2. Create matching 4/8-direction player and NPC sprites with idle, walk, dodge, attack, hurt and death frames.
3. Use `game-assets-maker` or `video2spritesheet` only for footage the user owns or has permission to process; use `sprite-tools` to validate pivots, alpha edges, collision and atlas metadata.
4. Author and refine tiles/animations in Pixelorama.
5. Import into Godot with explicit frame timing, pivots, collision masks, z-order and light occlusion.
6. Keep the map readable and preserve the one-street scope until the first area is visually complete.
