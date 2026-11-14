bits 32

%macro read_item 2
    mov ecx, [MAP_FILE]
    mov eax, %1
    mov edx, %2
    mov ebx, 1
    call READ_ITEMS
%endmacro

%macro read_geometry 2
    xor esi, esi
    jmp short %%check
%%next:
    mov ecx, [MAP_FILE]
    mov eax, esi
    shl eax, 5
    add eax, %1
    mov edx, 32
    mov ebx, 1
    call READ_ITEMS
    inc esi
%%check:
    movsx eax, word [%2]
    cmp esi, eax
    jl short %%next
%endmacro

load_map:
    push esi
    push edi
    push ebp
    sub esp, byte 4
    mov ebp, edx
    mov esi, ebx
    mov edi, ecx

    ; Seek to the selected map's absolute offset in LMART000.DAT.
    mov edx, [eax * 4 + MAP_OFFSETS]
    mov eax, [MAP_FILE]
    xor ebx, ebx
    call SEEK_FILE
    test eax, eax
    jz short .read
    mov dword [MAP_VERSION], 4
    mov eax, -1
    jmp near .done

.read:
    read_item MAP_VERSION, 4
    call RESET_SPRITES
    mov eax, SPRITE_LISTS
    xor edx, edx
    mov ecx, 128
    call CLEAR_DWORDS
    mov eax, SPRITE_LISTS + 512
    xor edx, edx
    mov ecx, 128
    call CLEAR_DWORDS

    ; Map header fields are followed by counts and packed geometry.
    read_item ebp, 4
    read_item esi, 4
    read_item edi, 4
    read_item [esp + 0x14], 2
    read_item [esp + 0x18], 2
    read_item SECTOR_COUNT, 2
    read_item SECTOR_COUNT - 2, 2
    read_item esp, 2
    read_geometry SECTORS, SECTOR_COUNT
    read_geometry SECTORS + 0x8000, SECTOR_COUNT - 2

    xor esi, esi
    jmp short .check_sprites
.next_sprite:
    mov ecx, [MAP_FILE]
    mov eax, esi
    shl eax, 2
    lea edi, [esi + eax]
    shl edi, 3
    mov eax, SPRITES
    add eax, edi
    mov edx, 40
    mov ebx, 1
    call READ_ITEMS
    movsx edx, word [edi + SPRITES + 30]
    movsx eax, word [edi + SPRITES + 28]
    call LINK_SPRITE
    inc esi
.check_sprites:
    movsx eax, word [esp]
    cmp esi, eax
    jl short .next_sprite
    xor eax, eax
.done:
    add esp, byte 4
    pop ebp
    pop edi
    pop esi
    ret 8
