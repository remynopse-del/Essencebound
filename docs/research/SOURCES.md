# Essencebound — Research Source Register

## Evidence labels

- **CANON** — direct primary-source evidence.
- **OFFICIAL** — author or publisher source.
- **SECONDARY** — reference material or summaries.
- **COMMUNITY** — community discussion; interpretation may be uncertain.
- **INFERENCE** — reasoned conclusion, not confirmed source material.
- **ESSENCEBOUND ORIGINAL** — original game design decision.

## Engine and template

- GDevelop Top Down RPG example: https://gdevelop.io/en-gb/game-example/free/top-down-rpg
- GDevelop examples repository: https://github.com/GDevelopApp/GDevelop-examples
- GDevelop Top-Down Movement behaviour documentation: https://wiki.gdevelop.io/gdevelop5/behaviors/topdown/
- Project engine/editor: GDevelop browser editor, currently being operated on an Android phone.

Before reusing any external asset or code, verify the exact asset/file licence and attribution requirements. A repository-level licence may not cover every third-party asset included in a project.

## Fictional-world inspiration

- Author reading page: https://hewhofightswithmonsters.com/read
- Aethon Books series page: https://aethonbooks.com/book/he-who-fights-with-monsters/
- Penguin series page: https://www.penguin.co.uk/series/HWFWM/he-who-fights-with-monsters

Community discussions are leads for investigation, not primary canon:
- https://www.reddit.com/r/HeWhoFightsMonsters/

## Racial gift research notes

- Book 1, Chapter 15: six racial gifts are described as a general rule; some are innate and others manifest after Essence acquisition. Human, Leonid, Elf, Celestine and Outworlder details are recorded in the supplied research codex.
- Book 1, Chapter 85: human special-attack affinity, faster Essence ability advancement, latent Essence-adaptive gifts, and examples of gift evolution are recorded.
- Book 2, Chapters 67–68: Celestine racial traits and individual human gift evolutions are recorded.
- The existing secondary index lists Celestine, Draconian, Elf, Goblin, Human, Lehenik, Leonid, Merfolk, Runic, Smoulder and Valash. The index is a discovery aid, not proof of each race's full gifts.
- Detailed implementation evidence and unknown slots are tracked in `docs/data/races.json` and `docs/design/CHARACTER_CREATION.md`.
- The race-by-race evidence matrix and verification queue are documented in `docs/research/RACE_GIFT_VERIFICATION.md`.

## Multiplayer research

- GDevelop Multiplayer: https://wiki.gdevelop.io/gdevelop5/all-features/multiplayer/
- GDevelop P2P limitations: https://wiki.gdevelop.io/gdevelop5/all-features/p2p/
- THNK architecture overview: https://gdevelop.io/blog/make-multiplayer-games-easily

The GDevelop built-in lobby/authentication flow is not a pure LAN-only solution. P2P is documented as experimental and exposes peer IP addresses. THNK is a candidate for an authoritative local-host prototype, but Android LAN hosting is not verified.

## Research rules

1. Prefer the supplied books and direct primary text for canon claims.
2. Use author/publisher material for official descriptions and publication information.
3. Use secondary sources to locate topics and corroborate, not silently override primary text.
4. Mark community claims and uncertain interpretations explicitly.
5. Record page references for book-derived details where available.
6. Do not reproduce long copyrighted passages; paraphrase and cite locations.
7. Treat the game's mechanics, terminology, story, art, and characters as original unless a documented source supports a specific adaptation.
