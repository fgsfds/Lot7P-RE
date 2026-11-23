bits 32

; Build a palette shade table through an index-remapping table.
remap_palette:
.entry:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov edi, eax
    mov ebp, edx
    cmp byte [PALETTE_LOADED], 0
    je near RETURN_FIVE_REGISTERS
    mov edx, edi
    shl edx, 2
    cmp dword [edx + SHADE_TABLES], 0
    jne short .table_ready
    movsx eax, word [SHADE_COUNT]
    shl eax, 8
    call ALLOCATE_MEMORY
    mov dword [edx + SHADE_TABLES], eax
    test eax, eax
    jne short .table_ready
    call RESET_TILE_CACHE
    movsx eax, word [SHADE_COUNT]
    shl eax, 8
    mov ecx, dword [CACHE_AVAILABLE]
    sub ecx, eax
    mov dword [CACHE_AVAILABLE], ecx
    mov eax, dword [CACHE_MEMORY]
    add eax, ecx
    mov dword [edx + SHADE_TABLES], eax
.table_ready:
    xor esi, esi
.remap_color:
    lea eax, [esi + ebp]
    mov al, byte [eax]
    and eax, 0xff
    add eax, dword [SHADE_TABLES]
    mov edx, dword [edi*4 + SHADE_TABLES]
    add edx, esi
    xor ebx, ebx
    jmp short .check_shades
.copy_shade:
    mov cl, byte [eax]
    mov byte [edx], cl
    add eax, 0x100
    add edx, 0x100
    inc ebx
.check_shades:
    movsx ecx, word [SHADE_COUNT]
    cmp ebx, ecx
    jl short .copy_shade
    inc esi
    cmp esi, 0x100
    jl short .remap_color
    jmp near RETURN_FIVE_REGISTERS
