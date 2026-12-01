"""Mixed callback/call binding must preserve the complete compiler and LE contracts."""
import hashlib
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import qualify_c
from build_c import compile_replacements
from omf_leaf import (extract_mixed_leaf, extract_leaf, mixed32_bindings,
                      Mixed32Fragment, SCAN_WRAPPER_TEMPLATE, FORMAT_BUFFER_TEMPLATE, FORMAT_STREAM_TEMPLATE, PRINT_TEMPLATE, OPEN_STREAM_TEMPLATE, CLOSE_STREAM_TEMPLATE, TELL_STREAM_TEMPLATE, ALLOCATE_STREAM_TEMPLATE, STREAM_MODE_TEMPLATE, TEXT_BYTE_TEMPLATE, UNBUFFERED_BYTE_TEMPLATE, READ_BYTE_TEMPLATE, REFILL_STREAM_TEMPLATE, FLUSH_STREAM_TEMPLATE, template_bytes)
from test_c_abs32 import absolute
from test_c_leaf_omf import record

BINDINGS = [
    dict(kind="abs32", offset=9, symbol="read_", define="READ", target_source="src/game/read.asm"),
    dict(kind="abs32", offset=22, symbol="unread_", define="UNREAD", target_source="src/game/unread.asm"),
    dict(kind="rel32", offset=27, symbol="lot7p_scan_formatted_input_", define="ENGINE", target_source="src/game/scan_formatted_input.asm")]
FIXUP = bytes.fromhex("e4095601e4165602a41b5603")


def wrapper(code=SCAN_WRAPPER_TEMPLATE, fixup=FIXUP, symbols=("read_", "unread_", "lot7p_scan_formatted_input_"), **kwargs):
    old = record(0x8c, b"\x07_digits\0")
    names = b"".join(bytes([len(s)])+s.encode()+b"\0" for s in symbols)
    return absolute(code=code, fixup=fixup, **kwargs).replace(old, record(0x8c, names))


class MixedReferenceTests(unittest.TestCase):
    def test_input_chain_exact_forms_and_rejected_mutations(self):
        for code, sites, names, indices in (
                (UNBUFFERED_BYTE_TEMPLATE, (4,), ("refill_",), (0,)),
                (FLUSH_STREAM_TEMPLATE, (15, 71, 81, 137),
                 ("errno_", "write_", "seek_"), (0, 1, 0, 2)),
                (READ_BYTE_TEMPLATE, (10, 41, 79), ("errno_", "read_"), (0, 1, 1)),
                (REFILL_STREAM_TEMPLATE, (12, 34, 76, 120),
                 ("allocate_", "flush_", "console_", "handle_"), (0, 1, 2, 3))):
            bindings = [dict(kind="rel32", offset=site, symbol=names[index],
                             define="CALL%d" % index,
                             target_source="src/game/call%d.asm" % index)
                        for site, index in zip(sites, indices)]
            fixup = b"".join(bytes((0xa4, site, 0x56, index+1))
                             for site, index in zip(sites, indices))
            blob = wrapper(code=code, fixup=fixup, symbols=names)
            fragment = extract_mixed_leaf(blob, "convert_", bindings)
            bound = fragment.bind({"CALL%d" % i: 400+i*100 for i in set(indices)})
            for site, index in zip(sites, indices):
                self.assertEqual(int.from_bytes(bound[site:site+4], "little", signed=True),
                                 400+index*100-site-4)
            with self.assertRaises(ValueError):
                extract_leaf(blob, "convert_")
            for i in range(len(fixup)):
                changed = bytearray(fixup)
                changed[i] ^= 1
                with self.subTest(sites=sites, fixup=i), self.assertRaises(ValueError):
                    extract_mixed_leaf(wrapper(code=code, fixup=bytes(changed), symbols=names),
                                       "convert_", bindings)
            for i in range(len(code)):
                changed = bytearray(code)
                changed[i] ^= 1
                with self.subTest(sites=sites, code=i), self.assertRaises(ValueError):
                    extract_mixed_leaf(wrapper(code=bytes(changed), fixup=fixup, symbols=names),
                                       "convert_", bindings)
            for externals in (names+("unused_",), names[::-1] if len(names)>1 else ()):
                with self.subTest(sites=sites, externals=externals), self.assertRaises(ValueError):
                    extract_mixed_leaf(wrapper(code=code, fixup=fixup, symbols=externals),
                                       "convert_", bindings)
            if sites == (10, 41, 79):
                for key in ("symbol", "define", "target_source", "kind", "offset"):
                    changed = [dict(item) for item in bindings]
                    changed[2][key] = changed[2][key]+1 if key == "offset" else changed[2][key]+"x"
                    with self.subTest(field=key), self.assertRaises(ValueError):
                        mixed32_bindings(changed)
                for key in ("symbol", "define"):
                    changed = [dict(item) for item in bindings]
                    changed[0][key] = changed[1][key]
                    with self.subTest(alias=key), self.assertRaises(ValueError):
                        mixed32_bindings(changed)

    def test_flush_repeated_errno_declarations_must_agree(self):
        bindings = [dict(kind="rel32", offset=site, symbol="call%d_" % index,
                         define="CALL%d" % index, target_source="src/game/call%d.asm" % index)
                    for site, index in zip((15, 71, 81, 137), (0, 1, 0, 2))]
        for key in ("symbol", "define", "target_source", "offset", "kind"):
            changed = [dict(item) for item in bindings]
            changed[2][key] = changed[2][key]+1 if key == "offset" else changed[2][key]+"x"
            with self.subTest(key=key), self.assertRaises(ValueError):
                mixed32_bindings(changed)
        for key in ("symbol", "define"):
            for index in (1, 3):
                changed = [dict(item) for item in bindings]
                changed[index][key] = changed[0][key]
                with self.subTest(key=key, alias=index), self.assertRaises(ValueError):
                    mixed32_bindings(changed)

    def test_text_byte_repeated_external_and_rejected_changes(self):
        bindings = [dict(kind="rel32", offset=site, symbol="read_", define="READ",
                         target_source="src/game/read.asm") for site in (14, 51)]
        fixup = bytes.fromhex("a40e5601a4335601")
        blob = wrapper(code=TEXT_BYTE_TEMPLATE, fixup=fixup, symbols=("read_",))
        fragment = extract_mixed_leaf(blob, "convert_", bindings)
        self.assertEqual(len(fragment), 83)
        bound = fragment.bind({"READ": 400})
        for site in (14, 51):
            self.assertEqual(int.from_bytes(bound[site:site+4], "little", signed=True),
                             400-site-4)
        with self.assertRaises(ValueError):
            extract_leaf(blob, "convert_")
        for index in range(len(fixup)):
            changed = bytearray(fixup)
            changed[index] ^= 1
            with self.subTest(fixup=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=TEXT_BYTE_TEMPLATE, fixup=bytes(changed),
                                          symbols=("read_",)), "convert_", bindings)
        for index in range(len(TEXT_BYTE_TEMPLATE)):
            changed = bytearray(TEXT_BYTE_TEMPLATE)
            changed[index] ^= 1
            with self.subTest(code=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=bytes(changed), fixup=fixup,
                                          symbols=("read_",)), "convert_", bindings)
        for field in ("symbol", "define", "target_source"):
            changed = [dict(item) for item in bindings]
            changed[1][field] += "other"
            with self.subTest(field=field), self.assertRaises(ValueError):
                mixed32_bindings(changed)
        with self.assertRaises(ValueError):
            extract_mixed_leaf(wrapper(code=TEXT_BYTE_TEMPLATE, fixup=fixup,
                                      symbols=("read_", "unused_")), "convert_", bindings)

    def test_format_buffer_complete_bindings_and_rejected_mutations(self):
        declarations = [
            dict(kind="abs32", offset=23, symbol="emit_", define="EMIT", target_source="src/game/emit.asm"),
            dict(kind="rel32", offset=33, symbol="engine_", define="ENGINE", target_source="src/game/engine.asm")]
        fixup = bytes.fromhex("e4175601a4215602")
        blob = wrapper(code=FORMAT_BUFFER_TEMPLATE, fixup=fixup, symbols=("emit_", "engine_"))
        fragment = extract_mixed_leaf(blob, "convert_", declarations)
        self.assertEqual(len(fragment), 51)
        bound = fragment.bind({"EMIT": 1000, "ENGINE": 100})
        self.assertEqual(int.from_bytes(bound[23:27], "little"), 1000)
        self.assertEqual(int.from_bytes(bound[33:37], "little"), 63)
        with self.assertRaises(ValueError):
            extract_leaf(blob, "convert_")
        for index in range(len(fixup)):
            changed = bytearray(fixup)
            changed[index] ^= 1
            with self.subTest(index=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=FORMAT_BUFFER_TEMPLATE, fixup=bytes(changed),
                                          symbols=("emit_", "engine_")), "convert_", declarations)
        for index in (0, 23, 33):
            changed = bytearray(FORMAT_BUFFER_TEMPLATE)
            changed[index] ^= 1
            with self.subTest(index=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=bytes(changed), fixup=fixup,
                                          symbols=("emit_", "engine_")), "convert_", declarations)

    def test_stream_formatter_exact_bindings_and_fixup_rejections(self):
        bindings = [dict(kind=kind, offset=site, symbol=symbol, define=define,
                         target_source="src/game/"+define.lower()+".asm")
                    for kind, site, symbol, define in [('rel32',31,'allocate_','ALLOCATE'),
                        ('abs32',57,'emit_','EMIT'),('rel32',64,'engine_','ENGINE'),
                        ('rel32',85,'flush_','FLUSH')]]
        symbols = ("allocate_", "emit_", "engine_", "flush_")
        fixup = bytes.fromhex("a41f5601e4395602a4405603a4555604")
        blob = wrapper(code=FORMAT_STREAM_TEMPLATE, fixup=fixup, symbols=symbols)
        fragment = extract_mixed_leaf(blob, "convert_", bindings)
        self.assertEqual(len(fragment), 115)
        bound = fragment.bind(dict(ALLOCATE=100, EMIT=1000, ENGINE=200, FLUSH=300))
        self.assertEqual(int.from_bytes(bound[57:61], "little"), 1000)
        self.assertEqual(int.from_bytes(bound[85:89], "little"), 211)
        with self.assertRaises(ValueError):
            extract_leaf(blob, "convert_")
        for index in range(len(fixup)):
            changed = bytearray(fixup)
            changed[index] ^= 1
            with self.subTest(index=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=FORMAT_STREAM_TEMPLATE, fixup=bytes(changed),
                                          symbols=symbols), "convert_", bindings)
        for site in (0,31,57,64,85):
            changed = bytearray(FORMAT_STREAM_TEMPLATE)
            changed[site] ^= 1
            with self.subTest(site=site), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=bytes(changed), fixup=fixup,
                                          symbols=symbols), "convert_", bindings)

    def test_printf_wrapper_mixed_binding_and_rejected_changes(self):
        bindings = [dict(kind="abs32", offset=12, symbol="_stdout", define="STDOUT",
                         target_source="src/game/runtime_initialized_state.asm"),
                    dict(kind="rel32", offset=26, symbol="format_", define="FORMAT",
                         target_source="src/game/format_stream.asm")]
        fixup = bytes.fromhex("e40c5601a41a5602")
        blob = wrapper(code=PRINT_TEMPLATE, fixup=fixup, symbols=("_stdout", "format_"))
        fragment = extract_mixed_leaf(blob, "convert_", bindings)
        self.assertEqual(len(fragment), 36)
        bound = fragment.bind(dict(STDOUT=7326, FORMAT=100))
        self.assertEqual(int.from_bytes(bound[12:16], "little"), 7326)
        self.assertEqual(int.from_bytes(bound[26:30], "little"), 70)
        for index in range(len(fixup)):
            changed = bytearray(fixup)
            changed[index] ^= 1
            with self.subTest(index=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=PRINT_TEMPLATE, fixup=bytes(changed),
                                          symbols=("_stdout", "format_")), "convert_", bindings)
        for index in (0,12,26):
            changed = bytearray(PRINT_TEMPLATE)
            changed[index] ^= 1
            with self.subTest(index=index), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(code=bytes(changed), fixup=fixup,
                                          symbols=("_stdout", "format_")), "convert_", bindings)

    def test_stream_relative_call_groups_and_mutation_rejections(self):
        for code, sites, fixup in ((OPEN_STREAM_TEMPLATE, [4], bytes.fromhex("a4045601")),
                                  (CLOSE_STREAM_TEMPLATE, [9,18], bytes.fromhex("a4095601a4125602")),
                                  (TELL_STREAM_TEMPLATE, [8], bytes.fromhex("a4085601")),
                                  (ALLOCATE_STREAM_TEMPLATE, [4,55], bytes.fromhex("a4045601a4375602")),
                                  (STREAM_MODE_TEMPLATE, [13], bytes.fromhex("a40d5601"))):
            symbols = tuple("call%d_" % index for index in range(len(sites)))
            bindings = [dict(kind="rel32", offset=site, symbol=symbols[index],
                             define="CALL%d" % index, target_source="src/game/call%d.asm" % index)
                        for index, site in enumerate(sites)]
            blob = wrapper(code=code, fixup=fixup, symbols=symbols)
            fragment = extract_mixed_leaf(blob, "convert_", bindings)
            bound = fragment.bind({"CALL%d" % index:100 for index in range(len(sites))})
            for site in sites:
                self.assertEqual(int.from_bytes(bound[site:site+4], "little"), 100-site-4)
            with self.assertRaises(ValueError):
                extract_leaf(blob, "convert_")
            for index in range(len(fixup)):
                changed = bytearray(fixup)
                changed[index] ^= 1
                with self.subTest(sites=sites, index=index), self.assertRaises(ValueError):
                    extract_mixed_leaf(wrapper(code=code, fixup=bytes(changed), symbols=symbols),
                                       "convert_", bindings)
            for index in [0]+sites:
                changed = bytearray(code)
                changed[index] ^= 1
                with self.subTest(sites=sites, index=index), self.assertRaises(ValueError):
                    extract_mixed_leaf(wrapper(code=bytes(changed), fixup=fixup, symbols=symbols),
                                       "convert_", bindings)

    def test_all_operands_bind_and_template_is_immutable(self):
        fragment = extract_mixed_leaf(wrapper(), "convert_", BINDINGS)
        code = fragment.bind({"READ": 1000, "UNREAD": 1029, "ENGINE": 22071})
        self.assertEqual(len(code), 35)
        self.assertEqual(int.from_bytes(code[9:13], "little"), 1000)
        self.assertEqual(int.from_bytes(code[22:26], "little"), 1029)
        self.assertEqual(int.from_bytes(code[27:31], "little", signed=True), 22040)
        self.assertEqual(template_bytes(fragment), SCAN_WRAPPER_TEMPLATE)
        with self.assertRaises(ValueError):
            extract_leaf(wrapper(), "convert_")

    def test_reject_each_wrong_site_mode_target_and_extra_or_missing_fixup(self):
        cases = [None, FIXUP[:-4], FIXUP+FIXUP[:4]]
        for index in (0, 1, 3, 4, 5, 7, 8, 9, 11):
            changed = bytearray(FIXUP)
            changed[index] ^= 1
            cases.append(bytes(changed))
        for fixup in cases:
            with self.subTest(fixup=fixup), self.assertRaises(ValueError):
                extract_mixed_leaf(wrapper(fixup=fixup), "convert_", BINDINGS)

    def test_reject_changed_code_addends_symbol_order_and_extra_linker_work(self):
        cases = [wrapper(code=SCAN_WRAPPER_TEMPLATE+b"\x90"),
                 wrapper(symbols=("unread_", "read_", "engine_")),
                 wrapper(symbols=("read_", "unread_", "other_")),
                 wrapper(group=b"\x0a"), wrapper(public_type=b"\x01")]
        for index in (4, 9, 22, 27):
            changed = bytearray(SCAN_WRAPPER_TEMPLATE)
            changed[index] ^= 1
            cases.append(wrapper(code=bytes(changed)))
        cases += [wrapper(extra=record(tag, b"\0")) for tag in (0x8c, 0x9d, 0xb0, 0xa3)]
        for blob in cases:
            with self.subTest(blob=blob), self.assertRaises(ValueError):
                extract_mixed_leaf(blob, "convert_", BINDINGS)

    def test_reject_missing_invalid_and_out_of_range_definitions(self):
        fragment = extract_mixed_leaf(wrapper(), "convert_", BINDINGS)
        for defs in ({}, {"READ": True, "UNREAD": 96, "ENGINE": 100},
                     {"READ": -1, "UNREAD": 96, "ENGINE": 100},
                     {"READ": 67, "UNREAD": 1 << 32, "ENGINE": 100},
                     {"READ": 67, "UNREAD": 96, "ENGINE": (1 << 31)+31},
                     ["-DREAD=67", "-DREAD=68", "-DUNREAD=96", "-DENGINE=100"]):
            with self.subTest(defs=defs), self.assertRaises(ValueError):
                fragment.bind(defs)

    def test_reject_bad_schema_aliases_and_mode_collisions_before_compiler_jobs(self):
        bad = [[], BINDINGS[:2], [dict(x) for x in BINDINGS]]
        bad[2][0]["kind"] = "rel32"
        alias = [dict(x) for x in BINDINGS]
        alias[1]["symbol"] = alias[0]["symbol"]
        bad.append(alias)
        for declarations in bad:
            with self.subTest(declarations=declarations), self.assertRaises(ValueError):
                mixed32_bindings(declarations)
        for entry in (dict(mixed32=BINDINGS, abs32=[]), dict(mixed32=BINDINGS, rel32=[]),
                      dict(mixed32=BINDINGS, kind="data")):
            with TemporaryDirectory() as temp, patch("build_c.subprocess.run") as run:
                work = Path(temp)/"jobs"
                with self.assertRaises(ValueError):
                    compile_replacements(Path("missing"), Path("missing"), work, {"leaf.asm": entry})
                run.assert_not_called()
                self.assertFalse(work.exists())

    def test_reject_corrupt_truncated_and_trailing_object_records(self):
        blob = wrapper()
        bad = bytearray(blob)
        bad[5] ^= 1
        for changed in (bytes(bad), blob[:-1], blob+b"\0"):
            with self.subTest(changed=changed), self.assertRaises(ValueError):
                extract_mixed_leaf(changed, "convert_", BINDINGS)


class MixedQualificationTests(unittest.TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root/"release").mkdir()
        self.fragment = extract_mixed_leaf(wrapper(), "convert_", BINDINGS)
        blob = bytearray(250)
        blob[100:135] = self.fragment.bind({"READ": 67, "UNREAD": 96, "ENGINE": 100})
        (self.root/"release/game").write_bytes(blob)
        self.edition = dict(version="release", name="game", calls={"ENGINE": 100})
        self.fields = [dict(symbol="READ", target=1, width=4, delta=-33, sites=[9]),
                       dict(symbol="UNREAD", target=1, width=4, delta=-4, sites=[22])]
        rows = [dict(source="wrapper", offset=100, size=35, fields=self.fields, editions=[self.edition])]
        rows += [dict(source=name, offset=offset, size=size, fields=[], editions=[dict(self.edition)])
                 for name, offset, size in (("read", 67, 29), ("unread", 96, 4), ("scan_formatted_input", 200, 100))]
        self.entries = {"src/game/wrapper.asm": {},
                        "src/game/read.asm": dict(symbol="read_"),
                        "src/game/unread.asm": dict(symbol="unread_")}
        self.pages = [[(109, 1, 67, 4), (122, 1, 96, 4)]]
        for name, value in (("ENGINE_HELPER_LAYOUTS", rows), ("REPLACEMENTS", self.entries),
                            ("MAP_LOAD_LAYOUT", {("release", "game"): (0, 0, 0, 0x40c4)}),
                            ("TARGETS", {("release", "game"): hashlib.sha256(blob).hexdigest()})):
            patcher = patch.object(qualify_c, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        patcher = patch.object(qualify_c, "parse", side_effect=lambda blob: (None, self.pages, 0))
        patcher.start()
        self.addCleanup(patcher.stop)

    def qualify(self):
        return qualify_c.qualify(self.root, {"src/game/wrapper.asm": self.fragment})

    def test_both_callback_fields_and_foreign_engine_entry_are_recorded(self):
        row, = self.qualify()
        self.assertEqual(len(row["le_fixups"]), 2)
        self.assertEqual([x["target_offset"] for x in row["omf_abs32_targets"]], [67, 96])
        self.assertEqual(row["omf_rel32_targets"][0]["code_offset"], 200)

    def test_reject_wrong_callback_symbol_missing_callback_and_wrong_call_target(self):
        self.entries["src/game/read.asm"]["symbol"] = "other_"
        with self.assertRaises(ValueError):
            self.qualify()
        self.entries["src/game/read.asm"]["symbol"] = "read_"
        entry = self.entries.pop("src/game/read.asm")
        with self.assertRaises(ValueError):
            self.qualify()
        self.entries["src/game/read.asm"] = entry
        self.edition["calls"]["ENGINE"] = 99
        with self.assertRaisesRegex(ValueError, "different routine"):
            self.qualify()

    def test_reject_noncanonical_assembly_engine_path_and_symbol(self):
        for change in (dict(target_source="missing/scan_formatted_input.asm"),
                       dict(symbol="renamed_engine_")):
            declarations = [dict(item) for item in BINDINGS]
            declarations[2].update(change)
            names = tuple(item["symbol"] for item in declarations)
            self.fragment = extract_mixed_leaf(wrapper(symbols=names), "convert_", declarations)
            with self.subTest(change=change), self.assertRaisesRegex(ValueError, "canonical"):
                self.qualify()

    def test_reject_duplicate_callback_loader_record(self):
        self.pages[0].append(self.pages[0][0])
        with self.assertRaisesRegex(ValueError, "Duplicate LE write"):
            self.qualify()

    def test_reject_omitted_or_changed_complete_field_declarations(self):
        self.fields[0]["width"] = 2
        with self.assertRaises(ValueError):
            self.qualify()
        self.fields[0]["width"] = 4
        self.fields.pop()
        with self.assertRaises(ValueError):
            self.qualify()

    def test_reject_wrong_loader_tuples_and_writes_crossing_the_span_boundary(self):
        for pages in ([[(109, 2, 67, 4), (122, 1, 96, 4)]],
                      [[(109, 1, 68, 4), (122, 1, 96, 4)]],
                      [[(109, 1, 67, 2), (122, 1, 96, 4)]],
                      [[(109, 1, 67, 4)]],
                      [[(99, 1, 0, 2), (109, 1, 67, 4), (122, 1, 96, 4)]],
                      [[(109, 1, 67, 4), (122, 1, 96, 4), (127, 1, 200, 4)]]):
            self.pages = pages
            with self.subTest(pages=pages), self.assertRaises(ValueError):
                self.qualify()


if __name__ == "__main__":
    unittest.main()
