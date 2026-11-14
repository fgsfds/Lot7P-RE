bits 32

%define NETWORK_MODE (MAP_VERSION + 0x1092)
%define LOCAL_NODE (MAP_VERSION + 0x10ec)
%define LOCAL_SLOT (MAP_VERSION + 0x10e6)
%define FIRST_NODE (MAP_VERSION + 0x10ee)
%define NODE_COUNT (MAP_VERSION + 0x10e8)
%define NODE_LIST_HEAD (MAP_VERSION + 0x10ea)
%define SLOT_TO_NODE (MAP_VERSION - 0x689f4)
%define NEXT_SLOT (MAP_VERSION - 0x68e14)

%define SEND_GAME_PACKET (-0x869)
%define REGISTER_NODE (-0xc47)
%define UNREGISTER_NODE (-0xa06)

; Handle multiplayer join, peer-list, and leave messages.
handle_control_packet:
    push ecx
    push esi
    push edi
    sub esp, 0x4
    mov edi, eax
    mov esi, edx
    mov [esp], ebx
    mov al, [edx]
    cmp al, 0xfe
    jc short .check_join
    jna near .accept_join
    cmp al, 0xff
    jz near .remove_peer
    jmp near .return
.check_join:
    cmp al, 0xfd
    jnz near .return
    mov dh, [NETWORK_MODE]
    cmp dh, 0x5
    jnc short .join_ipx
    mov byte [esi], 0xfe
    mov eax, 0xffffffff
    mov edx, esi
    mov ebx, 0x1
    call SEND_GAME_PACKET
    xor edi, edi
    mov [LOCAL_NODE], di
    mov [LOCAL_SLOT], di
    mov [FIRST_NODE], di
.set_two_nodes:
    mov word [NODE_COUNT], 0x2
    jmp near .return
.join_ipx:
    jc near .return
    movsx edx, word [FIRST_NODE]
    movsx eax, bx
    call REGISTER_NODE
    movsx eax, word [LOCAL_NODE]
    cmp edx, eax
    jnz near .return
    mov byte [esi], 0xfe
    movsx edx, word [NODE_LIST_HEAD]
    mov ebx, 0x1
.visit_peer:
    cmp edx, 0xffffffffffffffff
    jz short .send_peer_list
    lea eax, [edx + edx]
    mov di, [eax + SLOT_TO_NODE]
    cmp di, [LOCAL_NODE]
    jz short .next_peer
    cmp di, [esp]
    jz short .next_peer
    mov edi, ebx
    inc ebx
    mov al, [eax + SLOT_TO_NODE]
    mov [edi + esi], al
.next_peer:
    db 0x0f, 0xbf, 0x14, 0x55  ; movsx edx, word [edx*2 + NEXT_SLOT]
    dd NEXT_SLOT
    jmp short .visit_peer
.send_peer_list:
    movsx ebx, bx
    movsx eax, word [esp]
    mov edx, esi
    call SEND_GAME_PACKET
    jmp short .return
.accept_join:
    mov ah, [NETWORK_MODE]
    cmp ah, 0x5
    jnc short .accept_ipx_join
    mov edx, 0x1
    mov [LOCAL_NODE], dx
    mov [LOCAL_SLOT], dx
    xor ecx, ecx
    mov [FIRST_NODE], cx
    jmp near .set_two_nodes
.accept_ipx_join:
    jc short .return
    movsx eax, bx
    call REGISTER_NODE
    mov edx, 0x1
    jmp short .check_peer_count
.register_peer:
    mov al, [edx + esi]
    xor ah, ah
    cwde
    call REGISTER_NODE
    inc edx
.check_peer_count:
    movsx eax, di
    cmp edx, eax
    jl short .register_peer
    jmp short .return
.remove_peer:
    movsx eax, bx
    call UNREGISTER_NODE
.return:
    add esp, 0x4
    pop edi
    pop esi
    pop ecx
    ret

send_join:
    push ebx
    push edx
    sub esp, 0x4
    mov byte [esp], 0xfd
broadcast_control:
    mov eax, 0xffffffff
    mov edx, esp
    mov ebx, 0x1
    call SEND_GAME_PACKET
    add esp, 0x4
    pop edx
    pop ebx
    ret

send_leave:
    push ebx
    push edx
    sub esp, 0x4
    mov byte [esp], 0xff
    jmp short broadcast_control
