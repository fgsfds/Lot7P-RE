bits 32

; Shell-sort projected sprites by depth, then interleave them with masked walls.
; Compact sprites already drawn before a wall and drain both remaining lists.
draw_masked_pass:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov edi, dword [VISIBLE_SPRITE_COUNT]
    sar edi, 1
.sort_gap:
    xor edx, edx
    mov dword [esp + 4], edx
    jmp near .check_sort
.compare_pair:
    lea esi, [ebx + edi]
    mov edx, esi
    shl edx, 2
    mov eax, ebx
    shl eax, 2
    mov ecx, dword [eax + SPRITE_DEPTH]
    cmp ecx, dword [edx + SPRITE_DEPTH]
    jle near .advance_sort
    test ebx, ebx
    jl near .advance_sort
    mov ecx, dword [eax + SPRITE_PROJECTED_X]
    mov ebp, dword [edx + SPRITE_PROJECTED_X]
    mov dword [eax + SPRITE_PROJECTED_X], ebp
    mov dword [edx + SPRITE_PROJECTED_X], ecx
    mov ecx, dword [eax + SPRITE_DEPTH]
    mov ebp, dword [edx + SPRITE_DEPTH]
    mov dword [eax + SPRITE_DEPTH], ebp
    mov dword [edx + SPRITE_DEPTH], ecx
    mov dx, word [nosplit ebx*2 + SPRITE_DRAW_PARAMETER]
    mov dword [esp + 8], edx
    mov cx, word [nosplit esi*2 + SPRITE_DRAW_PARAMETER]
    mov word [nosplit ebx*2 + SPRITE_DRAW_PARAMETER], cx
    mov word [nosplit esi*2 + SPRITE_DRAW_PARAMETER], dx
    mov ch, byte [ebx + SPRITE_DRAW_FLAGS]
    mov cl, byte [esi + SPRITE_DRAW_FLAGS]
    mov byte [ebx + SPRITE_DRAW_FLAGS], cl
    mov byte [esi + SPRITE_DRAW_FLAGS], ch
    mov cx, word [nosplit ebx*2 + SPRITE_INDEX]
    mov dword [esp + 8], ecx
    mov cx, word [nosplit esi*2 + SPRITE_INDEX]
    mov word [nosplit ebx*2 + SPRITE_INDEX], cx
    mov eax, dword [esp + 8]
    mov word [nosplit esi*2 + SPRITE_INDEX], ax
    sub ebx, edi
    jmp near .compare_pair
.advance_sort:
    inc dword [esp + 4]
.check_sort:
    mov eax, dword [VISIBLE_SPRITE_COUNT]
    sub eax, edi
    mov ebx, dword [esp + 4]
    cmp eax, ebx
    jg near .compare_pair
    sar edi, 1
    test edi, edi
    jg near .sort_gap
    mov dword [PROFILE_INDEX], 7
.interleave:
    cmp dword [VISIBLE_SPRITE_COUNT], 0
    jle near .remaining_sprites
    mov dx, word [MASKED_WALL_COUNT]
    test dx, dx
    jle near .remaining_sprites
    movsx ebp, dx
    movsx ebp, word [nosplit ebp*2 + MASKED_WALL_SCAN_PREVIOUS]
    movsx edx, word [nosplit ebp*2 + SCAN_WALL]
    mov eax, dword [VISIBLE_SPRITE_COUNT]
    movsx eax, word [nosplit eax*2 + SPRITE_INDEX_PREVIOUS]
    call SPRITE_WALL_FRONT
    test eax, eax
    jne short .find_sprites
    mov ebx, dword [VISIBLE_SPRITE_COUNT]
    dec ebx
    mov dword [VISIBLE_SPRITE_COUNT], ebx
    mov eax, ebx
    xor edx, edx
    mov dl, byte [ebx + SPRITE_DRAW_FLAGS]
    push edx
    movsx ecx, word [nosplit ebx*2 + SPRITE_INDEX]
    movsx ebx, word [nosplit ebx*2 + SPRITE_DRAW_PARAMETER]
    mov edx, dword [eax*4 + SPRITE_DEPTH]
    mov eax, dword [eax*4 + SPRITE_PROJECTED_X]
    call DRAW_WORLD_SPRITE
    jmp near .interleave
.find_sprites:
    mov ebx, 0xffffffff
    xor edi, edi
    mov eax, dword [VISIBLE_SPRITE_COUNT]
    sub eax, 2
    mov dword [esp + 4], eax
    jmp near .check_candidates
.candidate:
    mov ecx, eax
    shl ecx, 2
    mov edx, dword [ecx + SPRITE_PROJECTED_X]
    sar edx, 8
    mov eax, ebp
    shl eax, 2
    cmp edx, dword [eax + SCAN_LEFT_X]
    jl short .next_candidate
    cmp edx, dword [eax + SCAN_RIGHT_X]
    jg short .next_candidate
    movsx edx, word [nosplit ebp*2 + SCAN_WALL]
    mov esi, dword [esp + 4]
    add esi, esi
    movsx eax, word [esi + SPRITE_INDEX]
    call SPRITE_WALL_FRONT
    test eax, eax
    jne short .next_candidate
    mov eax, dword [VISIBLE_SPRITE_COUNT]
    mov al, byte [eax + SPRITE_DRAW_FLAGS]
    and eax, 0xff
    push eax
    movsx eax, word [esi + SPRITE_INDEX]
    mov dword [esp + 4], eax
    movsx ebx, word [esi + SPRITE_DRAW_PARAMETER]
    mov edx, dword [ecx + SPRITE_DEPTH]
    mov eax, dword [ecx + SPRITE_PROJECTED_X]
    mov ecx, dword [esp + 4]
    call DRAW_WORLD_SPRITE
    mov word [esi + SPRITE_INDEX], 0xffff
    mov ebx, dword [esp + 4]
    inc edi
.next_candidate:
    dec dword [esp + 4]
.check_candidates:
    mov eax, dword [esp + 4]
    test eax, eax
    jge near .candidate
    test ebx, ebx
    jl near .draw_next_masked_wall
    mov dword [esp + 4], ebx
    jmp short .check_compaction
.compact_list:
    add eax, eax
    mov dx, word [eax + SPRITE_INDEX]
    test dx, dx
    jl short .advance_compaction
    mov ecx, dword [esp + 4]
    cmp ebx, ecx
    jge short .keep_compacted
    mov esi, dword [ecx*4 + SPRITE_PROJECTED_X]
    mov dword [ebx*4 + SPRITE_PROJECTED_X], esi
    mov ecx, dword [ecx*4 + SPRITE_DEPTH]
    mov dword [ebx*4 + SPRITE_DEPTH], ecx
    mov cx, word [eax + SPRITE_DRAW_PARAMETER]
    mov word [nosplit ebx*2 + SPRITE_DRAW_PARAMETER], cx
    mov ecx, dword [esp + 4]
    mov cl, byte [ecx + SPRITE_DRAW_FLAGS]
    mov byte [ebx + SPRITE_DRAW_FLAGS], cl
    mov word [nosplit ebx*2 + SPRITE_INDEX], dx
.keep_compacted:
    inc ebx
.advance_compaction:
    inc dword [esp + 4]
.check_compaction:
    mov eax, dword [esp + 4]
    mov edx, dword [VISIBLE_SPRITE_COUNT]
    cmp eax, edx
    jl short .compact_list
    mov ebx, edx
    sub ebx, edi
    mov dword [VISIBLE_SPRITE_COUNT], ebx
.draw_next_masked_wall:
    mov bx, word [MASKED_WALL_COUNT]
    dec ebx
    mov word [MASKED_WALL_COUNT], bx
    movsx eax, bx
    call DRAW_MASKED_WALL
    jmp near .interleave
.remaining_sprites:
    mov ecx, dword [VISIBLE_SPRITE_COUNT]
    test ecx, ecx
    jle short .remaining_walls
    lea esi, [ecx - 1]
    mov dword [VISIBLE_SPRITE_COUNT], esi
    xor edx, edx
    mov dl, byte [esi + SPRITE_DRAW_FLAGS]
    push edx
    movsx ecx, word [nosplit esi*2 + SPRITE_INDEX]
    movsx ebx, word [nosplit esi*2 + SPRITE_DRAW_PARAMETER]
    mov edx, dword [esi*4 + SPRITE_DEPTH]
    mov eax, dword [esi*4 + SPRITE_PROJECTED_X]
    call DRAW_WORLD_SPRITE
    jmp short .remaining_sprites
.remaining_walls:
    mov bx, word [MASKED_WALL_COUNT]
    test bx, bx
    jle short .done
    mov ecx, ebx
    dec ecx
    mov word [MASKED_WALL_COUNT], cx
    movsx eax, cx
    call DRAW_MASKED_WALL
    jmp short .remaining_walls
.done:
    xor edi, edi
    mov dword [PROFILE_INDEX], edi
    add esp, 0xc
    jmp near RESTORE_REGISTERS
