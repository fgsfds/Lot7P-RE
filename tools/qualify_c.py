"""Qualify complete C routines/constant arrays and their pinned LE tuples.

This is an analysis command. The source-only production build does not import it.
"""

import argparse
import hashlib
import json
from pathlib import Path

from build_c import REPLACEMENTS, compile_replacements, bind_replacement, Rel32Fragment, Abs32Fragment, Mixed32Fragment
from le import parse
from verify import ENGINE_HELPER_LAYOUTS, MAP_LOAD_LAYOUT, TARGETS, compare_fixups, COMMUNICATIONS_COPY_OFFSETS


def require_no_intersecting_fixups(pages, start, size):
    # le.parse accepts only source kind 7: each relocation writes a dword.
    # Target-record width (2/4) does not change that source operand width.
    for page_index, page in enumerate(pages):
        for source, _, _, _ in page:
            address = page_index * 4096 + source
            if address < start+size and address+4 > start:
                raise ValueError(f"LE relocation intersects C leaf at {address:#x}")


def qualify_data_object(reference, assembly, fragment, manifest):
    """Check complete manifest placements in the stored part of LE object 2."""
    entry = REPLACEMENTS[assembly]
    if entry.get("kind") != "data" or not isinstance(fragment, bytes) or not fragment:
        raise ValueError("LE data-object qualification requires a complete plain C data leaf")
    if manifest.get("format") != 1:
        raise ValueError("Unsupported source-build manifest format")
    results, seen = [], set()
    for image in manifest["images"]:
        placements = [(piece, manifest["assemblies"][piece["assembly"]])
                      for piece in image["pieces"]
                      if manifest["assemblies"][piece["assembly"]]["source"] == assembly]
        if not placements:
            continue
        version, name = image["version"], image["program"]
        expected = TARGETS[version, name]
        blob = (Path(reference) / version / name).read_bytes()
        if (hashlib.sha256(blob).hexdigest() != expected or
                image["sha256"] != expected or image["size"] != len(blob)):
            raise ValueError(f"Unpinned reference or manifest: {version}/{name}")
        layout, pages, data_at = parse(blob)
        data_start = data_at + layout.code_pages * 4096
        if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
            raise ValueError("Unsupported stored LE data pages")
        stored_end = data_start + (layout.data_pages-1)*4096 + layout.final_page_size
        for piece, invocation in placements:
            if (invocation["size"] != len(fragment) or piece["start"] != 0 or
                    piece["size"] != len(fragment)):
                raise ValueError("C data qualification requires complete unsliced placements")
            offset = piece["offset"]
            if (type(offset) is not int or offset < data_start or
                    offset+len(fragment) > min(len(blob), data_start+layout.data_size, stored_end)):
                raise ValueError("C data placement lies outside the stored LE data object")
            key = version, name, offset
            if key in seen:
                raise ValueError("Duplicate C data placement")
            seen.add(key)
            if blob[offset:offset+len(fragment)] != fragment:
                raise ValueError(f"{version}/{name}: C data differs at {offset:#x}")
            start = offset-data_at
            compare_fixups(pages, start, len(fragment), {}, f"{version}/{name} C data")
            require_no_intersecting_fixups(pages, start, len(fragment))
            results.append(dict(source=assembly, version=version, program=name,
                                le_object=2, object_offset=offset-data_start,
                                page_offset=start, file_offset=offset,
                                size=len(fragment), kind="data",
                                sha256=hashlib.sha256(fragment).hexdigest(),
                                omf_rel32_targets=[], le_fixups=[]))
    if not results:
        raise ValueError("C data leaf has no complete manifest placements")
    return results


def absolute_leaf_targets(fragment, row, edition, mapping, start, version, name, defines, blob=None):
    """Resolve the observed CS alphabet load and require its exact LE declaration."""
    binding, = fragment.bindings
    if binding.offset == 2:
        if (binding.symbol, binding.define, binding.target_source) != (
                "_lot7p_music_fade_task", "MUSIC_FADE_TASK", "src/game/cancel_music_fade.asm"):
            raise ValueError("Fade predicate requires its canonical task-pointer anchor")
        slot = fade_task_target(blob, version, name)
        fields = edition.get("fields", row["fields"])
        if fields != [dict(symbol="MUSIC_FADE_TASK", target=2, width=2, delta=None, sites=[2])]:
            raise ValueError("Fade predicate LE field differs")
        if edition.get("values", {}).get("MUSIC_FADE_TASK") != slot:
            raise ValueError("Fade predicate differs from independent cancel-task anchor")
        if binding.define in defines and defines[binding.define] != slot:
            raise ValueError("Conflicting fade task definition")
        defines[binding.define] = slot
        return {2: (2, slot, 2)}, [dict(offset=2, symbol=binding.symbol,
            target_source=binding.target_source, target_object=2,
            target_offset=slot, record_width=2)]
    targets = [item for item in ENGINE_HELPER_LAYOUTS
               if item["source"] == Path(binding.target_source).stem]
    if len(targets) != 1:
        raise ValueError("Unknown or ambiguous C absolute target")
    target_row = targets[0]
    editions = [item for item in target_row["editions"]
                if (item["version"], item["name"]) == (version, name)]
    target_entry = REPLACEMENTS.get(binding.target_source)
    if (len(editions) != 1 or target_row["fields"] or target_row["size"] != 37 or
            not target_entry or target_entry.get("kind") != "data" or
            target_entry.get("le_object", 1) != 1 or target_entry["symbol"] != binding.symbol):
        raise ValueError("Absolute lookup must select the qualified code-object digit alphabet")
    if editions[0].get("size", target_row["size"]) != 37 or editions[0].get("fields"):
        raise ValueError("Unsupported absolute target edition layout")
    target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"] +
              editions[0].get("offset_delta", 0))
    fields = edition.get("fields", row["fields"])
    expected_field = dict(symbol=binding.define, target=1, width=4,
                          delta=target-start, sites=[binding.offset])
    if fields != [expected_field]:
        raise ValueError("Absolute target differs from the complete declared LE field")
    if binding.define in defines and defines[binding.define] != target:
        raise ValueError("Conflicting C absolute target definition")
    defines[binding.define] = target
    expected = {binding.offset: (1, target, 4)}
    evidence = [dict(offset=binding.offset, symbol=binding.symbol,
                     target_source=binding.target_source, target_object=1,
                     target_offset=target, record_width=4)]
    return expected, evidence


FADE_TICK_TEMPLATE = bytes.fromhex("535152565789c2a1000000008b1d0000000001c38b0d00000000891d0000000085c97519a100000000e80000000089d0e800000000890d00000000eb228b3d0000000089d88d71ffc1e80789350000000039f8740aa300000000e8000000005f5e5a595bc38d4000")
FADE_TICK_FIELDS = [dict(symbol=symbol, target=2, width=width, delta=delta, sites=sites)
    for symbol,width,delta,sites in (
        ('FADE_STEP',4,4596,[8]), ('FADE_ACCUMULATOR',4,4652,[14,28]),
        ('FADE_TICKS_REMAINING',4,4644,[22,77]), ('FADE_TARGET',4,4592,[37]),
        ('MUSIC_FADE_TASK',2,None,[55]), ('FADE_LAST_VALUE',4,4648,[63,86]))]


def fade_tick_pointer_target(blob, version, name):
    """Resolve cancellation's pointer from the complete independent tick callback."""
    if blob is None or hashlib.sha256(blob).hexdigest() != TARGETS.get((version, name)):
        raise ValueError('Fade tick requires a pinned reference')
    rows = [r for r in ENGINE_HELPER_LAYOUTS if r['source'] == 'music_fade_tick']
    if len(rows) != 1 or rows[0]['size'] != 104:
        raise ValueError('Missing unique complete fade-tick anchor')
    row = rows[0]
    editions = [e for e in row['editions'] if (e['version'],e['name']) == (version,name)]
    if len(editions) != 1:
        raise ValueError('Missing unique fade-tick edition')
    edition = editions[0]
    if (edition.get('size',row['size']) != 104 or
            edition.get('fields',row['fields']) != FADE_TICK_FIELDS):
        raise ValueError('Fade-tick complete fields differ')
    slot = edition.get('values',{}).get('MUSIC_FADE_TASK')
    layout,pages,data_at = parse(blob)
    if type(slot) is not int or slot%4 or not 0 <= slot <= 0xffff or slot+4 > layout.data_size:
        raise ValueError('Fade-tick pointer outside aligned DATA')
    mapping = MAP_LOAD_LAYOUT[version,name]
    start = mapping[0]+mapping[3]-0x40c4+row['offset']+edition.get('offset_delta',0)
    if not 0 <= start <= min(layout.code_size,len(blob)-data_at)-104:
        raise ValueError('Fade-tick anchor outside CODE')
    code = bytearray(FADE_TICK_TEMPLATE);expected = {}
    for field in FADE_TICK_FIELDS:
        target = slot if field['delta'] is None else mapping[6]+field['delta']
        if target < 0 or target+4 > layout.data_size:
            raise ValueError('Fade-tick state field outside DATA')
        for site in field['sites']:
            code[site:site+4] = target.to_bytes(4,'little')
            expected[site] = (2,target,field['width'])
    for symbol,sites in (('SET_MUSIC_CONTROL',(42,91)),('REMOVE_TASK',(49,))):
        target = edition.get('calls',{}).get(symbol)
        if type(target) is not int:
            raise ValueError('Missing fade-tick callback call')
        for site in sites:
            code[site:site+4] = (target-site-4).to_bytes(4,'little',signed=True)
    if blob[data_at+start:data_at+start+104] != code:
        raise ValueError('Complete fade-tick anchor bytes differ')
    compare_fixups(pages,start,104,expected,'fade-tick anchor')
    require_expected_intersecting_fixups(pages,start,104,expected,unique=True)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError('Invalid fade-tick DATA pages')
    stored = (layout.data_pages-1)*4096+layout.final_page_size
    base = data_at+layout.code_pages*4096
    if stored > layout.data_size or base+stored > len(blob):
        raise ValueError('Invalid fade-tick DATA extent')
    if slot < stored and (slot+4 > stored or blob[base+slot:base+slot+4] != bytes(4)):
        raise ValueError('Fade-tick task initial pointer differs')
    require_no_intersecting_fixups(pages,layout.code_pages*4096+slot,4)
    return slot


def fade_task_target(blob, version, name):
    """Identify the pointer through both accesses in the complete cancel writer."""
    if blob is None or hashlib.sha256(blob).hexdigest() != TARGETS.get((version, name)):
        raise ValueError("Fade anchor requires a pinned reference")
    anchors = [r for r in ENGINE_HELPER_LAYOUTS if r["source"] == "cancel_music_fade"]
    if len(anchors) != 1 or anchors[0]["size"] != 30:
        raise ValueError("Missing unique complete fade-cancel anchor")
    row = anchors[0]
    editions = [e for e in row["editions"] if (e["version"], e["name"]) == (version, name)]
    if len(editions) != 1:
        raise ValueError("Missing unique fade-cancel edition")
    edition = editions[0]
    if edition.get("fields", row["fields"]) != [dict(symbol="MUSIC_FADE_TASK", target=2,
                                                       width=2, delta=None, sites=[4, 23])]:
        raise ValueError("Fade-cancel anchor fields differ")
    slot = edition.get("values", {}).get("MUSIC_FADE_TASK")
    layout, pages, data_at = parse(blob)
    if type(slot) is not int or slot % 4 or not 0 <= slot <= 0xffff or slot+4 > layout.data_size:
        raise ValueError("Fade task slot is not a complete aligned DATA pointer")
    mapping = MAP_LOAD_LAYOUT[version, name]
    start = mapping[0]+mapping[3]-0x40c4+row["offset"]+edition.get("offset_delta", 0)
    if start < 0 or start+30 > layout.code_size or data_at+start+30 > len(blob):
        raise ValueError("Fade-cancel anchor outside CODE")
    raw = bytearray.fromhex("53528b150000000085d2740f89d031dbe800000000891d000000005a5bc3")
    raw[4:8] = raw[23:27] = slot.to_bytes(4, "little")
    call = edition.get("calls", {}).get("REMOVE_TASK")
    if type(call) is not int:
        raise ValueError("Missing fade-cancel task-removal call")
    raw[17:21] = (call-21).to_bytes(4, "little", signed=True)
    if blob[data_at+start:data_at+start+30] != raw:
        raise ValueError("Complete fade-cancel anchor bytes differ")
    expected = {4: (2, slot, 2), 23: (2, slot, 2)}
    compare_fixups(pages, start, 30, expected, "fade-cancel anchor")
    require_expected_intersecting_fixups(pages, start, 30, expected, unique=True)
    stored = (layout.data_pages-1)*4096+layout.final_page_size
    if stored > layout.data_size or data_at+layout.code_pages*4096+stored > len(blob):
        raise ValueError("Invalid fade DATA extent")
    if slot < stored:
        address = data_at+layout.code_pages*4096+slot
        if slot+4 > stored or blob[address:address+4] != bytes(4):
            raise ValueError("Fade task initial pointer differs")
    require_no_intersecting_fixups(pages, layout.code_pages*4096+slot, 4)
    return slot


MIXED_ASSEMBLY_TARGETS = {
    "src/game/remove_task.asm": "lot7p_remove_task_",
    "src/game/shared_library_2e08d.asm": "lot7p_format_parse_flags_",
    "src/game/close_handle.asm": "lot7p_close_handle_",
    "src/game/release_memory.asm": "lot7p_release_memory_",
    "src/game/shared_library_2dda3.asm": "lot7p_temp_name_seed_",
    "src/game/write_handle.asm": "lot7p_write_handle_",
    "src/game/shared_library_2e64e.asm": "lot7p_write_text_byte_",
    "src/game/copy_bytes.asm": "lot7p_copy_bytes_",
    "src/game/raw_write_handle.asm": "lot7p_raw_write_handle_",
    "src/game/seek_handle.asm": "lot7p_seek_handle_",
    "src/game/errno_address.asm": "lot7p_errno_address_",
    "src/game/read_console_input.asm": "lot7p_read_console_input_",
    "src/game/read_stream_handle.asm": "lot7p_read_stream_handle_",
    "src/game/allocate_memory.asm": "lot7p_allocate_memory_",
    "src/game/is_terminal.asm": "lot7p_is_terminal_",
    "src/game/tell_handle.asm": "lot7p_tell_handle_",
    "src/game/open_shared_handle.asm": "lot7p_open_shared_handle_",
    "src/game/allocate_stream_buffer.asm": "lot7p_allocate_stream_buffer_",
    "src/game/shared_library_2ddae.asm": "lot7p_format_output_",
    "src/game/scan_formatted_input.asm": "lot7p_scan_formatted_input_",
    "src/game/shared_library_2ddae.asm": "lot7p_format_output_",
}


def printf_stream_target(blob, manifest, version, name):
    """Resolve the packed stdout record from its tracked data-source placement."""
    if manifest.get("format") != 1:
        raise ValueError("Unsupported stream manifest format")
    images = [image for image in manifest["images"]
              if (image["version"], image["program"]) == (version, name)]
    if len(images) != 1 or images[0]["sha256"] != hashlib.sha256(blob).hexdigest():
        raise ValueError("Stream manifest identity differs from reference")
    placements = [piece for piece in images[0]["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] ==
                  "src/game/runtime_initialized_state.asm" and
                  piece["start"] <= 142 and 168 <= piece["start"]+piece["size"]]
    if len(placements) != 1:
        raise ValueError("Expected one complete stdout source placement")
    piece = placements[0]
    layout, pages, data_at = parse(blob)
    data_start = data_at+layout.code_pages*4096
    address = piece["offset"]+142-piece["start"]
    stored_end = data_start+(layout.data_pages-1)*4096+layout.final_page_size
    if (layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096 or
            address < data_start or address+26 > min(len(blob), data_start+layout.data_size, stored_end)):
        raise ValueError("Stdout record lies outside stored data object")
    expected = bytes.fromhex("0000000000000000000000000200000001000000000000000000")
    if blob[address:address+26] != expected:
        raise ValueError("Stdout record bytes differ from declared layout")
    require_no_intersecting_fixups(pages, address-data_at, 26)
    return address-data_start


def runtime_stream_global_targets(blob, manifest, version, name):
    """Resolve the stored mode word and BSS list head through independent data anchors."""
    identity = TARGETS.get((version, name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest() != identity:
        raise ValueError("Stream global targets require a pinned reference")
    if manifest.get("format") != 1:
        raise ValueError("Unsupported stream-global manifest")
    images = [image for image in manifest["images"]
              if (image["version"], image["program"]) == (version, name)]
    if len(images) != 1 or images[0]["sha256"] != identity or images[0]["size"] != len(blob):
        raise ValueError("Stream-global manifest identity differs")
    placements = [piece for piece in images[0]["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] ==
                  "src/game/runtime_initialized_state.asm" and
                  piece["start"] <= 637 and 645 <= piece["start"]+piece["size"]]
    if len(placements) != 1:
        raise ValueError("Expected one complete stream-global anchor placement")
    piece = placements[0]
    layout, pages, data_at = parse(blob)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError("Invalid stored DATA extent for stream globals")
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    data_start = data_at+layout.code_pages*4096
    address = piece["offset"]+637-piece["start"]
    if (stored_size > layout.data_size or data_start+stored_size > len(blob) or
            address < data_start or address+8 > data_start+stored_size):
        raise ValueError("Stream-global anchors lie outside stored DATA")
    if blob[address:address+4] != bytes.fromhex("00010000"):
        raise ValueError("Default stream translation word differs")
    require_no_intersecting_fixups(pages, address-data_at, 4)
    head = int.from_bytes(blob[address+4:address+8], "little")
    expected = {0:(2, head, 4)}
    compare_fixups(pages, address+4-data_at, 4, expected, "stream-list anchor")
    require_expected_intersecting_fixups(pages, address+4-data_at, 4, expected, unique=True)
    if head < stored_size or head+4 > layout.data_size:
        raise ValueError("Stream-list slot is not a complete BSS word")
    require_no_intersecting_fixups(pages, layout.code_pages*4096+head, 4)
    mode = address-data_start
    if mode > 0xffff:
        raise ValueError("Mode-word target exceeds its qualified 16-bit record width")
    return {"DEFAULT_STREAM_TRANSLATION":(mode, 2), "STREAM_LIST":(head, 4)}


def runtime_standard_stream_targets(blob, manifest, version, name):
    """Resolve both ends of the twenty-slot array from its complete stored layout."""
    globals_ = runtime_stream_global_targets(blob, manifest, version, name)
    image = next(image for image in manifest["images"]
                 if (image["version"], image["program"]) == (version, name))
    pieces = [piece for piece in image["pieces"]
              if manifest["assemblies"][piece["assembly"]]["source"] ==
              "src/game/runtime_initialized_state.asm" and
              piece["start"] <= 116 and 637 <= piece["start"]+piece["size"]]
    if len(pieces) != 1:
        raise ValueError("Expected one complete standard-stream array placement")
    layout, pages, data_at = parse(blob)
    data_start = data_at+layout.code_pages*4096
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    piece = pieces[0]
    address = piece["offset"]+116-piece["start"]
    if address < data_start or address+521 > min(len(blob), data_start+stored_size,
                                                data_start+layout.data_size):
        raise ValueError("Standard-stream array lies outside stored DATA")
    records = b"".join(b"".join(value.to_bytes(4, "little") for value in
                       (0, 0, 0, flags, handle, 0))+bytes(2)
                       for handle, flags in enumerate((1, 2, 2, 3, 2)))+bytes(390)
    if blob[address:address+521] != records+b"a":
        raise ValueError("Standard-stream array or its end marker differs")
    require_no_intersecting_fixups(pages, address-data_at, 521)
    begin, end = address-data_start, address-data_start+520
    if end+1 != globals_["DEFAULT_STREAM_TRANSLATION"][0] or end > 0xffff:
        raise ValueError("Standard-stream bounds disagree with their mode-word anchor or record width")
    return {"STANDARD_STREAMS":(begin, 2), "STANDARD_STREAMS_END":(end, 2)}


def runtime_handle_targets(blob, manifest, version, name):
    """Resolve the mutable count/pointer from the complete stored initial table."""
    identity = TARGETS.get((version, name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest() != identity:
        raise ValueError("Handle targets require a pinned reference")
    images = [image for image in manifest["images"]
              if (image["version"], image["program"]) == (version, name)]
    if (manifest.get("format") != 1 or len(images) != 1 or
            images[0]["sha256"] != identity or images[0]["size"] != len(blob)):
        raise ValueError("Handle manifest identity differs")
    pieces = [piece for piece in images[0]["pieces"]
              if manifest["assemblies"][piece["assembly"]]["source"] ==
              "src/game/runtime_file_and_opl_data.asm" and
              piece["start"] <= 28 and 116 <= piece["start"]+piece["size"]]
    if len(pieces) != 1:
        raise ValueError("Expected one complete initialized handle-table placement")
    layout, pages, data_at = parse(blob)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError("Invalid stored handle DATA extent")
    data_start = data_at+layout.code_pages*4096
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    piece = pieces[0]
    address = piece["offset"]+28-piece["start"]
    if (stored_size > layout.data_size or data_start+stored_size > len(blob) or
            address < data_start or address+88 > data_start+stored_size):
        raise ValueError("Initial handle-table fields lie outside stored DATA")
    initial = b"".join(value.to_bytes(4, "little") for value in (20, 1, 2, 2, 3, 2))+bytes(60)
    if blob[address:address+84] != initial:
        raise ValueError("Initial handle count/table differs")
    require_no_intersecting_fixups(pages, address-data_at, 84)
    count, table, pointer = address-data_start, address+4-data_start, address+84-data_start
    if count % 4 or pointer > 0xffff:
        raise ValueError("Handle fields must be aligned and fit 16-bit target records")
    if int.from_bytes(blob[address+84:address+88], "little") != table:
        raise ValueError("Initial handle pointer does not address its declared table")
    expected = {0:(2, table, 2)}
    compare_fixups(pages, address+84-data_at, 4, expected, "handle-table pointer")
    require_expected_intersecting_fixups(pages, address+84-data_at, 4, expected, unique=True)
    return {"HANDLE_TABLE_COUNT":(count, 2), "HANDLE_FLAGS_POINTER":(pointer, 2)}


DOS_ERROR_ANCHORS = {
    "DOS_ERROR_VALUE":("_lot7p_dos_error_value", "src/game/dos_error_address.asm"),
    "DOS_MAJOR_VERSION":("_lot7p_dos_major_version", "src/game/sound_driver_data.asm"),
    "DOS_ERROR_TABLE":("_lot7p_dos_error_table", "src/game/runtime_file_and_opl_data.asm"),
}


def runtime_dos_error_targets(blob, manifest, version, name):
    """Resolve version/table DATA and the BSS slot through independent writers/readers."""
    handles = runtime_handle_targets(blob, manifest, version, name)
    image = next(image for image in manifest["images"]
                 if (image["version"], image["program"]) == (version, name))
    layout, pages, data_at = parse(blob)
    data_start = data_at+layout.code_pages*4096
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size

    def locate(source, start, end, code=False):
        pieces = [piece for piece in image["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] == source and
                  piece["start"] <= start and end <= piece["start"]+piece["size"]]
        if len(pieces) != 1:
            raise ValueError("Missing or duplicate complete DOS-error anchor placement")
        piece = pieces[0]
        address = piece["offset"]+start-piece["start"]
        lower = data_at if code else data_start
        upper = (min(len(blob), data_at+layout.code_size, data_start) if code else
                 min(len(blob), data_start+stored_size, data_start+layout.data_size))
        if address < lower or address+end-start > upper:
            raise ValueError("DOS-error anchor outside its stored object")
        return address

    table = locate("src/game/runtime_file_and_opl_data.asm", 4, 24)
    if blob[table:table+20] != bytes.fromhex("000901010b06040505050203ffff0708060801ff"):
        raise ValueError("DOS error-to-errno table differs")
    require_no_intersecting_fixups(pages, table-data_at, 20)
    table_target = table-data_start
    if table_target+24 != handles["HANDLE_TABLE_COUNT"][0]:
        raise ValueError("DOS error table disagrees with independent handle-state anchor")
    major = locate("src/game/sound_driver_data.asm", 2042, 2044)
    if blob[major:major+2] != bytes(2):
        raise ValueError("Initial DOS version bytes differ")
    require_no_intersecting_fixups(pages, major-data_at, 2)
    major_target = major-data_start
    if max(major_target+1, table_target) > 0xffff:
        raise ValueError("DOS DATA targets exceed their 16-bit record width")
    writer = locate("src/game/runtime_entry.asm", 150, 174, code=True)
    expected_writer = (bytes.fromhex("bb524148502bc0b430cd21a2")+
                       major_target.to_bytes(4, "little")+bytes.fromhex("8825")+
                       (major_target+1).to_bytes(4, "little")+bytes.fromhex("8bc8"))
    if blob[writer:writer+24] != expected_writer:
        raise ValueError("DOS version writer does not address its declared bytes")
    expected = {12:(2, major_target, 2), 18:(2, major_target+1, 2)}
    compare_fixups(pages, writer-data_at, 24, expected, "DOS version writer")
    require_expected_intersecting_fixups(pages, writer-data_at, 24, expected, unique=True)
    getter = locate("src/game/dos_error_address.asm", 0, 6, code=True)
    raw = blob[getter:getter+6]
    if raw[0] != 0xb8 or raw[5] != 0xc3:
        raise ValueError("DOS-error address getter differs")
    slot = int.from_bytes(raw[1:5], "little")
    if slot % 4 or slot < stored_size or slot+4 > layout.data_size:
        raise ValueError("DOS-error slot is not an aligned complete BSS dword")
    expected = {1:(2, slot, 4)}
    compare_fixups(pages, getter-data_at, 6, expected, "DOS-error getter")
    require_expected_intersecting_fixups(pages, getter-data_at, 6, expected, unique=True)
    require_no_intersecting_fixups(pages, layout.code_pages*4096+slot, 4)
    return {"DOS_ERROR_VALUE":(slot, 4), "DOS_MAJOR_VERSION":(major_target, 2),
            "DOS_ERROR_TABLE":(table_target, 2)}


COPY_BYTES_SIZE = 37
COPY_BYTES_SHA256 = "ec802c5948e3fadafa0f5604100444f53e64602c9f993c3b04336813b3f249f7"


def copy_bytes_target(blob, version, name):
    """Resolve the assembly copy leaf from the independent communications layout."""
    if blob is None:
        raise ValueError("Copy target qualification requires the pinned reference bytes")
    mapping = MAP_LOAD_LAYOUT[version, name]
    target = mapping[0]+mapping[3]+0x4bf1+COMMUNICATIONS_COPY_OFFSETS[version, name]
    layout, pages, data_at = parse(blob)
    if (target < 0 or target+COPY_BYTES_SIZE >
            min(layout.code_size, layout.code_pages*4096, len(blob)-data_at)):
        raise ValueError("Copy target lies outside the stored CODE object")
    code = blob[data_at+target:data_at+target+COPY_BYTES_SIZE]
    if hashlib.sha256(code).hexdigest() != COPY_BYTES_SHA256:
        raise ValueError("Copy target bytes differ from the qualified assembly leaf")
    require_no_intersecting_fixups(pages, target, COPY_BYTES_SIZE)
    return target


def runtime_character_class_target(blob, manifest, version, name):
    """Tie the complete stored ctype table to two independent decimal-reader uses."""
    identity = TARGETS.get((version, name))
    if blob is None or identity is None or hashlib.sha256(blob).hexdigest() != identity:
        raise ValueError("Character table requires a pinned reference")
    images = [image for image in manifest.get("images", [])
              if (image["version"], image["program"]) == (version, name)]
    if (manifest.get("format") != 1 or len(images) != 1 or
            images[0]["sha256"] != identity or images[0]["size"] != len(blob)):
        raise ValueError("Character-table manifest identity differs")
    placements = [piece for piece in images[0]["pieces"]
                  if manifest["assemblies"][piece["assembly"]]["source"] == "src/game/shared_data.asm"
                  and piece["start"] <= 3728 and 3985 <= piece["start"]+piece["size"]]
    if len(placements) != 1:
        raise ValueError("Expected one complete character-table source placement")
    layout, pages, data_at = parse(blob)
    if layout.data_pages < 1 or not 1 <= layout.final_page_size <= 4096:
        raise ValueError("Invalid stored character-table DATA extent")
    stored_size = (layout.data_pages-1)*4096+layout.final_page_size
    data_start = data_at+layout.code_pages*4096
    piece = placements[0]
    address = piece["offset"]+3728-piece["start"]
    target = address-data_start
    if (stored_size > layout.data_size or data_start+stored_size > len(blob) or
            not 0 <= target <= 0xffff or address+257 > data_start+stored_size):
        raise ValueError("Character table lies outside stored DATA or its record width")
    if hashlib.sha256(blob[address:address+257]).hexdigest() != "b82b50ac02333075690f9a8b85e8b817da47b71ca2b8dfb427e253dc9dc18523":
        raise ValueError("Complete character table differs")
    require_no_intersecting_fixups(pages, address-data_at, 257)
    readers = [row for row in ENGINE_HELPER_LAYOUTS if row["source"] == "ascii_to_integer"]
    if len(readers) != 1 or readers[0]["size"] != 81:
        raise ValueError("Expected complete independent decimal-reader anchor")
    row = readers[0]
    editions = [e for e in row["editions"] if (e["version"], e["name"]) == (version, name)]
    if len(editions) != 1:
        raise ValueError("Expected one decimal-reader edition")
    mapping = MAP_LOAD_LAYOUT[version, name]
    start = mapping[0]+mapping[3]-0x40c4+row["offset"]+editions[0].get("offset_delta", 0)
    if not 0 <= start <= min(layout.code_size, layout.code_pages*4096, len(blob)-data_at)-81:
        raise ValueError("Decimal reader lies outside stored CODE")
    code = bytearray(blob[data_at+start:data_at+start+81])
    for site in (12, 46):
        if int.from_bytes(code[site:site+4], "little") != target:
            raise ValueError("Decimal reader selects a different character table")
        code[site:site+4] = bytes(4)
    if hashlib.sha256(code).hexdigest() != "5b51c1454152441b4b3075c80b7178da5617075fdaebbbb84f7e36d856f15c5b":
        raise ValueError("Complete decimal-reader anchor differs")
    expected = {12:(2, target, 2), 46:(2, target, 2)}
    compare_fixups(pages, start, 81, expected, "character-table reader")
    require_expected_intersecting_fixups(pages, start, 81, expected, unique=True)
    return target


def mixed_leaf_targets(fragment, row, edition, mapping, start, version, name, defines, blob=None):
    """Resolve every callback and call in the observed scanner wrapper."""
    expected, fields, absolute_targets, relative_targets = {}, [], [], []
    stream_globals = None
    handle_globals = None
    dos_error_globals = None
    character_class_target = None
    fade_pointer = None
    for binding in fragment.bindings:
        if binding.define == "MUSIC_FADE_TASK":
            group = [item for item in fragment.bindings if item.define == binding.define]
            if any((item.kind, item.symbol, item.target_source) != (
                    'abs32', '_lot7p_music_fade_task', 'src/game/music_fade_tick.asm') for item in group):
                raise ValueError("Fade pointer requires its independent tick anchor")
            if fade_pointer is None:
                fade_pointer = fade_tick_pointer_target(blob, version, name)
            if (edition.get('values', {}).get(binding.define) != fade_pointer or
                    (binding.define in defines and defines[binding.define] != fade_pointer)):
                raise ValueError("Fade pointer differs from independent tick anchor")
            if not any(field['symbol'] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=2, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = fade_pointer
            expected[binding.offset] = (2, fade_pointer, 2)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                target_source=binding.target_source, target_object=2,
                target_offset=fade_pointer, record_width=2))
            continue
        if binding.define == "CHARACTER_CLASS_TABLE":
            group = [item for item in fragment.bindings if item.define == binding.define]
            if any((item.kind, item.symbol, item.target_source) != (
                    "abs32", "_lot7p_character_class", "src/game/shared_data.asm") for item in group):
                raise ValueError("Character table requires its canonical symbol and source")
            if character_class_target is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                character_class_target = runtime_character_class_target(blob, manifest, version, name)
            target = character_class_target
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Character-table definition differs from its independent anchor")
            if not any(field["symbol"] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=2, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, 2)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=2))
            continue
        if binding.define in DOS_ERROR_ANCHORS:
            symbol, source = DOS_ERROR_ANCHORS[binding.define]
            if (binding.kind, binding.symbol, binding.target_source) != ("abs32", symbol, source):
                raise ValueError("DOS-error global must use its canonical anchor and symbol")
            if dos_error_globals is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                dos_error_globals = runtime_dos_error_targets(blob, manifest, version, name)
            target, width = dos_error_globals[binding.define]
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("DOS-error definition differs from its independent anchor")
            fields.append(dict(symbol=binding.define, target=2, width=width, delta=None,
                               sites=[binding.offset]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, width)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=source, target_object=2,
                                         target_offset=target, record_width=width))
            continue
        if binding.target_source == "src/game/runtime_file_and_opl_data.asm":
            symbol = {"HANDLE_TABLE_COUNT":"_lot7p_handle_table_count",
                      "HANDLE_FLAGS_POINTER":"_lot7p_handle_flags"}.get(binding.define)
            group = [item for item in fragment.bindings if item.define == binding.define]
            if symbol is None or any((item.kind, item.symbol, item.target_source) !=
                    ("abs32", symbol, "src/game/runtime_file_and_opl_data.asm") for item in group):
                raise ValueError("Handle operands must use their canonical DATA symbol")
            if handle_globals is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                handle_globals = runtime_handle_targets(blob, manifest, version, name)
            target, width = handle_globals[binding.define]
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Handle definition differs from its independent DATA anchor")
            if not any(field["symbol"] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=width, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, width)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=width))
            continue
        if (binding.target_source == "src/game/runtime_initialized_state.asm" and
                binding.define in ("DEFAULT_STREAM_TRANSLATION", "STREAM_LIST", "STATE_F3520",
                                   "STATE_1C84", "STATE_1E8C")):
            symbol = {"DEFAULT_STREAM_TRANSLATION":"_lot7p_default_stream_translation",
                      "STREAM_LIST":"_lot7p_stream_list",
                      "STATE_F3520":"_lot7p_stream_list",
                      "STATE_1C84":"_lot7p_standard_streams",
                      "STATE_1E8C":"_lot7p_standard_streams_end"}[binding.define]
            group = [item for item in fragment.bindings if item.define == binding.define]
            if any((item.kind, item.symbol, item.target_source) != ("abs32", symbol,
                   "src/game/runtime_initialized_state.asm") for item in group):
                raise ValueError("Stream-global operands must use their canonical data symbol")
            if stream_globals is None:
                manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
                stream_globals = runtime_stream_global_targets(blob, manifest, version, name)
            target_name = {"STATE_F3520":"STREAM_LIST", "STATE_1C84":"STANDARD_STREAMS",
                           "STATE_1E8C":"STANDARD_STREAMS_END"}.get(binding.define, binding.define)
            if target_name not in stream_globals:
                stream_globals.update(runtime_standard_stream_targets(blob, manifest, version, name))
            target, width = stream_globals[target_name]
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Stream-global definition differs from its independent anchor")
            if not any(field["symbol"] == binding.define for field in fields):
                fields.append(dict(symbol=binding.define, target=2, width=width, delta=None,
                                   sites=[item.offset for item in group]))
            defines[binding.define] = target
            expected[binding.offset] = (2, target, width)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=width))
            continue
        if binding.target_source == "src/game/runtime_initialized_state.asm":
            if (binding.kind, binding.offset, binding.symbol, binding.define) != (
                    "abs32", 12, "_lot7p_printf_stream", "PRINTF_STREAM"):
                raise ValueError("Unsupported stdout binding")
            manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text())
            target = printf_stream_target(blob, manifest, version, name)
            fields.append(dict(symbol=binding.define, target=2, width=2, delta=None, sites=[12]))
            if (edition.get("values", {}).get(binding.define) != target or
                    (binding.define in defines and defines[binding.define] != target)):
                raise ValueError("Stdout definition differs from source placement")
            defines[binding.define] = target
            expected[12] = (2, target, 2)
            absolute_targets.append(dict(offset=12, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=2,
                                         target_offset=target, record_width=2))
            continue
        if binding.target_source == "src/game/copy_bytes.asm":
            if (binding.kind != "rel32" or binding.define != "COPY_BYTES" or
                    binding.symbol != "lot7p_copy_bytes_"):
                raise ValueError("Copy call must use its canonical CODE symbol and definition")
            target = copy_bytes_target(blob, version, name)
            if defines.get(binding.define) != target-start:
                raise ValueError("Copy call definition selects a different routine")
            relative_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, code_offset=target))
            continue
        targets = [item for item in ENGINE_HELPER_LAYOUTS
                   if item["source"] == Path(binding.target_source).stem]
        if len(targets) != 1:
            raise ValueError("Unknown or ambiguous mixed external target")
        target_row = targets[0]
        if binding.target_source != f"src/game/{target_row['source']}.asm":
            raise ValueError("Mixed target must use its canonical assembly path")
        editions = [item for item in target_row["editions"]
                    if (item["version"], item["name"]) == (version, name)]
        if len(editions) != 1 or editions[0].get("size", target_row["size"]) <= 0:
            raise ValueError("Missing mixed target edition")
        target_entry = REPLACEMENTS.get(binding.target_source)
        if target_entry and (target_entry["symbol"] != binding.symbol or
                             target_entry.get("kind", "code") != "code" or
                             target_entry.get("le_object", 1) != 1):
            raise ValueError("Mixed target symbol/object does not identify a CODE routine")
        target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"] +
                  editions[0].get("offset_delta", 0))
        if not target_entry and MIXED_ASSEMBLY_TARGETS.get(binding.target_source) != binding.symbol:
            raise ValueError("Mixed assembly target must use its canonical external symbol")
        if binding.kind == "abs32":
            if not target_entry:
                raise ValueError("Scanner callback must identify its qualified C routine")
            fields.append(dict(symbol=binding.define, target=1, width=4,
                               delta=target-start, sites=[binding.offset]))
            if binding.define in defines and defines[binding.define] != target:
                raise ValueError("Conflicting mixed callback definition")
            defines[binding.define] = target
            expected[binding.offset] = (1, target, 4)
            absolute_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, target_object=1,
                                         target_offset=target, record_width=4))
        else:
            if defines.get(binding.define) != target-start:
                raise ValueError("Mixed call definition selects a different routine")
            relative_targets.append(dict(offset=binding.offset, symbol=binding.symbol,
                                         target_source=binding.target_source, code_offset=target))
    if edition.get("fields", row["fields"]) != fields:
        raise ValueError("Mixed callbacks differ from the complete declared LE fields")
    return expected, absolute_targets, relative_targets


def require_expected_intersecting_fixups(pages, start, size, expected, *, unique=False):
    """Every write touching the span must match a declared dword relocation."""
    seen = set()
    for page_index, page in enumerate(pages):
        for source, target, operand, width in page:
            address = page_index*4096 + source
            if address < start+size and address+4 > start:
                if expected.get(address-start) != (target, operand, width):
                    raise ValueError(f"Unexpected LE write intersects C leaf at {address:#x}")
                if unique and address in seen:
                    raise ValueError("Duplicate LE write in mixed C leaf")
                seen.add(address)


def qualify(reference, replacements):
    results = []
    for assembly, fragment in replacements.items():
        if REPLACEMENTS[assembly].get("le_object", 1) == 2:
            manifest = json.loads(Path(__file__).with_name("game_build_manifest.json").read_text(encoding="utf-8"))
            results.extend(qualify_data_object(reference, assembly, fragment, manifest))
            continue
        if REPLACEMENTS[assembly].get("le_object", 1) != 1:
            raise ValueError("Unsupported C leaf LE object")
        matches = [item for item in ENGINE_HELPER_LAYOUTS if item["source"] == Path(assembly).stem]
        if len(matches) != 1:
            raise ValueError(f"Expected one qualified helper layout for {assembly}")
        row = matches[0]
        if (row["fields"] and not isinstance(fragment, (Abs32Fragment, Mixed32Fragment))) or row["size"] not in (0, len(fragment)):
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
            expected_fixups, absolute_targets, mixed_relative_targets = {}, [], []
            if isinstance(fragment, Abs32Fragment):
                expected_fixups, absolute_targets = absolute_leaf_targets(
                    fragment, row, edition, mapping, start, version, name, defines, blob)
            elif isinstance(fragment, Mixed32Fragment):
                expected_fixups, absolute_targets, mixed_relative_targets = mixed_leaf_targets(
                    fragment, row, edition, mapping, start, version, name, defines, blob)
            code = bind_replacement(fragment, defines)
            if (edition.get("fields") and not isinstance(fragment, (Abs32Fragment, Mixed32Fragment))) or edition.get("size", row["size"]) != len(code):
                raise ValueError("Edition-specific C leaf layout is unsupported")
            if blob[data_at+start:data_at+start+len(code)] != code:
                raise ValueError(f"{version}/{name}: C code differs at {start:#x}")
            compare_fixups(pages, start, len(code), expected_fixups, f"{version}/{name} C leaf")
            require_expected_intersecting_fixups(pages, start, len(code), expected_fixups,
                                                 unique=isinstance(fragment, (Mixed32Fragment, Abs32Fragment)))
            relative_targets = mixed_relative_targets
            if isinstance(fragment, Rel32Fragment):
                for binding in fragment.bindings:
                    targets = [item for item in ENGINE_HELPER_LAYOUTS
                               if item["source"] == Path(binding.target_source).stem]
                    if len(targets) != 1:
                        raise ValueError("Unknown or ambiguous C relative target")
                    target_row = targets[0]
                    if binding.target_source != f"src/game/{target_row['source']}.asm":
                        raise ValueError("Relative target must use its canonical assembly path")
                    target_edition = next(item for item in target_row["editions"]
                                          if (item["version"], item["name"]) == (version, name))
                    target = (mapping[0] + mapping[3] - 0x40c4 + target_row["offset"]
                              + target_edition.get("offset_delta", 0))
                    target_entry = REPLACEMENTS.get(binding.target_source)
                    if target_entry and (target_entry["symbol"] != binding.symbol or
                                         target_entry.get("kind", "code") != "code" or
                                         target_entry.get("le_object", 1) != 1):
                        raise ValueError("C symbol binding does not identify the declared CODE target")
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
                                omf_rel32_targets=relative_targets, omf_abs32_targets=absolute_targets,
                                le_fixups=[dict(offset=offset, target_object=target[0],
                                                target_offset=target[1], record_width=target[2])
                                           for offset, target in sorted(expected_fixups.items())]))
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
              f"{result['kind']} bytes, {len(result['le_fixups'])} LE fixups")


if __name__ == "__main__":
    main()
