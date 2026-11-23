bits 32

; Program the selected BIOS/VGA display mode, palette, and framebuffer.
setup_display:
.entry:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    cmp dword [DISPLAY_HEIGHT], 0xc8
    je near .mode_ready
    mov eax, 0x13
    int 0x10
    mov ebx, dword [REQUESTED_DISPLAY_MODE]
    cmp ebx, 5
    je short .initialize_copy_mode
    cmp ebx, 6
    jne near .planar_mode
.initialize_copy_mode:
    call FUNCTION_21AAF
    mov edx, 0x43
    mov eax, 0x34
    out dx, al
    mov edx, 0x40
    mov eax, 0xff
    out dx, al
    mov edx, 0x40
    mov eax, 0xff
    out dx, al
    call FUNCTION_21C7C
    mov dword [DISPLAY_COPY_MODE], eax
    mov edx, 0x43
    mov eax, 0x34
    out dx, al
    mov eax, dword [DISPLAY_COPY_MODE]
    and eax, 0xff
    mov edx, 0x40
    out dx, al
    mov eax, dword [DISPLAY_COPY_MODE]
    sar eax, 8
    mov edx, 0x40
    out dx, al
    xor esi, esi
    mov dword [COPY_FLAGS], esi
    mov dword [COPY_PHASE], esi
    mov dword [COPY_PAGE], esi
    cmp dword [REQUESTED_DISPLAY_MODE], 6
    jne short .upload_copy_palette
    call FUNCTION_21D00
    jmp near .mode_ready
.upload_copy_palette:
    mov edx, 0x3c8
    xor eax, eax
    out dx, al
    xor ebx, ebx
.copy_palette_byte:
    mov al, byte [ebx + RGB_PALETTE]
    mov edx, 0x3c9
    and eax, 0xff
    out dx, al
    inc ebx
    cmp ebx, 0x300
    jl short .copy_palette_byte
    jmp near .mode_ready
.planar_mode:
    cmp byte [DRAW_MODE], 0
    jne short .bank_mode_two
    mov edx, 0x3c4
    mov eax, 4
    out dx, al
    mov edx, 0x3c5
    mov eax, 6
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x14
    out dx, al
    mov edx, 0x3d5
    xor eax, eax
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x17
    out dx, al
    mov edx, 0x3d5
    mov eax, 0xe3
    out dx, al
    mov edx, 0x3c4
    mov eax, 2
    out dx, al
    mov edx, 0x3c5
    mov eax, 0xf
    out dx, al
    mov edi, 0xa0000
    mov ecx, 0x4000
    xor eax, eax
    rep stosd 
.bank_mode_two:
    cmp byte [DRAW_MODE], 2
    jne short .bank_mode_three
    xor ebx, ebx
.clear_bank_two:
    mov edx, 0x3cd
    mov eax, ebx
    out dx, al
    mov edi, 0xa0000
    mov ecx, 0x3e80
    xor eax, eax
    rep stosd 
    inc ebx
    cmp ebx, 4
    jl short .clear_bank_two
.bank_mode_three:
    cmp byte [DRAW_MODE], 3
    jne near .bank_mode_four
    mov edx, 0x3ce
    mov eax, 0xf
    out dx, al
    mov edx, 0x3cf
    mov eax, 5
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x29
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x85
    out dx, al
    mov edx, 0x3c4
    mov eax, 6
    out dx, al
    mov edx, 0x3c5
    mov eax, 0x48
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x2f
    out dx, al
    mov edx, 0x3d5
    xor eax, eax
    out dx, al
    xor ebx, ebx
.clear_bank_three:
    mov edx, 0x3ce
    mov eax, 9
    out dx, al
    mov eax, ebx
    shl eax, 4
    mov edx, 0x3cf
    out dx, al
    mov edi, 0xa0000
    mov ecx, 0x3e80
    xor eax, eax
    rep stosd 
    inc ebx
    cmp ebx, 4
    jl short .clear_bank_three
.bank_mode_four:
    cmp byte [DRAW_MODE], 4
    jne short .upload_palette
    mov edx, 0x3d4
    mov eax, 0x38
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x48
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x39
    out dx, al
    mov edx, 0x3d5
    mov eax, 0xa5
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x31
    out dx, al
    mov edx, 0x3d5
    in al, dx
    or al, 9
    mov edx, 0x3d5
    out dx, al
    xor ebx, ebx
.clear_bank_four:
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov edx, 0x3d5
    mov eax, ebx
    out dx, al
    mov edi, 0xa0000
    mov ecx, 0x3e80
    xor eax, eax
    rep stosd 
    inc ebx
    cmp ebx, 4
    jl short .clear_bank_four
.upload_palette:
    mov edx, 0x3c8
    xor eax, eax
    out dx, al
    xor ebx, ebx
.palette_byte:
    mov al, byte [ebx + RGB_PALETTE]
    mov edx, 0x3c9
    and eax, 0xff
    out dx, al
    inc ebx
    cmp ebx, 0x300
    jl short .palette_byte
.mode_ready:
    mov dword [DISPLAY_HEIGHT], 0xc8
    jmp near RESTORE_REGISTERS
