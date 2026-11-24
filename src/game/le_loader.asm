bits 32

; Complete LE loader fragment, beginning at file offset 28B8h.
; This source and its typed declarations do not read an original executable.
%define LE_ORIGIN 0x28b8
org LE_ORIGIN

%if LOADER_VARIANT = 0
    %include "loader/retail_campaign.inc"
%elif LOADER_VARIANT = 1
    %include "loader/retail_prologue.inc"
%elif LOADER_VARIANT = 2
    %include "loader/patched_campaign.inc"
%elif LOADER_VARIANT = 3
    %include "loader/patched_prologue.inc"
%else
    %error Unknown loader variant
%endif

%define PAGE_COUNT (CODE_PAGES + DATA_PAGES)

; A type-7 internal fixup: signed page-relative source offset, target object,
; object-relative target offset, and the original target-record width.
%macro LE_FIXUP 4
    %if %1 < -32768 || %1 > 32767
        %error Fixup source is not a signed word
    %endif
    %if %2 != 1 && %2 != 2
        %error Unknown fixup target object
    %endif
    db 7
    %if %4 = 4
        db 0x10
    %elif %4 = 2
        db 0
    %else
        %error Unknown fixup target width
    %endif
    dw %1
    db %2
    %if %4 = 4
        dd %3
    %else
        dw %3
    %endif
%endmacro

le_header:
    db 'LE', 0, 0                 ; signature and byte/word order
    dd 0                         ; format level
    dw 2, 1                      ; CPU and operating-system identifiers
    dd 0                         ; module version
    dd 0x200                     ; module flags
    dd PAGE_COUNT
    dd 1, ENTRY_OFFSET            ; entry object and offset
    dd 2, DATA_SIZE               ; stack object and offset
    dd 4096, FINAL_PAGE_SIZE
    dd import_names_end - fixup_page_offsets
    dd 0                         ; fixup checksum
    dd import_names_end - object_table
    dd 0                         ; loader checksum
    dd object_table - le_header, 2
    dd page_map - le_header
    dd 0                         ; iterated-data map
    dd resident_names - le_header, 0
    dd resident_names - le_header
    dd entry_table - le_header
    dd 0, 0                      ; module directives
    dd fixup_page_offsets - le_header
    dd fixup_records - le_header
    dd import_names - le_header, 0
    dd import_names - le_header
    dd 0                         ; page checksums
    dd loader_end                ; absolute file offset of the first data page
    dd 0, 0, 0, 0                ; preload and nonresident-name fields
    dd 2                         ; automatic data object
    times 0xc4 - ($ - le_header) db 0

object_table:
    dd CODE_SIZE, 0x10000, 0x2005, 1, CODE_PAGES, 0
    dd DATA_SIZE, 0x50000, 0x2003, CODE_PAGES + 1, DATA_PAGES, 0

page_map:
    %assign page_number 1
    %rep PAGE_COUNT
        db (page_number >> 16) & 255, (page_number >> 8) & 255, page_number & 255, 0
        %assign page_number page_number + 1
    %endrep

resident_names:
    db MODULE_NAME_LENGTH, MODULE_NAME
    dw 0                         ; resident ordinal
    db 0                         ; resident-name terminator
entry_table:
    db 0                         ; empty entry table

fixup_page_offsets:
    EMIT_FIXUP_PAGE_OFFSETS
fixup_records:
    EMIT_FIXUP_RECORDS
import_names:
    db 0                         ; empty import name tables
import_names_end:
    times ((512 - ((LE_ORIGIN + $ - $$) & 511)) & 511) db 0
loader_end:
