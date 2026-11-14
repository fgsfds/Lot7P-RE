bits 32

%define TILE_LENGTH (MAP_VERSION - 0x8015c)
%define ARCHIVE_NAME (MAP_VERSION - 0x5d8)
%define TILE_WIDTH (MAP_VERSION - 0x609d4)
%define TILE_HEIGHT (MAP_VERSION - 0x5e9d4)
%define TILE_FLAGS (MAP_VERSION - 0x689d4)
%define ARCHIVE_NUMBER (MAP_VERSION - 0x61c)
%define ART_VERSION (MAP_VERSION + 0x4)
%define REPORTED_TILE_COUNT (MAP_VERSION + 0x1c)
%define ARCHIVE_FIRST_TILE (MAP_VERSION - 0xd7994)
%define ARCHIVE_LAST_TILE (MAP_VERSION - 0xd7584)
%define TILE_ARCHIVE_NUMBER (MAP_VERSION - 0x6dedc)
%define TILE_FILE_OFFSET (MAP_VERSION - 0x7715c)
%define TILE_LOG_SIZE (MAP_VERSION - 0x7c15c)
%define ARCHIVE_HANDLE (MAP_VERSION - 0x614)
%define OPEN_ARCHIVE_NUMBER (MAP_VERSION - 0x5c0)
%define CACHE_SIZE (CACHE_BASE + 4)
%define TOTAL_TILE_BYTES (CACHE_BASE + 8)
%define RESET_TILE_CACHE (-0x3c5)
%define READ_FILE (OPEN_FILE + 0x269)
%define CLOSE_FILE (OPEN_FILE + 0x339)
%define RETURN_SAVED 0x9d1d

; Read numbered ART headers and build the tile-to-file index.
initialize_art:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x4
    mov edx, eax
    xor ebx, ebx
.clear_lengths:
    movsx eax, bx
    xor ecx, ecx
    mov [eax*4 + TILE_LENGTH], ecx
    inc ebx
    cmp bx, 0x1000
    jl short .clear_lengths
    call RESET_TILE_CACHE
    mov eax, ARCHIVE_NAME
    call NORMALIZE_PATH
    xor ebx, ebx
.clear_dimensions:
    movsx edx, bx
    xor ecx, ecx
    db 0x66, 0x89, 0x0c, 0x55  ; mov [edx*2 + TILE_WIDTH], cx
    dd TILE_WIDTH
    db 0x66, 0x89, 0x0c, 0x55  ; mov [edx*2 + TILE_HEIGHT], cx
    dd TILE_HEIGHT
    xor esi, esi
    mov [edx*4 + TILE_FLAGS], esi
    inc ebx
    cmp bx, 0x1000
    jl short .clear_dimensions
    mov [TOTAL_TILE_BYTES], esi
    mov [ARCHIVE_NUMBER], esi

    ; Write the archive number into the filename.
.next_archive:
    mov ax, [ARCHIVE_NUMBER]
    mov [esp], ax
    movsx esi, ax
    mov ebx, 0xa
    mov eax, esi
    mov edx, esi
    sar edx, 0x1f
    idiv ebx
    add edx, 0x30
    mov [ARCHIVE_NAME + 7], dl
    mov eax, esi
    mov edx, esi
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    add edx, 0x30
    mov [ARCHIVE_NAME + 6], dl
    mov ebx, 0x64
    mov eax, esi
    mov edx, esi
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    mov ebx, 0xa
    sar edx, 0x1f
    idiv ebx
    add edx, 0x30
    mov [ARCHIVE_NAME + 5], dl
    push dword 0x100
    push dword 0x200
    push dword ARCHIVE_NAME
    call OPEN_FILE
    add esp, 0xc
    mov edi, eax
    movsx ecx, ax
    cmp ecx, -1
    jz near .check_open_result

    ; Read version, tile range, dimensions, and animation flags.
    mov eax, ecx
    mov edx, ART_VERSION
    mov ebx, 0x4
    call READ_FILE
    cmp dword [ART_VERSION], 0x1
    jz short .read_tile_count
    mov edx, 0xffffffff
    jmp near .finish
.read_tile_count:
    mov eax, ecx
    mov edx, REPORTED_TILE_COUNT
    mov ebx, 0x4
    call READ_FILE
    shl esi, 0x2
    mov edx, ARCHIVE_FIRST_TILE
    add edx, esi
    mov eax, ecx
    mov ebx, 0x4
    call READ_FILE
    mov edx, ARCHIVE_LAST_TILE
    add edx, esi
    mov eax, ecx
    mov ebx, 0x4
    call READ_FILE
    mov ebx, [esi + ARCHIVE_LAST_TILE]
    mov edx, [esi + ARCHIVE_FIRST_TILE]
    sub ebx, edx
    add ebx, ebx
    add ebx, 0x2
    add edx, edx
    add edx, TILE_WIDTH
    mov eax, ecx
    call READ_FILE
    mov eax, [esi + ARCHIVE_LAST_TILE]
    sub eax, [esi + ARCHIVE_FIRST_TILE]
    add eax, eax
    lea ebx, [eax + 0x2]
    mov edx, [esi + ARCHIVE_FIRST_TILE]
    add edx, edx
    add edx, TILE_HEIGHT
    mov eax, ecx
    call READ_FILE
    mov ebx, [esi + ARCHIVE_LAST_TILE]
    mov ebp, [esi + ARCHIVE_FIRST_TILE]
    sub ebx, ebp
    shl ebx, 0x2
    add ebx, 0x4
    mov edx, ebp
    shl edx, 0x2
    add edx, TILE_FLAGS
    mov eax, ecx
    call READ_FILE

    ; Compute each tile offset from the header size and preceding tile lengths.
    mov eax, [esi + ARCHIVE_LAST_TILE]
    sub eax, [esi + ARCHIVE_FIRST_TILE]
    shl eax, 0x3
    lea ecx, [eax + 0x18]
    mov bx, [esi + ARCHIVE_FIRST_TILE]
    jmp short .check_archive_tile
.record_tile:
    mov al, [esp]
    mov [edx + TILE_ARCHIVE_NUMBER], al
    mov eax, edx
    mov [edx*4 + TILE_FILE_OFFSET], ecx
    db 0x0f, 0xbf, 0x34, 0x55  ; movsx esi, word [edx*2 + TILE_WIDTH]
    dd TILE_WIDTH
    db 0x0f, 0xbf, 0x14, 0x55  ; movsx edx, word [edx*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    imul edx, esi
    mov [eax*4 + TILE_LENGTH], edx
    mov ebp, edx
    add ecx, edx
    add [TOTAL_TILE_BYTES], ebp
    inc ebx
.check_archive_tile:
    movsx eax, word [esp]
    movsx edx, bx
    cmp edx, [eax*4 + ARCHIVE_LAST_TILE]
    jng short .record_tile
    movsx eax, di
    call CLOSE_FILE
    inc dword [ARCHIVE_NUMBER]
.check_open_result:
    movsx eax, word [esp]
    cmp eax, [ARCHIVE_NUMBER]
    jnz near .next_archive

    ; Reduce the requested cache by 64 KiB after each allocation failure.
    mov eax, [TOTAL_TILE_BYTES]
    mov [CACHE_SIZE], eax
.allocate_cache:
    mov eax, [CACHE_SIZE]
    call ALLOCATE_BYTES
    mov [CACHE_BASE], eax
    test eax, eax
    jnz short .begin_log_sizes
    sub dword [CACHE_SIZE], 0x10000
    jmp short .allocate_cache

    ; Pack the floor log2 of each dimension into a byte.
.begin_log_sizes:
    xor ebx, ebx
.next_log_size:
    mov eax, 0xf
    jmp short .check_width
.shrink_width:
    dec eax
    test ax, ax
    jng short .save_width
.check_width:
    movsx edx, bx
    db 0x0f, 0xbf, 0x34, 0x55  ; movsx esi, word [edx*2 + TILE_WIDTH]
    dd TILE_WIDTH
    movsx ecx, ax
    mov edx, 0x1
    shl edx, cl
    cmp edx, esi
    jg short .shrink_width
.save_width:
    movsx edx, bx
    mov [edx + TILE_LOG_SIZE], al
    mov eax, 0xf
    jmp short .check_height
.shrink_height:
    dec eax
    test ax, ax
    jng short .save_height
.check_height:
    movsx edx, bx
    db 0x0f, 0xbf, 0x34, 0x55  ; movsx esi, word [edx*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    movsx ecx, ax
    mov edx, 0x1
    shl edx, cl
    cmp edx, esi
    jg short .shrink_height
.save_height:
    movsx edx, bx
    shl al, 0x4
    add [edx + TILE_LOG_SIZE], al
    inc ebx
    cmp bx, 0x1000
    jl short .next_log_size
    mov esi, 0xffffffff
    mov [ARCHIVE_HANDLE], esi
    mov [OPEN_ARCHIVE_NUMBER], esi
    xor edx, edx
.finish:
    mov eax, edx
    add esp, 0x4
    pop ebp
    jmp near RETURN_SAVED
