bits 32

; Trace a segment through sectors and select intersecting walls, planes, and sprites.
hit_scan:
.entry:
    push esi
    push edi
    push ebp
    sub esp, 0x58
    push eax
    push edx
    push ebx
    mov edi, dword [esp + 0x80]
    mov ebp, dword [esp + 0x8c]
    movsx eax, cx
    cmp eax, -1
    jne short .prepare_segment
    mov edx, eax
    jmp near .done
.prepare_segment:
    mov eax, dword [esp + 8]
    mov edx, dword [esp + 0x74]
    add eax, edx
    mov dword [esp + 0x30], eax
    mov eax, dword [esp + 4]
    mov ebx, dword [esp + 0x78]
    add eax, ebx
    mov dword [esp + 0x28], eax
    mov eax, dword [esp]
    mov esi, dword [esp + 0x7c]
    add eax, esi
    mov dword [esp + 0x2c], eax
    mov word [edi], 0xffff
    mov word [SECTOR_QUEUE], cx
    xor edx, edx
    mov dword [esp + 0x60], edx
    mov dword [esp + 0x50], 1
.visit_sector:
    mov eax, dword [esp + 0x60]
    cmp ax, word [esp + 0x50]
    jge near .no_more_sectors
    cwde 
    mov ax, word [nosplit eax*2 + SECTOR_QUEUE]
    mov dword [esp + 0x54], eax
    cwde 
    shl eax, 5
    mov dx, word [eax + SECTOR_WALL_START]
    mov ax, word [eax + SECTOR_WALL_COUNT]
    add eax, edx
    dec eax
    mov dword [esp + 0x5c], eax
    movsx eax, dx
    mov dword [esp + 0x4c], eax
    jmp near .check_walls
.test_wall:
    mov esi, edx
    shl esi, 5
    mov edx, dword [esi + WALL_X]
    mov eax, dword [esi + WALL_Y]
    movsx ebx, word [esi + WALL_POINT2]
    shl ebx, 5
    mov ecx, dword [ebx + WALL_X]
    mov dword [esp + 0x3c], ecx
    mov ebx, dword [ebx + WALL_Y]
    mov ecx, edx
    sub ecx, dword [esp + 8]
    mov dword [esp + 0x1c], ecx
    mov ecx, ebx
    sub ecx, dword [esp + 4]
    mov dword [esp + 0x20], ecx
    mov ecx, dword [esp + 0x1c]
    imul ecx, dword [esp + 0x20]
    mov dword [esp + 0x20], ecx
    mov ecx, dword [esp + 0x3c]
    sub ecx, dword [esp + 8]
    mov dword [esp + 0x24], ecx
    mov ecx, eax
    sub ecx, dword [esp + 4]
    mov dword [esp + 0x1c], ecx
    mov ecx, dword [esp + 0x24]
    imul ecx, dword [esp + 0x1c]
    mov dword [esp + 0x24], ecx
    mov ecx, dword [esp + 0x20]
    cmp ecx, dword [esp + 0x24]
    jl near .next_wall
    push 1
    lea ecx, [esp + 0x14]
    push ecx
    lea ecx, [esp + 0x1c]
    push ecx
    lea ecx, [esp + 0x24]
    push ecx
    push ebx
    mov ebx, dword [esp + 0x50]
    push ebx
    push eax
    push edx
    mov ecx, dword [esp + 0x4c]
    push ecx
    mov eax, dword [esp + 0x4c]
    push eax
    mov eax, dword [esp + 0x30]
    mov edx, dword [esp + 0x2c]
    mov ebx, dword [esp + 0x28]
    mov ecx, dword [esp + 0x58]
    call INTERSECT_SEGMENTS
    cmp eax, 1
    jne near .next_wall
    mov bx, word [esi + WALL_NEXT_SECTOR]
    xor esi, esi
    mov dword [esp + 0x58], esi
    cmp dword [esp + 0x7c], 0
    je near .test_floor
    movsx edx, word [esp + 0x54]
    shl edx, 5
    mov eax, dword [esp + 0x10]
    cmp eax, dword [edx + SECTOR_CEILING_Z]
    jle short .branch_1a0
    cmp eax, dword [edx + SECTOR_FLOOR_Z]
    jl near .test_floor
.branch_1a0:
    movsx eax, word [edi]
    cmp eax, -1
    je short .branch_1f5
    mov eax, dword [esp + 0x18]
    sub eax, dword [esp + 8]
    or eax, eax
    jns short .branch_1b6
    neg eax
.branch_1b6:
    mov edx, eax
    mov eax, dword [esp + 0x14]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_1c6
    neg eax
.branch_1c6:
    lea ecx, [edx + eax]
    mov eax, dword [ebp]
    sub eax, dword [esp + 8]
    or eax, eax
    jns short .branch_1d6
    neg eax
.branch_1d6:
    mov edx, eax
    mov eax, dword [esp + 0x90]
    mov eax, dword [eax]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_1eb
    neg eax
.branch_1eb:
    add eax, edx
    cmp ecx, eax
    jge near .test_floor
.branch_1f5:
    mov eax, dword [esp + 0x54]
    mov word [edi], ax
    mov eax, dword [esp + 0x84]
    mov word [eax], 0xffff
    mov eax, dword [esp + 0x88]
    mov word [eax], 0xffff
    cmp dword [esp + 0x7c], 0
    jle short .test_ceiling
    movsx eax, word [esp + 0x54]
    shl eax, 5
    mov eax, dword [eax + SECTOR_FLOOR_Z]
    jmp short .branch_239
.test_ceiling:
    movsx eax, word [esp + 0x54]
    shl eax, 5
    mov eax, dword [eax + SECTOR_CEILING_Z]
.branch_239:
    mov edx, dword [esp + 0x94]
    mov dword [edx], eax
    mov edx, dword [esp + 0x94]
    mov edx, dword [edx]
    mov ebx, dword [esp]
    sub edx, ebx
    mov ecx, dword [esp + 0x74]
    imul edx, ecx
    mov eax, edx
    sar edx, 0x1f
    mov esi, dword [esp + 0x7c]
    idiv esi
    mov edx, dword [esp + 8]
    add edx, eax
    mov dword [ebp], edx
    mov edx, dword [esp + 0x94]
    mov edx, dword [edx]
    sub edx, ebx
    mov ebx, dword [esp + 0x78]
    imul edx, ebx
    mov eax, edx
    sar edx, 0x1f
    idiv esi
    mov edx, dword [esp + 4]
    add edx, eax
    mov eax, dword [esp + 0x90]
    mov dword [eax], edx
    jmp near .next_wall
.test_floor:
    cmp word [esp + 0x58], 0
    jne near .next_wall
    movsx edx, bx
    cmp edx, -1
    je short .branch_2c3
    mov eax, dword [esp + 0x4c]
    shl eax, 5
    mov al, byte [eax + WALL_FLAGS]
    and al, 0x40
    test al, al
    jbe near .branch_35f
.branch_2c3:
    movsx eax, word [edi]
    cmp eax, -1
    je short .branch_318
    mov eax, dword [esp + 0x18]
    sub eax, dword [esp + 8]
    or eax, eax
    jns short .branch_2d9
    neg eax
.branch_2d9:
    mov edx, eax
    mov eax, dword [esp + 0x14]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_2e9
    neg eax
.branch_2e9:
    lea ebx, [edx + eax]
    mov eax, dword [ebp]
    sub eax, dword [esp + 8]
    or eax, eax
    jns short .branch_2f9
    neg eax
.branch_2f9:
    mov edx, eax
    mov eax, dword [esp + 0x90]
    mov eax, dword [eax]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_30e
    neg eax
.branch_30e:
    add eax, edx
    cmp ebx, eax
    jge near .next_wall
.branch_318:
    mov eax, dword [esp + 0x54]
    mov word [edi], ax
    mov eax, dword [esp + 0x4c]
    mov edx, dword [esp + 0x84]
    mov word [edx], ax
    mov eax, dword [esp + 0x88]
    mov word [eax], 0xffff
    mov eax, dword [esp + 0x18]
    mov dword [ebp], eax
    mov eax, dword [esp + 0x14]
    mov edx, dword [esp + 0x90]
    mov dword [edx], eax
    mov eax, dword [esp + 0x10]
    mov edx, dword [esp + 0x94]
    mov dword [edx], eax
    jmp near .next_wall
.branch_35f:
    shl edx, 5
    mov eax, dword [esp + 0x10]
    cmp eax, dword [edx + SECTOR_CEILING_Z]
    jle short .branch_376
    cmp eax, dword [edx + SECTOR_FLOOR_Z]
    jl short .branch_3cb
.branch_376:
    movsx eax, word [edi]
    cmp eax, -1
    je short .branch_318
    mov eax, dword [esp + 0x18]
    sub eax, dword [esp + 8]
    or eax, eax
    jns short .branch_38c
    neg eax
.branch_38c:
    mov edx, eax
    mov eax, dword [esp + 0x14]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_39c
    neg eax
.branch_39c:
    lea ecx, [edx + eax]
    mov eax, dword [ebp]
    sub eax, dword [esp + 8]
    or eax, eax
    jns short .branch_3ac
    neg eax
.branch_3ac:
    mov edx, eax
    mov eax, dword [esp + 0x90]
    mov eax, dword [eax]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_3c1
    neg eax
.branch_3c1:
    add eax, edx
    cmp ecx, eax
    jl near .branch_318
.branch_3cb:
    cmp word [esp + 0x58], 0
    jne short .next_wall
    xor eax, eax
    movsx edx, word [esp + 0x50]
    jmp short .branch_3e7
.find_queued_sector:
    cmp bx, word [nosplit eax*2 + SECTOR_QUEUE]
    je short .next_wall
    inc eax
.branch_3e7:
    cmp eax, edx
    jl short .find_queued_sector
    cmp word [esp + 0x58], 0
    jne short .next_wall
    mov word [nosplit edx*2 + SECTOR_QUEUE], bx
    inc dword [esp + 0x50]
.next_wall:
    inc dword [esp + 0x4c]
.check_walls:
    movsx eax, word [esp + 0x5c]
    mov edx, dword [esp + 0x4c]
    cmp eax, edx
    jge near .test_wall
    movsx eax, word [esp + 0x54]
    movsx eax, word [nosplit eax*2 + SECTOR_SPRITE_HEADS]
.test_sprite:
    mov dword [esp + 0x4c], eax
    mov esi, dword [esp + 0x4c]
    cmp esi, -1
    je near .next_sector
    mov eax, esi
    shl esi, 2
    add esi, eax
    shl esi, 3
    mov al, byte [esi + SPRITE_FLAGS]
    and al, 1
    test al, al
    jbe near .next_sprite
    mov edx, dword [esi + SPRITE_X]
    mov eax, dword [esi + SPRITE_Y]
    mov ebx, dword [esi + SPRITE_Z]
    mov dword [esp + 0x34], ebx
    mov ebx, dword [esp + 8]
    sub edx, ebx
    mov dword [esp + 0x40], edx
    mov edx, dword [esp + 0x74]
    imul edx, dword [esp + 0x40]
    mov ebx, dword [esp + 4]
    sub eax, ebx
    mov dword [esp + 0x38], eax
    mov eax, dword [esp + 0x78]
    imul eax, dword [esp + 0x38]
    add edx, eax
    mov dword [esp + 0x44], edx
    test edx, edx
    jle near .next_sprite
    mov edx, dword [esp + 0x74]
    imul edx, edx
    mov eax, dword [esp + 0x78]
    imul eax, eax
    add edx, eax
    mov dword [esp + 0x48], edx
    je near .next_sprite
    mov eax, dword [esp + 0x7c]
    mov ebx, dword [esp + 0x44]
    mov ecx, edx
    imul ebx
    idiv ecx
    mov edx, dword [esp]
    add edx, eax
    mov dword [esp + 0x10], edx
    movsx eax, word [esi + SPRITE_TILE]
    movsx edx, word [nosplit eax*2 + TILE_HEIGHTS]
    xor eax, eax
    mov al, byte [esi + SPRITE_Y_REPEAT]
    imul eax, edx
    mov edx, dword [esp + 0x10]
    mov ebx, dword [esp + 0x34]
    cmp edx, ebx
    jg near .next_sprite
    shl eax, 8
    sar eax, 6
    mov edx, ebx
    sub edx, eax
    cmp edx, dword [esp + 0x10]
    jg near .next_sprite
    mov edx, dword [esp + 0x74]
    imul edx, dword [esp + 0x38]
    mov eax, dword [esp + 0x78]
    imul eax, dword [esp + 0x40]
    sub edx, eax
    mov dword [esp + 0xc], edx
    mov eax, dword [esp + 0x74]
    mov ebx, edx
    mov ecx, dword [esp + 0x48]
    imul ebx
    idiv ecx
    mov dword [esp + 0x24], eax
    mov eax, dword [esp + 0x78]
    mov ebx, dword [esp + 0xc]
    mov ecx, dword [esp + 0x48]
    imul ebx
    idiv ecx
    mov edx, dword [esp + 0x24]
    imul edx, edx
    imul eax, eax
    add edx, eax
    movsx eax, word [esi + SPRITE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_WIDTHS]
    xor ebx, ebx
    mov bl, byte [esi + SPRITE_X_REPEAT]
    imul eax, ebx
    imul eax, eax
    sar eax, 7
    cmp edx, eax
    jg near .next_sprite
    mov eax, dword [esp + 0x74]
    mov ebx, dword [esp + 0x44]
    mov ecx, dword [esp + 0x48]
    imul ebx
    idiv ecx
    mov edx, dword [esp + 8]
    add edx, eax
    mov dword [esp + 0x18], edx
    mov eax, dword [esp + 0x78]
    mov ebx, dword [esp + 0x44]
    mov ecx, dword [esp + 0x48]
    imul ebx
    idiv ecx
    mov edx, dword [esp + 4]
    add edx, eax
    mov dword [esp + 0x14], edx
    movsx eax, word [edi]
    cmp eax, -1
    je short .branch_5f8
    mov eax, dword [esp + 0x18]
    mov esi, dword [esp + 8]
    sub eax, esi
    or eax, eax
    jns short .branch_5bf
    neg eax
.branch_5bf:
    mov edx, eax
    mov eax, dword [esp + 0x14]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_5cf
    neg eax
.branch_5cf:
    lea ebx, [edx + eax]
    mov eax, dword [ebp]
    sub eax, esi
    or eax, eax
    jns short .branch_5dd
    neg eax
.branch_5dd:
    mov edx, eax
    mov eax, dword [esp + 0x90]
    mov eax, dword [eax]
    sub eax, dword [esp + 4]
    or eax, eax
    jns short .branch_5f2
    neg eax
.branch_5f2:
    add eax, edx
    cmp ebx, eax
    jge short .next_sprite
.branch_5f8:
    mov eax, dword [esp + 0x54]
    mov word [edi], ax
    mov eax, dword [esp + 0x84]
    mov word [eax], 0xffff
    mov eax, dword [esp + 0x4c]
    mov edx, dword [esp + 0x88]
    mov word [edx], ax
    mov eax, dword [esp + 0x18]
    mov dword [ebp], eax
    mov eax, dword [esp + 0x14]
    mov edx, dword [esp + 0x90]
    mov dword [edx], eax
    mov eax, dword [esp + 0x10]
    mov edx, dword [esp + 0x94]
    mov dword [edx], eax
.next_sprite:
    mov eax, dword [esp + 0x4c]
    movsx eax, word [nosplit eax*2 + NEXT_SECTOR_SPRITE]
    jmp near .test_sprite
.next_sector:
    inc dword [esp + 0x60]
    jmp near .visit_sector
.no_more_sectors:
    xor edx, edx
.done:
    mov eax, edx
    add esp, 0x64
    jmp near RESTORE_HIT_REGISTERS
