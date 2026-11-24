"""Compile qualified C leaves; reject object features without binding support."""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess

from omf_leaf import (bind_replacement, extract_leaf, extract_relocatable_leaf,
                      template_bytes, Rel32Fragment)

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
    "src/game/hex_digit.asm": {
        "source": "src/c/hex_digit.c",
        "symbol": "lot7p_hex_digit_",
        "size": 12,
        "sha256": "d23d267fbffd6753e152a0183bb527fbe18f93292e4fe7bf3ca7a63c88fbf95a",
    },
    "src/game/ascii_uppercase.asm": {
        "source": "src/c/ascii_uppercase.c",
        "symbol": "lot7p_ascii_uppercase_",
        "size": 14,
        "sha256": "b4d460be978b80eba17160f338372e375c48b5d328c230be2f6ad16f320b5e40",
    },
    "src/game/extended_rounding_masks.asm": {
        "source": "src/c/extended_rounding_masks.c",
        "symbol": "_lot7p_extended_rounding_masks",
        "kind": "data",
        "size": 128,
        "sha256": "a350af5fb595cd9c22368e259dc2c12186bd1c60341ee48acc8bc72c26089f05",
    },
    "src/game/integer_digits.asm": {
        "source": "src/c/integer_digits.c",
        "symbol": "_lot7p_integer_digits",
        "kind": "data",
        "size": 37,
        "sha256": "be149e90794daca621037591f18f882d29a217dee550adbd1a9ed33080a7e664",
    },
    "src/game/scan_integer_digits.asm": {
        "source": "src/c/integer_digits.c",
        "symbol": "_lot7p_integer_digits",
        "kind": "data",
        "size": 37,
        "sha256": "be149e90794daca621037591f18f882d29a217dee550adbd1a9ed33080a7e664",
    },
    "src/game/dma_channel_descriptors.asm": {
        "source": "src/c/dma_channel_descriptors.c",
        "symbol": "_lot7p_dma_channels",
        "kind": "data",
        "size": 256,
        "sha256": "e0831cc677e720e64523893974b6c63d036b186bfe403464bd2d7aba932916a2",
    },
    "src/game/runtime_zero_forward.asm": {
        "source": "src/c/runtime_zero_forward.c",
        "symbol": "lot7p_runtime_zero_forward_",
        "size": 5,
        "sha256": "e8ebd827d1f36d7cfa5e5220610aa6370284d1589989363f48ac40166362d449",
        "rel32": [{"offset": 1, "symbol": "lot7p_runtime_zero_result_",
                   "define": "FUNCTION_3BAC2", "target_source": "src/game/runtime_zero_result.asm"}],
    },
    "src/game/random_seed.asm": {
        "source": "src/c/random_seed.c",
        "symbol": "lot7p_random_seed_",
        "size": 16,
        "sha256": "9936fb066128a4b5137b50626da1316e61b83f836781726b700955f39d377beb",
        "rel32": [
            {
                "offset": 4,
                "symbol": "lot7p_random_state_address_",
                "define": "RANDOM_STATE_ADDRESS",
                "target_source": "src/game/random_state_address.asm"
            }
        ]
    },
    "src/game/random_next.asm": {
        "source": "src/c/random_next.c",
        "symbol": "lot7p_random_next_",
        "size": 36,
        "sha256": "a917c77d7f8d823be8463265ee3a373bef4f38d32990107f2e89e36b6e130141",
        "rel32": [{"offset": 2, "symbol": "lot7p_random_state_address_",
                   "define": "RANDOM_STATE_ADDRESS", "target_source": "src/game/random_state_address.asm"}],
    },
}


def c_attribution(manifest, compiled):
    """Count actual C placements once, separating instructions and constants.

    Call only after build_all has accepted every complete image hash. A declared
    replacement that was not compiled/used contributes no C bytes.
    """
    images = []
    for image in manifest["images"]:
        labels = bytearray(image["size"])
        for piece in image["pieces"]:
            source = manifest["assemblies"][piece["assembly"]]["source"]
            if source not in compiled:
                continue
            kind = REPLACEMENTS[source].get("kind", "code")
            if kind not in ("code", "data"):
                raise ValueError("Unsupported C attribution kind")
            tag = 1 if kind == "code" else 2
            for offset in range(piece["offset"], piece["offset"]+piece["size"]):
                if labels[offset] not in (0, tag):
                    raise ValueError("Conflicting C code/data attribution")
                labels[offset] = tag
        code, data = labels.count(1), labels.count(2)
        images.append(dict(version=image["version"], program=image["program"],
                           size=image["size"], sha256=image["sha256"],
                           c_code_bytes=code, c_data_bytes=data, c_total_bytes=code+data,
                           c_percent=100*(code+data)/image["size"]))
    total = sum(image["size"] for image in images)
    code = sum(image["c_code_bytes"] for image in images)
    data = sum(image["c_data_bytes"] for image in images)
    return dict(format=1, mode="mixed-c-assembly" if compiled else "assembly",
                images=images, total_file_bytes=total, c_code_bytes=code,
                c_data_bytes=data, c_total_bytes=code+data,
                c_percent=100*(code+data)/total)



def compile_replacements(wcc386, dosbox, work, entries=None):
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
    entries = REPLACEMENTS if entries is None else entries
    for number, (assembly, entry) in enumerate(entries.items()):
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
        fragment = (extract_relocatable_leaf(obj, entry["symbol"], entry["rel32"])
                    if entry.get("rel32") else extract_leaf(obj, entry["symbol"]))
        code = template_bytes(fragment)
        if len(code) != entry["size"] or hashlib.sha256(code).hexdigest() != entry["sha256"]:
            raise ValueError(f"{entry['source']}: unqualified compiler bytes")
        (directory / "LEAF.BIN").write_bytes(code)
        evidence = dict(entry, flags=FLAGS, tools=TOOL_HASHES, assembly=assembly,
                        source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
                        object_sha256=hashlib.sha256(obj).hexdigest(),
                        omf_fixups=len(fragment.bindings) if isinstance(fragment, Rel32Fragment) else 0)
        (directory / "EVIDENCE.JSON").write_text(json.dumps(evidence, indent=2)+"\n",
                                                  encoding="utf-8", newline="\n")
        results[assembly] = fragment
    return results
