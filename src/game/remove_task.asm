bits 32

; Remove task.
; EAX: task. Return zero when found and released, -2 otherwise.
; Success restores IF with POPFD, then XOR EAX,EAX changes arithmetic flags.
remove_task:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    db 0x8b, 0xf0 ; mov esi, eax (load-form encoding)
    pushfd
    pop eax
    cli
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    mov eax, dword [TASK_HEAD]
    test eax, eax
    je short .not_found
.visit_node:
    mov edx, dword [eax]
    db 0x3b, 0xc6 ; cmp eax, esi (load-form encoding)
    jne short .next_node
    push 4
    mov edx, TASK_HEAD
    mov ebx, TASK_TAIL
    db 0x33, 0xc9 ; xor ecx, ecx (load-form encoding)
    call REMOVE_LIST_NODE
    mov dword [esi], 0
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    mov dword [esi + 4], 0
    call RELEASE_MEMORY
    call RETIME_TASK_TIMER
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    push eax
    popfd
    db 0x33, 0xc0 ; xor eax, eax (load-form encoding)
    jmp short .return
.next_node:
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    test edx, edx
    jne short .visit_node
.not_found:
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    push eax
    popfd
    mov eax, 0xfffffffe
.return:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
