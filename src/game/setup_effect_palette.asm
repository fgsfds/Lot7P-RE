bits 32

; Program red and blue VGA ramps and construct two palette-effect shade tables.
; Allocate shade tables 14 and 15, then map base RGB intensities into the two VGA ramps.
setup_effect_palette:
    push ebx
    push ecx
    push edx
    push esi
    mov edx, 0x3c8
    xor eax, eax
    out dx, al
    xor esi, esi
.red_ramp:
    mov edx, 0x3c9
    mov eax, esi
    out dx, al
    mov edx, 0x3c9
    xor eax, eax
    out dx, al
    mov edx, 0x3c9
    xor eax, eax
    out dx, al
    inc esi
    cmp esi, 0x40
    jl short .red_ramp
    xor esi, esi
.blue_ramp:
    mov edx, 0x3c9
    xor eax, eax
    out dx, al
    mov edx, 0x3c9
    xor eax, eax
    out dx, al
    mov edx, 0x3c9
    mov eax, esi
    out dx, al
    inc esi
    cmp esi, 0x40
    jl short .blue_ramp
    mov eax, 0xe
    mov edx, EFFECT_REMAP
    call REMAP_PALETTE
    mov eax, 0xf
    mov edx, EFFECT_REMAP
    call REMAP_PALETTE
    xor esi, esi
.red_palette_entry:
    mov edx, esi
    mov eax, esi
    shl eax, 2
    sub eax, esi
    xor edx, esi
    mov dl, byte [eax + BASE_PALETTE_GREEN]
    xor ebx, ebx
    mov bl, byte [eax + BASE_PALETTE]
    add edx, ebx
    xor ecx, ecx
    mov cl, byte [eax + BASE_PALETTE_BLUE]
    add ecx, edx
    sar ecx, 1
    mov edx, dword [RED_SHADE_TABLE]
    add edx, esi
    xor eax, eax
.red_shade:
    mov ebx, 0x1f
    sub ebx, eax
    imul ebx, ecx
    sar ebx, 5
    cmp ebx, 0x3f
    jle short .store_red_shade
    mov ebx, 0x3f
.store_red_shade:
    mov byte [edx], bl
    add edx, strict dword 0x100
    inc eax
    cmp eax, 0x20
    jl short .red_shade
    inc esi
    cmp esi, strict dword 0x100
    jl short .red_palette_entry
    xor esi, esi
.blue_palette_entry:
    mov edx, esi
    mov eax, esi
    shl eax, 2
    sub eax, esi
    xor ebx, ebx
    mov bl, byte [eax + BASE_PALETTE_GREEN]
    xor edx, esi
    mov dl, byte [eax + BASE_PALETTE]
    add edx, ebx
    xor ecx, ecx
    mov cl, byte [eax + BASE_PALETTE_BLUE]
    add ecx, edx
    sar ecx, 1
    mov edx, dword [BLUE_SHADE_TABLE]
    add edx, esi
    xor eax, eax
.blue_shade:
    mov ebx, 0x1f
    sub ebx, eax
    imul ebx, ecx
    sar ebx, 5
    cmp ebx, 0x3f
    jle short .store_blue_shade
    mov ebx, 0x3f
.store_blue_shade:
    add bl, 0x40
    mov byte [edx], bl
    add edx, strict dword 0x100
    inc eax
    cmp eax, 0x20
    jl short .blue_shade
    inc esi
    cmp esi, strict dword 0x100
    jl short .blue_palette_entry
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
