bits 32

%define TILE_LENGTH (MAP_VERSION - 0x8015c)
%define TILE_LOG_SIZE (MAP_VERSION - 0x7c15c)
%define FIFO_OFFSET (MAP_VERSION - 0x7b15c)
%define FIFO_TILE (MAP_VERSION - 0x72edc)
%define TILE_CACHE (MAP_VERSION - 0x6cedc)
%define TILE_FLAGS (MAP_VERSION - 0x689d4)
%define TILE_WIDTH (MAP_VERSION - 0x609d4)
%define TILE_HEIGHT (MAP_VERSION - 0x5e9d4)
%define CACHE_CURSOR (MAP_VERSION + 0x8)
%define FIFO_HEAD (MAP_VERSION + 0xc)
%define FIFO_TAIL (MAP_VERSION + 0x10)
%define CACHE_SIZE (CACHE_BASE + 4)
%define RETURN_SAVED 0x6a6

; Invalidate cache entries inside the buffer and reset its FIFO.
reset_tile_cache:
    push ebx
    push ecx
    push edx
    push edi
    push ebp
    xor edx, edx
    mov edi, 0xffffffff
    mov ecx, [CACHE_SIZE]
.visit_tile:
    mov eax, edx
    shl eax, 0x2
    mov ebx, [CACHE_BASE]
    add ebx, ecx
    cmp ebx, [eax + TILE_CACHE]
    jna short .next_tile
    mov [eax + TILE_CACHE], edi
.next_tile:
    inc edx
    cmp edx, 0x1000
    jl short .visit_tile
    xor ebp, ebp
    mov [FIFO_HEAD], ebp
    mov [FIFO_TAIL], ebp
    mov [CACHE_CURSOR], ebp
    pop ebp
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret

; Reserve tile space, evicting FIFO entries that overlap the new span.
allocate_cached_tile:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ecx, eax
    movsx edx, ax
    mov eax, [CACHE_CURSOR]
    add eax, [edx*4 + TILE_LENGTH]
    cmp eax, [CACHE_SIZE]
    jng near .check_overlap
    mov edi, 0xffffffff
    mov esi, [FIFO_TAIL]
    mov ebx, [CACHE_CURSOR]
.evict_high:
    mov eax, [FIFO_HEAD]
    shl eax, 0x2
    cmp ebx, [eax + FIFO_OFFSET]
    jg short .evict_low
    mov edx, [FIFO_HEAD]
    cmp edx, esi
    jz short .evict_low
    mov eax, [eax + FIFO_TILE]
    mov [eax*4 + TILE_CACHE], edi
    lea eax, [edx + 0x1]
    and eax, 0xfff
    mov [FIFO_HEAD], eax
    jmp short .evict_high
.evict_low:
    mov edi, 0xffffffff
.check_wrap_space:
    movsx edx, cx
    mov eax, [FIFO_HEAD]
    shl eax, 0x2
    mov ebx, [eax + FIFO_OFFSET]
    cmp ebx, [edx*4 + TILE_LENGTH]
    jnl short .wrap_cache
    mov edx, [FIFO_HEAD]
    cmp edx, [FIFO_TAIL]
    jz short .wrap_cache
    mov eax, [eax + FIFO_TILE]
    mov [eax*4 + TILE_CACHE], edi
    lea eax, [edx + 0x1]
    and eax, 0xfff
    mov [FIFO_HEAD], eax
    jmp short .check_wrap_space
.wrap_cache:
    movsx eax, cx
    xor esi, esi
    mov [eax*4 + TILE_CACHE], esi
    mov eax, [eax*4 + TILE_LENGTH]
    mov [CACHE_CURSOR], eax
    jmp near .record_tile
.check_overlap:
    mov esi, [FIFO_TAIL]
    mov ebx, [CACHE_CURSOR]
.check_span:
    movsx edx, cx
    mov eax, [CACHE_CURSOR]
    mov edi, [edx*4 + TILE_LENGTH]
    lea edx, [eax + edi]
    mov eax, [FIFO_HEAD]
    shl eax, 0x2
    mov ebp, [eax + FIFO_OFFSET]
    cmp edx, ebp
    jng short .assign_offset
    cmp ebp, ebx
    jl short .assign_offset
    mov edx, [FIFO_HEAD]
    cmp edx, esi
    jz short .assign_offset
    mov eax, [eax + FIFO_TILE]
    mov dword [eax*4 + TILE_CACHE], 0xffffffff
    lea eax, [edx + 0x1]
    and eax, 0xfff
    mov [FIFO_HEAD], eax
    jmp short .check_span
.assign_offset:
    movsx eax, cx
    mov edx, [CACHE_CURSOR]
    mov [eax*4 + TILE_CACHE], edx
    mov eax, [eax*4 + TILE_LENGTH]
    lea edi, [edx + eax]
    mov [CACHE_CURSOR], edi
.record_tile:
    movsx eax, cx
    mov edx, [FIFO_TAIL]
    mov [edx*4 + FIFO_TILE], eax
    shl eax, 0x2
    mov ebx, [eax + TILE_CACHE]
    mov [edx*4 + FIFO_OFFSET], ebx
    inc edx
    and edx, 0xfff
    mov [FIFO_TAIL], edx
    cmp ebx, -1
    jz near RETURN_SAVED
    mov edx, [CACHE_BASE]
    add ebx, edx
    mov [eax + TILE_CACHE], ebx
    jmp near RETURN_SAVED

; Reserve a permanent tile from the end of the cache.
allocate_permanent_tile:
    push ecx
    push esi
    push edi
    push ebp
    mov edi, eax
    mov esi, edx
    test edx, edx
    jng short .fail
    test ebx, ebx
    jng short .fail
    movsx edx, ax
    test edx, 0xfffff000
    jz short .reserve
.fail:
    mov eax, 0xffffffff
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
.reserve:
    mov ecx, esi
    imul ecx, ebx
    mov eax, [CACHE_SIZE]
    sub eax, ecx
    cmp eax, 0x40000
    jl short .fail
    mov [CACHE_SIZE], eax
    mov ebp, [CACHE_BASE]
    add ebp, eax
    mov eax, edx
    mov [edx*4 + TILE_CACHE], ebp
    db 0x66, 0x89, 0x34, 0x55  ; mov [edx*2 + TILE_WIDTH], si
    dd TILE_WIDTH
    db 0x66, 0x89, 0x1c, 0x55  ; mov [edx*2 + TILE_HEIGHT], bx
    dd TILE_HEIGHT
    mov [edx*4 + TILE_LENGTH], ecx
    xor edx, edx
    mov [eax*4 + TILE_FLAGS], edx
    mov eax, 0xf
    jmp short .check_width
.shrink_width:
    dec eax
    test eax, eax
    jng short .save_width
.check_width:
    mov cl, al
    mov edx, 0x1
    shl edx, cl
    cmp edx, esi
    jg short .shrink_width
.save_width:
    movsx edx, di
    mov [edx + TILE_LOG_SIZE], al
    mov eax, 0xf
    jmp short .check_height
.shrink_height:
    dec eax
    test eax, eax
    jng short .save_height
.check_height:
    mov cl, al
    mov edx, 0x1
    shl edx, cl
    cmp edx, ebx
    jg short .shrink_height
.save_height:
    movsx edx, di
    shl al, 0x4
    add [edx + TILE_LOG_SIZE], al
    call reset_tile_cache
    mov eax, [edx*4 + TILE_CACHE]
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
