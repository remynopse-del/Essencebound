# Essencebound — Character Creation UI

**Status:** UI specification; no GDevelop scenes created yet.

## Visual language

Use the project's detailed angled-top-down fantasy direction, but make character creation feel like an in-world System interface: dark translucent panels, restrained gold framing, cool blue information highlights, rarity-independent race identity colours, subtle magical motion, and highly readable text. Do not let decorative effects reduce text contrast.

The UI must work on Android portrait first, with landscape support where the game layout permits. Keep all primary actions in the lower thumb-accessible region and provide large touch targets.

## Screen A — Nature selection

Layout:
- Top: title, step indicator, back button.
- Main area: horizontally swipeable race cards or a vertical list on smaller screens.
- Selected card: character silhouette/preview, name, short identity description, starting attribute allocation, confirmed natural traits.
- Six-gift strip: six numbered slots. Known gifts show their verified description; latent gifts show “Latent”; unverified gifts show “Not yet documented” internally and are not shown as powers to players.
- Footer: selected race summary and Continue.

Cards for research-pending races are disabled in the first playable roster. The data model supports them without presenting incomplete content as finished.

## Screen B — Earth background selection

Show backgrounds as occupations/life histories, not RPG classes.

Each card shows:
- Background name and one-sentence description.
- Four attribute allocation pips.
- Three starting proficiencies.
- Mundane starting equipment.
- One example of a situation where the background may help.

The UI must explicitly say: “Your background describes your life before Initialization. It does not determine your class or limit which Essences you can absorb.”

## Screen C — Appearance

Appearance choices are cosmetic only in the first version:
- Available body/sprite preset.
- Hair/head/skin palette only where art supports it.
- Clothing palette.
- Preview in the game's angled top-down camera.
- Reset appearance action.

Do not expose species-specific parts until a compatible sprite set exists. Do not stretch one race sprite into another race and call it a finished art asset.

## Screen D — Character review

Show:
- Race and background.
- Four final attributes with separate Race and Background contribution breakdowns.
- Confirmed racial traits and six gift states.
- Background proficiencies and starting equipment.
- Clear warning: “Race and background are permanent character-creation choices.”

The final numbers are derived from baseline + race allocation + background allocation + any verified modifiers. Do not store only a display total if the source contributions can be retained.

## Screen E — Initialization transition

After confirmation:
- Save the character before entering the opening scene.
- Display the System Initialization introduction.
- Do not grant a random Essence here.
- The player must defeat the introductory boss; only bosses can grant Essences.
- On boss victory, host commits the reward result before showing the reveal animation.
- After absorption, launch an ability-specific tutorial generated from the acquired ability data.

## Interaction and accessibility

- Every card is selectable by tap; swipe is optional.
- Use text labels in addition to colour for gift states.
- Support reduced motion: replace long reveal animations with a short clear result.
- Provide a back action before final confirmation.
- After confirmation, no back navigation may silently reroll or change race/background.
- Save the character creation step so an app interruption does not erase choices.

## Prototype acceptance checks

- A player can select each enabled race and every background on a phone.
- Selected race/background remain visible when navigating back and forth before confirmation.
- Attribute preview updates immediately and matches the saved calculation.
- All six gift slots are visible and correctly labelled.
- Unknown gifts are never described as confirmed powers.
- Review screen fits without clipped text on the target phone.
- Character is saved before the Initialization sequence starts.
