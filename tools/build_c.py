"""Compile qualified C leaves; reject object features without binding support."""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
FLAGS = ("-3r", "-mf", "-s", "-os")
TOOL_HASHES = {
    "wcc386.exe": "1b97a68f7b8a3efd89b05f64ce99836b1e533f398699305f96dc423254939d6a",
    "w32run.exe": "f3b2864d171319728baaf95c1188e7b98d5b9ce2bb13768b5272e3ec5c94f4f4",
    "dosbox.exe": "c519d2bea066a11fae2c3c5baab4ec7c08db5b92200aa7dd7bc348682262e59e",
}
REPLACEMENTS = {
    "src/game/runtime_zero_result.asm": {
        "source": "src/c/runtime_zero_result.c",
        "symbol": "lot7p_runtime_zero_result_",
        "size": 3,
        "sha256": "251447ee91a9067dcd6ab96703133f617565974cd6c4819021760c4688c91abf",
    },
    "src/game/absolute_integer.asm": {
        "source": "src/c/absolute.c",
        "symbol": "lot7p_absolute_",
        "size": 7,
        "sha256": "64ff6e3457e66ec82aabbfe015aa2e6166907a0acd3c382470201d975765e1eb",
    },
    "src/game/absolute_long.asm": {
        "source": "src/c/absolute.c",
        "symbol": "lot7p_absolute_",
        "size": 7,
        "sha256": "64ff6e3457e66ec82aabbfe015aa2e6166907a0acd3c382470201d975765e1eb",
    },
}


def extract_leaf(blob, symbol):
    """Read checksummed OMF32, allowing only one public, contiguous CODE leaf.

    This is deliberately not a general linker. Relocations, externals, nonempty
    data, iterated/communal data, and unsupported records require new qualification.
    """
    names, segments, publics, chunks = [""], [], [], []
    cursor, ended = 0, False

    def index(data, at):
        value = data[at]
        if value & 0x80:
            return ((value & 0x7f) << 8) | data[at+1], at+2
        return value, at+1

    try:
        while cursor < len(blob):
            if ended or cursor+3 > len(blob):
                raise ValueError("Truncated OMF or bytes after MODEND")
            tag = blob[cursor]
            size = int.from_bytes(blob[cursor+1:cursor+3], "little")
            end = cursor+3+size
            if size < 1 or end > len(blob) or sum(blob[cursor:end]) & 255:
                raise ValueError("Invalid OMF record length/checksum")
            data = blob[cursor+3:end-1]
            cursor = end
            if tag == 0x96:  # LNAMES
                at = 0
                while at < len(data):
                    count = data[at]
                    if at+1+count > len(data):
                        raise ValueError("Truncated OMF name")
                    names.append(data[at+1:at+1+count].decode("ascii"))
                    at += 1+count
            elif tag == 0x99:  # SEGDEF32; relocatable, use32
                if data[0] >> 5 == 0 or not data[0] & 1 or data[0] & 2:
                    raise ValueError("Unsupported segment attributes")
                length = int.from_bytes(data[1:5], "little")
                name, at = index(data, 5)
                kind, at = index(data, at)
                overlay, at = index(data, at)
                if at != len(data):
                    raise ValueError("Unexpected SEGDEF32 payload")
                segments.append((length, names[name], names[kind], names[overlay]))
            elif tag == 0x91:  # PUBDEF32
                group, at = index(data, 0)
                segment, at = index(data, at)
                if segment == 0:
                    raise ValueError("Absolute public is not a leaf")
                while at < len(data):
                    count = data[at]
                    name = data[at+1:at+1+count].decode("ascii")
                    at += 1+count
                    if at+4 > len(data):
                        raise ValueError("Truncated public offset")
                    offset = int.from_bytes(data[at:at+4], "little")
                    type_index, at = index(data, at+4)
                    publics.append((name, segment, offset))
            elif tag == 0xa1:  # LEDATA32
                segment, at = index(data, 0)
                if at+4 > len(data):
                    raise ValueError("Truncated LEDATA32 offset")
                offset = int.from_bytes(data[at:at+4], "little")
                chunks.append((segment, offset, data[at+4:]))
            elif tag == 0x8a:  # MODEND, no explicit entry
                if data != b"\0":
                    raise ValueError("Unexpected OMF entry point")
                ended = True
            elif tag not in (0x80, 0x88, 0x9a):  # THEADR, COMENT, GRPDEF
                raise ValueError(f"Unsupported OMF record {tag:#x}; no fixup binder")
        code_segments = [i+1 for i, (_, name, kind, _) in enumerate(segments)
                         if name == "_TEXT" and kind == "CODE"]
        if not ended or len(code_segments) != 1:
            raise ValueError("Expected one complete CODE leaf")
        code_index = code_segments[0]
        length = segments[code_index-1][0]
        if publics != [(symbol, code_index, 0)] or any(
                size for i, (size, _, _, _) in enumerate(segments, 1) if i != code_index):
            raise ValueError("Unexpected public, nonzero entry offset, or data segment")
        code, written = bytearray(length), bytearray(length)
        for segment, offset, payload in chunks:
            if segment != code_index or offset+len(payload) > length:
                raise ValueError("LEDATA outside the CODE leaf")
            if any(written[offset:offset+len(payload)]):
                raise ValueError("Overlapping LEDATA")
            code[offset:offset+len(payload)] = payload
            written[offset:offset+len(payload)] = b"\1" * len(payload)
        if not length or not all(written):
            raise ValueError("Uninitialized CODE bytes")
        return bytes(code)
    except (IndexError, UnicodeDecodeError) as error:
        raise ValueError("Malformed OMF index or name") from error


def compile_replacements(wcc386, dosbox, work):
    """Compile pinned sources windowlessly; retain logs/object/code/evidence."""
    wcc386, dosbox = Path(wcc386).resolve(strict=True), Path(dosbox).resolve(strict=True)
    tools = {"wcc386.exe": wcc386, "w32run.exe": wcc386.with_name("w32run.exe"),
             "dosbox.exe": dosbox}
    for name, path in tools.items():
        if hashlib.sha256(path.read_bytes()).hexdigest() != TOOL_HASHES[name]:
            raise ValueError(f"Unqualified tool identity: {name}")
    if wcc386.name.lower() != "wcc386.exe" or wcc386.parent.name.lower() != "binw":
        raise ValueError("Expected Watcom root/binw/wcc386.exe")
    results = {}
    for number, (assembly, entry) in enumerate(REPLACEMENTS.items()):
        directory = (Path(work) / f"c{number:03}").resolve()
        directory.mkdir(parents=True, exist_ok=False)
        source = ROOT / entry["source"]
        shutil.copyfile(source, directory / "LEAF.C")
        batch = ("@echo off\nset PATH=W:\\BINW\nset WATCOM=W:\\\nc:\n"
                 "W:\\BINW\\WCC386.EXE LEAF.C " + " ".join(FLAGS) +
                 " -fo=LEAF.OBJ >COMPILE.LOG\nif errorlevel 1 goto failed\n"
                 "echo OK>STATUS.TXT\ngoto done\n:failed\necho FAILED>STATUS.TXT\n:done\nexit\n")
        (directory / "BUILD.BAT").write_text(batch, encoding="ascii", newline="\r\n")
        config = "[sdl]\nfullscreen=false\noutput=texture\n[dosbox]\nmemsize=32\n[cpu]\ncycles=max\n[mixer]\nnosound=true\n"
        (directory / "DOSBOX.CONF").write_text(config, encoding="ascii", newline="\n")
        environment = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
        command = [str(dosbox), "-conf", str(directory / "DOSBOX.CONF"), "-noautoexec",
                   "-noconsole", "-c", f'mount c "{directory}"', "-c",
                   f'mount w "{wcc386.parent.parent}"', "-c", "c:", "-c", "call build.bat"]
        with (directory / "HOST.LOG").open("wb") as log:
            subprocess.run(command, env=environment, stdout=log, stderr=subprocess.STDOUT,
                           creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
                           check=True, timeout=120)
        if (directory / "STATUS.TXT").read_text(encoding="ascii").strip() != "OK":
            raise ValueError(f"C compilation failed; see {directory / 'COMPILE.LOG'}")
        obj = (directory / "LEAF.OBJ").read_bytes()
        code = extract_leaf(obj, entry["symbol"])
        if len(code) != entry["size"] or hashlib.sha256(code).hexdigest() != entry["sha256"]:
            raise ValueError(f"{entry['source']}: unqualified compiler bytes")
        (directory / "LEAF.BIN").write_bytes(code)
        evidence = dict(entry, flags=FLAGS, tools=TOOL_HASHES, assembly=assembly,
                        source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
                        object_sha256=hashlib.sha256(obj).hexdigest(), omf_fixups=0)
        (directory / "EVIDENCE.JSON").write_text(json.dumps(evidence, indent=2)+"\n",
                                                  encoding="utf-8", newline="\n")
        results[assembly] = code
    return results
