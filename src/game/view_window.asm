bits 32

%define VIEW_ANGLES (MAP_VERSION - 0x7315c)
%define VIEW_LEFT (MAP_VERSION - 0x520)
%define VIEW_TOP (MAP_VERSION - 0x50c)
%define VIEW_RIGHT (MAP_VERSION - 0x51c)
%define VIEW_BOTTOM (MAP_VERSION - 0x508)
%define VIEW_WIDTH (MAP_VERSION - 0x528)
%define WIDTH_RATIO (MAP_VERSION - 0x510)
%define INVERSE_WIDTH_RATIO (MAP_VERSION - 0x514)
%define VIEW_LEFT_COPY (MAP_VERSION - 0x524)
%define UPPER_CLIP (MAP_VERSION - 0x51cd4)
%define LOWER_CLIP (MAP_VERSION - 0x521d4)
%define VIEW_FRAME_OFFSET (MAP_VERSION - 0x518)
%define TILE_CACHE (MAP_VERSION - 0x6cedc)
%define WALLS (SECTORS + 0x8000)
%define WALL_COUNT (SECTOR_COUNT - 2)
%define RETURN_SAVED (-0xa1ab)
%define LOAD_TILE (-0xa5a4)

; Build a symmetric table of viewing angles using the fixed-point series.
build_view_angles:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x4
    push eax
    xor ebp, ebp
    jmp near .check_column
.column_angle:
    mov edx, ebp
    shl edx, 0xf
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    lea esi, [eax - 0x8000]
    mov ebx, esi
    mov eax, esi
    imul eax, esi
    sar eax, 0xf
    mov [esp + 0x4], eax
    mov edx, eax
    neg edx
    mov [esp + 0x4], edx
    mov ecx, 0x3
    jmp short .check_series
.series_term:
    imul ebx, [esp + 0x4]
    mov edi, ecx
    shl edi, 0xf
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv edi
    add esi, eax
    sar ebx, 0xf
    add ecx, 0x2
.check_series:
    mov eax, ebp
    sar eax, 1
    shl eax, 0x2
    mov edx, 0x100
    sub edx, eax
    cmp ecx, edx
    jl short .series_term
    mov edx, esi
    shl edx, 0x10
    mov ebx, 0x6487ed
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    lea eax, [ebp + ebp + 0x0]
    mov [eax + VIEW_ANGLES], dx
    mov edx, [esp]
    sub edx, ebp
    cmp edx, 0x140
    jnl short .next_column
    mov ax, [eax + VIEW_ANGLES]
    neg eax
    db 0x66, 0x89, 0x04, 0x55  ; mov [edx*2 + VIEW_ANGLES], ax
    dd VIEW_ANGLES
.next_column:
    inc ebp
.check_column:
    mov ebx, [esp]
    sar ebx, 1
    cmp ebp, ebx
    jng near .column_angle
    add esp, 0x8
    jmp near RETURN_SAVED

; Set viewport bounds, projection scale, and per-column clip limits.
set_view_window:
    push esi
    push edi
    push ebp
    mov ebp, eax
    mov esi, edx
    mov edi, ecx
    mov [VIEW_LEFT], eax
    mov [VIEW_TOP], edx
    mov [VIEW_RIGHT], ebx
    mov [VIEW_BOTTOM], ecx
    sub ebx, eax
    inc ebx
    mov [VIEW_WIDTH], ebx
    mov eax, ebx
    mov ebx, 0x140
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [WIDTH_RATIO], eax
    mov ebx, [VIEW_WIDTH]
    mov eax, 0x140
    mov ecx, 0x10
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov [INVERSE_WIDTH_RATIO], eax
    mov [VIEW_LEFT_COPY], ebp
    mov eax, [VIEW_WIDTH]
    call build_view_angles
    xor eax, eax
    jmp short .check_view_column
.set_view_column:
    mov ebx, edi
    sub ebx, esi
    inc ebx
    mov edx, ebx
    sar edx, 1
    mov ecx, 0x64
    sub ecx, edx
    mov [eax*4 + UPPER_CLIP], ecx
    add ebx, ecx
    mov [eax*4 + LOWER_CLIP], ebx
    inc eax
.check_view_column:
    cmp eax, [VIEW_WIDTH]
    jl short .set_view_column
    mov ebx, [UPPER_CLIP]
    mov edx, esi
    sub edx, ebx
    mov eax, edx
    shl eax, 0x2
    add eax, edx
    shl eax, 0x6
    add eax, ebp
    mov [VIEW_FRAME_OFFSET], eax
    mov ecx, [VIEW_WIDTH]
    cmp ecx, 0x140
    jnl short .done
    mov eax, ecx
    mov esi, 0x1
    jmp short .check_remaining
.clear_remaining:
    mov [eax*4 + UPPER_CLIP], esi
    xor edi, edi
    mov [eax*4 + LOWER_CLIP], edi
    add eax, esi
.check_remaining:
    cmp eax, 0x140
    jl short .clear_remaining
.done:
    pop ebp
    pop edi
    pop esi
    ret

; Load uncached tiles referenced by the map geometry and active sprites.
cache_map_tiles:
    push edx
    xor edx, edx
    jmp short .check_sector
.cache_sector:
    mov eax, edx
    shl eax, 0x5
    mov ax, [eax + SECTORS + 12]
    cwde
    cmp dword [eax*4 + TILE_CACHE], -1
    jnz short .check_floor
    call LOAD_TILE
.check_floor:
    mov eax, edx
    shl eax, 0x5
    mov ax, [eax + SECTORS + 24]
    cwde
    cmp dword [eax*4 + TILE_CACHE], -1
    jnz short .next_sector
    call LOAD_TILE
.next_sector:
    inc edx
.check_sector:
    movsx eax, word [SECTOR_COUNT]
    cmp edx, eax
    jl short .cache_sector
    xor edx, edx
    jmp short .check_wall
.cache_wall:
    mov eax, edx
    shl eax, 0x5
    mov ax, [eax + WALLS + 16]
    cwde
    cmp dword [eax*4 + TILE_CACHE], -1
    jnz short .next_wall
    call LOAD_TILE
.next_wall:
    inc edx
.check_wall:
    movsx eax, word [WALL_COUNT]
    cmp edx, eax
    jl short .cache_wall
    xor edx, edx
.cache_sprite:
    mov eax, edx
    shl eax, 0x2
    add eax, edx
    shl eax, 0x3
    cmp word [eax + SPRITES + 30], 0x400
    jnl short .next_sprite
    mov ax, [eax + SPRITES + 16]
    cwde
    cmp dword [eax*4 + TILE_CACHE], -1
    jnz short .next_sprite
    call LOAD_TILE
.next_sprite:
    inc edx
    cmp edx, 0x1000
    jl short .cache_sprite
    pop edx
    ret
