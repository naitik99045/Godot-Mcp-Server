"""Small dependency-free GLB writer for procedural primitive assets."""
import base64, json, struct

def _pad(data: bytes, n: int = 4) -> bytes:
    return data + b"\x00" * ((n - len(data) % n) % n)

def box_glb(size=(1.0, 1.0, 1.0)) -> bytes:
    sx, sy, sz = [float(x) / 2 for x in size]
    # 24 face vertices, indexed into 12 triangles; face normals are duplicated.
    faces = [
        ((0,0,1), [(-sx,-sy,sz),(sx,-sy,sz),(sx,sy,sz),(-sx,sy,sz)]),
        ((0,0,-1), [(sx,-sy,-sz),(-sx,-sy,-sz),(-sx,sy,-sz),(sx,sy,-sz)]),
        ((1,0,0), [(sx,-sy,sz),(sx,-sy,-sz),(sx,sy,-sz),(sx,sy,sz)]),
        ((-1,0,0), [(-sx,-sy,-sz),(-sx,-sy,sz),(-sx,sy,sz),(-sx,sy,-sz)]),
        ((0,1,0), [(-sx,sy,sz),(sx,sy,sz),(sx,sy,-sz),(-sx,sy,-sz)]),
        ((0,-1,0), [(-sx,-sy,-sz),(sx,-sy,-sz),(sx,-sy,sz),(-sx,-sy,sz)]),
    ]
    positions, normals, indices = [], [], []
    for normal, verts in faces:
        start = len(positions) // 3
        for v in verts: positions.extend(v); normals.extend(normal)
        indices.extend([start,start+1,start+2,start,start+2,start+3])
    pos = struct.pack("<" + "f"*len(positions), *positions)
    nor = struct.pack("<" + "f"*len(normals), *normals)
    ind = struct.pack("<" + "H"*len(indices), *indices)
    pos_off, nor_off, ind_off = 0, len(pos), len(pos)+len(nor)
    bin_blob = _pad(pos + nor + ind)
    root = {"asset":{"version":"2.0","generator":"godot-mcp-server"},"scene":0,
      "scenes":[{"nodes":[0]}],"nodes":[{"mesh":0,"name":"Box"}],
      "meshes":[{"name":"Box","primitives":[{"attributes":{"POSITION":0,"NORMAL":1},"indices":2}]}],
      "buffers":[{"byteLength":len(bin_blob)}],
      "bufferViews":[{"buffer":0,"byteOffset":pos_off,"byteLength":len(pos)},
                       {"buffer":0,"byteOffset":nor_off,"byteLength":len(nor)},
                       {"buffer":0,"byteOffset":ind_off,"byteLength":len(ind),"target":34963}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":len(positions)//3,"type":"VEC3","min":[-sx,-sy,-sz],"max":[sx,sy,sz]},
                    {"bufferView":1,"componentType":5126,"count":len(normals)//3,"type":"VEC3"},
                    {"bufferView":2,"componentType":5123,"count":len(indices),"type":"SCALAR"}]}
    js = _pad(json.dumps(root,separators=(",",":"), ensure_ascii=False).encode(), 4)
    chunk = struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(bin_blob), b"BIN\x00") + bin_blob
    return struct.pack("<4sII", b"glTF", 2, 12+len(chunk)) + chunk
