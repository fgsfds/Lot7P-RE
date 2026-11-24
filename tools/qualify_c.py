"""Qualify complete C routines/constant arrays and their pinned LE tuples.

This is an analysis command. The source-only production build does not import it.
"""

import argparse
import hashlib
import json
from pathlib import Path

from build_c import REPLACEMENTS, compile_replacements, bind_replacement, Rel32Fragment
from le import parse
from verify import ENGINE_HELPER_LAYOUTS, MAP_LOAD_LAYOUT, TARGETS, compare_fixups


def require_no_intersecting_fixups(pages, start, size):
    # le.parse accepts only source kind 7: each relocation writes a dword.
    # Target-record width (2/4) does not change that source operand width.
    for page_index, page in enumerate(pages):
        for source, _, _, _ in page:
            address = page_index * 4096 + source
            if address < start+size and address+4 > start:
                raise ValueError(f"LE relocation intersects C leaf at {address:#x}")


def qualify(reference, replacements):
    results = []
    for assembly, fragment in replacements.items():
        matches = [item for item in ENGINE_HELPER_LAYOUTS if item["source"] == Path(assembly).stem]
        if len(matches) != 1:
            raise ValueError(f"Expected one qualified helper layout for {assembly}")
        row = matches[0]
        if row["fields"] or row["size"] != len(fragment):
            raise ValueError("C leaf must cover a complete declared span without relocations")
        for edition in row["editions"]:
            if edition.get("size", row["size"]) == 0:
                # An absent release variant contributes no code or qualification.
                if edition.get("fields"):
                    raise ValueError("Absent C leaf variant cannot declare relocation fields")
                continue
            version, name = edition["version"], edition["name"]
            blob = (Path(reference) / version / name).read_bytes()
            if hashlib.sha256(blob).hexdigest() != TARGETS[version, name]:
                raise ValueError(f"Unpinned reference: {version}/{name}")
            _, pages, data_at = parse(blob)
            mapping = MAP_LOAD_LAYOUT[version, name]
            start = mapping[0] + mapping[3] - 0x40c4 + row["offset"] + edition.get("offset_delta", 0)
            defines = dict(edition["calls"], CODE_BASE=start)
            defines.update(edition.get("defines", {}))
            code = bind_replacement(fragment, defines)
            if edition.get("fields") or edition.get("size", row["size"]) != len(code):
                raise ValueError("Edition-specific C leaf layout is unsupported")
            if blob[data_at+start:data_at+start+len(code)] != code:
                raise ValueError(f"{version}/{name}: C code differs at {start:#x}")
            compare_fixups(pages, start, len(code), {}, f"{version}/{name} C leaf")
            require_no_intersecting_fixups(pages, start, len(code))
            relative_targets = []
            if isinstance(fragment, Rel32Fragment):
                for binding in fragment.bindings:
                    targets = [item for item in ENGINE_HELPER_LAYOUTS
                               if item["source"] == Path(binding.target_source).stem]
                    if len(targets) != 1:
                        raise ValueError("Unknown or ambiguous C relative target")
                    target_row = targets[0]
                    target_edition = next(item for item in target_row["editions"]
                                          if (item["version"], item["name"]) == (version, name))
                    target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"]
                              + target_edition.get("offset_delta", 0))
                    target_entry = REPLACEMENTS.get(binding.target_source)
                    if target_entry and target_entry["symbol"] != binding.symbol:
                        raise ValueError("C symbol binding selects a different target")
                    actual = start + binding.offset+4 + int.from_bytes(
                        code[binding.offset:binding.offset+4], "little", signed=True)
                    if actual != target:
                        raise ValueError("Bound C relative branch selects a different routine")
                    relative_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                                 target_source=binding.target_source, code_offset=target))
            results.append(dict(source=assembly, version=version, program=name,
                                code_offset=start, file_offset=data_at+start,
                                size=len(code), kind=REPLACEMENTS[assembly].get("kind", "code"),
                                sha256=hashlib.sha256(code).hexdigest(),
                                omf_rel32_targets=relative_targets, le_fixups=[]))
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("work", type=Path, help="fresh scratch directory retaining compiler evidence")
    parser.add_argument("--wcc386", type=Path, required=True)
    parser.add_argument("--wcc386-901", type=Path, help="pinned Watcom 9.01 compiler frontend for string leaves")
    parser.add_argument("--wcc386-95b", type=Path, help="optional pinned Watcom 9.5b profile compiler")
    parser.add_argument("--dosbox", type=Path, required=True)
    args = parser.parse_args()
    args.work.mkdir(parents=True, exist_ok=False)
    replacements = compile_replacements(args.wcc386, args.dosbox, args.work,
                                        wcc386_95b=args.wcc386_95b, wcc386_901=args.wcc386_901)
    results = qualify(args.reference, replacements)
    (args.work / "qualification.json").write_text(json.dumps(results, indent=2)+"\n",
                                                encoding="utf-8", newline="\n")
    for result in results:
        print(f"{result['version']}/{result['program']}: {result['size']} exact C "
              f"{result['kind']} bytes, zero LE fixups")


if __name__ == "__main__":
    main()
