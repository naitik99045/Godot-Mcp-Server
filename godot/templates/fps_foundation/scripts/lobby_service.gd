class_name LobbyService
extends Node
## Deterministic local lobby state. A production version should replicate this from a server.

signal lobby_changed(lobby: Dictionary)
var lobby := {"id": "local-lobby", "host_id": "", "members": [], "max_players": 10, "ready": {}}

func create(user_id: String, max_players: int = 10) -> Dictionary:
    lobby = {"id": "local-lobby", "host_id": user_id, "members": [user_id], "max_players": max_players, "ready": {user_id: false}}
    lobby_changed.emit(lobby)
    return lobby

func join(user_id: String) -> Dictionary:
    if lobby.members.size() >= int(lobby.max_players): return {"ok": false, "error": "lobby_full"}
    if not lobby.members.has(user_id):
        lobby.members.append(user_id); lobby.ready[user_id] = false; lobby_changed.emit(lobby)
    return {"ok": true, "lobby": lobby}

func set_ready(user_id: String, value: bool) -> void:
    if lobby.members.has(user_id): lobby.ready[user_id] = value; lobby_changed.emit(lobby)
