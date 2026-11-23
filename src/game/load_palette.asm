bits 32

; Load RGB, shade, and translucency lookup data and reserve palette memory.
load_palette:
.entry:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    cmp byte [PALETTE_LOADED], 0
    jne near RESTORE_REGISTERS
    push 0x100
    push 0x202
    push PALETTE_FILENAME
    call OPEN_FILE
    add esp, 0xc
    mov edi, eax
    cmp eax, -1
    je near .mark_loaded
    call FILE_LENGTH
    sub eax, 0x300
    sar eax, 7
    mov word [SHADE_COUNT], ax
    xor ah, ah
    and al, 1
    test ax, ax
    jle near .halve_shade_count
    movsx eax, word [SHADE_COUNT]
    sub eax, 0xff
    sar eax, 1
    mov word [SHADE_COUNT], ax
    cmp byte [TRANSLUCENCY_ENABLED], 0
    jne short .read_rgb
    mov eax, 0x10000
    call ALLOCATE_MEMORY
    mov edx, eax
    mov dword [TRANSLUCENCY_TABLE], eax
    test eax, eax
    je short .reserve_cache_memory
.set_translucency_table:
    call SET_TRANSLUCENCY_TABLE
    mov byte [TRANSLUCENCY_ENABLED], 1
    jmp short .read_rgb
.reserve_cache_memory:
    cmp dword [CACHE_AVAILABLE], 0x40000
    jl short .read_rgb
    call RESET_TILE_CACHE
    mov ebx, dword [CACHE_AVAILABLE]
    sub ebx, 0x10000
    mov dword [CACHE_AVAILABLE], ebx
    mov eax, dword [CACHE_MEMORY]
    add eax, ebx
    mov dword [TRANSLUCENCY_TABLE], eax
    jmp short .set_translucency_table
.halve_shade_count:
    sar word [SHADE_COUNT], 1
.read_rgb:
    mov eax, edi
    mov edx, RGB_PALETTE
    mov ebx, 0x300
    call READ_FILE
    movsx eax, word [SHADE_COUNT]
    shl eax, 8
    call ALLOCATE_MEMORY
    mov dword [SHADE_TABLES], eax
    test eax, eax
    jne short .shade_memory_ready
    call RESET_TILE_CACHE
    movsx eax, word [SHADE_COUNT]
    shl eax, 8
    mov esi, dword [CACHE_AVAILABLE]
    sub esi, eax
    mov dword [CACHE_AVAILABLE], esi
    mov eax, dword [CACHE_MEMORY]
    add eax, esi
    mov dword [SHADE_TABLES], eax
.shade_memory_ready:
    xor eax, eax
    mov dword [CURRENT_PALETTE], eax
    mov eax, dword [SHADE_TABLES]
    call SET_SHADE_TABLE
    movsx ebx, word [SHADE_COUNT]
    shl ebx, 8
    mov eax, dword [CURRENT_PALETTE]
    mov edx, dword [eax*4 + SHADE_TABLES]
    mov eax, edi
    call READ_FILE
    cmp byte [TRANSLUCENCY_ENABLED], 1
    jne short .close_file
    xor ecx, ecx
.read_translucency_row:
    mov ebx, 0xff
    sub ebx, ecx
    mov eax, ecx
    shl eax, 8
    add eax, ecx
    mov edx, dword [TRANSLUCENCY_TABLE]
    inc eax
    add edx, eax
    mov eax, edi
    call READ_FILE
    lea eax, [ecx + 1]
    jmp short .check_mirror
.mirror_translucency:
    mov edx, ecx
    shl edx, 8
    add edx, eax
    mov ebx, dword [TRANSLUCENCY_TABLE]
    mov esi, eax
    shl esi, 8
    add esi, ecx
    mov dl, byte [edx + ebx]
    mov byte [esi + ebx], dl
    inc eax
.check_mirror:
    cmp eax, 0x100
    jl short .mirror_translucency
    inc ecx
    cmp ecx, 0xff
    jl short .read_translucency_row
    xor ecx, ecx
.set_diagonal:
    mov eax, ecx
    shl eax, 8
    add eax, ecx
    mov edx, dword [TRANSLUCENCY_TABLE]
    mov byte [edx + eax], cl
    inc ecx
    cmp ecx, 0x100
    jl short .set_diagonal
.close_file:
    mov eax, edi
    call CLOSE_HANDLE
.mark_loaded:
    mov byte [PALETTE_LOADED], 1
    jmp near RESTORE_REGISTERS
