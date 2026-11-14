bits 32

; Visible sector collection and wall ordering tests.
scan_visible_sectors:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x8
    push eax
    cwde
    cmp eax, -1
    jz near SCAN_SECTORS_RETURN
    mov eax, [esp]
    mov [SECTOR_STACK], ax
    mov word [SECTOR_STACK_COUNT], 0x1
    jmp near .pop_sector
.scan_walls:
    ; Build chains of adjacent projected wall scans.
    movsx eax, word [esp]
    mov byte [eax + VISITED_SECTORS], 0x1
    shl eax, byte 0x5
    mov si, [eax + SECTOR_WALL_START]
    mov di, [eax + SECTOR_WALL_COUNT]
    add edi, esi
    dec edi
    mov ax, [SCAN_COUNT]
    mov [esp + 0x8], eax
    mov ebx, eax
    jmp short .check_wall
.scan_wall:
    movsx edx, si
    movsx eax, word [esp]
    call PROJECT_WALL
    cmp eax, 0x1
    jnz short .check_wall_link
    movsx eax, word [SCAN_COUNT]
    mov dx, [SCAN_COUNT]
    mov [nosplit eax * 2 + PREVIOUS_SCAN_LINK], dx
.check_wall_link:
    movsx eax, si
    shl eax, byte 0x5
    cmp si, [eax + WALL_POINT2]
    jng short .next_wall
    mov ax, [SCAN_COUNT]
    cmp bx, ax
    jnl short .save_scan_count
    cwde
    mov [nosplit eax * 2 + PREVIOUS_SCAN_LINK], bx
.save_scan_count:
    mov bx, [SCAN_COUNT]
.next_wall:
    inc esi
.check_wall:
    cmp si, di
    jng short .scan_wall
    mov cx, [WALL_GROUP_COUNT]
    mov esi, [esp + 0x8]
    jmp short .check_scan
.find_group_start:
    ; Split scan chains where wall links or screen intervals do not line up.
    movsx edi, si
    movsx edx, word [nosplit edi * 2 + SCAN_WALL]
    shl edx, byte 0x5
    movsx ebx, word [nosplit edi * 2 + NEXT_SCAN]
    mov dx, [edx + WALL_POINT2]
    cmp dx, [nosplit ebx * 2 + SCAN_WALL]
    jnz short .add_wall_group
    mov eax, [edi * 4 + SCAN_RIGHT]
    cmp eax, [ebx * 4 + SCAN_LEFT]
    jl short .next_scan
.add_wall_group:
    movsx eax, si
    mov bx, [WALL_GROUP_COUNT]
    movsx edx, bx
    mov di, [nosplit eax * 2 + NEXT_SCAN]
    mov [nosplit edx * 2 + GROUP_FIRST_SCAN], di
    mov word [nosplit eax * 2 + NEXT_SCAN], 0xffff
    inc ebx
    mov [WALL_GROUP_COUNT], bx
.next_scan:
    inc esi
.check_scan:
    cmp si, [SCAN_COUNT]
    jl short .find_group_start
    mov esi, ecx
    jmp short .check_group
.find_group_end:
    movsx ebx, si
    mov bx, [nosplit ebx * 2 + GROUP_FIRST_SCAN]
.follow_scan_link:
    movsx eax, bx
    add eax, eax
    movsx edx, word [eax + NEXT_SCAN]
    cmp edx, -1
    jz short .save_group_end
    mov bx, [eax + NEXT_SCAN]
    jmp short .follow_scan_link
.save_group_end:
    movsx eax, si
    mov [nosplit eax * 2 + GROUP_LAST_SCAN], bx
    inc esi
.check_group:
    cmp si, [WALL_GROUP_COUNT]
    jl short .find_group_end
    cmp word [SECTOR_STACK_COUNT], 0x0
    jng near SCAN_SECTORS_RETURN
.pop_sector:
    ; Pop a sector, then collect the sprites beyond the near plane.
    mov bx, [SECTOR_STACK_COUNT]
    dec ebx
    mov [SECTOR_STACK_COUNT], bx
    movsx eax, bx
    mov ax, [nosplit eax * 2 + SECTOR_STACK]
    mov [esp], eax
    movsx esi, ax
    mov si, [nosplit esi * 2 + SECTOR_SPRITE_HEADS]
.check_sector_sprite:
    movsx edx, si
    cmp edx, -1
    jz near .scan_walls
    mov edi, edx
    shl edi, byte 0x2
    add edi, edx
    shl edi, byte 0x3
    mov eax, [edi + SPRITE_X]
    mov edx, [VIEW_X]
    sub eax, edx
    mov edx, eax
    mov eax, [edi + SPRITE_Y]
    sub eax, [VIEW_Y]
    mov ebp, [VIEW_COS]
    imul ebp, edx
    mov ebx, [VIEW_SIN]
    imul ebx, eax
    add ebp, ebx
    sar ebp, byte 0x6
    cmp ebp, 0x400
    jng short .next_sprite
    imul eax, [VIEW_COS]
    imul edx, [VIEW_SIN]
    sub eax, edx
    sar eax, byte 0x6
    mov edx, [VIEW_WIDTH]
    shl edx, byte 0x7
    mov [esp + 0x4], edx
    mov ebx, edx
    mov ecx, ebp
    imul ebx
    idiv ecx
    mov edx, [esp + 0x4]
    add edx, eax
    mov eax, [VISIBLE_SPRITE_COUNT]
    mov [eax * 4 + SPRITE_SCREEN_X], edx
    mov [eax * 4 + SPRITE_DEPTH], ebp
    mov dx, [edi + SPRITE_TILE]
    mov [nosplit eax * 2 + VISIBLE_SPRITE_TILE], dx
    mov dl, [BASE_SHADE]
    mov [eax + VISIBLE_SPRITE_SHADE], dl
    mov [nosplit eax * 2 + VISIBLE_SPRITE_INDEX], si
    inc eax
    mov [VISIBLE_SPRITE_COUNT], eax
.next_sprite:
    movsx esi, si
    mov si, [nosplit esi * 2 + NEXT_SECTOR_SPRITE]
    jmp near .check_sector_sprite

compare_wall_segments:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    push eax
    push edx
    cwde
    movsx eax, word [nosplit eax * 2 + SCAN_WALL]
    shl eax, byte 0x5
    mov ecx, [eax + WALL_X]
    mov ebx, [eax + WALL_Y]
    movsx eax, word [eax + WALL_POINT2]
    shl eax, byte 0x5
    mov edx, [eax + WALL_X]
    mov [esp + 0x10], edx
    mov eax, [eax + WALL_Y]
    mov [esp + 0x18], eax
    movsx eax, word [esp]
    movsx eax, word [nosplit eax * 2 + SCAN_WALL]
    shl eax, byte 0x5
    mov edi, [eax + WALL_X]
    mov esi, [eax + WALL_Y]
    movsx eax, word [eax + WALL_POINT2]
    shl eax, byte 0x5
    mov edx, [eax + WALL_X]
    mov [esp + 0x14], edx
    mov eax, [eax + WALL_Y]
    mov [esp + 0x1c], eax
    ; Use cross products to compare the walls' endpoints and the viewer.
    mov eax, edi
    sub eax, ecx
    mov edx, [esp + 0x18]
    sub edx, ebx
    imul eax, edx
    mov [esp + 0xc], eax
    mov eax, [esp + 0x10]
    sub eax, ecx
    mov [esp + 0x8], eax
    mov eax, esi
    sub eax, ebx
    imul eax, [esp + 0x8]
    mov ebp, [esp + 0xc]
    sub ebp, eax
    mov eax, ebp
    mov ebp, [esp + 0x14]
    sub ebp, ecx
    imul edx, ebp
    mov ebp, [esp + 0x1c]
    sub ebp, ebx
    mov [esp + 0xc], ebp
    mov ebp, [esp + 0x8]
    imul ebp, [esp + 0xc]
    sub edx, ebp
    mov ebp, eax
    or ebp, edx
    jnz short .check_first_wall_sides
.collinear_walls:
    mov eax, -1
    jmp near .return
.check_first_wall_sides:
    test eax, eax
    jnz short .check_other_side
    mov eax, edx
.check_other_side:
    test edx, edx
    jnz short .compare_side_signs
    mov edx, eax
.compare_side_signs:
    test eax, eax
    setl byte [esp + 0x20]
    movzx ebp, byte [esp + 0x20]
    test edx, edx
    setl dl
    and edx, 0xff
    cmp ebp, edx
    jnz short .test_reverse_wall_order
    mov esi, [VIEW_X]
    sub esi, ecx
    mov edx, [esp + 0x18]
    sub edx, ebx
    imul esi, edx
    mov edx, [esp + 0x10]
    sub edx, ecx
    mov ecx, [VIEW_Y]
    sub ecx, ebx
    imul edx, ecx
    sub esi, edx
    test eax, eax
    setl al
    and eax, strict dword 0xff
    mov ebx, eax
    test esi, esi
    setl al
    and eax, strict dword 0xff
    cmp ebx, eax
    jnz short .return_second_wall
.return_first_wall:
    movsx eax, word [esp]
    jmp near .return
.return_second_wall:
    movsx eax, word [esp + 0x4]
    jmp near .return
.test_reverse_wall_order:
    mov ebp, ecx
    sub ebp, edi
    mov edx, [esp + 0x1c]
    sub edx, esi
    imul ebp, edx
    mov ecx, [esp + 0x14]
    sub ecx, edi
    sub ebx, esi
    mov eax, ecx
    imul eax, ebx
    sub ebp, eax
    mov eax, ebp
    mov ebx, [esp + 0x10]
    sub ebx, edi
    imul ebx, edx
    mov edx, [esp + 0x18]
    sub edx, esi
    imul edx, ecx
    sub ebx, edx
    mov edx, ebx
    mov ebx, ebp
    or ebx, edx
    jz near .collinear_walls
    test ebp, ebp
    jnz short .check_reverse_side
    mov eax, edx
.check_reverse_side:
    test edx, edx
    jnz short .compare_reverse_signs
    mov edx, eax
.compare_reverse_signs:
    test eax, eax
    setl bl
    and ebx, 0xff
    test edx, edx
    setl dl
    and edx, 0xff
    cmp ebx, edx
    jnz short .crossing_walls
    mov ebx, [VIEW_X]
    sub ebx, edi
    mov edx, [esp + 0x1c]
    sub edx, esi
    imul ebx, edx
    mov ecx, [esp + 0x14]
    sub ecx, edi
    mov edx, [VIEW_Y]
    sub edx, esi
    imul edx, ecx
    sub ebx, edx
    mov edx, ebx
    test eax, eax
    setl al
    and eax, strict dword 0xff
    mov ebx, eax
    test edx, edx
    setl al
    and eax, strict dword 0xff
    cmp ebx, eax
    jz near .return_second_wall
    jmp near .return_first_wall
.crossing_walls:
    mov eax, -2
.return:
    add esp, 0x24
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret

sprite_on_wall_side:
    push ebx
    push ecx
    push esi
    push edi
    mov ebx, eax
    movsx eax, dx
    shl eax, byte 0x5
    ; Use the wall endpoints to test which side contains the sprite.
    mov ecx, [eax + WALL_X]
    mov edx, [eax + WALL_Y]
    movsx eax, word [eax + WALL_POINT2]
    shl eax, byte 0x5
    mov esi, [eax + WALL_X]
    mov edi, [eax + WALL_Y]
    movsx ebx, bx
    mov eax, ebx
    shl eax, byte 0x2
    add eax, ebx
    mov ebx, [eax * 8 + SPRITE_X]
    mov eax, [eax * 8 + SPRITE_Y]
    sub esi, ecx
    sub eax, edx
    imul eax, esi
    sub ebx, ecx
    sub edi, edx
    imul ebx, edi
    cmp eax, ebx
    setnl al
    and eax, strict dword 0xff
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret

compare_wall_groups:
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x4
    mov esi, eax
    mov [esp], edx
    cwde
    movsx ecx, word [nosplit eax * 2 + GROUP_FIRST_SCAN]
    mov ecx, [ecx * 4 + SCAN_LEFT]
    movsx eax, word [nosplit eax * 2 + GROUP_LAST_SCAN]
    mov ebx, [eax * 4 + SCAN_RIGHT]
    inc ebx
    movsx eax, dx
    add eax, eax
    movsx edx, word [eax + GROUP_FIRST_SCAN]
    mov edx, [edx * 4 + SCAN_LEFT]
    movsx edi, word [eax + GROUP_LAST_SCAN]
    mov edi, [edi * 4 + SCAN_RIGHT]
    inc edi
    ; Reject disjoint screen ranges before comparing representative walls.
    cmp ecx, edi
    jnl near .disjoint_groups
    cmp edx, ebx
    jnl near .disjoint_groups
    cmp ecx, edx
    jl short .check_second_group_start
    cmp ecx, edi
    jg short .check_second_group_start
    mov ax, [eax + GROUP_FIRST_SCAN]
.find_second_group_scan:
    movsx ebx, ax
    cmp ecx, [ebx * 4 + SCAN_RIGHT]
    jng short .compare_second_group_scan
    mov ax, [nosplit ebx * 2 + NEXT_SCAN]
    jmp short .find_second_group_scan
.compare_second_group_scan:
    movsx ecx, si
    movsx edx, word [nosplit ecx * 2 + GROUP_FIRST_SCAN]
    mov eax, ebx
    call compare_wall_segments
    cmp eax, ebx
    jnz short .return_first_group
    movsx eax, word [esp]
    jmp short .return
.return_first_group:
    mov eax, ecx
    jmp short .return
.check_second_group_start:
    cmp edx, ecx
    jl short .disjoint_groups
    cmp edx, ebx
    jg short .disjoint_groups
    movsx eax, si
    mov ax, [nosplit eax * 2 + GROUP_FIRST_SCAN]
.find_first_group_scan:
    movsx ebx, ax
    cmp edx, [ebx * 4 + SCAN_RIGHT]
    jng short .compare_first_group_scan
    mov ax, [nosplit ebx * 2 + NEXT_SCAN]
    jmp short .find_first_group_scan
.compare_first_group_scan:
    movsx ecx, word [esp]
    movsx edx, word [nosplit ecx * 2 + GROUP_FIRST_SCAN]
    mov eax, ebx
    call compare_wall_segments
    cmp eax, ebx
    jnz short .return_first_group
    movsx eax, si
    jmp short .return
.disjoint_groups:
    mov eax, -1
.return:
    add esp, 0x4
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
