@tool
extends EditorPlugin

const PORT := 38765
const TOKEN := "change-me"
var server := TCPServer.new()
var clients: Array[StreamPeerTCP] = []
var editor: EditorInterface
var output_lines: Array[String] = []

func _enter_tree() -> void:
    editor = get_editor_interface()
    var err := server.listen(PORT, "127.0.0.1")
    if err != OK: push_error("Godot MCP Bridge could not listen on port %d" % PORT)
    print("Godot MCP Bridge listening on http://127.0.0.1:%d" % PORT)

func _exit_tree() -> void:
    server.stop()
    for c in clients: c.disconnect_from_host()
    clients.clear()

func _process(_delta: float) -> void:
    if server.is_connection_available(): clients.append(server.take_connection())
    for c in clients.duplicate():
        if c.get_status() != StreamPeerTCP.STATUS_CONNECTED:
            clients.erase(c); continue
        c.poll()
        if c.get_available_bytes() > 0:
            var raw := c.get_string(c.get_available_bytes())
            _handle(c, raw)
            clients.erase(c)

func _handle(c: StreamPeerTCP, raw: String) -> void:
    var split := raw.split("\r\n\r\n", false, 1)
    if split.size() < 2: _reply(c, 400, {"error":"malformed HTTP request"}); return
    var head := split[0]; var body := split[1]
    var lines := head.split("\r\n"); var request := lines[0].split(" ")
    if request.size() < 2: _reply(c, 400, {"error":"bad request"}); return
    var method := request[0]; var target := request[1]; var path := target.split("?")[0]
    var token_ok := false
    for line in lines:
        if line.to_lower().begins_with("x-godot-mcp-token:"):
            token_ok = line.split(":", false, 1)[1].strip_edges() == TOKEN
    if not token_ok: _reply(c, 401, {"error":"invalid token"}); return
    var q := _query(target); var data: Dictionary = {}
    if body.length() > 0:
        var parsed = JSON.parse_string(body); if parsed is Dictionary: data = parsed
    var out = _route(method, path, q, data)
    _reply(c, 200 if not out.has("error") else 400, out)

func _route(method: String, path: String, q: Dictionary, data: Dictionary) -> Dictionary:
    if path == "/health": return {"ok":true}
    if path == "/status": return {"ok":true,"godot_version":Engine.get_version_info(),"project":ProjectSettings.get_setting("application/config/name","Unnamed"),"running":editor.is_playing_scene() or editor.is_playing_main_scene()}
    if path == "/files": return {"path":q.get("path","."),"files":_list_files(q.get("path","."))}
    if path == "/file" and method == "GET": return {"path":q.get("path",""),"content":_read_file(q.get("path",""))}
    if path == "/file" and method == "POST": return _write_file(data.get("path",""), data.get("content",""))
    if path == "/run": editor.play_main_scene() if data.get("scene","") == "" else editor.play_custom_scene(data["scene"]); return {"ok":true}
    if path == "/stop": editor.stop_playing(); return {"ok":true}
    if path == "/editor-command": return _command(data.get("command",""))
    if path == "/scene": return _scene_snapshot(bool(data.get("screenshot",false)))
    if path == "/debug": return {"lines":output_lines}
    if path == "/validate": return _validate_project()
    if path == "/asset/glb" and method == "POST": return _write_binary(data.get("path",""), Marshalls.base64_to_raw(data.get("data","")))
    return {"error":"unknown endpoint"}

func _command(command: String) -> Dictionary:
    match command:
        "play": editor.play_main_scene()
        "stop": editor.stop_playing()
        "save_all": editor.save_scene()
        "scan_filesystem": editor.get_resource_filesystem().scan()
        _: return {"error":"unsupported editor command"}
    return {"ok":true,"command":command}

func _validate_project() -> Dictionary:
    var output: Array = []
    var project_path := ProjectSettings.globalize_path("res://")
    var exit_code := OS.execute("godot", ["--headless", "--path", project_path, "--editor", "--quit"], output, true, true)
    return {"ok": exit_code == 0, "exit_code": exit_code, "output": output}

func _query(target: String) -> Dictionary:
    var result := {}; var parts := target.split("?")
    if parts.size() < 2: return result
    for pair in parts[1].split("&"):
        var kv := pair.split("=", false, 1); if kv.size() == 2: result[kv[0]] = kv[1].uri_decode()
    return result

func _safe(path: String) -> String:
    var clean := path.replace("\\", "/").strip_edges()
    if clean.begins_with("/") or ".." in clean: return ""
    return "res://" + clean.trim_prefix("res://")

func _read_file(path: String) -> String:
    var p := _safe(path); if p == "" or not FileAccess.file_exists(p): return ""
    return FileAccess.get_file_as_string(p)

func _write_file(path: String, content: String) -> Dictionary:
    var p := _safe(path); if p == "": return {"error":"unsafe path"}
    var f := FileAccess.open(p, FileAccess.WRITE); if f == null: return {"error":"cannot open file"}
    f.store_string(content); f.close(); editor.get_resource_filesystem().scan(); return {"ok":true,"path":p}

func _write_binary(path: String, bytes: PackedByteArray) -> Dictionary:
    var p := _safe(path); if p == "": return {"error":"unsafe path"}
    var f := FileAccess.open(p, FileAccess.WRITE); if f == null: return {"error":"cannot open file"}
    f.store_buffer(bytes); f.close(); editor.get_resource_filesystem().scan(); return {"ok":true,"path":p,"bytes":bytes.size()}

func _list_files(path: String) -> Array:
    var p := _safe(path); if p == "": return []
    var d := DirAccess.open(p); if d == null: return []
    var out := []; d.list_dir_begin(); var n := d.get_next()
    while n != "":
        if n != "." and n != "..": out.append(n)
        n = d.get_next()
    d.list_dir_end(); return out

func _scene_snapshot(screenshot: bool) -> Dictionary:
    var root := editor.get_edited_scene_root(); var out := {"scene":root.scene_file_path if root else "","tree":_node_info(root) if root else {}}
    if screenshot:
        var vp := editor.get_editor_viewport(); if vp:
            var img := vp.get_texture().get_image(); var path := "user://godot_mcp_editor.png"; img.save_png(path); out["screenshot_path"] = path
    return out

func _node_info(node: Node) -> Dictionary:
    var result := {"name":node.name,"type":node.get_class(),"children":[]}
    for child in node.get_children(): result["children"].append(_node_info(child))
    return result

func _reply(c: StreamPeerTCP, code: int, payload: Dictionary) -> void:
    var text := JSON.stringify(payload); var status := "OK" if code == 200 else "Error"
    c.put_data(("HTTP/1.1 %d %s\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s" % [code,status,text.to_utf8_buffer().size(),text]).to_utf8_buffer())
