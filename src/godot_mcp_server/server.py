"""Dependency-free MCP stdio server that proxies tools to the Godot editor bridge."""
import base64, json, os, sys, urllib.error, urllib.request, urllib.parse
from pathlib import Path
from .glb import box_glb

URL = os.environ.get("GODOT_MCP_URL", "http://127.0.0.1:38765").rstrip("/")
TOKEN = os.environ.get("GODOT_MCP_TOKEN", "change-me")

PROMPT_FILE = Path(__file__).resolve().parent / "prompts" / "godot-game-builder.md"

TOOLS = [
 {"name":"godot_status","description":"Check the connected Godot editor and project status.","inputSchema":{"type":"object","properties":{}}},
 {"name":"godot_project_files","description":"List files in the connected Godot project.","inputSchema":{"type":"object","properties":{"path":{"type":"string","default":"."}}}},
 {"name":"godot_read_file","description":"Read a text file from the connected Godot project.","inputSchema":{"type":"object","required":["path"],"properties":{"path":{"type":"string"}}}},
 {"name":"godot_write_file","description":"Write a text file inside the connected Godot project.","inputSchema":{"type":"object","required":["path","content"],"properties":{"path":{"type":"string"},"content":{"type":"string"}}}},
 {"name":"godot_run_project","description":"Run the current Godot project or its main scene.","inputSchema":{"type":"object","properties":{"scene":{"type":"string"}}}},
 {"name":"godot_stop_project","description":"Stop the running Godot project.","inputSchema":{"type":"object","properties":{}}},
 {"name":"godot_scene_snapshot","description":"Inspect the current edited scene tree and optionally capture the editor viewport.","inputSchema":{"type":"object","properties":{"screenshot":{"type":"boolean","default":False}}}},
 {"name":"godot_debug_output","description":"Read recent Godot output and errors.","inputSchema":{"type":"object","properties":{"clear":{"type":"boolean","default":False}}}},
 {"name":"godot_validate_project","description":"Run Godot headless validation/import checks for the connected project.","inputSchema":{"type":"object","properties":{}}},
 {"name":"godot_create_box_glb","description":"Create a valid procedural box .glb mesh in the Godot project.","inputSchema":{"type":"object","required":["path"],"properties":{"path":{"type":"string"},"size":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3}}}},
 {"name":"godot_editor_command","description":"Invoke a documented Godot editor command (play, stop, save_all, scan_filesystem).","inputSchema":{"type":"object","required":["command"],"properties":{"command":{"type":"string","enum":["play","stop","save_all","scan_filesystem"]}}}},
]

def bridge(path, payload=None, method="GET"):
    data = None if payload is None else json.dumps(payload).encode()
    req = urllib.request.Request(URL + path, data=data, method=method, headers={"Content-Type":"application/json","X-Godot-MCP-Token":TOKEN})
    try:
        with urllib.request.urlopen(req, timeout=30) as r: return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        try: detail = e.read().decode()
        except Exception: detail = str(e)
        raise RuntimeError(f"Godot bridge HTTP {e.code}: {detail}")
    except Exception as e: raise RuntimeError(f"Could not reach Godot bridge at {URL}: {e}")

def call_tool(name, a):
    if name == "godot_status": return bridge("/status")
    if name == "godot_project_files": return bridge("/files?path=" + urllib.parse.quote(a.get("path",".")))
    if name == "godot_read_file": return bridge("/file?path=" + urllib.parse.quote(a["path"]))
    if name == "godot_write_file": return bridge("/file", a, "POST")
    if name == "godot_run_project": return bridge("/run", a, "POST")
    if name == "godot_stop_project": return bridge("/stop", {}, "POST")
    if name == "godot_scene_snapshot": return bridge("/scene", a)
    if name == "godot_debug_output": return bridge("/debug", a)
    if name == "godot_validate_project": return bridge("/validate", {}, "POST")
    if name == "godot_editor_command": return bridge("/editor-command", a, "POST")
    if name == "godot_create_box_glb":
        blob = box_glb(tuple(a.get("size", [1,1,1])))
        return bridge("/asset/glb", {"path":a["path"],"data":base64.b64encode(blob).decode()}, "POST")
    raise ValueError(f"Unknown tool: {name}")

def response(i, result=None, error=None):
    out = {"jsonrpc":"2.0","id":i}
    if error is not None: out["error"]={"code":-32000,"message":str(error)}
    else: out["result"]=result
    sys.stdout.write(json.dumps(out,separators=(",",":"))+"\n"); sys.stdout.flush()

def main():
    for line in sys.stdin:
        if not line.strip(): continue
        try:
            req=json.loads(line); method=req.get("method"); i=req.get("id")
            if method == "initialize": response(i,{"protocolVersion":"2024-11-05","capabilities":{"tools":{}},"serverInfo":{"name":"godot-mcp-server","version":"0.1.0"}})
            elif method == "notifications/initialized": pass
            elif method == "tools/list": response(i,{"tools":TOOLS})
            elif method == "prompts/list": response(i,{"prompts":[{"name":"godot-game-builder","description":"Reusable quality and design guidance for building genre-appropriate Godot games without placeholder map slop."}]})
            elif method == "prompts/get":
                p=req.get("params",{}); name=p.get("name")
                if name != "godot-game-builder": raise ValueError(f"Unknown prompt: {name}")
                text=PROMPT_FILE.read_text(encoding="utf-8")
                response(i,{"description":"Godot game-builder design and quality guidance","messages":[{"role":"user","content":{"type":"text","text":text}}]})
            elif method == "tools/call":
                p=req.get("params",{}); result=call_tool(p["name"],p.get("arguments",{}))
                response(i,{"content":[{"type":"text","text":json.dumps(result,indent=2)}],"isError":False})
            elif i is not None: response(i,error=f"Unsupported method: {method}")
        except Exception as e:
            if 'i' in locals() and i is not None: response(i,error=e)

if __name__ == "__main__": main()
