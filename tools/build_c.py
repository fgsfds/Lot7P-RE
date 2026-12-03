"""Compile qualified C leaves; reject object features without binding support."""

import hashlib
import json
import os
import re
from pathlib import Path
import subprocess

from omf_leaf import (bind_replacement, extract_leaf, extract_data_leaf, extract_relocatable_leaf, extract_absolute_leaf, abs32_bindings, extract_mixed_leaf, mixed32_bindings,
                      template_bytes, Rel32Fragment, Abs32Fragment, Mixed32Fragment, DATA_LEAF_LIMIT)

ROOT = Path(__file__).resolve().parents[1]
FLAGS = ("-3r", "-mf", "-s", "-os")
TOOL_HASHES = {
    "wcc386.exe": "1b97a68f7b8a3efd89b05f64ce99836b1e533f398699305f96dc423254939d6a",
    "w32run.exe": "f3b2864d171319728baaf95c1188e7b98d5b9ce2bb13768b5272e3ec5c94f4f4",
    "dosbox.exe": "c519d2bea066a11fae2c3c5baab4ec7c08db5b92200aa7dd7bc348682262e59e",
}
LEGACY_FLAGS = ("-4r", "-mf", "-s", "-ot", "-or")
LEGACY_386_FLAGS = ("-3r", "-mf", "-s", "-ot", "-or")
LEGACY_386_STACK_FLAGS = ("-3r", "-mf", "-ot", "-or")
LEGACY_FRAME_FLAGS = LEGACY_386_FLAGS + ("-of+",)
LEGACY_486_FRAME_FLAGS = LEGACY_FLAGS + ("-of+",)
LEGACY_TOOL_HASHES = {
    "wcc386.exe": "5e6a7b26b2016eb979ead2d6874100aed9da1ddee1047a7a104824f8afbd19dc",
    "dos4gw.exe": "580f164bd05b438262267a7e03984529b56e3096ee158d5d2b0e6f159520d4c3",
}
RUNTIME_FLAGS = ("-4r", "-ms", "-fpc", "-s", "-or")
RUNTIME_386_FLAGS = ("-3r", "-ms", "-fpc", "-s", "-or")
RUNTIME_NATIVE_386_FLAGS = ("-3r", "-ms", "-fpi", "-s", "-or")
RUNTIME_LOOP_FLAGS = RUNTIME_FLAGS + ("-ol",)
RUNTIME_TOOL_HASHES = {
    "wcc386.exe": "55c7fe3e85109317fc79bfb95f10305c98d94338ed18dbef2b95566cef416fac",
    "386wcgl.exe": "c049dae5cd704817158ecac53e1cc813060af447b9a5f2251030370298b2ba6e",
}
REPLACEMENTS = {
    "src/game/midi_channel_payload_lengths.asm": {
        "source": "src/c/midi_payload_lengths.c",
        "symbol": "_lot7p_midi_payload_lengths",
        "kind": "data",
        "size": 64,
        "sha256": "9ae358644f9c24f35d395aaafd197c6090925ab7043df6af5f0d5ba0b2b61648"
    },
    "src/game/runtime_vector_get.asm": {
        "source": "src/c/runtime_vector_get.c",
        "symbol": "lot7p_runtime_vector_get_",
        "profile": "watcom-9.5b-386-frame",
        "size": 12,
        "sha256": "14d2627bd27d32ae6a50e5e74bf142ed5523a0e94ee4687b43d52aee8433dd6f",
        "rel32": [
            {
                "offset": 4,
                "symbol": "lot7p_get_interrupt_vector_",
                "define": "GET_INTERRUPT_VECTOR",
                "target_source": "src/game/get_interrupt_vector.asm"
            }
        ]
    },
    "src/game/release_pointer.asm": {
        "source": "src/c/release_pointer.c",
        "symbol": "lot7p_release_pointer_",
        "profile": "watcom-9.5b-386-stack",
        "size": 46,
        "sha256": "e18626eaf2339e6bd448d40c4b37ac896557b8c56bb9e9617fe12a4ed3702bba",
        "rel32": [
            {
                "offset": 6,
                "symbol": "__CHK",
                "define": "CHECK_STACK",
                "target_source": "src/game/stack_probe.asm"
            },
            {
                "offset": 31,
                "symbol": "lot7p_release_memory_",
                "define": "FREE_MEMORY",
                "target_source": "src/game/release_memory.asm"
            }
        ]
    },
    "src/game/allocate_pointer.asm": {
        "source": "src/c/allocate_pointer.c",
        "symbol": "lot7p_allocate_pointer_",
        "profile": "watcom-9.5b-386-stack",
        "size": 37,
        "sha256": "9237e93db910f236b8d2456f78025d9a242ea85f95a14ee23b4e87997917ba86",
        "rel32": [
            {
                "offset": 6,
                "symbol": "__CHK",
                "define": "CHECK_STACK",
                "target_source": "src/game/stack_probe.asm"
            },
            {
                "offset": 16,
                "symbol": "lot7p_allocate_memory_",
                "define": "ALLOCATE_MEMORY",
                "target_source": "src/game/allocate_memory.asm"
            }
        ]
    },
    "src/game/floating_power_stack.asm": {
        "source": "src/c/floating_power_stack.c",
        "symbol": "lot7p_power_stack_",
        "profile": "watcom-9.5b-386",
        "size": 16,
        "sha256": "dcf9b30ed05af396c987da9853e1a0d708a783d666de50ae09ec74dabf168df3",
        "rel32": [
                {
                        "offset": 9,
                        "symbol": "lot7p_power_native_",
                        "define": "FLOATING_POWER",
                        "target_source": "src/game/floating_power.asm"
                }
        ]
    },
    "src/game/floating_exp_stack.asm": {
        "source": "src/c/floating_exp_stack.c",
        "symbol": "lot7p_exponential_stack_",
        "profile": "watcom-9.5b-386",
        "size": 12,
        "sha256": "184e3b982ae11611cafffecdec47ea754e7939127b1d50a0310e3f6f432fb9a5",
        "rel32": [
                {
                        "offset": 5,
                        "symbol": "lot7p_exponential_native_",
                        "define": "FLOATING_EXPONENTIAL",
                        "target_source": "src/game/floating_exponential.asm"
                }
        ]
    },
    "src/game/binary64_split_exponent.asm": {
        "source": "src/c/binary64_split_exponent.c",
        "symbol": "lot7p_split_binary64_exponent_",
        "profile": "watcom-9.01-386-native",
        "size": 79,
        "sha256": "506993abcf011418f36d46efe539039b08f1be117d3b868dd9055d93762face4"
},
    "src/game/shared_library_2dbe0.asm": {
        "source": "src/c/list_insert.c",
        "symbol": "lot7p_list_insert_",
        "profile": "watcom-9.5b-386",
        "size": 40,
        "sha256": "f09dfe564d1341fa3f7ce7ebef67a884039d51c5e8c9d3006939f3ec5f1226de"
    },
    "src/game/shared_library_2dc62.asm": {
        "source": "src/c/run_exit_callbacks.c",
        "symbol": "lot7p_run_exit_callbacks_",
        "profile": "watcom-9.01-386",
        "size": 44,
        "sha256": "86f9b5434c2aacc32d4d86506ed05c04339deba6807c02a63471bcf184356a18",
        "abs32": [
            {
                "offset": 4,
                "symbol": "_lot7p_exit_callback_count",
                "define": "STATE_F349C",
                "target_source": "src/game/shared_library_2dc8e.asm"
            },
            {
                "offset": 12,
                "symbol": "_lot7p_exit_callback_count",
                "define": "STATE_F349C",
                "target_source": "src/game/shared_library_2dc8e.asm"
            },
            {
                "offset": 32,
                "symbol": "_lot7p_exit_callbacks",
                "define": "STATE_F34A0",
                "target_source": "src/game/shared_library_2dc8e.asm"
            }
        ]
    },
    "src/game/shared_library_2dc8e.asm": {
        "source": "src/c/register_exit_callback.c",
        "symbol": "lot7p_register_exit_callback_",
        "profile": "watcom-9.01-386",
        "size": 50,
        "sha256": "778ea40d742ff8046f8ce766c8f35b1e342da0941bec047bcb252002c6f60626",
        "abs32": [
            {
                "offset": 3,
                "symbol": "_lot7p_exit_dispatch",
                "define": "STATE_1C30",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "offset": 7,
                "symbol": "lot7p_run_exit_callbacks_",
                "define": "CODE_2DC62",
                "target_source": "src/game/shared_library_2dc62.asm"
            },
            {
                "offset": 13,
                "symbol": "_lot7p_exit_callback_count",
                "define": "STATE_F349C",
                "target_source": "src/game/shared_library_2dc62.asm"
            },
            {
                "offset": 22,
                "symbol": "_lot7p_exit_callback_count",
                "define": "STATE_F349C",
                "target_source": "src/game/shared_library_2dc62.asm"
            },
            {
                "offset": 28,
                "symbol": "_lot7p_exit_callback_count",
                "define": "STATE_F349C",
                "target_source": "src/game/shared_library_2dc62.asm"
            },
            {
                "offset": 35,
                "symbol": "_lot7p_exit_callbacks",
                "define": "STATE_F34A0",
                "target_source": "src/game/shared_library_2dc62.asm"
            }
        ]
    },
    "src/game/initialize_runtime_callbacks.asm": {
        "source": "src/c/initialize_runtime_callbacks.c",
        "symbol": "lot7p_initialize_runtime_callbacks_",
        "profile": "watcom-9.01-386",
        "size": 21,
        "sha256": "7db690c70ddc5a882e8d39d79b3ce278c988f3c0cbfeaf3b50b4375b4b188f78",
        "abs32": [
            {
                "offset": 2,
                "symbol": "_lot7p_float_output_callback",
                "define": "FLOAT_OUTPUT_CALLBACK",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "offset": 6,
                "symbol": "lot7p_format_floating_argument_",
                "define": "FLOAT_OUTPUT_HANDLER",
                "target_source": "src/game/format_floating_argument.asm"
            },
            {
                "offset": 12,
                "symbol": "_lot7p_float_input_callback",
                "define": "FLOAT_INPUT_CALLBACK",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "offset": 16,
                "symbol": "lot7p_scan_floating_argument_",
                "define": "FLOAT_INPUT_HANDLER",
                "target_source": "src/game/scan_floating_argument.asm"
            }
        ]
    },
    "src/game/close_runtime_streams_body.asm": {
        "source": "src/c/close_runtime_streams_from.c",
        "headers": [
            "src/c/strglob.h",
            "src/c/stream.h"
        ],
        "symbol": "lot7p_close_runtime_streams_from_",
        "profile": "watcom-9.01-386",
        "size": 61,
        "sha256": "1617273c76a1fbbe7bdce68485d07ec1856170e163546142959ce6d4b4c54b01",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 7,
                "symbol": "_lot7p_standard_streams",
                "define": "STANDARD_STREAMS",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 16,
                "symbol": "_lot7p_stream_list",
                "define": "STREAM_LIST",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 44,
                "symbol": "lot7p_close_stream_",
                "define": "FUNCTION_25284",
                "target_source": "src/game/close_stream.asm"
            }
        ]
    },
    "src/game/initialize_standard_streams.asm": {
        "source": "src/c/initialize_standard_streams.c",
        "headers": [
            "src/c/strglob.h",
            "src/c/stream.h"
        ],
        "symbol": "lot7p_initialize_standard_streams_",
        "profile": "watcom-9.01-386",
        "size": 61,
        "sha256": "32686ae5a9be41bbd455a559962d1f3024d0777f37170fffe3f0a4e38637cd33",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 3,
                "symbol": "_lot7p_standard_streams",
                "define": "STANDARD_STREAMS",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_allocate_memory_",
                "define": "FUNCTION_23658",
                "target_source": "src/game/allocate_memory.asm"
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "_lot7p_stream_list",
                "define": "STREAM_LIST",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 34,
                "symbol": "_lot7p_stream_list",
                "define": "STREAM_LIST",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 46,
                "symbol": "_lot7p_stderr_buffer_flags",
                "define": "STANDARD_STREAM_BUFFER_FLAGS",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 53,
                "symbol": "_lot7p_stderr_buffer_flags",
                "define": "STANDARD_STREAM_BUFFER_FLAGS",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/reopen_stream.asm": {
        "source": "src/c/reopen_stream.c",
        "headers": [
            "src/c/strglob.h",
            "src/c/stream.h"
        ],
        "symbol": "lot7p_reopen_stream_",
        "profile": "watcom-9.01-386",
        "size": 71,
        "sha256": "724749dcadf4147aa086fa9cd134f7cb846fca171dcc32cf1b36d5b8e8ac94b9",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 7,
                "symbol": "_lot7p_stream_list",
                "define": "STREAM_LIST",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 16,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 48,
                "symbol": "lot7p_close_stream_internal_",
                "define": "CLOSE_STREAM_INTERNAL",
                "target_source": "src/game/close_stream_internal.asm"
            },
            {
                "kind": "rel32",
                "offset": 64,
                "symbol": "lot7p_open_stream_handle_",
                "define": "OPEN_STREAM_HANDLE",
                "target_source": "src/game/open_stream_handle.asm"
            }
        ]
    },
    "src/game/scan_floating_argument.asm": {
        "source": "src/c/scan_floating_argument.c",
        "symbol": "lot7p_scan_floating_argument_",
        "profile": "watcom-9.5b-386",
        "size": 14,
        "sha256": "b8438c2f1114d9ef5168b6d36d345e2c7828310cb9bfa3ecb064f6994c603a93",
        "rel32": [
            {
                "offset": 6,
                "symbol": "lot7p_parse_floating_text_",
                "define": "FUNCTION_3B1B2",
                "target_source": "src/game/runtime_float_3af65.asm"
            }
        ]
    },
    "src/game/heap_tail_size.asm": {
        "source": "src/c/heap_tail_size.c",
        "symbol": "lot7p_heap_tail_size_",
        "profile": "watcom-9.01-386",
        "size": 38,
        "sha256": "cdd16c5ccd12d6b1fcf70c4fbb07d45784301c4594f49eb73a9123222a2462a5",
        "abs32": [
            {
                "offset": 3,
                "symbol": "_lot7p_heap_block_head",
                "define": "HEAP_BLOCK_HEAD",
                "target_source": "src/game/engine_data.asm"
            },
            {
                "offset": 11,
                "symbol": "_lot7p_heap_last_free_block",
                "define": "HEAP_LAST_REGION",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "offset": 24,
                "symbol": "_lot7p_program_break",
                "define": "PROGRAM_BREAK",
                "target_source": "src/game/sound_driver_data.asm"
            }
        ]
    },
    "src/game/copy_floating_result.asm": {
        "source": "src/c/copy_floating_result.c",
        "headers": ["src/c/fmtstate.h"],
        "symbol": "lot7p_copy_floating_result_",
        "profile": "watcom-9.01-386",
        "size": 68,
        "sha256": "ffebba9724b0f1fce44b86e1da5bfab9db65788101dc27c26be0fd368e6bf6f5"
    },
    "src/game/find_environment_value.asm": {
        "source": "src/c/find_environment_value.c",
        "symbol": "lot7p_find_environment_value_",
        "profile": "watcom-9.01-386",
        "size": 81,
        "sha256": "8894cfb2c14a912cb040969bf18ddae16b06a659c5ed9bf69af932417df47e53",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 11,
                "symbol": "_lot7p_environment_vector",
                "define": "ENVIRONMENT_VECTOR",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 24,
                "symbol": "lot7p_environment_string_length_",
                "define": "STRING_LENGTH",
                "target_source": "src/game/runtime_strings.asm"
            },
            {
                "kind": "rel32",
                "offset": 40,
                "symbol": "lot7p_compare_string_prefix_ignore_case_",
                "define": "COMPARE_STRING_PREFIX",
                "target_source": "src/game/compare_string_prefix_ignore_case.asm"
            }
        ]
    },
    "src/game/errno_address.asm": {
        "source": "src/c/errno_address.c",
        "symbol": "lot7p_errno_address_",
        "profile": "watcom-10.5",
        "size": 6,
        "sha256": "fc9727eae305b45d1df8a58191610014e9104fa57b472dca0dbbded60cb84d82",
        "abs32": [
            {
                "offset": 1,
                "symbol": "_lot7p_errno_value",
                "define": "ERRNO_VALUE",
                "target_source": "src/game/runtime_entry.asm"
            }
        ]
    },
    "src/game/invalid_argument_error.asm": {
        "source": "src/c/invalid_argument_error.c",
        "symbol": "lot7p_invalid_argument_error_",
        "profile": "watcom-9.01",
        "size": 17,
        "sha256": "a75edbcf385ce21f8878c4cd991dfa8dcd275d672efd2fa47ddc796d2085a679",
        "rel32": [
            {
                "offset": 1,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            }
        ]
    },
    "src/game/music_runtime_error_message.asm": {
        "source": "src/c/music_error_message.c",
        "symbol": "lot7p_music_error_message_",
        "profile": "watcom-9.5b-386-frame",
        "size": 277,
        "entry_offset": 76,
        "data_ranges": [
            [
                0,
                76
            ]
        ],
        "sha256": "ad6e1dc0a4d898bf6837f2ac9b6514583e8d21a2b4da4b03926c078d53986192",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 98,
                "symbol": "_lot7p_music_error_ok",
                "define": "STATE_FFC",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 107,
                "symbol": "_lot7p_music_error_voices_unavailable",
                "define": "STATE_1000",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 116,
                "symbol": "_lot7p_music_error_base_port",
                "define": "STATE_101C",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 125,
                "symbol": "_lot7p_music_error_irq",
                "define": "STATE_1030",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 134,
                "symbol": "_lot7p_music_error_dma",
                "define": "STATE_104C",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 143,
                "symbol": "_lot7p_music_error_os_loaded",
                "define": "STATE_1068",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 152,
                "symbol": "_lot7p_music_error_os_not_loaded",
                "define": "STATE_107C",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 161,
                "symbol": "_lot7p_music_error_card_memory",
                "define": "STATE_109C",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 170,
                "symbol": "_lot7p_music_error_dma_busy",
                "define": "STATE_10C8",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 179,
                "symbol": "_lot7p_music_error_interrupt_handlers",
                "define": "STATE_10E8",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 188,
                "symbol": "_lot7p_music_error_dma_response",
                "define": "STATE_1104",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 197,
                "symbol": "_lot7p_music_error_card_not_found",
                "define": "STATE_1124",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 206,
                "symbol": "_lot7p_music_error_card_in_use",
                "define": "STATE_1140",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 215,
                "symbol": "_lot7p_music_error_multiplex_interrupts",
                "define": "STATE_1170",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 224,
                "symbol": "_lot7p_music_error_timer",
                "define": "STATE_1194",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 233,
                "symbol": "_lot7p_music_error_patch_format",
                "define": "STATE_11B0",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 242,
                "symbol": "_lot7p_music_error_patch_version",
                "define": "STATE_11CC",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 251,
                "symbol": "_lot7p_music_error_dos",
                "define": "STATE_11EC",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 260,
                "symbol": "_lot7p_music_error_file_not_found",
                "define": "STATE_11F8",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 269,
                "symbol": "_lot7p_music_error_unknown",
                "define": "STATE_1208",
                "target_source": "src/game/shared_data.asm"
            }
        ]
    },
    "src/game/dma_error_message.asm": {
        "source": "src/c/dma_error_message.c",
        "symbol": "lot7p_dma_error_message_",
        "profile": "watcom-9.5b-386",
        "size": 76,
        "entry_offset": 16,
        "data_ranges": [[0,16]],
        "sha256": "0416385cfa11a8538dbf4298b374a735afa4ccfc4caaf5ade109a30d46e14b2b",
        "mixed32": [
            {"kind":"abs32","offset":31,"symbol":"_lot7p_dma_error","define":"DMA_ERROR","target_source":"src/game/runtime_file_and_opl_data.asm"},
            {"kind":"abs32","offset":50,"symbol":"_lot7p_dma_ok_message","define":"DMA_OK_MESSAGE","target_source":"src/game/shared_data.asm"},
            {"kind":"abs32","offset":56,"symbol":"_lot7p_dma_invalid_channel_message","define":"DMA_INVALID_CHANNEL_MESSAGE","target_source":"src/game/shared_data.asm"},
            {"kind":"abs32","offset":62,"symbol":"_lot7p_dma_reserved_channel_message","define":"DMA_RESERVED_CHANNEL_MESSAGE","target_source":"src/game/shared_data.asm"},
            {"kind":"abs32","offset":68,"symbol":"_lot7p_dma_unknown_error_message","define":"DMA_UNKNOWN_ERROR_MESSAGE","target_source":"src/game/shared_data.asm"}
        ]
    },
    "src/game/dma_validate_channel.asm": {
        "source": "src/c/dma_validate_channel.c",
        "symbol": "lot7p_dma_validate_channel_",
        "profile": "watcom-9.5b-386",
        "size": 56,
        "sha256": "8b0249407cde1d7a3f94d0d6339421609297832201b5856f494d4d112b2f5a11",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 27,
                "symbol": "_lot7p_dma_channels",
                "define": "DMA_CHANNELS",
                "target_source": "src/game/dma_channel_descriptors.asm"
            },
            {
                "kind": "abs32",
                "offset": 46,
                "symbol": "_lot7p_dma_error",
                "define": "DMA_ERROR",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            }
        ]
    },
    "src/game/voice_support_35cbc.asm": {
        "source": "src/c/voice_support_35cbc.c",
        "symbol": "lot7p_voice_support_35cbc_",
        "profile": "watcom-9.5b-frame",
        "size": 92,
        "sha256": "7109fc8ad1a64f67b94723500c3b3fcdfa1118aaab8321f0bce9b707b1d341d5",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 5,
                "symbol": "_lot7p_voice_startup_active",
                "define": "STATE_36EC",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 13,
                "symbol": "_lot7p_voice_selector_first",
                "define": "STATE_F5DA9",
                "target_source": "src/game/music_operation_316d0.asm"
            },
            {
                "kind": "rel32",
                "offset": 18,
                "symbol": "lot7p_voice_configure_first_",
                "define": "FUNCTION_35C70",
                "target_source": "src/game/voice_support_35c70.asm"
            },
            {
                "kind": "abs32",
                "offset": 38,
                "symbol": "_lot7p_voice_selector_second",
                "define": "STATE_F5DAA",
                "target_source": "src/game/music_operation_316d0.asm"
            },
            {
                "kind": "rel32",
                "offset": 43,
                "symbol": "lot7p_voice_configure_second_",
                "define": "FUNCTION_35C94",
                "target_source": "src/game/voice_support_35c94.asm"
            },
            {
                "kind": "abs32",
                "offset": 61,
                "symbol": "lot7p_voice_startup_callback_",
                "define": "CODE_35EE4",
                "target_source": "src/game/voice_support_35ee4.asm"
            },
            {
                "kind": "rel32",
                "offset": 66,
                "symbol": "lot7p_voice_support_355dc_",
                "define": "FUNCTION_355DC",
                "target_source": "src/game/voice_support_355dc.asm"
            },
            {
                "kind": "abs32",
                "offset": 84,
                "symbol": "_lot7p_voice_startup_state",
                "define": "STATE_336C",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            }
        ]
    },
    "src/game/voice_support_355dc.asm": {
        "source": "src/c/voice_support_355dc.c",
        "symbol": "lot7p_voice_support_355dc_",
        "profile": "watcom-9.5b-386-frame",
        "size": 56,
        "sha256": "97479b6958b21a343babdae79fa32cb20c7dd4f4bad509c1091eaf7013159385",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "_lot7p_voice_callback_words",
                "define": "VOICE_CALLBACK_SLOT_0",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 4
            },
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_set_voice_callback_",
                "define": "SET_VOICE_CALLBACK",
                "target_source": "src/game/set_voice_callback.asm",
                "symbol_addend": 0
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "_lot7p_voice_callback_words",
                "define": "VOICE_CALLBACK_SLOT_1",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 8
            },
            {
                "kind": "rel32",
                "offset": 31,
                "symbol": "lot7p_set_voice_callback_",
                "define": "SET_VOICE_CALLBACK",
                "target_source": "src/game/set_voice_callback.asm",
                "symbol_addend": 0
            }
        ]
    },
    "src/game/voice_support_35614.asm": {
        "source": "src/c/voice_support_35614.c",
        "symbol": "lot7p_voice_support_35614_",
        "profile": "watcom-9.5b-386-frame",
        "size": 56,
        "sha256": "97479b6958b21a343babdae79fa32cb20c7dd4f4bad509c1091eaf7013159385",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "_lot7p_voice_callback_words",
                "define": "VOICE_CALLBACK_SLOT_2",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 12
            },
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_set_voice_callback_",
                "define": "SET_VOICE_CALLBACK",
                "target_source": "src/game/set_voice_callback.asm",
                "symbol_addend": 0
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "_lot7p_voice_callback_words",
                "define": "VOICE_CALLBACK_SLOT_3",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 16
            },
            {
                "kind": "rel32",
                "offset": 31,
                "symbol": "lot7p_set_voice_callback_",
                "define": "SET_VOICE_CALLBACK",
                "target_source": "src/game/set_voice_callback.asm",
                "symbol_addend": 0
            }
        ]
    },
    "src/game/voice_support_3564c.asm": {
        "source": "src/c/voice_support_3564c.c",
        "symbol": "lot7p_voice_support_3564c_",
        "profile": "watcom-9.5b-386-frame",
        "size": 56,
        "sha256": "97479b6958b21a343babdae79fa32cb20c7dd4f4bad509c1091eaf7013159385",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3310",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 20
            },
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_set_voice_callback_",
                "define": "SET_VOICE_CALLBACK",
                "target_source": "src/game/set_voice_callback.asm",
                "symbol_addend": 0
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3314",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 24
            },
            {
                "kind": "rel32",
                "offset": 31,
                "symbol": "lot7p_set_voice_callback_",
                "define": "SET_VOICE_CALLBACK",
                "target_source": "src/game/set_voice_callback.asm",
                "symbol_addend": 0
            }
        ]
    },
    "src/game/voice_support_35684.asm": {
        "source": "src/c/voice_support_35684.c",
        "symbol": "lot7p_voice_support_35684_",
        "profile": "watcom-9.5b-386-frame",
        "size": 68,
        "sha256": "d9cd2d1a64a071246d8033e55932104417e3a4b776f5b850620e1c732778eb05",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 9,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3318",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 28
            },
            {
                "kind": "rel32",
                "offset": 14,
                "symbol": "lot7p_set_voice_callback_alternate_",
                "define": "SET_VOICE_CALLBACK_ALTERNATE",
                "target_source": "src/game/set_voice_callback_alternate.asm",
                "symbol_addend": 0
            },
            {
                "kind": "abs32",
                "offset": 37,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_331C",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 32
            },
            {
                "kind": "rel32",
                "offset": 42,
                "symbol": "lot7p_set_voice_callback_alternate_",
                "define": "SET_VOICE_CALLBACK_ALTERNATE",
                "target_source": "src/game/set_voice_callback_alternate.asm",
                "symbol_addend": 0
            }
        ]
    },

    "src/game/voice_support_356c8.asm": {
        "source": "src/c/voice_support_356c8.c",
        "symbol": "lot7p_voice_support_356c8_",
        "profile": "watcom-9.5b-386-frame",
        "size": 32,
        "sha256": "fd678924f2b006df450f5e913304c9444bcebcbb951c81c323c57cf8dc942d55",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 7,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3324",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 40
            },
            {
                "kind": "rel32",
                "offset": 12,
                "symbol": "lot7p_set_voice_callback_alternate_",
                "define": "SET_VOICE_CALLBACK_ALTERNATE",
                "target_source": "src/game/set_voice_callback_alternate.asm",
                "symbol_addend": 0
            }
        ]
    },
    "src/game/voice_support_356e8.asm": {
        "source": "src/c/voice_support_356e8.c",
        "symbol": "lot7p_voice_support_356e8_",
        "profile": "watcom-9.5b-386-frame",
        "size": 32,
        "sha256": "fd678924f2b006df450f5e913304c9444bcebcbb951c81c323c57cf8dc942d55",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 7,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3320",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 36
            },
            {
                "kind": "rel32",
                "offset": 12,
                "symbol": "lot7p_set_voice_callback_alternate_",
                "define": "SET_VOICE_CALLBACK_ALTERNATE",
                "target_source": "src/game/set_voice_callback_alternate.asm",
                "symbol_addend": 0
            }
        ]
    },
    "src/game/voice_support_35708.asm": {
        "source": "src/c/voice_support_35708.c",
        "symbol": "lot7p_voice_support_35708_",
        "profile": "watcom-9.5b-386-frame",
        "size": 32,
        "sha256": "fd678924f2b006df450f5e913304c9444bcebcbb951c81c323c57cf8dc942d55",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 7,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_32FC",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 0
            },
            {
                "kind": "rel32",
                "offset": 12,
                "symbol": "lot7p_set_voice_callback_alternate_",
                "define": "SET_VOICE_CALLBACK_ALTERNATE",
                "target_source": "src/game/set_voice_callback_alternate.asm",
                "symbol_addend": 0
            }
        ]
    },

    "src/game/initialize_voice_callbacks.asm": {
        "source": "src/c/initialize_voice_callbacks.c",
        "symbol": "lot7p_initialize_voice_callbacks_",
        "profile": "watcom-9.5b-386-frame",
        "size": 92,
        "sha256": "1bddb7ebc1aba5cd4474d43d13248ba458e76c71b7000a5bfc7bc1e433710250",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 8,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_32FC",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 0
            },
            {
                "kind": "abs32",
                "offset": 14,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3300",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 4
            },
            {
                "kind": "abs32",
                "offset": 20,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3304",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 8
            },
            {
                "kind": "abs32",
                "offset": 26,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3308",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 12
            },
            {
                "kind": "abs32",
                "offset": 32,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_330C",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 16
            },
            {
                "kind": "abs32",
                "offset": 38,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3310",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 20
            },
            {
                "kind": "abs32",
                "offset": 44,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3314",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 24
            },
            {
                "kind": "abs32",
                "offset": 50,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3318",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 28
            },
            {
                "kind": "abs32",
                "offset": 56,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_331C",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 32
            },
            {
                "kind": "abs32",
                "offset": 62,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3320",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 36
            },
            {
                "kind": "abs32",
                "offset": 68,
                "symbol": "_lot7p_voice_callback_words",
                "define": "STATE_3324",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 40
            },
            {
                "kind": "abs32",
                "offset": 74,
                "symbol": "_lot7p_voice_io_state",
                "define": "STATE_F5DBC",
                "target_source": "src/game/music_operation_316d0.asm",
                "symbol_addend": 0
            },
            {
                "kind": "abs32",
                "offset": 80,
                "symbol": "_lot7p_voice_interrupt_depth",
                "define": "STATE_32F8",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm",
                "symbol_addend": 0
            }
        ]
    },
    "src/game/validate_patch_file.asm": {
        "source": "src/c/validate_patch_file.c",
        "symbol": "lot7p_validate_patch_file_",
        "profile": "watcom-9.5b-386-frame",
        "size": 232,
        "sha256": "541589f7236dc9f55efb08bf3e4db3566f0b12db465f00989eb45e4ec2ea8b25",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 9,
                "symbol": "lot7p_patch_file_open_",
                "define": "PATCH_FILE_OPEN",
                "target_source": "src/game/patch_file_open.asm"
            },
            {
                "kind": "abs32",
                "offset": 23,
                "symbol": "_lot7p_patch_file_error",
                "define": "PATCH_FILE_ERROR",
                "target_source": "src/game/validate_patch_file.asm"
            },
            {
                "kind": "rel32",
                "offset": 61,
                "symbol": "lot7p_patch_file_read_",
                "define": "PATCH_FILE_READ",
                "target_source": "src/game/patch_file_read.asm"
            },
            {
                "kind": "rel32",
                "offset": 74,
                "symbol": "lot7p_patch_file_close_",
                "define": "PATCH_FILE_CLOSE",
                "target_source": "src/game/patch_file_close.asm"
            },
            {
                "kind": "abs32",
                "offset": 97,
                "symbol": "_lot7p_patch_signature",
                "define": "PATCH_FILE_SIGNATURE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 104,
                "symbol": "lot7p_compare_patch_signature_",
                "define": "COMPARE_STRING_LIMIT",
                "target_source": "src/game/runtime_strings.asm"
            },
            {
                "kind": "rel32",
                "offset": 115,
                "symbol": "lot7p_patch_file_close_",
                "define": "PATCH_FILE_CLOSE",
                "target_source": "src/game/patch_file_close.asm"
            },
            {
                "kind": "abs32",
                "offset": 133,
                "symbol": "_lot7p_patch_version",
                "define": "PATCH_FILE_VERSION",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 141,
                "symbol": "lot7p_compare_patch_version_",
                "define": "COMPARE_PATCH_VERSION",
                "target_source": "src/game/compare_strings_words.asm"
            },
            {
                "kind": "rel32",
                "offset": 152,
                "symbol": "lot7p_patch_file_close_",
                "define": "PATCH_FILE_CLOSE",
                "target_source": "src/game/patch_file_close.asm"
            },
            {
                "kind": "rel32",
                "offset": 183,
                "symbol": "lot7p_patch_file_read_",
                "define": "PATCH_FILE_READ",
                "target_source": "src/game/patch_file_read.asm"
            },
            {
                "kind": "rel32",
                "offset": 196,
                "symbol": "lot7p_patch_file_close_",
                "define": "PATCH_FILE_CLOSE",
                "target_source": "src/game/patch_file_close.asm"
            },
            {
                "kind": "rel32",
                "offset": 216,
                "symbol": "lot7p_patch_file_close_",
                "define": "PATCH_FILE_CLOSE",
                "target_source": "src/game/patch_file_close.asm"
            }
        ]
    },
    "src/game/patch_file_close.asm": {
        "source": "src/c/patch_file_close.c",
        "symbol": "lot7p_patch_file_close_",
        "profile": "watcom-9.5b-386-frame",
        "size": 28,
        "sha256": "3e867d79ea0c10c6302b32fabf916fb6959ed6930dbf8fdfc986408d2bd87464",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 4,
                "symbol": "lot7p_dos_close_",
                "define": "FUNCTION_3AE38",
                "target_source": "src/game/dos_close_open_helpers.asm"
            },
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "_lot7p_patch_file_error",
                "define": "PATCH_FILE_ERROR",
                "target_source": "src/game/validate_patch_file.asm"
            }
        ]
    },
    "src/game/patch_file_open.asm": {
        "source": "src/c/patch_file_open.c",
        "symbol": "lot7p_patch_file_open_",
        "profile": "watcom-9.5b-386-frame",
        "size": 44,
        "sha256": "d9e738b97a446d23f746e84679239c947a608935db4fc8afa963e896acd9c8b9",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 14,
                "symbol": "lot7p_dos_open_",
                "define": "FUNCTION_3AE47",
                "target_source": "src/game/dos_close_open_helpers.asm"
            },
            {
                "kind": "abs32",
                "offset": 20,
                "symbol": "_lot7p_patch_file_error",
                "define": "PATCH_FILE_ERROR",
                "target_source": "src/game/validate_patch_file.asm"
            }
        ]
    },
    "src/game/handle_length.asm": {
        "source": "src/c/handle_length.c",
        "symbol": "lot7p_handle_length_",
        "profile": "watcom-9.01",
        "size": 61,
        "sha256": "f250e6307deefd67ef88f1acb4e04c3dca9f3ea3feb9c3e5f939447eaf6b47dc",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 36,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 49,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            }
        ]
    },
    "src/game/patch_file_seek.asm": {
        "source": "src/c/patch_file_seek.c",
        "symbol": "lot7p_patch_file_seek_",
        "profile": "watcom-9.5b-386-frame",
        "size": 28,
        "sha256": "8448575390d728fec32a8d0ed10d5d7b8c96cd33d96b2c32bab71219144af2b6",
        "rel32": [
            {
                "offset": 4,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            }
        ]
    },
    "src/game/runtime_platform_3751e.asm": {
        "source": "src/c/integer_wrappers.c",
        "symbol": "lot7p_strtoul_",
        "profile": "watcom-9.01",
        "size": 18,
        "sha256": "26423caf44e9cd3df2fbaa268d3dbd534bc2a612ffc8adf45213f8f2c9b47d0c",
        "rel32": [
            {
                "offset": 4,
                "symbol": "lot7p_runtime_platform_373f0_",
                "define": "FUNCTION_373F0",
                "target_source": "src/game/runtime_platform_373f0.asm"
            }
        ]
    },
    "src/game/runtime_platform_373f0.asm": {
        "source": "src/c/string_to_integer.c",
        "symbol": "lot7p_runtime_platform_373f0_",
        "profile": "watcom-9.01",
        "size": 302,
        "sha256": "8fe411d768ee4135c8ef2afd8c29315cef1044d736e36a678a40cc9592512914",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 34,
                "symbol": "_lot7p_character_class",
                "define": "STATE_14A0",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 114,
                "symbol": "lot7p_errno_address_",
                "define": "FUNCTION_26546",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 170,
                "symbol": "lot7p_runtime_platform_37530_",
                "define": "FUNCTION_37530",
                "target_source": "src/game/runtime_platform_37530.asm"
            },
            {
                "kind": "rel32",
                "offset": 243,
                "symbol": "lot7p_errno_address_",
                "define": "FUNCTION_26546",
                "target_source": "src/game/errno_address.asm"
            }
        ]
    },
    "src/game/runtime_platform_37530.asm": {
        "source": "src/c/radix_value.c",
        "symbol": "lot7p_runtime_platform_37530_",
        "profile": "watcom-9.01",
        "size": 80,
        "rel32": [
            {
                "offset": 25,
                "symbol": "lot7p_ascii_lowercase_",
                "define": "FUNCTION_2DCC0",
                "target_source": "src/game/shared_library_2dcc0.asm"
            }
        ],
        "sha256": "a88c1a2a252668baa4e1e4c04ab7a22ed90685d61932410853847e36191e58b5"
    },
    "src/game/voice_support_35a80.asm": {
        "source": "src/c/voice_support_35a80.c",
        "symbol": "lot7p_voice_support_35a80_",
        "profile": "watcom-9.5b-386-frame",
        "size": 28,
        "sha256": "598755f62ba7cc7d8197266c53ea59f74b11f0ecca424ca4f88f81e67963bebc"
    },
    "src/game/music_operation_33940.asm": {
        "source": "src/c/music_operation_33940.c",
        "symbol": "lot7p_music_operation_33940_",
        "profile": "watcom-9.5b-386-frame",
        "size": 28,
        "sha256": "4349a98c2ff9a4eec6ebb9c35446ddc5a0b01959b85a22f567a6a8b65078c1a0",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 18,
                "symbol": "_lot7p_music_note_records",
                "define": "STATE_F5B42",
                "target_source": "src/game/music_operation_316d0.asm",
                "symbol_addend": 6
            }
        ]
    },
    "src/game/runtime_vector_set.asm": {
        "source": "src/c/runtime_vector_set.c",
        "symbol": "lot7p_runtime_vector_set_",
        "profile": "watcom-9.5b-386-frame",
        "size": 12,
        "sha256": "14d2627bd27d32ae6a50e5e74bf142ed5523a0e94ee4687b43d52aee8433dd6f",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 4,
                "symbol": "lot7p_runtime_set_interrupt_vector_",
                "define": "FUNCTION_2586B",
                "target_source": "src/game/runtime_entry.asm"
            }
        ]
    },
    "src/game/music_device_name.asm": {
        "source": "src/c/runtime_error_string.c",
        "symbol": "lot7p_runtime_error_string_",
        "profile": "watcom-9.5b",
        "size": 23,
        "sha256": "b673c53c264b3fb71dd736fd5442f4afae571c539a01b12d599e7a526ec6e71e",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "_lot7p_unknown_runtime_error",
                "define": "UNKNOWN_MUSIC_DEVICE_NAME",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 18,
                "symbol": "_lot7p_runtime_error_messages",
                "define": "MUSIC_DEVICE_NAMES",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            }
        ]
    },
    "src/game/music_operation_34000.asm": {
        "source": "src/c/music_operation_34000.c",
        "symbol": "lot7p_music_operation_34000_",
        "profile": "watcom-9.5b-386-frame",
        "size": 32,
        "sha256": "70cdf22fa731223ba673605819c950f704451da50635fa1984ac75cdc6002df1",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 13,
                "symbol": "lot7p_runtime_platform_36ea4_",
                "define": "FUNCTION_36EA4",
                "target_source": "src/game/runtime_platform_36ea4.asm"
            },
            {
                "kind": "rel32",
                "offset": 20,
                "symbol": "lot7p_runtime_platform_36ea4_",
                "define": "FUNCTION_36EA4",
                "target_source": "src/game/runtime_platform_36ea4.asm"
            }
        ]
    },
    "src/game/music_operation_316c4.asm": {
        "source": "src/c/music_operation_316c4.c",
        "symbol": "lot7p_music_operation_316c4_",
        "profile": "watcom-9.5b-386-frame",
        "size": 11,
        "sha256": "5dd7932f992a4e195dedb89b1387add71abc2d2f105d7c7cca50a8693c791dad"
    },
    "src/game/music_operation_320a8.asm": {
        "source": "src/c/music_operation_320a8.c",
        "symbol": "lot7p_music_operation_320a8_",
        "profile": "watcom-9.5b-386-frame",
        "size": 12,
        "sha256": "14d2627bd27d32ae6a50e5e74bf142ed5523a0e94ee4687b43d52aee8433dd6f",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 4,
                "symbol": "lot7p_runtime_platform_37378_",
                "define": "FUNCTION_37378",
                "target_source": "src/game/runtime_platform_37378.asm"
            }
        ]
    },

    "src/game/music_operation_00.asm": {
        "source": "src/c/music_operation_00.c",
        "symbol": "lot7p_music_operation_00_",
        "profile": "watcom-9.5b-386",
        "size": 8,
        "sha256": "1336f91246e8d92050cd4a1dd46e3e27dcf211b2152b929cf4f906db1b5b5f2c",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 1,
                "symbol": "lot7p_backend_music_operation_00_",
                "define": "FUNCTION_2BB18",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },
    "src/game/music_operation_01.asm": {
        "source": "src/c/music_operation_01.c",
        "symbol": "lot7p_music_operation_01_",
        "profile": "watcom-9.5b-386",
        "size": 8,
        "sha256": "1336f91246e8d92050cd4a1dd46e3e27dcf211b2152b929cf4f906db1b5b5f2c",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 1,
                "symbol": "lot7p_backend_music_operation_01_",
                "define": "FUNCTION_2BB50",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },
    "src/game/music_operation_02.asm": {
        "source": "src/c/music_operation_02.c",
        "symbol": "lot7p_music_operation_02_",
        "profile": "watcom-9.5b-386",
        "size": 8,
        "sha256": "1336f91246e8d92050cd4a1dd46e3e27dcf211b2152b929cf4f906db1b5b5f2c",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 1,
                "symbol": "lot7p_backend_music_operation_02_",
                "define": "FUNCTION_2BB20",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },
    "src/game/music_error_message.asm": {
        "source": "src/c/music_dispatch_error_message.c",
        "symbol": "lot7p_music_dispatch_error_message_",
        "profile": "watcom-9.5b-386",
        "size": 112,
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "sha256": "b1760f0f5e01946fbf9af49d79673c0232ee00b040d380f73ca09ee63214d225",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 49,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 70,
                "symbol": "_lot7p_dispatch_error_ok",
                "define": "MUSIC_OK_MESSAGE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 76,
                "symbol": "_lot7p_dispatch_error_driver",
                "define": "MUSIC_DRIVER_ERROR_MESSAGE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 82,
                "symbol": "_lot7p_dispatch_error_device",
                "define": "INVALID_MUSIC_DEVICE_MESSAGE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 88,
                "symbol": "_lot7p_dispatch_error_file",
                "define": "INVALID_MUSIC_FILE_MESSAGE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 94,
                "symbol": "_lot7p_dispatch_error_4",
                "define": "MUSIC_ERROR_MESSAGE_4",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 100,
                "symbol": "_lot7p_dispatch_error_5",
                "define": "MUSIC_ERROR_MESSAGE_5",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 106,
                "symbol": "_lot7p_dispatch_error_unknown",
                "define": "UNKNOWN_MUSIC_ERROR_MESSAGE",
                "target_source": "src/game/shared_data.asm"
            }
        ]
    },
    "src/game/fx_operation_11.asm": {
        "source": "src/c/fx_operation_11.c",
        "symbol": "lot7p_fx_operation_11_",
        "size": 208,
        "sha256": "b91925daf90e3635c7334833f56a95563250c998ddd54f1f3f37dde03e75d6ba",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 39,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 61,
                "symbol": "lot7p_fx11_backend0_",
                "define": "FUNCTION_29977",
                "target_source": "src/game/audio_backend_dispatch_29795.asm"
            },
            {
                "kind": "abs32",
                "offset": 85,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 96,
                "symbol": "lot7p_fx11_backend5_",
                "define": "FUNCTION_2A9AC",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "abs32",
                "offset": 116,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 127,
                "symbol": "lot7p_fx11_backend2_",
                "define": "FUNCTION_288D8",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "abs32",
                "offset": 147,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 158,
                "symbol": "lot7p_fx11_backend7_",
                "define": "FUNCTION_2B224",
                "target_source": "src/game/audio_backend_query_2b1d0.asm"
            },
            {
                "kind": "abs32",
                "offset": 178,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 190,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/fx_operation_05.asm": {
        "source": "src/c/fx_operation_05.c",
        "symbol": "lot7p_fx_operation_05_",
        "size": 140,
        "sha256": "49e302ed7f387d622e230d6fd7d0d08605f0c2f00e7f19b7427dee292cd8471e",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 38,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 60,
                "symbol": "lot7p_fx05_backend0_",
                "define": "FUNCTION_29B90",
                "target_source": "src/game/audio_backend_dispatch_29795.asm"
            },
            {
                "kind": "abs32",
                "offset": 81,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 91,
                "symbol": "lot7p_fx05_backend2_",
                "define": "FUNCTION_289A8",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "abs32",
                "offset": 112,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 131,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/fx_operation_04.asm": {
        "source": "src/c/fx_operation_04.c",
        "symbol": "lot7p_fx_operation_04_",
        "size": 80,
        "sha256": "98583b2871cbd71e3dc380c9668b33c3bcbd3329d23d80a4a9ba39fdea0f1219",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 4,
                "symbol": "lot7p_fx04_standard_backend_",
                "define": "TABLE_TARGET_1",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "abs32",
                "offset": 8,
                "symbol": "lot7p_fx04_backend2_",
                "define": "TABLE_TARGET_2",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "abs32",
                "offset": 20,
                "symbol": "lot7p_fx04_backend5_",
                "define": "TABLE_TARGET_5",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "lot7p_fx04_standard_backend_",
                "define": "TABLE_TARGET_6",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "abs32",
                "offset": 33,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 51,
                "symbol": "lot7p_probe_optional_fx_",
                "define": "FUNCTION_27374",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "rel32",
                "offset": 59,
                "symbol": "lot7p_fx04_standard_backend_",
                "define": "FUNCTION_2A4FE",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "rel32",
                "offset": 64,
                "symbol": "lot7p_fx04_optional_backend_",
                "define": "FUNCTION_270D4",
                "target_source": "src/game/audio_backend_26954.asm"
            }
        ]
    },
    "src/game/voice_support_35c94.asm": {
        "source": "src/c/voice_support_35c94.c",
        "symbol": "lot7p_voice_configure_second_",
        "profile": "watcom-9.5b-386-frame",
        "size": 40,
        "sha256": "1cec622e99c0e2f8d4ef0a9bd973176122ee358161427ea8c971bfe31e356c64",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 6,
                "symbol": "_lot7p_voice_index_bytes",
                "define": "STATE_32EE",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 25,
                "symbol": "lot7p_configure_voice_channel_",
                "define": "FUNCTION_36B20",
                "target_source": "src/game/runtime_platform_36b20.asm"
            }
        ]
    },
    "src/game/read_port_byte.asm": {
        "source": "src/c/read_port_byte.c",
        "symbol": "lot7p_read_port_byte_",
        "size": 8,
        "sha256": "c2fea8efd05d30a531673734e1bbf8b5af3c162cfae6bbad9160aab020bb54fc",
        "profile": "watcom-9.5b-386",
        "inline_ranges": [
            [
                3,
                3
            ]
        ]
    },
    "src/game/voice_support_35c58.asm": {
        "source": "src/c/read_port_word.c",
        "symbol": "lot7p_read_port_word_",
        "size": 9,
        "sha256": "2cfcf08c43044e1ff2f75d7ca28b346b5358a798452febc17a997033f4c9730b",
        "profile": "watcom-9.5b-386",
        "inline_ranges": [
            [
                3,
                4
            ]
        ]
    },
    "src/game/set_voice_callback.asm": {
        "source": "src/c/set_voice_callback.c",
        "symbol": "lot7p_set_voice_callback_",
        "size": 40,
        "sha256": "8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2",
        "profile": "watcom-9.5b-386-frame",
        "inline_ranges": [
            [
                15,
                7
            ]
        ]
    },
    "src/game/set_voice_callback_alternate.asm": {
        "source": "src/c/set_voice_callback_alternate.c",
        "symbol": "lot7p_set_voice_callback_alternate_",
        "size": 40,
        "sha256": "8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2",
        "profile": "watcom-9.5b-386-frame",
        "inline_ranges": [
            [
                15,
                7
            ]
        ]
    },
    "src/game/voice_support_35c70.asm": {
        "source": "src/c/voice_support_35c70.c",
        "symbol": "lot7p_voice_configure_first_",
        "profile": "watcom-9.5b-386-frame",
        "size": 36,
        "sha256": "629f5678348c7801058e613a9d6ed658aef3244b2576bcabdac9777878a7720e",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 6,
                "symbol": "_lot7p_voice_index_bytes",
                "define": "STATE_32EE",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 22,
                "symbol": "lot7p_configure_voice_channel_",
                "define": "FUNCTION_36B20",
                "target_source": "src/game/runtime_platform_36b20.asm"
            }
        ]
    },
    "src/game/voice_operation_30140.asm": {
        "source": "src/c/voice_operation_30140.c",
        "symbol": "lot7p_set_voice_runtime_flag_1_",
        "profile": "watcom-9.5b-386-frame",
        "size": 16,
        "sha256": "255ec60c2f9ff7bc351492c8b9b7d3e74a8b1f12cd699f9ecc9fab1011c4c8fa",
        "abs32": [
            {
                "offset": 6,
                "symbol": "_lot7p_voice_runtime_flag_1",
                "define": "VOICE_RUNTIME_FLAG_1",
                "target_source": "src/game/initialize_voice_runtime.asm"
            }
        ]
    },
    "src/game/available_stack_bytes.asm": {
        "source": "src/c/available_stack_bytes.c",
        "symbol": "lot7p_available_stack_bytes_",
        "profile": "watcom-9.5b-386",
        "size": 9,
        "sha256": "7afafa8779082ace037ca40484713df7031ae8d2847506fe949c6fd3a739dc6f",
        "abs32": [
            {
                "offset": 4,
                "symbol": "_lot7p_stack_bottom",
                "define": "STACK_BOTTOM",
                "target_source": "src/game/sound_driver_data.asm"
            }
        ]
    },
    "src/game/voice_support_35bfb.asm": {
        "source": "src/c/voice_critical_state.c",
        "symbol": "lot7p_increment_voice_critical_depth_",
        "size": 8,
        "sha256": "f96e680ebd6c4c5a940c97544cdd0b1a29d7e0b3d47c4e32543a62d92c29a4ab",
        "profile": "watcom-9.5b-386",
        "abs32": [
            {
                "offset": 3,
                "symbol": "_lot7p_voice_critical_depth",
                "define": "VOICE_CRITICAL_DEPTH",
                "target_source": "src/game/voice_support_35c03.asm"
            }
        ]
    },
    "src/game/voice_support_35be8.asm": {
        "source": "src/c/voice_critical_state.c",
        "symbol": "lot7p_reset_voice_critical_state_",
        "size": 19,
        "sha256": "ee5ede51b7c93fcd787b11db7c8cc36f5b0bf15392c3aa747ce4b48169cf5e50",
        "profile": "watcom-9.5b-386",
        "abs32": [
            {
                "offset": 3,
                "symbol": "_lot7p_voice_state",
                "define": "STATE_332C",
                "target_source": "src/game/runtime_voice_music_fpu_data.asm"
            },
            {
                "offset": 12,
                "symbol": "_lot7p_voice_critical_depth",
                "define": "VOICE_CRITICAL_DEPTH",
                "target_source": "src/game/voice_support_35c03.asm"
            }
        ]
    },
    "src/game/fx_operation_09.asm": {
        "source": "src/c/fx_operation_09.c",
        "symbol": "lot7p_fx_operation_09_",
        "size": 156,
        "sha256": "6c31d8e2235bccc6fab70ef4f4c394b1204171e9b24afc510489bbd9d09c5ae7",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 38,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 60,
                "symbol": "lot7p_fx09_backend0_",
                "define": "FUNCTION_29C68",
                "target_source": "src/game/audio_backend_dispatch_29795.asm"
            },
            {
                "kind": "abs32",
                "offset": 80,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 90,
                "symbol": "lot7p_fx09_backend5_",
                "define": "FUNCTION_2AB24",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "rel32",
                "offset": 107,
                "symbol": "lot7p_fx09_backend2_",
                "define": "FUNCTION_289A8",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "abs32",
                "offset": 127,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 146,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/fx_operation_01.asm": {
        "source": "src/c/fx_operation_01.c",
        "symbol": "lot7p_fx_operation_01_",
        "size": 136,
        "sha256": "d33c7790cd6b5ade874971d6be4d4bc7547f65e3bf5cb1baf608dea9edd14848",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 35,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 55,
                "symbol": "lot7p_fx01_backend0_",
                "define": "FUNCTION_2A770",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "abs32",
                "offset": 77,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 87,
                "symbol": "lot7p_fx01_backend5_",
                "define": "FUNCTION_2B1B0",
                "target_source": "src/game/audio_backend_dispatch_2ad20.asm"
            },
            {
                "kind": "rel32",
                "offset": 97,
                "symbol": "lot7p_fx01_backend2_",
                "define": "FUNCTION_28CF0",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "rel32",
                "offset": 107,
                "symbol": "lot7p_fx01_backend7_",
                "define": "FUNCTION_2B4DC",
                "target_source": "src/game/audio_backend_query_2b1d0.asm"
            },
            {
                "kind": "abs32",
                "offset": 118,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/fx_operation_12.asm": {
        "source": "src/c/fx_operation_12.c",
        "symbol": "lot7p_fx_operation_12_",
        "size": 123,
        "sha256": "90fd1758cb2b4c361129389c17d9622e418353e245f1c6ed0fb58974c40aeff6",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 35,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 53,
                "symbol": "lot7p_fx12_backend0_",
                "define": "FUNCTION_29940",
                "target_source": "src/game/audio_backend_dispatch_29795.asm"
            },
            {
                "kind": "abs32",
                "offset": 73,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 81,
                "symbol": "lot7p_fx12_backend5_",
                "define": "FUNCTION_2A9E8",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "abs32",
                "offset": 101,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 110,
                "symbol": "_lot7p_fx_error",
                "define": "FX_ERROR",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/fx_operation_10.asm": {
        "source": "src/c/fx_operation_10.c",
        "symbol": "lot7p_fx_operation_10_",
        "size": 84,
        "sha256": "63314920610eb9df28730df11fc615228571fc1b600fbd2ca380ea850bf9cb6e",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 35,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 53,
                "symbol": "lot7p_fx10_backend0_",
                "define": "FUNCTION_29917",
                "target_source": "src/game/audio_backend_dispatch_29795.asm"
            },
            {
                "kind": "rel32",
                "offset": 60,
                "symbol": "lot7p_fx10_backend5_",
                "define": "FUNCTION_2A974",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "rel32",
                "offset": 67,
                "symbol": "lot7p_fx10_backend2_",
                "define": "FUNCTION_28C34",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "rel32",
                "offset": 74,
                "symbol": "lot7p_fx10_backend7_",
                "define": "FUNCTION_2B41C",
                "target_source": "src/game/audio_backend_query_2b1d0.asm"
            }
        ]
    },
    "src/game/fx_operation_03.asm": {
        "source": "src/c/fx_operation_03.c",
        "symbol": "lot7p_fx_operation_03_",
        "size": 100,
        "sha256": "43adc2a955e16e3c2e414ab23570527b2572013a473e470f873430e4f60d07ee",
        "profile": "watcom-9.5b-386",
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 36,
                "symbol": "_lot7p_fx_device",
                "define": "FX_DEVICE",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 54,
                "symbol": "lot7p_probe_optional_fx_",
                "define": "FUNCTION_27374",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "rel32",
                "offset": 65,
                "symbol": "lot7p_fx03_backend0_",
                "define": "FUNCTION_27178",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "rel32",
                "offset": 74,
                "symbol": "lot7p_fx03_backend1_",
                "define": "FUNCTION_2A4C8",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            },
            {
                "kind": "rel32",
                "offset": 83,
                "symbol": "lot7p_fx03_backend2_",
                "define": "FUNCTION_28A68",
                "target_source": "src/game/audio_backend_query_28820.asm"
            },
            {
                "kind": "rel32",
                "offset": 92,
                "symbol": "lot7p_fx03_backend5_",
                "define": "FUNCTION_2ABD0",
                "target_source": "src/game/audio_backend_dispatch_29ebd.asm"
            }
        ]
    },
    "src/game/initialize_heap_growth.asm": {
        "source": "src/c/initialize_heap_growth.c",
        "symbol": "lot7p_initialize_heap_growth_",
        "size": 11,
        "sha256": "ad9412c67bfa2c3f927e6bd5bc26507f274591365e12e80e077dbd5a1945cb86",
        "profile": "watcom-9.5b-386",
        "abs32": [
            {
                "offset": 2,
                "symbol": "_lot7p_heap_grow_size",
                "define": "HEAP_GROW_SIZE",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            }
        ]
    },
    "src/game/music_operation_3208c.asm": {
        "source": "src/c/register_music_callback.c",
        "symbol": "lot7p_register_music_callback_",
        "size": 28,
        "sha256": "cbc0a1b8b0fc7a9d84da5f843133a2f9d6c01474af4149b34875a367d177d2b6",
        "profile": "watcom-9.5b-386-frame",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "lot7p_music_callback_31f4c_",
                "define": "CODE_31F4C",
                "target_source": "src/game/music_operation_31f4c.asm"
            },
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_native_music_37184_",
                "define": "FUNCTION_37184",
                "target_source": "src/game/runtime_platform_37184.asm"
            }
        ]
    },
    "src/game/configure_music_callbacks_1.asm": {
        "source": "src/c/configure_music_callbacks_1.c",
        "symbol": "lot7p_configure_music_callbacks_1_",
        "size": 160,
        "sha256": "1524c3f683ac59360c9b914410f621f92647f78165cf3c6f5a9b4475fe4d2a20",
        "profile": "watcom-9.5b-386",
        "headers": [
            "src/c/musiccfg.h"
        ],
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 6,
                "symbol": "lot7p_probe_music_backend_1_",
                "define": "FUNCTION_2DAE8",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 28,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 36,
                "symbol": "lot7p_music1_slot0_",
                "define": "CODE_2DB28",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 43,
                "symbol": "lot7p_music1_slot1_",
                "define": "CODE_2DB40",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 50,
                "symbol": "lot7p_music1_slot2_",
                "define": "CODE_2DB54",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 57,
                "symbol": "lot7p_music1_slot3_",
                "define": "CODE_2DB68",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 64,
                "symbol": "lot7p_music1_slot4_",
                "define": "CODE_2DB7C",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 71,
                "symbol": "lot7p_music1_slot5_",
                "define": "CODE_2DB88",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "abs32",
                "offset": 78,
                "symbol": "lot7p_music1_slot6_",
                "define": "CODE_2DB94",
                "target_source": "src/game/audio_library_2da30.asm"
            },
            {
                "kind": "rel32",
                "offset": 100,
                "symbol": "lot7p_probe_optional_music_",
                "define": "FUNCTION_27374",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "rel32",
                "offset": 109,
                "symbol": "lot7p_initialize_optional_music_",
                "define": "FUNCTION_274DC",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "abs32",
                "offset": 116,
                "symbol": "lot7p_music_optional_slot9_",
                "define": "CODE_272C8",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "abs32",
                "offset": 123,
                "symbol": "lot7p_music_optional_slot10_",
                "define": "CODE_27224",
                "target_source": "src/game/audio_backend_26954.asm"
            },
            {
                "kind": "rel32",
                "offset": 130,
                "symbol": "lot7p_install_music_configuration_",
                "define": "FUNCTION_2BB58",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            },
            {
                "kind": "abs32",
                "offset": 150,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            }
        ]
    },
    "src/game/configure_music_callbacks_2.asm": {
        "source": "src/c/configure_music_callbacks_2.c",
        "size": 128,
        "sha256": "baf486e7f2d0deed08594d96cf38539b58420523c7fe304801b803cef10bdd99",
        "symbol": "lot7p_configure_music_callbacks_2_",
        "profile": "watcom-9.5b-386",
        "headers": [
            "src/c/musiccfg.h"
        ],
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 5,
                "symbol": "lot7p_probe_music_backend_2_",
                "define": "FUNCTION_2D8E4",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 27,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 36,
                "symbol": "lot7p_music2_slot0_",
                "define": "CODE_2D76C",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 43,
                "symbol": "lot7p_music2_slot1_",
                "define": "CODE_2D710",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 50,
                "symbol": "lot7p_music2_slot3_",
                "define": "CODE_2D77C",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 57,
                "symbol": "lot7p_music2_slot4_",
                "define": "CODE_2D6D4",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 64,
                "symbol": "lot7p_music2_slot6_",
                "define": "CODE_2D784",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 71,
                "symbol": "lot7p_music2_slot9_",
                "define": "CODE_2D7A4",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "abs32",
                "offset": 78,
                "symbol": "lot7p_music2_slot10_",
                "define": "CODE_2D7CC",
                "target_source": "src/game/audio_backend_query_2d180.asm"
            },
            {
                "kind": "rel32",
                "offset": 97,
                "symbol": "lot7p_install_music_configuration_",
                "define": "FUNCTION_2BB58",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            },
            {
                "kind": "abs32",
                "offset": 117,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            }
        ]
    },
    "src/game/select_music_device.asm": {
        "source": "src/c/select_music_device.c",
        "headers": ["src/c/musiccfg.h"],
        "symbol": "lot7p_select_music_device_",
        "profile": "watcom-9.5b-386",
        "size": 108,
        "entry_offset": 32,
        "data_ranges": [
            [
                0,
                32
            ]
        ],
        "sha256": "f086a96539d4dbaaff144c069b0c519fc6930df342cc9dcc8b6c7f0e844d3073",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 36,
                "symbol": "_lot7p_music_device",
                "define": "MUSIC_DEVICE",
                "target_source": "src/game/set_music_control.asm"
            },
            {
                "kind": "abs32",
                "offset": 54,
                "symbol": "_lot7p_music_configuration",
                "define": "MUSIC_CONFIGURATION",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "rel32",
                "offset": 59,
                "symbol": "lot7p_configure_music_callbacks_0_",
                "define": "FUNCTION_247BC",
                "target_source": "src/game/configure_music_callbacks_0.asm"
            },
            {
                "kind": "abs32",
                "offset": 66,
                "symbol": "_lot7p_music_configuration",
                "define": "MUSIC_CONFIGURATION",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "rel32",
                "offset": 71,
                "symbol": "lot7p_configure_music_callbacks_1_",
                "define": "FUNCTION_24870",
                "target_source": "src/game/configure_music_callbacks_1.asm"
            },
            {
                "kind": "abs32",
                "offset": 78,
                "symbol": "_lot7p_music_configuration",
                "define": "MUSIC_CONFIGURATION",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "rel32",
                "offset": 83,
                "symbol": "lot7p_configure_music_callbacks_2_",
                "define": "FUNCTION_24910",
                "target_source": "src/game/configure_music_callbacks_2.asm"
            },
            {
                "kind": "abs32",
                "offset": 101,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            }
        ]
    },
    "src/game/music_operation_04.asm": {
            "source": "src/c/music_operation_04.c",
            "symbol": "lot7p_music_operation_04_",
            "profile": "watcom-9.5b-386",
            "size": 108,
            "entry_offset": 32,
            "data_ranges": [
                    [
                            0,
                            32
                    ]
            ],
            "sha256": "8328fe6f1bcb09165456c50d40bd91fa9448d73465496806dc6947a49ad1d3f0",
            "mixed32": [
                    {
                            "kind": "abs32",
                            "offset": 36,
                            "symbol": "_lot7p_music_device",
                            "define": "MUSIC_DEVICE",
                            "target_source": "src/game/set_music_control.asm"
                    },
                    {
                            "kind": "rel32",
                            "offset": 54,
                            "symbol": "lot7p_backend_stop_loop_state_",
                            "define": "FUNCTION_2BB60",
                            "target_source": "src/game/audio_backend_dispatch_2b608.asm"
                    },
                    {
                            "kind": "rel32",
                            "offset": 61,
                            "symbol": "lot7p_backend_music_operation_04_",
                            "define": "FUNCTION_2BBB8",
                            "target_source": "src/game/audio_backend_dispatch_2b608.asm"
                    },
                    {
                            "kind": "abs32",
                            "offset": 81,
                            "symbol": "_lot7p_music_error",
                            "define": "MUSIC_ERROR",
                            "target_source": "src/game/start_music_fade.asm"
                    },
                    {
                            "kind": "abs32",
                            "offset": 99,
                            "symbol": "_lot7p_music_error",
                            "define": "MUSIC_ERROR",
                            "target_source": "src/game/start_music_fade.asm"
                    }
            ]
    },
    "src/game/music_operation_03.asm": {
        "source": "src/c/music_operation_03.c",
        "symbol": "lot7p_music_operation_03_",
        "profile": "watcom-9.5b-386",
        "size": 8,
        "sha256": "1336f91246e8d92050cd4a1dd46e3e27dcf211b2152b929cf4f906db1b5b5f2c",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 1,
                "symbol": "lot7p_backend_music_operation_03_",
                "define": "FUNCTION_2BB34",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },

    "src/game/reset_music_error.asm": {
        "source": "src/c/reset_music_error.c",
        "symbol": "lot7p_reset_music_error_",
        "profile": "watcom-9.5b-386",
        "size": 20,
        "sha256": "8d9b18ae398c77527083c3e08c9ad553ec72d481b07d67aae1a09c600ee6e363",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 2,
                "symbol": "lot7p_backend_stop_music_",
                "define": "FUNCTION_2BB60",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            },
            {
                "kind": "abs32",
                "offset": 12,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/start_music_fade.asm"
            }
        ]
    },
    "src/game/set_music_control.asm": {
        "source": "src/c/set_music_control.c",
        "symbol": "lot7p_set_music_control_",
        "profile": "watcom-9.5b",
        "size": 32,
        "sha256": "ba36407cb75e48df3e1d784a08dad9fdd5097c9f62bf494af86b51bdede3bbc4",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 20,
                "symbol": "_lot7p_music_device",
                "define": "MUSIC_DEVICE",
                "target_source": "src/game/get_music_control.asm"
            },
            {
                "kind": "rel32",
                "offset": 27,
                "symbol": "lot7p_backend_set_music_control_",
                "define": "FUNCTION_2BA90",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },
    "src/game/get_music_control.asm": {
        "source": "src/c/get_music_control.c",
        "symbol": "lot7p_get_music_control_",
        "profile": "watcom-9.5b",
        "size": 16,
        "sha256": "f2a103625500032cb9f4c2c919851c96af1d0d623ff972703b8f28becad5d6f4",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 2,
                "symbol": "_lot7p_music_device",
                "define": "MUSIC_DEVICE",
                "target_source": "src/game/set_music_control.asm"
            },
            {
                "kind": "rel32",
                "offset": 9,
                "symbol": "lot7p_backend_get_music_control_",
                "define": "FUNCTION_2BAEC",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },

    "src/game/start_music_fade.asm": {
        "source": "src/c/start_music_fade.c",
        "symbol": "lot7p_start_music_fade_",
        "profile": "watcom-9.5b",
        "size": 200,
        "sha256": "1029e5b366283c0ad199f2a539a6897326d9bda1b40bcdf74d84aac50f27af77",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 9,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/cancel_music_fade.asm"
            },
            {
                "kind": "rel32",
                "offset": 24,
                "symbol": "lot7p_remove_task_",
                "define": "REMOVE_TASK",
                "target_source": "src/game/remove_task.asm"
            },
            {
                "kind": "abs32",
                "offset": 30,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/cancel_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 58,
                "symbol": "_lot7p_music_device",
                "define": "MUSIC_DEVICE",
                "target_source": "src/game/set_music_control.asm"
            },
            {
                "kind": "rel32",
                "offset": 74,
                "symbol": "lot7p_backend_get_music_control_",
                "define": "GET_MUSIC_CONTROL",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            },
            {
                "kind": "abs32",
                "offset": 97,
                "symbol": "_lot7p_fade_ticks",
                "define": "FADE_TICKS_REMAINING",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "abs32",
                "offset": 115,
                "symbol": "_lot7p_fade_last",
                "define": "FADE_LAST_VALUE",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "abs32",
                "offset": 121,
                "symbol": "_lot7p_fade_target",
                "define": "FADE_TARGET",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "abs32",
                "offset": 132,
                "symbol": "_lot7p_fade_accumulator",
                "define": "FADE_ACCUMULATOR",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "abs32",
                "offset": 147,
                "symbol": "_lot7p_fade_step",
                "define": "FADE_STEP",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "abs32",
                "offset": 152,
                "symbol": "lot7p_music_fade_tick_",
                "define": "MUSIC_FADE_CALLBACK",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "rel32",
                "offset": 157,
                "symbol": "lot7p_create_task_",
                "define": "CREATE_TASK",
                "target_source": "src/game/create_task.asm"
            },
            {
                "kind": "abs32",
                "offset": 162,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/cancel_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 172,
                "symbol": "_lot7p_music_error",
                "define": "MUSIC_ERROR",
                "target_source": "src/game/reset_music_error.asm"
            },
            {
                "kind": "rel32",
                "offset": 188,
                "symbol": "lot7p_activate_tasks_",
                "define": "ACTIVATE_TASKS",
                "target_source": "src/game/activate_tasks.asm"
            }
        ]
    },
    "src/game/music_fade_tick.asm": {
        "source": "src/c/music_fade_tick.c",
        "symbol": "lot7p_music_fade_tick_",
        "profile": "watcom-9.5b-386",
        "size": 104,
        "sha256": "2faecebdf4e34d697e79eabf1ec53f4426cfde5c7a6084eff17dabe91922173e",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 8,
                "symbol": "_lot7p_fade_step",
                "define": "FADE_STEP",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 14,
                "symbol": "_lot7p_fade_accumulator",
                "define": "FADE_ACCUMULATOR",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 22,
                "symbol": "_lot7p_fade_ticks",
                "define": "FADE_TICKS_REMAINING",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 28,
                "symbol": "_lot7p_fade_accumulator",
                "define": "FADE_ACCUMULATOR",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 37,
                "symbol": "_lot7p_fade_target",
                "define": "FADE_TARGET",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "rel32",
                "offset": 42,
                "symbol": "lot7p_backend_set_music_control_",
                "define": "SET_MUSIC_CONTROL",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            },
            {
                "kind": "rel32",
                "offset": 49,
                "symbol": "lot7p_remove_task_",
                "define": "REMOVE_TASK",
                "target_source": "src/game/remove_task.asm"
            },
            {
                "kind": "abs32",
                "offset": 55,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/cancel_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 63,
                "symbol": "_lot7p_fade_last",
                "define": "FADE_LAST_VALUE",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 77,
                "symbol": "_lot7p_fade_ticks",
                "define": "FADE_TICKS_REMAINING",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "abs32",
                "offset": 86,
                "symbol": "_lot7p_fade_last",
                "define": "FADE_LAST_VALUE",
                "target_source": "src/game/start_music_fade.asm"
            },
            {
                "kind": "rel32",
                "offset": 91,
                "symbol": "lot7p_backend_set_music_control_",
                "define": "SET_MUSIC_CONTROL",
                "target_source": "src/game/audio_backend_dispatch_2b608.asm"
            }
        ]
    },
    "src/game/cancel_music_fade.asm": {
        "source": "src/c/cancel_music_fade.c",
        "symbol": "lot7p_cancel_music_fade_",
        "profile": "watcom-9.5b",
        "size": 30,
        "sha256": "4f2dfffdb13b85b123e94d7dba715b83e8d79b9cd4e70086db16d9b5b55665ef",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 4,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/music_fade_tick.asm"
            },
            {
                "kind": "rel32",
                "offset": 17,
                "symbol": "lot7p_remove_task_",
                "define": "REMOVE_TASK",
                "target_source": "src/game/remove_task.asm"
            },
            {
                "kind": "abs32",
                "offset": 23,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/music_fade_tick.asm"
            }
        ]
    },
    "src/game/music_fade_active.asm": {
        "source": "src/c/music_fade_active.c",
        "symbol": "lot7p_music_fade_active_",
        "profile": "watcom-9.5b",
        "size": 16,
        "sha256": "567e003e82df2e922e55dd226e2a8f5fec9c8e60cbf376f7e90f8906356dd5e0",
        "abs32": [
            {
                "offset": 2,
                "symbol": "_lot7p_music_fade_task",
                "define": "MUSIC_FADE_TASK",
                "target_source": "src/game/cancel_music_fade.asm"
            }
        ]
    },
    "src/game/runtime_float_3ae5c.asm": {
        "source": "src/c/format_exponent.c",
        "symbol": "lot7p_format_exponent_",
        "profile": "watcom-9.01-386",
        "size": 162,
        "sha256": "954c8c9103a1edc70fbf2bd1bd66280df46236d70aa19fd94620b79fdce9bad0"
    },
    "src/game/shared_library_2e17c.asm": {
        "source": "src/c/format_fixed_point.c",
        "headers": [
            "src/c/fmtstate.h"
        ],
        "symbol": "lot7p_format_fixed_point_",
        "profile": "watcom-9.01",
        "size": 205,
        "sha256": "c87d20d42617ad3ea7a9d77f1123210638a3f12b228da501fe51cec865a07b5a",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 55,
                "symbol": "lot7p_signed_integer_to_string_",
                "define": "FUNCTION_2519D",
                "target_source": "src/game/signed_integer_to_ascii.asm"
            }
        ]
    },
    "src/game/shared_library_2e116.asm": {
        "source": "src/c/format_hex_field.c",
        "symbol": "lot7p_format_hex_field_",
        "profile": "watcom-9.01-loops",
        "size": 102,
        "sha256": "24f0f1a2f137658f7fa6d98bbc6bfbc6d36ea2aa474f448a5ac051ed1a266aad",
        "rel32": [
            {
                "offset": 17,
                "symbol": "lot7p_signed_integer_to_string_",
                "define": "FUNCTION_2519D",
                "target_source": "src/game/signed_integer_to_ascii.asm"
            }
        ]
    },
    "src/game/shared_library_2e636.asm": {
        "source": "src/c/format_uppercase.c",
        "symbol": "lot7p_format_uppercase_",
        "profile": "watcom-9.01",
        "size": 24,
        "sha256": "a81990a3200259b2768df8773d2f0d9ecf29fbfe689d7ce59c8513e642a27bfb",
        "rel32": [
            {
                "offset": 13,
                "symbol": "lot7p_ascii_uppercase_",
                "define": "FUNCTION_2F414",
                "target_source": "src/game/ascii_uppercase.asm"
            }
        ]
    },
    "src/game/shared_library_2df93.asm": {
        "source": "src/c/format_parse_specifier.c",
        "headers": [
            "src/c/fmtstate.h"
        ],
        "symbol": "lot7p_format_parse_specifier_",
        "profile": "watcom-9.01",
        "size": 250,
        "sha256": "75ae26ce0448331df59d0163fe7ca5b7de0e4d2dce72d003122f57d8d8d32404"
    },
    "src/game/shared_library_2e08d.asm": {
        "source": "src/c/format_parse_specifier.c",
        "headers": [
            "src/c/fmtstate.h"
        ],
        "symbol": "lot7p_format_parse_flags_",
        "profile": "watcom-9.01",
        "size": 70,
        "sha256": "c37d2a475a76b70db1d427c6128f60757287c40fa6de1741252749f6e2ee04e9"
    },
    "src/game/shared_library_2e64e.asm": {
        "source": "src/c/write_stream_character.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_write_text_byte_",
        "profile": "watcom-9.01",
        "size": 153,
        "sha256": "e1b176cbf39f40ef290f7763880ae07cca552acf6aff2fb092629a093cc9f9ca",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 11,
                "symbol": "lot7p_errno_address_",
                "define": "FUNCTION_26546",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 44,
                "symbol": "lot7p_allocate_stream_buffer_",
                "define": "FUNCTION_26552",
                "target_source": "src/game/allocate_stream_buffer.asm"
            },
            {
                "kind": "rel32",
                "offset": 94,
                "symbol": "lot7p_flush_stream_",
                "define": "FUNCTION_2649B",
                "target_source": "src/game/flush_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 138,
                "symbol": "lot7p_flush_stream_",
                "define": "FUNCTION_2649B",
                "target_source": "src/game/flush_stream.asm"
            }
        ]
    },
    "src/game/read_stream_line.asm": {
        "source": "src/c/read_stream_line.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_read_stream_line_",
        "profile": "watcom-9.01",
        "size": 96,
        "sha256": "b81eede13b052cccdbe579873d0a0b079c1ef017d0c23bcd6f5d357b45051590",
        "rel32": [
            {
                "offset": 34,
                "symbol": "lot7p_read_stream_byte_",
                "define": "READ_STREAM_BYTE",
                "target_source": "src/game/read_stream_byte.asm"
            }
        ]
    },
    "src/game/shared_library_2e0d3.asm": {
        "source": "src/c/far_string_length.c",
        "symbol": "lot7p_far_string_length_",
        "profile": "watcom-9.01",
        "size": 34,
        "sha256": "bcf10ac4f64ba5a4e8a16deac6e4f2faafa2f0b6a5c60a255c1c39a5924ea74f"
    },
    "src/game/scan_parse_specifier.asm": {
        "source": "src/c/scan_parse_specifier.c",
        "symbol": "lot7p_scan_parse_specifier_",
        "profile": "watcom-9.01",
        "headers": [
            "src/c/scanctx.h"
        ],
        "size": 205,
        "sha256": "b7882e9f0086aedbb1061a20281ced6fa0d282bf792be75b7b6478d133ea44ab",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 70,
                "symbol": "_lot7p_character_class",
                "define": "CHARACTER_CLASS_TABLE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 108,
                "symbol": "_lot7p_character_class",
                "define": "CHARACTER_CLASS_TABLE",
                "target_source": "src/game/shared_data.asm"
            }
        ]
    },
    "src/game/ascii_to_integer.asm": {
        "source": "src/c/ascii_to_integer.c",
        "symbol": "lot7p_ascii_to_integer_",
        "profile": "watcom-9.01",
        "size": 81,
        "sha256": "5b51c1454152441b4b3075c80b7178da5617075fdaebbbb84f7e36d856f15c5b",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 12,
                "symbol": "_lot7p_character_class",
                "define": "CHARACTER_CLASS_TABLE",
                "target_source": "src/game/shared_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 46,
                "symbol": "_lot7p_character_class",
                "define": "CHARACTER_CLASS_TABLE",
                "target_source": "src/game/shared_data.asm"
            }
        ]
    },
    "src/game/scan_skip_whitespace.asm": {
        "source": "src/c/scan_skip_whitespace.c",
        "symbol": "lot7p_scan_skip_whitespace_",
        "profile": "watcom-9.01-386",
        "headers": ["src/c/scanctx.h"],
        "size": 49,
        "sha256": "6b41a754726e0875a3fe28a6504420a46a7a6ab4bb71968319097d667cea7c5a",
        "mixed32": [{"kind": "abs32", "offset": 20,
                     "symbol": "_lot7p_character_class", "define": "CHARACTER_CLASS_TABLE",
                     "target_source": "src/game/shared_data.asm"}]
    },
    "src/game/scan_read_limited.asm": {
        "source": "src/c/scan_read_limited.c",
        "symbol": "lot7p_scan_read_limited_",
        "profile": "watcom-9.01-386",
        "size": 30,
        "sha256": "ffe5107b172aad44a571b95842fa8f75523d83b7ac073e6403c063fcb83afc57",
        "headers": [
            "src/c/scanctx.h"
        ]
    },
    "src/game/scan_decode_hex_digit.asm": {
        "source": "src/c/scan_decode_hex_digit.c",
        "symbol": "lot7p_scan_decode_hex_digit_",
        "profile": "watcom-9.01-386",
        "size": 39,
        "sha256": "fa35a8e7498fb898dad16ee0bff9a5daeb588316eb3870c7c8382e816216dfc1",
        "rel32": [
            {
                "offset": 15,
                "symbol": "lot7p_ascii_lowercase_",
                "define": "LOWERCASE_BYTE",
                "target_source": "src/game/shared_library_2dcc0.asm"
            }
        ]
    },

    "src/game/set_dos_error.asm": {
        "source": "src/c/set_dos_error.c",
        "symbol": "lot7p_set_dos_error_",
        "profile": "watcom-9.01-386",
        "size": 103,
        "sha256": "05de7872cf24a218ea15d4b9c7ca18190c71ab63788075b14c3db267b3b86342",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 10,
                "symbol": "_lot7p_dos_error_value",
                "define": "DOS_ERROR_VALUE",
                "target_source": "src/game/dos_error_address.asm"
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "_lot7p_dos_major_version",
                "define": "DOS_MAJOR_VERSION",
                "target_source": "src/game/sound_driver_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 70,
                "symbol": "_lot7p_dos_error_table",
                "define": "DOS_ERROR_TABLE",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 89,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            }
        ]
    },
    "src/game/get_handle_flags.asm": {
        "source": "src/c/get_handle_flags.c",
        "symbol": "lot7p_get_handle_flags_",
        "profile": "watcom-9.01",
        "size": 75,
        "sha256": "38a4e6d027eef555ec04692b12b46d9d4a2ee016f888aaa5c830d9539f2d42d6",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 6,
                "symbol": "_lot7p_handle_table_count",
                "define": "HANDLE_TABLE_COUNT",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 24,
                "symbol": "_lot7p_handle_flags",
                "define": "HANDLE_FLAGS_POINTER",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            },
            {
                "kind": "rel32",
                "offset": 46,
                "symbol": "lot7p_is_terminal_",
                "define": "IS_TERMINAL",
                "target_source": "src/game/is_terminal.asm"
            },
            {
                "kind": "abs32",
                "offset": 55,
                "symbol": "_lot7p_handle_flags",
                "define": "HANDLE_FLAGS_POINTER",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            },
            {
                "kind": "abs32",
                "offset": 65,
                "symbol": "_lot7p_handle_flags",
                "define": "HANDLE_FLAGS_POINTER",
                "target_source": "src/game/runtime_file_and_opl_data.asm"
            }
        ]
    },
    "src/game/shared_library_2dcce.asm": {
        "source": "src/c/allocate_stream_slot.c",
        "headers": [
            "src/c/stream.h",
            "src/c/strglob.h"
        ],
        "symbol": "lot7p_allocate_stream_slot_",
        "profile": "watcom-9.01",
        "size": 140,
        "sha256": "4104345cbecd047983274375d57c079daa2986091fbfed77e48672a36c0fe2fe",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 3,
                "symbol": "_lot7p_standard_streams",
                "define": "STATE_1C84",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 21,
                "symbol": "lot7p_allocate_memory_",
                "define": "FUNCTION_23658",
                "target_source": "src/game/allocate_memory.asm"
            },
            {
                "kind": "rel32",
                "offset": 30,
                "symbol": "lot7p_errno_address_",
                "define": "FUNCTION_26546",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "abs32",
                "offset": 49,
                "symbol": "_lot7p_stream_list",
                "define": "STATE_F3520",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 56,
                "symbol": "_lot7p_stream_list",
                "define": "STATE_F3520",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 76,
                "symbol": "_lot7p_standard_streams_end",
                "define": "STATE_1E8C",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 88,
                "symbol": "lot7p_allocate_memory_",
                "define": "FUNCTION_23658",
                "target_source": "src/game/allocate_memory.asm"
            },
            {
                "kind": "abs32",
                "offset": 111,
                "symbol": "_lot7p_stream_list",
                "define": "STATE_F3520",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 118,
                "symbol": "_lot7p_stream_list",
                "define": "STATE_F3520",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 125,
                "symbol": "lot7p_errno_address_",
                "define": "FUNCTION_26546",
                "target_source": "src/game/errno_address.asm"
            }
        ]
    },
    "src/game/open_stream_handle.asm": {
        "source": "src/c/open_stream_handle.c",
        "symbol": "lot7p_open_stream_handle_",
        "profile": "watcom-9.01",
        "size": 197,
        "sha256": "1572e82ed2d51b50c5747fa217ae90319d08851fff014bbd60a78ed77d3004d6",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 10,
                "symbol": "lot7p_parse_stream_mode_",
                "define": "PARSE_STREAM_MODE",
                "target_source": "src/game/parse_stream_mode.asm"
            },
            {
                "kind": "rel32",
                "offset": 22,
                "symbol": "lot7p_ascii_lowercase_",
                "define": "LOWERCASE_BYTE",
                "target_source": "src/game/shared_library_2dcc0.asm"
            },
            {
                "kind": "rel32",
                "offset": 65,
                "symbol": "lot7p_open_shared_handle_",
                "define": "OPEN_SHARED_HANDLE",
                "target_source": "src/game/open_shared_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 124,
                "symbol": "lot7p_open_shared_handle_",
                "define": "OPEN_SHARED_HANDLE",
                "target_source": "src/game/open_shared_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 154,
                "symbol": "lot7p_seek_stream_",
                "define": "SEEK_STREAM",
                "target_source": "src/game/seek_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 167,
                "symbol": "lot7p_release_stream_slot_",
                "define": "RELEASE_STREAM_SLOT",
                "target_source": "src/game/shared_library_2dd5a.asm"
            },
            {
                "kind": "rel32",
                "offset": 189,
                "symbol": "lot7p_initialize_stream_mode_",
                "define": "LINK_STREAM_SLOT",
                "target_source": "src/game/shared_library_2dd7e.asm"
            }
        ],
        "headers": [
            "src/c/stream.h"
        ]
    },
    "src/game/open_shared_stream.asm": {
        "source": "src/c/open_shared_stream.c",
        "symbol": "lot7p_open_shared_stream_",
        "profile": "watcom-9.01",
        "size": 27,
        "sha256": "155f71895f1306a19da482df8ff7bc50a4ce1c87ddb2f1a4c5fe8293b8cbc9c6",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 7,
                "symbol": "lot7p_allocate_stream_slot_",
                "define": "ALLOCATE_STREAM_SLOT",
                "target_source": "src/game/shared_library_2dcce.asm"
            },
            {
                "kind": "rel32",
                "offset": 20,
                "symbol": "lot7p_open_stream_handle_",
                "define": "OPEN_STREAM_HANDLE",
                "target_source": "src/game/open_stream_handle.asm"
            }
        ]
    },
    "src/game/shared_library_2dd5a.asm": {
        "source": "src/c/release_stream_slot.c",
        "symbol": "lot7p_release_stream_slot_",
        "profile": "watcom-9.01",
        "size": 36,
        "sha256": "b8cf9699bdff9e5e7e056cfd6664e5a1456234482eee56d7ead01be82b3c869d",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 5,
                "symbol": "_lot7p_stream_list",
                "define": "STATE_F3520",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 29,
                "symbol": "lot7p_release_memory_",
                "define": "FUNCTION_23A08",
                "target_source": "src/game/release_memory.asm"
            }
        ],
        "headers": [
            "src/c/stream.h",
            "src/c/strglob.h"
        ]
    },

    "src/game/make_temp_name.asm": {
        "source": "src/c/make_temp_name.c",
        "symbol": "lot7p_make_temp_name_",
        "profile": "watcom-9.01",
        "size": 107,
        "sha256": "89cdaf038bd4074e45e7306bd05f8f4795fd1f5609b29f5cb7ad2418ece030fe",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 9,
                "symbol": "lot7p_temp_name_seed_",
                "define": "TEMP_NAME_SEED",
                "target_source": "src/game/shared_library_2dda3.asm"
            },
            {
                "kind": "rel32",
                "offset": 38,
                "symbol": "lot7p_hex_digit_",
                "define": "HEX_DIGIT",
                "target_source": "src/game/hex_digit.asm"
            },
            {
                "kind": "rel32",
                "offset": 62,
                "symbol": "lot7p_hex_digit_",
                "define": "HEX_DIGIT",
                "target_source": "src/game/hex_digit.asm"
            },
            {
                "kind": "rel32",
                "offset": 75,
                "symbol": "lot7p_hex_digit_",
                "define": "HEX_DIGIT",
                "target_source": "src/game/hex_digit.asm"
            }
        ]
    },
    "src/game/parse_stream_mode.asm": {
        "source": "src/c/parse_stream_mode.c",
        "headers": [
            "src/c/stream.h",
            "src/c/strglob.h"
        ],
        "symbol": "lot7p_parse_stream_mode_",
        "profile": "watcom-9.01",
        "size": 181,
        "sha256": "ceb2167bb2c5c76c7b4b9d1b2abe50eb3c833ccd3d49768f9acdd0ef83e33981",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 18,
                "symbol": "lot7p_ascii_lowercase_",
                "define": "LOWERCASE_BYTE",
                "target_source": "src/game/shared_library_2dcc0.asm"
            },
            {
                "kind": "rel32",
                "offset": 38,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "abs32",
                "offset": 83,
                "symbol": "_lot7p_default_stream_translation",
                "define": "DEFAULT_STREAM_TRANSLATION",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "abs32",
                "offset": 135,
                "symbol": "_lot7p_default_stream_translation",
                "define": "DEFAULT_STREAM_TRANSLATION",
                "target_source": "src/game/runtime_initialized_state.asm"
            }
        ]
    },
    "src/game/flush_streams_with_flags.asm": {
        "source": "src/c/flush_streams_with_flags.c",
        "headers": [
            "src/c/stream.h",
            "src/c/strglob.h"
        ],
        "symbol": "lot7p_flush_streams_with_flags_",
        "profile": "watcom-9.01",
        "size": 47,
        "sha256": "76802ecf7ce8822c689afbf7984ef6bbc20c003ed1325f1eb40884eb179ff400",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 7,
                "symbol": "_lot7p_stream_list",
                "define": "STREAM_LIST",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 31,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            }
        ]
    },
    "src/game/close_stream_internal.asm": {
        "source": "src/c/close_stream_internal.c",
        "headers": [
            "src/c/stream.h",
            "src/c/strglob.h"
        ],
        "symbol": "lot7p_close_stream_internal_",
        "profile": "watcom-9.01",
        "size": 155,
        "sha256": "1ed1da1e8d1b86a539f32ff5e024305f9077cccbdfce9e11a66faa5d177b4c57",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 13,
                "symbol": "_lot7p_stream_list",
                "define": "STREAM_LIST",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 57,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 66,
                "symbol": "lot7p_tell_stream_",
                "define": "TELL_STREAM",
                "target_source": "src/game/tell_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 83,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 91,
                "symbol": "lot7p_close_handle_",
                "define": "CLOSE_HANDLE",
                "target_source": "src/game/close_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 107,
                "symbol": "lot7p_release_memory_",
                "define": "RELEASE_MEMORY",
                "target_source": "src/game/release_memory.asm"
            },
            {
                "kind": "rel32",
                "offset": 133,
                "symbol": "lot7p_make_temp_name_",
                "define": "MAKE_TEMP_NAME",
                "target_source": "src/game/make_temp_name.asm"
            },
            {
                "kind": "rel32",
                "offset": 141,
                "symbol": "lot7p_remove_file_",
                "define": "DELETE_FILE",
                "target_source": "src/game/shared_library_2dda9.asm"
            }
        ]
    },
    "src/game/seek_stream.asm": {
        "source": "src/c/seek_stream.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_seek_stream_",
        "profile": "watcom-9.01",
        "size": 385,
        "sha256": "014c3a9009ccfb80b79bd84754b227029c98d69e19a53644081b11de18a201bb",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 38,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 43,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 72,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 108,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 133,
                "symbol": "lot7p_allocate_stream_buffer_",
                "define": "ALLOCATE_STREAM_BUFFER",
                "target_source": "src/game/allocate_stream_buffer.asm"
            },
            {
                "kind": "rel32",
                "offset": 152,
                "symbol": "lot7p_refill_stream_",
                "define": "REFILL_STREAM",
                "target_source": "src/game/refill_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 195,
                "symbol": "lot7p_tell_stream_",
                "define": "TELL_STREAM",
                "target_source": "src/game/tell_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 258,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 275,
                "symbol": "lot7p_tell_handle_",
                "define": "TELL_HANDLE",
                "target_source": "src/game/tell_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 321,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 367,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            }
        ]
    },
    "src/game/write_stream_items.asm": {
        "source": "src/c/write_stream_items.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_write_stream_items_",
        "profile": "watcom-9.01",
        "size": 346,
        "sha256": "886f7e1470c71a8f277b56c7ba8296200f709556ab511bc84e829907fd58770f",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 22,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 66,
                "symbol": "lot7p_allocate_stream_buffer_",
                "define": "ALLOCATE_STREAM_BUFFER",
                "target_source": "src/game/allocate_stream_buffer.asm"
            },
            {
                "kind": "rel32",
                "offset": 138,
                "symbol": "lot7p_write_handle_",
                "define": "WRITE_HANDLE",
                "target_source": "src/game/write_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 147,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 191,
                "symbol": "lot7p_copy_bytes_",
                "define": "COPY_BYTES",
                "target_source": "src/game/copy_bytes.asm"
            },
            {
                "kind": "rel32",
                "offset": 221,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 275,
                "symbol": "lot7p_write_text_byte_",
                "define": "WRITE_TEXT_BYTE",
                "target_source": "src/game/shared_library_2e64e.asm"
            },
            {
                "kind": "rel32",
                "offset": 309,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            }
        ]
    },
    "src/game/read_stream_items.asm": {
        "source": "src/c/read_stream_items.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_read_stream_items_",
        "profile": "watcom-9.01",
        "size": 265,
        "sha256": "6395b9d9abedce459deef911b7ac473cb87d14533a782fa8057cb4c1bbdd519c",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 17,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 61,
                "symbol": "lot7p_allocate_stream_buffer_",
                "define": "ALLOCATE_STREAM_BUFFER",
                "target_source": "src/game/allocate_stream_buffer.asm"
            },
            {
                "kind": "rel32",
                "offset": 112,
                "symbol": "lot7p_copy_bytes_",
                "define": "COPY_BYTES",
                "target_source": "src/game/copy_bytes.asm"
            },
            {
                "kind": "rel32",
                "offset": 171,
                "symbol": "lot7p_read_stream_handle_",
                "define": "READ_STREAM_HANDLE",
                "target_source": "src/game/read_stream_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 209,
                "symbol": "lot7p_refill_stream_",
                "define": "REFILL_STREAM",
                "target_source": "src/game/refill_stream.asm"
            },
            {
                "kind": "rel32",
                "offset": 231,
                "symbol": "lot7p_read_text_byte_",
                "define": "READ_TEXT_BYTE",
                "target_source": "src/game/read_text_byte.asm"
            }
        ]
    },
    "src/game/flush_stream.asm": {
        "source": "src/c/flush_stream.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_flush_stream_",
        "profile": "watcom-9.01",
        "size": 171,
        "sha256": "5e7404ab89e2751675287a9185edb82b4c8b6febec0c0a204f4b21cb6f4ec8b1",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 15,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 71,
                "symbol": "lot7p_raw_write_handle_",
                "define": "RAW_WRITE_HANDLE",
                "target_source": "src/game/raw_write_handle.asm"
            },
            {
                "kind": "rel32",
                "offset": 81,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 137,
                "symbol": "lot7p_seek_handle_",
                "define": "SEEK_HANDLE",
                "target_source": "src/game/seek_handle.asm"
            }
        ]
    },
    "src/game/read_unbuffered_byte.asm": {
        "source": "src/c/read_unbuffered_byte.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_read_unbuffered_byte_",
        "profile": "watcom-9.01",
        "size": 34,
        "sha256": "9e9d7c7562b0ce520588b710d1010f896137d3515f2e58c3eb71c5fe56561dda",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 4,
                "symbol": "lot7p_refill_stream_",
                "define": "REFILL_STREAM",
                "target_source": "src/game/refill_stream.asm"
            }
        ]
    },
    "src/game/read_stream_byte.asm": {
        "source": "src/c/read_stream_byte.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_read_stream_byte_",
        "profile": "watcom-9.01",
        "size": 110,
        "sha256": "55a1d137db9c8fa4a23a4a00b02cd430d1a39c7042890c8a05ee704abded1d7e",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 10,
                "symbol": "lot7p_errno_address_",
                "define": "ERRNO_ADDRESS",
                "target_source": "src/game/errno_address.asm"
            },
            {
                "kind": "rel32",
                "offset": 41,
                "symbol": "lot7p_read_unbuffered_byte_",
                "define": "READ_UNBUFFERED_BYTE",
                "target_source": "src/game/read_unbuffered_byte.asm"
            },
            {
                "kind": "rel32",
                "offset": 79,
                "symbol": "lot7p_read_unbuffered_byte_",
                "define": "READ_UNBUFFERED_BYTE",
                "target_source": "src/game/read_unbuffered_byte.asm"
            }
        ]
    },
    "src/game/refill_stream.asm": {
        "source": "src/c/refill_stream.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_refill_stream_",
        "profile": "watcom-9.01",
        "size": 159,
        "sha256": "8ea6945983b35d1188819235e13136b2adeaa04bbcd5e609a574480096d95df7",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 12,
                "symbol": "lot7p_allocate_stream_buffer_",
                "define": "ALLOCATE_STREAM_BUFFER",
                "target_source": "src/game/allocate_stream_buffer.asm"
            },
            {
                "kind": "rel32",
                "offset": 34,
                "symbol": "lot7p_flush_streams_with_flags_",
                "define": "FLUSH_STREAMS_WITH_FLAGS",
                "target_source": "src/game/flush_streams_with_flags.asm"
            },
            {
                "kind": "rel32",
                "offset": 76,
                "symbol": "lot7p_read_console_input_",
                "define": "READ_CONSOLE_INPUT",
                "target_source": "src/game/read_console_input.asm"
            },
            {
                "kind": "rel32",
                "offset": 120,
                "symbol": "lot7p_read_stream_handle_",
                "define": "READ_STREAM_HANDLE",
                "target_source": "src/game/read_stream_handle.asm"
            }
        ]
    },
    "src/game/shared_library_2dcc0.asm": {
        "source": "src/c/ascii_lowercase.c",
        "symbol": "lot7p_ascii_lowercase_",
        "profile": "watcom-9.01",
        "size": 14,
        "sha256": "12faceab764ccdbbbeeaffb3213def7775e07263b5d2a97f620a888f07514172"
    },
    "src/game/read_text_byte.asm": {
        "source": "src/c/read_text_byte.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_read_text_byte_",
        "profile": "watcom-9.01",
        "size": 83,
        "sha256": "691288cf27403cc257404ba539e547368cb5b616fbad7db3bf9115972a568282",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 14,
                "symbol": "lot7p_read_unbuffered_byte_",
                "define": "READ_UNBUFFERED_BYTE",
                "target_source": "src/game/read_unbuffered_byte.asm"
            },
            {
                "kind": "rel32",
                "offset": 51,
                "symbol": "lot7p_read_unbuffered_byte_",
                "define": "READ_UNBUFFERED_BYTE",
                "target_source": "src/game/read_unbuffered_byte.asm"
            }
        ]
    },
    "src/game/allocate_stream_buffer.asm": {
        "source": "src/c/allocate_stream_buffer.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_allocate_stream_buffer_",
        "profile": "watcom-9.01",
        "size": 107,
        "sha256": "eced90740e2aca9666b0fbbcbace7ec1e3f782771060fc62a2a83d8b9e7193ac",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 4,
                "symbol": "lot7p_initialize_stream_mode_",
                "define": "INITIALIZE_STREAM_MODE",
                "target_source": "src/game/shared_library_2dd7e.asm"
            },
            {
                "kind": "rel32",
                "offset": 55,
                "symbol": "lot7p_allocate_memory_",
                "define": "ALLOCATE_MEMORY",
                "target_source": "src/game/allocate_memory.asm"
            }
        ]
    },
    "src/game/shared_library_2dd7e.asm": {
        "source": "src/c/initialize_stream_mode.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_initialize_stream_mode_",
        "profile": "watcom-9.01",
        "size": 37,
        "sha256": "398920b6929ab64cf84263d85f67855913318a114e1bee02734fc1148f0c17a5",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 13,
                "symbol": "lot7p_is_terminal_",
                "define": "FUNCTION_2E945",
                "target_source": "src/game/is_terminal.asm"
            }
        ]
    },
    "src/game/tell_stream.asm": {
        "source": "src/c/tell_stream.c",
        "headers": [
            "src/c/stream.h"
        ],
        "symbol": "lot7p_tell_stream_",
        "profile": "watcom-9.01",
        "size": 44,
        "sha256": "3a38ca6a031b28ea35788d7f32c3c2241b7e42ba2f53c080e1976b9d59d21c69",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 8,
                "symbol": "lot7p_tell_handle_",
                "define": "TELL_HANDLE",
                "target_source": "src/game/tell_handle.asm"
            }
        ]
    },
    "src/game/open_stream.asm": {
        "source": "src/c/open_stream.c",
        "symbol": "lot7p_open_stream_",
        "profile": "watcom-9.01",
        "size": 10,
        "sha256": "045103f36bfd743ce16629ec5dfd659b73c8195cafe4c50e715d5e628c13511d",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 4,
                "symbol": "lot7p_open_shared_stream_",
                "define": "OPEN_SHARED_STREAM",
                "target_source": "src/game/open_shared_stream.asm"
            }
        ]
    },
    "src/game/close_stream.asm": {
        "source": "src/c/close_stream.c",
        "symbol": "lot7p_close_stream_",
        "profile": "watcom-9.01",
        "size": 34,
        "sha256": "1d2dff000a34cde2aa78a36b9575bcef3b2ef861a4cbedd0f5465ed7cac24e66",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 9,
                "symbol": "lot7p_close_stream_internal_",
                "define": "CLOSE_STREAM_INTERNAL",
                "target_source": "src/game/close_stream_internal.asm"
            },
            {
                "kind": "rel32",
                "offset": 18,
                "symbol": "lot7p_release_stream_slot_",
                "define": "RELEASE_STREAM_SLOT",
                "target_source": "src/game/shared_library_2dd5a.asm"
            }
        ]
    },
    "src/game/print_formatted.asm": {
        "source": "src/c/print_formatted.c",
        "symbol": "lot7p_print_formatted_",
        "profile": "watcom-9.01",
        "size": 36,
        "sha256": "3ac945bbce800ac90ed72425d267c33e92321910c532aa54739f8ffb3f915262",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 12,
                "symbol": "_lot7p_printf_stream",
                "define": "PRINTF_STREAM",
                "target_source": "src/game/runtime_initialized_state.asm"
            },
            {
                "kind": "rel32",
                "offset": 26,
                "symbol": "lot7p_format_stream_",
                "define": "FORMAT_STREAM",
                "target_source": "src/game/format_stream.asm"
            }
        ]
    },
    "src/game/format_stream.asm": {
        "source": "src/c/format_stream.c",
        "headers": ["src/c/formatcb.h", "src/c/stream.h"],
        "symbol": "lot7p_format_stream_",
        "profile": "watcom-9.01",
        "size": 115,
        "sha256": "416772adcb4fdfd8209e639dfa2fa0c7edf5855671f675bb4c862f32abc658cb",
        "mixed32": [
            {
                "kind": "rel32",
                "offset": 31,
                "symbol": "lot7p_allocate_stream_buffer_",
                "define": "ALLOCATE_STREAM_BUFFER",
                "target_source": "src/game/allocate_stream_buffer.asm"
            },
            {
                "kind": "abs32",
                "offset": 57,
                "symbol": "lot7p_format_emit_byte_",
                "define": "FORMAT_EMIT_BYTE",
                "target_source": "src/game/format_emit_byte.asm"
            },
            {
                "kind": "rel32",
                "offset": 64,
                "symbol": "lot7p_format_output_",
                "define": "FORMAT_OUTPUT",
                "target_source": "src/game/shared_library_2ddae.asm"
            },
            {
                "kind": "rel32",
                "offset": 85,
                "symbol": "lot7p_flush_stream_",
                "define": "FLUSH_STREAM",
                "target_source": "src/game/flush_stream.asm"
            }
        ]
    },
    "src/game/shared_library_2dda9.asm": {
        "source": "src/c/remove_file.c",
        "symbol": "lot7p_remove_file_",
        "size": 5,
        "sha256": "e8ebd827d1f36d7cfa5e5220610aa6370284d1589989363f48ac40166362d449",
        "rel32": [
            {
                "offset": 1,
                "symbol": "lot7p_delete_file_",
                "define": "FUNCTION_34971",
                "target_source": "src/game/delete_file.asm"
            }
        ]
    },
    "src/game/format_buffer_variadic.asm": {
        "source": "src/c/format_buffer.c",
        "headers": ["src/c/formatcb.h"],
        "symbol": "lot7p_format_buffer_",
        "profile": "watcom-9.01",
        "size": 51,
        "sha256": "db705a409a78a623e0187eda6d226c980f4cb7669c87a8ccb8384b6a0c8d4760",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 23,
                "symbol": "lot7p_buffer_emit_byte_",
                "define": "BUFFER_EMIT_BYTE",
                "target_source": "src/game/buffer_emit_byte.asm"
            },
            {
                "kind": "rel32",
                "offset": 33,
                "symbol": "lot7p_format_output_",
                "define": "FORMAT_OUTPUT",
                "target_source": "src/game/shared_library_2ddae.asm"
            }
        ]
    },
    "src/game/campaign_format_buffer_variadic.asm": {
        "source": "src/c/format_buffer.c",
        "headers": ["src/c/formatcb.h"],
        "symbol": "lot7p_format_buffer_",
        "profile": "watcom-9.01",
        "size": 51,
        "sha256": "db705a409a78a623e0187eda6d226c980f4cb7669c87a8ccb8384b6a0c8d4760",
        "mixed32": [
            {
                "kind": "abs32",
                "offset": 23,
                "symbol": "lot7p_buffer_emit_byte_",
                "define": "BUFFER_EMIT_BYTE",
                "target_source": "src/game/campaign_buffer_emit_byte.asm"
            },
            {
                "kind": "rel32",
                "offset": 33,
                "symbol": "lot7p_format_output_",
                "define": "FORMAT_OUTPUT",
                "target_source": "src/game/shared_library_2ddae.asm"
            }
        ]
    },
    "src/game/scan_string.asm": {
        "source": "src/c/scan_string.c",
        "symbol": "lot7p_scan_string_",
        "profile": "watcom-9.01",
        "size": 34,
        "sha256": "47b8b0edeb026193f7f5388d7019eb8235b042cebf1899affbda867124c61ec0",
        "rel32": [
            {
                "offset": 24,
                "symbol": "lot7p_scan_string_variadic_",
                "define": "SCAN_STRING_VARIADIC",
                "target_source": "src/game/scan_string_variadic.asm"
            }
        ]
    },
    "src/game/unsigned_integer_to_ascii.asm": {
        "source": "src/c/unsigned_integer_to_string.c",
        "symbol": "lot7p_unsigned_integer_to_string_",
        "profile": "watcom-9.01",
        "size": 79,
        "sha256": "ea284874e6a4ab22d0358ea1f25a17e4d75c8811a08baa91289705cd45d2ccf3",
        "abs32": [
            {
                "offset": 36,
                "symbol": "_lot7p_integer_digits",
                "define": "DIGITS_TABLE",
                "target_source": "src/game/integer_digits.asm"
            }
        ]
    },
    "src/game/signed_integer_to_ascii.asm": {
        "source": "src/c/signed_integer_to_string.c",
        "symbol": "lot7p_signed_integer_to_string_",
        "profile": "watcom-9.01",
        "size": 27,
        "sha256": "bddc3155bbc998cfbe855c8081b1e698a28db7f5966655a3cce521b60329f8b3",
        "rel32": [
            {
                "offset": 19,
                "symbol": "lot7p_unsigned_integer_to_string_",
                "define": "UNSIGNED_INTEGER_TO_ASCII",
                "target_source": "src/game/unsigned_integer_to_ascii.asm"
            }
        ]
    },
    "src/game/format_emit_byte.asm": {
        "source": "src/c/format_emit_byte.c",
        "headers": ["src/c/formatcb.h", "src/c/fmtstate.h"],
        "symbol": "lot7p_format_emit_byte_",
        "profile": "watcom-9.01",
        "size": 17,
        "sha256": "d6ac734cb1e17e20f6e64d65e0206da38988bcc663342bcc2f69b6c5b94dba6f",
        "rel32": [{"offset": 8, "symbol": "lot7p_write_text_byte_",
                   "define": "WRITE_TEXT_BYTE", "target_source": "src/game/shared_library_2e64e.asm"}],
    },
    "src/game/runtime_noop.asm": {
        "source": "src/c/empty_callback.c",
        "symbol": "lot7p_empty_callback_",
        "size": 1,
        "sha256": "ae3f4619b0413d70d3004b9131c3752153074e45725be13b9a148978895e359e",
    },
    "src/game/voice_support_35c21.asm": {
        "source": "src/c/empty_callback.c",
        "symbol": "lot7p_empty_callback_",
        "size": 1,
        "sha256": "ae3f4619b0413d70d3004b9131c3752153074e45725be13b9a148978895e359e",
    },
    "src/game/runtime_zero_result.asm": {
        "source": "src/c/runtime_zero_result.c",
        "symbol": "lot7p_runtime_zero_result_",
        "size": 3,
        "sha256": "251447ee91a9067dcd6ab96703133f617565974cd6c4819021760c4688c91abf",
    },
    "src/game/buffer_emit_byte.asm": {
        "source": "src/c/buffer_emit_byte.c",
        "headers": ["src/c/formatcb.h"],
        "symbol": "lot7p_buffer_emit_byte_",
        "profile": "watcom-9.01",
        "size": 14,
        "sha256": "d32141fef1fb39b8b6434770fc9f4d965064aa13f3aed7d48087011f114d6575",
    },
    "src/game/campaign_buffer_emit_byte.asm": {
        "source": "src/c/buffer_emit_byte.c",
        "headers": ["src/c/formatcb.h"],
        "symbol": "lot7p_buffer_emit_byte_",
        "profile": "watcom-9.01",
        "size": 14,
        "sha256": "d32141fef1fb39b8b6434770fc9f4d965064aa13f3aed7d48087011f114d6575",
    },
    "src/game/heap_expand.asm": {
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
    "src/game/sound_driver_data.asm": {
        "source": "src/c/sound_driver_data.c",
        "symbol": "_lot7p_sound_driver_defaults",
        "kind": "data",
        "storage": "data",
        "le_object": 2,
        "size": 2044,
        "sha256": "ddf9657bd43482f26565c5d105adfcc2a1bc883d053117bb330ab1a6011d3258",
    },
    "src/game/shared_data.asm": {
        "source": "src/c/shared_data.c",
        "symbol": "_lot7p_shared_data",
        "kind": "data",
        "storage": "data",
        "le_object": 2,
        "size": 4008,
        "sha256": "de5cfd3efdf92e3ac9a74627b88c5b090c8ba086790c8fbce777f3d377d3d9bc",
    },
    "src/game/audio_backend_tables.asm": {
        "source": "src/c/audio_backend_tables.c",
        "symbol": "_lot7p_audio_backend_tables",
        "kind": "data",
        "size": 220,
        "sha256": "000ea339154d3272bd4d54a545101e4bda9f88ac56f41362fe7e9a5c899ceef4",
    },
    "src/game/audio_irq_tables_27b60.asm": {
        "source": "src/c/audio_irq_tables.c",
        "symbol": "_lot7p_audio_irq_tables",
        "kind": "data",
        "size": 64,
        "sha256": "4db8f569c8effdc51d7b732e16ca6cc1d2135c14509a4393b1600e29c25f6bce",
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
    "src/game/compare_strings_ignore_case.asm": {
        "source": "src/c/compare_strings_ignore_case.c",
        "symbol": "lot7p_compare_strings_ignore_case_",
        "profile": "watcom-9.01",
        "size": 55,
        "sha256": "08f06f39dc0a31255acc90c2a2398fefc8815c97b5975818746aaf694546cb44",
    },
    "src/game/compare_string_prefix_ignore_case.asm": {
        "source": "src/c/compare_string_prefix_ignore_case.c",
        "symbol": "lot7p_compare_string_prefix_ignore_case_",
        "profile": "watcom-9.01",
        "size": 66,
        "sha256": "5f3bbe2e0c2e8db5222e53f7db332da55db22219292b9d531643c7103ec51fc8",
    },
    "src/game/signed_integer_to_string_late.asm": {
        "source": "src/c/signed_integer_to_string.c",
        "symbol": "lot7p_signed_integer_to_string_",
        "profile": "watcom-9.01",
        "size": 27,
        "sha256": "bddc3155bbc998cfbe855c8081b1e698a28db7f5966655a3cce521b60329f8b3",
        "rel32": [{"offset": 19, "symbol": "lot7p_unsigned_integer_to_string_",
                   "define": "FUNCTION_349C3", "target_source": "src/game/unsigned_integer_to_string_late.asm"}],
    },
    "src/game/unsigned_integer_to_string_late.asm": {
        "source": "src/c/unsigned_integer_to_string.c",
        "symbol": "lot7p_unsigned_integer_to_string_",
        "profile": "watcom-9.01",
        "size": 79,
        "sha256": "ea284874e6a4ab22d0358ea1f25a17e4d75c8811a08baa91289705cd45d2ccf3",
        "abs32": [{"offset": 36, "symbol": "_lot7p_integer_digits",
                   "define": "INTEGER_DIGITS", "target_source": "src/game/scan_integer_digits.asm"}],
    },
    "src/game/copy_string_padded.asm": {
        "source": "src/c/copy_string_padded.c",
        "symbol": "lot7p_copy_string_padded_",
        "profile": "watcom-9.01",
        "size": 38,
        "sha256": "5a4ea80b7d4f43eca7980b89066619f1bb070c8f7c9e4a897b767000b2df5e55",
    },
    "src/game/scan_string_variadic.asm": {
        "source": "src/c/scan_string_variadic.c",
        "symbol": "lot7p_scan_string_variadic_",
        "profile": "watcom-9.01",
        "headers": ["src/c/scanctx.h"],
        "size": 35,
        "sha256": "a638bad9bea8868e8e80d205d3a97d9e349607451510efb76bbb6ef1ef4c675b",
        "mixed32": [
            {"kind": "abs32", "offset": 9, "symbol": "lot7p_scan_string_read_byte_",
             "define": "CODE_2F422", "target_source": "src/game/scan_string_read_byte.asm"},
            {"kind": "abs32", "offset": 22, "symbol": "lot7p_scan_string_unread_byte_",
             "define": "CODE_2F43F", "target_source": "src/game/scan_string_unread_byte.asm"},
            {"kind": "rel32", "offset": 27, "symbol": "lot7p_scan_formatted_input_",
             "define": "SCAN_FORMATTED", "target_source": "src/game/scan_formatted_input.asm"},
        ],
    },
    "src/game/scan_string_read_byte.asm": {
        "source": "src/c/scan_string_read_byte.c",
        "symbol": "lot7p_scan_string_read_byte_",
        "profile": "watcom-9.01",
        "headers": ["src/c/scanctx.h"],
        "size": 29,
        "sha256": "59a949ec954e112b3946e095aeae7acc8716ae23391ccd958465a9efc90403e9",
    },
    "src/game/scan_string_unread_byte.asm": {
        "source": "src/c/scan_string_unread_byte.c",
        "symbol": "lot7p_scan_string_unread_byte_",
        "profile": "watcom-9.01",
        "headers": ["src/c/scanctx.h"],
        "size": 4,
        "sha256": "7b45794b251d1f851cb7fc0557c6e98d5b2ccef84c8af4eddfbea128fb72f545",
    },
}


CALLBACK_INLINE_PUBLICS={
    'src/c/set_voice_callback.c':'lot7p_set_voice_callback_',
    'src/c/set_voice_callback_alternate.c':'lot7p_set_voice_callback_alternate_',
}
CALLBACK_INLINE_PRAGMA='#pragma aux lot7p_store_callback_critical = "pushf" "cli" "mov [ebx],edx" "popf" parm [ebx] [edx] modify exact []'


INLINE_ASSEMBLY_FORMS={source:dict(symbol=public,size=40,
    sha256='8f640d557a0710f0abf9231f2422eb5da925409b2c33a12599b9aae98645e3c2',
    profile='watcom-9.5b-386-frame',inline_ranges=[[15,7]],directives=[CALLBACK_INLINE_PRAGMA])
    for source,public in CALLBACK_INLINE_PUBLICS.items()}
INLINE_ASSEMBLY_FORMS.update({'src/c/read_port_byte.c': {'symbol': 'lot7p_read_port_byte_', 'size': 8, 'sha256': 'c2fea8efd05d30a531673734e1bbf8b5af3c162cfae6bbad9160aab020bb54fc', 'profile': 'watcom-9.5b-386', 'inline_ranges': [[3, 3]], 'directives': ['#pragma aux lot7p_port_in = "sub eax,eax" "in al,dx" parm [edx] value [eax] modify exact [eax]']}, 'src/c/read_port_word.c': {'symbol': 'lot7p_read_port_word_', 'size': 9, 'sha256': '2cfcf08c43044e1ff2f75d7ca28b346b5358a798452febc17a997033f4c9730b', 'profile': 'watcom-9.5b-386', 'inline_ranges': [[3, 4]], 'directives': ['#pragma aux lot7p_port_in = "sub eax,eax" "in ax,dx" parm [edx] value [eax] modify exact [eax]']}})


def inline_assembly_ranges(entry):
    """Accept only source/object/range combinations qualified as inline forms."""
    ranges=entry.get('inline_ranges',[]);form=INLINE_ASSEMBLY_FORMS.get(entry.get('source'))
    if form is None:
        if ranges!=[]:raise ValueError('Unqualified inline assembly attribution')
        return []
    if (any(entry.get(k)!=form[k] for k in ('symbol','size','sha256','profile','inline_ranges')) or
            type(entry.get('size')) is not int or any(type(v) is not int for r in ranges for v in r) or
            entry.get('kind','code')!='code' or entry.get('storage','code')!='code' or entry.get('le_object',1)!=1 or
            entry.get('data_ranges',[])!=[] or entry.get('entry_offset',0)!=0 or entry.get('headers',[])!=[] or
            any(k in entry for k in ('rel32','abs32','mixed32'))):
        raise ValueError('Wrong qualified inline assembly attribution')
    return ranges


def inline_source_text(data):
    """Normalize C preprocessing tokens without treating literals as comments."""
    text=data.decode('ascii')
    trigraphs={'=':'#','/':'\\',"'":'^','(':'[',')':']','!':'|','<':'{','>':'}','-':'~'}
    text=re.sub(r"\?\?([=/'()!<>-])",lambda m:trigraphs[m[1]],text)
    text=text.replace('\r\n','\n').replace('\r','\n')
    text=text.replace('\\\n','')
    out=[];i=0
    while i<len(text):
        if text.startswith('//',i):
            end=text.find('\n',i+2);i=len(text) if end<0 else end;out.append(' ')
        elif text.startswith('/*',i):
            end=text.find('*/',i+2)
            if end<0:raise ValueError('Unterminated C comment')
            # One preprocessing space also retains token boundaries when the
            # comment separates pragma/aux or spans physical lines.
            out.append(' ');i=end+2
        elif text[i] in ('"',"'"):
            start=i;quote=text[i];i+=1
            while i<len(text):
                if text[i]=='\\':i+=2
                elif text[i]==quote:i+=1;break
                elif text[i]=='\n':raise ValueError('Newline in C literal')
                else:i+=1
            else:raise ValueError('Unterminated C literal')
            out.append(text[start:i])
        else:out.append(text[i]);i+=1
    return ''.join(out)


def validate_inline_assembly(entry,source,headers=()):
    """Accept register-only aux contracts and the pinned balanced hardware block."""
    ranges=inline_assembly_ranges(entry)
    allowed=INLINE_ASSEMBLY_FORMS[entry['source']]['directives'] if ranges else []
    contents='\n'.join(inline_source_text(data) for data in [source,*headers])
    space=r'[ \t\f\v]'
    directive=space+r'*(?:#|%:)'+space+r'*'
    macros=set(re.findall(r'^'+directive+r'define'+space+r'+([A-Za-z_]\w*)',contents,re.M))
    register=r'(?:e[abcd]x|e[sd]i|e[bs]p|[abcd][xlh]|[cdefgs]s|8087)'
    group=r'\[\s*(?:'+register+r'(?:\s+'+register+r')*)?\s*\]'
    contract=(r'(?:(?:parm(?:\s+(?:caller|routine))?\s*(?:'+group+r'\s*)+)|'
              r'(?:value\s*'+group+r'\s*)|(?:modify(?:\s+exact)?\s*'+group+r'\s*))+')
    handwritten=[]
    for line in re.findall(r'^'+directive+r'pragma\b[^\n]*',contents,re.M):
        line=line.strip()
        if macros.intersection(re.findall(r'\b[A-Za-z_]\w*\b',line)):
            raise ValueError('Macro-expanded assembly pragmas require qualification')
        if re.match(directive+r'pragma'+space+r'+aux\b',line) is None:continue
        if line in allowed:
            handwritten.append(line)
            continue
        match=re.fullmatch(directive+r'pragma'+space+r'+aux'+space+r'+[A-Za-z_]\w*\s*(?:=\s*)?(.*)',line)
        if match is None or re.fullmatch(contract,match[1]) is None:
            raise ValueError('Unqualified inline assembly pragma')
    if re.search(r'\b(?:__asm|_asm|asm|_Pragma|__pragma)\b',contents):raise ValueError('Unqualified inline assembly statement')
    if handwritten!=allowed:
        raise ValueError('Unqualified inline assembly pragma')


def c_byte_kinds(entry):
    """Mark bounded compiler-generated constants within a complete CODE span."""
    kind=entry.get('kind','code')
    if kind not in ('code','data'):raise ValueError('Unsupported C attribution kind')
    size=entry['size']
    if type(size) is not int or size<1:raise ValueError('Invalid C attribution size')
    labels=bytearray([1 if kind=='code' else 2])*size
    ranges=entry.get('data_ranges',[])
    if not isinstance(ranges,list) or (ranges and kind!='code'):raise ValueError('Invalid C constant ranges')
    end=0
    for row in ranges:
        if (not isinstance(row,list) or len(row)!=2 or any(type(v) is not int for v in row)
                or row[0]<end or row[1]<1 or row[0]+row[1]>size):
            raise ValueError('C constant ranges must be ordered, disjoint and bounded')
        start,length=row;end=start+length;labels[start:end]=bytes([2])*length
    end=0
    for start,length in inline_assembly_ranges(entry):
        if start<end or length<1 or start+length>size or any(tag!=1 for tag in labels[start:start+length]):
            raise ValueError('Inline assembly must cover disjoint bounded instructions')
        end=start+length;labels[start:end]=bytes([3])*length
    return labels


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
            kinds=c_byte_kinds(REPLACEMENTS[source])
            start,size=piece['start'],piece['size']
            if start<0 or size<0 or start+size>len(kinds):raise ValueError('C placement outside compiled span')
            for offset,tag in enumerate(kinds[start:start+size],piece['offset']):
                if labels[offset] not in (0, tag):
                    raise ValueError("Conflicting C code/data attribution")
                labels[offset] = tag
        code, data, inline = labels.count(1), labels.count(2), labels.count(3)
        images.append(dict(version=image["version"], program=image["program"],
                           size=image["size"], sha256=image["sha256"],
                           c_code_bytes=code, c_data_bytes=data, inline_assembly_instruction_bytes=inline, c_total_bytes=code+data,
                           c_percent=100*(code+data)/image["size"]))
    total = sum(image["size"] for image in images)
    code = sum(image["c_code_bytes"] for image in images)
    data = sum(image["c_data_bytes"] for image in images)
    inline = sum(image["inline_assembly_instruction_bytes"] for image in images)
    return dict(format=1, mode="mixed-c-assembly" if compiled else "assembly",
                compiler_profiles=sorted({REPLACEMENTS[name].get("profile", "watcom-10.5")
                                          for name in compiled}),
                images=images, total_file_bytes=total, c_code_bytes=code,
                c_data_bytes=data, inline_assembly_instruction_bytes=inline, c_total_bytes=code+data,
                c_percent=100*(code+data)/total)



def compiler_profile(profile, wcc386, wcc386_95b=None, wcc386_901=None):
    """Resolve only the compiler and companion tools qualified for this entry."""
    if profile == "watcom-10.5":
        compiler, flags = Path(wcc386), FLAGS
        hashes = {name: TOOL_HASHES[name] for name in ("wcc386.exe", "w32run.exe")}
    elif profile in ("watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame"):
        if wcc386_95b is None:
            raise ValueError("watcom-9.5b replacements require --wcc386-95b")
        compiler, hashes = Path(wcc386_95b), LEGACY_TOOL_HASHES
        flags = {"watcom-9.5b": LEGACY_FLAGS, "watcom-9.5b-386": LEGACY_386_FLAGS,
                 "watcom-9.5b-386-frame": LEGACY_FRAME_FLAGS, "watcom-9.5b-386-stack": LEGACY_386_STACK_FLAGS, "watcom-9.5b-frame": LEGACY_486_FRAME_FLAGS}[profile]
    elif profile in ("watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops"):
        if wcc386_901 is None:
            raise ValueError("watcom-9.01 replacements require --wcc386-901")
        compiler = Path(wcc386_901)
        flags = {"watcom-9.01": RUNTIME_FLAGS, "watcom-9.01-386": RUNTIME_386_FLAGS,
                 "watcom-9.01-386-native": RUNTIME_NATIVE_386_FLAGS,
                 "watcom-9.01-loops": RUNTIME_LOOP_FLAGS}[profile]
        hashes = RUNTIME_TOOL_HASHES
    else:
        raise ValueError(f"Unknown qualified compiler profile: {profile}")
    compiler = compiler.resolve(strict=True)
    if compiler.name.lower() != "wcc386.exe" or compiler.parent.name.lower() != "binw":
        raise ValueError("Expected Watcom root/binw/wcc386.exe")
    for name, expected in hashes.items():
        tool = compiler if name == "wcc386.exe" else compiler.with_name(name)
        if hashlib.sha256(tool.read_bytes()).hexdigest() != expected:
            raise ValueError(f"Unqualified {profile} tool identity: {name}")
    return compiler, flags, dict(hashes)


def stage_compiler(compiler, hashes, destination):
    """Mount only verified tool bytes, with unambiguous DOS filenames."""
    binw = Path(destination) / "binw"
    binw.mkdir(parents=True, exist_ok=False)
    for name, expected in hashes.items():
        source = compiler if name == "wcc386.exe" else compiler.with_name(name)
        data = source.read_bytes()
        if hashlib.sha256(data).hexdigest() != expected:
            raise ValueError(f"Compiler tool changed after validation: {name}")
        (binw / name).write_bytes(data)
    return binw.parent


def header_inputs(entry):
    """Read explicitly declared source headers under unambiguous DOS names."""
    values = entry.get("headers", [])
    if not isinstance(values, list):
        raise ValueError("C headers must be a declared list")
    result, names = [], set()
    for value in values:
        if not isinstance(value, str):
            raise ValueError("C header paths must be strings")
        declared = Path(value)
        name = declared.name.upper()
        if not re.fullmatch(r"[A-Z0-9_]{1,8}\.H", name) or name in names:
            raise ValueError("C headers require unique DOS 8.3 header names")
        path = (ROOT / declared).resolve(strict=True)
        if not path.is_relative_to((ROOT / "src").resolve(strict=True)):
            raise ValueError("C headers must be under src/")
        names.add(name)
        result.append((name, path.relative_to(ROOT).as_posix(), path.read_bytes()))
    return result


def leaf_storage(entry):
    if sum(key in entry for key in ("rel32", "abs32", "mixed32")) > 1:
        raise ValueError("C leaf cannot mix relative and absolute binding modes")
    if "mixed32" in entry:
        mixed32_bindings(entry["mixed32"])
        if entry.get("kind", "code") != "code" or entry.get("storage", "code") != "code":
            raise ValueError("Mixed scanner binding requires a CODE routine")
    if "abs32" in entry:
        abs32_bindings(entry["abs32"])
        if entry.get("kind", "code") != "code" or entry.get("storage", "code") != "code":
            raise ValueError("Absolute lookup binding requires a CODE routine")
    storage = entry.get("storage", "code")
    if storage not in ("code", "data") or (storage == "data" and
            (entry.get("kind") != "data" or entry.get("rel32"))):
        raise ValueError("Writable DATA storage requires relocation-free C data")
    if storage == "data" and (type(entry.get("size")) is not int or
            not 1 <= entry["size"] <= DATA_LEAF_LIMIT):
        raise ValueError("Writable DATA size must be a positive bounded integer")
    return storage


def require_compile_success(directory):
    """Require batch success and error-free diagnostics before reading an object."""
    directory=Path(directory)
    if (directory/'STATUS.TXT').read_text(encoding='ascii').strip()!='OK':
        raise ValueError(f"C compilation failed; see {directory / 'COMPILE.LOG'}")
    log=directory/'COMPILE.LOG'
    if not log.is_file():
        raise ValueError(f'Missing compiler diagnostics; see {log}')
    diagnostics=log.read_bytes()
    if not diagnostics.strip():
        raise ValueError(f'Missing compiler diagnostics; see {log}')
    if re.search(rb'(?im)(?:^[ \t]*|:[ \t]*)(?:fatal[ \t]+)?error[!:]|\b[1-9][0-9]*[ \t]+errors?\b',diagnostics):
        raise ValueError(f'C compiler reported errors; see {log}')


def compile_replacements(wcc386, dosbox, work, entries=None, wcc386_95b=None, wcc386_901=None):
    """Compile each leaf with its pinned profile; never fall back to assembly."""
    production=entries is None or entries is REPLACEMENTS
    entries = REPLACEMENTS if entries is None else entries
    requested = {entry.get("profile", "watcom-10.5") for entry in entries.values()}
    if requested - {"watcom-10.5", "watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame", "watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops"}:
        raise ValueError("Unknown qualified compiler profile")
    if requested & {"watcom-9.5b", "watcom-9.5b-386", "watcom-9.5b-386-frame", "watcom-9.5b-386-stack", "watcom-9.5b-frame"} and wcc386_95b is None:
        raise ValueError("watcom-9.5b replacements require --wcc386-95b")
    if requested & {"watcom-9.01", "watcom-9.01-386", "watcom-9.01-386-native", "watcom-9.01-loops"} and wcc386_901 is None:
        raise ValueError("watcom-9.01 replacements require --wcc386-901")
    storage = {name: leaf_storage(entry) for name, entry in entries.items()}
    headers = {name: header_inputs(entry) for name, entry in entries.items()}
    dosbox = Path(dosbox).resolve(strict=True)
    dosbox_hash = hashlib.sha256(dosbox.read_bytes()).hexdigest()
    if dosbox_hash != TOOL_HASHES["dosbox.exe"]:
        raise ValueError("Unqualified tool identity: dosbox.exe")
    profiles = {name: compiler_profile(name, wcc386, wcc386_95b, wcc386_901)
                for name in sorted(requested)}
    mounts = {name: stage_compiler(compiler, hashes, Path(work)/"toolchains"/name)
              for name, (compiler, _, hashes) in profiles.items()}
    results = {}
    for number, (assembly, entry) in enumerate(entries.items()):
        profile = entry.get("profile", "watcom-10.5")
        compiler, flags, tools = profiles[profile]
        directory = (Path(work) / f"c{number:03}").resolve()
        directory.mkdir(parents=True, exist_ok=False)
        source = ROOT / entry["source"]
        source_data = source.read_bytes()
        if production:validate_inline_assembly(entry,source_data,[data for _,_,data in headers[assembly]])
        (directory / "LEAF.C").write_bytes(source_data)
        header_evidence = []
        for name, path, data in headers[assembly]:
            (directory / name).write_bytes(data)
            header_evidence.append(dict(source=path, name=name, sha256=hashlib.sha256(data).hexdigest()))
        batch = ("@echo off\nset PATH=W:\\BINW\nset WATCOM=W:\\\nc:\n"
                 "W:\\BINW\\WCC386.EXE LEAF.C " + " ".join(flags) +
                 " -fo=LEAF.OBJ >COMPILE.LOG\nif errorlevel 1 goto failed\n"
                 "echo OK>STATUS.TXT\ngoto done\n:failed\necho FAILED>STATUS.TXT\n:done\nexit\n")
        (directory / "BUILD.BAT").write_text(batch, encoding="ascii", newline="\r\n")
        config = "[sdl]\nfullscreen=false\noutput=texture\n[dosbox]\nmemsize=32\n[cpu]\ncycles=max\n[mixer]\nnosound=true\n"
        (directory / "DOSBOX.CONF").write_text(config, encoding="ascii", newline="\n")
        environment = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
        command = [str(dosbox), "-conf", str(directory / "DOSBOX.CONF"), "-noautoexec",
                   "-noconsole", "-c", f'mount c "{directory}"', "-c",
                   f'mount w "{mounts[profile]}"', "-c", "c:", "-c", "call build.bat"]
        with (directory / "HOST.LOG").open("wb") as log:
            subprocess.run(command, env=environment, stdout=log, stderr=subprocess.STDOUT,
                           creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
                           check=True, timeout=120)
        require_compile_success(directory)
        obj = (directory / "LEAF.OBJ").read_bytes()
        fragment = (extract_relocatable_leaf(obj, entry["symbol"], entry["rel32"])
                    if entry.get("rel32") else
                    extract_absolute_leaf(obj, entry["symbol"], entry["abs32"]) if entry.get("abs32") else
                    extract_mixed_leaf(obj, entry["symbol"], entry["mixed32"]) if entry.get("mixed32") else
                    extract_data_leaf(obj, entry["symbol"], expected_size=entry["size"]) if storage[assembly] == "data" else
                    extract_leaf(obj, entry["symbol"]))
        code = template_bytes(fragment)
        if len(code) != entry["size"] or hashlib.sha256(code).hexdigest() != entry["sha256"]:
            raise ValueError(f"{entry['source']}: unqualified compiler bytes")
        (directory / "LEAF.BIN").write_bytes(code)
        evidence = dict(entry, profile=profile, flags=flags,
                        tools=dict(tools, **{"dosbox.exe": dosbox_hash}), assembly=assembly,
                        source_sha256=hashlib.sha256(source_data).hexdigest(),
                        header_sha256=header_evidence,
                        object_sha256=hashlib.sha256(obj).hexdigest(),
                        omf_fixups=(len(fragment.bindings)+len(getattr(fragment,'internal_targets',()))) if isinstance(fragment, (Rel32Fragment, Abs32Fragment, Mixed32Fragment)) else 0)
        (directory / "EVIDENCE.JSON").write_text(json.dumps(evidence, indent=2)+"\n",
                                                  encoding="utf-8", newline="\n")
        results[assembly] = fragment
    return results
