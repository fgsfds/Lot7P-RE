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


unlink_sprite:
    push edx
    movsx edx, ax
    mov eax, edx
    call remove_status
    mov eax, edx
    call remove_sector
    pop edx
    ret

; Return the slot to this list's free chain after unlinking its neighbors.
%macro remove_sprite 3
    %define previous (%2 + MAX_SPRITES*2)
    %define free_head (%1 + MAX_LISTS*2)
    push ebx
    push ecx
    push edx
    push edi
    mov edx, eax
    movsx ecx, ax
    mov eax, ecx
    shl eax, 2
    add eax, ecx
    shl eax, 3
    mov bx, [eax + SPRITES + %3]
    cmp bx, MAX_LISTS
    jne %%unlink
    mov eax, -1
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
%%unlink:
    movsx eax, bx
    add eax, eax
    cmp dx, [eax + %1]
    jne %%link_previous
    indexed_word 0x8b, 0x1c, 0x4d  ; mov bx, [ecx*2 + next]
    dd %2
    mov [eax + %1], bx
%%link_previous:
    movsx eax, dx
    add eax, eax
    mov di, [eax + previous]
    test di, di
    jl %%link_next
    movsx ebx, di
    mov ax, [eax + %2]
    indexed_word 0x89, 0x04, 0x5d  ; mov [ebx*2 + next], ax
    dd %2
%%link_next:
    movsx eax, dx
    add eax, eax
    mov bx, [eax + %2]
    test bx, bx
    jl %%recycle
    movsx ebx, bx
    mov ax, [eax + previous]
    indexed_word 0x89, 0x04, 0x5d  ; mov [ebx*2 + previous], ax
    dd previous
%%recycle:
    mov cx, [free_head]
    test cx, cx
    jl %%set_free_head
    movsx eax, cx
    indexed_word 0x89, 0x14, 0x45  ; mov [eax*2 + previous], dx
    dd previous
%%set_free_head:
    movsx ebx, dx
    mov eax, ebx
    indexed_word 0xc7, 0x04, 0x5d  ; mov word [ebx*2 + previous], -1
    dd previous
    dw -1
    mov cx, [free_head]
    indexed_word 0x89, 0x0c, 0x5d  ; mov [ebx*2 + next], cx
    dd %2
    mov [free_head], dx
    shl eax, 2
    add eax, ebx
    mov word [eax*8 + SPRITES + %3], MAX_LISTS
    xor eax, eax
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
    %undef previous
    %undef free_head
%endmacro

remove_sector:
    remove_sprite HEADS, NEXT_SECTOR, 28

remove_status:
    remove_sprite HEADS + MAX_LISTS*2 + 2, NEXT_STATUS, 30

; Move a sprite by recycling the slot, then attempting to reinsert it.
%macro change_list 3
    push ebx
    push ecx
    mov ebx, edx
    test dx, dx
    jl %%invalid
    cmp dx, MAX_LISTS
    jle %%check
%%invalid:
    mov eax, -1
    pop ecx
    pop ebx
    ret
%%check:
    movsx edx, ax
    mov eax, edx
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov cx, [eax + SPRITES + %1]
    cmp bx, cx
    je %%invalid
    cmp cx, MAX_LISTS
    je %%invalid
    mov eax, edx
    call %2
    test eax, eax
    jl %%invalid
    movsx eax, bx
    call %3
    xor eax, eax
    pop ecx
    pop ebx
    ret
%endmacro

change_sector:
    change_list 28, remove_sector, insert_sector

change_status:
    change_list 30, remove_status, insert_status

