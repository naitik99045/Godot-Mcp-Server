# Recommended agent prompt for an FPS vertical slice

Use the Godot MCP tools to build a small, original FPS vertical slice. Do not copy Call of Duty assets, branding, maps, or proprietary code. Work in this order:

1. Inspect project status, Godot version, files, and current scene.
2. Make a plan and wait for no extra confirmation unless a destructive change is needed.
3. Create a greybox arena, collision, navigation region, player controller, weapon, bot, and match rules.
4. Add UI states for sign-in, lobby, matchmaking, loading, HUD, pause, and results.
5. Use `godot_create_box_glb` only for placeholder meshes; do not claim they are final art.
6. Run the project and inspect the scene snapshot and debug output.
7. Reproduce and fix every parse/runtime error before adding the next feature.
8. Validate the project headlessly and summarize what was tested, what remains, and which backend seams are mocks.

Success means a repeatable playable local vertical slice with explicit limitations, not an unsupported claim of a finished commercial game.
