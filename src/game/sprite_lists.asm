bits 32

%define HEADS (MAP_VERSION + 0x8a)
%define NEXT_SECTOR (SPRITES - 0x14300)
%define NEXT_STATUS (NEXT_SECTOR + 0x9800)
%define MAX_LISTS 1024
%define MAX_SPRITES 4096

; Keep the original index-only SIB encoding for scale two.
%macro indexed_word 3
    db 0x66, %1, %2, %3
%endmacro

; Arguments are the head table, next-index table, and sprite field.
%macro reset_list 3
    xor eax, eax
    mov ebx, -1
%%clear_heads:
    indexed_word 0x89, 0x1c, 0x45
    dd %1
    inc eax
    cmp eax, strict dword MAX_LISTS
    jl %%clear_heads
    xor ecx, ecx
    mov [%1 + MAX_LISTS*2], cx
    xor eax, eax
    mov esi, MAX_LISTS
%%chain_free:
    mov ebx, eax
    dec ebx
    mov edx, eax
    indexed_word 0x89, 0x1c, 0x45
    dd %2 + MAX_SPRITES*2
    mov ebx, eax
    inc ebx
    indexed_word 0x89, 0x1c, 0x45
    dd %2
    shl edx, 2
    add edx, eax
    mov [edx*8 + SPRITES + %3], si
    inc eax
    cmp eax, strict dword MAX_SPRITES
    jl %%chain_free
    mov edi, -1
    mov [%2 + MAX_SPRITES*2], di
    mov [%2 + MAX_SPRITES*2 - 2], di
%endmacro

%macro insert_sprite 3
    push ebx
    push ecx
    push edx
    push esi
    mov ebx, eax
    cmp ax, MAX_LISTS
    jge %%unavailable
    movsx eax, word [%1 + MAX_LISTS*2]
    cmp eax, -1
    jne %%allocate
%%unavailable:
    mov eax, -1
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
%%allocate:
    mov cx, [%1 + MAX_LISTS*2]
    movsx eax, cx
    indexed_word 0x8b, 0x04, 0x45
    dd %2
    mov [%1 + MAX_LISTS*2], ax
    test ax, ax
    jl %%insert
    cwde
    indexed_word 0xc7, 0x04, 0x45
    dd %2 + MAX_SPRITES*2
    dw -1
%%insert:
    movsx edx, cx
    indexed_word 0xc7, 0x04, 0x55
    dd %2 + MAX_SPRITES*2
    dw -1
    movsx eax, bx
    add eax, eax
    mov si, [eax + %1]
    indexed_word 0x89, 0x34, 0x55
    dd %2
    test si, si
    jl %%set_head
    movsx eax, si
    indexed_word 0x89, 0x0c, 0x45
    dd %2 + MAX_SPRITES*2
%%set_head:
    movsx eax, bx
    indexed_word 0x89, 0x0c, 0x45
    dd %1
    movsx edx, cx
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov [eax*8 + SPRITES + %3], bx
    mov eax, edx
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
%endmacro

reset_sprites:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    reset_list HEADS, NEXT_SECTOR, 28
    reset_list HEADS + MAX_LISTS*2 + 2, NEXT_STATUS, 30
    jmp near 0x5c59

link_sprite:
    push ebx
    mov ebx, eax
    movsx eax, dx
    call insert_status
    movsx eax, bx
    call insert_sector
    pop ebx
    ret

insert_sector:
    insert_sprite HEADS, NEXT_SECTOR, 28

insert_status:
    insert_sprite HEADS + MAX_LISTS*2 + 2, NEXT_STATUS, 30

