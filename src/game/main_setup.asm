bits 32
org SETUP_OFFSET

%macro read_setup_item 2
    mov eax, %1
    mov edx, %2
    mov ebx, 1
    mov ecx, esi
    call READ_ITEMS
%endmacro

%macro unpack_setup_nibbles 0
    mov al, [SETUP_BYTES + 2]
    and al, 0xf0
    movzx eax, al
    sar eax, 4
    mov [SETUP_NIBBLES], ax
    mov al, [SETUP_BYTES + 2]
    and al, 0xf
    movzx ax, al
    mov [SETUP_NIBBLES + 2], ax
%endmacro

%if !RETAIL_BUILD
    mov word [PATCH_DEFAULTS], DEFAULT_VALUE
    mov word [PATCH_DEFAULTS + 2], DEFAULT_VALUE
%endif

    mov eax, SETUP_FILE
    mov edx, READ_BINARY
    call OPEN_FILE
    mov esi, eax
    test eax, eax
%if CAMPAIGN
    jz near MISSING_SETUP
%else
    jz near .missing_setup
%endif

    read_setup_item SETUP_HEADER, 0x17
%assign record 0
%rep 9
    read_setup_item SETUP_RECORDS + record * 0x27, 0x27
    %assign record record + 1
%endrep
    read_setup_item SETUP_BYTES, 6

%if RETAIL_BUILD && !CAMPAIGN
    unpack_setup_nibbles
%endif
    mov eax, esi
    call CLOSE_FILE
%if CAMPAIGN
    movzx ax, byte [SETUP_BYTES]
    mov [SETUP_WORDS], ax
    movzx ax, byte [SETUP_BYTES + 1]
    mov [SETUP_WORDS + 2], ax
    %if RETAIL_BUILD
        unpack_setup_nibbles
    %endif
    mov word [SETUP_HEADER + 0x94 + 8 * !RETAIL_BUILD], 0xa0
    mov word [SETUP_HEADER + 0x98 + 8 * !RETAIL_BUILD], 0xa0
    cmp word [SETUP_WORDS], byte 0x18
    ; NASM cannot encode a short branch to an absolute external address.
    db 0x75, REMAINING_SETUP - ($ - $$ + SETUP_OFFSET + 2)
%else
    jmp short .done
.missing_setup:
    mov eax, 5
    mov edx, 0xbc
    call RESOURCE_ERROR
.done:
%endif
