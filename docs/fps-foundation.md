# FPS foundation and production boundary

This repository now includes a reusable Godot 4 FPS foundation under `godot/templates/fps_foundation/scripts`. It is intended to let an AI agent build a playable vertical slice in an existing Godot project rather than repeatedly inventing the same systems.

## Included local systems

- **Authentication:** local demo sign-in contract with a clear replacement point for HTTPS/OAuth/JWT.
- **Lobby:** create, join, ready-state, capacity checks, and lobby signals.
- **Matchmaking:** local queue, region grouping, skill tolerance, cancellation, and match events.
- **Game rules:** score limit, round timer, team scoring, and round completion.
- **Player controller:** acceleration, gravity, jump, sprint, collision-safe movement, and health.
- **Weapons:** hitscan range, fire rate, magazine, spread hook, raycast hit reporting, and damage.
- **Bots:** detection range, attack range, cooldown, movement, and damage behavior.

## What still requires real infrastructure

A real online FPS should not trust a client with login validation, matchmaking decisions, hit confirmation, inventory, or score. Production work needs an authoritative server, account database, password hashing/identity provider, session tokens, matchmaking service, NAT/relay or dedicated servers, persistence, telemetry, rate limits, moderation, anti-cheat, and secure deployment. The local scripts deliberately mark these seams so an AI agent can replace them instead of shipping insecure client authority.

## How an AI agent should build a game

1. Inspect the target Godot project and create a feature branch or backup.
2. Add the foundation scripts as autoloads/components and define input actions.
3. Build one greybox map with navigation, spawn points, cover, and collision.
4. Add one player, one weapon, one bot, and one game mode before adding art.
5. Run Godot, inspect the scene tree, capture a viewport snapshot, and read debug output.
6. Add the UI flow: sign-in → main menu → lobby → matchmaking → loading → match → scoreboard.
7. Replace local auth/queue logic with the chosen backend and test two or more clients.
8. Run headless validation and gameplay tests on every change.

The MCP bridge enables this loop, but it does not supply licensed “COD” assets, commercial backend capacity, animation libraries, or a guarantee of zero defects.
