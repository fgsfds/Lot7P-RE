bits 32
org ARGS_OFFSET

%macro compare_option 2
    mov eax, [ecx]
    call UPPERCASE
    mov edx, %1
    mov ebx, %2
    call PREFIX_COMPARE
    test eax, eax
%endmacro

; Copy a DOS filename, preserving a supplied extension or adding the default.
%macro copy_path 2
    mov edx, [ecx]
    add edx, byte 6
    mov eax, %1
    call STRING_COPY
    mov eax, %1
    mov edx, '.'
    call FIND_CHAR
    test eax, eax
    jnz short %%with_extension
    mov eax, %1
    call STRING_LENGTH
    cmp eax, byte 8
    jbe short %%append_extension
    mov byte [%1 + 8], 0
%%append_extension:
    mov eax, %1
    mov edx, %2
%if %1 = MAP_PATH
.append_extension:
    call STRING_APPEND
    jmp short .next_argument
%else
    jmp near .append_extension
%endif
%%with_extension:
    mov eax, %1
    call STRING_LENGTH
    cmp eax, byte 12
    jbe near .next_argument
    mov byte [%1 + 12], 0
    jmp near .next_argument
%endmacro

    cmp word [esp], byte 2
    jl near .done
    mov esi, [esp]
.next_argument:
    dec esi
    test si, si
    jle near .done
%if RETAIL_BUILD
    movsx eax, si
    shl eax, byte 2
    lea ecx, [eax + ebp]
%else
    movsx ecx, si
    shl ecx, byte 2
    add ecx, ebp
%endif

    compare_option ART_OPTION, 6
    jnz short .try_sound
    copy_path MAP_PATH, ART_EXTENSION
.try_sound:
    compare_option SOUND_OPTION, 6
    jnz short .try_password
%if CAMPAIGN
    mov dword [SOUND_OVERRIDE], 1
%endif
    copy_path SOUND_PATH, SOUND_EXTENSION

.try_password:
    compare_option PASSWORD_OPTION, 4
    jnz near .next_argument
    mov eax, [ecx]
    add eax, byte 4
    lea edx, [esp + 4]
    mov ebx, 2
    call PREFIX_COMPARE
    test eax, eax
    jnz short .try_default
    mov dword [esp + 0x14], 1
    jmp near .next_argument
.try_default:
    mov eax, [ecx]
    add eax, byte 4
    mov edx, DEFAULT_PASSWORD
    mov ebx, 2
    call PREFIX_COMPARE
    test eax, eax
    jnz near .next_argument
    mov dword [esp + 0x14], 2
    jmp near .next_argument
.done:

    cmp word [esp + 0x14], byte 0
    jnz short .accepted
%if CAMPAIGN
    mov eax, 0x15
%else
    mov eax, 0xc
%endif
    jmp near EARLY_RETURN
.accepted:
