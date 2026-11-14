bits 32

%define NODE_LIST_HEAD (MAP_VERSION + 0x10ea)
%define SLOT_TO_NODE (MAP_VERSION - 0x689f4)
%define NEXT_SLOT (MAP_VERSION - 0x68e14)
%define NODE_TO_SLOT (MAP_VERSION - 0x68edc)
%define NODE_COUNT (MAP_VERSION + 0x10e8)
%define FIRST_NODE (MAP_VERSION + 0x10ee)
%define REQUEST (MAP_VERSION - 0x6b0)
%define REPLY (MAP_VERSION - 0x6b4)
%define NODE_NAMES (MAP_VERSION - 0xe288c)
%define NETWORK_ADDRESSES (MAP_VERSION - 0xe250c)
%define NODE_ADDRESSES (MAP_VERSION - 0xe256c)

%define RETURN_NODE_SETUP (-0x8f29)
%define CALL_REAL_MODE_INTERRUPT 0x313

; Assign an IPX node a free slot and rebuild the ordered node list.
register_node:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    push eax
    movsx eax, word [NODE_LIST_HEAD]
    mov edx, [esp]
.check_existing_slot:
    cmp eax, 0xffffffffffffffff
    jz short .find_free_slot
    add eax, eax
    cmp dx, [eax + SLOT_TO_NODE]
    jnz short .next_existing_slot
.fail:
    mov eax, 0xffffffff
    jmp near RETURN_NODE_SETUP
.next_existing_slot:
    movsx eax, word [eax + NEXT_SLOT]
    jmp short .check_existing_slot
.find_free_slot:
    xor esi, esi
.check_free_slot:
    db 0x66, 0x83, 0x3c, 0x75  ; cmp word [esi*2 + SLOT_TO_NODE], 0x0
    dd SLOT_TO_NODE
    db 0
    jl short .check_capacity
    cmp esi, 0x10
    jnl short .check_capacity
    inc esi
    jmp short .check_free_slot
.check_capacity:
    cmp esi, 0x10
    jnl short .fail
    movsx eax, word [esp]
    db 0x66, 0x89, 0x34, 0x45  ; mov [eax*2 + NODE_TO_SLOT], si
    dd NODE_TO_SLOT
    mov eax, esi
    mov edx, [esp]
    db 0x66, 0x89, 0x14, 0x75  ; mov [esi*2 + SLOT_TO_NODE], dx
    dd SLOT_TO_NODE
    xor eax, esi
    xor ebx, ebx
    mov ebp, 0xffffffff
    inc word [NODE_COUNT]
.rebuild_list:
    movsx edx, word [NODE_COUNT]
    lea ecx, [ebp + ebp + 0x0]
    cmp ebx, edx
    jnl short .finish_list
    lea edx, [eax + eax]
    mov di, [edx + NODE_TO_SLOT]
    test di, di
    jl short .advance_node
    test ebx, ebx
    jnz short .link_slot
    mov [NODE_LIST_HEAD], di
    jmp short .remember_slot
.link_slot:
    movsx ecx, word [ecx + NODE_TO_SLOT]
    db 0x66, 0x89, 0x3c, 0x4d  ; mov [ecx*2 + NEXT_SLOT], di
    dd NEXT_SLOT
.remember_slot:
    mov ebp, eax
    inc ebx
.advance_node:
    inc eax
    cmp eax, 0x64
    jl short .rebuild_list
    jmp near .fail
.finish_list:
    movsx eax, word [ecx + NODE_TO_SLOT]
    db 0x66, 0xc7, 0x04, 0x45  ; mov word [eax*2 + NEXT_SLOT], 0xffff
    dd NEXT_SLOT
    dw -1
    movsx eax, word [NODE_LIST_HEAD]
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + SLOT_TO_NODE]
    dd SLOT_TO_NODE
    mov [FIRST_NODE], ax
    mov eax, [REQUEST]
    mov byte [eax], 0x2
    mov eax, [REQUEST]
    mov byte [eax + 0x1], 0x0
    mov eax, [REQUEST]
    mov byte [eax + 0x2], 0x16
    mov eax, [REQUEST]
    mov dl, [esp]
    mov [eax + 0x3], dl
    mov eax, [REPLY]
    mov byte [eax], 0x3f
    mov eax, [REPLY]
    mov byte [eax + 0x1], 0x0
    mov edx, [REPLY]
    push edx
    mov ebx, [REQUEST]
    push ebx
    push dword 0x0
    mov eax, 0x21
    mov edx, 0xe300
    xor ebx, ebx
    xor ecx, ecx
    call CALL_REAL_MODE_INTERRUPT
    mov edx, [REPLY]
    add edx, 0x8
    imul eax, esi, 0x32
    add eax, NODE_NAMES
    mov ebx, 0x30
    call COPY_BYTES
    mov eax, [REQUEST]
    mov byte [eax], 0x2
    mov eax, [REQUEST]
    mov byte [eax + 0x1], 0x0
    mov eax, [REQUEST]
    mov byte [eax + 0x2], 0x13
    mov eax, [REQUEST]
    mov dl, [esp]
    mov [eax + 0x3], dl
    mov eax, [REPLY]
    mov byte [eax], 0xc
    mov eax, [REPLY]
    mov byte [eax + 0x1], 0x0
    mov ecx, [REPLY]
    push ecx
    mov edi, [REQUEST]
    push edi
    push dword 0x0
    mov eax, 0x21
    mov edx, 0xe300
    xor ebx, ebx
    xor ecx, ecx
    call CALL_REAL_MODE_INTERRUPT
    mov edx, [REPLY]
    add edx, 0x2
    mov ecx, esi
    shl ecx, 0x2
    sub ecx, esi
    shl ecx, 0x2
    mov ebp, NETWORK_ADDRESSES
    add ebp, ecx
    mov eax, ebp
    mov ebx, 0xa
    call COPY_BYTES
    mov ah, 0x49
    mov [ecx + NETWORK_ADDRESSES + 10], ah
    mov [ecx + NETWORK_ADDRESSES + 11], ah
    mov eax, [REQUEST]
    mov edx, ebp
    mov ebx, 0xc
    call COPY_BYTES
    mov ebp, [REPLY]
    push ebp
    mov eax, [REQUEST]
    push eax
    push dword 0x0
    mov eax, 0x7a
    xor edx, edx
    mov ebx, 0x2
    xor ecx, ecx
    call CALL_REAL_MODE_INTERRUPT
    mov edx, [REPLY]
    mov eax, esi
    shl eax, 0x2
    sub eax, esi
    add eax, eax
    add eax, NODE_ADDRESSES
    mov ebx, 0x6
    call COPY_BYTES
    mov eax, 0x1
    jmp near RETURN_NODE_SETUP

; Remove a node and unlink its slot from the active list.
unregister_node:
    push ebx
    push edx
    push edi
    cwde
    add eax, eax
    mov dx, [eax + NODE_TO_SLOT]
    test dx, dx
    jnl short .clear_slot
    mov eax, 0xffffffff
    pop edi
    pop edx
    pop ebx
    ret
.clear_slot:
    mov word [eax + NODE_TO_SLOT], 0xffff
    movsx ebx, dx
    add ebx, ebx
    mov word [ebx + SLOT_TO_NODE], 0xffff
    mov ax, [NODE_LIST_HEAD]
    dec word [NODE_COUNT]
    cmp ax, dx
    jnz short .find_predecessor
    mov ax, [ebx + NEXT_SLOT]
    mov [NODE_LIST_HEAD], ax
    jmp short .clear_link
.find_predecessor:
    cwde
    cmp eax, 0xffffffffffffffff
    jz short .clear_link
    add eax, eax
    mov di, [eax + NEXT_SLOT]
    cmp dx, di
    jnz short .advance_slot
    movsx ebx, di
    db 0x66, 0x8b, 0x1c, 0x5d  ; mov bx, [ebx*2 + NEXT_SLOT]
    dd NEXT_SLOT
    mov [eax + NEXT_SLOT], bx
    jmp short .clear_link
.advance_slot:
    mov eax, edi
    jmp short .find_predecessor
.clear_link:
    movsx eax, dx
    db 0x66, 0xc7, 0x04, 0x45  ; mov word [eax*2 + NEXT_SLOT], 0xffff
    dd NEXT_SLOT
    dw -1
    xor eax, eax
    pop edi
    pop edx
    pop ebx
    ret
