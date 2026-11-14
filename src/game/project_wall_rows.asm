bits 32

%define VIEW_HORIZON (MAP_VERSION - 0x544)
%define DEPTH_LEFT (MAP_VERSION - 0xa7bdc)
%define DEPTH_RIGHT (MAP_VERSION - 0xa3bdc)
%define COLUMN_FIRST (MAP_VERSION - 0xb3bdc)
%define COLUMN_LAST (MAP_VERSION - 0xafbdc)
%define WORLD_DEPTH_RIGHT (MAP_VERSION - 0x8d3dc)
%define WORLD_DEPTH_LEFT (MAP_VERSION - 0x913dc)
%define WORLD_X_RIGHT (MAP_VERSION - 0x973dc)
%define WORLD_X_LEFT (MAP_VERSION - 0x9b3dc)
%define VIEW_WIDTH (MAP_VERSION - 0x528)
%define WIDTH_RATIO (MAP_VERSION - 0x510)
%define VIEW_CENTER_Y (MAP_VERSION - 0x530)

; Project a wall height into a screen row for each covered column.
project_wall_rows:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c

    ; Determine which endpoint projections fall past the top or bottom.
    mov ebp, eax
    mov [esp + 0x18], edx
    mov [esp + 0x10], ebx
    mov eax, edx
    mov edx, [VIEW_HORIZON]
    neg edx
    imul edx, [eax*4 + DEPTH_LEFT]
    mov eax, [esp + 0x10]
    shl eax, 0x3
    cmp eax, edx
    setl al
    and eax, 0xff
    mov [esp + 0xc], eax
    mov eax, [esp + 0x18]
    mov edx, [VIEW_HORIZON]
    neg edx
    imul edx, [eax*4 + DEPTH_RIGHT]
    mov eax, [esp + 0x10]
    shl eax, 0x3
    cmp eax, edx
    setl al
    and eax, 0xff
    add eax, eax
    mov esi, [esp + 0xc]
    add esi, eax
    mov [esp + 0xc], esi
    mov eax, [esp + 0x18]
    mov edx, 0xc8
    mov edi, [VIEW_HORIZON]
    sub edx, edi
    imul edx, [eax*4 + DEPTH_LEFT]
    mov eax, [esp + 0x10]
    shl eax, 0x3
    cmp eax, edx
    setg al
    and eax, 0xff
    shl eax, 0x2
    lea ecx, [esi + eax]
    mov [esp + 0xc], ecx
    mov eax, [esp + 0x18]
    mov edx, 0xc8
    sub edx, edi
    mov eax, [eax*4 + DEPTH_RIGHT]
    imul eax, edx
    mov edx, [esp + 0x10]
    shl edx, 0x3
    cmp edx, eax
    setg al
    and eax, 0xff
    shl eax, 0x3
    lea edi, [ecx + eax]
    mov [esp + 0xc], edi
    mov eax, edi
    and eax, 0x3
    mov edi, [esp + 0x18]
    shl edi, 0x2

    ; A span entirely outside the view can be filled with the screen edge.
    cmp eax, 0x3
    jnz short .check_bottom_mask
    mov eax, [edi + COLUMN_FIRST]
    jmp short .check_top_fill
.fill_top:
    mov esi, eax
    mov dword [ebp + esi*4 + 0x0], 0x0
    inc eax
.check_top_fill:
    mov esi, [esp + 0x18]
    cmp eax, [esi*4 + COLUMN_LAST]
    jng short .fill_top
    jmp near .return
.check_bottom_mask:
    mov ebx, [esp + 0xc]
    and ebx, 0xc
    cmp ebx, 0xc
    jnz short .begin_projection
    mov eax, [edi + COLUMN_FIRST]
    jmp short .check_bottom_fill
.fill_bottom:
    mov esi, eax
    mov dword [ebp + esi*4 + 0x0], 0xc8
    inc eax
.check_bottom_fill:
    mov esi, [esp + 0x18]
    cmp eax, [esi*4 + COLUMN_LAST]
    jng short .fill_bottom
    jmp near .return

    ; Find where a clipped top edge intersects the projected span.
.begin_projection:
    mov edx, [esp + 0x10]
    shl edx, 0x3
    test eax, eax
    jng near .check_bottom_clip
    mov ebx, [VIEW_HORIZON]
    neg ebx
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov [esp + 0x8], eax
    mov ecx, [edi + WORLD_DEPTH_RIGHT]
    sub ecx, [edi + WORLD_DEPTH_LEFT]
    mov ebx, [edi + WORLD_X_RIGHT]
    sub ebx, [edi + WORLD_X_LEFT]
    sub eax, [edi + WORLD_DEPTH_LEFT]
    imul ebx
    idiv ecx
    mov ecx, [edi + WORLD_X_LEFT]
    add ecx, eax
    mov ebx, [VIEW_WIDTH]
    sar ebx, 1
    mov edx, ecx
    imul edx, ebx
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x8]
    add eax, ebx
    mov [esp + 0x14], eax
    test ecx, ecx
    jng short .top_crossing_ready
    lea edi, [eax - 0x1]
    mov [esp + 0x14], edi
.top_crossing_ready:
    mov eax, [esp + 0xc]
    and eax, 0x3
    mov edi, [esp + 0x18]
    shl edi, 0x2
    cmp eax, 0x2
    jnz near .top_left_clip
    mov eax, [edi + COLUMN_FIRST]
    cmp eax, [esp + 0x14]
    jg near .top_right_tail
    mov ebx, [edi + DEPTH_LEFT]
    mov eax, [esp + 0x10]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edi, eax
    mov esi, eax
    mov eax, [esp + 0x10]
    mov ebx, [esp + 0x8]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [esp + 0x4], eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .top_right_step_ready
    mov ebx, [WIDTH_RATIO]
    mov eax, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, [WIDTH_RATIO]
    mov eax, [esp + 0x4]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.top_right_step_ready:
    mov edi, [esp + 0x18]
    mov ecx, [esp + 0x14]
    sub ecx, [edi*4 + COLUMN_FIRST]
    mov edx, eax
    sub edx, esi
    lea ebx, [ecx + 0x1]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov ebx, eax
    mov eax, [VIEW_CENTER_Y]
    shl eax, 0x10
    lea edx, [esi + eax]
    mov eax, [edi*4 + COLUMN_FIRST]
    shl eax, 0x2
    add eax, ebp
    mov esi, ebx
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .top_right_odd
.top_right_pair:
    mov edi, edx
    sar edi, 0x10
    mov [eax], edi
    add edx, esi
    mov edi, edx
    sar edi, 0x10
    mov [eax + 0x4], edi
    add edx, esi
    add eax, 0x8
    loop .top_right_pair
    test ebx, 0x1
    jz short .top_right_tail
.top_right_odd:
    sar edx, 0x10
    mov [eax], edx
.top_right_tail:
    mov eax, [esp + 0x14]
    jmp short .check_top_right_tail
.fill_top_right_tail:
    mov esi, eax
    mov dword [ebp + esi*4 + 0x0], 0x0
.check_top_right_tail:
    inc eax
    mov esi, [esp + 0x18]
    cmp eax, [esi*4 + COLUMN_LAST]
    jng short .fill_top_right_tail
    jmp near .top_clip_done
.top_left_clip:
    mov eax, [esp + 0x14]
    cmp eax, [edi + COLUMN_LAST]
    jg near .top_left_tail
    mov eax, [esp + 0x10]
    mov ebx, [esp + 0x8]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov esi, eax
    mov ebx, [edi + DEPTH_RIGHT]
    mov eax, [esp + 0x10]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edi, eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .top_left_step_ready
    mov ebx, [WIDTH_RATIO]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, [WIDTH_RATIO]
    mov eax, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.top_left_step_ready:
    mov ecx, [esp + 0x18]
    mov ecx, [ecx*4 + COLUMN_LAST]
    sub ecx, [esp + 0x14]
    mov edx, eax
    sub edx, esi
    lea ebx, [ecx + 0x1]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edi, eax
    mov eax, [VIEW_CENTER_Y]
    shl eax, 0x10
    lea edx, [esi + eax]
    mov eax, [esp + 0x14]
    shl eax, 0x2
    add eax, ebp
    mov esi, edi
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .top_left_odd
.top_left_pair:
    mov edi, edx
    sar edi, 0x10
    mov [eax], edi
    add edx, esi
    mov edi, edx
    sar edi, 0x10
    mov [eax + 0x4], edi
    add edx, esi
    add eax, 0x8
    loop .top_left_pair
    test ebx, 0x1
    jz short .top_left_tail
.top_left_odd:
    sar edx, 0x10
    mov [eax], edx
.top_left_tail:
    mov eax, [esp + 0x18]
    mov eax, [eax*4 + COLUMN_FIRST]
    mov edi, [esp + 0x14]
    jmp short .check_top_left_tail
.fill_top_left_tail:
    mov esi, eax
    mov dword [ebp + esi*4 + 0x0], 0x0
    inc eax
.check_top_left_tail:
    cmp eax, edi
    jl short .fill_top_left_tail
.top_clip_done:
    mov eax, [esp + 0x14]
    shl eax, 0x2
    add ebp, eax
    cmp dword [ebp + 0x0], 0x0
    jnl near .return
    mov dword [ebp + 0x0], 0x0
    jmp near .return

    ; Check for a bottom edge crossing.
.check_bottom_clip:
    test ebx, ebx
    jng near .interpolate_unclipped
    mov ebx, 0xc8
    sub ebx, [VIEW_HORIZON]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov [esp + 0x8], eax
    mov ecx, [edi + WORLD_DEPTH_RIGHT]
    mov esi, [edi + WORLD_DEPTH_LEFT]
    sub ecx, esi
    mov ebx, [edi + WORLD_X_RIGHT]
    sub ebx, [edi + WORLD_X_LEFT]
    sub eax, esi
    imul ebx
    idiv ecx
    mov ebx, [edi + WORLD_X_LEFT]
    add ebx, eax
    mov ecx, [VIEW_WIDTH]
    sar ecx, 1
    mov edx, ebx
    imul edx, ecx
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x8]
    add eax, ecx
    mov [esp + 0x14], eax
    test ebx, ebx
    jng short .bottom_crossing_ready
    dec eax
    mov [esp + 0x14], eax
.bottom_crossing_ready:
    mov eax, [esp + 0xc]
    and eax, 0xc
    mov edi, [esp + 0x18]
    shl edi, 0x2
    cmp eax, 0x8
    jnz near .bottom_left_clip
    mov eax, [edi + COLUMN_FIRST]
    cmp eax, [esp + 0x14]
    jg near .bottom_right_tail
    mov ebx, [edi + DEPTH_LEFT]
    mov eax, [esp + 0x10]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edi, eax
    mov esi, eax
    mov eax, [esp + 0x10]
    mov ebx, [esp + 0x8]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [esp], eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .bottom_right_step_ready
    mov ebx, [WIDTH_RATIO]
    mov eax, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, [WIDTH_RATIO]
    mov eax, [esp]
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.bottom_right_step_ready:
    mov edi, [esp + 0x18]
    mov ecx, [esp + 0x14]
    sub ecx, [edi*4 + COLUMN_FIRST]
    mov edx, eax
    sub edx, esi
    lea ebx, [ecx + 0x1]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov ebx, eax
    mov eax, [VIEW_CENTER_Y]
    shl eax, 0x10
    lea edx, [esi + eax]
    mov eax, [edi*4 + COLUMN_FIRST]
    shl eax, 0x2
    add eax, ebp
    mov esi, ebx
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .bottom_right_odd
.bottom_right_pair:
    mov edi, edx
    sar edi, 0x10
    mov [eax], edi
    add edx, esi
    mov edi, edx
    sar edi, 0x10
    mov [eax + 0x4], edi
    add edx, esi
    add eax, 0x8
    loop .bottom_right_pair
    test ebx, 0x1
    jz short .bottom_right_tail
.bottom_right_odd:
    sar edx, 0x10
    mov [eax], edx
.bottom_right_tail:
    mov eax, [esp + 0x14]
    jmp short .check_bottom_right_tail
.fill_bottom_right_tail:
    mov esi, eax
    mov dword [ebp + esi*4 + 0x0], 0xc8
.check_bottom_right_tail:
    inc eax
    mov esi, [esp + 0x18]
    cmp eax, [esi*4 + COLUMN_LAST]
    jng short .fill_bottom_right_tail
    jmp near .bottom_clip_done
.bottom_left_clip:
    mov eax, [esp + 0x14]
    cmp eax, [edi + COLUMN_LAST]
    jg near .bottom_left_tail
    mov eax, [esp + 0x10]
    mov ebx, [esp + 0x8]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov esi, eax
    mov ebx, [edi + DEPTH_RIGHT]
    mov eax, [esp + 0x10]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edi, eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .bottom_left_step_ready
    mov ebx, [WIDTH_RATIO]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, [WIDTH_RATIO]
    mov eax, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.bottom_left_step_ready:
    mov ecx, [esp + 0x18]
    mov ecx, [ecx*4 + COLUMN_LAST]
    mov edi, [esp + 0x14]
    sub ecx, edi
    mov edx, eax
    sub edx, esi
    lea ebx, [ecx + 0x1]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov ebx, eax
    mov eax, [VIEW_CENTER_Y]
    shl eax, 0x10
    lea edx, [esi + eax]
    mov eax, edi
    shl eax, 0x2
    add eax, ebp
    mov esi, ebx
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .bottom_left_odd
.bottom_left_pair:
    mov edi, edx
    sar edi, 0x10
    mov [eax], edi
    add edx, esi
    mov edi, edx
    sar edi, 0x10
    mov [eax + 0x4], edi
    add edx, esi
    add eax, 0x8
    loop .bottom_left_pair
    test ebx, 0x1
    jz short .bottom_left_tail
.bottom_left_odd:
    sar edx, 0x10
    mov [eax], edx
.bottom_left_tail:
    mov eax, [esp + 0x18]
    mov eax, [eax*4 + COLUMN_FIRST]
    mov ebx, [esp + 0x14]
    jmp short .check_bottom_left_tail
.fill_bottom_left_tail:
    mov esi, eax
    mov dword [ebp + esi*4 + 0x0], 0xc8
    inc eax
.check_bottom_left_tail:
    cmp eax, ebx
    jl short .fill_bottom_left_tail
.bottom_clip_done:
    mov eax, [esp + 0x14]
    shl eax, 0x2
    add ebp, eax
    cmp dword [ebp + 0x0], 0xc8
    jng near .return
    mov dword [ebp + 0x0], 0xc8
    jmp near .return

    ; Interpolate the full visible span.
.interpolate_unclipped:
    mov ebx, [edi + DEPTH_LEFT]
    mov eax, [esp + 0x10]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov esi, eax
    mov ebx, [edi + DEPTH_RIGHT]
    mov eax, [esp + 0x10]
    mov ecx, 0x13
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov edi, eax
    cmp dword [VIEW_WIDTH], 0x140
    jz short .unclipped_step_ready
    mov ebx, [WIDTH_RATIO]
    mov eax, esi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov esi, eax
    mov ebx, [WIDTH_RATIO]
    mov eax, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
.unclipped_step_ready:
    mov edi, [esp + 0x18]
    mov ecx, [edi*4 + COLUMN_LAST]
    sub ecx, [edi*4 + COLUMN_FIRST]
    mov edx, eax
    sub edx, esi
    lea ebx, [ecx + 0x1]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov ebx, eax
    mov eax, [VIEW_CENTER_Y]
    shl eax, 0x10
    lea edx, [esi + eax]
    mov eax, [edi*4 + COLUMN_FIRST]
    shl eax, 0x2
    add eax, ebp
    mov esi, ebx
    inc ecx
    mov ebx, ecx
    shr ecx, 1
    jecxz .unclipped_odd
.unclipped_pair:
    mov edi, edx
    sar edi, 0x10
    mov [eax], edi
    add edx, esi
    mov edi, edx
    sar edi, 0x10
    mov [eax + 0x4], edi
    add edx, esi
    add eax, 0x8
    loop .unclipped_pair
    test ebx, 0x1
    jz short .return
.unclipped_odd:
    sar edx, 0x10
    mov [eax], edx
.return:
    mov eax, [esp + 0xc]
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
