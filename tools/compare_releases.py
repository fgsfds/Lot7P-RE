"""Compare the pinned retail and patch executable layouts; no gameplay inference."""
import argparse
import hashlib
import json
from pathlib import Path

from le import LE_OFFSET, PAGE_SIZE, parse

ROOT = Path(__file__).resolve().parents[1]
RETAIL = "retail-1.00"
PATCH = "patched-1994-11-04"


def compare(references):
    manifest = json.loads((ROOT / "tools/game_build_manifest.json").read_text(encoding="utf-8"))
    targets = {(image["version"], image["program"]): image for image in manifest["images"]}
    images = {}
    blobs = {}
    for version in (RETAIL, PATCH):
        for program in ("LAART000.DAT", "LTART000.DAT", "75.EXE"):
            target = targets[("shared" if program == "75.EXE" else version, program)]
            blob = (references / version / program).read_bytes()
            digest = hashlib.sha256(blob).hexdigest()
            if len(blob) != target["size"] or digest != target["sha256"]:
                raise ValueError(f"{version}/{program}: pinned size/SHA-256 mismatch")
            key = f"{version}/{program}"
            row = dict(size=len(blob), sha256=digest)
            if program != "75.EXE":
                layout, pages, data_at = parse(blob)
                stored_data = len(blob) - data_at - layout.code_pages * PAGE_SIZE
                if stored_data < 0:
                    raise ValueError(f"{key}: invalid stored data size")
                row.update(code_object_bytes=layout.code_size,
                           code_pages=layout.code_pages, data_pages=layout.data_pages,
                           data_virtual_bytes=layout.data_size,
                           data_stored_bytes=stored_data,
                           page_data_offset=data_at, entry_offset=layout.entry,
                           le_fixup_records=sum(map(len, pages)),
                           dos_stub_sha256=hashlib.sha256(blob[:LE_OFFSET]).hexdigest())
            images[key], blobs[key] = row, blob
    comparisons = {}
    for program in ("LAART000.DAT", "LTART000.DAT", "75.EXE"):
        old_key, new_key = f"{RETAIL}/{program}", f"{PATCH}/{program}"
        old, new = images[old_key], images[new_key]
        row = dict(byte_identical=blobs[old_key] == blobs[new_key],
                   file_size_delta=new["size"] - old["size"])
        if program != "75.EXE":
            for field in ("code_object_bytes", "data_virtual_bytes", "data_stored_bytes",
                          "page_data_offset", "le_fixup_records"):
                row[field + "_delta"] = new[field] - old[field]
            row["dos_stub_identical"] = blobs[old_key][:LE_OFFSET] == blobs[new_key][:LE_OFFSET]
        comparisons[program] = row
    return dict(scope="Pinned DOS executables only; resources and runtime behavior not compared.",
                images=images, comparisons=comparisons)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("references", type=Path, help="directory containing both release folders")
    parser.add_argument("output", type=Path, help="JSON evidence path")
    args = parser.parse_args()
    report = compare(args.references)
    args.output.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8", newline="\n")
    for name, row in report["comparisons"].items():
        print(f"{name}: {row['file_size_delta']:+,} bytes; byte-identical={row['byte_identical']}")


if __name__ == "__main__":
    main()
