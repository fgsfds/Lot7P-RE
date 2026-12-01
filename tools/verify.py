"""Verify the pinned originals and compare reconstructed Lot7P sections."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
from struct import pack
from tempfile import TemporaryDirectory

from le import LE_OFFSET, PAGE_SIZE, parse
from build_le_loader import build_le_loader
from build_dos_stub import build_dos_stub

ROOT = Path(__file__).resolve().parents[1]
RETAIL = "retail-1.00"
PATCH = "patched-1994-11-04"
LAUNCHER_SIZE = 23_272
LAUNCHER_HASH = "a18fe2e87b895212f41b10e4dd25d7322621b98af799e17b678c5215a8fe37e9"
STUB_HASH = "07e5121527210a212101d84253200892b61840fc02925c2638753392cc72c9d4"
TARGETS = {
    (RETAIL, "75.EXE"): LAUNCHER_HASH,
    (PATCH, "75.EXE"): LAUNCHER_HASH,
    (RETAIL, "LAART000.DAT"): "1ce17c96ea042173c9629cfd461e144cdeee20786997678a1f802be1b1f0d0cc",
    (RETAIL, "LTART000.DAT"): "4f9983acf4f653590ca7658e5f89d0bbb29c6895bceeafdc3936c1a050044bc5",
    (PATCH, "LAART000.DAT"): "db9eee12c9e7e7ee84fcbc5d956f5ffc3dbaf641136b0536f0998c783e2dc965",
    (PATCH, "LTART000.DAT"): "5a6c34efd71044fbc323a2609250a7ab9098b071d3e97648e4c58c80bcab2447",
}
RUNTIME_GLOBALS = {
    (RETAIL, "LAART000.DAT"): (0x2740, 0x1C60, 0x383C, 0xF603C),
    (RETAIL, "LTART000.DAT"): (0x26DC, 0x1BFC, 0x37CC, 0xF66CC),
    (PATCH, "LAART000.DAT"): (0x47F0, 0x3D10, 0x58EC, 0xF874C),
    (PATCH, "LTART000.DAT"): (0x48D8, 0x3DF8, 0x59C8, 0xF88F8),
}


# Offsets relative to each LE entry. Finalization follows initialization.
STARTUP_CALLS = {
    (RETAIL, "LAART000.DAT"): (0x914A, 0x90FF),
    (RETAIL, "LTART000.DAT"): (0x9152, 0x9107),
    (PATCH, "LAART000.DAT"): (0x916E, 0x9124),
    (PATCH, "LTART000.DAT"): (0x9166, 0x911C),
}


# Wrapper-relative call targets and the data-object address of argv.
MAIN_WRAPPER_LAYOUTS = {
    (RETAIL, "LAART000.DAT"): (0xF5D98, -0x2DDBC, -0xAD04),
    (RETAIL, "LTART000.DAT"): (0xF6428, -0x25FBF, -0xACE4),
    (PATCH, "LAART000.DAT"): (0xF84A8, -0x2DD7A, -0xAD45),
    (PATCH, "LTART000.DAT"): (0xF8654, -0x26051, -0xAD15),
}


# File operands and calls in the opening block of main. Calls are main-relative.
RESOURCE_SYMBOLS = ("READ_BINARY", "VOICE_HANDLE", "VOICE_TABLE", "MAP_OFFSETS",
                    "OPEN_FILE", "RESOURCE_ERROR", "READ_ITEMS", "READ_CONFIG_BYTES",
                    "FORMAT_NUMBER", "UPPERCASE", "SOUND_PATH", "MAP_PATH")
MAIN_RESOURCES = {
    (RETAIL, "LAART000.DAT"): (
        0x251, 0x8A5C, 0x883C, 0x8664, 0x24777, 0x2E10, 0x22F37, 0x247C9,
        0x24872, 0x2488D, 0x48E4, 0x69EC),
    (RETAIL, "LTART000.DAT"): (
        0x284, 0x90F4, 0x8ED4, 0x8CBC, 0x1C9DB, 0x14D1, 0x1B15A, 0x1CA2C,
        0x1CAD5, 0x1CAF0, 0x4F3C, 0x7044),
    (PATCH, "LAART000.DAT"): (
        0x179, 0xB164, 0xAF44, 0xAD54, 0x246F4, 0x2E74, 0x22EB4, 0x24746,
        0x247EF, 0x2480A, 0x6D94, 0x90E4),
    (PATCH, "LTART000.DAT"): (
        0x1AC, 0xB30C, 0xB0EC, 0xAEB8, 0x1CA3C, 0x1529, 0x1B1BB, 0x1CA8D,
        0x1CB36, 0x1CB51, 0x7130, 0x9248),
}


def verify_main_resources(blob, data_at, layout, pages, nasm, work, version, name):
    symbols = dict(zip(RESOURCE_SYMBOLS, MAIN_RESOURCES[version, name], strict=True))
    read_binary = symbols["READ_BINARY"]
    voice_handle = symbols["VOICE_HANDLE"]
    prologue = name == "LTART000.DAT"
    patched_campaign = version == PATCH and not prologue
    symbols.update(VOICE_FILE=read_binary + 3, MAP_ARCHIVE=read_binary + 16,
                   PATCHED_PROLOGUE=int(prologue and version == PATCH), PATCHED_CAMPAIGN=int(patched_campaign),
                   VOICE_COUNT=voice_handle + 0x46)
    code = assemble(nasm, work, "game/main_resources",
                    *(f"-D{symbol}={value}" for symbol, value in symbols.items()))
    main = layout.entry + STARTUP_CALLS[version, name][1] + MAIN_WRAPPER_LAYOUTS[version, name][1]
    label = f"{version}/{name} resource initialization"
    compare(blob, data_at + main, code, label)
    targets = {
        0x14: read_binary + 3, 0x19: read_binary, 0x25: voice_handle,
        0x33: 0xBC, 0x3F: symbols["VOICE_TABLE"], 0x53: read_binary + 16,
        0x58: read_binary, 0x64: voice_handle - 4, 0x72: 0xBC, 0x7E: symbols["MAP_OFFSETS"],
    }
    path_shift = 13 if patched_campaign else 0
    if patched_campaign:
        targets[0xB3] = symbols["VOICE_COUNT"]
    targets.update({
        0xD3 + path_shift: symbols["SOUND_PATH"], 0xD8 + path_shift: read_binary + 29,
        0xE1 + path_shift: symbols["MAP_PATH"], 0xE6 + path_shift: read_binary + 42,
    })
    compare_fixups(pages, main, len(code),
                   {offset: (2, target, 2) for offset, target in targets.items()}, label)

    filenames = assemble(nasm, work, "game/resource_filename_literals", f"-DPROLOGUE={int(prologue)}")
    start = layout.code_pages * PAGE_SIZE + read_binary
    compare(blob, data_at + start, filenames, label)
    compare_fixups(pages, start, len(filenames), {}, label)
    if len(code) != OPTION_FLOW[version, name][0]:
        raise ValueError(f"{label}: code does not end at command-line parser")
    options = verify_main_options(blob, data_at, main, layout, pages, nasm, work,
                                  version, name, symbols)
    setup = verify_main_setup(blob, data_at, main, pages, nasm, work, version, name, symbols)
    initialization = verify_main_initialize(blob, data_at, main, pages, nasm, work,
                                            version, name, symbols)
    return len(code) + len(filenames) + options + setup + initialization


SHARED_DATA_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x610,
    (RETAIL, "LTART000.DAT"): 0x580,
    (PATCH, "LAART000.DAT"): 0x3D0,
    (PATCH, "LTART000.DAT"): 0x48C,
}


SOUND_DATA_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x1F70,
    (RETAIL, "LTART000.DAT"): 0x1F0C,
    (PATCH, "LAART000.DAT"): 0x4020,
    (PATCH, "LTART000.DAT"): 0x4108,
}


# Data-object offsets for the engine block and channel defaults.
ENGINE_DATA_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0x1840, 0x30B0),
    (RETAIL, "LTART000.DAT"): (0x17DC, 0x304C),
    (PATCH, "LAART000.DAT"): (0x38F0, 0x5160),
    (PATCH, "LTART000.DAT"): (0x39D8, 0x5248),
}


# Main-relative command-line parser boundaries and early return destinations.
OPTION_FLOW = {
    (RETAIL, "LAART000.DAT"): (0xEE, 0x298, 0x882, 0x183C),
    (RETAIL, "LTART000.DAT"): (0xEE, 0x28E, 0x8C3, 0),
    (PATCH, "LAART000.DAT"): (0xFB, 0x2A4, 0x8ED, 0x333E),
    (PATCH, "LTART000.DAT"): (0xEE, 0x28D, 0x91B, 0),
}


def verify_main_options(blob, data_at, main, layout, pages, nasm, work, version, name, resources):
    campaign = name == "LAART000.DAT"
    retail = version == RETAIL
    offset, end, early_return, sound_override = OPTION_FLOW[version, name]
    option_at = resources["READ_BINARY"] + 55
    sound = resources["SOUND_PATH"]
    map_path = resources["MAP_PATH"]
    sound_extension = option_at + (19 if campaign else 12)
    password = sound_extension + 5
    uppercase = resources["UPPERCASE"]
    symbols = {
        "ARGS_OFFSET": offset, "RETAIL_BUILD": int(retail), "CAMPAIGN": int(campaign),
        "UPPERCASE": uppercase, "PREFIX_COMPARE": uppercase + 0x1F,
        "STRING_COPY": uppercase + 0x44, "FIND_CHAR": uppercase + 0x65,
        "STRING_LENGTH": uppercase + 0x7C, "STRING_APPEND": uppercase + 0x95,
        "MAP_PATH": map_path, "SOUND_PATH": sound,
        "ART_OPTION": option_at, "ART_EXTENSION": option_at + 7,
        "SOUND_OPTION": option_at + 12 if campaign else option_at,
        "SOUND_EXTENSION": sound_extension, "SOUND_OVERRIDE": sound_override,
        "PASSWORD_OPTION": password, "DEFAULT_PASSWORD": password + 5,
        "EARLY_RETURN": early_return,
    }
    code = assemble(nasm, work, "game/main_options",
                    *(f"-D{symbol}={value}" for symbol, value in symbols.items()))
    label = f"{version}/{name} command-line parser"
    if len(code) != end - offset:
        raise ValueError(f"{label}: wrong span length")
    compare(blob, data_at + main + offset, code, label)
    # Retail computes argv[i] with a LEA that is one byte longer.
    # Only the campaign sets the override flag in the second filename branch.
    index_shift = int(retail)
    override_shift = 10 if campaign else 0
    targets = {0x28: option_at, 0x78: option_at + 7,
               0xAA: symbols["SOUND_OPTION"]}
    for position, value in (
        (0x40, map_path), (0x4A, map_path), (0x5D, map_path), (0x6D, map_path + 8),
        (0x73, map_path), (0x84, map_path), (0x98, map_path + 12),
    ):
        targets[position] = value
    if campaign:
        targets[0xBE] = sound_override
    for position, value in (
        (0xC2, sound), (0xCC, sound), (0xDF, sound), (0xEF, sound + 8),
        (0xF5, sound), (0xFA, sound_extension), (0x104, sound),
        (0x118, sound + 12), (0x12A, password), (0x16A, password + 5),
    ):
        targets[position + override_shift] = value
    compare_fixups(pages, main + offset, len(code),
                   {position + index_shift: (2, value, 2)
                    for position, value in targets.items()}, label)

    # The prologue tests AFILE= twice. Only the campaign stores MFILE=.
    strings = assemble(nasm, work, "game/command_option_literals", f"-DCAMPAIGN={int(campaign)}")
    start = layout.code_pages * PAGE_SIZE + option_at
    compare(blob, data_at + start, strings, label)
    compare_fixups(pages, start, len(strings), {}, label)
    return len(code) + len(strings)


# Initial SETUP.dat reads. Branch destinations and assembly origins are main-relative.
SETUP_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0x406, 0x51E, 0x477, 0x8748, 0x8AA8, 0x1769, 0x16C1, 0x1680, 0),
    (RETAIL, "LTART000.DAT"): (0x3D5, 0, 0, 0x8DD4, 0x9140, 0x16D9, 0, 0x15F0, 0),
    (PATCH, "LAART000.DAT"): (0x400, 0x518, 0x471, 0xAE50, 0xB1BE, 0x152B, 0x1483, 0, 0x1440),
    (PATCH, "LTART000.DAT"): (0x3C2, 0, 0, 0xAFF8, 0xB366, 0x15E7, 0, 0, 0x14FC),
}


def verify_main_setup(blob, data_at, main, pages, nasm, work, version, name, resources):
    edition = version, name
    end, missing, resume, header, records, config, words, nibbles, defaults = SETUP_LAYOUT[edition]
    offset = OPTION_FLOW[edition][1]
    campaign = name == "LAART000.DAT"
    retail = version == RETAIL
    read_binary = resources["READ_BINARY"]
    setup_file = read_binary + (0x57 if campaign else 0x50)
    code = assemble(nasm, work, "game/main_setup",
                    f"-DSETUP_OFFSET={offset}", f"-DCAMPAIGN={int(campaign)}",
                    f"-DRETAIL_BUILD={int(retail)}", f"-DPATCH_DEFAULTS={defaults}",
                    f"-DDEFAULT_VALUE={9 if campaign else 7}", f"-DSETUP_FILE={setup_file}",
                    f"-DREAD_BINARY={read_binary}", f"-DOPEN_FILE={resources['OPEN_FILE']}",
                    f"-DREAD_ITEMS={resources['READ_ITEMS']}", f"-DMISSING_SETUP={missing}",
                    f"-DREMAINING_SETUP={resume}", f"-DSETUP_HEADER={header}",
                    f"-DSETUP_RECORDS={records}", f"-DSETUP_BYTES={config}",
                    f"-DSETUP_WORDS={words}", f"-DSETUP_NIBBLES={nibbles}",
                    f"-DRESOURCE_ERROR={resources['RESOURCE_ERROR']}",
                    f"-DCLOSE_FILE={resources['UPPERCASE'] + 0xCC}")
    label = f"{version}/{name} setup reads"
    if len(code) != end - offset:
        raise ValueError(f"{label}: wrong span length")
    compare(blob, data_at + main + offset, code, label)

    targets = {1: setup_file, 6: read_binary, 0x1A: header, 0xF6: config}
    targets.update({0x30 + i * 0x16: records + i * 0x27 for i in range(9)})
    if campaign:
        targets.update({0x116: config, 0x11C: words, 0x124: config + 1, 0x12A: words + 2})
        first = 0x131
        if retail:
            targets.update({0x12F: config + 2, 0x13D: nibbles,
                            0x142: config + 2, 0x14E: nibbles + 2})
            first = 0x155
        video_defaults = header + (0x94 if retail else 0x9C)
        targets.update({first: video_defaults, first + 9: video_defaults + 4, first + 18: words})
    elif retail:
        targets.update({0x10C: config + 2, 0x11A: nibbles, 0x11F: config + 2, 0x12B: nibbles + 2})
    if not retail:
        targets = {position + 18: value for position, value in targets.items()}
        targets.update({3: defaults, 12: defaults + 2})
    if not campaign:
        targets[0x13E if retail else 0x12C] = 0xBC
    compare_fixups(pages, main + offset, len(code),
                   {position: (2, value, 2) for position, value in targets.items()}, label)
    return len(code)



# Main-relative call targets after the SETUP.dat reads.
INIT_CALLS = {
    (RETAIL, "LAART000.DAT"): (-0x2B8, -0x752, 0x1C77, 0xC742, 0x160D7),
    (RETAIL, "LTART000.DAT"): (-0x39D, -0x837, 0x167C, 0x5E89, 0xE2FB),
    (PATCH, "LAART000.DAT"): (-0x21B, -0x6B6, 0x1CE4, 0xC6BC, 0x16067),
    (PATCH, "LTART000.DAT"): (-0x2EC, -0x786, 0x171B, 0x5F2A, 0xE372),
}
INIT_CAMPAIGN = {
    RETAIL: (0x594, 0x24A93, 0x8A8A, 0x16F9, 0x175B, 0xB38D, 0xB92, -0x81E, 0x8714, 0xEA7A),
    PATCH: (0x587, 0x24A10, 0xB194, 0x14BB, 0x151D, 0xB2FA, 0xBFD, -0x782, 0xAE00, 0xEA17),
}
INIT_PROLOGUE = {
    RETAIL: (0x414, 0x16C3, 0x6625, 0x52F),
    PATCH: (0x401, 0x15D1, 0x66C6, 0x518),
}


def verify_main_initialize(blob, data_at, main, pages, nasm, work, version, name, resources):
    edition = version, name
    campaign = name == "LAART000.DAT"
    retail = version == RETAIL
    offset, _, _, _, _, config, _, _, _ = SETUP_LAYOUT[edition]
    display, init_display, sound, world, session = INIT_CALLS[edition]
    sound_path = resources["SOUND_PATH"]
    symbols = {
        "START_OFFSET": offset, "CAMPAIGN": int(campaign), "RETAIL_BUILD": int(retail),
        "PREPARE_DISPLAY": display, "INITIALIZE_DISPLAY": init_display,
        "SOUND_PATH": sound_path, "LOAD_SOUND_PATH": sound, "INITIALIZE_WORLD": world,
        "INITIALIZE_SESSION": session, "SETUP_BYTES": config,
        "RESOURCE_ERROR": resources["RESOURCE_ERROR"],
    }
    if campaign:
        end, seed, triple, defaults, mode, apply, fallback, prepare, view, play = INIT_CAMPAIGN[version]
        symbols.update(READ_SEED=seed, SETUP_TRIPLE=triple, GAME_DEFAULTS=defaults, GAME_MODE=mode,
                       APPLY_SETUP_MODE=apply, DEFAULT_MODE=fallback, PREPARE_CAMPAIGN=prepare,
                       VIEW_WIDTH=view, PLAY_INITIAL_SOUND=play)
        targets = {0x09: triple + 2, 0x24: triple, 0x3F: triple + 4,
                   0x45: triple, 0x51: triple + 2, 0x6D: triple + 2}
        targets.update({0x74 + i * 9: defaults + i * 2 for i in range(12)})
        targets.update({0xDF: config + 4, 0xEA: config + 5, 0xF7: mode,
                        0x102: mode + 2, 0x10B: mode, 0x11E: 0xBC})
        shift = 0 if retail else -7
        targets.update({0x145 + shift: view, 0x152 + shift: sound_path, 0x168 + shift: mode,
                        0x171 + shift: mode + 2, 0x17B + shift: mode + 0x22})
    else:
        end, mode, prepare, next_state = INIT_PROLOGUE[version]
        symbols.update(GAME_MODE=mode, PREPARE_PROLOGUE=prepare, NEXT_STATE=next_state)
        targets = {0x17: sound_path, 0x34: mode}
    code = assemble(nasm, work, "game/main_initialize",
                    *(f"-D{symbol}={value}" for symbol, value in symbols.items()))
    label = f"{version}/{name} initialization after setup"
    if len(code) != end - offset:
        raise ValueError(f"{label}: wrong span length")
    compare(blob, data_at + main + offset, code, label)
    compare_fixups(pages, main + offset, len(code),
                   {position: (2, value, 2) for position, value in targets.items()}, label)
    return len(code)


# Code-object entry, loader-relative calls, and data-object addresses.
MAP_LOAD_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0x22EA, 0x213F7, 0x21578, 0x18301, 0x21746, 0x183D9,
                              0xEB4D0, 0x826DC, 0xEC5C6, 0xC2DFC, 0x9ADFC),
    (RETAIL, "LTART000.DAT"): (0x1CEF, 0x19CF2, 0x19E73, 0x10BFD, 0x1A041, 0x10CD5,
                              0xEBB68, 0x82D74, 0xECC5E, 0xC3494, 0x9B494),
    (PATCH, "LAART000.DAT"): (0x2268, 0x21309, 0x2148A, 0x18226, 0x21658, 0x182FE,
                             0xEDBE4, 0x84DF0, 0xEECDA, 0xC5510, 0x9D510),
    (PATCH, "LTART000.DAT"): (0x1C96, 0x19CFB, 0x19E7C, 0x10C1C, 0x1A04A, 0x10CF4,
                             0xEDD8C, 0x84F98, 0xEEE82, 0xC56B8, 0x9D6B8),
}


def verify_map_loader(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    start, *values = MAP_LOAD_LAYOUT[edition]
    symbols = dict(zip(
        ("SEEK_FILE", "READ_ITEMS", "RESET_SPRITES", "CLEAR_DWORDS", "LINK_SPRITE",
         "MAP_VERSION", "SPRITE_LISTS", "SECTOR_COUNT", "SECTORS", "SPRITES"),
        values, strict=True))
    resources = dict(zip(RESOURCE_SYMBOLS, MAIN_RESOURCES[edition], strict=True))
    map_file = resources["VOICE_HANDLE"] - 4
    map_offsets = resources["MAP_OFFSETS"]
    code = assemble(nasm, work, "game/load_map",
                    f"-DMAP_FILE={map_file}", f"-DMAP_OFFSETS={map_offsets}",
                    *(f"-D{symbol}={value}" for symbol, value in symbols.items()))
    label = f"{version}/{name} map archive loader"
    if len(code) != 0x1EA:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    count = symbols["SECTOR_COUNT"]
    sprites = symbols["SPRITES"]
    targets = {offset: (2, map_file, 2) for offset in
               (0x14, 0x39, 0x7A, 0x91, 0xA8, 0xBF, 0xD8, 0xF1,
                0x10B, 0x125, 0x140, 0x16F, 0x19E)}
    targets[0x0F] = (2, map_offsets, 2)
    targets.update({offset: (2, value, 4) for offset, value in (
        (0x25, symbols["MAP_VERSION"]), (0x3E, symbols["MAP_VERSION"]),
        (0x57, symbols["SPRITE_LISTS"]), (0x68, symbols["SPRITE_LISTS"] + 512),
        (0xF6, count), (0x110, count - 2), (0x14A, symbols["SECTORS"]),
        (0x161, count), (0x179, symbols["SECTORS"] + 0x8000), (0x190, count - 2),
        (0x1AE, sprites), (0x1C6, sprites + 30), (0x1CD, sprites + 28),
    )})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_prologue_sector_tags(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    map_version, _, sector_count, sectors, sprites = MAP_LOAD_LAYOUT[version, name][6:]
    if version == RETAIL:
        start = 0x2FC8
        player_sector, start_wall, stop_wall = 0x8DC4, 0x8D70, 0x8D6C
        train_active, shade_sectors, shade_clock, shade_count = 0x17C2, 0x4C64, 0x8D9C, 0x9112
        operate_sector, operate_sprite = -0x1CF4, -0x1307
        player_x, player_y, player_z = 0x4F9C, 0x4FAC, 0x4FBC
        warp_latch, player_angle, player_sprite = 0x8D90, 0x8DA0, 0x8DB0
        warp_message = 0x562
        warp_source_effect, warp_message_effect = 0x387D, 0x173CB
        update_sector, vector_angle, position_sprite = 0x12031, 0xC479, 0xF720
    else:
        start = 0x2FB6
        player_sector, start_wall, stop_wall = 0xAFDC, 0xAF6C, 0xAF68
        train_active, shade_sectors, shade_clock, shade_count = 0x3410, 0x6EE0, 0xAF94, 0xB32A
        operate_sector, operate_sprite = -0x1D3B, -0x134E
        player_x, player_y, player_z = 0x71B0, 0x71B8, 0x71C0
        warp_latch, player_angle, player_sprite = 0xAF98, 0xAFB4, 0xAFD4
        warp_message = 0x46E
        warp_source_effect, warp_message_effect = 0x387F, 0x173A3
        update_sector, vector_angle, position_sprite = 0x12009, 0xC451, 0xF6F8

    sector_effects = {
        symbol: retail if version == RETAIL else patch
        for symbol, retail, patch in (
            ("WALL_PAN_SECTORS", 0x4C44, 0x6EC0),
            ("WALL_Y_PAN_LIST", 0x4C24, 0x6EA0),
            ("FLOOR_PAN_SECTORS", 0x4C04, 0x63C0),
            ("MOVING_SECTORS", 0x4BF4, 0x63B0),
            ("SECTOR_X_STEP", 0x4BE4, 0x6360),
            ("SECTOR_MIN_X", 0x4C74, 0x6420),
            ("SECTOR_Y_STEP", 0x4BD4, 0x6350),
            ("SECTOR_MIN_Y", 0x4CB4, 0x6460),
            ("SECTOR_MAX_X", 0x4C94, 0x6440),
            ("SECTOR_MAX_Y", 0x4CD4, 0x6480),
            ("SECTOR_BASE_Z", 0x38A4, 0x6230),
            ("DOOR_ANGLE_STEP", 0x3954, 0x62D0),
            ("DOOR_ANGLE", 0x38C4, 0x6250),
            ("DOOR_SOUND_STOP_ANGLE", 0x3A94, 0x6370),
            ("DOOR_OTHER_STOP_ANGLE", 0x3914, 0x6290),
            ("DOOR_TICK_STEP", 0x92A0, 0xB4C6),
            ("DOOR_WALLS", 0x41D4, 0x64A0),
            ("DOOR_VERTEX_Y", 0x47D4, 0x6AA0),
            ("DOOR_VERTEX_X", 0x43D4, 0x66A0),
            ("DOOR_SECTORS", 0x4194, 0x63E0),
            ("ROTATING_SECTORS", 0x8D7C, 0xAF78),
            ("SECTOR_ROTATION_ANGLE", 0x8D78, 0xAF70),
            ("ROTATING_VERTEX_Y", 0x3A34, 0x5AC8),
            ("ROTATING_VERTEX_X", 0x39D4, 0x5A68),
            ("ROTATING_PIVOT_Y", 0x390C, 0x59D0),
            ("ROTATING_PIVOT_X", 0x3904, 0x59C8),
            ("TRAIN_SECTORS", 0x3B94, 0x5C18),
            ("TRACK_MIN_X", 0x37E4, 0x59F0),
            ("TRACK_MIN_Y", 0x3814, 0x5A20),
            ("TRACK_MAX_X", 0x37FC, 0x5A08),
            ("TRACK_MAX_Y", 0x382C, 0x5A38),
            ("TRAIN_SPEED", 0x3844, 0x5A50),
            ("TRAIN_SECTOR_COUNTS", 0x8D80, 0xAF80),
            ("TRAIN_CLOCK", 0x8EA0, 0xB0B8),
            ("LAST_TRAIN_SOUND", 0x8D4C, 0xAF58),
            ("TRAIN_X", 0x388C, 0x6218),
            ("TRAIN_STOP_INDEX", 0x3874, 0x5B40),
            ("TRAIN_STOPS_X", 0x3AD4, 0x5B58),
            ("TRAIN_STOP_TIMER", 0x37CC, 0x59D8),
            ("TRAIN_STOP_COUNT", 0x385C, 0x5B28),
        )
    }
    drag_point = 0x10F72 if version == RETAIL else 0x10F4A
    play_door_sound = -0x2A46 if version == RETAIL else -0x2A34
    rotate_point = 0x120E7 if version == RETAIL else 0x120BF
    segment_box_test = 0xBD6F if version == RETAIL else 0xBD47
    abs_coord_delta = 0x1A891 if version == RETAIL else 0x1A86E
    abs_stop_delta = abs_coord_delta - 7
    table_sqrt = vector_angle + 0xE6
    sector_update_epilogue = 0x35B3 if version == RETAIL else 0x35B5
    patched = version == PATCH
    first_player_case = 0x4F18 if patched else 0x4F28
    fields = (
        ("FIRST_PLAYER", sector_count - 12, 4, (0x0B, 0x330, 0x7A2, 0x96C, 0xB6A, 0xE20)),
        ("NEXT_PLAYER", map_version - 0x68E14, 4, (0x298, 0x557, 0x84D, 0xAB4, 0xCC0, 0xF75)),
        ("PLAYER_SECTOR", player_sector, 2,
         (0x25, 0xC6, 0xEE, 0x153, 0x18F, 0x1AA, 0x1C9, 0x1E7, 0x24C, 0x288,
          0x34C, 0x3AC, 0x3C1, 0x3DE, 0x473, 0x48D, 0x7BE, 0x986, 0xB85, 0xE46)),
        ("PREVIOUS_SECTOR", player_sector - 4, 2, (0x1D0, 0x290)),
        ("SECTOR_TAGS", sectors + 28, 4,
         (0x2E, 0xCF, 0xF7, 0x106, 0x114, 0x15C, 0x198, 0x1B3, 0x1F0, 0x1FF, 0x20D, 0x255, 0x355, 0x1228, 0x1231, 0x1253, 0x12C5, 0x12CE, 0x12F0)),
        ("SECTOR_COUNT", sector_count, 4, (0x12E, 0x227)),
        ("TRAIN_START_WALL", start_wall, 2, (0x3D, 0x11DB, 0x130B)),
        ("TRAIN_STOP_WALL", stop_wall, 2, (0x65, 0x11E2, 0x131A)),
        ("WALL_STATUS", sectors + 0x800A, 4, (0x46, 0x6E, 0x11EB, 0x1314, 0x1323)),
        ("TRAIN_ACTIVE", train_active, 2, (0x4E, 0x76, 0xCDC)),
        ("TRAIN_SOUND_SWITCH", train_active + 12, 2, (0x57, 0x7F, 0xFFE, 0x108E, 0x1105, 0x111E, 0x1193)),
        ("TRAIN_STATE", train_active - 12, 2, (0x87,)),
        ("TAG_81_COUNT", train_active + 2, 2, (0x92, 0xAB)),
        ("TAG_82_COUNT", train_active + 4, 2, (0x9B, 0xB9)),
        ("TRIGGER_SPRITE_HEAD", sector_count - 0x86A, 4, (0x139, 0x232)),
        ("NEXT_STATUS_SPRITE", sprites - 0xAB00, 4, (0x146, 0x23F)),
        ("SPRITE_TAGS", sprites + 32, 4, (0x16E, 0x267)),
        ("SHADE_SECTORS", shade_sectors, 2, (0x2AC, 0x3A5, 0x3BA)),
        ("SHADE_CLOCK", shade_clock, 2, (0x2B5, 0x58F, 0x5C2, 0x5EA, 0x77B)),
        ("CEILING_SHADE", sectors + 7, 4, (0x2E3,)),
        ("FLOOR_SHADE", sectors + 19, 4, (0x2E9,)),
        ("SECTORS", sectors, 4, (0x2F0, 0x3E8, 0x577, 0x639, 0xAE2, 0xD05, 0xD9E)),
        ("WALL_SHADE", sectors + 0x800B, 4, (0x312,)),
        ("SHADE_SECTOR_COUNT", shade_count, 2, (0x322, 0x392)),
        ("WARP_LATCH", warp_latch, 2, (0x363, 0x53D, 0x548)),
        ("PLAYER_X", player_x, 2, (0x378, 0x459, 0x49D, 0x4E4, 0x50B, 0x7D4, 0x817, 0x9C5, 0x9F6, 0xBCF, 0xC00, 0xE80, 0xEA4, 0xED1, 0xF31, 0xF8E, 0x10BB, 0x10CE, 0x114A, 0x115C)),
        ("PLAYER_Y", player_y, 2, (0x371, 0x46A, 0x496, 0x4D9, 0x504, 0x7E3, 0x810, 0x9D9, 0xA06, 0xBE3, 0xC10, 0xE92, 0xEB6, 0xF2A, 0xFAF)),
        ("PLAYER_Z", player_z, 2, (0x488, 0x4F7, 0x7FC, 0x803, 0xF1D)),
        ("WARP_MESSAGE", warp_message, 2, (0x384,)),
        ("WALLS", sectors + 0x8000, 4, (0x415, 0x4B5, 0x4BB, 0x65A, 0x6AE, 0x716, 0x91C, 0x9BE, 0x9EF, 0xA59, 0xBC8, 0xBF9, 0xD28, 0xD44, 0xD69, 0xDC6)),
        ("PLAYER_ANGLE", player_angle, 2, (0x4F0, 0x52E, 0x838, 0xF55)),
        ("PLAYER_SPRITE", player_sprite, 2, (0x512, 0x520, 0x81E, 0x82A, 0xF39, 0xF46)),
        ("SPRITE_ANGLE", sprites + 18, 4, (0x536, 0x840, 0xF5D)),
        ("WALL_PAN_SECTORS", sector_effects["WALL_PAN_SECTORS"], 2, (0x568,)),
        ("WALL_X_PANNING", sectors + 0x800E, 4, (0x5A4,)),
        ("WALL_PAN_SECTOR_COUNT", shade_count - 2, 2, (0x5B4,)),
        ("WALL_Y_PAN_LIST", sector_effects["WALL_Y_PAN_LIST"], 2, (0x5CC,)),
        ("WALL_Y_PANNING", sectors + 0x800F, 4, (0x5D5,)),
        ("WALL_Y_PAN_COUNT", shade_count - 4, 2, (0x5DD,)),
        ("FLOOR_PAN_SECTORS", sector_effects["FLOOR_PAN_SECTORS"], 2, (0x5FC,)),
        ("FLOOR_X_PANNING", sectors + 17, 4, (0x605, 0x74A, 0x752)),
        ("FLOOR_Y_PANNING", sectors + 18, 4, (0x60B, 0x763, 0x76B)),
        ("FLOOR_PAN_COUNT", shade_count - 6, 2, (0x613,)),
        ("MOVING_SECTORS", sector_effects["MOVING_SECTORS"], 2, (0x628,)),
        ("SECTOR_X_STEP", sector_effects["SECTOR_X_STEP"], 2, (0x654, 0x66A, 0x6A8, 0x6BE, 0x710, 0x740, 0x7CD)),
        ("SECTOR_MIN_X", sector_effects["SECTOR_MIN_X"], 2, (0x661,)),
        ("SECTOR_Y_STEP", sector_effects["SECTOR_Y_STEP"], 2, (0x67E, 0x694, 0x6D2, 0x6E8, 0x703, 0x759, 0x7DC)),
        ("SECTOR_MIN_Y", sector_effects["SECTOR_MIN_Y"], 2, (0x68B,)),
        ("SECTOR_MAX_X", sector_effects["SECTOR_MAX_X"], 2, (0x6B5,)),
        ("SECTOR_MAX_Y", sector_effects["SECTOR_MAX_Y"], 2, (0x6DF,)),
        ("SINE_TABLE", sprites - 0x1100, 4, (0x78C,)),
        ("SECTOR_BASE_Z", sector_effects["SECTOR_BASE_Z"], 2, (0x796,)),
        ("MOVING_SECTOR_COUNT", shade_count - 8, 2, (0x85A,)),
        ("DOOR_ANGLE_STEP", sector_effects["DOOR_ANGLE_STEP"], 2, (0x873, 0x8A3, 0x8CE, 0x8EA, 0x95F, 0xA9C, 0xAA5)),
        ("DOOR_ANGLE", sector_effects["DOOR_ANGLE"], 2, (0x881, 0x899, 0x8AD, 0x8DA, 0x92B, 0xA3D, 0xA68)),
        ("DOOR_SOUND_STOP_ANGLE", sector_effects["DOOR_SOUND_STOP_ANGLE"], 2, (0x8B4,)),
        ("DOOR_OTHER_STOP_ANGLE", sector_effects["DOOR_OTHER_STOP_ANGLE"], 2, (0x8E1,)),
        ("DOOR_TICK_STEP", sector_effects["DOOR_TICK_STEP"], 2, (0x8F7, 0xAF9, 0x1285, 0x1330)),
        ("DOOR_WALLS", sector_effects["DOOR_WALLS"], 2, (0x914, 0x9B0, 0xA51)),
        ("DOOR_VERTEX_Y", sector_effects["DOOR_VERTEX_Y"], 2, (0x93A, 0x947, 0xA77, 0xA84)),
        ("DOOR_VERTEX_X", sector_effects["DOOR_VERTEX_X"], 2, (0x941, 0x94D, 0xA7E, 0xA8A)),
        ("DOOR_SECTORS", sector_effects["DOOR_SECTORS"], 2, (0x98E,)),
        ("SWING_DOOR_COUNT", shade_count - 10, 2, (0xAC1,)),
        ("ROTATING_SECTORS", sector_effects["ROTATING_SECTORS"], 2, (0xAD8, 0xB8D)),
        ("SECTOR_ROTATION_ANGLE", sector_effects["SECTOR_ROTATION_ANGLE"], 2, (0xAEE, 0xB0B, 0xB1D, 0xC32, 0xC3E, 0xC50)),
        ("ROTATING_VERTEX_Y", sector_effects["ROTATING_VERTEX_Y"], 2, (0xB31, 0xC64)),
        ("ROTATING_VERTEX_X", sector_effects["ROTATING_VERTEX_X"], 2, (0xB38, 0xC6B)),
        ("ROTATING_PIVOT_Y", sector_effects["ROTATING_PIVOT_Y"], 2, (0xB3F, 0xC72)),
        ("ROTATING_PIVOT_X", sector_effects["ROTATING_PIVOT_X"], 2, (0xB46, 0xC79)),
        ("ROTATING_SECTOR_COUNT", shade_count - 12, 2, (0xCCD,)),
        ("TRAIN_SECTORS", sector_effects["TRAIN_SECTORS"], 2, (0xCF6, 0xD8F, 0xE4D, 0xE60, 0x1216, 0x12B3)),
        ("TRACK_MIN_X", sector_effects["TRACK_MIN_X"], 2, (0xD2E, 0xE86)),
        ("TRACK_MIN_Y", sector_effects["TRACK_MIN_Y"], 2, (0xD3C, 0xE98, 0xFB5)),
        ("TRACK_MAX_X", sector_effects["TRACK_MAX_X"], 2, (0xD4A, 0xEAA)),
        ("TRACK_MAX_Y", sector_effects["TRACK_MAX_Y"], 2, (0xD58, 0xEBC)),
        ("TRAIN_SPEED", sector_effects["TRAIN_SPEED"], 2, (0xD60, 0xDBD, 0xDF6, 0xEC8, 0xF80, 0x1054, 0x1060, 0x1075, 0x107E, 0x1087, 0x11A0, 0x134F, 0x1376)),
        ("SECTOR_SPRITE_HEAD", map_version + 0x8A, 4, (0xDDB,)),
        ("NEXT_SECTOR_SPRITE", sprites - 0x14300, 4, (0xDE8,)),
        ("SPRITES", sprites, 4, (0xE00,)),
        ("TRAIN_SECTOR_COUNTS", sector_effects["TRAIN_SECTOR_COUNTS"], 2, (0xE10, 0x1263, 0x1300)),
        ("TRAIN_HAS_RIDER", train_active + 6, 2, (0xED8, 0xF66, 0x101A)),
        ("TRAIN_MOVEMENT_SOUND", train_active + 8, 2, (0xEE1, 0xFF4, 0x10F3, 0x118A)),
        ("TRAIN_CLOCK", sector_effects["TRAIN_CLOCK"], 2, (0xEE9, 0xF0C, 0x1006, 0x1033, 0x11F1)),
        ("LAST_TRAIN_SOUND", sector_effects["LAST_TRAIN_SOUND"], 2, (0xEEF, 0xF11, 0x100C, 0x1038, 0x11FB)),
        ("TRAIN_X", sector_effects["TRAIN_X"], 2, (0xF88, 0xF94, 0xFEB)),
        ("TRAIN_STOP_INDEX", sector_effects["TRAIN_STOP_INDEX"], 2, (0xFD9, 0x10C5, 0x10D8, 0x1153, 0x1166, 0x11D3, 0x1358, 0x135E, 0x1367, 0x137F, 0x1385, 0x139C)),
        ("TRAIN_STOPS_X", sector_effects["TRAIN_STOPS_X"], 2, (0xFE5,)),
        ("TRAIN_BRAKING", train_active + 10, 2, (0x10FC, 0x1110, 0x1181)),
        ("TRAIN_STOP_TIMER", sector_effects["TRAIN_STOP_TIMER"], 2, (0x113E, 0x11C3, 0x1274, 0x128B, 0x1336, 0x133C, 0x1345)),
        ("TRAIN_STOP_COUNT", sector_effects["TRAIN_STOP_COUNT"], 2, (0x138B, 0x1393)),
        ("TRAIN_COUNT", shade_count - 14, 2, (0x13A4,)),
    )
    code = assemble(nasm, work, "game/prologue_sector_tags",
                    f"-DOPERATE_SECTOR={operate_sector}", f"-DOPERATE_SPRITE={operate_sprite}",
                    f"-DWARP_SOURCE_EFFECT={warp_source_effect}", f"-DWARP_MESSAGE_EFFECT={warp_message_effect}",
                    f"-DUPDATE_SECTOR={update_sector}", f"-DVECTOR_ANGLE={vector_angle}",
                    f"-DPOSITION_SPRITE={position_sprite}", f"-DDRAG_POINT={drag_point}",
                    f"-DPLAY_DOOR_SOUND={play_door_sound}", f"-DROTATE_POINT={rotate_point}",
                    f"-DSEGMENT_BOX_TEST={segment_box_test}",
                    f"-DABS_COORD_DELTA={abs_coord_delta}", f"-DABS_STOP_DELTA={abs_stop_delta}",
                    f"-DTABLE_SQRT={table_sqrt}", f"-DSECTOR_UPDATE_EPILOGUE={sector_update_epilogue}",
                    f"-DPATCHED={int(patched)}", f"-DFIRST_PLAYER_CASE={first_player_case}",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} prologue sector update"
    table_start = 0x13BA if patched else 0x13B8
    if len(code) != table_start + 48 * 4:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    targets.update({
        0x2FD: (2, sectors + 2, 4), 0x3CA: (2, shade_sectors + 2, 2),
        0x3F5: (2, sectors + 2, 4), 0x41F: (2, sectors + 0x8004, 4),
        0x429: (2, sectors + 0x8014, 4), 0x47C: (2, sectors + 20, 4),
        0x4AC: (2, sectors + 0x8008, 4), 0x4C7: (2, sectors + 0x8004, 4),
        0x4CD: (2, sectors + 0x8004, 4),
        0x584: (2, sectors + 2, 4),
        0x646: (2, sectors + 2, 4),
        0x684: (2, sectors + 0x8004, 4),
        0x6D8: (2, sectors + 0x8004, 4),
        0x709: (2, sectors + 0x8004, 4),
        0x771: (2, sectors + 20, 4),
        0x79C: (2, sectors + 20, 4),
        0x7F1: (2, sectors + 20, 4),
        0x9D2: (2, sectors + 0x8004, 4),
        0x9E6: (2, sectors + 0x8008, 4),
        0x9FF: (2, sectors + 0x8004, 4),
        0xB9E: (2, sectors + 0x8014, 4),
        0xBDC: (2, sectors + 0x8004, 4),
        0xC09: (2, sectors + 0x8004, 4),
        0xBF0: (2, sectors + 0x8008, 4),
        0xD12: (2, sectors + 0x2, 4),
        0xDAB: (2, sectors + 0x2, 4),
        0xD36: (2, sectors + 0x8004, 4),
        0xD52: (2, sectors + 0x8004, 4),
        0xE69: (2, sectors + 0x14, 4),
        0xE6F: (2, sectors + 0x14, 4),
    })
    dispatch_cases = (
        *range(0, 8 * 12, 12), *range(0x16F, 0x16F + 8 * 75, 75),
        0x3C4, 0x414, 0x44F, 0x459, *range(0x49B, 0x49B + 8 * 47, 47),
        0x650, 0x692, 0x6BE, 0x6EA, *range(0x719, 0x719 + 6 * 47, 47),
        0x834, *range(0x842, 0x842 + 9 * 42, 42),
    )
    targets.update({table_start + index * 4: (1, first_player_case + offset, 2)
                    for index, offset in enumerate(dispatch_cases)})
    compare_fixups(pages, start, len(code), targets, label)

    return len(code)


def verify_prologue_sequence(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    sprites = MAP_LOAD_LAYOUT[version, name][-1]
    input_state = sprites - 0x100
    if version == RETAIL:
        start = 0x2FC8 + 0x373F
        show_resource, play_sound, finish_sequence = -0x6536, -0x6185, 0x6c35
    else:
        start = 0x2FB6 + 0x3741
        show_resource, play_sound, finish_sequence = -0x6526, -0x6175, 0x6c0b
    code = assemble(nasm, work, "game/prologue_sequence", f"-DINPUT_STATE={input_state}",
                    f"-DSHOW_RESOURCE={show_resource}", f"-DPLAY_SOUND={play_sound}",
                    f"-DFINISH_SEQUENCE={finish_sequence}")
    label = f"{version}/{name} prologue screen sequence"
    if len(code) != 0x7D:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, input_state + key, 4)
               for key, offsets in ((1, (0x13, 0x50)), (0x39, (0x1A, 0x59)),
                                    (0x1C, (0x21, 0x62)), (0x9C, (0x28, 0x6B)))
               for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_prologue_player(blob, data_at, code_pages, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    sector_count, sectors, sprites = MAP_LOAD_LAYOUT[version, name][-3:]
    ouch_sound = SHARED_DATA_OFFSETS[version, name] - 21
    if version == RETAIL:
        start = 0x4440
        player_sprite = 0x8DB0
        position_sprite, sound_source, play_named_sound = 0xF720 - 0x1478, 0x387D - 0x1478, 0x173CB - 0x1478
        clip_move, load_height_tile = 0x1105C - 0x1478, 0xB748 - 0x1478
        vertical_smoothing = 0x16DC
        view_mode, view_width, local_player = 0x911A, 0x8DA4, 0x17A8
        set_viewport, draw_view_border = 0x15DAB - 0x1478, 0xE117 - 0x1478
        input_flags, tick_step = 0x90FE, 0x92A0
        forced_forward, forward_input, strafe_input, turn_input = 0x9128, 0x913D, 0x9137, 0x9131
        player_angle, player_sector = 0x8DA0, 0x8DC4
        player_x, player_y, player_z, view_pitch = 0x4F9C, 0x4FAC, 0x4FBC, 0x4FDC
    else:
        start = 0x4430
        player_sprite = 0xAFD4
        position_sprite, sound_source, play_named_sound = 0xF6F6 - 0x1478, 0x387D - 0x1478, 0x173A1 - 0x1478
        clip_move, load_height_tile = 0x11032 - 0x1478, 0xB71E - 0x1478
        vertical_smoothing = 0x15EA
        view_mode, view_width, local_player = 0xB332, 0xAFA0, 0x33F6
        set_viewport, draw_view_border = 0x15D81 - 0x1478, 0xE0ED - 0x1478
        input_flags, tick_step = 0xB316, 0xB4C6
        forced_forward, forward_input, strafe_input, turn_input = 0xB348, 0xB363, 0xB35D, 0xB357
        player_angle, player_sector = 0xAFB4, 0xAFDC
        player_x, player_y, player_z, view_pitch = 0x71B0, 0x71B8, 0x71C0, 0x71D8

    patched = version == PATCH
    find_near_tag = (0x10716 if patched else 0x10740) - 0x1478
    play_effect = (-0x2A36 if patched else -0x2A46) - 0x1478
    operate_sector = (-0x1D3D if patched else -0x1CF4) - 0x1478
    player_dispatch = 0x4370 if patched else 0x4380
    select_panel_resource = (0x1928C if patched else 0x192CC) - 0x1478
    apply_selector_resource = (0x199E4 if patched else 0x19A24) - 0x1478
    panel_resources = 0x14D0 if patched else 0x15C4
    prepare_map_view = (0x12817 if patched else 0x12841) - 0x1478
    abs_bob_delta = (0x1A86C if patched else 0x1A891) - 0x1478
    bob_offsets = 0x92B8 if patched else 0x70BC
    fields = (
        ("FORCED_FORWARD", forced_forward, 2, (0x19, 0x4E, 0x7B)),
        ("TICK_STEP", tick_step, 2, (0x23, 0xCB, 0x202, 0x338, 0x482, 0x4A6, 0x96A)),
        ("PLAYER_ANGLE", player_angle, 2, (0x2F, 0xEA, 0x13B, 0x233, 0x23D, 0x24B, 0x7CC, 0x868)),
        ("SINE_TABLE", sprites - 0x1100, 4, (0x43, 0x6F, 0xFE, 0x121, 0x153, 0x17B)),
        ("FORWARD_INPUT", forward_input, 2, (0x81, 0xA0, 0xDF, 0x105, 0x1606, 0x1610)),
        ("STRAFE_INPUT", strafe_input, 2, (0xA7, 0x130, 0x15A)),
        ("INPUT_FLAGS", input_flags, 2,
         (0xB6, 0x209, 0x257, 0x260, 0x290, 0x2BB, 0x381, 0x392, 0x3B4, 0x3C5,
          0x52C, 0x55C, 0x599, 0x6DE, 0x83A, 0x1599)),
        ("PLAYER_SECTOR", player_sector, 2, (0x1A2, 0x1CA, 0x2F3, 0x344, 0x3E6, 0x419, 0x7DB, 0x7E5, 0x870)),
        ("PLAYER_Z", player_z, 2, (0x1AA, 0x31E, 0x34B, 0x460, 0x479, 0x497, 0x49F, 0x4C4, 0x4D4, 0x4DC, 0x4FC, 0x504, 0x516, 0x797, 0x879)),
        ("PLAYER_Y", player_y, 2, (0x1B1, 0x352, 0x445, 0x7A3, 0x7F8, 0x816, 0x880, 0x8C1, 0x90F, 0x98C)),
        ("PLAYER_X", player_x, 2, (0x1B8, 0x359, 0x42C, 0x7A9, 0x7FF, 0x81C, 0x887, 0x8CB, 0x919, 0x993)),
        ("SECTORS", sectors, 4, ()),
        ("TURN_INPUT", turn_input, 2, (0x1F8, 0x225)),
        ("VIEW_PITCH", view_pitch, 2, (0x26E, 0x279, 0x282, 0x2A4, 0x2AD, 0x2CF, 0x2DB, 0x16A5, 0x16D3, 0x16E1, 0x16EB)),
        ("HEIGHT_TILE_CACHE", sprites - 0x1C808, 4, (0x404, 0x43C)),
        ("VERTICAL_SMOOTHING", vertical_smoothing, 2, (0x46C,)),
        ("PLAYER_Z_VELOCITY", player_z + 8, 2, (0x48B, 0x4B2, 0x4BE, 0x4E2, 0x50A)),
        ("VIEW_MODE", view_mode, 2, (0x522, 0x15B2, 0x15BB, 0x15D2)),
        ("MAP_ZOOM", player_z + 16, 2, (0x53F, 0x548, 0x551, 0x574, 0x584, 0x58D)),
        ("VIEW_WIDTH", view_width, 2, (0x5AD, 0x5BB, 0x5D0, 0x624, 0x6F3, 0x702, 0x717, 0x73A)),
        ("LOCAL_PLAYER", local_player, 2, (0x5C3, 0x70A, 0x15C3, 0x15DA)),
        ("PLAYER_SPRITE", player_sprite, 2, (0x7B2, 0x7BE)),
        ("SPRITE_ANGLE", sprites + 18, 4, (0x7D4,)),
        ("SECTOR_COUNT", sector_count, 4, (0x7EC, 0x14E7)),
        ("OUCH_SOUND", ouch_sound, 2, (0x828,)),
        ("NEAR_TAG_DISTANCE", 0xAF8C if patched else 0x8D8C, 2, (0x852,)),
        ("NEAR_TAG_SPRITE", view_mode - 6, 2, (0x857,)),
        ("NEAR_TAG_WALL", view_mode - 2, 2,
         (0x85C, 0x893, 0x8AA, 0x8E3, 0x8F8, 0x931, 0x947, 0x9C6,
          0xA2D, 0xA93, 0xAA4, 0xB49, 0xBE1, 0xBEF,
          0xC2E, 0xC5A, 0xCA5, 0xCF0, 0xD3B, 0xD86, 0xDD1, 0xE1C, 0xE67, 0xEAF,
          0xF0E, 0xF44, 0xF86, 0xFB5, 0xFE4, 0x1013, 0x1042, 0x1071, 0x10A0, 0x10CF,
          0x113B, 0x117D, 0x11A9, 0x11D5, 0x1204, 0x1233, 0x1262, 0x1291, 0x12C0,
          0x14A7, 0x1508, 0x1536, 0x1558, 0x1570)),
        ("NEAR_TAG_SECTOR", view_mode - 4, 2, (0x861, 0xBAF, 0xBB9)),
        ("WALL_TAGS", sectors + 0x801C, 4, (0x89C, 0x9B8, 0xBF8, 0xC13, 0x10FD, 0x14B0, 0x1526, 0x1548)),
        ("WALL_OVERPIC", sectors + 0x8012, 4, (0x8B4, 0x8ED, 0x1512, 0x151E, 0x1540, 0x1562, 0x157A)),
        ("WATER_SOUND", ouch_sound + 9, 2, (0x8D7, 0x925, 0x9AB)),
        ("WALL_PIC", sectors + 0x8010, 4,
         (0x902, 0x93B, 0x9D0, 0xA26, 0xA46, 0xA5C, 0xB53,
          0xC38, 0xC64, 0xCAF, 0xCFA, 0xD45, 0xD90, 0xDDB, 0xE26, 0xE71, 0xEB9,
          0xF18, 0xF4E, 0xF90, 0xFBF, 0xFEE, 0x101D, 0x104C, 0x107B, 0x10AA, 0x10D9,
          0x1119, 0x1145, 0x1187, 0x11B3, 0x11DF, 0x120E, 0x123D, 0x126C, 0x129B, 0x12CA,
          0x12FD, 0x132D, 0x1357, 0x1381, 0x13AB, 0x13D5, 0x13FF, 0x1429, 0x1453, 0x147D)),
        ("PLAYER_WATER_WALL", 0xAF7C if patched else 0x8D74, 2, (0x94F, 0x95B)),
        ("WATER_SOUND_TIMER", 0xAF74 if patched else 0x8D54, 2, (0x971, 0x97E, 0x99A)),
        ("ACTIVE_CONTROL_WALL", 0x3422 if patched else 0x17D4, 2, (0x9FE, 0xA06, 0xA15, 0xA3F)),
        ("WALL_SHADE", sectors + 0x800B, 4, (0xA0F, 0xA38, 0xA9C)),
        ("SAVED_CONTROL_TILE", 0x3426 if patched else 0x17D8, 2, (0xA1F, 0xA4C, 0xAD2)),
        ("CONTROL_LINK_WALL", 0xAF48 if patched else 0x8D50, 2, (0xA52,)),
        ("WALL_STATUS", sectors + 0x800A, 4, (0xA64, 0xA73)),
        ("CONTROL_OTHER_WALL", 0xAF54 if patched else 0x8D5C, 2, (0xA6A,)),
        ("TIMED_CONTROL_ACTIVE", 0x15D1 if patched else 0x16C3, 2, (0xA89, 0xAB0)),
        ("TIMED_CONTROL_WALL", 0xAF5C if patched else 0x8D60, 2, (0xAA9,)),
        ("GAME_CLOCK", 0xB0B8 if patched else 0x8EA0, 2, (0xAB7, 0x1713, 0x1735)),
        ("TIMED_CONTROL_START", 0xB05C if patched else 0x8E54, 2, (0xABC,)),
        ("CONTROL_SELECTION", 0x3408 if patched else 0x17BA, 2,
         (0xAEA, 0xAF6, 0xB02, 0xB0E, 0xB1A, 0xB26, 0xB32, 0xB3E)),
        ("CONTROL_COMMAND", 0x340C if patched else 0x17BE, 2, (0xB76, 0xB85, 0xB94)),
        ("USE_LATCH", view_mode + 6, 2, (0xBA1, 0xBD9, 0x1585, 0x158E)),
        ("SECTOR_HIGH_TAG", sectors + 30, 4, (0xBC5,)),
        ("PANEL_ACTIVE", 0x33FC if patched else 0x17AE, 2, (0xC20, 0xEFE, 0xF39)),
        ("PANEL_RESOURCE_ENABLED", 0x14F8 if patched else 0x15EC, 2,
         (0xC6D, 0xCB8, 0xD03, 0xD4E, 0xD99, 0xDE4, 0xE2F, 0xE7A, 0xEC2,
          0xF57, 0xF99, 0xFC8, 0xFF7, 0x1026, 0x1055, 0x1084, 0x10B3, 0x10E2)),
        ("PANEL_RESOURCE_INDEX", 0x14FE if patched else 0x15F2, 2,
         (0xC7B, 0xC84, 0xCC6, 0xCCF, 0xD11, 0xD1A, 0xD5C, 0xD65, 0xDA7, 0xDB0, 0xDF2, 0xDFB,
          0xE3D, 0xE46, 0xE88, 0xE91, 0xED0, 0xED9, 0xF65, 0xFA7, 0xFD6, 0x1005,
          0x1034, 0x1063, 0x1092, 0x10C1, 0x10F0)),
        ("PANEL_RESOURCES", panel_resources, 2,
         (0xC8B, 0xCD6, 0xD21, 0xD6C, 0xDB7, 0xE02, 0xE4D, 0xE98, 0xEE0, 0xF6C, 0x116C, 0x134B)),
        ("SELECTOR_ACTIVE", 0x33FA if patched else 0x17AC, 2, (0x110B, 0x12EF, 0x131F)),
        ("SELECTOR_RESOURCE_ENABLED", 0x14FA if patched else 0x15EE, 2,
         (0x114E, 0x1190, 0x11BC, 0x11E8, 0x1217, 0x1246, 0x1275, 0x12A4, 0x12D3,
          0x1336, 0x1360, 0x138A, 0x13B4, 0x13DE, 0x1408, 0x1432, 0x145C, 0x1486)),
        ("SELECTOR_RESOURCE_INDEX", 0x14FC if patched else 0x15F0, 2,
         (0x115C, 0x1165, 0x119E, 0x11CA, 0x11F6, 0x1225, 0x1254, 0x1283, 0x12B2, 0x12E1,
          0x1344, 0x136E, 0x1398, 0x13C2, 0x13EC, 0x1416, 0x1440, 0x146A, 0x1494)),
        ("TRIGGER_SPRITE_HEAD", sector_count - 0x86A, 4, (0x14F2,)),
        ("NEXT_STATUS_SPRITE", sprites - 0xAB00, 4, (0x14FF,)),
        ("VIEW_TOGGLE_LATCH", view_mode + 2, 2, (0x15A9, 0x15EA, 0x15F3)),
        ("BOB_PENDING", 0x15CD if patched else 0x16BF, 2, (0x15FA, 0x16AF)),
        ("MOVEMENT_TICKS", 0xB34E if patched else 0x912A, 2, (0x1622, 0x16B7, 0x16BF)),
        ("BOB_PHASE", 0xB0B0 if patched else 0x8E98, 2, (0x1633, 0x1640, 0x167F, 0x16C8)),
        ("BOB_OFFSET_LOCK", 0xB098 if patched else 0x8E7C, 2, (0x1647,)),
        ("BOB_OFFSET_X", bob_offsets, 2, (0x1672,)),
        ("BOB_OFFSET_Y", bob_offsets + 8, 2, (0x166B,)),
        ("NEUTRAL_VIEW_PITCH", bob_offsets + 16, 2, (0x169E, 0x16D9)),
        ("TRAIN_SOUND_INHIBIT", 0x15ED if patched else 0x16DF, 2, (0x16F2,)),
        ("TRAIN_HAS_RIDER", 0x3416 if patched else 0x17C8, 2, (0x16FC,)),
        ("TRAIN_STATE", 0x3404 if patched else 0x17B6, 2, (0x1705,)),
        ("LAST_PLAYER_TRAIN_SOUND", bob_offsets - 16, 2, (0x1719, 0x173B)),
        ("PLAYER_TRAIN_SOUND_SOURCE", 0xAF50 if patched else 0x8D48, 2, (0x1726,)),
    )
    code = assemble(nasm, work, "game/prologue_player", f"-DCLIP_MOVE={clip_move}",
                    f"-DLOAD_HEIGHT_TILE={load_height_tile}",
                    f"-DSET_VIEWPORT={set_viewport}", f"-DDRAW_VIEW_BORDER={draw_view_border}",
                    f"-DPOSITION_SPRITE={position_sprite}", f"-DSOUND_SOURCE={sound_source}",
                    f"-DPLAY_NAMED_SOUND={play_named_sound}",
                    f"-DFIND_NEAR_TAG={find_near_tag}", f"-DPLAY_EFFECT={play_effect}",
                    f"-DOPERATE_SECTOR={operate_sector}", f"-DPLAYER_DISPATCH={player_dispatch}",
                    f"-DSELECT_PANEL_RESOURCE={select_panel_resource}",
                    f"-DAPPLY_SELECTOR_RESOURCE={apply_selector_resource}",
                    f"-DPREPARE_MAP_VIEW={prepare_map_view}", f"-DABS_BOB_DELTA={abs_bob_delta}",
                    "-DPREPARE_OTHER_VIEW=0x2539", "-DPLAY_PLAYER_TRAIN_SOUND=0x26AA",
                    "-DPLAYER_UPDATE_EPILOGUE=0x213B",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} prologue player update"
    if len(code) != 0x1747:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    targets.update({
        0x1D3: (2, sectors + 20, 4),
        0x1DD: (2, sectors + 8, 4),
        0x1EF: (2, input_flags + 1, 2),
        0x2FC: (2, sectors + 28, 4),
        0x3EF: (2, sectors + 16, 4),
        0x3FD: (2, sectors + 26, 4),
        0x423: (2, sectors + 26, 4),
        0xAE4: (1, player_dispatch, 2),
        0xC53: (1, player_dispatch + 0x20, 2),
        0xF33: (1, player_dispatch + 0x48, 2),
        0x1134: (1, player_dispatch + 0x70, 2),
        0x1318: (1, player_dispatch + 0x98, 2),
        0x14BF: (2, sectors + 28, 4),
        0x14CD: (2, sectors + 28, 4),
    })
    targets.update({
        offset: (2, panel_resources + index * 4, 2)
        for index, offset in enumerate(
            (0x1375, 0x139F, 0x13C9, 0x13F3, 0x141D, 0x1447, 0x1471, 0x149B), start=1)
    })
    compare_fixups(pages, start, len(code), targets, label)
    sound_names = assemble(nasm, work, "game/prologue_sound_names")
    if len(sound_names) != 21:
        raise ValueError(f"{label}: wrong sound-name block length")
    sound_names_start = code_pages * PAGE_SIZE + ouch_sound
    compare(blob, data_at + sound_names_start, sound_names, f"{label} sound filenames")
    compare_fixups(pages, sound_names_start, len(sound_names), {}, label)
    return len(code) + len(sound_names)


def verify_prologue_view_and_tick(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    map_version, _, sector_count = MAP_LOAD_LAYOUT[version, name][6:9]
    sectors = MAP_LOAD_LAYOUT[version, name][-2]
    patched = version == PATCH
    start = 0x5B77 if patched else 0x5B87
    renderer_shift = 0x2A if patched else 0
    render_calls = {
        "DRAW_ROOMS": 0x559D - renderer_shift,
        "DRAW_MASKS": 0xCB50 - renderer_shift,
        "DRAW_SCALED_OVERLAY": 0x166AE - renderer_shift,
        "DRAW_MAP_VIEW": 0x12C95 - renderer_shift,
        "DRAW_INTERFACE_ONE": 0x2FBC,
        "DRAW_INTERFACE_FOUR": 0x3499,
        "DRAW_INTERFACE_MENU": 0x32AB,
        "SHOW_PROLOGUE_SCREENS": 0x373F,
        "PRESENT_FRAME": 0xB205 - renderer_shift,
    }
    fields = (
        ("FIRST_PLAYER", sector_count - 12, sector_count - 12, 4, (0x23,)),
        ("PLAYER_X", 0x4F9C, 0x71B0, 2, (0x33,)),
        ("OLD_PLAYER_X", 0x4F94, 0x7180, 2, (0x3A, 0x47)),
        ("PLAYER_Y", 0x4FAC, 0x71B8, 2, (0x51,)),
        ("OLD_PLAYER_Y", 0x4FA4, 0x7188, 2, (0x58, 0x65)),
        ("PLAYER_Z", 0x4FBC, 0x71C0, 2, (0x70, 0x19B, 0x1A3)),
        ("OLD_PLAYER_Z", 0x4FB4, 0x7190, 2, (0x77, 0x84)),
        ("VIEW_PITCH", 0x4FDC, 0x71D8, 2, (0x8F, 0x169, 0x175, 0x1B1)),
        ("OLD_VIEW_PITCH", 0x4F8C, 0x71A8, 2, (0x96, 0xA3)),
        ("PLAYER_ANGLE", 0x8DA0, 0xAFB4, 2, (0xB1,)),
        ("OLD_PLAYER_ANGLE", 0x8D94, 0xAF9C, 2, (0xB9,)),
        ("MAP_ZOOM", 0x4FCC, 0x71D0, 2, (0xE1,)),
        ("OLD_MAP_ZOOM", 0x4CF4, 0x7198, 2, (0xE8, 0xF5)),
        ("NEXT_PLAYER", map_version - 0x68E14, map_version - 0x68E14, 4, (0x101,)),
    )
    definitions = [(symbol, retail if version == RETAIL else patch, width, offsets)
                   for symbol, retail, patch, width, offsets in fields]
    view_definitions = definitions + [
        ("VIEW_MODE", 0xB332 if patched else 0x911A, 2, (0x117, 0x270)),
        ("PLAYER_SECTOR", 0xAFDC if patched else 0x8DC4, 2, (0x125, 0x181)),
        ("LOCAL_PLAYER", 0x33F6 if patched else 0x17A8, 2, (0x154,)),
        ("OVERLAY_GATE", 0xB090 if patched else 0x8E74, 2, (0x15C,)),
        ("FLOOR_Z", sectors + 20, 4, (0x18A,)),
        ("OVERLAY_STARTED", 0x16A6 if patched else 0x1798, 2, (0x1BE, 0x1D2)),
        ("GAME_CLOCK", 0xB0B8 if patched else 0x8EA0, 2, (0x1C6, 0x1F5)),
        ("OVERLAY_START", 0xB058 if patched else 0x8E50, 2, (0x1CB, 0x1FB)),
        ("OVERLAY_ELAPSED", 0xB03C if patched else 0x8E38, 2,
         (0x1DA, 0x1E6, 0x200, 0x206, 0x20F, 0x220, 0x23A, 0x268)),
        ("INTERFACE_STATE", 0x15ED if patched else 0x16DF, 2, (0x291, 0x2FB)),
        ("INTERFACE_MODE", 0x15EF if patched else 0x16E1, 2, (0x2BC, 0x2F2)),
        ("TAG_81_COUNT", 0x3412 if patched else 0x17C4, 2, (0x2D0, 0x2DA)),
        ("TAG_82_COUNT", 0x3414 if patched else 0x17C6, 2, (0x2E8, 0x304)),
    ]
    code = assemble(nasm, work, "game/prologue_view",
                    *(f"-D{symbol}={address - 0x2BBF}" for symbol, address in render_calls.items()),
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in view_definitions))
    label = f"{version}/{name} prologue view rendering"
    if len(code) != 0x315:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in view_definitions for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)

    tick_fields = {
        "FIRST_PLAYER": (0x04, 0x7F), "NEXT_PLAYER": (0x6A, 0x96),
        "PLAYER_X": (0x13, 0xD1), "OLD_PLAYER_X": (0x1A,),
        "PLAYER_Y": (0x21, 0xDD), "OLD_PLAYER_Y": (0x28,),
        "PLAYER_Z": (0x2F,), "OLD_PLAYER_Z": (0x36,),
        "VIEW_PITCH": (0x3D,), "OLD_VIEW_PITCH": (0x44,),
        "PLAYER_ANGLE": (0x4C,), "OLD_PLAYER_ANGLE": (0x54,),
        "MAP_ZOOM": (0x5B,), "OLD_MAP_ZOOM": (0x62,),
    }
    tick_definitions = [(symbol, address, width, tick_fields[symbol])
                        for symbol, address, width, _ in definitions]
    if version == RETAIL:
        tick_start, tick_step, clock, local_player = 0x6784, 0x92A0, 0x8D9C, 0x17A8
        animation = 0x5948
    else:
        tick_start, tick_step, clock, local_player = 0x6774, 0xB4C6, 0xAF94, 0x33F6
        animation = 0x591E
    tick_definitions.extend((
        ("TICK_STEP", tick_step, 2, (0x73, 0x9F, 0xAE, 0xB9)),
        ("PREVIOUS_TICK_STEP", tick_step - 1, 2, (0xB3,)),
        ("ANIMATION_CLOCK", clock, 2, (0x79,)),
        ("LOCAL_PLAYER", local_player, 2, (0xCA,)),
    ))
    sector_update = 0x2FC8 if version == RETAIL else 0x2FB6
    tick = assemble(nasm, work, "game/prologue_tick",
                    f"-DUPDATE_PLAYER={start - 0x1747 - tick_start}",
                    f"-DADVANCE_ANIMATIONS={animation - 0x37BC}",
                    f"-DUPDATE_SECTORS={sector_update - tick_start}",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in tick_definitions))
    tick_label = f"{version}/{name} prologue simulation tick and sound volume"
    if len(tick) != 0x10D:
        raise ValueError(f"{tick_label}: wrong routine length")
    compare(blob, data_at + tick_start, tick, tick_label)
    tick_targets = {offset: (2, address, width)
                    for _, address, width, offsets in tick_definitions for offset in offsets}
    compare_fixups(pages, tick_start, len(tick), tick_targets, tick_label)
    return len(code) + len(tick)


def verify_prologue_interface(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    patched = version == PATCH
    start = 0x5E9C - (0x10 if patched else 0)
    first_menu_case = 0x61BC if patched else 0x61CC
    marker_frame = 0x15F3 if patched else 0x16E5
    selection = marker_frame - 4
    draw_tile = (0xDD09 if patched else 0xDD33) - 0x2ED4
    frame_epilogue = (-0x1141 if patched else -0x10F8) - 0x2ED4
    key_state = MAP_LOAD_LAYOUT[version, name][-1] - 0x100
    play_menu_sound = (-0x2A36 if patched else -0x2A46) - 0x2ED4
    menu_dispatch = start + 0x1F8
    resource_menu_case = start + 0x4C9
    resource_menu_dispatch = start + 0x468
    setup_records = 0xB366 if patched else 0x9140
    fields = (
        ("GAME_CLOCK", 0xB0B8 if patched else 0x8EA0, 2, (0x214, 0x33B, 0x35F, 0x39F, 0x484, 0x4CF, 0x51B, 0x6F2, 0x84D)),
        ("ANIMATION_CLOCK", 0xAF94 if patched else 0x8D9C, 2, (0x21A, 0x48A, 0x6F8)),
        ("TICK_STEP", 0xB4C6 if patched else 0x92A0, 2, (0x22B, 0x49B, 0x709)),
        ("SAVED_CLOCK", 0xB07C if patched else 0x8E58, 2, (0x336, 0x39A, 0x4CA, 0x516, 0x848)),
        ("INTERFACE_STATE", selection - 2, 2, (0x342, 0x34D, 0x358, 0x393, 0x4D6, 0x522, 0x564, 0x577, 0x5A8, 0x815, 0x854)),
        ("MENU_ACTION_TIME", 0xB050 if patched else 0x8E34, 2, (0x364,)),
        ("FORWARD_INPUT", 0xB363 if patched else 0x913D, 2, (0x3C0,)),
        ("STRAFE_INPUT", 0xB35D if patched else 0x9137, 2, (0x3C7,)),
        ("TURN_INPUT", 0xB357 if patched else 0x9131, 2, (0x3CE,)),
        ("RESOURCE_MENU_FLAG", marker_frame + 2, 2, (0x591,)),
        ("RESOURCE_MENU_VALUE", marker_frame - 26, 2, (0x59A,)),
        ("TIMED_CONTROL_ACTIVE", marker_frame - 34, 2, (0x5B1,)),
        ("SETUP_RECORD_SOUND", setup_records + 23, 2, (0x622,)),
        ("SOUND_NUMBERS", marker_frame + 4, 2, (0x62D,)),
        ("SETUP_RECORDS", setup_records, 2, (0x684, 0x80B)),
        ("RESOURCE_SELECTION", marker_frame - 2, 2, (0x6B4, 0x734, 0x73B, 0x745, 0x79F, 0x7A6, 0x7B0, 0x802)),
    )
    code = assemble(nasm, work, "game/prologue_interface",
                    "-DMENU_ROWS=0x61", f"-DFIRST_MENU_CASE={first_menu_case}",
                    f"-DMARKER_FRAME={marker_frame}", f"-DMENU_SELECTION={selection}",
                    f"-DDRAW_TILE={draw_tile}", f"-DFRAME_EPILOGUE={frame_epilogue}",
                    "-DSHOW_PROLOGUE_SCREENS=0x86B",
                    f"-DPLAY_MENU_SOUND={play_menu_sound}", f"-DKEY_STATE={key_state}",
                    f"-DMENU_DISPATCH={menu_dispatch}",
                    "-DOPTION_TILES_LEFT=0x71", "-DOPTION_TILES_RIGHT=0x79",
                    f"-DRESOURCE_MENU_DISPATCH={resource_menu_dispatch}",
                    f"-DRESOURCE_MENU_CASE={resource_menu_case}",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} prologue interface"
    if len(code) != 0x86B:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, marker_frame, 2) for offset in (0x1BB, 0x1E4, 0x1EA, 0x6A7, 0x6D2, 0x6D8)}
    targets[0x1C8] = (2, selection, 2)
    targets[0xF8] = (1, 0x61, 2)
    targets.update({0x1F8 + index * 4: (1, first_menu_case + delta, 2)
                    for index, delta in enumerate((0, 0x25, 0x1A, 0x25))})
    targets[0x32C] = (1, menu_dispatch, 2)
    targets.update({offset: (2, selection, 2)
                    for offset in (0x256, 0x25D, 0x267, 0x2C1, 0x2C8, 0x2D2, 0x31A, 0x324, 0x410, 0x42F, 0x4AF, 0x4BD, 0x7F8)})
    targets.update({offset: (2, key_state + key, 4)
                    for key, offsets in (
                        (0x48, (0x231, 0x280, 0x70F, 0x75E)), (0xC8, (0x23A, 0x287, 0x718, 0x765)),
                        (0x4D, (0x243, 0x28E, 0x721, 0x76C)), (0xCD, (0x24C, 0x295, 0x72A, 0x773)),
                        (0x50, (0x29C, 0x2EB, 0x77A, 0x7C9)), (0xD0, (0x2A5, 0x2F2, 0x783, 0x7D0)),
                        (0x4B, (0x2AE, 0x2F9, 0x78C, 0x7D7)), (0xCB, (0x2B7, 0x300, 0x795, 0x7DE)),
                        (0x1C, (0x307, 0x37B, 0x50A, 0x557, 0x7E5, 0x82E)),
                        (0x9C, (0x310, 0x382, 0x501, 0x550, 0x7EE, 0x835)),
                        (1, (0x389, 0x3A5, 0x4EF, 0x52A, 0x542, 0x83C, 0x85C)),
                        (0x15, (0x4A1,)), (0x31, (0x4F8, 0x549)),
                    ) for offset in offsets})
    targets.update({offset: (2, address, width)
                    for _, address, width, offsets in fields for offset in offsets})
    targets.update({0x468 + index * 4: (1, resource_menu_case + delta, 2)
                    for index, delta in enumerate((0, 0x98, 0xAB, 0xDC))})
    targets.update({0x3E4: (1, 0x71, 2), 0x3ED: (1, 0x79, 2), 0x4C5: (1, resource_menu_dispatch, 2)})
    compare_fixups(pages, start, len(code), targets, label)

    tile_tables = assemble(nasm, work, "game/prologue_interface_constants")
    compare(blob, data_at + 0x61, tile_tables, f"{label} row and tile tables")
    compare_fixups(pages, 0x61, len(tile_tables), {}, label)
    return len(code) + len(tile_tables)


def verify_prologue_spawn(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    patched = version == PATCH
    map_version, _, sector_count, sectors, sprites = MAP_LOAD_LAYOUT[version, name][6:]
    start = 0x6881 if patched else 0x6891
    call_shift = 0x2A if patched else 0
    calls = {
        "INSERT_SPRITE": 0xC133 - call_shift,
        "PREPARE_DISPLAY": 0x6AAB - call_shift,
        "SET_VIEWPORT": 0x124E2 - call_shift,
        "DRAW_VIEW_BORDER": 0xA84E - call_shift,
        "RESTORE_REGISTERS": -0x314,
        "RANDOM_NUMBER": 0x16FB0 if patched else 0x16FD5,
        "POINT_IN_SECTOR": 0x8AD0 - call_shift,
        "VECTOR_ANGLE": 0x8BB0 - call_shift,
        "PLAY_SPATIAL_SOUND": -0x62FF if patched else -0x630F,
    }
    fields = (
        ("FIRST_PLAYER", sector_count - 12, 4, (0x07,)),
        ("PLAYER_SECTOR", 0xAFDC if patched else 0x8DC4, 2, (0x1D,)),
        ("PLAYER_SPRITE", 0xAFD4 if patched else 0x8DB0, 2, (0x2C,)),
        ("PLAYER_X", 0x71B0 if patched else 0x4F9C, 2, (0x3D, 0x2A4, 0x2CA)),
        ("PLAYER_Y", 0x71B8 if patched else 0x4FAC, 2, (0x4B, 0x296, 0x2DB)),
        ("PLAYER_Z", 0x71C0 if patched else 0x4FBC, 2, (0x59,)),
        ("PLAYER_ANGLE", 0xAFB4 if patched else 0x8DA0, 2, (0x98, 0x27C)),
        ("NEXT_PLAYER", map_version - 0x68E14, 4, (0xDF,)),
        ("LOCAL_PLAYER", 0x33F6 if patched else 0x17A8, 2, (0xF4, 0x15D, 0x274, 0x2C3)),
        ("VIEW_WIDTH", 0xAFA0 if patched else 0x8DA4, 2, (0xFD, 0x118, 0x165)),
        ("SECTOR_COUNT", sector_count, 4, (0x1B4,)),
        ("SECTORS", sectors, 4, (0x1D5,)),
        ("WALLS", sectors + 0x8000, 4, (0x1FA,)),
        ("SPATIAL_SOUND_ENABLED", 0x14F8 if patched else 0x15EC, 2, (0x266,)),
    )
    sprite_fields = (
        ("X", 0, 0x44), ("Y", 4, 0x52), ("Z", 8, 0x66),
        ("STATUS", 12, 0x6D), ("SHADE", 13, 0x7F),
        ("X_REPEAT", 14, 0x87), ("Y_REPEAT", 15, 0x8F), ("TILE", 16, 0x76),
        ("ANGLE", 18, 0xA0), ("X_VELOCITY", 20, 0xA8), ("Y_VELOCITY", 22, 0xB2),
        ("Z_VELOCITY", 24, 0xBC), ("OWNER", 26, 0xCC), ("TAGS", 32, 0xD3),
    )
    fields += tuple((f"SPRITE_{symbol}", sprites + delta, 4, (offset,))
                    for symbol, delta, offset in sprite_fields)
    code = assemble(nasm, work, "game/prologue_spawn",
                    *(f"-D{symbol}={address}" for symbol, address in calls.items()),
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} prologue spawn and sprite sound"
    if len(code) != 0x315:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    targets.update({
        0x1C6: (2, sectors + 8, 4), 0x1CC: (2, sectors + 20, 4),
        0x1E2: (2, sectors + 2, 4), 0x200: (2, sectors + 0x8004, 4),
        0x28F: (2, sprites + 4, 4), 0x29D: (2, sprites, 4),
        0x2D1: (2, sprites, 4), 0x2E2: (2, sprites + 4, 4),
    })
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_prologue_input(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    patched = version == PATCH
    layout = MAP_LOAD_LAYOUT[version, name]
    map_version, sector_count = layout[6], layout[8]
    start = 0x6B96 if patched else 0x6BA6
    sample = 0xB4E4 if patched else 0x92BE
    sprites = layout[-1]
    calls = {
        "READ_MOUSE": 0xE8BC if patched else 0xE8E6,
        "READ_CONTROLLER": 0x141E6 if patched else 0x14210,
        "COPY_BYTES": 0x16FE4 if patched else 0x17009,
        "ABS_VALUE": 0x16F9C if patched else 0x16FC1,
        "APPLY_PANEL_RESOURCE": 0x159C3 if patched else 0x15A03,
        "APPLY_SELECTOR_RESOURCE": 0x1611B if patched else 0x1615B,
        "INPUT_EPILOGUE": -0x319,
    }
    fields = (
        ("BASE_FORWARD", map_version + 0x3C, 4, (0x0F,)),
        ("BASE_STRAFE", map_version + 0x38, 4, (0x1A,)),
        ("BASE_TURN", map_version + 0x34, 4, (0x25,)),
        ("FORWARD_INPUT", 0xB363 if patched else 0x913D, 2, (0x15, 0x9F, 0xC8, 0x1BA, 0x1FC)),
        ("STRAFE_INPUT", 0xB35D if patched else 0x9137, 2, (0x20, 0x1D3, 0x20E)),
        ("TURN_INPUT", 0xB357 if patched else 0x9131, 2, (0x2B, 0x70, 0x98, 0x1A1, 0x1EA)),
        ("INPUT_DEVICE", sector_count - 4, 4, (0x31,)),
        ("DEVICE_SAMPLE", sample, 2, (0xD7, 0xEA, 0xFB)),
        ("PREVIOUS_SAMPLE", sample - 28, 2, (0xEF, 0xF6)),
        ("INPUT_FLAGS", 0xB316 if patched else 0x90FE, 2, (0x219, 0x23D, 0x273)),
        ("PREVIOUS_BUTTONS", 0x33F8 if patched else 0x17AA, 2, (0x22E, 0x268, 0x293)),
        ("PLAYER_CONTROL_STATE", 0xAFA8 if patched else 0x8DB4, 2, (0x284,)),
        ("GAME_CLOCK", 0xB0B8 if patched else 0x8EA0, 2, (0x29F, 0x43B)),
        ("ANIMATION_CLOCK", 0xAF94 if patched else 0x8D9C, 2, (0x2A5,)),
        ("TICK_STEP", sample - 30, 2, (0x2B8,)),
        ("PANEL_RESOURCE_INDEX", 0x14FE if patched else 0x15F2, 2,
         (0x2C8, 0x2CF, 0x2D9, 0x2E7, 0x2FD, 0x320, 0x327, 0x331, 0x33F, 0x355, 0x426)),
        ("PANEL_WALL", 0xAF64 if patched else 0x8D68, 2, (0x2EC, 0x344)),
        ("WALL_PIC", layout[-2] + 0x8010, 4, (0x2F6, 0x34E, 0x3A6, 0x3FE)),
        ("PANEL_RESOURCES", 0x14D0 if patched else 0x15C4, 2, (0x304, 0x35C, 0x3B4, 0x40C)),
        ("SELECTOR_RESOURCE_INDEX", 0x14FC if patched else 0x15F0, 2,
         (0x378, 0x37F, 0x389, 0x397, 0x3AD, 0x3D0, 0x3D7, 0x3E1, 0x3EF, 0x405, 0x41D)),
        ("SELECTOR_WALL", 0xAF60 if patched else 0x8D64, 2, (0x39C, 0x3F4)),
        ("PACKED_RESOURCE_INDICES", 0x15E9 if patched else 0x16DB, 2, (0x42D,)),
        ("SAVED_CLOCK", 0xB07C if patched else 0x8E58, 2, (0x440,)),
        ("INTERFACE_STATE", 0x15ED if patched else 0x16DF, 2, (0x447,)),
        ("VIEW_CYCLE", sector_count + 30, 4, (0x46A, 0x470, 0x47D)),
    )
    key_state = sprites - 0x100
    code = assemble(nasm, work, "game/prologue_input",
                    f"-DKEY_STATE={key_state}",
                    *(f"-D{symbol}={address - 0x315}" for symbol, address in calls.items()),
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} prologue input and resource controls"
    if len(code) != 0x487:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    targets.update({offset: (2, sample + delta, 2)
                    for delta, offsets in (
                        (4, (0xE2,)), (8, (0x10B,)), (10, (0x168, 0x1C3, 0x203)),
                        (14, (0x13F, 0x1AA, 0x1F1)), (16, (0x116,)), (18, (0x12F, 0x191, 0x1DC)),
                    ) for offset in offsets})
    targets.update({offset: (2, key_state + key, 4)
                    for key, offsets in (
                        (0x39, (0x24E,)), (0x1A, (0x2BE, 0x30F)), (0x1B, (0x316, 0x367)),
                        (0x33, (0x36E, 0x3BF)), (0x34, (0x3C6, 0x417)),
                        (1, (0x433, 0x44F)), (0x19, (0x456, 0x463)),
                    ) for offset in offsets})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_prologue_intro(blob, data_at, pages, nasm, work, version, name):
    if name != "LTART000.DAT":
        return 0

    patched = version == PATCH
    origin = 0x6881 if patched else 0x6891
    start = origin + 0x79C
    audio = 0xE05 if patched else 0xE2F
    display = 0x8448 if patched else 0x8472
    clock = 0xB0B8 if patched else 0x8EA0
    key_state = MAP_LOAD_LAYOUT[version, name][-1] - 0x100
    elapsed = 0xB03C if patched else 0x8E38
    second_scene_limit = 0x1E00 if patched else 0x1C00
    sine_table = key_state - 0x1000
    call_shift = 0x2A if patched else 0
    scene_calls = {
        "INTRO_KEY_ACTION": 0x86BF,
        "DRAW_INTRO_TILE": 0xA46A - call_shift,
        "DRAW_SCALED_TILE": 0x12DE5 - call_shift,
        "PRESENT_FRAME": 0x793C - call_shift,
        "STOP_INTRO_AUDIO": audio + 0x4B,
        "INTRO_FRAME_REMAINDER": 0x16FA3 if patched else 0x16FC8,
        "INTRO_EPILOGUE": -0x319,
    }
    code = assemble(nasm, work, "game/prologue_intro", f"-DGAME_CLOCK={clock}",
                    f"-DKEY_STATE={key_state}", f"-DSTART_INTRO_AUDIO={audio - 0x79C}",
                    f"-DPREPARE_DISPLAY={display - 0x79C}",
                    f"-DPATCHED={int(patched)}", f"-DSCENE_ELAPSED={elapsed}", f"-DSINE_TABLE={sine_table}",
                    f"-DSECOND_SCENE_LIMIT={second_scene_limit}",
                    *(f"-D{symbol}={address - 0x79C}" for symbol, address in scene_calls.items()))
    label = f"{version}/{name} prologue timed intro sequence"
    if len(code) != audio - 0x79C:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {
        0x3B: (2, clock, 2), 0x41: (2, key_state + 1, 4),
        0x4E: (2, key_state + 0x1C, 4), 0x5B: (2, clock, 2),
    }
    if not patched:
        targets.update({offset: (2, key_state + 0x58, 4) for offset in (0x6B, 0x79)})
    scene_shift = 0x15 if patched else 0
    scene_fields = (
        (clock, 2, (0x83, 0x8B, 0xAB, 0xB0, 0x278, 0x2BD, 0x2C6, 0x2D6, 0x2E7, 0x2F0, 0x305, 0x333, 0x341)),
        (elapsed, 2, (0xB8, 0xBE, 0xCA, 0x134, 0x146, 0x15F, 0x181, 0x1A5, 0x1B7, 0x1CB, 0x1D7, 0x23E)),
        (sine_table, 4, (0x1E8, 0x207)),
    )
    targets.update({offset - scene_shift: (2, address, width)
                    for address, width, offsets in scene_fields for offset in offsets})
    remaining_scenes = (
        (key_state + 1, 4, (0x363, 0x37A, 0x38A, 0x478, 0x4BB, 0x4DA),
         (0x5BF, 0x5CC, 0x5DC, 0x655)),
        (key_state + 0x1C, 4, (0x381, 0x397, 0x485, 0x4B4, 0x4E7), (0x5D3, 0x5E5)),
        (clock, 2, (0x4C7, 0x4F4), (0x518, 0x539, 0x53E)),
        (elapsed, 2, (), (0x546, 0x54C, 0x558, 0x567)),
    )
    targets.update({
        offset - shift: (2, address, width)
        for address, width, before_shortcut, after_shortcut in remaining_scenes
        for offsets, shift in ((before_shortcut, scene_shift), (after_shortcut, 2 * scene_shift))
        for offset in offsets
    })
    if not patched:
        targets.update({offset: (2, key_state + 0x58, 4) for offset in (0x504, 0x512)})
    compare_fixups(pages, start, len(code), targets, label)

    enabled = 0x14FA if patched else 0x15EE
    resources = 0x92D0 if patched else 0x70D4
    resource_index = 0x14FC if patched else 0x15F0
    table = 0x14D0 if patched else 0x15C4
    sound_shift = 0x40 if patched else 0
    helpers = assemble(nasm, work, "game/prologue_intro", "-DINTRO_AUDIO",
                       f"-DAUDIO_ENABLED={enabled}", f"-DINTRO_AUDIO_RESOURCES={resources}",
                       f"-DRESOURCE_INDEX={resource_index}", f"-DRESOURCE_TABLE={table}",
                       f"-DQUERY_AUDIO={0x1652F - sound_shift - audio}",
                       f"-DRESET_AUDIO={0x161AB - sound_shift - audio}",
                       f"-DSELECT_AUDIO={0x161DF - sound_shift - audio}",
                       f"-DAPPLY_AUDIO={0x16467 - sound_shift - audio}")
    label = f"{version}/{name} prologue intro audio"
    if len(helpers) != 0x61:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + origin + audio, helpers, label)
    compare_fixups(pages, origin + audio, len(helpers), {
        0x06: (2, enabled, 2), 0x22: (2, resources, 2), 0x2B: (2, resources, 2),
        0x37: (2, resource_index, 2), 0x3E: (2, table, 2), 0x51: (2, enabled, 2),
    }, label)
    return len(code) + len(helpers)


# The timer, keyboard axes, music interrupt, and IRQ setup are contiguous.
# Each entry gives the music section start, its relative interrupt-entry call,
# and the video gate in object 2. The callback record follows the video gate.
INTERRUPT_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0xF88D, 0x15FBB, 0x1916),
    (PATCH, "LAART000.DAT"): (0xF730, 0x15FC4, 0x39C6),
    (RETAIL, "LTART000.DAT"): (0x7B8E, 0x15F92, 0x18B2),
    (PATCH, "LTART000.DAT"): (0x7B54, 0x15F98, 0x3AAE),
}


def verify_timer(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    music_start, music_interrupt_entry, video_gate = INTERRUPT_LAYOUT[edition]
    start = music_start - 0x46D
    interrupt_entry = music_interrupt_entry + 0x46D
    callback = video_gate + 0x2CB
    engine_state = MAP_LOAD_LAYOUT[edition][6]
    fields = (
        ("VIDEO_GATE", video_gate, 2, (0x51,)),
        ("PAN_PHASE", engine_state - 0x580, 4, (0x61, 0x67, 0x7E, 0x18D)),
        ("PAN_STEP", engine_state - 0x59C, 4, (0x70,)),
        ("TIMER_PERIOD", callback + 10, 2, (0xF7, 0x165, 0x23C)),
        ("TICK_COUNT", engine_state + 0x44, 4, (0x10B, 0x111, 0x121, 0x212, 0x218, 0x228)),
        ("TICK_OBSERVER", engine_state + 0x18, 4, (0x117, 0x21E)),
        ("PROFILE_INDEX", engine_state - 0x5C4, 4, (0x128, 0x22F)),
        ("PROFILE_COUNTERS", engine_state - 0xD7174, 4, (0x12F, 0x236)),
        ("TIMER_CALLBACK_OFFSET", callback, 2, (0x135, 0x182, 0x249)),
        ("TIMER_CALLBACK_SEGMENT", callback + 4, 2, (0x13F, 0x17D, 0x254, 0x25E)),
        ("TIMER_INCREMENT", callback + 6, 2, (0x14C, 0x1F3)),
        ("TIMER_ACCUMULATOR", callback + 8, 2, (0x153, 0x15C, 0x176, 0x1FA, 0x203, 0x243)),
    )
    code = assemble(nasm, work, "game/timer", f"-DCODE_BASE={start}",
                    f"-DENTER_INTERRUPT={interrupt_entry}", f"-DRUN_TIMER_CALLBACK={interrupt_entry + 8}",
                    "-DUPDATE_INPUT_TICK=0x272", "-DLEAVE_INTERRUPT=0x10306",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} timer interrupt and display panning"
    if len(code) != 0x272:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    cases = (0x90, 0x96, 0xA4, 0xB0, 0xBE, 0xCA, 0xD3, 0xDF,
             0x19F, 0x1A8, 0x1B2, 0x1BE, 0x1C8, 0x1D4, 0x1DB, 0x1E7)
    targets.update({index * 4: (1, start + offset, 2) for index, offset in enumerate(cases)})
    targets.update({0x8C: (1, start, 2), 0x19B: (1, start + 0x20, 2)})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_keyboard_axes(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, sector_count, _, sprites = MAP_LOAD_LAYOUT[edition][6:]
    start = INTERRUPT_LAYOUT[edition][0] - 0x1FB
    fields = (
        ("STRAFE_MODIFIER_KEY", sector_count + 7, (0x09,)),
        ("KEY_STATE", sprites - 0x100, (0x0F, 0x1F, 0x4B, 0x7F, 0xAD, 0xDB, 0x109)),
        ("LEFT_KEY", sector_count + 4, (0x19, 0x79)),
        ("RIGHT_KEY", sector_count + 5, (0x45, 0xA7)),
        ("FORWARD_KEY", sector_count + 2, (0xD5,)),
        ("BACKWARD_KEY", sector_count + 3, (0x103,)),
        ("TURN_AXIS", map_version + 0x34,
         (0x27, 0x2F, 0x3A, 0x58, 0x61, 0x6C, 0x130, 0x13D, 0x149, 0x151, 0x15E, 0x16A)),
        ("STRAFE_AXIS", map_version + 0x38,
         (0x88, 0x91, 0x9C, 0xB6, 0xBF, 0xCA, 0x170, 0x17C, 0x188, 0x190, 0x19D, 0x1A9)),
        ("FORWARD_AXIS", map_version + 0x3C,
         (0xE4, 0xED, 0xF8, 0x112, 0x11B, 0x126, 0x1AE, 0x1BB, 0x1C6, 0x1D1, 0x1E2, 0x1F2)),
    )
    code = assemble(nasm, work, "game/keyboard_axes", "-DINPUT_TICK_EPILOGUE=0x7176",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} keyboard axes"
    if len(code) != 0x1FB:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


# Offsets of the instrument-load flag and the first music filename in object 2.
MUSIC_DATA_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0x19D8, 0x6BA),
    (PATCH, "LAART000.DAT"): (0x3A88, 0x47A),
    (RETAIL, "LTART000.DAT"): (0x1974, 0x62A),
    (PATCH, "LTART000.DAT"): (0x3B70, 0x536),
}

# Object 1 code locations and external calls relative to the start of each section.
MUSIC_EVENT_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0xF88D, 0x15FBB),
    (PATCH, "LAART000.DAT"): (0xF730, 0x15FC4),
    (RETAIL, "LTART000.DAT"): (0x7B8E, 0x15F92),
    (PATCH, "LTART000.DAT"): (0x7B54, 0x15F98),
}

# Playback start, file runtime displacement, extension helper, and print helper.
MUSIC_PLAYBACK_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0x19A7F, 0x29, 0xB7CE, 0x9F3F),
    (PATCH, "LAART000.DAT"): (0x19922, 0x32, 0xB7BB, 0x9F2C),
    (RETAIL, "LTART000.DAT"): (0x11D80, 0, 0xB80D, 0x9F3E),
    (PATCH, "LTART000.DAT"): (0x11D46, 6, 0xB7F7, 0x9F28),
}


def verify_music_event(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    start, enter_interrupt, _ = INTERRUPT_LAYOUT[edition]
    instrument_flag, _ = MUSIC_DATA_LAYOUT[edition]
    map_version = MAP_LOAD_LAYOUT[edition][6]
    data_shift = map_version - 0xEBB68
    first_case = start + 0x46C
    fields = (
        ("MUSIC_TICK", map_version - 0x620, 4, (0x28, 0x31, 0x4B, 0x78F)),
        ("NEXT_EVENT_TICK", map_version - 0x628, 4, (0x37, 0x51, 0x226, 0x3FE, 0x7D4)),
        ("OUTPUT_COUNT", map_version + 0x10A6, 4,
         (0x46, 0xF5, 0x104, 0x10C, 0x142, 0x16D, 0x27E, 0x28D, 0x295, 0x2B0, 0x2E7, 0x2EF, 0x314,
          0x330, 0x349, 0x35B, 0x36B, 0x388, 0x390, 0x3A3, 0x3B8, 0x3D8, 0x3E0, 0x40F, 0x4CF, 0x4DE,
          0x4E6, 0x508, 0x51B, 0x52F, 0x557, 0x55F, 0x572, 0x585, 0x599, 0x5C9, 0x61E, 0x634, 0x63C,
          0x658, 0x670, 0x6BF, 0x6CF, 0x6DC, 0x6E4, 0x6FD, 0x704, 0x713, 0x71B, 0x72F, 0x748, 0x832)),
        ("EVENT_INDEX", map_version + 0x10AA, 4, (0x5E, 0x74F, 0x757, 0x769, 0x770, 0x783)),
        ("EVENT_TABLE", 0x9E4C + data_shift, 2, (0x65, 0x777)),
        ("CURRENT_EVENT", map_version - 0x648, 4,
         (0x6A, 0x7C, 0xA1, 0xB9, 0x123, 0x18C, 0x1BC, 0x377, 0x3EF, 0x42C, 0x77C, 0x794, 0x7C0)),
        ("EVENT_CHANNEL", map_version + 0x1098, 4, (0x76, 0x179, 0x1EF, 0x244, 0x2BE, 0x5D0, 0x5ED)),
        ("VOICE_INDEX", map_version + 0x10A0, 4,
         (0x8C, 0x93, 0xC9, 0xD9, 0xE1, 0x112, 0x152, 0x20D, 0x258, 0x271, 0x29B, 0x30A, 0x361, 0x7E2,
          0x824, 0x82B)),
        ("VOICE_NOTE", map_version + 0x78, 4, (0x9B, 0x15A, 0x3F8)),
        ("VOICE_CHANNEL", map_version + 0x66, 4, (0xAE, 0x23B)),
        ("VOICE_COUNT", map_version + 0x10AC, 4, (0xD0, 0xE8, 0x207, 0x21D)),
        ("OUTPUT_VALUES", 0x11EA4 + data_shift, 4,
         (0xFD, 0x11E, 0x14B, 0x286, 0x2A7, 0x2B7, 0x303, 0x326, 0x33F, 0x354, 0x371, 0x399, 0x3AE,
          0x3C1, 0x3E9, 0x4D7, 0x4F8, 0x511, 0x526, 0x53F, 0x568, 0x57B, 0x58E, 0x5B2, 0x626, 0x64E,
          0x667, 0x6AE, 0x6D5, 0x6F3, 0x70C, 0x724, 0x73E, 0x7FB)),
        ("NOTE_FREQUENCIES", instrument_flag + 11, 2, (0x12E, 0x381, 0x3C9, 0x437)),
        ("VOICE_STATE", 0x11E5C + data_shift, 4, (0x163, 0x22D, 0x405)),
        ("CHANNEL_LEVELS", 0x9C1C + data_shift, 2, (0x17F,)),
        ("EVENT_LEVEL", map_version + 0x109A, 4,
         (0x187, 0x19F, 0x1A9, 0x1B7, 0x1CE, 0x1D9, 0x1E6, 0x2DE, 0x60C, 0x698)),
        ("OLDEST_VOICE_AGE", map_version - 0x644, 4, (0x201, 0x233, 0x24C)),
        ("CANDIDATE_VOICE", map_version + 0x10A2, 4, (0x216, 0x252, 0x25F, 0x265)),
        ("CHANNEL_INSTRUMENTS", 0x126A4 + data_shift, 4, (0x2C4, 0x5F3, 0x67E)),
        ("INSTRUMENT_LEVEL", 0x126B5 + data_shift, 4, (0x2D2, 0x601)),
        ("OUTPUT_LEVEL", map_version + 0x1096, 4, (0x2F8, 0x339, 0x617, 0x661, 0x6A3, 0x6ED)),
        ("OPERATOR_OFFSETS", instrument_flag + 2, 2, (0x31A, 0x642, 0x6C5)),
        ("DRUM_FREQUENCY", map_version + 0x109E, 4, (0x43D, 0x45A, 0x4C8, 0x4FE, 0x546)),
        ("RHYTHM_CONTROL", map_version + 0x10B0, 4, (0x41A, 0x5A7, 0x5BF, 0x738)),
        ("DRUM_MASK", map_version + 0x10A4, 4, (0x46F, 0x483, 0x497, 0x4AB, 0x4B6, 0x5A1, 0x5B8)),
        ("DRUM_VOICE", map_version + 0x109C, 4,
         (0x478, 0x48C, 0x4A0, 0x4BF, 0x4EC, 0x535, 0x62D, 0x6B5)),
        ("INSTRUMENT_MODULATOR_LEVEL", 0x126BA + data_shift, 4, (0x68C,)),
        ("EVENT_QUANTUM", map_version + 0x1094, 4, (0x7B4,)),
        ("CHANNEL_TIMING_DIVISORS", 0x11E4C + data_shift, 4, (0x7A2,)),
        ("EVENT_COUNT", map_version + 0x10A8, 4, (0x75E,)),
        ("OUTPUT_REGISTER", 0x11EA5 + data_shift, 4, (0x7F5,)),
        ("OUTPUT_DATA", 0x11EA6 + data_shift, 4, (0x7ED,)),
    )
    code = assemble(nasm, work, "game/music_event", f"-DCODE_BASE={start}",
                    f"-DENTER_INTERRUPT={enter_interrupt}",
                    "-DACKNOWLEDGE_TIMER=-0x204",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} music event interrupt"
    if len(code) != 0x83D:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    targets[0x468] = (1, start + 3, 2)
    targets.update({3 + index * 4: (1, first_case + delta, 2)
                    for index, delta in enumerate((0, 0x14, 0x28, 0x3C, 0x47))})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



def verify_music_playback(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    start, file_runtime_shift, append_extension, print_error = MUSIC_PLAYBACK_LAYOUT[edition]
    instrument_flag, instrument_filename = MUSIC_DATA_LAYOUT[edition]
    data_shift = MAP_LOAD_LAYOUT[edition][6] - 0xEBB68
    channel_instruments = 0x126A4 + data_shift
    channel_levels = 0x9C1C + data_shift
    fields = (
        ("MUSIC_ENABLED", 0xECBF8 + data_shift, 4, (0xF, 0x51C, 0x6B0)),
        ("INSTRUMENTS_PENDING", instrument_flag, 2, (0x1D, 0x109)),
        ("INSTRUMENT_FILE", instrument_filename, 2, (0x33,)),
        ("INSTRUMENT_FILE_ERROR", instrument_filename + 0xA, 2, (0x47,)),
        ("INSTRUMENT_TABLE", 0x126B4 + data_shift, 4, (0x6C, 0x246, 0x2F8, 0x31B, 0x3E8, 0x40B, 0x5DF)),
        ("VOICE_COUNT", 0xECC14 + data_shift, 4, (0x89, 0x1FE, 0x4D6, 0x53D, 0x579, 0x590, 0x66C, 0x716)),
        ("UPPERCASE_EXTENSION", instrument_filename + 0x23, 2, (0x110, 0x130)),
        ("LOWERCASE_EXTENSION", instrument_filename + 0x28, 2, (0x120,)),
        ("SONG_OPEN_ERROR", instrument_filename + 0x2D, 2, (0x155,)),
        ("CHANNEL_INSTRUMENTS", channel_instruments, 4, (0x169, 0x5D5)),
        ("CHANNEL_TIMING_DIVISORS", 0x11E4C + data_shift, 4, (0x17A,)),
        ("CHANNEL_VOICE_COUNTS", 0x9C2C + data_shift, 2, (0x18B, 0x56F, 0x589)),
        ("CHANNEL_PARAMETERS", 0x9E3C + data_shift, 2, (0x19C,)),
        ("CHANNEL_LEVELS", channel_levels, 2, (0x1AD, 0x5F0)),
        ("EVENT_COUNT", 0xECC10 + data_shift, 4, (0x1BE, 0x1CF)),
        ("EVENT_TABLE", 0x9E4C + data_shift, 2, (0x1D9, 0x67B)),
        ("RHYTHM_MODE", 0x9C37 + data_shift, 2, (0x1EB, 0x22C)),
        ("RHYTHM_CONTROL", 0xECC18 + data_shift, 4, (0x1F7, 0x4CD)),
        ("PLAYING", 0xEB52C + data_shift, 4, (0x529, 0x698, 0x6B9, 0x722)),
        ("VOICE_CHANNEL", 0xEBBCE + data_shift, 4, (0x547, 0x5A2, 0x5CD)),
        ("VOICE_STATE", 0x11E5C + data_shift, 4, (0x550,)),
        ("VOICE_NOTE", 0xEBBE0 + data_shift, 4, (0x65E,)),
        ("MUSIC_TICK", 0xEB548 + data_shift, 4, (0x684,)),
        ("NEXT_EVENT_TICK", 0xEB540 + data_shift, 4, (0x689,)),
        ("EVENT_INDEX", 0xECC12 + data_shift, 4, (0x692,)),
        ("OPERATOR_OFFSETS", instrument_flag + 2, 2, (0x7BB,)),
    )
    code = assemble(nasm, work, "game/music_playback",
                    f"-DOPEN_FILE={0xBDF2 + file_runtime_shift}",
                    f"-DREAD_FILE={0xC05B + file_runtime_shift}",
                    f"-DCLOSE_FILE={0xC12B + file_runtime_shift}",
                    f"-DFIND_SUBSTRING={0xC3D7 + file_runtime_shift}",
                    f"-DAPPEND_EXTENSION={append_extension}",
                    f"-DPRINT_ERROR={print_error}",
                    "-DREPORT_INSTRUMENT_ERROR=-0x3DB8", "-DEXIT_AFTER_OPEN_FAILURE=-0x3DB0",
                    "-DLOAD_SONG_EPILOGUE=0x67C5", "-DSTART_SONG_EPILOGUE=-0x38D3",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} music loading and playback"
    if len(code) != 0x968:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    for channel, instrument, level in (
        (11, 0x23C, 0x262), (12, 0x2EE, 0x337), (13, 0x401, 0x442),
        (14, 0x3DE, 0x427), (15, 0x311, 0x351),
    ):
        targets[instrument] = (2, channel_instruments + channel, 4)
        targets[level] = (2, channel_levels + channel, 2)
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_interrupts(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    music_start, music_interrupt_entry, video_gate = INTERRUPT_LAYOUT[edition]
    start = music_start + 0x83D
    enter_interrupt = music_interrupt_entry - 0x83D
    timer_handler = start - 0xC6A
    callback = video_gate + 0x2CB
    map_version, _, _, _, sprites = MAP_LOAD_LAYOUT[edition][6:]
    fields = (
        ("TIMER_CALLBACK_SEGMENT", callback + 4, 2, (0x10,)),
        ("TIMER_CALLBACK_OFFSET", callback, 2, (0x16,)),
        ("VIDEO_GATE", video_gate, 2, (0x40, 0x96)),
        ("TIMER_INCREMENT", callback + 6, 2, (0x6B, 0xC8)),
        ("TIMER_PERIOD", callback + 10, 2, (0x72, 0xD1)),
        ("TIMER_ACCUMULATOR", callback + 8, 2, (0x7D, 0xDA)),
        ("CURRENT_SCAN_CODE", map_version + 0x110A, 4, (0xF6, 0x102, 0x111, 0x12E, 0x137, 0x13F, 0x15E)),
        ("PREVIOUS_SCAN_CODE", map_version + 0x1109, 4, (0xFB, 0x128)),
        ("EXTENDED_KEY_OFFSET", map_version + 0x110B, 4, (0x11D, 0x14F, 0x16B, 0x180, 0x191)),
        ("KEY_STATE", sprites - 0x100, 4, (0x156, 0x172, 0x189)),
    )
    code = assemble(nasm, work, "game/interrupts", f"-DTIMER_HANDLER={timer_handler}",
                    f"-DENTER_INTERRUPT={enter_interrupt}",
                    f"-DGET_INTERRUPT_VECTOR={enter_interrupt + 0x21}",
                    f"-DSET_INTERRUPT_VECTOR={enter_interrupt + 0x23}",
                    f"-DEND_VECTOR_UPDATE={enter_interrupt + 0x50}",
                    "-DACKNOWLEDGE_INTERRUPT=-0xA41",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} timer installation and keyboard interrupt"
    if len(code) != 0x19A:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    targets[0x2F] = (1, timer_handler, 2)
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



def verify_sprite_movement(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    sectors, sprites = layout[-2:]
    # Position and movement precede the tile animation offset helper.
    start = layout[0] + layout[3] - 0x90 - 0x174
    fields = (
        ("SPRITES_X", sprites, (0x1A, 0xE1)),
        ("SPRITES_Y", sprites + 4, (0x20,)),
        ("SPRITES_Z", sprites + 8, (0x26, 0x8A, 0x12D, 0x151)),
        ("SPRITES_SECTOR", sprites + 28, (0x2D, 0x4F, 0x80, 0x100)),
        ("SPRITES_TILE", sprites + 16, (0x95,)),
        ("SPRITES_Y_REPEAT", sprites + 15, (0xA9,)),
        ("TILE_HEIGHTS", sprites - 0xE300, (0x9D,)),
        ("SECTOR_CEILING_Z", sectors + 8, (0x141,)),
        ("SECTOR_FLOOR_Z", sectors + 20, (0x149,)),
    )
    code = assemble(nasm, work, "game/sprite_movement",
                    "-DUPDATE_SECTOR=0x2911", "-DCHANGE_SPRITE_SECTOR=0x603", "-DCLIP_MOVE=0x193C",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} sprite position and movement"
    if len(code) != 0x174:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_sprite_lists(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3]
    map_version, sprites = layout[6], layout[-1]
    code = assemble(nasm, work, "game/sprite_lists",
                    f"-DMAP_VERSION={map_version}", f"-DSPRITES={sprites}")
    label = f"{version}/{name} sprite lists"
    if len(code) != 0x49F:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)

    targets = {}
    for index, (head_delta, list_delta, field) in enumerate((
        (0, 0, 28), (0x802, 0x9800, 30),
    )):
        head = map_version + 0x8A + head_delta
        free = head + 0x800
        next_sprite = sprites - 0x14300 + list_delta
        previous = next_sprite + 0x2000
        reset = {
            0x10: head, 0x21: free, 0x35: previous, 0x40: next_sprite,
            0x4D: sprites + field, 0x61: previous, 0x68: previous - 2,
        }
        insert = {
            0xFC: free, 0x112: free, 0x11D: next_sprite, 0x123: free,
            0x131: previous, 0x13E: previous, 0x14C: head, 0x154: next_sprite,
            0x164: previous, 0x16F: head, 0x181: sprites + field,
        }
        remove = {
            0x255: sprites + field, 0x272: head, 0x27C: next_sprite,
            0x283: head, 0x28F: previous, 0x29E: next_sprite,
            0x2A6: next_sprite, 0x2B2: next_sprite, 0x2C1: previous,
            0x2C9: previous, 0x2D0: free, 0x2E0: previous,
            0x2ED: previous, 0x2F6: free, 0x2FE: next_sprite,
            0x305: free, 0x312: sprites + field,
        }
        targets.update({offset + index * 0xE0: (2, value, 4)
                        for offset, value in remove.items()})
        targets[0x427 + index * 0x50] = (2, sprites + field, 4)
        targets.update({offset + index * 0x67: (2, value, 4)
                        for offset, value in reset.items()})
        targets.update({offset + index * 0x9F: (2, value, 4)
                        for offset, value in insert.items()})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


ANIMATION_ADVANCE_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x1060F,
    (RETAIL, "LTART000.DAT"): 0x8910,
    (PATCH, "LAART000.DAT"): 0x104B2,
    (PATCH, "LTART000.DAT"): 0x88D6,
}



DRAW_TABLE_PATCH_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x2B94F,
    (PATCH, "LAART000.DAT"): 0x2B97C,
    (RETAIL, "LTART000.DAT"): 0x2B92E,
    (PATCH, "LTART000.DAT"): 0x2B948,
}


def verify_draw_rooms(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, _, _, sprites = MAP_LOAD_LAYOUT[edition][6:]
    start = ANIMATION_ADVANCE_OFFSETS[edition] - 0x3AB
    video_gate = INTERRUPT_LAYOUT[edition][2]
    fields = (
        ("PROFILE_INDEX", map_version - 0x5C4, 4, (0x8, 0x279, 0x314, 0x3A2)),
        ("VIEW_X", map_version - 0x52C, 4, (0x11, 0x126, 0x176, 0x20B)),
        ("VIEW_Y", map_version - 0x55C, 4, (0x17, 0x141, 0x191, 0x206)),
        ("VIEW_Z", map_version - 0x558, 4, (0x1D,)),
        ("VIEW_HORIZON", map_version - 0x530, 4, (0x23, 0x9A)),
        ("VIEW_ANGLE", map_version + 0x10DA, 4, (0x2D,)),
        ("VIEW_SECTOR_PTR", map_version - 0x534, 4, (0x36, 0x200, 0x24E)),
        ("TICK_COUNT", map_version + 0x44, 4, (0x3B,)),
        ("ANIMATION_TICK", map_version - 0x610, 4, (0x40,)),
        ("SINE_TABLE", sprites - 0x1100, 4, (0x55, 0x68)),
        ("VIEW_COS", map_version - 0x560, 4, (0x5A, 0x131, 0x181)),
        ("VIEW_SIN", map_version - 0x564, 4, (0x6D, 0x116, 0x166)),
        ("UNSCALED_HORIZON", map_version - 0x544, 4, (0x73,)),
        ("VIEW_WIDTH", map_version - 0x528, 4, (0x79, 0x1CA, 0x1DC, 0x1EE, 0x216)),
        ("HORIZON_SCALE", map_version - 0x510, 4, (0x85,)),
        ("VIDEO_GATE", video_gate, 2, (0xA0,)),
        ("LEFT_SHIFT_KEY", sprites - 0xD6, 4, (0xAF,)),
        ("RIGHT_SHIFT_KEY", sprites - 0xCA, 4, (0xB6,)),
        ("LEFT_BRACKET_KEY", sprites - 0xE6, 4, (0xC2, 0xE2)),
        ("PAN_STEP", map_version - 0x59C, 4, (0xCB, 0xDA)),
        ("RIGHT_BRACKET_KEY", sprites - 0xE5, 4, (0xD1, 0xF5)),
        ("PAN_DISTANCE", map_version - 0x598, 4, (0xEB, 0xFE, 0x111, 0x12C, 0x161, 0x17C)),
        ("PAN_REVERSED", map_version - 0x588, 4, (0x108,)),
        ("VIDEO_MODE", map_version - 0x594, 4, (0x147, 0x197)),
        ("BASE_SHADE", map_version - 0x538, 4, (0x150, 0x1A0)),
        ("FORWARD_DRAW_TABLE", map_version - 0xD42EC, 4, (0x159,)),
        ("BACKWARD_DRAW_TABLE", map_version - 0xD42E8, 4, (0x1A9,)),
        ("SECTOR_COUNT", map_version + 0x10F6, 4, (0x1B5,)),
        ("VISITED_SECTORS", map_version - 0xC3CDC, 4, (0x1C0,)),
        ("INITIAL_UPPER_Y", sprites - 0x1600, 4, (0x1CF,)),
        ("CLIP_UPPER_Y", map_version - 0xC33DC, 4, (0x1D4,)),
        ("INITIAL_LOWER_Y", sprites - 0x1B00, 4, (0x1E1,)),
        ("CLIP_LOWER_Y", map_version - 0xC38DC, 4, (0x1E6,)),
        ("COLUMN_DEPTH", map_version - 0xB9ADC, 4, (0x1F3,)),
        ("OPEN_COLUMNS", map_version + 0x10C2, 4, (0x21C, 0x26C)),
        ("SCAN_COUNT", map_version + 0x10B6, 4, (0x225,)),
        ("WALL_GROUP_COUNT", map_version + 0x10C4, 4, (0x22C, 0x25C, 0x2CC, 0x30A, 0x36A, 0x372)),
        ("MASKED_SCAN_COUNT", map_version + 0x10E0, 4, (0x233,)),
        ("OCCLUSION_COUNT", map_version + 0x10E2, 4, (0x23A,)),
        ("SAVED_CLIP_COUNT", map_version + 0x10E4, 4, (0x241,)),
        ("VISIBLE_SPRITE_COUNT", map_version + 0x24, 4, (0x249,)),
        ("GROUP_COMPARED", map_version - 0x6EEDC, 4, (0x28B, 0x295, 0x2B8, 0x2C2, 0x2DA, 0x2F2, 0x2FD)),
        ("RECORD_VISIBLE_WALLS", map_version + 0x1113, 4, (0x32F,)),
        ("GROUP_FIRST_SCAN", map_version - 0x9F3DC, 4, (0x33A, 0x37D, 0x385)),
        ("SCAN_WALL", map_version - 0x853DC, 4, (0x342,)),
        ("VISIBLE_WALLS", map_version - 0x68BF4, 4, (0x356,)),
        ("NEXT_SCAN", map_version - 0x9D3DC, 4, (0x35E,)),
        ("GROUP_LAST_SCAN", map_version - 0xA9BDC, 4, (0x38D, 0x395)),
    )
    code = assemble(nasm, work, "game/draw_rooms",
                    f"-DPATCH_DRAW_TABLE={DRAW_TABLE_PATCH_OFFSETS[edition]}",
                    "-DUPDATE_SECTOR=0xCA94", "-DSCAN_VISIBLE_SECTORS=0x461",
                    "-DCOMPARE_WALL_GROUPS=0x935", "-DDRAW_WALL_GROUP=0xA2A",
                    "-DDRAW_PORTAL_WALLS=0x187A",
                    *(f"-D{symbol}={address}" for symbol, address, _, _ in fields))
    label = f"{version}/{name} room rendering and wall group ordering"
    if len(code) != 0x3AB:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, width)
               for _, address, width, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



def verify_wall_visibility(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, _, sectors, sprites = MAP_LOAD_LAYOUT[edition][6:]
    walls = sectors + 0x8000
    start = ANIMATION_ADVANCE_OFFSETS[edition] + 0xB6
    fields = (
        ("SECTOR_STACK", map_version - 0xD3EDC, (0x19, 0x18E)),
        ("SECTOR_STACK_COUNT", map_version + 0x10D8, (0x20, 0x16D, 0x17B, 0x183)),
        ("VISITED_SECTORS", map_version - 0xC3CDC, (0x31,)),
        ("SECTOR_WALL_START", sectors, (0x3C,)),
        ("SECTOR_WALL_COUNT", sectors + 2, (0x43,)),
        ("SCAN_COUNT", map_version + 0x10B6, (0x4C, 0x6C, 0x73, 0x90, 0xA5, 0x126)),
        ("PREVIOUS_SCAN_LINK", map_version - 0x9D3DE, (0x7B, 0x9E)),
        ("WALL_POINT2", walls + 8, (0x88, 0xD5, 0x290, 0x2C9, 0x48C)),
        ("WALL_GROUP_COUNT", map_version + 0x10C4, (0xB2, 0xF9, 0x11E, 0x164)),
        ("SCAN_WALL", map_version - 0x853DC, (0xC3, 0xDD, 0x27A, 0x2B3)),
        ("NEXT_SCAN", map_version - 0x9D3DC, (0xCE, 0x104, 0x114, 0x143, 0x14F, 0x551, 0x59A)),
        ("SCAN_RIGHT", map_version - 0xAFBDC, (0xE6, 0x4FB, 0x51D, 0x547, 0x590)),
        ("SCAN_LEFT", map_version - 0xB3BDC, (0xED, 0x4EC, 0x50F)),
        ("GROUP_FIRST_SCAN", map_version - 0x9F3DC, (0x10C, 0x137, 0x4E5, 0x508, 0x53D, 0x55E, 0x586, 0x5A8)),
        ("GROUP_LAST_SCAN", map_version - 0xA9BDC, (0x15C, 0x4F4, 0x516)),
        ("SECTOR_SPRITE_HEADS", map_version + 0x8A, (0x19C,)),
        ("SPRITE_X", sprites, (0x1B8, 0x4AC)),
        ("VIEW_X", map_version - 0x52C, (0x1BE, 0x367, 0x41C)),
        ("SPRITE_Y", sprites + 4, (0x1C8, 0x4B3)),
        ("VIEW_Y", map_version - 0x55C, (0x1CE, 0x37E, 0x433)),
        ("VIEW_COS", map_version - 0x560, (0x1D4, 0x1F4)),
        ("VIEW_SIN", map_version - 0x564, (0x1DD, 0x1FB)),
        ("VIEW_WIDTH", map_version - 0x528, (0x206,)),
        ("VISIBLE_SPRITE_COUNT", map_version + 0x24, (0x220, 0x257)),
        ("SPRITE_SCREEN_X", map_version - 0xC2EDC, (0x227,)),
        ("SPRITE_DEPTH", map_version - 0xBEEDC, (0x22E,)),
        ("SPRITE_TILE", sprites + 16, (0x235,)),
        ("VISIBLE_SPRITE_TILE", map_version - 0x541D4, (0x23D,)),
        ("BASE_SHADE", map_version - 0x538, (0x243,)),
        ("VISIBLE_SPRITE_SHADE", map_version - 0x551D4, (0x249,)),
        ("VISIBLE_SPRITE_INDEX", map_version - 0x571D4, (0x251,)),
        ("NEXT_SECTOR_SPRITE", map_version - 0x649D4, (0x262,)),
        ("WALL_X", walls, (0x283, 0x299, 0x2BC, 0x2D2, 0x47F, 0x495)),
        ("WALL_Y", walls + 4, (0x289, 0x2A3, 0x2C2, 0x2DC, 0x485, 0x49B)),
    )
    code = assemble(nasm, work, "game/wall_visibility",
                    "-DSCAN_SECTORS_RETURN=0x7499", "-DPROJECT_WALL=0x20D3",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} visible sector scanning and wall ordering tests"
    if len(code) != 0x5C9:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



def verify_draw_wall_group(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, _, sectors, sprites = MAP_LOAD_LAYOUT[edition][6:]
    walls = sectors + 0x8000
    start = ANIMATION_ADVANCE_OFFSETS[edition] + 0x67F
    fields = (
        ("GROUP_FIRST_SCAN", map_version - 0x9F3DC, (0xF, 0x88, 0x625, 0x752, 0xA4F, 0xB7B)),
        ("SCAN_SECTOR", map_version - 0x933DC, (0x1C,)),
        ("SECTOR_CEILING_Z", sectors + 8, (0x2A, 0x17E, 0x4C2)),
        ("SECTOR_FLOOR_Z", sectors + 20, (0x34, 0x18A, 0x520)),
        ("SECTOR_CEILING_FLAGS", sectors + 4, (0x3E, 0x787)),
        ("SECTOR_FLOOR_FLAGS", sectors + 16, (0x48, 0xBB0)),
        ("SCAN_WALL", map_version - 0x853DC, (0x63, 0x763, 0xB8C)),
        ("WALL_NEXT_SECTOR", walls + 20, (0x74, 0x772, 0xB9B)),
        ("SCAN_LEFT_DEPTH", map_version - 0xA7BDC, (0x9F,)),
        ("SCAN_RIGHT_DEPTH", map_version - 0xA3BDC, (0xC1,)),
        ("SCAN_RIGHT", map_version - 0xAFBDC,
         (0xCE, 0x169, 0x2A5, 0x2DB, 0x315, 0x37F, 0x3C3, 0x421, 0x61D, 0x866, 0x8D6, 0x996, 0xA07,
          0xA47, 0xC8F, 0xCFF, 0xDC2, 0xE33)),
        ("SCAN_LEFT", map_version - 0xB3BDC,
         (0xD5, 0x141, 0x1FA, 0x24F, 0x26A, 0x2B0, 0x2E3, 0x35E, 0x3C9, 0x415, 0x62C, 0x7AB, 0x7DB,
          0x87D, 0x8E9, 0x9B3, 0xA56, 0xBD4, 0xC04, 0xCA6, 0xD12, 0xDDF)),
        ("VIEW_WIDTH", map_version - 0x528,
         (0xF3, 0x1D2, 0x1F1, 0x227, 0x246, 0x7E8, 0x82D, 0x83F, 0x94A, 0xC11, 0xC56, 0xC68, 0xD70)),
        ("HORIZON_SCALE", map_version - 0x510, (0xFF, 0x115, 0x820, 0x8A7, 0x956, 0xC49, 0xCC9, 0xD7C)),
        ("COLUMN_DEPTH", map_version - 0xB9ADC, (0x151, 0x3D5, 0x4D4, 0x53A)),
        ("WALL_FLAGS", walls + 10, (0x19E, 0x340, 0x570, 0x5A7, 0x790, 0xBB9)),
        ("WALL_X_REPEAT", walls + 12, (0x1B7, 0x305, 0x34E)),
        ("SCAN_LEFT_VIEW_DEPTH", map_version - 0x913DC, (0x1C3, 0x1EC, 0x21B)),
        ("SCAN_LEFT_VIEW_X", map_version - 0x9B3DC, (0x1D9, 0x22E)),
        ("SCAN_RIGHT_VIEW_DEPTH", map_version - 0x8D3DC, (0x214,)),
        ("SCAN_RIGHT_VIEW_X", map_version - 0x973DC, (0x235,)),
        ("WALL_TEXTURE_U", map_version - 0x504,
         (0x28C, 0x2CA, 0x2EC, 0x2F7, 0x329, 0x332, 0x36E, 0x377)),
        ("WALL_TEXTURE_U_PREVIOUS", map_version - 0x508, (0x2BA,)),
        ("WALL_TEXTURE_U_NEXT", map_version - 0x500, (0x2C1,)),
        ("VIEW_Z", map_version - 0x558, (0x38B, 0x3AA, 0x4CE, 0x52E)),
        ("SCAN_CEILING_Y", map_version - 0xB9FDC, (0x395, 0x436, 0x813, 0x89B, 0x905)),
        ("SCAN_FLOOR_Y", map_version - 0xBA4DC, (0x3AF, 0x46A, 0xC2E, 0xCAF, 0xD22)),
        ("PICK_STATE", map_version + 0x10B8, (0x403, 0x45F, 0x510, 0x596, 0x5D1)),
        ("PICK_X", map_version - 0x5BC, (0x40F, 0x533)),
        ("PICK_Y", map_version - 0x5B8, (0x430, 0x4EA, 0x550)),
        ("PICKED_SECTOR", map_version + 0x10C0, (0x442, 0x476, 0x4A2, 0x4F6, 0x55C, 0x5B7)),
        ("PICKED_WALL", map_version + 0x10C6, (0x44C, 0x480, 0x4AC, 0x500, 0x566, 0x584, 0x5C1)),
        ("PICKED_SURFACE", map_version + 0x10BE, (0x458, 0x487, 0x4B4, 0x509, 0x58D, 0x5C8)),
        ("VIEW_HORIZON", map_version - 0x530, (0x4E4, 0x54A)),
        ("WALL_NEXT_WALL", walls + 22, (0x57E,)),
        ("NEXT_SCAN", map_version - 0x9D3DC, (0x5E0, 0x9D7, 0xE03)),
        ("GROUP_LAST_SCAN", map_version - 0xA9BDC, (0x616, 0xA00, 0xA40, 0xE2C)),
        ("TEXTURE_V_STEP", map_version + 0x1112, (0x648, 0xA72)),
        ("TEXTURE_MODE", map_version + 0x1111, (0x651, 0xA7B)),
        ("SECTOR_CEILING_TILE", sectors + 12, (0x660,)),
        ("TEXTURE_TILE", map_version + 0x10DE,
         (0x666, 0x676, 0x6AF, 0x6C5, 0x6CC, 0x716, 0xA90, 0xAA1, 0xADA, 0xAF0, 0xAF7, 0xB41)),
        ("SECTOR_CEILING_PALETTE", sectors + 7, (0x684,)),
        ("TEXTURE_PALETTE", map_version + 0x1110, (0x68A, 0xAB5)),
        ("SECTOR_CEILING_SHADE", sectors + 5, (0x692,)),
        ("TEXTURE_SHADE", map_version - 0x53C, (0x698, 0xAC3)),
        ("SECTOR_CEILING_X_PAN", sectors + 6, (0x69E,)),
        ("TEXTURE_X_PAN", map_version - 0x540, (0x6A8, 0x736, 0xAD3, 0xB60)),
        ("TILE_ANIMATION", map_version - 0x689D4, (0x6B6, 0xAE1)),
        ("TILE_SIZE_BITS", map_version - 0x7C15C, (0x6D4, 0xAFF)),
        ("TEXTURE_V_SHIFT", map_version + 0x10DC,
         (0x6DE, 0x6FB, 0x707, 0x70F, 0x72F, 0xB09, 0xB26, 0xB32, 0xB3A, 0xB58)),
        ("TILE_HEIGHTS", sprites - 0xE300, (0x6E6, 0x71E, 0xB11, 0xB49)),
        ("SKY_Y_OFFSET", map_version + 0x28, (0x726, 0xB51)),
        ("SKY_TEXTURE_ORIGIN", map_version - 0x56C, (0x741, 0xB6A)),
        ("SKY_PROJECTION", map_version + 0x1114, (0x7B0, 0xBD9)),
        ("SKY_ANGLE_SCALE", map_version - 0x514, (0x7F4, 0xC1D)),
        ("CLIP_UPPER_Y", map_version - 0xC33DC, (0x805, 0x88D, 0x8F9)),
        ("SKY_COLUMN_STEP", map_version - 0xB90DC,
         (0x80C, 0x894, 0x8FF, 0x9BB, 0xA0E, 0xC35, 0xCB6, 0xD28, 0xDE7, 0xE3A)),
        ("SKY_COLUMN_U", map_version - 0xB95DC,
         (0x81A, 0x8A2, 0x90B, 0x9C0, 0xA13, 0xC43, 0xCC4, 0xD34, 0xDEC, 0xE3F)),
        ("SKY_BOTTOM_Y", map_version - 0xBA9DC,
         (0x827, 0x8AE, 0x944, 0x966, 0x9AC, 0x9F3, 0xC50, 0xCD0, 0xD6A, 0xD82, 0xD92, 0xDD8, 0xE1F)),
        ("VIEW_ANGLE", map_version + 0x10DA, (0x846, 0x884, 0x975, 0xC6F, 0xCDF, 0xDA1)),
        ("SKY_TOP_Y", map_version - 0xBAEDC,
         (0x859, 0x8C9, 0x989, 0x9A7, 0x9EE, 0xC82, 0xCF2, 0xDB5, 0xDD3, 0xE1A)),
        ("SKY_ANGLE_TABLE", map_version - 0x7315C, (0x8B6, 0x913, 0x96E, 0xCD8, 0xD3C, 0xD9A)),
        ("SINE_TABLE", sprites - 0x1100, (0x928, 0xD4E)),
        ("SECTOR_FLOOR_TILE", sectors + 24, (0xA8A,)),
        ("SECTOR_FLOOR_PALETTE", sectors + 19, (0xAAF,)),
        ("SECTOR_FLOOR_SHADE", sectors + 17, (0xABD,)),
        ("SECTOR_FLOOR_X_PAN", sectors + 18, (0xAC9,)),
        ("CLIP_LOWER_Y", map_version - 0xC38DC, (0xC3C, 0xCBD, 0xD2E)),
    )
    code = assemble(nasm, work, "game/draw_wall_group",
                    "-DPROJECT_SLOPED_FLOOR_COLUMN=0x8609", "-DPROJECT_WALL_Z=0xFF85",
                    "-DDRAW_FLAT_CEILING=0x1F0E", "-DTILE_ANIMATION_OFFSET=0x98CD",
                    "-DDRAW_TEXTURED_COLUMNS=0x2772", "-DDRAW_FLAT_FLOOR=0x233B",
                    "-DDRAW_GROUP_RETURN=0x5B7A",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} wall group preparation and plane rendering"
    if len(code) != 0xE50:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



def verify_draw_portal_walls(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, _, sectors, sprites = MAP_LOAD_LAYOUT[edition][6:]
    walls = sectors + 0x8000
    start = ANIMATION_ADVANCE_OFFSETS[edition] + 0x14CF
    fields = (
        ("GROUP_FIRST_SCAN", map_version - 0x9F3DC, (0x10,)),
        ("SCAN_SECTOR", map_version - 0x933DC, (0x1B,)),
        ("SECTOR_CEILING_FLAGS", sectors + 4, (0x29, 0x247)),
        ("SECTOR_FLOOR_FLAGS", sectors + 16, (0x33, 0x5F5)),
        ("SCAN_WALL", map_version - 0x853DC, (0x42, 0x806)),
        ("WALL_NEXT_SECTOR", walls + 20, (0x51,)),
        ("WALL_Y_REPEAT", walls + 13, (0x66, 0x39F, 0x775, 0x815, 0xA7A)),
        ("TEXTURE_V_STEP", map_version + 0x1112,
         (0x6C, 0x159, 0x179, 0x3A5, 0x4AE, 0x77B, 0x81B, 0x924, 0xA80, 0xB89)),
        ("WALL_FLAGS", walls + 10, (0x72, 0x213, 0x3AB, 0x755, 0x781, 0x821, 0xA69, 0xA86, 0xC60)),
        ("TEXTURE_MODE", map_version + 0x1111,
         (0x78, 0x13B, 0x3B1, 0x475, 0x787, 0x827, 0x8EB, 0xA8C, 0xB50)),
        ("WALL_TILE", walls + 16, (0x7F, 0x3B8, 0x78E, 0x82E)),
        ("TEXTURE_TILE", map_version + 0x10DE,
         (0x85, 0x95, 0xC2, 0xD8, 0xF2, 0x3BE, 0x3CF, 0x3FC, 0x446, 0x45C, 0x794, 0x7A5, 0x7D2, 0x7E8,
          0x834, 0x845, 0x872, 0x888, 0x8A2, 0xA99, 0xAAA, 0xAD7, 0xAED, 0xB07)),
        ("WALL_X_PAN", walls + 14, (0xA5, 0x3DF, 0x7B5, 0x855, 0xABA)),
        ("TEXTURE_X_PAN", map_version - 0x53C, (0xAB, 0x3E5, 0x7BB, 0x85B, 0xAC0)),
        ("WALL_Y_PAN", walls + 15, (0xB1, 0x3EB, 0x7C1, 0x861, 0xAC6)),
        ("TEXTURE_Y_PAN", map_version - 0x540,
         (0xBB, 0x192, 0x3F5, 0x4C7, 0x7CB, 0x86B, 0x93D, 0xAD0, 0xBA2)),
        ("TILE_ANIMATION", map_version - 0x689D4, (0xC9, 0x44D, 0x7D9, 0x879, 0xADE)),
        ("WALL_PALETTE", walls + 11, (0xE6, 0x46A, 0x7F6, 0x896, 0xAFB)),
        ("TEXTURE_PALETTE", map_version + 0x1110, (0xEB, 0x46F, 0x7FB, 0x89B, 0xB00)),
        ("TILE_SIZE_BITS", map_version - 0x7C15C, (0xFA, 0x404, 0x8AA, 0xB0F)),
        ("TEXTURE_V_SHIFT", map_version + 0x10DC,
         (0x104, 0x121, 0x12D, 0x135, 0x183, 0x40E, 0x42B, 0x437, 0x43F, 0x4B8, 0x8B4, 0x8D1, 0x8DD,
          0x8E5, 0x92E, 0xB19, 0xB36, 0xB42, 0xB4A, 0xB93)),
        ("TILE_HEIGHTS", sprites - 0xE300, (0x10C, 0x416, 0x8BC, 0xB21)),
        ("VIEW_Z", map_version - 0x558,
         (0x14B, 0x168, 0x384, 0x484, 0x49D, 0x555, 0x73A, 0x8FA, 0x913, 0x9D1, 0xB5F, 0xB78)),
        ("SECTOR_CEILING_Z", sectors + 8,
         (0x151, 0x263, 0x269, 0x2D5, 0x2DB, 0x374, 0x48A, 0x4A3, 0x55B, 0x724, 0x919, 0xB65, 0xB7E)),
        ("SECTOR_FLOOR_Z", sectors + 20,
         (0x16E, 0x36E, 0x611, 0x617, 0x689, 0x68F, 0x72A, 0x900, 0x9D7)),
        ("SKY_TEXTURE_ORIGIN", map_version - 0x56C,
         (0x18D, 0x19B, 0x4C2, 0x4D0, 0x938, 0x946, 0xB9D, 0xBAB)),
        ("WALL_TEXTURE_U", map_version - 0x504, (0x1A0, 0x4D5, 0x94B, 0xBB0)),
        ("COLUMN_DEPTH", map_version - 0xB9ADC, (0x1A5, 0x4DA, 0x950, 0xBB5)),
        ("SCAN_RIGHT", map_version - 0xAFBDC,
         (0x1AF, 0x206, 0x2BC, 0x361, 0x4E4, 0x544, 0x5DF, 0x670, 0x717, 0x95A, 0x9C0, 0xA59, 0xBBF,
          0xC16, 0xC95)),
        ("SCAN_LEFT", map_version - 0xB3BDC,
         (0x1B6, 0x1CC, 0x279, 0x2F0, 0x4EB, 0x501, 0x570, 0x5AB, 0x627, 0x6A4, 0x6E3, 0x961, 0x977,
          0x9EC, 0xBC6, 0xBDC, 0xC6D)),
        ("SCAN_CEILING_Y", map_version - 0xB9FDC, (0x1BB, 0x296, 0x4F0, 0xBCB)),
        ("SCAN_FLOOR_Y", map_version - 0xBA4DC, (0x1C0, 0x644, 0x96B, 0xBD0)),
        ("CLIP_UPPER_Y", map_version - 0xC33DC,
         (0x1DE, 0x1EC, 0x286, 0x29C, 0x2A4, 0x348, 0x50E, 0x524, 0x52C, 0x5C6, 0x634, 0x654, 0x984,
          0x9A4, 0xBEE, 0xBFC, 0xC76)),
        ("CLIP_LOWER_Y", map_version - 0xC38DC,
         (0x1E4, 0x1F4, 0x28C, 0x514, 0x63A, 0x64E, 0x65A, 0x6FE, 0x98A, 0x99E, 0x9AA, 0xA40, 0xBF4,
          0xC04, 0xC7D)),
        ("OPEN_COLUMNS", map_version + 0x10C2, (0x1FB, 0x2AF, 0x537, 0x663, 0x9B3, 0xC0B, 0xC39)),
        ("MASKED_SCAN_COUNT", map_version + 0x10E0, (0x220, 0x220, 0x233)),
        ("MASKED_SCANS", map_version - 0x893DC, (0x22B,)),
        ("SAVED_CLIP_COUNT", map_version + 0x10E4,
         (0x2E8, 0x30C, 0x33E, 0x356, 0x568, 0x586, 0x5BC, 0x5D4, 0x69C, 0x6BE, 0x6F4, 0x70C, 0x9E4,
          0xA04, 0xA36, 0xA4E)),
        ("OCCLUSION_COUNT", map_version + 0x10E2,
         (0x305, 0x320, 0x335, 0x57F, 0x59A, 0x5B3, 0x6B7, 0x6D2, 0x6EB, 0x9FD, 0xA18, 0xA2D, 0xC1F,
          0xC32)),
        ("SAVED_CLIP_OFFSETS", map_version - 0xABBDC, (0x314, 0x58E, 0x6C6, 0xA0C)),
        ("OCCLUSION_SCANS", map_version - 0x873DC, (0x32B, 0x5A5, 0x6DD, 0xA23, 0xC2A)),
        ("SAVED_CLIP_COLUMNS", map_version - 0xB8BDC, (0x34E, 0x5CC, 0x704, 0xA46)),
        ("PORTAL_UPPER_Y", map_version - 0xB95DC, (0x38C, 0x4F5, 0x51E)),
        ("PORTAL_LOWER_Y", map_version - 0xB90DC, (0x742, 0x966, 0x994)),
        ("WALL_NEXT_WALL", walls + 22, (0x767,)),
        ("WALL_OVERLAY_TILE", walls + 18, (0xA93,)),
        ("VISITED_SECTORS", map_version - 0xC3CDC, (0xC4A,)),
        ("NEXT_SCAN", map_version - 0x9D3DC, (0xCA2,)),
    )
    code = assemble(nasm, work, "game/draw_portal_walls",
                    "-DTILE_ANIMATION_OFFSET=0x8A7D", "-DDRAW_TEXTURED_COLUMNS=0x1922",
                    "-DPROJECT_WALL_Z=0xF135", "-DSCAN_VISIBLE_SECTORS=-0x1419",
                    "-DDRAW_GROUP_RETURN=0x4D2A",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} solid and portal wall rendering"
    if len(code) != 0xCBA:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



def verify_project_wall_span(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, _, sectors, _ = MAP_LOAD_LAYOUT[edition][6:]
    walls = sectors + 0x8000
    start = ANIMATION_ADVANCE_OFFSETS[edition] + 0x2189
    fields = (
        ("WALL_X", walls, (0x12, 0x3C)),
        ("VIEW_X", map_version - 0x52C, (0x18,)),
        ("WALL_Y", walls + 4, (0x24, 0x48)),
        ("VIEW_Y", map_version - 0x55C, (0x2A,)),
        ("WALL_POINT2", walls + 8, (0x33,)),
        ("WALL_NEXT_SECTOR", walls + 20, (0x55,)),
        ("WALL_FLAGS", walls + 10, (0x64,)),
        ("VISITED_SECTORS", map_version - 0xC3CDC, (0x74,)),
        ("SQRT_TABLE", map_version - 0x8315C, (0xAA, 0xC1)),
        ("SECTOR_STACK_COUNT", map_version + 0x10D8, (0xF6, 0x109)),
        ("SECTOR_STACK", map_version - 0xD3EDC, (0x101,)),
        ("VIEW_SIN", map_version - 0x564, (0x10F, 0x13E, 0x165, 0x196)),
        ("VIEW_COS", map_version - 0x560, (0x11B, 0x144, 0x171, 0x19C)),
        ("VIEW_WIDTH", map_version - 0x528, (0x1FA, 0x23E, 0x2CE, 0x315, 0x342)),
        ("SCAN_COUNT", map_version + 0x10B6,
         (0x20F, 0x22F, 0x252, 0x272, 0x2A1, 0x2E5, 0x306, 0x329, 0x34A,
          0x379, 0x387, 0x3FB)),
        ("SCAN_LEFT", map_version - 0xB3BDC, (0x218, 0x228, 0x238, 0x24B, 0x27B, 0x3AC)),
        ("SCAN_LEFT_DEPTH", map_version - 0xA7BDC, (0x259, 0x2A8, 0x392)),
        ("SCAN_RIGHT", map_version - 0xAFBDC, (0x2EF, 0x2FF, 0x30F, 0x322, 0x351, 0x3B2)),
        ("SCAN_RIGHT_DEPTH", map_version - 0xA3BDC, (0x330, 0x380, 0x39F)),
        ("SCAN_SECTOR", map_version - 0x933DC, (0x3C4,)),
        ("SCAN_WALL", map_version - 0x853DC, (0x3CF,)),
        ("SCAN_LEFT_VIEW_X", map_version - 0x9B3DC, (0x3D9,)),
        ("SCAN_LEFT_VIEW_DEPTH", map_version - 0x913DC, (0x3DF,)),
        ("SCAN_RIGHT_VIEW_X", map_version - 0x973DC, (0x3E9,)),
        ("SCAN_RIGHT_VIEW_DEPTH", map_version - 0x8D3DC, (0x3EF,)),
    )
    code = assemble(nasm, work, "game/project_wall_span", "-DPROJECT_WALL_RETURN=-0x1C6B",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} wall span projection"
    if len(code) != 0x404:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)



FLAT_SPAN_SETUP_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x28FA0,
    (PATCH, "LAART000.DAT"): 0x28FCD,
    (RETAIL, "LTART000.DAT"): 0x28F7F,
    (PATCH, "LTART000.DAT"): 0x28F99,
}


def verify_draw_flat_planes(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    map_version, _, _, sectors, sprites = MAP_LOAD_LAYOUT[edition][6:]
    walls = sectors + 0x8000
    start = ANIMATION_ADVANCE_OFFSETS[edition] + 0x258D
    setup_spans = FLAT_SPAN_SETUP_OFFSETS[edition]
    fields = (
        ("SECTOR_CEILING_Z", sectors + 8, (0x19,)),
        ("VIEW_Z", map_version - 0x558, (0x1F, 0x446)),
        ("PLANE_Z_DELTA", map_version - 0x56C, (0x27, 0x454)),
        ("SECTOR_CEILING_TILE", sectors + 12, (0x36,)),
        ("TEXTURE_TILE", map_version + 0x10DE,
         (0x3C, 0x4D, 0x54, 0x6A, 0x71, 0xA6, 0x206, 0x23D, 0x29E, 0x2CA, 0x469, 0x47A, 0x481, 0x4B6,
          0x4BD, 0x4D3, 0x633, 0x66A, 0x6CB, 0x6F7)),
        ("TILE_ANIMATION", map_version - 0x689D4, (0x5B, 0x4A7)),
        ("TILE_WIDTHS", map_version - 0x609D4, (0x7B, 0x48B)),
        ("TILE_HEIGHTS", map_version - 0x5E9D4, (0x89, 0x499)),
        ("TILE_CACHE_OFFSETS", map_version - 0x6CEDC, (0x97, 0xAD, 0x4C4, 0x4DA)),
        ("TEXTURE_CACHE_OFFSET", map_version - 0x570, (0xB2, 0x297, 0x2C3, 0x4DF, 0x6C4, 0x6F0)),
        ("SECTOR_CEILING_PALETTE", sectors + 7, (0xC0,)),
        ("TEXTURE_PALETTE", map_version + 0x1110, (0xC6, 0x4F3)),
        ("SECTOR_CEILING_FLAGS", sectors + 4, (0xCC,)),
        ("PLANE_FLAGS", map_version + 0x1111, (0xD2, 0xFA, 0x1FC, 0x4FF, 0x527, 0x629)),
        ("SECTOR_CEILING_SHADE", sectors + 5, (0xDA,)),
        ("TEXTURE_SHADE", map_version - 0x53C, (0xE3, 0x510)),
        ("SECTOR_CEILING_PAN", sectors + 6, (0xEB,)),
        ("TEXTURE_PAN", map_version - 0x540, (0xF4, 0x521)),
        ("SECTOR_WALL_START", sectors, (0x10C, 0x539)),
        ("WALL_X", walls, (0x11A, 0x13C, 0x547, 0x569)),
        ("PLANE_ORIGIN_X", map_version - 0x590, (0x120, 0x142, 0x16D, 0x54D, 0x56F, 0x59A)),
        ("WALL_Y", walls + 4, (0x126, 0x150, 0x553, 0x57D)),
        ("PLANE_ORIGIN_Y", map_version - 0x578, (0x12C, 0x156, 0x17D, 0x559, 0x583, 0x5AA)),
        ("WALL_POINT2", walls + 8, (0x133, 0x560)),
        ("ALIGNMENT_X", map_version - 0x58C, (0x14A, 0x182, 0x1DE, 0x1E7, 0x577, 0x5B0, 0x60B, 0x614)),
        ("ALIGNMENT_Y", map_version - 0x574, (0x15D, 0x18B, 0x1ED, 0x1F6, 0x58A, 0x5B8, 0x61A, 0x623)),
        ("VIEW_X", map_version - 0x52C, (0x165, 0x592)),
        ("VIEW_Y", map_version - 0x55C, (0x175, 0x5A2)),
        ("SQRT_TABLE", map_version - 0x8315C, (0x1A7, 0x1BE, 0x5D4, 0x5EB)),
        ("ALIGNMENT_SCALE", map_version - 0x568, (0x1D8, 0x605)),
        ("TILE_SIZE_BITS", map_version - 0x7C15C,
         (0x20C, 0x21F, 0x243, 0x2A6, 0x2AF, 0x2D2, 0x2DB, 0x639, 0x64C, 0x670, 0x6D3, 0x6DC, 0x6FF,
          0x708)),
        ("TEXTURE_U_SHIFT", map_version + 0x110F, (0x219, 0x24E, 0x25E, 0x646, 0x67B, 0x68B)),
        ("TEXTURE_V_SHIFT", map_version + 0x110E, (0x234, 0x254, 0x264, 0x661, 0x681, 0x691)),
        ("PROFILE_INDEX", map_version - 0x5C4, (0x26A, 0x41D, 0x697, 0x854)),
        ("GRAVE_KEY_STATE", sprites - 0xD7, (0x274, 0x6A1)),
        ("BACKSPACE_KEY_STATE", sprites - 0xF2, (0x27D, 0x288, 0x6AA, 0x6B5)),
        ("SPAN_SETUP_MODE", map_version + 0x108E, (0x28E, 0x6BB)),
        ("CLIP_UPPER_Y", map_version - 0xC33DC, (0x2EE, 0x301, 0x723, 0x744)),
        ("SCAN_CEILING_Y", map_version - 0xB9FDC, (0x30C,)),
        ("CLIP_LOWER_Y", map_version - 0xC38DC, (0x316, 0x754)),
        ("SPAN_START_X", map_version - 0xD494C,
         (0x34A, 0x36F, 0x387, 0x3A0, 0x3B8, 0x3D5, 0x40A, 0x77F, 0x7A4, 0x7BC, 0x7D4, 0x7EB, 0x805,
          0x841)),
        ("CLIP_UPPER_Y_NEXT", map_version - 0xC33D8, (0x3E8, 0x81D)),
        ("SECTOR_FLOOR_Z", sectors + 20, (0x44C,)),
        ("SECTOR_FLOOR_TILE", sectors + 24, (0x463,)),
        ("SECTOR_FLOOR_PALETTE", sectors + 19, (0x4ED,)),
        ("SECTOR_FLOOR_FLAGS", sectors + 16, (0x4F9,)),
        ("SECTOR_FLOOR_SHADE", sectors + 17, (0x507,)),
        ("SECTOR_FLOOR_PAN", sectors + 18, (0x518,)),
        ("SCAN_FLOOR_Y", map_version - 0xBA4DC, (0x71B, 0x738)),
        ("SCAN_FLOOR_Y_NEXT", map_version - 0xBA4D8, (0x815,)),
    )
    code = assemble(nasm, work, "game/draw_flat_planes",
                    "-DTILE_ANIMATION_OFFSET=0x79BF", "-DLOAD_TILE=0x3873", "-DDRAW_PLANE_SPAN=0x2743",
                    f"-DSET_UP_SPANS={setup_spans}", f"-DSET_UP_ALTERNATE_SPANS={setup_spans - 0x77}",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} flat ceiling and floor rendering"
    if len(code) != 0x864:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_animations(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    map_version, sprites = layout[6], layout[-1]
    count = map_version + 0x20
    pointers = sprites - 0xC300
    speeds = pointers + 0x800
    goals = pointers + 0x1000
    register_fixups = {
        0x0E: count, 0x17: pointers, 0x37: count, 0x55: pointers,
        0x62: count, 0x6B: pointers, 0x72: goals, 0x79: speeds,
        0x7E: count, 0x8B: count, 0x90: count,
    }
    advance_fixups = {
        0x0A: count, 0x1A: pointers, 0x22: goals, 0x2A: speeds,
        0x35: goals, 0x46: goals, 0x50: speeds, 0x66: pointers,
        0x6E: goals, 0x76: count, 0x7D: count, 0x84: pointers,
        0x8A: pointers, 0x91: goals, 0x97: goals, 0x9E: speeds, 0xA4: speeds,
    }

    matched = 0
    for routine, start, size, targets in (
        ("animation_register", layout[0] + layout[3] + 0x49F, 0x99, register_fixups),
        ("animation_advance", ANIMATION_ADVANCE_OFFSETS[edition], 0xB6, advance_fixups),
    ):
        code = assemble(nasm, work, f"game/{routine}",
                        f"-DMAP_VERSION={map_version}", f"-DSPRITES={sprites}")
        label = f"{version}/{name} {routine}"
        if len(code) != size:
            raise ValueError(f"{label}: wrong routine length")
        compare(blob, data_at + start, code, label)
        compare_fixups(pages, start, size,
                       {offset: (2, value, 4) for offset, value in targets.items()}, label)
        matched += size
    return matched


def verify_neighbor_height(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x538
    sectors = layout[-2]
    walls = sectors + 0x8000
    code = assemble(nasm, work, "game/neighbor_height", f"-DSECTORS={sectors}")
    label = f"{version}/{name} neighboring sector height search"
    if len(code) != 0xC3:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {
        0x2C: sectors, 0x33: sectors + 2, 0x4B: walls + 20,
        0x61: walls + 20, 0x6A: sectors + 20, 0x8D: walls + 20,
        0x96: sectors + 8, 0xAF: walls + 20,
    }
    compare_fixups(pages, start, len(code),
                   {offset: (2, value, 4) for offset, value in targets.items()}, label)
    return len(code)


def verify_visibility(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    base = layout[0] + layout[3]
    sectors = layout[-2]
    walls = sectors + 0x8000
    queue = layout[6] - 0xD4D4C
    code = assemble(nasm, work, "game/can_see",
                    f"-DSECTORS={sectors}", f"-DSECTOR_QUEUE={queue}")
    label = f"{version}/{name} line of sight"
    if len(code) != 0x17C:
        raise ValueError(f"{label}: wrong routine length")
    start = base + 0x640
    compare(blob, data_at + start, code, label)
    targets = {
        0x20: queue, 0x2A: queue + 2, 0x4D: queue,
        0x5C: sectors, 0x63: sectors + 2, 0x7F: walls, 0x89: walls + 4,
        0x90: walls + 8, 0x99: walls, 0x9F: walls + 4, 0xE5: walls + 20,
        0x106: sectors + 8, 0x10E: sectors + 20,
        0x11B: sectors + 8, 0x123: sectors + 20,
        0x136: queue, 0x14E: queue,
    }
    compare_fixups(pages, start, len(code),
                   {offset: (2, value, 4) for offset, value in targets.items()}, label)

    intersection = assemble(nasm, work, "game/intersect_segments")
    label = f"{version}/{name} segment intersection"
    if len(intersection) != 0x233:
        raise ValueError(f"{label}: wrong routine length")
    start = base + 0x141B
    compare(blob, data_at + start, intersection, label)
    compare_fixups(pages, start, len(intersection), {}, label)
    return len(code) + len(intersection)


def verify_wall_vertices(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    base = layout[0] + layout[3]
    walls = layout[-2] + 0x8000
    code = assemble(nasm, work, "game/drag_point", f"-DWALLS={walls}")
    label = f"{version}/{name} connected wall vertices"
    if len(code) != 0xEA:
        raise ValueError(f"{label}: wrong routine length")
    start = base + 0x164E
    compare(blob, data_at + start, code, label)
    targets = {
        0x0F: walls, 0x15: walls + 4, 0x29: walls + 22,
        0x44: walls + 22, 0x5A: walls + 22, 0x66: walls,
        0x6C: walls + 4, 0x88: walls + 8, 0x94: walls,
        0x9A: walls + 4, 0xC7: walls + 8,
    }
    compare_fixups(pages, start, len(code),
                   {offset: (2, value, 4) for offset, value in targets.items()}, label)

    # The helper tail-jumps across the code object to a shared epilogue.
    epilogue = assemble(nasm, work, "game/wall_vertex_return")
    start = base - 0x3352
    compare(blob, data_at + start, epilogue, label)
    compare_fixups(pages, start, len(epilogue), {}, label)
    return len(code) + len(epilogue)


RESTORE_DS_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0xAC62,
    (RETAIL, "LTART000.DAT"): 0xAC39,
    (PATCH, "LAART000.DAT"): 0xAC6B,
    (PATCH, "LTART000.DAT"): 0xAC3F,
}


def verify_divide_error(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x5FB
    diagnostic = layout[6] - 0x5C4
    code = assemble(nasm, work, "game/divide_error",
                    f"-DRESTORE_DS={RESTORE_DS_OFFSETS[edition]}",
                    f"-DDIAGNOSTIC_DIGIT={diagnostic}")
    label = f"{version}/{name} divide-error handler"
    if len(code) != 0x45:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    compare_fixups(pages, start, len(code), {0x26: (2, diagnostic, 4)}, label)
    # The selector word resides in the code object near the restore helper.
    restore_start = start + RESTORE_DS_OFFSETS[edition]
    selector = restore_start - 0x1EC
    restore = assemble(nasm, work, "game/restore_data_selector", f"-DDATA_SELECTOR={selector}")
    label = f"{version}/{name} restore data selector"
    compare(blob, data_at + restore_start, restore, label)
    compare_fixups(pages, restore_start, len(restore), {3: (1, selector, 4)}, label)
    return len(code) + len(restore)


def verify_clip_move(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x1738
    queue = layout[6] - 0xD4D4C
    count = layout[8]
    code = assemble(nasm, work, "game/clip_move",
                    f"-DSECTOR_QUEUE={queue}", f"-DSECTOR_COUNT={count}")
    label = f"{version}/{name} collision movement"
    if len(code) != 0x349:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    queue_targets = {
        0xE9: -0x1800, 0xF0: -0x2000, 0xF7: -0x800, 0xFE: -0x1000,
        0x129: 0x51BF0, 0x140: 0x51BF0, 0x1C1: 0xE68,
        0x1C8: -0x1800, 0x1CF: -0x2000, 0x1E2: -0x800, 0x1E9: -0x1000,
        0x27E: -0x2400, 0x293: 0xE68, 0x2C3: 0, 0x2E0: 0,
    }
    targets = {offset: (2, queue + delta, 4) for offset, delta in queue_targets.items()}
    targets[0x2F0] = (2, count - 0x2C, 4)
    targets[0x327] = (2, count, 4)
    compare_fixups(pages, start, len(code), targets, label)

    sectors = layout[-2]
    walls = sectors + 0x8000
    inside = assemble(nasm, work, "game/point_in_sector",
                      f"-DSECTORS={sectors}", f"-DSECTOR_COUNT={count}")
    label = f"{version}/{name} point-in-sector test"
    if len(inside) != 0xE0:
        raise ValueError(f"{label}: wrong routine length")
    start = layout[0] + layout[3] - 0x358B
    compare(blob, data_at + start, inside, label)
    targets = {
        0x13: count, 0x33: sectors, 0x3A: sectors + 2,
        0x53: walls, 0x5A: walls + 8, 0x63: walls,
        0x78: walls + 4, 0x7F: walls + 8, 0x88: walls + 4,
    }
    compare_fixups(pages, start, len(inside),
                   {offset: (2, value, 4) for offset, value in targets.items()}, label)
    return len(code) + len(inside)


def verify_clip_trace(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    base = layout[0] + layout[3]
    start = base + 0x2363
    queue = layout[6] - 0xD4D4C
    count = layout[8]
    code = assemble(nasm, work, "game/clip_trace",
                    f"-DSECTOR_QUEUE={queue}", f"-DSECTOR_COUNT={count}")
    label = f"{version}/{name} clip-line tracing and adjustment"
    if len(code) != 0x3AA:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    line_operands = {
        -0x2000: (0x2387, 0x23A1, 0x23F5, 0x2430, 0x2457, 0x2493, 0x24B5, 0x2509),
        -0x1800: (0x2380, 0x239A, 0x23EE, 0x2429, 0x248C, 0x251F),
        -0x1000: (0x23BB, 0x23D8, 0x240B, 0x243D, 0x249C, 0x2514),
        -0x800: (0x23B4, 0x23D1, 0x2404, 0x244C, 0x24A8, 0x252A),
    }
    targets = {
        offset - 0x2363: (2, queue + delta, 4)
        for delta, offsets in line_operands.items()
        for offset in offsets
    }
    targets[0x26F6 - 0x2363] = (2, count - 0x22, 4)
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


CLIP_HEIGHT_OVERRIDE = {
    (RETAIL, "LAART000.DAT"): 0x19D4,
    (RETAIL, "LTART000.DAT"): 0x1970,
    (PATCH, "LAART000.DAT"): 0x3A84,
    (PATCH, "LTART000.DAT"): 0x3B6C,
}


def verify_clip_build(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x1A81
    map_version, count, sectors, sprites = layout[6], layout[8], layout[9], layout[10]
    queue = map_version - 0xD4D4C
    walls = sectors + 0x8000
    ignore_portal_height = CLIP_HEIGHT_OVERRIDE[edition]
    code = assemble(nasm, work, "game/clip_build",
                    f"-DMAP_VERSION={map_version}", f"-DSECTOR_QUEUE={queue}",
                    f"-DSECTOR_COUNT={count}", f"-DSECTORS={sectors}",
                    f"-DSPRITES={sprites}", f"-DIGNORE_PORTAL_HEIGHT={ignore_portal_height}")
    label = f"{version}/{name} collision line construction"
    if len(code) != 0x8E2:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (queue - 0x2400, (0x3CD, 0x53A, 0x5BF, 0x645, 0x6BD, 0x836, 0x8AF,)),
        (queue - 0x2000, (0x3A3, 0x4CB, 0x503, 0x569, 0x58E, 0x5EF, 0x61A, 0x670,
                        0x690, 0x7E0, 0x808, 0x862, 0x882,)),
        (queue - 0x1800, (0x3B1, 0x4E1, 0x519, 0x5A2, 0x5FD, 0x628, 0x680, 0x6A0,
                        0x7EE, 0x816, 0x872, 0x892,)),
        (queue - 0x1000, (0x3AA, 0x4D6, 0x50E, 0x576, 0x59B, 0x5F6, 0x621, 0x679,
                        0x699, 0x7E7, 0x80F, 0x86B, 0x88B,)),
        (queue - 0x800, (0x3B8, 0x524, 0x5A9, 0x604, 0x62F, 0x6A7, 0x7F5, 0x81D,
                        0x899,)),
        (queue, (0x0AB, 0x0CE, 0x3F8, 0x429, 0x6E2,)),
        (queue + 0xA68, (0x3C0, 0x462,)),
        (queue + 0x51BF0, (0x049, 0x060,)),
        (sprites - 0x14300, (0x8C3,)),
        (sprites - 0xE300, (0x77B,)),
        (sprites, (0x727, 0x7B2,)),
        (sprites + 0x4, (0x749, 0x7B8,)),
        (sprites + 0x8, (0x765, 0x78F,)),
        (sprites + 0xC, (0x70C,)),
        (sprites + 0xF, (0x783,)),
        (sprites + 0x10, (0x773,)),
        (sectors, (0x0D8,)),
        (sectors + 0x2, (0x0DF,)),
        (sectors + 0x4, (0x2D9,)),
        (sectors + 0x8, (0x2EA,)),
        (sectors + 0x10, (0x310,)),
        (sectors + 0x14, (0x321, 0x35B,)),
        (walls, (0x0F7, 0x10D, 0x472, 0x488,)),
        (walls + 0x4, (0x0FD, 0x113, 0x478, 0x48E,)),
        (walls + 0x8, (0x104, 0x47F,)),
        (walls + 0xA, (0x281, 0x2A6,)),
        (walls + 0x14, (0x258, 0x2D0, 0x307, 0x348, 0x3F0, 0x421,)),
        (map_version + 0x2C, (0x355,)),
        (map_version + 0x8A, (0x6EA,)),
        (count - 0x2C, (0x0A1, 0x0B2, 0x0BF, 0x402, 0x431, 0x8D0,)),
        (count - 0x22, (0x00F, 0x39C, 0x3D4, 0x44C, 0x4C0, 0x4F8, 0x532, 0x541,
                        0x562, 0x583, 0x5B7, 0x5C6, 0x5E8, 0x613, 0x63D, 0x64C,
                        0x669, 0x689, 0x6B5, 0x6C4, 0x7D9, 0x801, 0x82E, 0x83D,
                        0x85B, 0x87B, 0x8A7, 0x8B6,)),
    )
    targets = {offset: (2, value, 4) for value, offsets in operands for offset in offsets}
    targets[0x2BC] = (2, ignore_portal_height, 2)
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_sector_and_input(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x270D
    count, sectors, sprites = layout[8:11]
    sine = sprites - 0x1100
    code = assemble(nasm, work, "game/sector_and_input",
                    f"-DSECTOR_COUNT={count}", f"-DSECTORS={sectors}", f"-DSPRITES={sprites}")
    label = f"{version}/{name} sector update, rotation, and DOS/BIOS helpers"
    if len(code) != 0x1A7:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = {
        0x18: count, 0x3B: sectors, 0x42: sectors + 2,
        0x5B: sectors + 0x8000 + 20, 0xA2: count,
        0xDF: sine, 0x10F: sine, 0x13C: sine, 0x15A: sine,
    }
    compare_fixups(pages, start, len(code),
                   {offset: (2, value, 4) for offset, value in operands.items()}, label)
    return len(code)


def verify_vga_line(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x28B4
    height = layout[6] - 0x5A4
    video_offset = height + 4
    code = assemble(nasm, work, "game/draw_vga_line",
                    f"-DSCREEN_HEIGHT={height}", f"-DVIDEO_OFFSET={video_offset}")
    label = f"{version}/{name} planar VGA line drawing"
    if len(code) != 0x5B4:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, height, 4) for offset in (0x45, 0x9A, 0x359, 0x39A, 0x413)}
    targets.update({offset: (2, video_offset, 4) for offset in (0xC8, 0x17F, 0x49C, 0x545)})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


VGA_MODE_HEIGHT_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x191B,
    (RETAIL, "LTART000.DAT"): 0x18B7,
    (PATCH, "LAART000.DAT"): 0x39CB,
    (PATCH, "LTART000.DAT"): 0x3AB3,
}


def verify_vga_modes_and_grid(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    base = layout[0] + layout[3]
    height = layout[6] - 0x5A4
    offset = height + 4
    mode = VGA_MODE_HEIGHT_OFFSETS[edition]
    flag = mode - 5
    start = base + 0x2E68
    code = assemble(nasm, work, "game/vga_modes",
                    f"-DSAVED_MODE_HEIGHT={mode}", f"-DSCREEN_HEIGHT={height}")
    label = f"{version}/{name} VGA mode setup and clear"
    if len(code) != 0x23B:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (mode, 2, (0x2E6E, 0x2F10, 0x2F23, 0x3045, 0x3060)),
        (flag, 2, (0x2E7E, 0x2E87, 0x2F33, 0x2F3C)),
        (height, 4, (0x2EA0, 0x303B)),
        (offset, 4, (0x2E9A, 0x2EB4, 0x2FA2, 0x2FB2, 0x3035, 0x3057)),
    )
    targets = {at - 0x2E68: (2, value, width)
               for value, width, addresses in operands for at in addresses}
    compare_fixups(pages, start, len(code), targets, label)

    start = base + 0x30A3
    grid = assemble(nasm, work, "game/draw_map_grid", f"-DSCREEN_HEIGHT={height}")
    label = f"{version}/{name} map grid drawing"
    if len(grid) != 0x2CE:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, grid, label)
    compare_fixups(pages, start, len(grid),
                   {0x56: (2, height, 4), 0x63: (2, height, 4), 0xA3: (2, offset, 4)}, label)
    return len(code) + len(grid)


def verify_automap(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x3371
    map_version, visibility, count, sectors, sprites = layout[6:11]
    walls = sectors + 0x8000
    screen_height = map_version - 0x5A4
    mode_height = VGA_MODE_HEIGHT_OFFSETS[edition]
    draw_mode = CLIP_HEIGHT_OVERRIDE[edition]
    code = assemble(nasm, work, "game/draw_automap",
                    f"-DSAVED_MODE_HEIGHT={mode_height}", f"-DMAP_DRAW_MODE={draw_mode}",
                    f"-DSECTOR_VISIBILITY={visibility}", f"-DSECTOR_COUNT={count}",
                    f"-DMAP_VERSION={map_version}", f"-DSECTORS={sectors}", f"-DSPRITES={sprites}")
    label = f"{version}/{name} planar automap rendering"
    if len(code) != 0xC28:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (mode_height, 2, (0x00C,)),
        (draw_mode, 2, (0x01D, 0x054, 0x2FA, 0x694, 0x6BE, 0x709)),
        (visibility, 4, (0x6CE, 0x74A)),
        (visibility + 0x200, 4, (0x064, 0x09D, 0x381)),
        (sprites - 0x14300, 4, (0xB34,)),
        (sprites - 0x1100, 4, (0xABF, 0xAF4, 0xB68, 0xB99)),
        (sprites, 4, (0x775,)),
        (sprites + 4, 4, (0x78E,)),
        (sprites + 12, 4, (0x6F7,)),
        (sprites + 18, 4, (0xAAD, 0xAE2)),
        (walls, 4, (0x181, 0x1CD)),
        (walls + 4, 4, (0x1A2, 0x1F0)),
        (walls + 8, 4, (0x1C4, 0x1E7)),
        (walls + 10, 4, (0x11C, 0x134)),
        (walls + 22, 4, (0x088, 0x0C0, 0x0E4, 0x162)),
        (screen_height, 4, (0x339, 0x7D5)),
        (screen_height + 4, 4, (0x3C1, 0x7F8)),
        (map_version + 0x40, 4, (0x104, 0x16B, 0x356, 0x722)),
        (map_version + 0x8A, 4, (0x6AE,)),
        (count - 0x28, 4, (0x36E, 0x737)),
        (count - 0x26, 4, (0x0F5, 0x146, 0x155)),
        (count - 0x24, 4, (0x350, 0x716)),
        (count - 2, 4, (0x678,)),
        (count, 4, (0xB44,)),
    )
    targets = {offset: (2, value, width)
               for value, width, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_planar_text(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x3F99
    sprites = layout[-1]
    narrow_font = sprites - 0x4F508
    code = assemble(nasm, work, "game/draw_planar_text", f"-DSPRITES={sprites}")
    label = f"{version}/{name} planar text and status message"
    if len(code) != 0x327:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    compare_fixups(pages, start, len(code),
                   {0x42: (2, narrow_font, 4), 0x54: (2, narrow_font + 0x400, 4)}, label)
    return len(code)


def verify_screen_text(blob, data_at, pages, nasm, work, version, name, string_code):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x42C0
    string_length = string_code + 0x7C - start
    map_version, count, sprites = layout[6], layout[8], layout[-1]
    narrow_font = sprites - 0x4F508
    code = assemble(nasm, work, "game/screen_text_and_projection",
                    f"-DSPRITES={sprites}", f"-DMAP_VERSION={map_version}",
                    f"-DSECTOR_COUNT={count}", f"-DSTRING_LENGTH={string_length}")
    label = f"{version}/{name} sprite projection, screen text, and random state"
    if len(code) != 0x217:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = {
        0x42CE: narrow_font - 0x1F300, 0x42ED: narrow_font - 0x23300,
        0x42FD: sprites - 0x6B00, 0x430B: sprites + 8,
        0x4311: map_version - 0x558, 0x431D: sprites - 0x6B00,
        0x432C: sprites + 15, 0x4334: sprites - 0x3B00, 0x433C: sprites - 0xE300,
        0x435C: map_version - 0x530, 0x4381: narrow_font, 0x4393: narrow_font + 0x400,
        0x4418: count - 0x68, 0x4451: map_version - 0x57C, 0x4473: map_version - 0x5A8,
        0x44BA: map_version + 0x30, 0x44D1: map_version + 0x30,
    }
    targets = {offset - 0x42C0: (2, value, 4) for offset, value in operands.items()}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


# Diagnostic string, formatted output, get/set vector helpers, and timer handler.
IPX_INIT_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0x6F9, 0x4EFC, 0x7354, 0x6DA9, 0x1F4D2),
    (RETAIL, "LTART000.DAT"): (0x669, 0x4EFB, 0x732B, 0x6D80, 0x177D3),
    (PATCH, "LAART000.DAT"): (0x4B9, 0x4EE9, 0x735D, 0x6DB2, 0x1F375),
    (PATCH, "LTART000.DAT"): (0x575, 0x4EE5, 0x7331, 0x6D86, 0x17799),
}


def verify_ipx_init(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x44D7
    map_version = layout[6]
    error, print_error, get_vector, set_vector, handler = IPX_INIT_LAYOUT[edition]
    code = assemble(nasm, work, "game/ipx_init",
                    f"-DMAP_VERSION={map_version}", f"-DALLOC_FAILURE={error}",
                    f"-DPRINT_ERROR={print_error}", f"-DGET_INTERRUPT_VECTOR={get_vector}",
                    f"-DSET_INTERRUPT_VECTOR={set_vector}", f"-DTIMER_HANDLER={handler}")
    label = f"{version}/{name} IPX initialization"
    if len(code) != 0x3C8:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (map_version - 0x68EDC, (0x23E,)),
        (map_version - 0x6D4, (0x092, 0x347, 0x35A)),
        (map_version - 0x6D0, (0x074, 0x24F, 0x2E9, 0x2FC)),
        (map_version - 0x6CC, (0x0A1,)),
        (map_version - 0x6C8, (0x083,)),
        (map_version - 0x6C4, (0x0CE, 0x0D6, 0x0DF, 0x0E8, 0x0F1, 0x0FA, 0x103, 0x112,
                        0x124, 0x12C, 0x135, 0x13E, 0x153, 0x16B, 0x173, 0x17C,
                        0x185, 0x275, 0x28C)),
        (map_version - 0x6BC, (0x067, 0x20B)),
        (map_version - 0x6B8, (0x05F, 0x148, 0x15B, 0x202, 0x265, 0x284, 0x29C, 0x2AA,
                        0x2BC, 0x2C4, 0x2CD, 0x2D6, 0x2DF, 0x2F4, 0x30C, 0x31A,
                        0x32C, 0x334, 0x33D, 0x352, 0x36A, 0x378, 0x38A, 0x392,
                        0x39B, 0x3A7)),
        (map_version - 0x6B4, (0x0BF,)),
        (map_version - 0x6B0, (0x0B0,)),
        (map_version - 0x6AC, (0x055, 0x10D, 0x11A, 0x2A5, 0x2B2, 0x315, 0x322, 0x373,
                        0x380)),
        (map_version - 0x6A8, (0x037, 0x04D, 0x05A, 0x06C, 0x079, 0x088, 0x097, 0x0A6,
                        0x0B5, 0x0C4, 0x14E, 0x161, 0x27B, 0x292, 0x2EF, 0x302,
                        0x34D, 0x360)),
        (map_version - 0x67C, (0x214,)),
        (map_version - 0x65C, (0x21E,)),
        (map_version + 0x60, (0x19F,)),
        (map_version + 0x64, (0x19A,)),
        (map_version + 0x10E6, (0x244,)),
        (map_version + 0x10EC, (0x1CF, 0x22A, 0x236)),
    )
    targets = {offset: (2, value, 4) for value, offsets in operands for offset in offsets}
    targets[0x040] = (2, error, 2)
    targets[0x1B0] = (1, handler, 4)
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_serial_and_ipx_shutdown(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x489F
    map_version = layout[6]
    set_vector = IPX_INIT_LAYOUT[edition][3] - 0x3C8
    code = assemble(nasm, work, "game/serial_init_and_ipx_shutdown",
                    f"-DMAP_VERSION={map_version}", f"-DSET_INTERRUPT_VECTOR={set_vector}")
    label = f"{version}/{name} serial initialization and IPX shutdown"
    if len(code) != 0x243:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (map_version - 0x69C, (0x027, 0x17E)),
        (map_version - 0x698, (0x1F5,)),
        (map_version - 0x694, (0x079, 0x0AB)),
        (map_version - 0x690, (0x1EA,)),
        (map_version - 0x68C, (0x10C, 0x116, 0x12D)),
        (map_version - 0x680, (0x045,)),
        (map_version - 0x67C, (0x031,)),
        (map_version - 0x668, (0x1FB,)),
        (map_version - 0x660, (0x04F,)),
        (map_version - 0x65C, (0x03B,)),
        (map_version - 0x654, (0x006, 0x059)),
        (map_version - 0x650, (0x067, 0x08F, 0x0BA, 0x0C6, 0x0D2, 0x0E3, 0x0F4, 0x11E,
                        0x13A, 0x151, 0x160, 0x171, 0x1A6, 0x1B2, 0x1BE, 0x1C7,
                        0x1D3)),
        (map_version + 0x60, (0x22C,)),
        (map_version + 0x64, (0x226,)),
    )
    targets = {offset: (2, value, 4) for value, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_serial_shutdown(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    base = layout[0] + layout[3]
    map_version = layout[6]
    _, print_error, get_vector, set_vector, _ = IPX_INIT_LAYOUT[edition]
    read_port = print_error - 0x979
    code = assemble(nasm, work, "game/serial_shutdown",
                    f"-DMAP_VERSION={map_version}", f"-DSET_INTERRUPT_VECTOR={set_vector - 0x60B}",
                    f"-DREAD_PORT={read_port}")
    label = f"{version}/{name} serial shutdown"
    if len(code) != 0x10F:
        raise ValueError(f"{label}: wrong routine length")
    start = base + 0x4AE2
    compare(blob, data_at + start, code, label)
    operands = (
        (0x680, (0x05, 0x90, 0xB1)),
        (0x660, (0x0A,)),
        (0x507B8, (0x1C,)),
        (0x650, (0x28, 0x4E, 0x70, 0xA3, 0xE8, 0xF4)),
        (0x690, (0x3F, 0x5F, 0x80)),
        (0x688, (0x69,)),
        (0x678, (0x98,)),
        (0x69C, (0xCB,)),
    )
    targets = {offset: (2, map_version - distance, 4)
               for distance, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)

    port_io = assemble(nasm, work, "game/read_port")
    compare(blob, data_at + start + read_port, port_io, label)
    compare_fixups(pages, start + read_port, len(port_io), {}, label)

    start = base + 0x5C5F
    simulate = get_vector - (0x5C5F - 0x44D7) + 0x14B
    vectors = assemble(nasm, work, "game/restore_serial_vectors",
                       f"-DMAP_VERSION={map_version}", f"-DSIMULATE_INTERRUPT={simulate}",
                       f"-DINTERRUPT_REGISTERS={simulate - 0x1E}")
    label = f"{version}/{name} restore serial vectors"
    if len(vectors) != 0x7A:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, vectors, label)
    operands = {0x0D: 0x69C, 0x17: 0x6A4, 0x21: 0x66C,
                0x4B: 0x69C, 0x54: 0x670, 0x5D: 0x6A0}
    compare_fixups(pages, start, len(vectors),
                   {offset: (2, map_version - distance, 4)
                    for offset, distance in operands.items()}, label)
    return len(code) + len(port_io) + len(vectors)


COMMUNICATIONS_COPY_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x63E5,
    (RETAIL, "LTART000.DAT"): 0x63BD,
    (PATCH, "LAART000.DAT"): 0x63ED,
    (PATCH, "LTART000.DAT"): 0x63C2,
}


def verify_communications_send(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x4BF1
    map_version = layout[6]
    copy_bytes = COMMUNICATIONS_COPY_OFFSETS[edition]
    code = assemble(nasm, work, "game/ipx_and_serial_send",
                    f"-DMAP_VERSION={map_version}", f"-DCOPY_BYTES={copy_bytes}")
    label = f"{version}/{name} IPX and serial sending"
    if len(code) != 0x2F6:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (0x660, 4, (0x272, 0x282, 0x2A4, 0x2B6, 0x2D3, 0x2E3)),
        (0x678, 4, (0x27A, 0x295, 0x2AD, 0x2C8, 0x2DB)),
        (0x6A8, 4, (0x186, 0x19A, 0x1E5, 0x1F9)),
        (0x6AC, 4, (0x1AB, 0x1B9, 0x20A, 0x218)),
        (0x6BC, 4, (0x012, 0x041, 0x0F0, 0x0F9, 0x10B, 0x114, 0x11D, 0x126,
                       0x130, 0x13A, 0x15C, 0x16E, 0x177, 0x18C, 0x1A3, 0x1B1,
                       0x1C3, 0x1CC, 0x1D6, 0x1EB, 0x202, 0x210, 0x222, 0x22D,
                       0x23E, 0x249)),
        (0x6C8, 4, (0x02B, 0x051, 0x062, 0x079, 0x082, 0x08C, 0x095, 0x09E,
                       0x0A7, 0x0B1, 0x0BB, 0x0DE, 0x180, 0x194)),
        (0x6CC, 4, (0x1DF, 0x1F3)),
        (0x68EDC, 4, (0x0C9, 0x148)),
        (0xE250C, 2, (0x06A, 0x0D9)),
        (0xE256C, 2, (0x157,)),
    )
    targets = {offset: (2, map_version - distance, width)
               for distance, width, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_communications_interrupts(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x4EE7
    map_version = layout[6]
    restore_ds = RESTORE_DS_OFFSETS[edition] + 0x5FB - 0x4EE7
    read_port = IPX_INIT_LAYOUT[edition][1] - 0x979 + 0x4AE2 - 0x4EE7
    code = assemble(nasm, work, "game/communications_interrupts",
                    f"-DMAP_VERSION={map_version}", f"-DRESTORE_DS={restore_ds}",
                    f"-DREAD_PORT={read_port}")
    label = f"{version}/{name} IPX and serial interrupt handlers"
    if len(code) != 0x25C:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (-0x6D4, (0x08D,)),
        (-0x6D0, (0x01D,)),
        (-0x6C0, (0x085, 0x0B3, 0x0B8)),
        (-0x690, (0x12D, 0x156, 0x177)),
        (-0x68C, (0x10E, 0x21F)),
        (-0x688, (0x160,)),
        (-0x684, (0x11A, 0x120, 0x136)),
        (-0x680, (0x184, 0x1B6)),
        (-0x678, (0x19E,)),
        (-0x674, (0x053, 0x07A, 0x0A8, 0x1E5, 0x1F6)),
        (-0x664, (0x100, 0x241)),
        (-0x660, (0x18A,)),
        (-0x65C, (0x045, 0x06B, 0x095, 0x0C5, 0x1DC, 0x1ED, 0x210)),
        (-0x658, (0x039, 0x03F, 0x05B, 0x0BE, 0x0CF)),
        (-0x650, (0x0F1, 0x145, 0x167, 0x1A8, 0x1CF, 0x229)),
        (0x14, (0x010, 0x207)),
        (0x18, (0x201,)),
        (0x44, (0x016,)),
    )
    targets = {offset: (2, map_version + displacement, 4)
               for displacement, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_ipx_nodes(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x5143
    map_version = layout[6]
    copy_bytes = COMMUNICATIONS_COPY_OFFSETS[edition] - (0x5143 - 0x4BF1)
    code = assemble(nasm, work, "game/ipx_nodes",
                    f"-DMAP_VERSION={map_version}", f"-DCOPY_BYTES={copy_bytes}")
    label = f"{version}/{name} IPX node registration and removal"
    if len(code) != 0x2D3:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (-0xE288C, 2, (0x14B,)),
        (-0xE256C, 2, (0x229,)),
        (-0xE250C, 2, (0x1C6,)),
        (-0xE2502, 2, (0x1DC,)),
        (-0xE2501, 2, (0x1E2,)),
        (-0x68EDC, 4, (0x056, 0x08C, 0x0A5, 0x0C2, 0x24A, 0x25F)),
        (-0x68E14, 4, (0x02E, 0x0AD, 0x0CA, 0x288, 0x29F, 0x2AF, 0x2B6, 0x2C7)),
        (-0x689F4, 4, (0x01B, 0x03A, 0x063, 0x0DB, 0x26D)),
        (-0x6B4, 4, (0x10B, 0x113, 0x11D, 0x140, 0x17F, 0x187, 0x191, 0x1B4, 0x1F9,
                         0x21B)),
        (-0x6B0, 4, (0x0E6, 0x0EE, 0x0F7, 0x100, 0x124, 0x15A, 0x162, 0x16B, 0x174,
                         0x198, 0x1E7, 0x1FF)),
        (0x10E8, 4, (0x073, 0x07A, 0x27C)),
        (0x10EA, 4, (0x00A, 0x09C, 0x0D3, 0x275, 0x28E)),
        (0x10EE, 4, (0x0E1,)),
    )
    targets = {offset: (2, map_version + displacement, width)
               for displacement, width, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_dos_memory_and_interrupt(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x5416
    map_version = layout[6]
    _, print_error, get_vector, _, _ = IPX_INIT_LAYOUT[edition]
    registers = get_vector + 0x12D - (0x5416 - 0x44D7)
    fill_bytes = print_error - 0x2FB - (0x5416 - 0x44D7)
    code = assemble(nasm, work, "game/dos_memory_and_interrupt",
                    f"-DMAP_VERSION={map_version}", f"-DDPMI_REGISTERS={registers}",
                    f"-DFILL_BYTES={fill_bytes}")
    label = f"{version}/{name} DOS memory and real-mode interrupt"
    if len(code) != 0x10B:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = {
        0x5464: 0x1116, 0x5486: 0x1132, 0x548C: 0x1126, 0x5492: 0x112E,
        0x549B: 0x112A, 0x54A0: -0x6A8, 0x54AC: 0x111A, 0x54B8: 0x1116,
        0x54BE: -0x6AC, 0x54C4: 0x113A, 0x54CA: 0x1138, 0x54EC: 0x1116,
        0x54F9: 0x1116, 0x5515: 0x1132,
    }
    targets = {offset - 0x5416: (2, map_version + delta, 4)
               for offset, delta in operands.items()}
    compare_fixups(pages, start, len(code), targets, label)
    fill = assemble(nasm, work, "game/fill_bytes")
    label = f"{version}/{name} runtime byte fill"
    compare(blob, data_at + start + fill_bytes, fill, label)
    compare_fixups(pages, start + fill_bytes, len(fill), {}, label)
    return len(code) + len(fill)


def verify_game_packet_send(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    base = layout[0] + layout[3]
    map_version = layout[6]
    start = base + 0x5521
    _, print_error, _, set_vector, _ = IPX_INIT_LAYOUT[edition]
    disable = set_vector - 2 + 0x44D7 - 0x5521
    read_port = print_error - 0x979 + 0x4AE2 - 0x5521
    code = assemble(nasm, work, "game/send_game_packet",
                    f"-DMAP_VERSION={map_version}", f"-DDISABLE_INTERRUPTS={disable}",
                    f"-DREAD_PORT={read_port}")
    label = f"{version}/{name} game packet send"
    if len(code) != 0x19C:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (0x1092, (0x0F, 0x2E)),
        (-0x64C, (0x28, 0x44, 0x58, 0x154, 0x189, 0x192)),
        (-0x660, (0x3C, 0xA6, 0xB8, 0xE9)),
        (-0x678, (0xAF, 0xFA)),
        (-0x650, (0xCC, 0x102)),
        (-0x680, (0xE3, 0x112)),
        (-0x6BC, (0x12F,)),
        (-0x6CC, (0x141, 0x14E, 0x161)),
        (0x10EC, (0x147,)),
    )
    targets = {offset: (2, map_version + delta, 4)
               for delta, offsets in operands for offset in offsets}
    targets[0x4D] = (2, map_version - 0xE244C, 2)
    compare_fixups(pages, start, len(code), targets, label)

    checksum = assemble(nasm, work, "game/packet_checksum", f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} packet checksum"
    if len(checksum) != 0x44:
        raise ValueError(f"{label}: wrong routine length")
    start = base + 0x5B1C
    compare(blob, data_at + start, checksum, label)
    compare_fixups(pages, start, len(checksum), {0x2C: (2, map_version - 0xE234C, 2)}, label)
    return len(code) + len(checksum)


def verify_game_packet_receive(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x56BD
    map_version = layout[6]
    error, print_error, _, set_vector, _ = IPX_INIT_LAYOUT[edition]
    error += 0x1F
    disable = set_vector - 2 + 0x44D7 - 0x56BD
    read_port = print_error - 0x979 + 0x4AE2 - 0x56BD
    code = assemble(nasm, work, "game/receive_game_packet",
                    f"-DMAP_VERSION={map_version}", f"-DDISABLE_INTERRUPTS={disable}",
                    f"-DREAD_PORT={read_port}", f"-DSERIAL_ERROR_MESSAGE={error}")
    label = f"{version}/{name} game packet receive"
    if len(code) != 0x408:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (-0xE244C, 2, (0x0EC,)),
        (-0xE1F2E, 2, (0x245,)),
        (-0xE1F2D, 2, (0x23C,)),
        (-0xE1F2C, 2, (0x0A3, 0x0C0, 0x178, 0x1E4, 0x201)),
        (-0xE1F2B, 2, (0x227,)),
        (-0x698, 4, (0x080, 0x08B, 0x16B, 0x1A3, 0x1B4)),
        (-0x690, 4, (0x1BF, 0x276, 0x2A5)),
        (-0x688, 4, (0x1EC, 0x2BC, 0x38A, 0x391, 0x3A7)),
        (-0x680, 4, (0x117, 0x136, 0x156)),
        (-0x67C, 4, (0x03F, 0x2EF, 0x349, 0x3B9, 0x3D0, 0x3EA)),
        (-0x678, 4, (0x0FE, 0x108, 0x13E)),
        (-0x674, 4, (0x05A, 0x30A, 0x322, 0x35D, 0x376, 0x3C1)),
        (-0x668, 4, (0x1BA, 0x285, 0x2AE)),
        (-0x65C, 4, (0x045, 0x2F5)),
        (-0x650, 4, (0x11F, 0x146)),
        (-0x640, 4, (0x09D, 0x0AA, 0x0BA, 0x172, 0x17E, 0x184, 0x194, 0x1AE,
                         0x1D9, 0x234, 0x26B)),
        (0x1092, 4, (0x00E,)),
        (0x10EC, 4, (0x029, 0x3A0)),
    )
    targets = {offset: (2, map_version + delta, width)
               for delta, width, offsets in operands for offset in offsets}
    targets.update({offset: (2, error, 2) for offset in (0xD2, 0x291)})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_communications_setup(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    base = layout[0] + layout[3]
    map_version = layout[6]
    checksum = assemble(nasm, work, "game/init_packet_checksum", f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} checksum table initialization"
    if len(checksum) != 0x57:
        raise ValueError(f"{label}: wrong routine length")
    start = base + 0x5AC5
    compare(blob, data_at + start, checksum, label)
    compare_fixups(pages, start, len(checksum), {0x45: (2, map_version - 0xE234C, 2)}, label)

    start = base + 0x5B60
    get_vector = IPX_INIT_LAYOUT[edition][2]
    registers = get_vector + 0x12D - (0x5B60 - 0x44D7)
    handler = base + 0x4FC8
    vectors = assemble(nasm, work, "game/install_serial_vectors", f"-DMAP_VERSION={map_version}",
                       f"-DDPMI_REGISTERS={registers}", f"-DSERIAL_HANDLER={handler}")
    label = f"{version}/{name} serial vector installation"
    if len(vectors) != 0xFF:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, vectors, label)
    operands = {
        0x0F: 0x69C, 0x3E: 0x66C, 0x47: 0x6A4, 0x53: 0x69C,
        0x71: 0x670, 0x7D: 0x6A0, 0x8F: 0x69C, 0xCB: 0x69C,
    }
    targets = {offset: (2, map_version - distance, 4) for offset, distance in operands.items()}
    targets[0x99] = (1, handler, 4)
    compare_fixups(pages, start, len(vectors), targets, label)
    return len(checksum) + len(vectors)


def verify_serial_buffers(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x5CD9
    map_version = layout[6]
    ipx_error, print_error, _, _, _ = IPX_INIT_LAYOUT[edition]
    serial_error = ipx_error + 0x29
    print_error -= 0x5CD9 - 0x44D7
    template = ENGINE_DATA_LAYOUT[edition][0] + 0x221
    copy_bytes = COMMUNICATIONS_COPY_OFFSETS[edition] - (0x5CD9 - 0x4BF1)
    code = assemble(nasm, work, "game/prepare_serial_buffers",
                    f"-DMAP_VERSION={map_version}", f"-DALLOCATION_ERROR={serial_error}",
                    f"-DPRINT_ERROR={print_error}", f"-DSERIAL_TEMPLATE={template}",
                    f"-DCOPY_BYTES={copy_bytes}")
    label = f"{version}/{name} serial buffer initialization"
    if len(code) != 0xB1:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = {
        0x27: -0x674, 0x32: -0x678, 0x38: -0x67C, 0x40: -0x65C,
        0x48: -0x680, 0x50: -0x660, 0x58: -0x650, 0x60: -0x68C,
        0x68: -0x690, 0x70: -0x688, 0x78: 0x14, 0x80: 0x18,
        0x86: 0x44, 0x8E: 0x18, 0x93: 0x14,
    }
    targets = {offset: (2, map_version + delta, 4) for offset, delta in operands.items()}
    targets[0x14] = (2, serial_error, 2)
    targets[0x9E] = (2, template, 2)
    compare_fixups(pages, start, len(code), targets, label)
    copy = assemble(nasm, work, "game/copy_bytes")
    label = f"{version}/{name} runtime byte copy"
    compare(blob, data_at + start + copy_bytes, copy, label)
    compare_fixups(pages, start + copy_bytes, len(copy), {}, label)
    return len(code) + len(copy)


def verify_control_packets(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x5D8A
    map_version = layout[6]
    code = assemble(nasm, work, "game/control_packets", f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} multiplayer control packets"
    if len(code) != 0x175:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (0x1092, (0x5DBA, 0x5E75)),
        (0x10E6, (0x5DE3, 0x5E8D)),
        (0x10E8, (0x5DF1,)),
        (0x10EA, (0x5E26,)),
        (0x10EC, (0x5DDC, 0x5E14, 0x5E41, 0x5E86)),
        (0x10EE, (0x5DEA, 0x5E05, 0x5E96)),
        (-0x689F4, (0x5E3A, 0x5E52)),
        (-0x68E14, (0x5E5D,)),
    )
    targets = {offset - 0x5D8A: (2, map_version + delta, 4)
               for delta, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_vertical_bounds(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x5EFF
    map_version, _, count, sectors, sprites = layout[6:]
    queue = map_version - 0xD4D4C
    override = CLIP_HEIGHT_OVERRIDE[edition]
    code = assemble(nasm, work, "game/vertical_bounds",
                    f"-DMAP_VERSION={map_version}", f"-DSECTORS={sectors}", f"-DSPRITES={sprites}",
                    f"-DSECTOR_QUEUE={queue}", f"-DSECTOR_COUNT={count}",
                    f"-DHEIGHT_OVERRIDE={override}")
    label = f"{version}/{name} vertical collision bounds"
    if len(code) != 0x4C9:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (-0xD4D4C, (0x064, 0x087, 0x346, 0x377, 0x3C9)),
        (-0x649D4, (0x4A8,)),
        (-0x5E9D4, (0x460,)),
        (-0x506D4, (0x403, 0x417)),
        (-0x506D0, (0x42B, 0x43F)),
        (-0x506CC, (0x447, 0x47A)),
        (-0x506C8, (0x3EA,)),
        (-0x506C5, (0x46C,)),
        (-0x506C4, (0x458,)),
        (-0x286D4, (0x091,)),
        (-0x286D2, (0x098,)),
        (-0x286D0, (0x2B3,)),
        (-0x286CC, (0x046, 0x2BC, 0x38E)),
        (-0x286C4, (0x2E0,)),
        (-0x286C0, (0x04E, 0x2E9, 0x31D, 0x39D)),
        (-0x206D4, (0x0C0, 0x0D6)),
        (-0x206D0, (0x0C6, 0x0E0)),
        (-0x206CC, (0x0CD,)),
        (-0x206CA, (0x268, 0x285)),
        (-0x206C0, (0x0B3, 0x246, 0x2AA, 0x2D7, 0x30B, 0x33E, 0x361)),
        (0x2C, (0x317,)),
        (0x8A, (0x3D1,)),
        (0x10CA, (0x05D, 0x06B, 0x078, 0x335, 0x368, 0x388, 0x4B5)),
    )
    targets = {offset: (2, map_version + delta, 4)
               for delta, offsets in operands for offset in offsets}
    targets.update({offset: (2, override, 2) for offset in (0x297,)})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_view_window(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x63C8
    map_version, _, count, sectors, sprites = layout[6:]
    code = assemble(nasm, work, "game/view_window",
                    f"-DMAP_VERSION={map_version}", f"-DSECTOR_COUNT={count}",
                    f"-DSECTORS={sectors}", f"-DSPRITES={sprites}")
    label = f"{version}/{name} viewport setup and map tile caching"
    if len(code) != 0x260:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    walls = sectors + 0x8000
    operands = (
        (map_version - 0x7315C, (0x644F, 0x6463, 0x646D)),
        (map_version - 0x520, (0x6491,)), (map_version - 0x50C, (0x6497,)),
        (map_version - 0x51C, (0x649D,)), (map_version - 0x508, (0x64A3,)),
        (map_version - 0x528, (0x64AC, 0x64CF, 0x64F5, 0x6525, 0x6548)),
        (map_version - 0x510, (0x64C9,)), (map_version - 0x514, (0x64EA,)),
        (map_version - 0x524, (0x64F0,)), (map_version - 0x518, (0x6542,)),
        (map_version - 0x51CD4, (0x6515, 0x652D, 0x6560)),
        (map_version - 0x521D4, (0x651E, 0x6569)),
        (map_version - 0x6CEDC, (0x658F, 0x65AB, 0x65D7, 0x6611)),
        (sectors + 12, (0x6587,)), (sectors + 24, (0x65A3,)),
        (count, (0x65BB,)), (walls + 16, (0x65CF,)), (count - 2, (0x65E7,)),
        (sprites + 30, (0x65FE,)), (sprites + 16, (0x6609,)),
    )
    targets = {offset - 0x63C8: (2, value, 4)
               for value, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_wall_projection(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] + 0x6628
    map_version = layout[6]
    code = assemble(nasm, work, "game/project_wall_rows", f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} wall row projection"
    if len(code) != 0x762:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (0x510, (0x218, 0x22C, 0x31B, 0x32F, 0x4BA, 0x4CE, 0x5BC, 0x5D0,
                  0x6CB, 0x6DF)),
        (0x528, (0x182, 0x20C, 0x30F, 0x427, 0x4AE, 0x5B0, 0x6BF)),
        (0x530, (0x25E, 0x35F, 0x4FF, 0x602, 0x712)),
        (0x544, (0x015, 0x03E, 0x074, 0x145, 0x3EE)),
        (0x8D3DC, (0x158, 0x3FF)),
        (0x913DC, (0x15E, 0x170, 0x405)),
        (0x973DC, (0x164, 0x40D)),
        (0x9B3DC, (0x16A, 0x17A, 0x413, 0x41F)),
        (0xA3BDC, (0x048, 0x0AB, 0x2F2, 0x593, 0x6A2)),
        (0xA7BDC, (0x01F, 0x07E, 0x1D0, 0x473, 0x685)),
        (0xAFBDC, (0x0F8, 0x129, 0x2BA, 0x2CB, 0x346, 0x55B, 0x56C, 0x5E7,
                  0x6F6)),
        (0xB3BDC, (0x0E0, 0x111, 0x1C0, 0x249, 0x26B, 0x3A7, 0x463, 0x4EA,
                  0x50C, 0x648, 0x6FD, 0x71F)),
    )
    targets = {offset: (2, map_version - distance, 4)
               for distance, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


SPRITE_COLUMN_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0x1B21F,
    (RETAIL, "LTART000.DAT"): 0x1B1FE,
    (PATCH, "LAART000.DAT"): 0x1B24C,
    (PATCH, "LTART000.DAT"): 0x1B218,
}


def verify_sprite_rendering(blob, data_at, code_size, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] + 0x6D8A
    map_version = layout[6]
    code = assemble(nasm, work, "game/draw_projected_sprite",
                    f"-DMAP_VERSION={map_version}", f"-DDRAW_COLUMN={SPRITE_COLUMN_OFFSETS[edition]}")
    label = f"{version}/{name} projected sprite rendering"
    if len(code) != 0x57B:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (-0x6CEDC, (0x255, 0x269)),
        (-0x689D4, (0x035,)),
        (-0x609D4, (0x01E, 0x04E)),
        (-0x5E9D4, (0x026, 0x056)),
        (-0x521D4, (0x334,)),
        (-0x51CD4, (0x327,)),
        (-0x517D4, (0x0D1, 0x0EA)),
        (-0x5A8, (0x4B0,)),
        (-0x57C, (0x487,)),
        (-0x554, (0x51A,)),
        (-0x550, (0x524,)),
        (-0x54C, (0x52D,)),
        (-0x548, (0x532,)),
        (-0x520, (0x320,)),
        (-0x50C, (0x286,)),
        (-0x508, (0x28C,)),
        (0x108E, (0x273, 0x457)),
    )
    targets = {offset: (2, map_version + displacement, 4)
               for displacement, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    column_entry = start + SPRITE_COLUMN_OFFSETS[edition]
    column = assemble(nasm, work, "game/draw_sprite_column",
                      f"-DMAP_VERSION={map_version}", f"-DCOLUMN_ENTRY={column_entry}")
    label = f"{version}/{name} sprite texture column"
    if len(column) != 0x90 or column_entry + len(column) != code_size:
        raise ValueError(f"{label}: routine does not end at the code-object boundary")
    compare(blob, data_at + column_entry, column, label)
    targets = {
        0x03: (2, map_version - 0x554, 4), 0x25: (2, map_version - 0x54C, 4),
        0x31: (2, map_version - 0x548, 4), 0x3D: (2, map_version - 0x550, 4),
    }
    patches = {0x09: 0x85, 0x14: 0x62, 0x1F: 0x68, 0x2B: 0x5A, 0x37: 0x6E, 0x43: 0x7F}
    targets.update({source: (1, column_entry + operand, 4)
                    for source, operand in patches.items()})
    compare_fixups(pages, column_entry, len(column), targets, label)
    return len(code) + len(column)


TILE_OPEN_OFFSETS = {
    (RETAIL, "LAART000.DAT"): 0xF48B,
    (RETAIL, "LTART000.DAT"): 0xF462,
    (PATCH, "LAART000.DAT"): 0xF494,
    (PATCH, "LTART000.DAT"): 0xF468,
}


def verify_tile_helpers(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    base = layout[0] + layout[3]
    map_version = layout[6]
    animation = assemble(nasm, work, "game/tile_animation_offset",
                         f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} tile animation offset"
    if len(animation) != 0x90:
        raise ValueError(f"{label}: wrong routine length")
    start = base - 0x90
    compare(blob, data_at + start, animation, label)
    targets = {offset: (2, map_version - 0x689D4, 4) for offset in (0x0F, 0x23, 0x30)}
    targets[0x1B] = (2, map_version - 0x610, 4)
    compare_fixups(pages, start, len(animation), targets, label)

    open_file = TILE_OPEN_OFFSETS[edition]
    code = assemble(nasm, work, "game/load_tile",
                    f"-DMAP_VERSION={map_version}", f"-DOPEN_FILE={open_file}")
    label = f"{version}/{name} tile archive loading"
    if len(code) != 0x118:
        raise ValueError(f"{label}: wrong routine length")
    start = base - 0x41DC
    compare(blob, data_at + start, code, label)
    operands = (
        (0x8015C, (0x11, 0xFF)), (0x6CEDC, (0x1E, 0xF8)),
        (0x5C4, (0x2B, 0x31, 0x10F)), (0x6DEDC, (0x3B,)),
        (0x5C0, (0x47, 0x65)), (0x614, (0x53, 0xD4, 0xEA, 0x104)),
        (0x5D1, (0x7C,)), (0x5D2, (0x95,)), (0x5D3, (0xB8,)),
        (0x5D8, (0xC7,)), (0x7715C, (0xE5,)),
    )
    targets = {offset: (2, map_version - delta, 4)
               for delta, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(animation) + len(code)


def verify_tile_cache(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] - 0x4489
    map_version = layout[6]
    cache_base = ENGINE_DATA_LAYOUT[edition][0] + 0xC8
    code = assemble(nasm, work, "game/tile_cache",
                    f"-DMAP_VERSION={map_version}", f"-DCACHE_BASE={cache_base}")
    label = f"{version}/{name} tile cache allocation"
    if len(code) != 0x2AD:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (map_version - 0x72EDC, 4, (0x0A0, 0x0E9, 0x160, 0x1AA)),
        (map_version + 0x10, 4, (0x040, 0x07A, 0x0E1, 0x122, 0x1A3, 0x1C7)),
        (map_version + 0xC, 4, (0x03A, 0x085, 0x096, 0x0B4, 0x0C3, 0x0DB, 0x0FD, 0x13F,
                        0x156, 0x178)),
        (map_version - 0x6CEDC, 4, (0x021, 0x029, 0x0A7, 0x0F0, 0x10B, 0x167, 0x18A, 0x1B3,
                        0x1DE, 0x231, 0x2A4)),
        (cache_base, 2, (0x019, 0x1D6, 0x226)),
        (cache_base + 4, 2, (0x00E, 0x069, 0x212, 0x220)),
        (map_version - 0x7B15C, 4, (0x08E, 0x0CC, 0x148, 0x1BA)),
        (map_version + 0x8, 4, (0x046, 0x05C, 0x080, 0x117, 0x128, 0x130, 0x183, 0x19A)),
        (map_version - 0x8015C, 4, (0x063, 0x0D3, 0x112, 0x137, 0x191, 0x248)),
        (map_version - 0x7C15C, 4, (0x273, 0x298)),
        (map_version - 0x689D4, 4, (0x251,)),
        (map_version - 0x5E9D4, 4, (0x241,)),
        (map_version - 0x609D4, 4, (0x239,)),
    )
    targets = {offset: (2, value, width)
               for value, width, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


ART_RUNTIME_OFFSETS = {
    (RETAIL, "LAART000.DAT"): (0xECD5, 0xD131),
    (RETAIL, "LTART000.DAT"): (0xED14, 0xD130),
    (PATCH, "LAART000.DAT"): (0xECC2, 0xD11E),
    (PATCH, "LTART000.DAT"): (0xECFE, 0xD11A),
}


def verify_art_initialization(blob, data_at, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] - 0x40C4
    map_version = layout[6]
    cache_base = ENGINE_DATA_LAYOUT[edition][0] + 0xC8
    open_file = TILE_OPEN_OFFSETS[edition] - 0x118
    normalize, allocate = ART_RUNTIME_OFFSETS[edition]
    code = assemble(nasm, work, "game/initialize_art",
                    f"-DMAP_VERSION={map_version}", f"-DCACHE_BASE={cache_base}",
                    f"-DOPEN_FILE={open_file}", f"-DNORMALIZE_PATH={normalize}",
                    f"-DALLOCATE_BYTES={allocate}")
    label = f"{version}/{name} ART archive initialization"
    if len(code) != 0x2E7:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (cache_base, 2, (0x24A,)),
        (cache_base + 4, 2, (0x23B, 0x240, 0x254)),
        (cache_base + 8, 2, (0x05A, 0x202, 0x236)),
        (map_version - 0xD7994, 4, (0x122, 0x14F, 0x171, 0x17C, 0x197, 0x1BD, 0x1CA)),
        (map_version - 0xD7584, 4, (0x135, 0x149, 0x16B, 0x191, 0x1B7, 0x211)),
        (map_version - 0x8015C, 4, (0x015, 0x1F8)),
        (map_version - 0x7C15C, 4, (0x28B, 0x2BD)),
        (map_version - 0x7715C, 4, (0x1DE,)),
        (map_version - 0x6DEDC, 4, (0x1D5,)),
        (map_version - 0x689D4, 4, (0x04C, 0x1AA)),
        (map_version - 0x609D4, 4, (0x03B, 0x15E, 0x1E6, 0x274)),
        (map_version - 0x5E9D4, 4, (0x043, 0x184, 0x1EE, 0x2A3)),
        (map_version - 0x61C, 4, (0x060, 0x066, 0x221, 0x22B)),
        (map_version - 0x614, 4, (0x2D0,)),
        (map_version - 0x5D8, 4, (0x027, 0x0CF)),
        (map_version - 0x5D3, 4, (0x0C0,)),
        (map_version - 0x5D2, 4, (0x09D,)),
        (map_version - 0x5D1, 4, (0x084,)),
        (map_version - 0x5C0, 4, (0x2D6,)),
        (map_version + 0x4, 4, (0x0EC, 0x0FC)),
        (map_version + 0x1C, 4, (0x110,)),
    )
    targets = {offset: (2, value, width)
               for value, width, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_profile_report(blob, data_at, code_pages, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] - 0x40C4 + 0x2E7
    map_version = layout[6]
    engine_labels = ENGINE_DATA_LAYOUT[edition][0]
    row_format = IPX_INIT_LAYOUT[edition][0] - 0x96
    print_formatted = ART_RUNTIME_OFFSETS[edition][1] + 0x366 - 0x2E7
    code = assemble(nasm, work, "game/report_profile",
                    f"-DMAP_VERSION={map_version}", f"-DENGINE_LABELS={engine_labels}",
                    f"-DROW_FORMAT={row_format}", f"-DPRINT_FORMATTED={print_formatted}")
    label = f"{version}/{name} engine profiling report"
    if len(code) != 0x1F4:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    fields = {
        0x2F7: -0xD7174, 0x30C: 0x40, 0x31F: -0xD7174,
        0x39A: 0x44, 0x3A0: 0x44, 0x3B5: 0x40,
        0x461: 0x44, 0x46E: 0x40, 0x48D: 0x44,
    }
    targets = {offset - 0x2E7: (2, map_version + delta, 4) for offset, delta in fields.items()}
    strings = {0x388: 0, 0x3FA: 0x17, 0x417: 0x27, 0x43B: 0x29, 0x448: 0x2B, 0x4CA: 0x2D}
    targets.update({offset - 0x2E7: (2, row_format + delta, 2) for offset, delta in strings.items()})
    targets[0x34B - 0x2E7] = (2, engine_labels, 2)
    compare_fixups(pages, start, len(code), targets, label)

    formats = assemble(nasm, work, "game/profile_format_literals")
    start = code_pages * PAGE_SIZE + row_format
    compare(blob, data_at + start, formats, f"{label} format strings")
    compare_fixups(pages, start, len(formats), {}, label)
    return len(code) + len(formats)


def verify_timing_and_box_test(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x4DB
    map_version = layout[6]
    code = assemble(nasm, work, "game/timing_and_box_test", f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} timing reset and segment-box test"
    if len(code) != 0x16D:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    fields = {0x08: -0xD7174, 0x14: 0x40, 0x1A: 0x44,
              0x20: -0x610, 0x25: 0x18, 0x2C: 0x14}
    targets = {offset: (2, map_version + delta, 4) for offset, delta in fields.items()}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_screen_capture(blob, data_at, code_pages, pages, nasm, work, version, name):
    edition = version, name
    layout = MAP_LOAD_LAYOUT[edition]
    start = layout[0] + layout[3] - 0x40C4 + 0x648
    map_version = layout[6]
    mode = VGA_MODE_HEIGHT_OFFSETS[edition]
    filename = IPX_INIT_LAYOUT[edition][0] - 0x4C
    open_file = TILE_OPEN_OFFSETS[edition] - 0x118 - 0x648
    code = assemble(nasm, work, "game/screen_capture",
                    f"-DMAP_VERSION={map_version}", f"-DMODE_HEIGHT={mode}",
                    f"-DOPEN_FILE={open_file}", f"-DCAPTURE_NAME={filename}")
    label = f"{version}/{name} VGA pixel read and PCX capture"
    if len(code) != 0x4F1:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    operands = (
        (filename, 2, (0x0EC,)),
        (mode, 2, (0x01F, 0x14E, 0x1AC, 0x1B8, 0x1D9, 0x1E3, 0x213, 0x288,
                       0x2EF, 0x34C, 0x42F)),
        (mode + 0x9, 2, (0x203,)),
        (mode + 0x11, 2, (0x15A, 0x19E)),
        (mode + 0x12, 2, (0x162, 0x1A7)),
        (mode + 0x13, 2, (0x168, 0x1B3)),
        (mode + 0x14, 2, (0x171, 0x1C6)),
        (mode + 0x15, 2, (0x179, 0x1CE)),
        (mode + 0x16, 2, (0x17E, 0x1D4)),
        (mode + 0x17, 2, (0x184, 0x1DE)),
        (mode + 0x18, 2, (0x18B, 0x1F0)),
        (mode + 0x4B, 2, (0x191, 0x1F6)),
        (mode + 0x4C, 2, (0x196, 0x1FC)),
        (mode + 0x89, 2, (0x489,)),
        (map_version - 0x6EEDC, 4, (0x3A0, 0x3B0, 0x3DF, 0x3F3, 0x40B, 0x41C, 0x44E, 0x45E,
                       0x496, 0x4A6, 0x4CB)),
        (map_version - 0x5A8, 4, (0x23B,)),
        (map_version - 0x5A0, 4, (0x017,)),
        (map_version - 0x57C, 4, (0x22A,)),
        (map_version + 0x108E, 4, (0x221, 0x29B, 0x2FB, 0x35B)),
        (map_version + 0x10C8, 4, (0x0F7, 0x132, 0x3CE)),
    )
    targets = {offset: (2, value, width)
               for value, width, offsets in operands for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)

    template = assemble(nasm, work, "game/capture_filename_literal")
    start = code_pages * PAGE_SIZE + filename
    compare(blob, data_at + start, template, f"{label} filename")
    compare_fixups(pages, start, len(template), {}, label)
    return len(code) + len(template)


def verify_number_rendering(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x1119
    code = assemble(nasm, work, "game/draw_number",
                    "-DDRAW_ATLAS_TEXT=-0x262", "-DRESTORE_REGISTERS=-0xAD7")
    label = f"{version}/{name} decimal number rendering"
    if len(code) != 0x1D7:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    compare_fixups(pages, start, len(code), {}, label)
    return len(code)


# Translucency option byte and the low-level column drawer, relative to this routine.
WORLD_SPRITE_LAYOUT = {
    (RETAIL, "LAART000.DAT"): (0X1923, 0X23EBD),
    (RETAIL, "LTART000.DAT"): (0X18BF, 0X23E9C),
    (PATCH, "LAART000.DAT"): (0X39D3, 0X23EEA),
    (PATCH, "LTART000.DAT"): (0X3ABB, 0X23EB6),
}


ENGINE_HELPER_LAYOUTS = (
    json.loads((ROOT / "tools/lifecycle_layouts.json").read_text())
    + json.loads((ROOT / "tools/map_file_layouts.json").read_text())
    + json.loads((ROOT / "tools/palette_layouts.json").read_text())
    + json.loads((ROOT / "tools/hit_query_layouts.json").read_text())
    + json.loads((ROOT / "tools/video_backend_layouts.json").read_text())
    + json.loads((ROOT / "tools/driver_layouts.json").read_text())
    + json.loads((ROOT / "tools/mouse_driver_layouts.json").read_text())
    + json.loads((ROOT / "tools/fli_memory_layouts.json").read_text())
    + json.loads((ROOT / "tools/audio_backend_layouts.json").read_text())
    + json.loads((ROOT / "tools/runtime_frontend_layouts.json").read_text())
    + json.loads((ROOT / "tools/task_stream_layouts.json").read_text())
    + json.loads((ROOT / "tools/runtime_suffix_layouts.json").read_text())
    + json.loads((ROOT / "tools/handle_io_layouts.json").read_text())
    + json.loads((ROOT / "tools/heap_stream_layouts.json").read_text())
    + json.loads((ROOT / "tools/dos_runtime_layouts.json").read_text())
    + json.loads((ROOT / "tools/dma_voice_layouts.json").read_text())
    + json.loads((ROOT / "tools/math_music_layouts.json").read_text())
    + json.loads((ROOT / "tools/music_engine_layouts.json").read_text())
    + json.loads((ROOT / "tools/music_driver_tail_layouts.json").read_text())
    + json.loads((ROOT / "tools/voice_support_layouts.json").read_text())
    + json.loads((ROOT / "tools/runtime_platform_layouts.json").read_text())
    + json.loads((ROOT / "tools/fpu_emulator_layouts.json").read_text())
    + json.loads((ROOT / "tools/fpu_register_layouts.json").read_text())
    + json.loads((ROOT / "tools/runtime_final_layouts.json").read_text())
    + json.loads((ROOT / "tools/shared_audio_layouts.json").read_text())
    + json.loads((ROOT / "tools/boot_variant_layouts.json").read_text())
    + json.loads((ROOT / "tools/campaign_logic_layouts.json").read_text())
    + json.loads((ROOT / "tools/initialized_literal_layouts.json").read_text())
    + json.loads((ROOT / "tools/scanner_helper_layouts.json").read_text())
)


def verify_engine_helpers(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    total = 0
    for block in ENGINE_HELPER_LAYOUTS:
        edition = next(item for item in block["editions"]
                       if (item["version"], item["name"]) == (version, name))
        start = (layout[0] + layout[3] - 0x40C4 + block["offset"]
                 + edition.get("offset_delta", 0))
        symbols = dict(edition["calls"], CODE_BASE=start)
        symbols.update(edition.get("defines", {}))
        targets = {}
        for field in edition.get("fields", block["fields"]):
            symbol, target, width = field["symbol"], field["target"], field["width"]
            if field["delta"] is None:
                address = edition["values"][symbol]
            else:
                address = (start if target == 1 else layout[6]) + field["delta"]
            symbols[symbol] = address
            target, width = edition["types"].get(symbol, (target, width))
            targets.update({offset: (target, address, width) for offset in field["sites"]})
        code = assemble(nasm, work, "game/" + block["source"],
                        *(f"-D{symbol}={value}" for symbol, value in symbols.items()))
        label = f"{version}/{name} {block['source'].replace('_', ' ')}"
        if len(code) != edition.get("size", block["size"]):
            raise ValueError(f"{label}: wrong routine length")
        compare(blob, data_at + start, code, label)
        compare_fixups(pages, start, len(code), targets, label)
        total += len(code)
    return total


DISPLAY_LAYOUTS = {
    (entry["version"], entry["name"]): entry
    for entry in json.loads((ROOT / "tools/display_layouts.json").read_text())
}


def verify_display_init(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 - 0xCD6
    map_version = layout[6]
    edition = DISPLAY_LAYOUTS[version, name]
    fields = (
        ("VIEW_LEFT", map_version - 0X520, 2, 4, (0X41,)),
        ("VIEW_TOP", map_version - 0X50C, 2, 4, (0X47,)),
        ("VIEW_RIGHT", map_version - 0X51C, 2, 4, (0X4D,)),
        ("VIEW_BOTTOM", map_version - 0X508, 2, 4, (0X57,)),
        ("VIEW_WIDTH", map_version - 0X528, 2, 4, (0X61,)),
        ("VIEW_SCALE", map_version - 0X510, 2, 4, (0X70,)),
        ("VIEW_HEIGHT", map_version - 0X514, 2, 4, (0X76,)),
        ("VIEW_SCALE_REMAINDER", map_version - 0X524, 2, 4, (0X7C,)),
        ("FRAMEBUFFER_X_OFFSET", map_version - 0X518, 2, 4, (0X82,)),
        ("STATE_EC5E4", map_version + 0X1114, 2, 4, (0X88,)),
        ("STATE_EB4F8", map_version + 0X28, 2, 4, (0X91,)),
        ("STATE_EC5DC", map_version + 0X110C, 2, 4, (0X99,)),
        ("PICK_X", map_version - 0X5BC, 2, 4, (0X9F,)),
        ("PICK_Y", map_version - 0X5B8, 2, 4, (0XA9,)),
        ("PICK_ACTIVE", map_version + 0X10B8, 2, 4, (0XB6,)),
        ("PICK_TYPE", map_version + 0X10BE, 2, 4, (0XBD,)),
        ("ANIMATION_COUNT", map_version + 0X20, 2, 4, (0XC7,)),
        ("CACHE_SIZE", map_version + 0X2C, 2, 4, (0XCD,)),
        ("PALETTE_TABLES", map_version - 0XD4324, 2, 4, (0XDF,)),
        ("TILE_CACHE", map_version - 0X6CEDC, 2, 4, (0XEA,)),
        ("SPRITE_VISIBILITY", map_version - 0X68DF4, 2, 4, (0XFB,)),
        ("WALL_VISIBILITY", map_version - 0X68BF4, 2, 4, (0X109,)),
        ("MARK_SPRITES", map_version + 0X1113, 2, 4, (0X11A,)),
        ("STATE_19D4", edition["values"]["STATE_19D4"], 2, 2, (0X121, 0X294)),
        ("STATE_EC562", map_version + 0X1092, 2, 4, (0X12A, 0X133, 0X2F0, 0X341, 0X446)),
        ("INPUT_DEVICE", map_version + 0X1091, 2, 4, (0X139, 0X142, 0X169)),
        ("STATE_EC5A2", map_version + 0X10D2, 2, 4, (0X14F,)),
        ("STATE_EC5A0", map_version + 0X10D0, 2, 4, (0X156,)),
        ("STATE_EC59E", map_version + 0X10CE, 2, 4, (0X15E,)),
        ("INPUT_DEVICE_READY", map_version + 0X10F2, 2, 4, (0X164, 0X18F, 0X1A8)),
        ("VIEW_UPPER_CLIP", map_version - 0X51CD4, 2, 4, (0X1BA,)),
        ("VIEW_LOWER_CLIP", map_version - 0X521D4, 2, 4, (0X1C1,)),
        ("SPAN_START_X", map_version - 0XD494C, 2, 4, (0X1D8,)),
        ("STATE_EB522", map_version + 0X52, 2, 4, (0X1EF,)),
        ("STATE_EB51E", map_version + 0X4E, 2, 4, (0X1F4,)),
        ("CODE_1ABE6", start + 0X5395, 1, 4, (0X202,)),
        ("STATE_EB528", map_version + 0X58, 2, 4, (0X21D,)),
        ("STATE_EB524", map_version + 0X54, 2, 4, (0X222,)),
        ("CODE_101B0", start - 0X56A1, 1, 4, (0X233,)),
        ("STATE_EAE94", map_version - 0X63C, 2, 4, (0X245,)),
        ("STATE_EB52E", map_version + 0X5E, 2, 4, (0X256,)),
        ("STATE_EB52A", map_version + 0X5A, 2, 4, (0X25B,)),
        ("CODE_F460", start - 0X63F1, 1, 2, (0X267,)),
        ("STATE_EC5B8", map_version + 0X10E8, 2, 4, (0X2A4, 0X3F5)),
        ("STATE_EAE48", map_version - 0X688, 2, 4, (0X2AE,)),
        ("STATE_EAE84", map_version - 0X64C, 2, 4, (0X2B7,)),
        ("STATE_EC5BA", map_version + 0X10EA, 2, 4, (0X2BE, 0X315, 0X3C4)),
        ("STATE_82ADC", map_version - 0X689F4, 2, 4, (0X2CF, 0X31C, 0X3CB)),
        ("STATE_825F4", map_version - 0X68EDC, 2, 4, (0X2E4, 0X30E, 0X3B1)),
        ("STATE_EC5BC", map_version + 0X10EC, 2, 4, (0X2FD,)),
        ("STATE_EC5B6", map_version + 0X10E6, 2, 4, (0X305,)),
        ("STATE_826BC", map_version - 0X68E14, 2, 4, (0X323, 0X3D2)),
        ("STATE_EAE7C", map_version - 0X654, 2, 4, (0X346,)),
        ("STATE_EC563", map_version + 0X1093, 2, 4, (0X34C,)),
        ("MODE_SETUP_TABLE", start + 0X3, 1, 4, (0X35D,)),
        ("STATE_EAE3C", map_version - 0X694, 2, 4, (0X363, 0X36F, 0X37B, 0X387, 0X393, 0X39F)),
        ("STATE_825F6", map_version - 0X68EDA, 2, 4, (0X3BD,)),
        ("STATE_82ADE", map_version - 0X689F2, 2, 4, (0X3D9,)),
        ("STATE_826BE", map_version - 0X68E12, 2, 4, (0X3E0,)),
        ("STATE_EAE78", map_version - 0X658, 2, 4, (0X3E9,)),
        ("STATE_EAE90", map_version - 0X640, 2, 4, (0X3EE,)),
        ("SHADE_SHIFT", map_version + 0X1115, 2, 4, (0X400,)),
        ("STATE_EC598", map_version + 0X10C8, 2, 4, (0X40A,)),
        ("STATE_9ACFC", map_version - 0X507D4, 2, 4, (0X40F,)),
        ("DISPLAY_BANK", map_version - 0X57C, 2, 4, (0X420, 0X496, 0X4C6, 0X4E5, 0X4F5, 0X50F, 0X51F)),
        ("DRAW_MODE", map_version + 0X108E, 2, 4, (0X42B, 0X537, 0X542)),
        ("MODE_RESET_TABLE", start + 0X1B, 1, 4, (0X440,)),
        ("STATE_631", edition["values"]["STATE_631"], 2, 2, (0X460,)),
        ("STATE_647", edition["values"]["STATE_647"], 2, 2, (0X472,)),
        ("FRAMEBUFFER", map_version - 0X5A8, 2, 4, (0X487, 0X4A6, 0X4BC, 0X4D9, 0X505, 0X52C)),
        ("STATE_177F4", map_version - 0XD3CDC, 2, 4, (0X4A0, 0X530)),
        ("STATE_EAF3C", map_version - 0X594, 2, 4, (0X53C,)),
        ("STATE_1916", edition["values"]["STATE_1916"], 2, 2, (0X549,)),
        ("STATE_EAF38", map_version - 0X598, 2, 4, (0X553,)),
        ("STATE_EAF34", map_version - 0X59C, 2, 4, (0X55D,)),
        ("TABLE_TARGET_0", start + 0X361, 1, 4, (0X03,)),
        ("TABLE_TARGET_1", start + 0X36D, 1, 4, (0X07,)),
        ("TABLE_TARGET_2", start + 0X379, 1, 4, (0X0B,)),
        ("TABLE_TARGET_3", start + 0X385, 1, 4, (0X0F,)),
        ("TABLE_TARGET_4", start + 0X391, 1, 4, (0X13,)),
        ("TABLE_TARGET_5", start + 0X39D, 1, 4, (0X17,)),
        ("TABLE_TARGET_6", start + 0X485, 1, 4, (0X1B,)),
        ("TABLE_TARGET_7", start + 0X49F, 1, 4, (0X1F,)),
        ("TABLE_TARGET_8", start + 0X4BA, 1, 4, (0X23,)),
        ("TABLE_TARGET_9", start + 0X4D7, 1, 4, (0X27,)),
        ("TABLE_TARGET_10", start + 0X503, 1, 4, (0X2B,)),
        ("TABLE_TARGET_11", start + 0X52A, 1, 4, (0X2F,)),
        ("TABLE_TARGET_12", start + 0X52A, 1, 4, (0X33,)),
    )
    symbols = {symbol: address for symbol, address, _, _, _ in fields}
    symbols.update(edition["calls"], CODE_BASE=start)
    code = assemble(nasm, work, "game/engine_display_init",
                    *(f"-D{symbol}={value}" for symbol, value in symbols.items()))
    label = f"{version}/{name} engine and display initialization"
    if len(code) != 0x56A:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {}
    for symbol, address, target, width, offsets in fields:
        target, width = edition["types"].get(symbol, (target, width))
        targets.update({offset: (target, address, width) for offset in offsets})
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_translucent_pass(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 - 0X1BFF
    map_version = layout[6]
    fields = (
        ("CLIP_LOWER_Y", map_version - 0XC38DC, 2, 4, (0X9F, 0XE3)),
        ("CLIP_UPPER_Y", map_version - 0XC33DC, 2, 4, (0X98, 0XDC)),
        ("TILE_WIDTHS", map_version - 0X609D4, 2, 4, (0X14,)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, 2, 4, (0X22,)),
        ("VIEW_LEFT", map_version - 0X518, 2, 4, (0X3C, 0X5B)),
        ("DRAW_MODE", map_version + 0X108E, 2, 4, (0X2F,)),
        ("TEXTURE_TILE", map_version + 0X10DE, 2, 4, (0X0B,)),
    )
    code = assemble(nasm, work, "game/draw_translucent_pass",
                    "-DDRAW_TRANSLUCENT_COLUMN=0xD03",
                    *(f"-D{symbol}={address}" for symbol, address, _, _, _ in fields))
    label = f"{version}/{name} translucent pass"
    if len(code) != 0XFE:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (target, address, width)
               for _, address, target, width, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_translucent_column(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 - 0XEFC
    map_version = layout[6]
    draw_column = WORLD_SPRITE_LAYOUT[version, name][1] + 0x2BE7
    translucency_enabled = WORLD_SPRITE_LAYOUT[version, name][0]
    fields = (
        ("TRANSLUCENCY_ENABLED", translucency_enabled, 2, 2, (0X1C3,)),
        ("PALETTE_TABLES", map_version - 0XD4324, 2, 4, (0XE6,)),
        ("CLIP_LOWER_Y", map_version - 0XC38DC, 2, 4, (0X6A, 0X73)),
        ("CLIP_UPPER_Y", map_version - 0XC33DC, 2, 4, (0X4D, 0X56)),
        ("COLUMN_DEPTH", map_version - 0XB9ADC, 2, 4, (0X24, 0X8E)),
        ("SCAN_FLOOR_Y", map_version - 0XB95DC, 2, 4, (0X3D,)),
        ("SCAN_CEILING_Y", map_version - 0XB90DC, 2, 4, (0X32,)),
        ("TILE_CACHE", map_version - 0X6CEDC, 2, 4, (0X155, 0X16D)),
        ("TILE_WIDTHS", map_version - 0X609D4, 2, 4, (0X138,)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, 2, 4, (0X14B,)),
        ("FRAMEBUFFER", map_version - 0X5A8, 2, 4, (0X1B5,)),
        ("DISPLAY_BANK", map_version - 0X57C, 2, 4, (0X198,)),
        ("TEXTURE_Z_OFFSET", map_version - 0X56C, 2, 4, (0X117,)),
        ("TEXTURE_X_PAN", map_version - 0X53C, 2, 4, (0X129,)),
        ("TEXTURE_Y_PAN", map_version - 0X538, 2, 4, (0XD9,)),
        ("VIEW_PITCH", map_version - 0X530, 2, 4, (0X10D,)),
        ("VIEW_WIDTH", map_version - 0X528, 2, 4, (0X15,)),
        ("VIEW_LEFT", map_version - 0X518, 2, 4, (0X182, 0X1BB)),
        ("TEXTURE_COLUMN", map_version - 0X504, 2, 4, (0X120,)),
        ("DRAW_MODE", map_version + 0X108E, 2, 4, (0X179,)),
        ("TEXTURE_V_SHIFT", map_version + 0X10DC, 2, 4, (0XFD, 0X1DC, 0X20A)),
        ("TEXTURE_TILE", map_version + 0X10DE, 2, 4, (0X130, 0X166)),
        ("SHADE_COUNT", map_version + 0X10F0, 2, 4, (0XCC,)),
        ("TEXTURE_PALETTE", map_version + 0X1110, 2, 4, (0XBC,)),
        ("TEXTURE_V_STEP", map_version + 0X1112, 2, 4, (0XF3,)),
        ("SHADE_SHIFT", map_version + 0X1115, 2, 4, (0XB0,)),
    )
    code = assemble(nasm, work, "game/draw_translucent_column",
                    "-DLOAD_TILE=0xDE4", "-DSHARED_RETURN=-0x2E9B", f"-DDRAW_MASKED_COLUMN={draw_column}", f"-DDRAW_TRANSLUCENT_TEXTURE_COLUMN={draw_column + 0x37}",
                    *(f"-D{symbol}={address}" for symbol, address, _, _, _ in fields))
    label = f"{version}/{name} translucent column"
    if len(code) != 0X226:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (target, address, width)
               for _, address, target, width, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_masked_columns(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + -0x2636
    map_version = layout[6]
    draw_column = WORLD_SPRITE_LAYOUT[version, name][1] + 0x4321
    fields = (
        ("PALETTE_TABLES", map_version - 0XD4324, (0X2EA, 0X96A)),
        ("CLIP_LOWER_Y", map_version - 0XC38DC, (0X1BD, 0X246, 0X8FA)),
        ("CLIP_UPPER_Y", map_version - 0XC33DC, (0X1B6, 0X21E, 0X8E4)),
        ("TILE_SIZE_BITS", map_version - 0X7C15C, (0X144, 0X176, 0X389, 0X7F9)),
        ("TILE_CACHE", map_version - 0X6CEDC, (0X79, 0X39C, 0X80C)),
        ("TILE_WIDTHS", map_version - 0X609D4, (0X19, 0X156, 0X341, 0X359, 0X7C9, 0X9BF)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, (0X23, 0X188, 0X375, 0X7E5)),
        ("FRAMEBUFFER", map_version - 0X5A8, (0X52E, 0X60B, 0X6D1, 0X870)),
        ("DISPLAY_BANK", map_version - 0X57C, (0X505, 0X5DA, 0X6AB, 0X851)),
        ("TEXTURE_Z_OFFSET", map_version - 0X56C, (0X3BF, 0X822)),
        ("TEXTURE_X_PAN", map_version - 0X53C, (0X328, 0X9A2)),
        ("TEXTURE_Y_PAN", map_version - 0X538, (0X2E0, 0X960)),
        ("VIEW_PITCH", map_version - 0X530, (0X3B3, 0X816)),
        ("VIEW_WIDTH", map_version - 0X528, (0X98,)),
        ("VIEW_LEFT", map_version - 0X518, (0XCA, 0X4EA, 0X534, 0X5BE, 0X611, 0X69A, 0X6D7, 0X838, 0X876)),
        ("DRAW_MODE", map_version + 0X108E, (0XA9, 0X4DA, 0X5AE, 0X68A, 0X828, 0X9D1)),
        ("TEXTURE_V_SHIFT", map_version + 0X10DC, (0X308, 0X55E, 0X63E, 0X6F8, 0X779, 0X88B, 0X981)),
        ("TEXTURE_TILE", map_version + 0X10DE, (0X10, 0X72, 0X13E, 0X16E, 0X339, 0X351, 0X36D, 0X381, 0X395, 0X7C1, 0X7DD, 0X7F1, 0X805, 0X9B7)),
        ("SHADE_COUNT", map_version + 0X10F0, (0X2D3, 0X953)),
        ("TEXTURE_PALETTE", map_version + 0X1110, (0X2C4, 0X944)),
        ("TEXTURE_V_STEP", map_version + 0X1112, (0X2FC, 0X977)),
        ("SHADE_SHIFT", map_version + 0X1115, (0X2B6, 0X938)),
    )
    code = assemble(nasm, work, "game/draw_masked_columns",
                    "-DLOAD_TILE=0x251E", "-DSHARED_RETURN=-0xC",
                    f"-DDRAW_SPRITE_COLUMN={draw_column}",
                    f"-DDRAW_FOUR_COLUMNS={draw_column + 0x195}",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} masked texture column drawing"
    if len(code) != 0xA37:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_wall_columns(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + -0x3127
    map_version = layout[6]
    draw_column = WORLD_SPRITE_LAYOUT[version, name][1] + 0x4E12
    fields = (
        ("PALETTE_TABLES", map_version - 0XD4324, (0X31A, 0XA14)),
        ("CLIP_LOWER_Y", map_version - 0XC38DC, (0X1F3, 0X27A, 0X9A2)),
        ("CLIP_UPPER_Y", map_version - 0XC33DC, (0X1EC, 0X252, 0X98C)),
        ("TILE_SIZE_BITS", map_version - 0X7C15C, (0X17A, 0X1AC, 0X3BB, 0X87F)),
        ("TILE_CACHE", map_version - 0X6CEDC, (0X89, 0X3CE, 0X892)),
        ("TILE_WIDTHS", map_version - 0X609D4, (0X19, 0X18C, 0X373, 0X38B, 0X84F, 0XA6D)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, (0X27, 0X1BE, 0X3A7, 0X86B)),
        ("DEBUG_STEP_KEY", map_version - 0X507C6, (0XAA, 0XB5)),
        ("DEBUG_DRAW_MODE", map_version - 0X507AB, (0XA1,)),
        ("PROFILE_INDEX", map_version - 0X5C4, (0X97, 0X57F, 0X5C4, 0X670, 0X6BD, 0X74A, 0X796, 0X7D0, 0X812, 0X915, 0X945, 0XADD)),
        ("FRAMEBUFFER", map_version - 0X5A8, (0X56A, 0X65B, 0X735, 0X900)),
        ("DISPLAY_BANK", map_version - 0X57C, (0X539, 0X62A, 0X70F, 0X8D8)),
        ("TEXTURE_Z_OFFSET", map_version - 0X56C, (0X3F2, 0X8AB)),
        ("TEXTURE_X_PAN", map_version - 0X53C, (0X35A, 0XA50)),
        ("TEXTURE_Y_PAN", map_version - 0X538, (0X310, 0XA0A)),
        ("VIEW_PITCH", map_version - 0X530, (0X3E3, 0X8A0)),
        ("VIEW_WIDTH", map_version - 0X528, (0XCC,)),
        ("VIEW_LEFT", map_version - 0X518, (0XFE, 0X51D, 0X570, 0X60E, 0X661, 0X6FE, 0X73B, 0X8C3, 0X906)),
        ("DRAW_MODE", map_version + 0X108E, (0XDD, 0X50D, 0X5FE, 0X6EE, 0X8B3, 0XA7F)),
        ("TEXTURE_V_SHIFT", map_version + 0X10DC, (0X32C, 0X5A4, 0X698, 0X766, 0X7F6, 0X927, 0XA21)),
        ("TEXTURE_TILE", map_version + 0X10DE, (0X10, 0X82, 0X174, 0X1A4, 0X36B, 0X383, 0X39F, 0X3B3, 0X3C7, 0X847, 0X863, 0X877, 0X88B, 0XA65)),
        ("SHADE_COUNT", map_version + 0X10F0, (0X303, 0X9FD)),
        ("TEXTURE_PALETTE", map_version + 0X1110, (0X2F4, 0X9EE)),
        ("TEXTURE_V_STEP", map_version + 0X1112, (0X334, 0XA29)),
        ("SHADE_SHIFT", map_version + 0X1115, (0X2E8, 0X9E2)),
    )
    code = assemble(nasm, work, "game/draw_wall_columns",
                    "-DLOAD_TILE=0x300F",
                    f"-DDRAW_WALL_COLUMN={draw_column - 0x3C}",
                    f"-DDRAW_FOUR_WALL_COLUMNS={draw_column + 0x72}",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} solid wall column drawing"
    if len(code) != 0xAF1:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_height_column(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x2D70
    map_version = layout[6]
    fields = (
        ("PALETTE_TABLES", map_version - 0XD4324, (0X62D, 0X764)),
        ("CLIP_LOWER_Y", map_version - 0XC38DC, (0X31, 0XD0, 0X117, 0X50E, 0X7DD)),
        ("CLIP_UPPER_Y", map_version - 0XC33DC, (0X2A, 0X4FB)),
        ("TILE_CACHE", map_version - 0X6CEDC, (0X540, 0X55E, 0X57C, 0X58E)),
        ("SECTOR_FLOOR_SHADE", map_version - 0X286C1, (0X48D,)),
        ("SECTOR_FLOOR_Z", map_version - 0X286C0, (0X598,)),
        ("SECTOR_FLOOR_TILE", map_version - 0X286BC, (0X539, 0X575)),
        ("SECTOR_HEIGHT_TILE", map_version - 0X286BA, (0X557, 0X587)),
        ("FRAMEBUFFER", map_version - 0X5A8, (0X128,)),
        ("DISPLAY_BANK", map_version - 0X57C, (0XDF,)),
        ("VIEW_SINE", map_version - 0X564, (0X17B, 0X1AA, 0X1E5, 0X20B)),
        ("VIEW_COSINE", map_version - 0X560, (0X16E, 0X1A3, 0X1D8, 0X204)),
        ("VIEW_Y", map_version - 0X55C, (0X1B5, 0X3AE, 0X3CC, 0X41D)),
        ("VIEW_Z", map_version - 0X558, (0X59E,)),
        ("TILE_PALETTE", map_version - 0X538, (0X61E, 0X755)),
        ("VIEW_PITCH", map_version - 0X530, (0X501, 0X514, 0X7D2)),
        ("VIEW_X", map_version - 0X52C, (0X18F, 0X306, 0X324, 0X377)),
        ("VIEW_WIDTH", map_version - 0X528, (0X5D, 0X144, 0X159, 0X356, 0X3FE, 0X4D4)),
        ("VIEW_LEFT", map_version - 0X518, (0XC7, 0XF3, 0X12E)),
        ("VIEW_HEIGHT", map_version - 0X514, (0X362, 0X40A, 0X4E0)),
        ("VIEW_SCALE", map_version - 0X510, (0X69, 0X7F)),
        ("DRAW_MODE", map_version + 0X108E, (0XBA,)),
        ("SHADE_COUNT", map_version + 0X10F0, (0X4BA, 0X4C1)),
        ("SHADE_SHIFT", map_version + 0X1115, (0X495,)),
    )
    code = assemble(nasm, work, "game/draw_height_column",
                    "-DLOAD_TILE=-0x2E88",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} height-mapped floor column rendering"
    if len(code) != 0x7E8:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_clipped_tile(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x28B7
    map_version = layout[6]
    draw_column = WORLD_SPRITE_LAYOUT[version, name][1] - 0xBCC
    fields = (
        ("PALETTE_TABLES", map_version - 0XD4324, (0X54,)),
        ("TILE_CACHE", map_version - 0X6CEDC, (0X64, 0X76)),
        ("TILE_WIDTHS", map_version - 0X609D4, (0X12, 0X84)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, (0X20, 0X8C)),
        ("FRAMEBUFFER", map_version - 0X5A8, (0X3FD,)),
        ("DISPLAY_BANK", map_version - 0X57C, (0X31B, 0X324, 0X343, 0X365)),
        ("TILE_PALETTE", map_version - 0X538, (0X47,)),
        ("DRAW_MODE", map_version + 0X108E, (0X19D, 0X1B9, 0X313, 0X330, 0X352, 0X38B, 0X3AC)),
        ("SHADE_COUNT", map_version + 0X10F0, (0X38, 0X40)),
    )
    code = assemble(nasm, work, "game/draw_clipped_tile",
                    "-DLOAD_TILE=-0x29CF", "-DRESTORE_REGISTERS=-0x1A06",
                    f"-DDRAW_SPRITE_COLUMN={draw_column}",
                    f"-DDRAW_FOUR_COLUMNS={draw_column + 0x195}",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} clipped tile rendering"
    if len(code) != 0x4B9:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_screen_tile(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x24D3
    map_version = layout[6]
    draw_column = WORLD_SPRITE_LAYOUT[version, name][1] - 0x7E8
    fields = (
        ("PALETTE_TABLES", map_version - 0XD4324, (0X54,)),
        ("TILE_CACHE", map_version - 0X6CEDC, (0X64, 0X7A)),
        ("TILE_ANIMATION", map_version - 0X689D4, (0XAF, 0XCB)),
        ("TILE_WIDTHS", map_version - 0X609D4, (0X12, 0X86)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, (0X20, 0X92)),
        ("VIEW_LOWER_CLIP", map_version - 0X521D4, (0X304,)),
        ("VIEW_UPPER_CLIP", map_version - 0X51CD4, (0X2EB,)),
        ("FRAMEBUFFER", map_version - 0X5A8, (0X380,)),
        ("DISPLAY_BANK", map_version - 0X57C, (0X34A,)),
        ("TILE_PALETTE", map_version - 0X538, (0X47,)),
        ("VIEW_WIDTH", map_version - 0X528, (0XF8, 0X17F, 0X2A4)),
        ("VIEW_LEFT", map_version - 0X520, (0X104, 0X1EB, 0X2E4, 0X2FD)),
        ("VIEW_RIGHT", map_version - 0X51C, (0X10A, 0X1FB)),
        ("VIEW_HEIGHT", map_version - 0X514, (0X265, 0X2B4)),
        ("VIEW_SCALE", map_version - 0X510, (0X113, 0X141, 0X18B, 0X1A5)),
        ("VIEW_TOP", map_version - 0X50C, (0X132, 0X15F, 0X242)),
        ("VIEW_BOTTOM", map_version - 0X508, (0X138, 0X165, 0X248)),
        ("DRAW_MODE", map_version + 0X108E, (0X332,)),
        ("SHADE_COUNT", map_version + 0X10F0, (0X38, 0X40)),
    )
    code = assemble(nasm, work, "game/draw_screen_tile",
                    "-DLOAD_TILE=-0x25EB", "-DRESTORE_REGISTERS=-0x1E91",
                    f"-DDRAW_SPRITE_COLUMN={draw_column}",
                    f"-DDRAW_TRANSLUCENT_SPRITE_COLUMN={draw_column + 0x37}",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} screen tile rendering"
    if len(code) != 0x3E4:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_world_sprite(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x1CEB
    map_version = layout[6]
    translucency_enabled, draw_column = WORLD_SPRITE_LAYOUT[version, name]
    fields = (
        ("TRANSLUCENCY_ENABLED", translucency_enabled, 2, 2, (0X86,)),
        ("PALETTE_TABLES", map_version - 0XD4324, 2, 4, (0X334,)),
        ("SCAN_FLOOR_Y", map_version - 0XB95DC, 2, 4, (0X4A3, 0X4AD, 0X5A3, 0X608, 0X610, 0X657, 0X695)),
        ("SCAN_CEILING_Y", map_version - 0XB90DC, 2, 4, (0X488, 0X492, 0X5D0, 0X5D8, 0X64F, 0X68E)),
        ("SAVED_CLIP_BYTES", map_version - 0XB8BDC, 2, 4, (0X5C5, 0X5F7)),
        ("SCAN_LEFT_X", map_version - 0XB3BDC, 2, 4, (0X4D4, 0X5BA, 0X5EC)),
        ("SCAN_RIGHT_X", map_version - 0XAFBDC, 2, 4, (0X4DA,)),
        ("SAVED_CLIP_OFFSET", map_version - 0XABBDC, 2, 4, (0X5B4, 0X5E6)),
        ("SCAN_LEFT_DEPTH", map_version - 0XA7BDC, 2, 4, (0X4F4, 0X530)),
        ("SCAN_RIGHT_DEPTH", map_version - 0XA3BDC, 2, 4, (0X505, 0X545)),
        ("SAVED_CLIP_SCANS", map_version - 0X873DC, 2, 4, (0X4C3, 0X56E)),
        ("SCAN_WALL", map_version - 0X853DC, 2, 4, (0X518,)),
        ("TILE_CACHE", map_version - 0X6CEDC, 2, 4, (0X346, 0X35A)),
        ("SPRITE_VISIBILITY", map_version - 0X68DF4, 2, 4, (0X7DC,)),
        ("TILE_ANIMATION", map_version - 0X689D4, 2, 4, (0X10, 0X17A, 0X1A6, 0X233)),
        ("TILE_WIDTHS", map_version - 0X609D4, 2, 4, (0X2A, 0XDD, 0X149)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, 2, 4, (0X38, 0XE9, 0X12C)),
        ("VIEW_LOWER_CLIP", map_version - 0X521D4, 2, 4, (0X49D,)),
        ("VIEW_UPPER_CLIP", map_version - 0X51CD4, 2, 4, (0X482,)),
        ("SPRITE_Z", map_version - 0X506CC, 2, 4, (0X1F5,)),
        ("SPRITE_FLAGS", map_version - 0X506C8, 2, 4, (0X76,)),
        ("SPRITE_PALETTE", map_version - 0X506C7, 2, 4, (0X2C7,)),
        ("SPRITE_X_REPEAT", map_version - 0X506C6, 2, 4, (0X103, 0X18D, 0X1B9)),
        ("SPRITE_Y_REPEAT", map_version - 0X506C5, 2, 4, (0X124, 0X1E8, 0X246)),
        ("SPRITE_SECTOR", map_version - 0X506B8, 2, 4, (0X6B, 0X2E5)),
        ("SECTOR_WALL_START", map_version - 0X286D0, 2, 4, (0X2EE, 0X38B)),
        ("SECTOR_CEILING_SHADE", map_version - 0X286CD, 2, 4, (0X2FD,)),
        ("SECTOR_CEILING_Z", map_version - 0X286CC, 2, 4, (0X394,)),
        ("SECTOR_FLOOR_SHADE", map_version - 0X286C1, 2, 4, (0X307,)),
        ("SECTOR_FLOOR_Z", map_version - 0X286C0, 2, 4, (0X3C0,)),
        ("PICK_X", map_version - 0X5BC, 2, 4, (0X634,)),
        ("PICK_Y", map_version - 0X5B8, 2, 4, (0X649,)),
        ("FRAMEBUFFER", map_version - 0X5A8, 2, 4, (0X752,)),
        ("DISPLAY_BANK", map_version - 0X57C, 2, 4, (0X6FF,)),
        ("VIEW_Z", map_version - 0X558, 2, 4, (0X1FB, 0X39A, 0X3C6)),
        ("VIEW_PITCH", map_version - 0X530, 2, 4, (0X206, 0X3AC, 0X3D8)),
        ("VIEW_WIDTH", map_version - 0X528, 2, 4, (0XB2, 0X2A9)),
        ("VIEW_LEFT", map_version - 0X518, 2, 4, (0X6EA, 0X713, 0X72E, 0X758)),
        ("VIEW_SCALE", map_version - 0X510, 2, 4, (0XBE,)),
        ("DRAW_MODE", map_version + 0X108E, 2, 4, (0X6E1,)),
        ("PICK_ACTIVE", map_version + 0X10B8, 2, 4, (0X62C, 0X67C)),
        ("PICK_TYPE", map_version + 0X10BE, 2, 4, (0X673,)),
        ("PICK_SECTOR", map_version + 0X10C0, 2, 4, (0X663,)),
        ("PICK_SPRITE", map_version + 0X10C6, 2, 4, (0X66C,)),
        ("SAVED_CLIP_COUNT", map_version + 0X10E2, 2, 4, (0X61D,)),
        ("SHADE_COUNT", map_version + 0X10F0, 2, 4, (0X316,)),
        ("MARK_SPRITES", map_version + 0X1113, 2, 4, (0X7BA,)),
        ("SPRITE_PALETTE_OVERRIDE", map_version + 0X1115, 2, 4, (0X2CF,)),
    )
    code = assemble(nasm, work, "game/draw_world_sprite",
                    "-DTILE_ANIMATION_OFFSET=0x2349", "-DLOAD_TILE=-0x1E03",
                    "-DSPRITE_WALL_FRONT=-0x76DC", "-DRESTORE_REGISTERS=-0x16A9",
                    f"-DDRAW_SPRITE_COLUMN={draw_column}",
                    f"-DDRAW_TRANSLUCENT_SPRITE_COLUMN={draw_column + 0x37}",
                    *(f"-D{symbol}={address}" for symbol, address, _, _, _ in fields))
    label = f"{version}/{name} camera-facing world sprite rendering"
    if len(code) != 0x7E8:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (target, address, width)
               for _, address, target, width, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_masked_wall(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x163F
    map_version = layout[6]
    fields = (
        ("CLIP_LOWER_Y", map_version - 0XC38DC, (0X499, 0X564, 0X5CA, 0X5D2, 0X622)),
        ("CLIP_UPPER_Y", map_version - 0XC33DC, (0X48B, 0X55B, 0X592, 0X59A, 0X61A)),
        ("COLUMN_DEPTH", map_version - 0XB9ADC, (0X329, 0X672)),
        ("SCAN_FLOOR_Y", map_version - 0XB95DC, (0X308, 0X632, 0X688)),
        ("SCAN_CEILING_Y", map_version - 0XB90DC, (0X2F2, 0X62A, 0X683)),
        ("SAVED_CLIP_BYTES", map_version - 0XB8BDC, (0X587, 0X5B9)),
        ("SCAN_LEFT_X", map_version - 0XB3BDC, (0XDB, 0X139, 0X154, 0X19D, 0X1CD, 0X247, 0X2A1, 0X31D, 0X47B, 0X4C1, 0X4DA, 0X4FD, 0X57C, 0X5AE, 0X601, 0X67E, 0X69B)),
        ("SCAN_RIGHT_X", map_version - 0XAFBDC, (0X192, 0X1C5, 0X1F8, 0X265, 0X29A, 0X316, 0X4A1, 0X4C8, 0X4CE, 0X50E, 0X609, 0X678, 0X695)),
        ("SAVED_CLIP_OFFSET", map_version - 0XABBDC, (0X576, 0X5A8)),
        ("SCAN_LEFT_DEPTH", map_version - 0XA7BDC, (0X278,)),
        ("SCAN_RIGHT_DEPTH", map_version - 0XA3BDC, (0X28D,)),
        ("SCAN_LEFT_CAMERA_Y", map_version - 0X9B3DC, (0XB9, 0X118)),
        ("SCAN_RIGHT_CAMERA_Y", map_version - 0X973DC, (0X11F,)),
        ("SCAN_SECTOR", map_version - 0X933DC, (0X24,)),
        ("SCAN_LEFT_CAMERA_X", map_version - 0X913DC, (0XA3, 0XCD, 0X105)),
        ("SCAN_RIGHT_CAMERA_X", map_version - 0X8D3DC, (0XFE,)),
        ("MASKED_WALL_SCANS", map_version - 0X893DC, (0X10,)),
        ("SAVED_CLIP_SCANS", map_version - 0X873DC, (0X4B2, 0X51F)),
        ("SCAN_WALL", map_version - 0X853DC, (0X18,)),
        ("TILE_SIZE_BITS", map_version - 0X7C15C, (0X3EA,)),
        ("TILE_ANIMATION", map_version - 0X689D4, (0X3BA,)),
        ("TILE_HEIGHTS", map_version - 0X5E9D4, (0X3FC,)),
        ("VIEW_LOWER_CLIP", map_version - 0X521D4, (0X492,)),
        ("VIEW_UPPER_CLIP", map_version - 0X51CD4, (0X484,)),
        ("SECTOR_CEILING_Z", map_version - 0X286CC, (0X3F, 0X50)),
        ("SECTOR_FLOOR_Z", map_version - 0X286C0, (0X65, 0X76)),
        ("WALL_FLAGS", map_version - 0X206CA, (0X226, 0X363)),
        ("WALL_PALETTE", map_version - 0X206C9, (0X3D6,)),
        ("WALL_X_REPEAT", map_version - 0X206C8, (0X9C, 0X1EE, 0X201, 0X233)),
        ("WALL_Y_REPEAT", map_version - 0X206C7, (0X357,)),
        ("WALL_X_PAN", map_version - 0X206C6, (0X396,)),
        ("WALL_Y_PAN", map_version - 0X206C5, (0X3A2,)),
        ("WALL_OVERLAY_TILE", map_version - 0X206C2, (0X370,)),
        ("WALL_NEXT_SECTOR", map_version - 0X206C0, (0X34,)),
        ("PICK_X", map_version - 0X5BC, (0X5FB,)),
        ("PICK_Y", map_version - 0X5B8, (0X614,)),
        ("TEXTURE_Z_OFFSET", map_version - 0X56C, (0X466, 0X474)),
        ("VIEW_Z", map_version - 0X558, (0X2ED, 0X303, 0X433, 0X447)),
        ("TEXTURE_Y_PAN", map_version - 0X540, (0X3AC, 0X46B)),
        ("TEXTURE_X_PAN", map_version - 0X53C, (0X39C,)),
        ("VIEW_WIDTH", map_version - 0X528, (0XB2, 0XD2, 0X111, 0X130, 0X2B5)),
        ("VIEW_SCALE", map_version - 0X510, (0X2C1, 0X2D5)),
        ("TEXTURE_COLUMN_PREVIOUS", map_version - 0X508, (0X1A7,)),
        ("TEXTURE_COLUMN", map_version - 0X504, (0X178, 0X1B7, 0X1D6, 0X1E1, 0X210, 0X219, 0X254, 0X25D, 0X66D)),
        ("TEXTURE_COLUMN_NEXT", map_version - 0X500, (0X1AE,)),
        ("PICK_ACTIVE", map_version + 0X10B8, (0X5F3, 0X658)),
        ("PICK_TYPE", map_version + 0X10BE, (0X64F,)),
        ("PICK_SECTOR", map_version + 0X10C0, (0X63E,)),
        ("PICK_WALL", map_version + 0X10C6, (0X648,)),
        ("TEXTURE_V_SHIFT", map_version + 0X10DC, (0X3F4, 0X411, 0X41D, 0X425, 0X45C)),
        ("TEXTURE_TILE", map_version + 0X10DE, (0X376, 0X387, 0X3B3, 0X3C9, 0X3E2)),
        ("SAVED_CLIP_COUNT", map_version + 0X10E2, (0X5DF,)),
        ("TEXTURE_PALETTE", map_version + 0X1110, (0X3DB,)),
        ("TEXTURE_FLAGS", map_version + 0X1111, (0X369, 0X42B, 0X665)),
        ("TEXTURE_V_STEP", map_version + 0X1112, (0X35D, 0X43F, 0X452)),
    )
    code = assemble(nasm, work, "game/draw_masked_wall",
                    "-DPROJECT_WALL_ROWS=0x90AD", "-DTILE_ANIMATION_OFFSET=0x29F5",
                    "-DWALL_FRONT=-0x7236", "-DDRAW_MASKED_COLUMNS=-0x3C75",
                    "-DDRAW_TRANSLUCENT_COLUMNS=-0x323E", "-DRESTORE_REGISTERS=-0x135E",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} masked wall rendering"
    if len(code) != 0x6AC:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_masked_pass(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0x12F0
    map_version = layout[6]
    fields = (
        ("VISIBLE_SPRITE_COUNT", map_version + 0X24, (0X0B, 0XE3, 0X10B, 0X13A, 0X151, 0X158, 0X197, 0X1E9, 0X2B0, 0X2BE, 0X2E0, 0X2ED)),
        ("SPRITE_PROJECTED_X", map_version - 0XC2EDC, (0X45, 0X4B, 0X51, 0X57, 0X181, 0X1AE, 0X213, 0X265, 0X26C, 0X314)),
        ("SPRITE_DEPTH", map_version - 0XBEEDC, (0X2B, 0X31, 0X5D, 0X63, 0X69, 0X6F, 0X17A, 0X20D, 0X273, 0X27A, 0X30D)),
        ("SPRITE_DRAW_PARAMETER", map_version - 0X541D4, (0X77, 0X83, 0X8B, 0X93, 0X173, 0X207, 0X281, 0X289, 0X306)),
        ("SPRITE_DRAW_FLAGS", map_version - 0X551D4, (0X99, 0X9F, 0XA5, 0XAB, 0X162, 0X1EF, 0X293, 0X299, 0X2F5)),
        ("SPRITE_INDEX_PREVIOUS", map_version - 0X571D6, (0X142,)),
        ("SPRITE_INDEX", map_version - 0X571D4, (0XB3, 0XBF, 0XC7, 0XD3, 0X16B, 0X1DB, 0X1FC, 0X223, 0X251, 0X2A1, 0X2FE)),
        ("PROFILE_INDEX", map_version - 0X5C4, (0X101, 0X343)),
        ("MASKED_WALL_COUNT", map_version + 0X10E0, (0X119, 0X2C5, 0X2CD, 0X322, 0X331)),
        ("MASKED_WALL_SCAN_PREVIOUS", map_version - 0X893DE, (0X12D,)),
        ("SCAN_WALL", map_version - 0X853DC, (0X135, 0X1CE)),
        ("SCAN_LEFT_X", map_version - 0XB3BDC, (0X1BC,)),
        ("SCAN_RIGHT_X", map_version - 0XAFBDC, (0X1C4,)),
    )
    code = assemble(nasm, work, "game/draw_masked_pass",
                    "-DSPRITE_WALL_FRONT=-0x6CE1", "-DDRAW_WORLD_SPRITE=0x9FB",
                    "-DDRAW_MASKED_WALL=0x34F", "-DRESTORE_REGISTERS=-0x100F",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} sprite and masked-wall ordering"
    if len(code) != 0x34F:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_atlas_text(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0xEB7
    map_version = layout[6]
    fields = (
        ("TILE_CACHE_OFFSETS", map_version - 0x6CEDC, (0x0F, 0x21)),
        ("DRAW_MODE", map_version + 0x108E,
         (0x33, 0x4F, 0xAE, 0xC8, 0xE9, 0x142, 0x1B3, 0x1FE, 0x21B, 0x23D)),
        ("FRAMEBUFFER", map_version - 0x5A8, (0x9E,)),
        ("DISPLAY_BANK", map_version - 0x57C, (0x206, 0x20F, 0x22E, 0x250)),
    )
    code = assemble(nasm, work, "game/draw_atlas_text",
                    "-DLOAD_TILE=-0xFCF", "-DRESTORE_REGISTERS=-0x875",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} tile atlas text rendering"
    if len(code) != 0x262:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_tile_copy(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0xD79
    map_version = layout[6]
    fields = (
        ("TILE_WIDTHS", map_version - 0x609D4, (0x0D, 0x29)),
        ("TILE_HEIGHTS", map_version - 0x5E9D4, (0x19, 0x35)),
        ("TILE_CACHE_OFFSETS", map_version - 0x6CEDC, (0x6D, 0x85, 0xDF, 0xEF)),
    )
    code = assemble(nasm, work, "game/tile_copy", "-DLOAD_TILE=-0xE91",
                    *(f"-D{symbol}={address}" for symbol, address, _ in fields))
    label = f"{version}/{name} clipped tile copy"
    if len(code) != 0x13E:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    targets = {offset: (2, address, 4)
               for _, address, offsets in fields for offset in offsets}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


def verify_angle_and_sqrt(blob, data_at, pages, nasm, work, version, name):
    layout = MAP_LOAD_LAYOUT[version, name]
    start = layout[0] + layout[3] - 0x40C4 + 0xC19
    map_version = layout[6]
    code = assemble(nasm, work, "game/angle_and_sqrt", f"-DMAP_VERSION={map_version}")
    label = f"{version}/{name} angle and square-root helpers"
    if len(code) != 0x160:
        raise ValueError(f"{label}: wrong routine length")
    compare(blob, data_at + start, code, label)
    fields = {0x9C: -0x8329C, 0xC0: -0x833DC, 0xFC: -0x8315C, 0x113: -0x8315C}
    targets = {offset: (2, map_version + delta, 4) for offset, delta in fields.items()}
    compare_fixups(pages, start, len(code), targets, label)
    return len(code)


# Callback order in the data object. For corresponding Watcom routine
# targets, most patched offsets move by the same amount within each program.
RETAIL_CALLBACKS = {
    "LAART000.DAT": (
        0x2E7B4, 0x25F8C, 0x2EE24, 0x348EE, 0x366EE, 0x30E00, 0x36995, 0x3774B,
        0x3492B, 0x30E05, 0x2F680, 0x30A64, 0x316D0, 0x35CBC, 0x36140, 0x37160,
    ),
    "LTART000.DAT": (
        0x26A94, 0x1E264, 0x27104, 0x2CC6D, 0x2E9CE, 0x290E0, 0x2EC75, 0x2FA2B,
        0x2CCAA, 0x290E5, 0x27960, 0x28D44, 0x299B0, 0x2DF9C, 0x2E420, 0x2F440,
    ),
}
CALLBACK_SECTION_SHIFT = {"LAART000.DAT": -0x130, "LTART000.DAT": -0x20}
CALLBACK_PRIORITY = (32, 32, 32, 32, 32, 1, 2, 32, 32, 1, 1, 0, 2, 0, 0, 0)


def callback_targets(version, name):
    if version == RETAIL:
        return RETAIL_CALLBACKS[name]
    targets = [address + CALLBACK_SECTION_SHIFT[name] for address in RETAIL_CALLBACKS[name]]
    targets[1] = {"LAART000.DAT": 0x25E38, "LTART000.DAT": 0x1E230}[name]
    return targets


LAUNCHER_SPANS = {
    "mz_header": 0,
    "startup": 0x400,
    "exec_arguments": 0x400 + 0x293,
    "dos_filesystem": 0x400 + 0x527,
    "runtime_exit": 0x400 + 0x5ED,
    "long_arithmetic": 0x400 + 0x67F,
    "runtime_helpers": 0x400 + 0x700,
    "file_helpers": 0x400 + 0x827,
    "path_search": 0x400 + 0x96C,
    "stream_startup": 0x400 + 0xD11,
    "formatter": 0x400 + 0xDFB,
    "video_memory": 0x400 + 0x12BE,
    "console_output": 0x400 + 0x1391,
    "console_startup": 0x400 + 0x15A5,
    "overlay_exec": 0x400 + 0x17A2,
    "heap": 0x400 + 0x1A39,
    "far_strings": 0x400 + 0x3D8B,
    "stream_write": 0x400 + 0x3E43,
    "summary": 0x400 + 0x4045,
    "summary_screen": 0x400 + 0x4310 + 0x94,
    "stream_data": 0x400 + 0x4310 + 0x10BA,
    "path_strings": 0x400 + 0x4310 + 0x12E2,
    "runtime_data_tail": 0x400 + 0x4310 + 0x12FC,
    "startup_data": 0x400 + 0x4310,
    "console_io": 0x400 + 0x1FAB,
    "spawn_worker": 0x400 + 0x20F0,
    "move_text": 0x400 + 0x21BF,
    "video_transfer": 0x400 + 0x2277,
    "console_scroll": 0x400 + 0x2460,
    "exec_prepare": 0x400 + 0x25CC,
    "dos_exec": 0x400 + 0x26B5,
    "spawn_and_handles": 0x400 + 0x2706,
    "stream_close": 0x400 + 0x2810,
    "stream_open": 0x400 + 0x2A4E,
    "stream_read": 0x400 + 0x2C5A,
    "stream_position": 0x400 + 0x2DDC,
    "stream_input": 0x400 + 0x2FBE,
    "environment_and_memory": 0x400 + 0x3186,
    "dos_open": 0x400 + 0x3247,
    "stdio_output": 0x400 + 0x3405,
    "environment_update": 0x400 + 0x37E8,
    "stream_buffer": 0x400 + 0x3995,
    "split_path": 0x400 + 0x3B6B,
    "dos_text_read": 0x400 + 0x38C4,
    "child_status": 0x400 + 0x4116,
    "main": 0x400 + 0x426F,
    "setup_data": 0x400 + 0x4310 + 0x1038,
    "strings": 0x400 + 0x5374,
}


class VerifiedImage(bytes):
    """Original bytes with the independently reproduced file ranges checked so far."""

    def __new__(cls, blob):
        image = super().__new__(cls, blob)
        image.restored_spans = []
        return image

    def restored_bytes(self):
        end = total = 0
        for start, stop in sorted(self.restored_spans):
            total += max(0, stop - max(start, end))
            end = max(end, stop)
        return total


def compare(blob, offset, expected, label):
    actual = blob[offset:offset + len(expected)]
    if actual != expected:
        first = next((i for i, (a, b) in enumerate(zip(actual, expected)) if a != b),
                     len(actual))
        raise ValueError(f"{label}: first mismatch at file offset {offset + first:#x}")
    if isinstance(blob, VerifiedImage):
        blob.restored_spans.append((offset, offset + len(expected)))


def assemble(nasm, directory, name, *defines):
    source = ROOT / "src" / f"{name}.asm"
    output = directory / (source.stem + ".bin")
    include = source.parent.as_posix() + "/"
    subprocess.run([str(nasm), "-f", "bin", "-I", include, *defines,
                    str(source), "-o", str(output)], check=True)
    return output.read_bytes()


def build_launcher(nasm, work):
    """Assemble the complete launcher without reading a reference executable."""
    executable = bytearray()
    for name, offset in sorted(LAUNCHER_SPANS.items(), key=lambda span: span[1]):
        if offset != len(executable):
            raise ValueError(f"75.EXE: expected {name} at {len(executable):#x}, got {offset:#x}")
        executable.extend(assemble(nasm, work, f"launcher/{name}"))
    if len(executable) != LAUNCHER_SIZE:
        raise ValueError(f"75.EXE: rebuilt size differs ({len(executable)} bytes)")
    if hashlib.sha256(executable).hexdigest() != LAUNCHER_HASH:
        raise ValueError("75.EXE: rebuilt SHA-256 differs from the pinned launcher")
    return bytes(executable)


def compare_fixups(pages, start, size, expected, label):
    actual = {
        address - start: (target, operand, width)
        for page_index, page in enumerate(pages)
        for source, target, operand, width in page
        if start <= (address := page_index * PAGE_SIZE + source) < start + size
    }
    if actual != expected:
        differing = actual.keys() ^ expected.keys() or {
            offset for offset in actual if actual[offset] != expected[offset]
        }
        raise ValueError(f"{label}: relocation differs at mapped offset {start + min(differing):#x}")


def verify_callback_data(blob, data_at, layout, pages, bss_start, targets, label, nasm, work):
    table = assemble(nasm, work, "game/callback_records",
                     *(f"-DCALLBACK_{index}={target}" for index, target in enumerate(targets)))
    declared = b"".join(pack("<BBI", 0, priority, target)
                        for priority, target in zip(CALLBACK_PRIORITY, targets, strict=True))
    if table != declared:
        raise ValueError(f"{label}: callback declarations differ")
    start = layout.code_pages * PAGE_SIZE + bss_start - len(table)
    # The final high byte is supplied by the loader's zero-filled page tail.
    stored_end = layout.code_pages * PAGE_SIZE + (layout.data_pages - 1) * PAGE_SIZE + layout.final_page_size
    stored_size = stored_end - start
    if stored_size != len(table) - 1 or table[-1] != 0:
        raise ValueError(f"{label}: unexpected callback table truncation")
    compare(blob, data_at + start, table[:stored_size], f"{label} callback tables")
    expected = {6 * index + 2: (1, target, 4)
                for index, target in enumerate(targets)}
    compare_fixups(pages, start, len(table), expected, label)
    return stored_size


def verify(reference, nasm):
    with TemporaryDirectory(prefix="lot7p-re-") as temporary:
        work = Path(temporary)
        launcher = build_launcher(nasm, work)
        dos_stub = build_dos_stub(nasm, work)
        shared_data = assemble(nasm, work, "game/shared_data")
        sound_data = assemble(nasm, work, "game/sound_driver_data")
        engine_data = assemble(nasm, work, "game/engine_data")
        music_defaults = assemble(nasm, work, "game/music_defaults")
        strings = assemble(nasm, work, "game/runtime_strings")
        thunks = assemble(nasm, work, "game/runtime_callback_thunks")
        for (version, name), sha256 in TARGETS.items():
            label = f"{version}/{name}"
            blob = (reference / version / name).read_bytes()
            if hashlib.sha256(blob).hexdigest() != sha256:
                raise ValueError(f"{label}: unexpected SHA-256")
            if name == "75.EXE":
                if len(launcher) != len(blob):
                    raise ValueError(f"{label}: rebuilt executable size differs")
                compare(blob, 0, launcher, label)
                print(f"{label}: {len(launcher)}/{len(blob)} restored bytes (100.00%)")
                continue

            layout, pages, data_at = parse(blob)
            if hashlib.sha256(blob[:LE_OFFSET]).hexdigest() != STUB_HASH:
                raise ValueError(f"{label}: unexpected DOS extender stub")
            loader = build_le_loader(nasm, work, version, name)
            if len(loader) != data_at - LE_OFFSET:
                raise ValueError(f"{label}: loader size differs")
            blob = VerifiedImage(blob)
            compare(blob, 0, dos_stub, f"{label} source-only DOS stub")
            compare(blob, LE_OFFSET, loader, f"{label} source-only LE loader")
            stack_base, env_block, bss_start, bss_end = RUNTIME_GLOBALS[(version, name)]
            init, main_wrapper = STARTUP_CALLS[(version, name)]
            runtime = assemble(nasm, work, "game/runtime_entry",
                               f"-DSTACK_BASE={stack_base}", f"-DENV_BLOCK={env_block}",
                               f"-DENTRY_OFFSET={layout.entry}",
                               f"-DBSS_START={bss_start}", f"-DBSS_END={bss_end}",
                               f"-DINIT_OFFSET={init}", f"-DMAIN_WRAPPER={main_wrapper}",
                               f"-DFINI_OFFSET={init + 0x41}")
            compare(blob, data_at + layout.entry, runtime, f"{label} runtime entry")
            expected_fixups = {
                0x82: stack_base + 8, 0x88: stack_base - 12, 0x92: stack_base,
                0xA2: stack_base + 42, 0xA8: stack_base + 43, 0xDB: env_block,
                0xF0: stack_base, 0x120: env_block + 4, 0x12A: stack_base,
                0x150: stack_base + 34, 0x15F: stack_base + 36,
                0x166: stack_base + 40, 0x16D: stack_base, 0x1A8: stack_base + 40,
                0x1DE: stack_base + 32, 0x1E4: stack_base + 4,
                0x1EA: stack_base - 16, 0x1F4: bss_start,
                0x217: stack_base - 8, 0x21D: stack_base - 4,
                0x288: stack_base + 34, 0x291: stack_base + 34,
            }
            expected = {offset: (2, target, 2) for offset, target in expected_fixups.items()}
            expected[0x70] = (1, 3, 2)
            expected[0x159] = (1, layout.entry + 0x74, 4)
            expected[0x232] = (1, layout.entry + 0x76, 4)
            expected[0x263] = (1, layout.entry + 0x74, 4)
            for offset in (0x172, 0x1EF, 0x20B):
                expected[offset] = (2, bss_end, 4)
            compare_fixups(pages, layout.entry, len(runtime), expected, label)

            arguments, game_main, runtime_exit = MAIN_WRAPPER_LAYOUTS[(version, name)]
            retail = version == RETAIL
            wrapper = assemble(nasm, work, "game/main_wrapper",
                               f"-DSTACK_BASE={stack_base}", f"-DARGUMENTS={arguments}",
                               f"-DSTACK_AVAILABLE={0x35A + retail}",
                               f"-DPREPARE_ARGS={0x6345 + retail}", f"-DGAME_MAIN={game_main}",
                               f"-DRUNTIME_EXIT={runtime_exit}", f"-DRETAIL_BUILD={int(retail)}")
            if len(wrapper) != init - main_wrapper:
                raise ValueError(f"{label}: wrapper does not end at initializer")
            wrapper_start = layout.entry + main_wrapper
            compare(blob, data_at + wrapper_start, wrapper, f"{label} main wrapper")
            compare_fixups(pages, wrapper_start, len(wrapper), {
                0x06: (2, stack_base + 12, 2), 0x25: (2, stack_base + 12, 2),
                0x2C: (2, stack_base + 16, 2), 0x37: (2, arguments, 4),
                0x3C: (2, arguments + 4, 4),
            }, label)

            callbacks = assemble(nasm, work, "game/runtime_callbacks", f"-DBSS_START={bss_start}")
            callback_start = layout.entry + init
            compare(blob, data_at + callback_start, callbacks, f"{label} callback dispatch")
            callback_fixups = {
                0x05: (2, bss_start - 0x60, 2), 0x0A: (2, bss_start - 0x30, 2),
                0x46: (2, bss_start - 0x30, 2), 0x4B: (2, bss_start - 0x24, 2),
            }
            compare_fixups(pages, callback_start, len(callbacks), callback_fixups, label)
            targets = callback_targets(version, name)
            table_bytes = verify_callback_data(blob, data_at, layout, pages, bss_start, targets, label, nasm, work)
            selector = assemble(nasm, work, "game/save_stack_selector", f"-DENV_BLOCK={env_block}")
            compare(blob, data_at + targets[1], selector, f"{label} save stack selector")
            compare_fixups(pages, targets[1], len(selector), {2: (2, env_block + 16, 2)}, label)
            compare(blob, data_at + targets[5], thunks, f"{label} runtime callback thunks")
            compare_fixups(pages, targets[5], len(thunks), {}, label)
            padding = layout.code_pages * PAGE_SIZE - layout.code_size
            code_padding = assemble(nasm, work, "game/code_page_alignment", f"-DPADDING_BYTES={padding}")
            compare(blob, data_at + layout.code_size, code_padding, f"{label} code padding")
            expected_size = data_at + (len(pages) - 1) * PAGE_SIZE + layout.final_page_size
            if len(blob) != expected_size:
                raise ValueError(f"{label}: trailing page size differs")
            resources = verify_main_resources(blob, data_at, layout, pages, nasm, work, version, name)
            edition = version, name
            main = wrapper_start + game_main
            uppercase = MAIN_RESOURCES[edition][RESOURCE_SYMBOLS.index("UPPERCASE")]
            string_code = main + uppercase
            compare(blob, data_at + string_code, strings, f"{label} string routines")
            compare_fixups(pages, string_code, len(strings), {}, label)
            data_offset = layout.code_pages * PAGE_SIZE + SHARED_DATA_OFFSETS[edition]
            compare(blob, data_at + data_offset, shared_data, f"{label} shared data")
            compare_fixups(pages, data_offset, len(shared_data), {}, label)
            sound_offset = layout.code_pages * PAGE_SIZE + SOUND_DATA_OFFSETS[edition]
            compare(blob, data_at + sound_offset, sound_data, f"{label} sound-driver data")
            compare_fixups(pages, sound_offset, len(sound_data), {}, label)
            engine_offset, music_offset = ENGINE_DATA_LAYOUT[edition]
            for offset, payload, description in (
                (engine_offset, engine_data, "engine data"),
                (music_offset, music_defaults, "music defaults"),
            ):
                start = layout.code_pages * PAGE_SIZE + offset
                compare(blob, data_at + start, payload, f"{label} {description}")
                compare_fixups(pages, start, len(payload), {}, label)
            map_loader = verify_map_loader(blob, data_at, pages, nasm, work, version, name)
            sprite_movement = verify_sprite_movement(blob, data_at, pages, nasm, work, version, name)
            sprite_lists = verify_sprite_lists(blob, data_at, pages, nasm, work, version, name)
            neighbor = verify_neighbor_height(blob, data_at, pages, nasm, work, version, name)
            draw_rooms = verify_draw_rooms(blob, data_at, pages, nasm, work, version, name)
            wall_visibility = verify_wall_visibility(blob, data_at, pages, nasm, work, version, name)
            draw_wall_group = verify_draw_wall_group(blob, data_at, pages, nasm, work, version, name)
            draw_portal_walls = verify_draw_portal_walls(blob, data_at, pages, nasm, work, version, name)
            wall_span = verify_project_wall_span(blob, data_at, pages, nasm, work, version, name)
            flat_planes = verify_draw_flat_planes(blob, data_at, pages, nasm, work, version, name)
            animations = verify_animations(blob, data_at, pages, nasm, work, version, name)
            visibility = verify_visibility(blob, data_at, pages, nasm, work, version, name)
            vertices = verify_wall_vertices(blob, data_at, pages, nasm, work, version, name)
            divide_error = verify_divide_error(blob, data_at, pages, nasm, work, version, name)
            clip_move = verify_clip_move(blob, data_at, pages, nasm, work, version, name)
            clip_trace = verify_clip_trace(blob, data_at, pages, nasm, work, version, name)
            clip_build = verify_clip_build(blob, data_at, pages, nasm, work, version, name)
            sector_and_input = verify_sector_and_input(blob, data_at, pages, nasm, work, version, name)
            vga_line = verify_vga_line(blob, data_at, pages, nasm, work, version, name)
            vga_modes = verify_vga_modes_and_grid(blob, data_at, pages, nasm, work, version, name)
            automap = verify_automap(blob, data_at, pages, nasm, work, version, name)
            planar_text = verify_planar_text(blob, data_at, pages, nasm, work, version, name)
            screen_text = verify_screen_text(blob, data_at, pages, nasm, work, version, name,
                                             string_code)
            ipx_init = verify_ipx_init(blob, data_at, pages, nasm, work, version, name)
            serial_init = verify_serial_and_ipx_shutdown(
                blob, data_at, pages, nasm, work, version, name)
            serial_shutdown = verify_serial_shutdown(blob, data_at, pages, nasm, work, version, name)
            communications_send = verify_communications_send(
                blob, data_at, pages, nasm, work, version, name)
            communications_interrupts = verify_communications_interrupts(
                blob, data_at, pages, nasm, work, version, name)
            ipx_nodes = verify_ipx_nodes(blob, data_at, pages, nasm, work, version, name)
            dos_memory = verify_dos_memory_and_interrupt(
                blob, data_at, pages, nasm, work, version, name)
            game_packet_send = verify_game_packet_send(
                blob, data_at, pages, nasm, work, version, name)
            game_packet_receive = verify_game_packet_receive(
                blob, data_at, pages, nasm, work, version, name)
            communications_setup = verify_communications_setup(
                blob, data_at, pages, nasm, work, version, name)
            serial_buffers = verify_serial_buffers(blob, data_at, pages, nasm, work, version, name)
            control_packets = verify_control_packets(blob, data_at, pages, nasm, work, version, name)
            vertical_bounds = verify_vertical_bounds(blob, data_at, pages, nasm, work, version, name)
            view_window = verify_view_window(blob, data_at, pages, nasm, work, version, name)
            wall_projection = verify_wall_projection(blob, data_at, pages, nasm, work, version, name)
            sprite_rendering = verify_sprite_rendering(
                blob, data_at, layout.code_size, pages, nasm, work, version, name)
            tile_helpers = verify_tile_helpers(blob, data_at, pages, nasm, work, version, name)
            tile_cache = verify_tile_cache(blob, data_at, pages, nasm, work, version, name)
            art_init = verify_art_initialization(blob, data_at, pages, nasm, work, version, name)
            profile_report = verify_profile_report(
                blob, data_at, layout.code_pages, pages, nasm, work, version, name)
            timing_and_box = verify_timing_and_box_test(blob, data_at, pages, nasm, work, version, name)
            screen_capture = verify_screen_capture(
                blob, data_at, layout.code_pages, pages, nasm, work, version, name)
            number_rendering = verify_number_rendering(blob, data_at, pages, nasm, work, version, name)
            verify_engine_helpers(blob, data_at, pages, nasm, work, version, name)
            verify_display_init(blob, data_at, pages, nasm, work, version, name)
            verify_translucent_pass(blob, data_at, pages, nasm, work, version, name)
            verify_translucent_column(blob, data_at, pages, nasm, work, version, name)
            masked_columns = verify_masked_columns(blob, data_at, pages, nasm, work, version, name)
            wall_columns = verify_wall_columns(blob, data_at, pages, nasm, work, version, name)
            height_column = verify_height_column(blob, data_at, pages, nasm, work, version, name)
            clipped_tile = verify_clipped_tile(blob, data_at, pages, nasm, work, version, name)
            screen_tile = verify_screen_tile(blob, data_at, pages, nasm, work, version, name)
            world_sprite = verify_world_sprite(blob, data_at, pages, nasm, work, version, name)
            masked_wall = verify_masked_wall(blob, data_at, pages, nasm, work, version, name)
            masked_pass = verify_masked_pass(blob, data_at, pages, nasm, work, version, name)
            atlas_text = verify_atlas_text(blob, data_at, pages, nasm, work, version, name)
            tile_copy = verify_tile_copy(blob, data_at, pages, nasm, work, version, name)
            angle_and_sqrt = verify_angle_and_sqrt(blob, data_at, pages, nasm, work, version, name)
            prologue_tags = verify_prologue_sector_tags(blob, data_at, pages, nasm, work, version, name)
            prologue_sequence = verify_prologue_sequence(blob, data_at, pages, nasm, work, version, name)
            prologue_player = verify_prologue_player(
                blob, data_at, layout.code_pages, pages, nasm, work, version, name)
            prologue_view = verify_prologue_view_and_tick(blob, data_at, pages, nasm, work, version, name)
            prologue_interface = verify_prologue_interface(blob, data_at, pages, nasm, work, version, name)
            prologue_spawn = verify_prologue_spawn(blob, data_at, pages, nasm, work, version, name)
            prologue_input = verify_prologue_input(blob, data_at, pages, nasm, work, version, name)
            prologue_intro = verify_prologue_intro(blob, data_at, pages, nasm, work, version, name)
            timer = verify_timer(blob, data_at, pages, nasm, work, version, name)
            keyboard_axes = verify_keyboard_axes(blob, data_at, pages, nasm, work, version, name)
            music_event = verify_music_event(blob, data_at, pages, nasm, work, version, name)
            interrupts = verify_interrupts(blob, data_at, pages, nasm, work, version, name)
            music_playback = verify_music_playback(blob, data_at, pages, nasm, work, version, name)
            matched = blob.restored_bytes()
            print(f"{label}: {matched}/{len(blob)} restored bytes ({matched / len(blob):.2%}), "
                  f"{len(loader)} source-only loader bytes included")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path,
                        help="archive binaries/lot7p directory")
    parser.add_argument("--nasm", type=Path, required=True)
    args = parser.parse_args()
    verify(args.reference, args.nasm.resolve(strict=True))


if __name__ == "__main__":
    main()
