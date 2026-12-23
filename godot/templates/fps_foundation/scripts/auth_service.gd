class_name AuthService
extends Node
## Local-development auth contract. Replace the in-memory implementation with HTTPS/OAuth/JWT in production.

signal signed_in(user: Dictionary)
signal signed_out
var current_user: Dictionary = {}
var _users := {"player@example.com": {"password": "demo", "display_name": "Player"}}

func sign_in(email: String, password: String) -> Dictionary:
    if not _users.has(email) or _users[email].password != password:
        return {"ok": false, "error": "invalid_credentials"}
    current_user = {"id": email, "email": email, "display_name": _users[email].display_name, "token": "local-dev-token"}
    signed_in.emit(current_user)
    return {"ok": true, "user": current_user}

func sign_out() -> void:
    current_user = {}
    signed_out.emit()

func is_authenticated() -> bool:
    return not current_user.is_empty()
