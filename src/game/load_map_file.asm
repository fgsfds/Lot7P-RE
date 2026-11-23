bits 32

; Load a version-4 map file, reset visibility, and rebuild sprite lists.
load_map_file:
.entry:
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov ebp, edx
    mov dword [esp], ebx
    mov dword [esp + 4], ecx
    push 0x100
    push 0x202
    push eax
    call OPEN_FILE
    add esp, 0xc
    mov dword [esp + 0xc], eax
    movsx esi, ax
    cmp esi, -1
    jne short .read_version
    mov dword [MAP_VERSION], 4
    mov eax, esi
    jmp near .done
.read_version:
    mov eax, esi
    mov edx, MAP_VERSION
    mov ebx, 4
    call READ_FILE
    cmp dword [MAP_VERSION], 4
    je short .initialize_lists
    mov eax, 0xffffffff
    jmp near .done
.initialize_lists:
    call INITIALIZE_SPRITE_LISTS
    mov edi, SPRITE_VISIBILITY
    mov ecx, 0x80
    xor eax, eax
    rep stosd 
    mov edi, WALL_VISIBILITY
    mov ecx, 0x80
    xor eax, eax
    rep stosd 
    mov eax, esi
    mov edx, ebp
    mov ebx, 4
    call READ_FILE
    mov eax, esi
    mov edx, dword [esp]
    mov ebx, 4
    call READ_FILE
    mov eax, esi
    mov edx, dword [esp + 4]
    mov ebx, 4
    call READ_FILE
    mov eax, esi
    mov edx, dword [esp + 0x20]
    mov ebx, 2
    call READ_FILE
    mov eax, esi
    mov edx, dword [esp + 0x24]
    mov ebx, 2
    call READ_FILE
    mov eax, esi
    mov edx, SECTOR_COUNT
    mov ebx, 2
    call READ_FILE
    mov eax, esi
    mov edx, WALL_COUNT
    mov ebx, 2
    call READ_FILE
    mov eax, esi
    lea edx, [esp + 8]
    mov ebx, 2
    call READ_FILE
    xor ecx, ecx
    jmp short .check_sectors
.read_sector:
    movsx eax, cx
    shl eax, 5
    mov edx, SECTORS
    add edx, eax
    movsx eax, word [esp + 0xc]
    mov ebx, 0x20
    call READ_FILE
    inc ecx
.check_sectors:
    cmp cx, word [SECTOR_COUNT]
    jl short .read_sector
    xor ecx, ecx
    jmp short .check_walls
.read_wall:
    movsx edx, cx
    shl edx, 5
    add edx, WALLS
    movsx eax, word [esp + 0xc]
    mov ebx, 0x20
    call READ_FILE
    inc ecx
.check_walls:
    cmp cx, word [WALL_COUNT]
    jl short .read_wall
    xor ecx, ecx
    jmp short .check_sprites
; Read one 40-byte sprite and insert it into its sector and status lists.
.read_sprite:
    movsx edx, cx
    mov esi, edx
    shl esi, 2
    add esi, edx
    shl esi, 3
    mov edx, SPRITES
    add edx, esi
    movsx eax, word [esp + 0xc]
    mov ebx, 0x28
    call READ_FILE
    movsx edx, word [esi + SPRITE_STATUS]
    movsx eax, word [esi + SPRITE_SECTOR]
    call INSERT_SPRITE
    inc ecx
.check_sprites:
    cmp cx, word [esp + 8]
    jl short .read_sprite
    movsx eax, word [esp + 0xc]
    call CLOSE_HANDLE
    xor eax, eax
.done:
    add esp, 0x10
    jmp near RESTORE_MAP_REGISTERS
