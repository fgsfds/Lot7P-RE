bits 32

; Draw a masked portal wall between the adjoining sectors' shared Z bounds.
; Project texture columns, apply saved occlusion bounds, and update picking.
draw_masked_wall:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x24
    movsx edi, ax
    movsx edi, word [nosplit edi*2 + MASKED_WALL_SCANS]
    movsx edx, word [nosplit edi*2 + SCAN_WALL]
    mov dword [esp + 0x10], edx
    movsx eax, word [nosplit edi*2 + SCAN_SECTOR]
    mov dword [esp + 4], eax
    mov eax, edx
    shl eax, 5
    movsx edx, word [eax + WALL_NEXT_SECTOR]
    mov eax, edx
    shl eax, 5
    mov eax, dword [eax + SECTOR_CEILING_Z]
    mov dword [esp + 0xc], eax
    mov eax, dword [esp + 4]
    shl eax, 5
    mov ebx, dword [eax + SECTOR_CEILING_Z]
    cmp ebx, dword [esp + 0xc]
    jle short .ceiling_ready
    mov dword [esp + 0xc], ebx
.ceiling_ready:
    mov eax, edx
    shl eax, 5
    mov eax, dword [eax + SECTOR_FLOOR_Z]
    mov dword [esp + 8], eax
    mov eax, dword [esp + 4]
    shl eax, 5
    mov edx, dword [eax + SECTOR_FLOOR_Z]
    cmp edx, dword [esp + 8]
    jge short .check_vertical_opening
    mov dword [esp + 8], edx
.check_vertical_opening:
    mov eax, dword [esp + 0xc]
    cmp eax, dword [esp + 8]
    jge near .done
    mov eax, dword [esp + 0x10]
    shl eax, 5
    movzx ebp, byte [eax + WALL_X_REPEAT]
    mov eax, dword [edi*4 + SCAN_LEFT_CAMERA_X]
    neg eax
    imul eax, ebp
    mov dword [esp + 0x14], eax
    mov ebx, dword [VIEW_WIDTH]
    mov eax, dword [edi*4 + SCAN_LEFT_CAMERA_Y]
    mov ecx, 2
    imul ebx
    shrd eax, edx, cl
    mov dword [esp], eax
    mov ebx, dword [edi*4 + SCAN_LEFT_CAMERA_X]
    mov eax, dword [VIEW_WIDTH]
    sar eax, 1
    mov edx, dword [edi*4 + SCAN_LEFT_X]
    sub edx, eax
    mov eax, edx
    mov ecx, 1
    imul ebx
    shrd eax, edx, cl
    mov edx, dword [esp]
    sub edx, eax
    mov eax, edx
    imul eax, ebp
    mov dword [esp + 0x1c], eax
    mov eax, dword [edi*4 + SCAN_RIGHT_CAMERA_X]
    sub eax, dword [edi*4 + SCAN_LEFT_CAMERA_X]
    sar eax, 1
    mov dword [esp + 0x18], eax
    mov ebx, dword [VIEW_WIDTH]
    mov eax, dword [edi*4 + SCAN_LEFT_CAMERA_Y]
    sub eax, dword [edi*4 + SCAN_RIGHT_CAMERA_Y]
    mov ecx, 3
    imul ebx
    shrd eax, edx, cl
    mov ebp, eax
    mov eax, dword [VIEW_WIDTH]
    sar eax, 1
    mov edx, dword [edi*4 + SCAN_LEFT_X]
    sub edx, eax
    mov eax, edx
    mov ebx, dword [esp + 0x18]
    mov ecx, 1
    imul ebx
    shrd eax, edx, cl
    add ebp, eax
    mov esi, dword [edi*4 + SCAN_LEFT_X]
    jmp short .check_even_columns
; Compute perspective-correct texture columns at every other screen X.
.project_even_column:
    test ebp, ebp
    je short .advance_even_column
    mov eax, dword [esp + 0x1c]
    mov ebx, ebp
    mov ecx, 8
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov dword [esi*4 + TEXTURE_COLUMN], eax
.advance_even_column:
    mov eax, dword [esp + 0x14]
    add dword [esp + 0x1c], eax
    add ebp, dword [esp + 0x18]
    add esi, 2
.check_even_columns:
    mov eax, edi
    shl eax, 2
    mov edx, dword [eax + SCAN_RIGHT_X]
    inc edx
    cmp esi, edx
    jle short .project_even_column
    mov esi, dword [eax + SCAN_LEFT_X]
    inc esi
    jmp short .check_odd_columns
; Interpolate the remaining columns between their neighbors.
.interpolate_odd_column:
    mov edx, dword [esi*4 + TEXTURE_COLUMN_PREVIOUS]
    add edx, dword [esi*4 + TEXTURE_COLUMN_NEXT]
    sar edx, 1
    mov dword [esi*4 + TEXTURE_COLUMN], edx
    add esi, 2
.check_odd_columns:
    mov eax, edi
    shl eax, 2
    cmp esi, dword [eax + SCAN_RIGHT_X]
    jle short .interpolate_odd_column
    mov eax, dword [eax + SCAN_LEFT_X]
    shl eax, 2
    cmp dword [eax + TEXTURE_COLUMN], 0
    jge short .clamp_right_column
    xor ebp, ebp
    mov dword [eax + TEXTURE_COLUMN], ebp
.clamp_right_column:
    mov edx, dword [esp + 0x10]
    shl edx, 5
    cmp byte [edx + WALL_X_REPEAT], 0
    jbe short .check_horizontal_flip
    mov eax, dword [edi*4 + SCAN_RIGHT_X]
    shl eax, 2
    mov dl, byte [edx + WALL_X_REPEAT]
    and edx, 0xff
    shl edx, 9
    cmp edx, dword [eax + TEXTURE_COLUMN]
    jg short .check_horizontal_flip
    dec edx
    mov dword [eax + TEXTURE_COLUMN], edx
.check_horizontal_flip:
    mov eax, dword [esp + 0x10]
    shl eax, 5
    mov dl, byte [eax + WALL_FLAGS]
    and dl, 8
    test dl, dl
    jbe short .prepare_depth
    mov al, byte [eax + WALL_X_REPEAT]
    and eax, 0xff
    shl eax, 9
    dec eax
    mov dword [esp + 0x20], eax
    mov esi, dword [edi*4 + SCAN_LEFT_X]
    jmp short .check_flip_columns
.flip_column:
    mov edx, dword [esp + 0x20]
    mov ebx, dword [esi*4 + TEXTURE_COLUMN]
    sub edx, ebx
    mov dword [esi*4 + TEXTURE_COLUMN], edx
    inc esi
.check_flip_columns:
    cmp esi, dword [edi*4 + SCAN_RIGHT_X]
    jle short .flip_column
; Interpolate reciprocal depth for the column drawer.
.prepare_depth:
    mov eax, 0x8000000
    mov edx, eax
    sar edx, 0x1f
    mov ecx, dword [edi*4 + SCAN_LEFT_DEPTH]
    idiv ecx
    mov ecx, eax
    mov eax, 0x8000000
    mov edx, eax
    sar edx, 0x1f
    mov esi, dword [edi*4 + SCAN_RIGHT_DEPTH]
    idiv esi
    mov edx, eax
    mov ebp, ecx
    mov eax, dword [edi*4 + SCAN_RIGHT_X]
    sub eax, dword [edi*4 + SCAN_LEFT_X]
    sub edx, ecx
    lea ebx, [eax + 1]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov esi, eax
    cmp dword [VIEW_WIDTH], 0x140
    je short .project_vertical_bounds
    mov ebx, dword [VIEW_SCALE]
    mov eax, ecx
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov ebp, eax
    mov ebx, dword [VIEW_SCALE]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
.project_vertical_bounds:
    mov ebx, dword [esp + 0xc]
    sub ebx, dword [VIEW_Z]
    mov eax, SCAN_CEILING_Y
    mov edx, edi
    call PROJECT_WALL_ROWS
    mov ebx, dword [esp + 8]
    sub ebx, dword [VIEW_Z]
    mov eax, SCAN_FLOOR_Y
    mov edx, edi
    call PROJECT_WALL_ROWS
    mov ecx, dword [edi*4 + SCAN_RIGHT_X]
    mov ebx, dword [edi*4 + SCAN_LEFT_X]
    sub ecx, ebx
    mov eax, ebx
    shl eax, 2
    add eax, COLUMN_DEPTH
    mov edx, ebp
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .fill_final_depth
.fill_depth_pair:
    mov dword [eax], edx
    add edx, esi
    mov dword [eax + 4], edx
    add edx, esi
    add eax, 8
    loop .fill_depth_pair
    test ebx, 1
    je short .prepare_texture
.fill_final_depth:
    mov dword [eax], edx
.prepare_texture:
    mov eax, dword [esp + 0x10]
    shl eax, 5
    mov dl, byte [eax + WALL_Y_REPEAT]
    mov byte [TEXTURE_V_STEP], dl
    mov dl, byte [eax + WALL_FLAGS]
    mov byte [TEXTURE_FLAGS], dl
    mov ax, word [eax + WALL_OVERLAY_TILE]
    mov word [TEXTURE_TILE], ax
    cwde 
    test eax, 0xfffff000
    je short .tile_valid
    xor edx, edx
    mov word [TEXTURE_TILE], dx
.tile_valid:
    mov eax, dword [esp + 0x10]
    shl eax, 5
    xor edx, edx
    mov dl, byte [eax + WALL_X_PAN]
    mov dword [TEXTURE_X_PAN], edx
    mov al, byte [eax + WALL_Y_PAN]
    and eax, 0xff
    mov dword [TEXTURE_Y_PAN], eax
    movsx eax, word [TEXTURE_TILE]
    test byte [eax*4 + TILE_ANIMATION], 0xc0
    je short .animation_ready
    call TILE_ANIMATION_OFFSET
    add word [TEXTURE_TILE], ax
.animation_ready:
    mov eax, dword [esp + 0x10]
    shl eax, 5
    mov al, byte [eax + WALL_PALETTE]
    mov byte [TEXTURE_PALETTE], al
    movsx eax, word [TEXTURE_TILE]
    xor edx, edx
    mov dl, byte [eax + TILE_SIZE_BITS]
    sar edx, 4
    mov word [TEXTURE_V_SHIFT], dx
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    movsx ecx, dx
    mov edx, 1
    shl edx, cl
    cmp edx, eax
    je short .shift_ready
    inc word [TEXTURE_V_SHIFT]
.shift_ready:
    mov eax, 0x20
    mov si, word [TEXTURE_V_SHIFT]
    sub eax, esi
    mov word [TEXTURE_V_SHIFT], ax
    test byte [TEXTURE_FLAGS], 4
    jne short .floor_aligned_texture
    mov eax, dword [VIEW_Z]
    sub eax, dword [esp + 0xc]
    xor edx, edx
    mov dl, byte [TEXTURE_V_STEP]
    jmp short .combine_vertical_offset
.floor_aligned_texture:
    mov edx, dword [VIEW_Z]
    sub edx, dword [esp + 8]
    xor eax, eax
    mov al, byte [TEXTURE_V_STEP]
.combine_vertical_offset:
    imul eax, edx
    movsx ecx, word [TEXTURE_V_SHIFT]
    sub ecx, 0xb
    shl eax, cl
    mov dword [TEXTURE_Z_OFFSET], eax
    mov eax, dword [TEXTURE_Y_PAN]
    shl eax, 0x18
    add dword [TEXTURE_Z_OFFSET], eax
    mov esi, dword [edi*4 + SCAN_LEFT_X]
    jmp short .check_view_clip
.copy_view_clip:
    mov edx, dword [esi*4 + VIEW_UPPER_CLIP]
    mov dword [esi*4 + CLIP_UPPER_Y], edx
    mov edx, dword [esi*4 + VIEW_LOWER_CLIP]
    mov dword [esi*4 + CLIP_LOWER_Y], edx
    inc esi
.check_view_clip:
    cmp esi, dword [edi*4 + SCAN_RIGHT_X]
    jle short .copy_view_clip
    xor ebp, ebp
    jmp near .check_saved_clips
; Intersect the opening with previously saved wall occlusion.
.saved_clip:
    mov ax, word [nosplit ebp*2 + SAVED_CLIP_SCANS]
    and ah, 0x3f
    cwde 
    mov dword [esp + 0x20], eax
    mov esi, dword [eax*4 + SCAN_LEFT_X]
    mov ebx, dword [eax*4 + SCAN_RIGHT_X]
    cmp esi, dword [ecx + SCAN_RIGHT_X]
    jg near .next_saved_clip
    cmp ebx, dword [ecx + SCAN_LEFT_X]
    jl near .next_saved_clip
    movsx edx, di
    movsx eax, word [esp + 0x20]
    call WALL_FRONT
    cmp eax, dword [esp + 0x20]
    jne near .next_saved_clip
    mov eax, dword [ecx + SCAN_LEFT_X]
    cmp esi, eax
    jge short .intersect_left
    mov esi, eax
.intersect_left:
    mov eax, edi
    shl eax, 2
    mov edx, dword [eax + SCAN_RIGHT_X]
    cmp ebx, edx
    jle short .intersect_right
    mov ebx, edx
.intersect_right:
    lea ecx, [byte ebp + ebp + 0]
    movsx eax, word [ecx + SAVED_CLIP_SCANS]
    and eax, 0xc000
    cmp eax, 0x4000
    jb short .check_clip_kind
    mov edx, dword [esp + 0x20]
    shl edx, 2
    cmp eax, 0x4000
    jbe short .restore_upper_clip
    cmp eax, 0x8000
    je short .restore_lower_clip
    jmp near .next_saved_clip
.check_clip_kind:
    test eax, eax
    jne near .next_saved_clip
    mov ecx, 1
    jmp short .check_closed_columns
.close_columns:
    mov dword [esi*4 + CLIP_UPPER_Y], ecx
    xor edx, edx
    mov dword [esi*4 + CLIP_LOWER_Y], edx
    add esi, ecx
.check_closed_columns:
    cmp esi, ebx
    jle short .close_columns
    jmp near .next_saved_clip
.restore_upper_clip:
    movsx ecx, word [ecx + SAVED_CLIP_OFFSET]
    sub ecx, dword [edx + SCAN_LEFT_X]
    jmp short .check_upper_columns
.apply_upper_clip:
    xor edx, edx
    mov dl, byte [ecx + esi + SAVED_CLIP_BYTES]
    mov eax, esi
    shl eax, 2
    cmp edx, dword [eax + CLIP_UPPER_Y]
    jle short .next_upper_column
    mov dword [eax + CLIP_UPPER_Y], edx
.next_upper_column:
    inc esi
.check_upper_columns:
    cmp esi, ebx
    jle short .apply_upper_clip
    jmp short .next_saved_clip
.restore_lower_clip:
    movsx ecx, word [ecx + SAVED_CLIP_OFFSET]
    sub ecx, dword [edx + SCAN_LEFT_X]
    jmp short .check_lower_columns
.apply_lower_clip:
    lea edx, [ecx + esi]
    mov dl, byte [edx + SAVED_CLIP_BYTES]
    and edx, 0xff
    mov eax, esi
    shl eax, 2
    cmp edx, dword [eax + CLIP_LOWER_Y]
    jge short .next_lower_column
    mov dword [eax + CLIP_LOWER_Y], edx
.next_lower_column:
    inc esi
.check_lower_columns:
    cmp esi, ebx
    jle short .apply_lower_clip
.next_saved_clip:
    inc ebp
; After clipping, resolve a pick point within the visible wall.
.check_saved_clips:
    movsx eax, word [SAVED_CLIP_COUNT]
    mov ecx, edi
    shl ecx, 2
    cmp ebp, eax
    jl near .saved_clip
    cmp word [PICK_ACTIVE], 1
    jl short .draw_surface
    mov eax, dword [PICK_X]
    cmp eax, dword [ecx + SCAN_LEFT_X]
    jl short .draw_surface
    cmp eax, dword [ecx + SCAN_RIGHT_X]
    jg short .draw_surface
    shl eax, 2
    mov edx, dword [PICK_Y]
    cmp edx, dword [eax + CLIP_UPPER_Y]
    jl short .draw_surface
    cmp edx, dword [eax + CLIP_LOWER_Y]
    jg short .draw_surface
    cmp edx, dword [eax + SCAN_CEILING_Y]
    jl short .draw_surface
    cmp edx, dword [eax + SCAN_FLOOR_Y]
    jg short .draw_surface
    mov eax, dword [esp + 4]
    mov word [PICK_SECTOR], ax
    mov eax, dword [esp + 0x10]
    mov word [PICK_WALL], ax
    mov word [PICK_TYPE], 4
    mov word [PICK_ACTIVE], 1
; Select ordinary masked drawing or the translucent path.
.draw_surface:
    mov eax, edi
    shl eax, 2
    test byte [TEXTURE_FLAGS], 0x80
    jne short .translucent_surface
    push TEXTURE_COLUMN
    push COLUMN_DEPTH
    mov edx, dword [eax + SCAN_RIGHT_X]
    mov eax, dword [eax + SCAN_LEFT_X]
    mov ebx, SCAN_CEILING_Y
    mov ecx, SCAN_FLOOR_Y
    call DRAW_MASKED_COLUMNS
    jmp short .done
.translucent_surface:
    mov edx, dword [eax + SCAN_RIGHT_X]
    mov eax, dword [eax + SCAN_LEFT_X]
    call DRAW_TRANSLUCENT_COLUMNS
.done:
    add esp, 0x24
    jmp near RESTORE_REGISTERS
