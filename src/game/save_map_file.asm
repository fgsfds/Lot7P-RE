bits 32

; Write a version-4 map file with sector, wall, and active sprite records.
save_map_file:
.entry:
    push esi
    push edi
    push ebp
    sub esp, 8
    mov ebp, edx
    mov edi, ebx
    mov dword [esp], ecx
    push 0x80
    push 0x261
    push eax
    call OPEN_FILE
    add esp, 0xc
    mov esi, eax
    movsx ecx, ax
    cmp ecx, -1
    jne short .write_header
    mov eax, ecx
    jmp near .done
.write_header:
    mov eax, ecx
    mov edx, MAP_VERSION
    mov ebx, 4
    call WRITE_FILE
    mov eax, ecx
    mov edx, ebp
    mov ebx, 4
    call WRITE_FILE
    mov eax, ecx
    mov edx, edi
    mov ebx, 4
    call WRITE_FILE
    mov eax, ecx
    mov edx, dword [esp]
    mov ebx, 4
    call WRITE_FILE
    mov eax, ecx
    mov edx, dword [esp + 0x18]
    mov ebx, 2
    call WRITE_FILE
    mov eax, ecx
    mov edx, dword [esp + 0x1c]
    mov ebx, 2
    call WRITE_FILE
    mov eax, ecx
    mov edx, SECTOR_COUNT
    mov ebx, 2
    call WRITE_FILE
    mov eax, ecx
    mov edx, WALL_COUNT
    mov ebx, 2
    call WRITE_FILE
    xor edx, edx
    mov dword [esp + 4], edx
    xor edi, edi
; Count active sprites by walking the 1,024 status chains.
.count_status_list:
    movsx ecx, di
    mov cx, word [nosplit ecx*2 + STATUS_SPRITE_HEADS]
.count_sprite:
    movsx eax, cx
    cmp eax, -1
    je short .next_count_status
    mov cx, word [nosplit eax*2 + NEXT_STATUS_SPRITE]
    inc dword [esp + 4]
    jmp short .count_sprite
.next_count_status:
    inc edi
    cmp di, 0x400
    jl short .count_status_list
    movsx eax, si
    lea edx, [esp + 4]
    mov ebx, 2
    call WRITE_FILE
    xor ecx, ecx
    jmp short .check_sectors
.write_sector:
    movsx eax, cx
    shl eax, 5
    mov edx, SECTORS
    add edx, eax
    movsx eax, si
    mov ebx, 0x20
    call WRITE_FILE
    inc ecx
.check_sectors:
    cmp cx, word [SECTOR_COUNT]
    jl short .write_sector
    xor ecx, ecx
    jmp short .check_walls
.write_wall:
    movsx eax, cx
    shl eax, 5
    mov edx, WALLS
    add edx, eax
    movsx eax, si
    mov ebx, 0x20
    call WRITE_FILE
    inc ecx
.check_walls:
    cmp cx, word [WALL_COUNT]
    jl short .write_wall
    xor edi, edi
.write_status_list:
    movsx ecx, di
    mov cx, word [nosplit ecx*2 + STATUS_SPRITE_HEADS]
.write_sprite:
    movsx ecx, cx
    cmp ecx, -1
    je short .next_write_status
    mov eax, ecx
    shl eax, 2
    add eax, ecx
    shl eax, 3
    mov edx, SPRITES
    add edx, eax
    movsx eax, si
    mov ebx, 0x28
    call WRITE_FILE
    mov cx, word [nosplit ecx*2 + NEXT_STATUS_SPRITE]
    jmp short .write_sprite
.next_write_status:
    inc edi
    cmp di, 0x400
    jl short .write_status_list
    movsx eax, si
    call CLOSE_HANDLE
    xor eax, eax
.done:
    add esp, 8
    jmp near RESTORE_MAP_REGISTERS
