bits 32

; Build the twelve-semitone fixed-point pitch table once, preserving x87 arithmetic.
build_pitch_table:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0xc
    cmp dword [PITCH_TABLE_READY], 0
    jne short .done
    mov esi, 0x64
    xor ecx, ecx
    xor edi, edi
.next_semitone:
    mov dword [esp + 8], edi
    mov ebx, esi
    imul edx, ecx, 0x64
.next_fraction:
    fild dword [esp + 8]
    fmul qword [PITCH_EXPONENT_SCALE]
    fld qword [PITCH_EXPONENT_BASE]
    call FLOATING_POWER
    fmul qword [PITCH_FIXED_POINT_SCALE]
    call TRUNCATE_FLOATING_INTEGER
    fistp qword [esp]
    mov eax, dword [esp]
    mov dword [edx + PITCH_TABLE], eax
    mov eax, dword [esp + 8]
    inc eax
    add edx, 4
    mov dword [esp + 8], eax
    cmp edx, ebx
    jne short .next_fraction
    add esi, 0x64
    inc ecx
    add edi, 0x19
    cmp ecx, 0xc
    jl short .next_semitone
    mov dword [PITCH_TABLE_READY], 1
.done:
    add esp, 0xc
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
