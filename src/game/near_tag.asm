bits 32

; Search nearby tagged geometry and sprites along the viewing direction.
near_tag:
.entry:
    push esi
    push edi
    push ebp
    sub esp, 0x58
    push eax
    push edx
    push ebx
    push ecx
    mov ebp, dword [esp + 0x8c]
    mov eax, dword [esp + 0x7c]
    mov word [eax], 0xffff
    mov eax, dword [esp + 0x80]
    mov word [eax], 0xffff
    mov eax, dword [esp + 0x84]
    mov word [eax], 0xffff
    mov eax, dword [esp + 0x88]
    mov dword [eax], 0
    movsx eax, cx
    cmp eax, -1
    je near .done
    movsx esi, word [esp + 0x78]
    lea eax, [esi + 0xa00]
    and eax, 0x7ff
    mov ax, word [nosplit eax*2 + SINE_TABLE]
    cwde 
    mov ebx, ebp
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov edi, eax
    mov dword [esp + 0x50], eax
    lea eax, [esi + 0x800]
    and eax, 0x7ff
    mov ax, word [nosplit eax*2 + SINE_TABLE]
    cwde 
    mov ebx, ebp
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov dword [esp + 0x4c], eax
    xor ebx, ebx
    mov dword [esp + 0x2c], ebx
    mov eax, dword [esp + 0xc]
    add eax, edi
    mov dword [esp + 0x48], eax
    mov eax, dword [esp + 8]
    add eax, edx
    mov dword [esp + 0x44], eax
    mov eax, dword [esp + 4]
    mov dword [esp + 0x3c], eax
    mov eax, dword [esp]
    mov word [SECTOR_QUEUE], ax
    xor edx, edx
    mov dword [esp + 0x58], edx
    mov dword [esp + 0x60], 1
.visit_sector:
    mov eax, dword [esp + 0x58]
    cmp ax, word [esp + 0x60]
    jge near .done
    cwde 
    mov ax, word [nosplit eax*2 + SECTOR_QUEUE]
    mov dword [esp + 0x5c], eax
    cwde 
    shl eax, 5
    mov dx, word [eax + SECTOR_WALL_START]
    mov ax, word [eax + SECTOR_WALL_COUNT]
    add eax, edx
    dec eax
    mov dword [esp + 0x64], eax
    movsx edi, dx
    jmp near .check_walls
.test_sector_tags:
    mov eax, edi
    shl eax, 5
    xor esi, esi
    mov word [esp + 0x54], si
    mov dx, word [eax + WALL_NEXT_SECTOR]
    test dx, dx
    jl short .test_wall_tags
    movsx eax, dx
    shl eax, 5
    cmp dword [eax + SECTOR_LOW_TAG], 0
    je short .test_wall_tags
    mov word [esp + 0x54], 1
.test_wall_tags:
    mov eax, edi
    shl eax, 5
    cmp dword [eax + WALL_LOW_TAG], 0
    je short .branch_153
    or byte [esp + 0x54], 2
.branch_153:
    cmp word [esp + 0x54], 0
    jne short .test_intersection
    mov eax, edi
    shl eax, 5
    cmp word [eax + WALL_NEXT_SECTOR], 0
    jl near .next_wall
.test_intersection:
    mov esi, edi
    shl esi, 5
    mov eax, dword [esi + WALL_X]
    mov ecx, dword [esi + WALL_Y]
    movsx edx, word [esi + WALL_POINT2]
    shl edx, 5
    mov ebp, dword [edx + WALL_X]
    mov edx, dword [edx + WALL_Y]
    mov ebx, eax
    sub ebx, dword [esp + 0xc]
    mov dword [esp + 0x20], ebx
    mov ebx, edx
    sub ebx, dword [esp + 8]
    mov dword [esp + 0x24], ebx
    mov ebx, dword [esp + 0x20]
    imul ebx, dword [esp + 0x24]
    mov dword [esp + 0x24], ebx
    mov ebx, ebp
    sub ebx, dword [esp + 0xc]
    mov dword [esp + 0x28], ebx
    mov ebx, ecx
    sub ebx, dword [esp + 8]
    mov dword [esp + 0x20], ebx
    mov ebx, dword [esp + 0x28]
    imul ebx, dword [esp + 0x20]
    mov dword [esp + 0x28], ebx
    mov ebx, dword [esp + 0x24]
    cmp ebx, dword [esp + 0x28]
    jl near .next_wall
    push 0
    lea ebx, [esp + 0x18]
    push ebx
    lea ebx, [esp + 0x20]
    push ebx
    lea ebx, [esp + 0x28]
    push ebx
    push edx
    push ebp
    push ecx
    push eax
    mov ebp, dword [esp + 0x5c]
    push ebp
    mov eax, dword [esp + 0x68]
    push eax
    mov eax, dword [esp + 0x34]
    mov edx, dword [esp + 0x30]
    mov ebx, dword [esp + 0x2c]
    mov ecx, dword [esp + 0x70]
    call INTERSECT_SEGMENTS
    cmp eax, 1
    jne near .next_wall
    mov eax, dword [esp + 0x54]
    xor ah, ah
    and al, 1
    test ax, ax
    jle near .branch_2bb
    mov ax, word [esi + WALL_NEXT_SECTOR]
    mov edx, dword [esp + 0x7c]
    mov word [edx], ax
    movsx ebp, word [esp + 0x78]
    lea eax, [ebp + 0xa00]
    and eax, 0x7ff
    mov dx, word [nosplit eax*2 + SINE_TABLE]
    mov eax, dword [esp + 0x1c]
    sub eax, dword [esp + 0xc]
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    lea eax, [ebp + 0x800]
    and eax, 0x7ff
    mov dx, word [nosplit eax*2 + SINE_TABLE]
    mov eax, dword [esp + 0x18]
    sub eax, dword [esp + 8]
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add esi, eax
    mov eax, dword [esp + 0x88]
    mov dword [eax], esi
    mov eax, dword [esp + 0x1c]
    mov dword [esp + 0x48], eax
    mov eax, dword [esp + 0x18]
    mov dword [esp + 0x44], eax
    mov eax, dword [esp + 0x14]
    mov dword [esp + 0x3c], eax
.branch_2bb:
    mov eax, dword [esp + 0x54]
    xor ah, ah
    and al, 2
    test ax, ax
    jle near .branch_350
    mov eax, dword [esp + 0x80]
    mov word [eax], di
    movsx esi, word [esp + 0x78]
    lea eax, [esi + 0xa00]
    and eax, 0x7ff
    mov dx, word [nosplit eax*2 + SINE_TABLE]
    mov eax, dword [esp + 0x1c]
    sub eax, dword [esp + 0xc]
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov ebp, eax
    lea eax, [esi + 0x800]
    and eax, 0x7ff
    mov dx, word [nosplit eax*2 + SINE_TABLE]
    mov eax, dword [esp + 0x18]
    sub eax, dword [esp + 8]
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add ebp, eax
    mov eax, dword [esp + 0x88]
    mov dword [eax], ebp
    mov eax, dword [esp + 0x1c]
    mov dword [esp + 0x48], eax
    mov eax, dword [esp + 0x18]
    mov dword [esp + 0x44], eax
    mov eax, dword [esp + 0x14]
    mov dword [esp + 0x3c], eax
.branch_350:
    mov ecx, edi
    shl ecx, 5
    mov ax, word [ecx + WALL_NEXT_SECTOR]
    test ax, ax
    jl short .next_wall
    mov ecx, eax
    xor ebx, ebx
    xor eax, eax
    movsx edx, word [esp + 0x60]
    jmp short .branch_379
.find_queued_sector:
    cmp cx, word [nosplit eax*2 + SECTOR_QUEUE]
    je short .next_wall
    inc eax
.branch_379:
    cmp eax, edx
    jl short .find_queued_sector
    test bx, bx
    jne short .next_wall
    mov word [nosplit edx*2 + SECTOR_QUEUE], cx
    inc dword [esp + 0x60]
.next_wall:
    inc edi
.check_walls:
    movsx eax, word [esp + 0x64]
    cmp edi, eax
    jle near .test_sector_tags
    movsx edi, word [esp + 0x5c]
    movsx edi, word [nosplit edi*2 + SECTOR_SPRITE_HEADS]
.test_sprite:
    cmp edi, -1
    je near .next_sector
    mov esi, edi
    shl esi, 2
    add esi, edi
    shl esi, 3
    cmp dword [esi + SPRITE_LOW_TAG], 0
    je near .next_sprite
    mov eax, dword [esi + SPRITE_X]
    mov ecx, dword [esi + SPRITE_Y]
    mov edx, dword [esi + SPRITE_Z]
    mov dword [esp + 0x38], edx
    mov ebp, dword [esp + 0xc]
    sub eax, ebp
    mov dword [esp + 0x30], eax
    mov edx, dword [esp + 0x50]
    imul edx, eax
    mov ebx, dword [esp + 8]
    sub ecx, ebx
    mov dword [esp + 0x34], ecx
    mov eax, dword [esp + 0x4c]
    imul eax, ecx
    add edx, eax
    mov dword [esp + 0x40], edx
    test edx, edx
    jle near .next_sprite
    mov ebp, dword [esp + 0x50]
    imul ebp, ebp
    mov eax, dword [esp + 0x4c]
    imul eax, eax
    add ebp, eax
    je near .next_sprite
    mov eax, dword [esp + 0x2c]
    mov ebx, edx
    mov ecx, ebp
    imul ebx
    idiv ecx
    mov edx, dword [esp + 4]
    add edx, eax
    mov dword [esp + 0x14], edx
    movsx eax, word [esi + SPRITE_TILE]
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    xor edx, edx
    mov dl, byte [esi + SPRITE_Y_REPEAT]
    imul eax, edx
    mov edx, dword [esp + 0x14]
    mov ebx, dword [esp + 0x38]
    cmp edx, ebx
    jg near .next_sprite
    shl eax, 8
    sar eax, 6
    mov edx, ebx
    sub edx, eax
    cmp edx, dword [esp + 0x14]
    jg near .next_sprite
    mov edx, dword [esp + 0x50]
    imul edx, dword [esp + 0x34]
    mov eax, dword [esp + 0x4c]
    imul eax, dword [esp + 0x30]
    sub edx, eax
    mov dword [esp + 0x10], edx
    mov eax, dword [esp + 0x50]
    mov ebx, edx
    mov ecx, ebp
    imul ebx
    idiv ecx
    mov dword [esp + 0x28], eax
    mov eax, dword [esp + 0x4c]
    mov ebx, dword [esp + 0x10]
    mov ecx, ebp
    imul ebx
    idiv ecx
    mov edx, dword [esp + 0x28]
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
    mov eax, dword [esp + 0x50]
    mov ebx, dword [esp + 0x40]
    mov ecx, ebp
    imul ebx
    idiv ecx
    mov edx, dword [esp + 0xc]
    add edx, eax
    mov dword [esp + 0x1c], edx
    mov eax, dword [esp + 0x4c]
    mov ebx, dword [esp + 0x40]
    mov ecx, ebp
    imul ebx
    idiv ecx
    mov edx, dword [esp + 8]
    add edx, eax
    mov dword [esp + 0x18], edx
    mov eax, dword [esp + 0x1c]
    mov esi, dword [esp + 0xc]
    sub eax, esi
    or eax, eax
    jns short .branch_523
    neg eax
.branch_523:
    mov edx, eax
    mov eax, dword [esp + 0x18]
    mov ebp, dword [esp + 8]
    sub eax, ebp
    or eax, eax
    jns short .branch_535
    neg eax
.branch_535:
    lea ecx, [edx + eax]
    mov eax, dword [esp + 0x48]
    sub eax, esi
    or eax, eax
    jns short .branch_544
    neg eax
.branch_544:
    mov edx, eax
    mov eax, dword [esp + 0x44]
    sub eax, ebp
    or eax, eax
    jns short .branch_552
    neg eax
.branch_552:
    add eax, edx
    cmp ecx, eax
    jge near .next_sprite
    mov eax, dword [esp + 0x84]
    mov word [eax], di
    movsx ebp, word [esp + 0x78]
    lea eax, [ebp + 0xa00]
    and eax, 0x7ff
    mov dx, word [nosplit eax*2 + SINE_TABLE]
    mov eax, dword [esp + 0x1c]
    sub eax, esi
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    lea eax, [ebp + 0x800]
    and eax, 0x7ff
    mov dx, word [nosplit eax*2 + SINE_TABLE]
    mov eax, dword [esp + 0x18]
    sub eax, dword [esp + 8]
    movsx ebx, dx
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    add esi, eax
    mov eax, dword [esp + 0x88]
    mov dword [eax], esi
    mov eax, dword [esp + 0x1c]
    mov dword [esp + 0x48], eax
    mov eax, dword [esp + 0x18]
    mov dword [esp + 0x44], eax
    mov eax, dword [esp + 0x14]
    mov dword [esp + 0x3c], eax
.next_sprite:
    movsx edi, word [nosplit edi*2 + NEXT_SECTOR_SPRITE]
    jmp near .test_sprite
.next_sector:
    inc dword [esp + 0x58]
    jmp near .visit_sector
.done:
    xor eax, eax
    add esp, 0x68
    pop ebp
    pop edi
    pop esi
    ret 0x18
