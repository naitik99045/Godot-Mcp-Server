# Godot MCP Server

A portable Model Context Protocol server that connects Claude Code, Codex, Antigravity, and other MCP clients to the Godot 4 editor. It gives an AI agent structured access to the project filesystem, current scene tree, editor viewport snapshot, play/stop controls, debug output, validation hooks, and deterministic procedural `.glb` mesh creation.

> This is an automation bridge, not a promise that arbitrary game requests are error-free. The intended workflow is inspect → edit → import → run → inspect errors → fix → validate, with Godot headless CI as the final authority.

## Features

- Standard MCP over stdin/stdout; no vendor-specific agent SDK required.
- Godot 4 EditorPlugin bridge on loopback HTTP with a shared token.
- Safe `res://` file reads/writes and project file listing.
- Scene tree inspection and optional editor viewport screenshot path.
- Run/stop project, save/scan filesystem, debug output, and validation hooks.
- Dependency-free procedural `.glb` writer as a foundation for richer asset generators.
- Reusable FPS vertical-slice foundation for local auth, lobbies, matchmaking, player movement, weapons, game rules, and bots.
- Standard MCP prompt `godot-game-builder` for genre-aware design, recoil/reload behavior, rich colored environments, building interiors, map composition, abilities, settings, UI flows, and visual/gameplay quality gates.
- Example configurations for Claude Code, Codex, and Antigravity.

## Quick start

1. Copy `godot/addons/godot_mcp` into your Godot project's `addons/` directory.
2. Enable **Godot MCP Bridge** in **Project Settings → Plugins**.
3. Change `TOKEN` in `godot_mcp.gd`, then use the same value as `GODOT_MCP_TOKEN` in the MCP client configuration.
4. From this repository, run `python3 -m venv .venv && . .venv/bin/activate && pip install -e .`.
5. Add one of the files in `examples/` to the corresponding client configuration, or adapt its command/args.
6. Start the client and call `godot_status`.

The default bridge URL is `http://127.0.0.1:38765`. Override it with `GODOT_MCP_URL` if needed.

## Available tools

`godot_status`, `godot_project_files`, `godot_read_file`, `godot_write_file`, `godot_run_project`, `godot_stop_project`, `godot_scene_snapshot`, `godot_debug_output`, `godot_validate_project`, `godot_create_box_glb`, and `godot_editor_command`.

The MCP prompt `godot-game-builder` can be loaded through `prompts/list` and `prompts/get`. It teaches the agent to choose systems based on the requested genre instead of blindly adding FPS mechanics to every game, and explicitly rejects unfinished single-color box maps as a final result. It now includes sports/football, open-world, RPG, strategy, racing, platformer, survival, horror, puzzle, MMO/co-op, and Android/mobile production guidance.

## Agent operating guidance

For 2D or 3D game creation, agents should first inspect the existing project and Godot version, make small atomic changes, scan imports, run the project, inspect debug output, and only then continue. For 3D assets, create `.glb` files under `res://assets/`, verify the import in Godot, and instance them from a scene/script. Keep generated code idiomatic GDScript, use explicit node paths, and never overwrite unrelated user files.

See [docs/architecture.md](docs/architecture.md) for the security and lifecycle design.

For the FPS-specific systems and production multiplayer boundary, see [docs/fps-foundation.md](docs/fps-foundation.md) and [docs/agent-fps-workflow.md](docs/agent-fps-workflow.md). These modules are original starter systems and local mocks; online authentication, matchmaking, authoritative servers, persistence, anti-cheat, and commercial-quality art still require real services and testing.

## Development

```bash
python3 -m unittest discover -s tests -v
python3 -m godot_mcp_server
```

## License

MIT
