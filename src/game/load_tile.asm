bits 32

%define TILE_LENGTH (MAP_VERSION - 0x8015c)
%define TILE_CACHE (MAP_VERSION - 0x6cedc)
%define DIAGNOSTIC_STAGE (MAP_VERSION - 0x5c4)
%define TILE_ARCHIVE_NUMBER (MAP_VERSION - 0x6dedc)
%define OPEN_ARCHIVE_NUMBER (MAP_VERSION - 0x5c0)
%define ARCHIVE_HANDLE (MAP_VERSION - 0x614)
%define ARCHIVE_NAME (MAP_VERSION - 0x5d8)
%define TILE_FILE_OFFSET (MAP_VERSION - 0x7715c)

%define CLOSE_FILE (OPEN_FILE + 0x339)
%define SEEK_FILE (OPEN_FILE + 0x5b3)
%define READ_FILE (OPEN_FILE + 0x269)
%define ALLOCATE_TILE (-0x25d)
%define RETURN_SAVED 0x9e35

; Open the tile archive as needed, allocate cache space, and read the tile.
load_tile:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edi, eax
    movsx ebx, ax
    mov edx, ebx
    shl edx, 0x2
    cmp dword [edx + TILE_LENGTH], 0x0
    jng near RETURN_SAVED
    cmp dword [edx + TILE_CACHE], 0x0
    jnl near RETURN_SAVED
    mov esi, [DIAGNOSTIC_STAGE]
    mov dword [DIAGNOSTIC_STAGE], 0x9
    mov bl, [ebx + TILE_ARCHIVE_NUMBER]
    and ebx, 0xff
    cmp ebx, [OPEN_ARCHIVE_NUMBER]
    jz near .read_tile
    mov edx, [ARCHIVE_HANDLE]
.oscillating:
    cmp edx, -1
    jz short .open_archive
    mov eax, edx
    call CLOSE_FILE
.open_archive:
    mov [OPEN_ARCHIVE_NUMBER], ebx
    mov ecx, 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    add edx, 0x30
    mov [ARCHIVE_NAME + 7], dl
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    add edx, 0x30
    mov [ARCHIVE_NAME + 6], dl
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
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
    mov [ARCHIVE_HANDLE], eax
.read_tile:
    movsx ecx, di
    mov eax, ecx
    call ALLOCATE_TILE
    mov edx, [ecx*4 + TILE_FILE_OFFSET]
    mov eax, [ARCHIVE_HANDLE]
    xor ebx, ebx
    call SEEK_FILE
    mov edx, [ecx*4 + TILE_CACHE]
    mov ebx, [ecx*4 + TILE_LENGTH]
    mov eax, [ARCHIVE_HANDLE]
    call READ_FILE
    mov [DIAGNOSTIC_STAGE], esi
    jmp near RETURN_SAVED
