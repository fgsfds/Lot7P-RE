bits 32

%define TILE_CACHE (MAP_VERSION - 0x6cedc)
%define TILE_FLAGS (MAP_VERSION - 0x689d4)
%define TILE_WIDTH (MAP_VERSION - 0x609d4)
%define TILE_HEIGHT (MAP_VERSION - 0x5e9d4)
%define LOWER_CLIP (MAP_VERSION - 0x521d4)
%define UPPER_CLIP (MAP_VERSION - 0x51cd4)
%define SINE_TABLE (MAP_VERSION - 0x517d4)
%define LINEAR_FRAMEBUFFER (MAP_VERSION - 0x5a8)
%define VIDEO_PAGE (MAP_VERSION - 0x57c)
%define COLUMN_SOURCE_STEP (MAP_VERSION - 0x554)
%define COLUMN_SOURCE_FRACTION (MAP_VERSION - 0x550)
%define COLUMN_SCREEN_STEP (MAP_VERSION - 0x54c)
%define COLUMN_SCREEN_FRACTION (MAP_VERSION - 0x548)
%define VIEW_LEFT (MAP_VERSION - 0x520)
%define VIEW_TOP (MAP_VERSION - 0x50c)
%define VIEW_BOTTOM (MAP_VERSION - 0x508)
%define LINEAR_VIDEO (MAP_VERSION + 0x108e)

%define ANIMATE_TILE (-0x6e1a)
%define LOAD_TILE (-0xaf66)
%define RETURN_POP_4 (-0xa80c)

; Project a textured sprite and clip its columns against the view.
draw_projected_sprite:
    push esi
    push edi
    push ebp
    sub esp, 0x64
    push eax
    push edx
    mov esi, ebx
    mov edi, ecx
    cmp ebx, 0x10
    jng near .return
    movsx eax, word [esp + 0x7c]
    db 0x0f, 0xbf, 0x1c, 0x45  ; movsx ebx, word [eax*2 + TILE_WIDTH]
    dd TILE_WIDTH
    db 0x0f, 0xbf, 0x14, 0x45  ; movsx edx, word [eax*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    or edx, ebx
    jz near .return
    test byte [eax*4 + TILE_FLAGS], 0xc0
    jz short .resolve_tile
    call ANIMATE_TILE
    add [esp + 0x7c], eax
.resolve_tile:
    movsx eax, word [esp + 0x7c]
    db 0x66, 0x8b, 0x14, 0x45  ; mov dx, [eax*2 + TILE_WIDTH]
    dd TILE_WIDTH
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    mov [esp + 0x68], eax
    movsx eax, dx
    mov [esp + 0x24], eax
    movsx eax, word [esp + 0x68]
    mov [esp + 0x28], eax
    mov ebx, [esp + 0x24]
    add ebx, eax
    mov eax, esi
    mov ecx, 0x1
    imul ebx
    shrd eax, edx, cl
    mov edx, [esp + 0x4]
    add edx, eax
    test edx, edx
    jl near .return
    mov edx, [esp]
    add edx, eax
    test edx, edx
    jl near .return
    mov edx, [esp + 0x4]
    sub edx, eax
    cmp edx, 0x1400000
    jg near .return
    mov edx, [esp]
    sub edx, eax
    cmp edx, 0xc80000
    jg near .return
    movsx eax, di
    lea edx, [eax + 0xa00]
    and edx, 0x7ff
    db 0x0f, 0xbf, 0x14, 0x55  ; movsx edx, word [edx*2 + SINE_TABLE]
    dd SINE_TABLE
    mov [esp + 0x8], edx
    lea edi, [eax + 0x800]
    and edi, 0x7ff
    add edi, edi
    movsx edi, word [edi + SINE_TABLE]
    mov eax, 0x10000
    mov ebx, esi
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov ebp, eax
    mov eax, [esp + 0x8]
    mov ebx, ebp
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x60], eax
    mov eax, edi
    mov ebx, ebp
    mov ecx, 0xe
    imul ebx
    shrd eax, edx, cl
    mov ebp, eax
    mov eax, [esp + 0x8]
    mov ebx, [esp + 0x24]
    imul eax, ebx
    mov [esp + 0xc], eax
    mov eax, [esp + 0x28]
    imul eax, edi
    mov edx, [esp + 0xc]
    sub edx, eax
    mov eax, edx
    mov ebx, esi
    mov ecx, 0xf
    imul ebx
    shrd eax, edx, cl
    mov edx, [esp + 0x4]
    sub edx, eax
    mov [esp + 0x1c], edx
    mov edx, [esp + 0x24]
    imul edx, edi
    mov eax, [esp + 0x8]
    imul eax, [esp + 0x28]
    add eax, edx
    mov ebx, esi
    mov ecx, 0xf
    imul ebx
    shrd eax, edx, cl
    mov edx, [esp]
    sub edx, eax
    mov [esp + 0x14], edx
    xor eax, eax
    mov [esp + 0x50], eax
    mov [esp + 0x4c], eax
    mov eax, [esp + 0x28]
    shl eax, 0x10
    mov [esp + 0x54], eax
    mov eax, [esp + 0x24]
    shl eax, 0x10
    mov [esp + 0x48], eax
    mov eax, [esp + 0xc]
    mov ebx, esi
    mov ecx, 0x16
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0x18], eax
    mov [esp + 0x20], eax
    mov eax, edi
    neg eax
    imul eax, [esp + 0x28]
    mov ebx, esi
    mov ecx, 0x16
    imul ebx
    shrd eax, edx, cl
    xor esi, esi
    mov [esp + 0x38], esi
    mov edi, [esp + 0x18]
    test edi, edi
    jnl short .clamp_left
    lea esi, [edi - 0x1]
.clamp_left:
    mov edx, [esp + 0x20]
    cmp edx, [esp + 0x38]
    jng short .clamp_right
    inc edx
    mov [esp + 0x38], edx
.clamp_right:
    cmp eax, esi
    jnl short .clamp_top
    lea esi, [eax - 0x1]
.clamp_top:
    cmp eax, [esp + 0x38]
    jng short .clamp_bottom
    lea edx, [eax + 0x1]
    mov [esp + 0x38], edx
.clamp_bottom:
    add eax, [esp + 0x20]
    cmp eax, esi
    jnl short .clip_first_column
    lea esi, [eax - 0x1]
.clip_first_column:
    cmp eax, [esp + 0x38]
    jng short .clip_last_column
    inc eax
    mov [esp + 0x38], eax
.clip_last_column:
    mov eax, [esp + 0x1c]
    sar eax, 0x10
    add esi, eax
    add [esp + 0x38], eax
    test esi, esi
    jnl short .check_clip_range
    xor esi, esi
.check_clip_range:
    cmp dword [esp + 0x38], 0x140
    jl short .clip_range_ready
    mov dword [esp + 0x38], 0x13f
.clip_range_ready:
    cmp esi, [esp + 0x38]
    jg near .return
    movsx eax, word [esp + 0x7c]
    cmp dword [eax*4 + TILE_CACHE], -1
    jnz short .tile_ready
    call LOAD_TILE
.tile_ready:
    movsx eax, word [esp + 0x7c]
    mov eax, [eax*4 + TILE_CACHE]
    mov [esp + 0x2c], eax
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .center_in_view
    mov edx, 0x3c4
    mov eax, 0x2
    out dx, al
.center_in_view:
    mov eax, [VIEW_TOP]
    add eax, [VIEW_BOTTOM]
    inc eax
    sar eax, 1
    mov edx, 0x64
    sub edx, eax
    mov [esp + 0x34], edx
    mov eax, [esp + 0x14]
    mov [esp + 0x10], eax
    mov edi, eax
    neg edi
    mov [esp + 0x10], edi
    mov eax, [esp + 0x60]
    mov ebx, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov [esp + 0xc], eax
    mov edi, esi
    shl edi, 0x10
    mov eax, [esp + 0x1c]
    sub edi, eax
    mov eax, edi
    mov ebx, ebp
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov edx, [esp + 0xc]
    sub edx, eax
    mov [esp + 0x5c], edx
    mov eax, [esp + 0x60]
    mov ebx, edi
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    mov edi, eax
    mov eax, [esp + 0x10]
    mov ebx, ebp
    mov ecx, 0x10
    imul ebx
    shrd eax, edx, cl
    add edi, eax
    mov [esp + 0x44], edi
    mov [esp + 0x58], esi
    jmp near .check_column
.project_column:
    mov edi, [esp + 0x5c]
    mov ebx, [esp + 0x44]
    sub eax, [VIEW_LEFT]
    mov esi, [eax*4 + UPPER_CLIP]
    mov edx, [esp + 0x34]
    sub esi, edx
    mov ecx, [eax*4 + LOWER_CLIP]
    sub ecx, edx
    dec ecx
    mov edx, [esp + 0x60]
    test edx, edx
    jng short .clip_top_reverse
    mov edx, [esp + 0x54]
    cmp edi, edx
    jnl near .clip_top_outside
    sub edx, edi
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x60]
    dec eax
    cmp eax, ecx
    jnl short .clip_top_start
    mov ecx, eax
.clip_top_start:
    mov edx, [esp + 0x50]
    cmp edi, edx
    jnl short .clip_bottom
.clip_top_interpolate:
    sub edx, edi
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x60]
    inc eax
    cmp eax, esi
    jng short .clip_bottom
    mov esi, eax
    jmp short .clip_bottom
.clip_top_reverse:
    jnl short .clip_top_constant
    mov edx, [esp + 0x50]
    cmp edi, edx
    jl short .clip_top_outside
    sub edx, edi
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp + 0x60]
    dec eax
    cmp eax, ecx
    jnl short .clip_top_end
    mov ecx, eax
.clip_top_end:
    mov edx, [esp + 0x54]
    cmp edi, edx
    jl short .clip_bottom
    jmp short .clip_top_interpolate
.clip_top_constant:
    cmp edi, [esp + 0x50]
    jl short .clip_top_outside
    cmp edi, [esp + 0x54]
    jl short .clip_bottom
.clip_top_outside:
    mov ecx, 0xffffffff
.clip_bottom:
    test ebp, ebp
    jng short .clip_bottom_reverse
    mov eax, [esp + 0x48]
    cmp ebx, eax
    jnl near .clip_bottom_outside
    sub eax, ebx
    mov edx, eax
    sar edx, 0x1f
    idiv ebp
    dec eax
    cmp eax, ecx
    jnl short .clip_bottom_start
    mov ecx, eax
.clip_bottom_start:
    mov edx, [esp + 0x4c]
    cmp ebx, edx
    jnl short .check_column_span
.clip_bottom_interpolate:
    sub edx, ebx
    mov eax, edx
    sar edx, 0x1f
    idiv ebp
    inc eax
    cmp eax, esi
    jng short .check_column_span
    mov esi, eax
    jmp short .check_column_span
.clip_bottom_reverse:
    jnl short .clip_bottom_constant
    mov eax, [esp + 0x4c]
    cmp ebx, eax
    jl short .clip_bottom_outside
    sub eax, ebx
    mov edx, eax
    sar edx, 0x1f
    idiv ebp
    dec eax
    cmp eax, ecx
    jnl short .clip_bottom_end
    mov ecx, eax
.clip_bottom_end:
    mov edx, [esp + 0x48]
    cmp ebx, edx
    jl short .check_column_span
    jmp short .clip_bottom_interpolate
.clip_bottom_constant:
    cmp ebx, [esp + 0x4c]
    jl short .clip_bottom_outside
    cmp ebx, [esp + 0x48]
    jl short .check_column_span
.clip_bottom_outside:
    mov ecx, 0xffffffff
.check_column_span:
    cmp esi, ecx
    jg near .next_column
    test ecx, ecx
    jl near .next_column
    cmp esi, 0xc8
    jnl near .next_column
    mov eax, [esp + 0x60]
    imul eax, esi
    add edi, eax
    mov eax, ebp
    imul eax, esi
    add ebx, eax
    sub ecx, esi
    mov [esp + 0x64], ecx
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .linear_destination
    mov ecx, [esp + 0x58]
    and ecx, 0x3
    mov eax, 0x1
    shl eax, cl
    mov edx, 0x3c5
    out dx, al
    mov edx, esi
    shl edx, 0x2
    add edx, esi
    shl edx, 0x4
    mov eax, [esp + 0x58]
    sar eax, 0x2
    add eax, edx
    mov edx, [VIDEO_PAGE]
    shl edx, 0xe
    add eax, edx
    add eax, 0xa0000
    mov [esp + 0x3c], eax
    mov ecx, 0x50
    jmp short .destination_ready
.linear_destination:
    mov eax, esi
    shl eax, 0x2
    add eax, esi
    shl eax, 0x6
    add eax, [esp + 0x58]
    mov edx, [LINEAR_FRAMEBUFFER]
    add edx, eax
    mov [esp + 0x3c], edx
    mov ecx, 0x140
.destination_ready:
    mov edx, ebx
    sar edx, 0x10
    movsx eax, word [esp + 0x68]
    imul edx, eax
    mov esi, [esp + 0x2c]
    add esi, edx
    mov [esp + 0x30], esi
    test ebp, ebp
    jng short .reverse_column
    mov edx, ebp
    sar edx, 0x10
    imul edx, eax
    mov [esp + 0x40], edx
    mov edx, ebp
    and edx, 0xffff
    and ebx, 0xffff
    jmp short .column_parameters
.reverse_column:
    mov edx, ebp
    neg edx
    mov esi, edx
    sar esi, 0x10
    neg esi
    imul esi, eax
    mov [esp + 0x40], esi
    and edx, 0xffff
    neg ebx
    and ebx, 0xffff
    neg eax
.column_parameters:
    mov [COLUMN_SOURCE_STEP], ecx
    mov ecx, [esp + 0x40]
    mov [COLUMN_SOURCE_FRACTION], ecx
    shl edx, 0x10
    mov [COLUMN_SCREEN_STEP], edx
    mov [COLUMN_SCREEN_FRACTION], eax
    mov edx, ebx
    shl edx, 0x10
    movsx ecx, word [esp + 0x64]
    mov eax, [esp + 0x60]
    mov ebx, edi
    mov esi, [esp + 0x30]
    mov edi, [esp + 0x3c]
    call DRAW_COLUMN
.next_column:
    sub [esp + 0x5c], ebp
    mov eax, [esp + 0x60]
    add [esp + 0x44], eax
    inc dword [esp + 0x58]
.check_column:
    mov eax, [esp + 0x58]
    cmp eax, [esp + 0x38]
    jng near .project_column
.return:
    xor eax, eax
    add esp, 0x6c
    jmp near RETURN_POP_4
