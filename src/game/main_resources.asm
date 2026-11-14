bits 32

%macro load_resource 4
    mov eax, %1
    mov edx, READ_BINARY
    call OPEN_FILE
    mov ecx, eax
    mov [%2], eax
    test eax, eax
    jnz short %%read
    mov eax, %3
    mov edx, 0xbc
    call RESOURCE_ERROR
    jmp short %%done
%%read:
    mov eax, %4
    mov edx, 4
%if %3 = 3
    mov ebx, 0x87
%else
    mov ebx, 0x22
%endif
    call READ_ITEMS
%%done:
%endmacro

    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, byte 0x14
    push eax
    mov ebp, edx
    mov dword [esp + 0x14], 0
    load_resource VOICE_FILE, VOICE_HANDLE, 3, VOICE_TABLE
    load_resource MAP_ARCHIVE, VOICE_HANDLE - 4, 1, MAP_OFFSETS

    lea eax, [esp + 0xc]
    call READ_CONFIG_BYTES
%if PATCHED_CAMPAIGN
    movzx cx, byte [esp + 0xd]
    movzx ax, byte [esp + 0xc]
    add ecx, eax
    movsx eax, cx
    mov edx, eax
    sar edx, 3
    mov [VOICE_COUNT], dx
    cmp cx, byte 16
%else
%if PATCHED_PROLOGUE
    movzx dx, byte [esp + 0xd]
    movzx ax, byte [esp + 0xc]
%else
    movzx ax, byte [esp + 0xd]
    movzx dx, byte [esp + 0xc]
%endif
    add eax, edx
    cmp ax, strict word 16
%endif
    jge short .two_digits
    mov byte [esp + 4], '0'
%if !PATCHED_CAMPAIGN
    cwde
%endif
    lea edx, [esp + 5]
    jmp short .format_code
.two_digits:
%if !PATCHED_CAMPAIGN
    cwde
%endif
    lea edx, [esp + 4]
.format_code:
    mov ebx, 16
    call FORMAT_NUMBER
    lea eax, [esp + 4]
    call UPPERCASE

    mov edi, SOUND_PATH
    mov esi, MAP_ARCHIVE + 13
    movsd
    movsd
    movsd
    movsb
    mov edi, MAP_PATH
    mov esi, MAP_ARCHIVE + 26
    movsd
    movsd
    movsd
    movsb
