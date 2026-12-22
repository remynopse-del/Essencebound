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


## Player, enemy and map pass — research notes and implementation

### Source-grounded HWFWM visual cues

- The official Penguin sample excerpt describes Jason's initial awakening as bald and unclothed in unusually lush, comfortable grass; later in the same sample, his dark cloak manifests as voluminous living darkness with tiny points of starlight. This supports the visual contrast of an ordinary, vulnerable arrival against uncanny living magic, but it does **not** prescribe the appearance of Ember Street's player avatar. (Penguin Random House UK sample, Book 1: https://cdn.penguin.co.uk/dam-assets/books/9780241835524/9780241835524-sample.pdf)
- Another excerpt in that sample identifies a Blood Cultist by loose robes and a mask, but does not provide enough detail to treat a new shade creature as that named enemy. The current shade-stalker is therefore explicitly an original game creature, not a canon monster. (Same sample, later excerpt.)
- Jason's later appearance changes substantially across the series; avoid freezing one later-book look as his universal/canonical design. The prototype player remains an original adventurer silhouette until a specific book-era character is intentionally implemented.

### Core Keeper visual/animation research

- Pugstorm describes Core Keeper's presentation as a combination of 3D-generated world blocks with 2D characters and objects, using camera techniques to make the result read as 2D while retaining rich 3D lighting. Ember Street is currently a 2D pixel prototype, so the transferable lesson is layered depth, directional light and clear occlusion—not a requirement to convert the game to 3D. (Official Core Keeper Steam community post: https://store.steampowered.com/news/posts/?enddate=1693581107&feed=steam_community_announcements)
- Official Core Keeper patch notes describe a more efficient sprite rendering/animation system, direction-sensitive grass wobble, heavier tall-grass motion and revised boss death animations. These are useful quality targets: environmental animation should react to the actor's movement direction, foliage should have visible weight, and enemy death should communicate mass and impact. (Paws & Claws 0.6.0 patch notes: https://store.steampowered.com/news/app/1621690/view/3703691393800612788)
- Core Keeper's official store description emphasizes distinct biomes/ecosystems, ancient structures, crystal caverns, vegetation, resources and readable combat encounters. For Ember Street, these translate into a recognisable suburban layout gradually invaded by lush growth, mineral fragments and a cool cyan anomaly; do not copy its exact tiles, props, creatures or UI. (https://store.steampowered.com/app/1621690/Core_Keeper/)

### Current implementation change

- Browser playtest: replaced the simple circle-like player and enemy stand-ins with original layered pixel silhouettes. The player now has separate boots/legs, tunic, mantle, belt/pouch, head/hair and weapon-readability details; the walk cycle uses a four-pose timing loop and idle bob. The enemy is now a hunched, ragged-mantled shade-stalker with a pale mask and ember eyes, plus a visible wind-up ring.
- Godot script: replaced the placeholder circles with matching original adventurer and shade-stalker pixel silhouettes, with basic bobbing and wind-up feedback.
- Browser map: increased environmental prop variety and density around the residential lots, preserving the single-street scope and adding a denser overgrown edge around the anomaly.
- The browser intro transition was corrected so it no longer overwrites the selected First Order Essence with the earlier placeholder creature-name pool.
- These are still code-drawn prototype sprites, not finished hand-authored sprite sheets. The next quality milestone is dedicated 4/8-direction atlas frames and proper animation states (idle, walk, attack, dodge, hurt, death), then authored tile variations and a screenshot-based visual comparison.


## Follow-up milestone: directional player, terrain readability and start-screen fix

- Fixed the start overlay: the page's `#panel { display:grid }` rule overrode the browser's built-in hidden styling. Added an explicit `#panel[hidden] { display:none!important }` rule and also hide the panel directly when Start Game is activated. The intro state is now entered only after the overlay is removed.
- Player now tracks four cardinal facing directions and the face/hair pixels respond to the direction. Walk-cycle timing is driven by an explicit moving flag, avoiding idle characters accidentally walking because their last movement vector remains non-zero.
- Terrain pass adds deterministic grass clumps, small flower/stone variation, sidewalk wear, road cracks and occasional road debris. Trees and bushes receive subtle pixel flicker to make the world feel less static without making the whole map constantly animate.
- These remain procedural code-drawn assets. They are a bridge toward the next authored atlas milestone, not a claim that finished 8-direction sprite sheets are already complete.
- Visual QA limitation: source-level checks confirm the overlay CSS and JavaScript state transitions are present, but a real browser click-through and Godot engine run have not yet been performed in this environment.


## Combat animation follow-through

- Browser playtest now uses a directional attack arc and directional weapon placement, rather than always striking to the right.
- Dodge has a distinct low-profile pose; damage briefly flashes the player sprite.
- The shade-stalker remains visible briefly as it unravels into a cyan-lit residue effect instead of disappearing on the exact hit that defeats it.
- The combat changes preserve the existing wind-up telegraph and stamina cost. They are prototype animation beats, not a completed combat animation atlas.
- A live browser click-through was attempted for QA, but the external browser automation wallet had insufficient funds, so no runtime result is claimed. Source inspection confirms the updated functions and transitions are committed.


## Startup repair and directional animation pass — December 2026

- A follow-up inspection found malformed literal backslash-n sequences inside the browser JavaScript, introduced during a previous source edit. Those sequences made the script fail to parse, so the Start Game handler never ran. Replaced the malformed sequences with real line breaks.
- Rebound Start Game with an explicit click listener and guarded the transition so it only runs from the menu state. The handler hides the overlay, resets the intro timer and updates the interface status.
- Added eight-direction movement facing (cardinal plus diagonals). Attack targeting and the visual attack arc now use the same facing vector, so diagonal strikes point toward the diagonal being faced.
- The browser source has been committed, but live browser execution remains unverified because the TinyFish automation wallet has a negative balance. Do not mark the start-menu issue runtime-verified until a click-through succeeds.
