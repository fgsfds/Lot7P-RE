"""Recover the already-pinned Watcom 9.5b tools from original local media.

No network access or installation. Uses a fresh output directory and two serial,
windowless DOSBox jobs, then verifies the exact existing compiler/runtime pins.
The caller must hold the workspace compiler/DOSBox lease; concurrent invocations
are not serialized by this tool.
"""
import argparse
import hashlib
from io import BytesIO
import json
import os
from pathlib import Path
import subprocess
import zipfile
from build_c import LEGACY_TOOL_HASHES, LEGACY_FLAGS, TOOL_HASHES

ARCHIVE_SHA256 = "7844d74f6f6f3ce95c7a0c92f7393c5d8fa200ecf26e5069ba7e93051e21672f"
WPACK_SHA256 = "bd223fac731fdb087aa4445077abfa78d6ab4adf4f345c73b44ac2e6a08ebf92"
BASE_PATCHER_SHA256 = "a239a37298851819b110e3eaadfe48737015216b0c7bb0056ea62f5406f82ec5"
PATCHED_PATCHER_SHA256 = "97f723add62d9734f369a01ca7e87bcebcce276abdb5cc6d47a3dc2fbec0060f"
MEDIA = {
    "32/06/WCC386.DOS": "WCC386.DOS",
    "32/06/DOS4GW.WPK": "DOS4GW.WPK",
    "32/03/BPATCH.WPK": "BPATCH.WPK",
    "32/Patch/A/BPATCHB.A": "BPATCHB.A",
    "32/Patch/A/WCC386D.A": "WCC386D.A",
    "32/Patch/B/WCC386D.B": "WCC386D.B",
    "32/Patch/A/DOS4GW.A": "DOS4GW.A",
    "32/Patch/B/DOS4GW.B": "DOS4GW.B",
}


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def checked_bytes(path, expected, label):
    data = Path(path).read_bytes()
    if sha256(data) != expected:
        raise ValueError(f"Unqualified {label} identity")
    return data


def run_dosbox(dosbox, stage, phase, commands):
    """Each owned process is waited/reaped before the next phase can start."""
    status = phase + ".ST"
    batch = ("@echo off\nset PATH=C:\\\n" +
             "".join(command+f" >>{phase}.LOG\nif errorlevel 1 goto failed\n"
                     for command in commands) +
             f"echo OK>{status}\ngoto done\n:failed\necho FAILED>{status}\n:done\nexit\n")
    (stage/(phase+".BAT")).write_text(batch, encoding="ascii", newline="\r\n")
    command = [str(dosbox), "-conf", str(stage/"DOSBOX.CONF"), "-noautoexec",
               "-noconsole", "-c", f'mount c "{stage}"', "-c", "c:", "-c",
               "call "+phase+".bat"]
    environment = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
    with (stage/(phase+"-HOST.LOG")).open("wb") as log:
        subprocess.run(command, env=environment, stdout=log, stderr=subprocess.STDOUT,
                       creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
                       check=True, timeout=120)
    if (stage/status).read_text(encoding="ascii").strip() != "OK":
        raise ValueError(f"Recovery {phase} failed; see {stage/(phase+'.LOG')}")


def recover(archive, wpack, dosbox, output):
    requested = Path(output).absolute()
    try:
        requested.lstat()
    except FileNotFoundError:
        pass
    else:
        raise ValueError("Recovery requires a fresh output directory")
    output = requested.resolve()
    # Read immutable validated inputs before creating or executing anything.
    archive_data = checked_bytes(archive, ARCHIVE_SHA256, "9.5 media archive")
    wpack_data = checked_bytes(wpack, WPACK_SHA256, "WPACK helper")
    dosbox = Path(dosbox).resolve(strict=True)
    checked_bytes(dosbox, TOOL_HASHES["dosbox.exe"], "DOSBox")
    with zipfile.ZipFile(BytesIO(archive_data)) as media:
        payloads = {name: media.read(source) for source, name in MEDIA.items()}
    output.mkdir(parents=True, exist_ok=False)
    stage = output/"recovery"
    stage.mkdir()
    for name, data in payloads.items():
        (stage/name).write_bytes(data)
    (stage/"WPACK.EXE").write_bytes(wpack_data)
    (stage/"DOSBOX.CONF").write_text(
        "[sdl]\nfullscreen=false\noutput=texture\n[dosbox]\nmemsize=32\n"
        "[cpu]\ncycles=max\n[mixer]\nnosound=true\n", encoding="ascii")
    run_dosbox(dosbox, stage, "UNPACK", ["wpack WCC386.DOS", "wpack DOS4GW.WPK", "wpack BPATCH.WPK"])
    patcher = checked_bytes(stage/"BPATCH.EXE", BASE_PATCHER_SHA256, "original BPATCH")
    (stage/"BPATCH0.EXE").write_bytes(patcher)
    run_dosbox(dosbox, stage, "PATCH", ["bpatch0 -p BPATCHB.A", "bpatch -p WCC386D.A",
               "bpatch -p DOS4GW.A", "bpatch -p WCC386D.B", "bpatch -p DOS4GW.B"])
    checked_bytes(stage/"BPATCH.EXE", PATCHED_PATCHER_SHA256, "patched BPATCH")
    # Validate every output before publishing either canonical tool.
    tools = {name: checked_bytes(stage/name, digest, "recovered "+name)
             for name, digest in LEGACY_TOOL_HASHES.items()}
    binw = output/"binw"
    binw.mkdir()
    for name, data in tools.items():
        (binw/name).write_bytes(data)
    receipt = dict(profile="watcom-9.5b", flags=list(LEGACY_FLAGS),
                   archive_sha256=ARCHIVE_SHA256, wpack_sha256=WPACK_SHA256,
                   dosbox_sha256=TOOL_HASHES["dosbox.exe"],
                   tool_sha256=dict(LEGACY_TOOL_HASHES),
                   compiler=str(binw/"wcc386.exe"))
    (output/"RECOVERY.JSON").write_text(json.dumps(receipt, indent=2)+"\n", encoding="utf-8")
    return receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="original Sybase - Watcom C++ 9.5b.zip")
    parser.add_argument("output", type=Path, help="fresh directory; existing paths are never replaced")
    parser.add_argument("--wpack", type=Path, required=True, help="pinned Watcom 9.01 WPACK.EXE")
    parser.add_argument("--dosbox", type=Path, required=True)
    args = parser.parse_args()
    receipt = recover(args.archive, args.wpack, args.dosbox, args.output)
    print(receipt["compiler"])
    for name, digest in receipt["tool_sha256"].items():
        print(name+": "+digest)


if __name__ == "__main__":
    main()
