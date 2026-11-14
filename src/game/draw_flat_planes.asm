bits 32

%include "table_sqrt.inc"

; Configure texture scaling and select the span drawing setup.
%macro set_up_plane_spans 1
    test byte [PLANE_FLAGS], 0x8
    jnz short %%calculate_double_scale_shifts
    movsx eax, word [TEXTURE_TILE]
    mov dl, [eax + TILE_SIZE_BITS]
    and dl, 0xf
    mov dh, 0x8
    sub dh, dl
    mov [TEXTURE_U_SHIFT], dh
    mov al, [eax + TILE_SIZE_BITS]
    and eax, strict dword 0xff
    sar eax, byte 0x4
    mov edx, 0x8
    sub edx, eax
    mov [TEXTURE_V_SHIFT], dl
    jmp short %%prepare_span_drawer
%%calculate_double_scale_shifts:
    movsx eax, word [TEXTURE_TILE]
    cmp byte [eax + TILE_SIZE_BITS], 0x66
    jnz short %%set_double_scale_shifts
    mov ah, 0x3
    mov [TEXTURE_U_SHIFT], ah
    mov [TEXTURE_V_SHIFT], ah
    jmp short %%prepare_span_drawer
%%set_double_scale_shifts:
    mov ch, 0x2
    mov [TEXTURE_U_SHIFT], ch
    mov [TEXTURE_V_SHIFT], ch
%%prepare_span_drawer:
    mov dword [PROFILE_INDEX], 0x3
    cmp byte [GRAVE_KEY_STATE], 0x2
    jnz short %%select_span_drawer
%%wait_for_backspace:
    cmp byte [BACKSPACE_KEY_STATE], 0x0
    jz short %%wait_for_backspace
    xor bh, bh
    mov [BACKSPACE_KEY_STATE], bh
%%select_span_drawer:
    cmp byte [SPAN_SETUP_MODE], 0x0
    jnz short %%setup_alternate_span_drawer
    mov ecx, [TEXTURE_CACHE_OFFSET]
    movsx eax, word [TEXTURE_TILE]
    xor ebx, ebx
    mov bl, [eax + TILE_SIZE_BITS]
    sar ebx, byte 0x4
    mov al, [eax + TILE_SIZE_BITS]
    and al, 0xf
    and eax, strict dword 0xff
    call SET_UP_SPANS
    jmp short %1
%%setup_alternate_span_drawer:
    mov ecx, [TEXTURE_CACHE_OFFSET]
    movsx eax, word [TEXTURE_TILE]
    xor ebx, ebx
    mov bl, [eax + TILE_SIZE_BITS]
    sar ebx, byte 0x4
    mov al, [eax + TILE_SIZE_BITS]
    and al, 0xf
    and eax, strict dword 0xff
    call SET_UP_ALTERNATE_SPANS
%endmacro

; Draw the flat ceiling and floor over a clipped wall group.
draw_flat_ceiling:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov ebp, eax
    mov [esp + 0x4], edx
    mov [esp + 0x10], ebx
    movsx eax, bx
    shl eax, byte 0x5
    mov edx, [eax + SECTOR_CEILING_Z]
    mov ebx, [VIEW_Z]
    sub edx, ebx
    mov [PLANE_Z_DELTA], edx
    test edx, edx
    jg near .return
    mov ax, [eax + SECTOR_CEILING_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .animate_texture
    xor edx, edx
    mov [TEXTURE_TILE], dx
.animate_texture:
    movsx eax, word [TEXTURE_TILE]
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .check_tile_dimensions
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.check_tile_dimensions:
    movsx eax, word [TEXTURE_TILE]
    lea edx, [eax + eax]
    ; Skip planes with an empty texture.
    cmp word [edx + TILE_WIDTHS], 0x0
    jng near .return
    cmp word [edx + TILE_HEIGHTS], 0x0
    jng near .return
    cmp dword [eax * 4 + TILE_CACHE_OFFSETS], -1
    jnz short .prepare_texture
    call LOAD_TILE
.prepare_texture:
    movsx eax, word [TEXTURE_TILE]
    mov eax, [eax * 4 + TILE_CACHE_OFFSETS]
    mov [TEXTURE_CACHE_OFFSET], eax
    movsx eax, word [esp + 0x10]
    shl eax, byte 0x5
    mov dl, [eax + SECTOR_CEILING_PALETTE]
    mov [TEXTURE_PALETTE], dl
    mov dl, [eax + SECTOR_CEILING_FLAGS]
    mov [PLANE_FLAGS], dl
    xor edx, edx
    mov dl, [eax + SECTOR_CEILING_SHADE]
    shl edx, byte 0x18
    mov [TEXTURE_SHADE], edx
    xor edx, edx
    mov dl, [eax + SECTOR_CEILING_PAN]
    shl edx, byte 0x18
    mov [TEXTURE_PAN], edx
    ; Align the texture with the first wall when requested.
    mov dl, [PLANE_FLAGS]
    and dl, 0x40
    test dl, dl
    jna near .calculate_texture_shifts
    mov ax, [eax + SECTOR_WALL_START]
    and eax, strict dword 0xffff
    shl eax, byte 0x5
    mov edx, [eax + WALL_X]
    mov [PLANE_ORIGIN_X], edx
    mov edx, [eax + WALL_Y]
    mov [PLANE_ORIGIN_Y], edx
    movsx eax, word [eax + WALL_POINT2]
    shl eax, byte 0x5
    mov edx, [eax + WALL_X]
    mov edi, [PLANE_ORIGIN_X]
    sub edx, edi
    mov [ALIGNMENT_X], edx
    mov eax, [eax + WALL_Y]
    mov edx, [PLANE_ORIGIN_Y]
    sub eax, edx
    mov [ALIGNMENT_Y], eax
    mov eax, edi
    sub eax, [VIEW_X]
    shl eax, byte 0x14
    mov [PLANE_ORIGIN_X], eax
    mov eax, edx
    sub eax, [VIEW_Y]
    shl eax, byte 0x14
    mov [PLANE_ORIGIN_Y], eax
    mov eax, [ALIGNMENT_X]
    imul eax, eax
    mov edx, [ALIGNMENT_Y]
    imul edx, edx
    add eax, edx
    lookup_sqrt_abs .normalize_alignment
.normalize_alignment:
    mov ebx, eax
    mov eax, 0x100000
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    mov [ALIGNMENT_SCALE], eax
    mov edx, [ALIGNMENT_X]
    imul edx, eax
    mov [ALIGNMENT_X], edx
    mov edx, [ALIGNMENT_Y]
    imul edx, eax
    mov [ALIGNMENT_Y], edx
.calculate_texture_shifts:
    set_up_plane_spans .initialize_span_edges
.initialize_span_edges:
    mov esi, [ebp * 4 + CLIP_UPPER_Y]
    dec esi
    mov edi, esi
    jmp near .check_column
    ; Turn the per-column clipping bounds into horizontal spans.
.scan_column:
    mov eax, ebp
    shl eax, byte 0x2
    mov edx, [eax + CLIP_UPPER_Y]
    dec edx
    mov [esp + 0x8], edx
    mov edx, [eax + SCAN_CEILING_Y]
    mov [esp + 0xc], edx
    mov ebx, [eax + CLIP_LOWER_Y]
    cmp edx, ebx
    jng short .check_column_opening
    mov [esp + 0xc], ebx
.check_column_opening:
    mov eax, [esp + 0xc]
    dec eax
    mov ecx, [esp + 0x8]
    cmp eax, ecx
    jng near .flush_closed_column
    cmp edi, ecx
    jg short .flush_to_new_upper_edge
.flush_to_old_upper_edge:
    lea eax, [edi - 0x1]
    cmp esi, eax
    jnl short .save_upper_edge
    movsx ecx, word [esp + 0x10]
    inc esi
    lea edx, [ebp - 0x1]
    mov eax, [esi * 4 + SPAN_START_X]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_to_old_upper_edge
.save_upper_edge:
    mov esi, [esp + 0x8]
    jmp short .flush_lower_rows
.flush_to_new_upper_edge:
    cmp esi, [esp + 0x8]
    jnl short .reopen_upper_rows
    movsx ecx, word [esp + 0x10]
    inc esi
    lea edx, [ebp - 0x1]
    mov eax, [esi * 4 + SPAN_START_X]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_to_new_upper_edge
.reopen_upper_rows:
    mov ecx, [esp + 0x8]
.set_upper_row_starts:
    cmp esi, ecx
    jng short .flush_lower_rows
    mov [esi * 4 + SPAN_START_X], ebp
    dec esi
    jmp short .set_upper_row_starts
.flush_lower_rows:
    cmp edi, [esp + 0xc]
    jng short .reopen_lower_rows
    movsx ecx, word [esp + 0x10]
    dec edi
    lea edx, [ebp - 0x1]
    mov eax, [edi * 4 + SPAN_START_X]
    mov ebx, edi
    call DRAW_PLANE_SPAN
    jmp short .flush_lower_rows
.reopen_lower_rows:
    mov edx, [esp + 0xc]
.set_lower_row_starts:
    cmp edi, edx
    jnl short .next_column
    mov [edi * 4 + SPAN_START_X], ebp
    inc edi
    jmp short .set_lower_row_starts
    ; Flush the open spans before skipping a closed column.
.flush_closed_column:
    lea eax, [edi - 0x1]
    cmp esi, eax
    jnl short .reset_edges
    movsx eax, word [esp + 0x10]
    mov [esp], eax
    inc esi
    lea edx, [ebp - 0x1]
    mov eax, [esi * 4 + SPAN_START_X]
    mov ebx, esi
    mov ecx, [esp]
    call DRAW_PLANE_SPAN
    jmp short .flush_closed_column
.reset_edges:
    mov esi, [ebp * 4 + CLIP_UPPER_Y_NEXT]
    dec esi
    mov edi, esi
.next_column:
    inc ebp
.check_column:
    cmp ebp, [esp + 0x4]
    jng near .scan_column
.flush_final_spans:
    lea eax, [edi - 0x1]
    cmp esi, eax
    jnl short .restore_profile_index
    movsx ecx, word [esp + 0x10]
    inc esi
    mov eax, [esi * 4 + SPAN_START_X]
    mov edx, [esp + 0x4]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_final_spans
.restore_profile_index:
    mov dword [PROFILE_INDEX], 0x1
.return:
    add esp, 0x14
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret

draw_flat_floor:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov ebp, eax
    mov [esp + 0x4], edx
    mov [esp + 0xc], ebx
    movsx eax, bx
    shl eax, byte 0x5
    mov edx, [VIEW_Z]
    mov ebx, [eax + SECTOR_FLOOR_Z]
    sub edx, ebx
    mov [PLANE_Z_DELTA], edx
    test edx, edx
    jg near .return
    mov ax, [eax + SECTOR_FLOOR_TILE]
    mov [TEXTURE_TILE], ax
    cwde
    test eax, 0xfffff000
    jz short .check_tile_dimensions
    xor edx, edx
    mov [TEXTURE_TILE], dx
    ; Skip planes with an empty texture.
.check_tile_dimensions:
    movsx eax, word [TEXTURE_TILE]
    lea edx, [eax + eax]
    cmp word [edx + TILE_WIDTHS], 0x0
    jng near .return
    cmp word [edx + TILE_HEIGHTS], 0x0
    jng near .return
    test byte [eax * 4 + TILE_ANIMATION], 0xc0
    jz short .load_tile_if_needed
    call TILE_ANIMATION_OFFSET
    add [TEXTURE_TILE], ax
.load_tile_if_needed:
    movsx eax, word [TEXTURE_TILE]
    cmp dword [eax * 4 + TILE_CACHE_OFFSETS], -1
    jnz short .prepare_texture
    call LOAD_TILE
.prepare_texture:
    movsx eax, word [TEXTURE_TILE]
    mov eax, [eax * 4 + TILE_CACHE_OFFSETS]
    mov [TEXTURE_CACHE_OFFSET], eax
    movsx eax, word [esp + 0xc]
    shl eax, byte 0x5
    mov dl, [eax + SECTOR_FLOOR_PALETTE]
    mov [TEXTURE_PALETTE], dl
    mov dl, [eax + SECTOR_FLOOR_FLAGS]
    mov [PLANE_FLAGS], dl
    xor edx, edx
    mov dl, [eax + SECTOR_FLOOR_SHADE]
    shl edx, byte 0x18
    mov [TEXTURE_SHADE], edx
    xor edx, edx
    mov dl, [eax + SECTOR_FLOOR_PAN]
    shl edx, byte 0x18
    mov [TEXTURE_PAN], edx
    ; Align the texture with the first wall when requested.
    mov dl, [PLANE_FLAGS]
    and dl, 0x40
    test dl, dl
    jna near .calculate_texture_shifts
    mov ax, [eax + SECTOR_WALL_START]
    and eax, strict dword 0xffff
    shl eax, byte 0x5
    mov edx, [eax + WALL_X]
    mov [PLANE_ORIGIN_X], edx
    mov edx, [eax + WALL_Y]
    mov [PLANE_ORIGIN_Y], edx
    movsx eax, word [eax + WALL_POINT2]
    shl eax, byte 0x5
    mov edx, [eax + WALL_X]
    mov edi, [PLANE_ORIGIN_X]
    sub edx, edi
    mov [ALIGNMENT_X], edx
    mov eax, [eax + WALL_Y]
    mov edx, [PLANE_ORIGIN_Y]
    sub eax, edx
    mov [ALIGNMENT_Y], eax
    mov eax, edi
    sub eax, [VIEW_X]
    shl eax, byte 0x14
    mov [PLANE_ORIGIN_X], eax
    mov eax, edx
    sub eax, [VIEW_Y]
    shl eax, byte 0x14
    mov [PLANE_ORIGIN_Y], eax
    mov edx, [ALIGNMENT_X]
    imul edx, edx
    mov eax, [ALIGNMENT_Y]
    imul eax, eax
    add eax, edx
    lookup_sqrt_abs .normalize_alignment
.normalize_alignment:
    mov ebx, eax
    mov eax, 0x100000
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    mov [ALIGNMENT_SCALE], eax
    mov edx, [ALIGNMENT_X]
    imul edx, eax
    mov [ALIGNMENT_X], edx
    mov edx, [ALIGNMENT_Y]
    imul edx, eax
    mov [ALIGNMENT_Y], edx
.calculate_texture_shifts:
    set_up_plane_spans .initialize_span_edges
.initialize_span_edges:
    mov esi, [ebp * 4 + SCAN_FLOOR_Y]
    dec esi
    mov eax, [ebp * 4 + CLIP_UPPER_Y]
    dec eax
    cmp esi, eax
    jnl short .set_initial_lower_edge
    mov esi, eax
.set_initial_lower_edge:
    mov edi, esi
    jmp near .check_column
    ; Clip the floor spans against the projected floor and the open window.
.scan_column:
    mov edx, [ebp * 4 + SCAN_FLOOR_Y]
    dec edx
    mov [esp + 0x8], edx
    mov eax, [ebp * 4 + CLIP_UPPER_Y]
    dec eax
    cmp eax, edx
    jng short .check_column_opening
    mov [esp + 0x8], eax
.check_column_opening:
    mov eax, [ebp * 4 + CLIP_LOWER_Y]
    mov [esp], eax
    dec eax
    mov ecx, [esp + 0x8]
    cmp eax, ecx
    jng near .flush_closed_column
    cmp edi, ecx
    jg short .flush_to_new_upper_edge
.flush_to_old_upper_edge:
    lea eax, [edi - 0x1]
    cmp esi, eax
    jnl short .save_upper_edge
    movsx ecx, word [esp + 0xc]
    inc esi
    lea edx, [ebp - 0x1]
    mov eax, [esi * 4 + SPAN_START_X]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_to_old_upper_edge
.save_upper_edge:
    mov esi, [esp + 0x8]
    jmp short .flush_lower_rows
.flush_to_new_upper_edge:
    cmp esi, [esp + 0x8]
    jnl short .reopen_upper_rows
    movsx ecx, word [esp + 0xc]
    inc esi
    lea edx, [ebp - 0x1]
    mov eax, [esi * 4 + SPAN_START_X]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_to_new_upper_edge
.reopen_upper_rows:
    mov ecx, [esp + 0x8]
.set_upper_row_starts:
    cmp esi, ecx
    jng short .flush_lower_rows
    mov [esi * 4 + SPAN_START_X], ebp
    dec esi
    jmp short .set_upper_row_starts
.flush_lower_rows:
    cmp edi, [esp]
    jng short .reopen_lower_rows
    movsx ecx, word [esp + 0xc]
    dec edi
    lea edx, [ebp - 0x1]
    mov eax, [edi * 4 + SPAN_START_X]
    mov ebx, edi
    call DRAW_PLANE_SPAN
    jmp short .flush_lower_rows
.reopen_lower_rows:
    mov edx, [esp]
.set_lower_row_starts:
    cmp edi, edx
    jnl short .next_column
    mov [edi * 4 + SPAN_START_X], ebp
    inc edi
    jmp short .set_lower_row_starts
.flush_closed_column:
    lea eax, [edi - 0x1]
    cmp esi, eax
    jnl short .reset_edges
    movsx ecx, word [esp + 0xc]
    inc esi
    lea edx, [ebp - 0x1]
    mov eax, [esi * 4 + SPAN_START_X]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_closed_column
.reset_edges:
    mov esi, [ebp * 4 + SCAN_FLOOR_Y_NEXT]
    dec esi
    mov eax, [ebp * 4 + CLIP_UPPER_Y_NEXT]
    dec eax
    cmp esi, eax
    mov edi, esi
.next_column:
    inc ebp
.check_column:
    cmp ebp, [esp + 0x4]
    jng near .scan_column
.flush_final_spans:
    lea eax, [edi - 0x1]
    cmp esi, eax
    jnl short .restore_profile_index
    movsx ecx, word [esp + 0xc]
    inc esi
    mov eax, [esi * 4 + SPAN_START_X]
    mov edx, [esp + 0x4]
    mov ebx, esi
    call DRAW_PLANE_SPAN
    jmp short .flush_final_spans
.restore_profile_index:
    mov dword [PROFILE_INDEX], 0x1
.return:
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
