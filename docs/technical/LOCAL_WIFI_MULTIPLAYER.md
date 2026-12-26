# Essencebound — Local Wi-Fi Multiplayer Architecture

**Status:** Research and architecture proposal; no networking code integrated or tested.

## Requirement

Players should be able to host a session on one Android phone and join from other phones connected to the same Wi-Fi network. The first version should support a small cooperative party, not an MMO.

## GDevelop options assessed

### Built-in GDevelop Multiplayer

The built-in multiplayer feature provides lobbies, player authentication, object ownership and synchronization. Its lobby/authentication flow uses GDevelop-managed infrastructure and accounts. It is useful for online multiplayer, but it does not by itself meet a strict offline/local-Wi-Fi requirement.

### GDevelop P2P extension

The P2P extension is documented as experimental. It requires a broker for peer discovery/signalling, connects peers directly where possible, exposes peer IP addresses, and is explicitly not authoritative against cheating. Do not use it as the default for a game where boss rewards, character progression and Essence rolls must be trusted.

### THNK

THNK is the strongest candidate to prototype because it separates authoritative game logic from networking adapters. Its documented adapters include P2P and Geckos.io/IP-based networking. The Geckos path is a better match for a local host address, but it requires a running server process. Hosting that process on an Android phone, keeping it alive during gameplay, and accepting connections over the local network are not yet verified.

## Recommended prototype

1. Create a separate two-player test scene; do not modify the main RPG scene.
2. Start a local authoritative THNK/Geckos server on a host device or test host.
3. Join from a second Android phone using the host's local IP and port, entered manually or shared as a QR code.
4. Test with internet disconnected while both phones remain on the same Wi-Fi network. This proves whether the flow is genuinely LAN-only.
5. Test Android network permissions, Wi-Fi changes, app background/resume, disconnect, reconnect, latency and packet loss.
6. Only after this succeeds, test hosting the server process on the host Android phone (for example via a separate Termux process). Do not assume this works until measured on-device.

## Authority and synchronization rules

- Host is authoritative for shared world state, combat outcomes, boss eligibility, boss reward rolls, Essence claims, and racial-gift evolutions.
- Clients send intent, not final outcomes: movement input, interaction request, ability activation request.
- Host validates range, cooldown, resources, targets, equipment and encounter state.
- Host broadcasts accepted state changes and stable event IDs.
- Each player owns their private character save; host stores shared world/session state.
- A reward claim uses a unique encounter/player claim ID and is committed before reveal animation. Reconnect must return the same pending or completed reward.
- The first version ends or pauses cleanly if the host disconnects. Host migration is deferred.

## Persistence

- Character save: race, background, attributes, racial gifts/evolution history, skills, equipment, Essences and tutorial progress.
- Session save: world seed/state, party membership, boss encounter state, encounter reward claim ledger.
- Use schema versions and migrations. Never let a joining client overwrite host-authoritative state.

## Acceptance tests

- Two Android phones join over the same Wi-Fi.
- Both can move and see the other player without unacceptable jitter.
- A client cannot forge its attributes, race, background, Essence or boss reward.
- Killing a boss produces one consistent reward claim per eligible player.
- Disconnecting during the reveal does not reroll the reward.
- Restarting the host restores or safely closes the session.
- With internet disconnected, the tested LAN flow still works if “local-only” is a release requirement.

## Source notes

- GDevelop Multiplayer: https://wiki.gdevelop.io/gdevelop5/all-features/multiplayer/
- GDevelop P2P: https://wiki.gdevelop.io/gdevelop5/all-features/p2p/
- THNK overview: https://gdevelop.io/blog/make-multiplayer-games-easily

The P2P documentation warns that the feature is experimental and exposes client IP addresses. The built-in multiplayer documentation describes GDevelop lobbies/authentication. THNK's architecture and adapter choice are a promising direction, not a verified Android LAN implementation.
