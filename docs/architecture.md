# Architecture

The project has two processes. The **MCP stdio server** is started by an AI client and exposes stable, agent-friendly tools. The **Godot EditorPlugin** runs inside Godot and owns editor operations. The server forwards tool calls over loopback HTTP with a shared token; Godot remains the authority for scenes, imports, play mode, and editor state.

## Why this design

A single stdio MCP server works with Claude Code, Codex, and any client that supports the MCP tools protocol. The Godot bridge avoids fragile screen clicking for deterministic tasks while still exposing a scene snapshot and viewport screenshot for visual reasoning. File paths are constrained to `res://` and parent traversal is rejected.

## Request lifecycle

1. The agent calls `godot_status`, inspects the project, and reads existing files.
2. It writes scripts/scenes/resources or creates a procedural `.glb` through MCP.
3. It asks Godot to scan imports, run the project, inspect the scene tree, and read debug output.
4. It iterates until validation is clean. CI should still run Godot headless because no agent integration can guarantee zero errors for arbitrary game requirements.

## Security

The bridge listens only on `127.0.0.1`, requires `X-Godot-MCP-Token`, rejects absolute and `..` paths, and exposes a small allow-list of editor commands. Change the token before use. Do not bind the bridge to a public interface without adding TLS, authentication, and an explicit permission model.
