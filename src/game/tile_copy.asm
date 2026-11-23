bits 32

; Copy a clipped rectangle between cached tiles in column-major order.
; Wrap source coordinates and preserve destination pixels for palette index 255.
tile_copy:
    push esi
    push edi
    push ebp
    sub esp, 0x18
    push eax
    push ebx
    push ecx
    movsx ebx, word [nosplit eax*2 + TILE_WIDTHS]
    mov dword [esp + 0xc], ebx
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    mov dword [esp + 0x20], eax
    mov eax, dword [esp + 0x38]
    movsx ebx, word [nosplit eax*2 + TILE_WIDTHS]
    mov dword [esp + 0x10], ebx
    movsx eax, word [nosplit eax*2 + TILE_HEIGHTS]
    mov dword [esp + 0x1c], eax
    cmp dword [esp + 0xc], 0
    jle near .done
    cmp dword [esp + 0x20], 0
    jle near .done
    cmp dword [esp + 0x10], 0
    jle near .done
    test eax, eax
    jle near .done
    mov eax, dword [esp + 8]
    cmp dword [eax*4 + TILE_CACHE_OFFSETS], -1
    jne short .source_ready
    movsx eax, word [esp + 8]
    call LOAD_TILE
.source_ready:
    mov eax, dword [esp + 0x38]
    cmp dword [eax*4 + TILE_CACHE_OFFSETS], -1
    jne short .destination_ready
    movsx eax, word [esp + 0x38]
    call LOAD_TILE
.destination_ready:
    mov dword [esp + 0x18], edx
    xor ecx, ecx
    mov dword [esp + 0x14], ecx
    jmp near .check_columns
.next_column:
    mov eax, dword [esp + 4]
    xor edx, edx
    jmp short .check_rows
.copy_pixel:
    mov ebx, dword [esp + 0x3c]
    add ebx, dword [esp + 0x14]
    mov ecx, dword [esp + 0x40]
    add ecx, edx
    test ebx, ebx
    jl short .advance_row
    test ecx, ecx
    jl short .advance_row
    cmp ebx, dword [esp + 0x10]
    jge short .advance_row
    cmp ecx, dword [esp + 0x1c]
    jge short .advance_row
    mov esi, dword [esp + 8]
    mov edi, dword [esp + 0x18]
    imul edi, dword [esp + 0x20]
    add edi, dword [esi*4 + TILE_CACHE_OFFSETS]
    mov esi, dword [esp + 0x38]
    imul ebx, dword [esp + 0x1c]
    add ebx, dword [esi*4 + TILE_CACHE_OFFSETS]
    add ecx, ebx
    mov bl, byte [edi + eax]
    cmp bl, 0xff
    je short .advance_row
    mov byte [ecx], bl
.advance_row:
    inc eax
    cmp eax, dword [esp + 0x20]
    jl short .next_row
    xor eax, eax
.next_row:
    inc edx
.check_rows:
    cmp edx, dword [esp + 0x34]
    jl short .copy_pixel
    mov ebp, dword [esp + 0x18]
    inc ebp
    mov dword [esp + 0x18], ebp
    cmp ebp, dword [esp + 0xc]
    jl short .advance_column
    xor ebx, ebx
    mov dword [esp + 0x18], ebx
.advance_column:
    inc dword [esp + 0x14]
.check_columns:
    mov eax, dword [esp + 0x14]
    cmp eax, dword [esp]
    jl near .next_column
.done:
    add esp, 0x24
    pop ebp
    pop edi
    pop esi
    ret 0x10
