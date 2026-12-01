"""Resolve stdout against source placements and stored data bounds."""
import copy
import hashlib
from pathlib import Path
import sys
from types import SimpleNamespace
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c


class StdoutTargetTests(unittest.TestCase):
    def setUp(self):
        self.blob = bytearray(128)
        self.blob[16:42] = bytes.fromhex("0000000000000000000000000200000001000000000000000000")
        self.layout = SimpleNamespace(code_pages=0, data_pages=1, final_page_size=128, data_size=128)
        self.manifest = dict(format=1, assemblies=[dict(source="src/game/runtime_initialized_state.asm")],
                             images=[dict(version="retail", program="game", sha256=hashlib.sha256(self.blob).hexdigest(),
                                          pieces=[dict(assembly=0,start=142,size=26,offset=16)])])

    def resolve(self, pages=None):
        with patch.object(qualify_c, "parse", return_value=(self.layout, pages or [], 0)):
            return qualify_c.printf_stream_target(bytes(self.blob), self.manifest, "retail", "game")

    def test_binding_populates_definition_and_checks_edition_value(self):
        binding = SimpleNamespace(target_source="src/game/runtime_initialized_state.asm",
                                  kind="abs32", offset=12, symbol="_lot7p_printf_stream", define="PRINTF_STREAM")
        fragment = SimpleNamespace(bindings=[binding])
        fields = [dict(symbol="PRINTF_STREAM", target=2, width=2, delta=None, sites=[12])]
        edition = dict(values={"PRINTF_STREAM": 16})
        definitions = {}
        with patch.object(qualify_c, "printf_stream_target", return_value=16), patch.object(Path, "read_text", return_value="{}"):
            expected, absolute, relative = qualify_c.mixed_leaf_targets(
                fragment, dict(fields=fields), edition, None, 0, "retail", "game", definitions, bytes(self.blob))
            self.assertEqual(definitions, {"PRINTF_STREAM":16})
            self.assertEqual(expected, {12:(2,16,2)})
            self.assertEqual(relative, [])
            for value in (15, None):
                edition["values"]["PRINTF_STREAM"] = value
                with self.subTest(value=value), self.assertRaises(ValueError):
                    qualify_c.mixed_leaf_targets(fragment, dict(fields=fields), edition,
                                                None, 0, "retail", "game", {}, bytes(self.blob))

    def test_exact_record_resolves_and_malformed_placements_fail(self):
        self.assertEqual(self.resolve(), 16)
        piece = self.manifest["images"][0]["pieces"][0]
        for key, value in (("start",143),("size",25),("offset",120)):
            old = piece[key]
            piece[key] = value
            with self.subTest(key=key), self.assertRaises(ValueError):
                self.resolve()
            piece[key] = old
        self.manifest["images"][0]["pieces"].append(copy.deepcopy(piece))
        with self.assertRaises(ValueError):
            self.resolve()

    def test_identity_record_mutation_bounds_and_overlapping_fixups_fail(self):
        self.blob[16] = 1
        with self.assertRaises(ValueError):
            self.resolve()
        self.manifest["images"][0]["sha256"] = hashlib.sha256(self.blob).hexdigest()
        with self.assertRaises(ValueError):
            self.resolve()
        self.blob[16] = 0
        self.manifest["images"][0]["sha256"] = hashlib.sha256(self.blob).hexdigest()
        self.layout.data_size = 20
        with self.assertRaises(ValueError):
            self.resolve()
        self.layout.data_size = 128
        with self.assertRaises(ValueError):
            self.resolve([[(15,2,0,2)]])
