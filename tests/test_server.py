import json, struct, unittest
from godot_mcp_server.glb import box_glb

class TestGLB(unittest.TestCase):
    def test_valid_header_and_json_chunk(self):
        b = box_glb((2,3,4))
        self.assertEqual(b[:4], b"glTF")
        self.assertEqual(struct.unpack_from("<I", b, 4)[0], 2)
        chunk_len = struct.unpack_from("<I", b, 12)[0]
        self.assertEqual(b[16:20], b"JSON")
        doc = json.loads(b[20:20+chunk_len].rstrip(b"\x00"))
        self.assertEqual(doc["asset"]["version"], "2.0")
        self.assertEqual(struct.unpack_from("<I", b, 8)[0], len(b))

if __name__ == "__main__": unittest.main()
