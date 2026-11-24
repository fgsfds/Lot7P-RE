bits 32

; Convert signed cents to a fixed-point pitch factor with octave shifts.
pitch_scale:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov ecx, eax
    cmp dword [PITCH_TABLE_READY], 0
    jne short .nonzero_pitch
    call BUILD_PITCH_TABLE
.nonzero_pitch:
    test ecx, ecx
    jne short .normalize_octave
    mov eax, dword [PITCH_TABLE]
    jmp near .done
.normalize_octave:
    mov ebx, 0x4b0
    mov edx, ecx
    mov eax, ecx
    sar edx, 0x1f
    idiv ebx
    mov ebx, edx
    test edx, edx
    jge short .table_index
    lea ebx, [edx + 0x4b0]
.table_index:
    mov esi, 0x64
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv esi
    mov edi, eax
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv esi
    mov eax, edx
    sar edx, 0x1f
    shl edx, 2
    db 0x1b, 0xc2 ; sbb eax, edx (original register encoding)
    sar eax, 2
    mov edx, edi
    mov esi, eax
    lea eax, [edx*4]
    sub eax, edx
    shl eax, 3
    add eax, edx
    shl esi, 2
    mov edx, ecx
    mov esi, dword [esi + eax*4 + PITCH_TABLE]
    sub edx, ebx
    mov ebx, 0x4b0
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    test eax, eax
    jge short .shift_up
    neg eax
    mov cl, al
    shr esi, cl
    jmp short .result
.shift_up:
    mov cl, al
    shl esi, cl
.result:
    mov eax, esi
.done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
