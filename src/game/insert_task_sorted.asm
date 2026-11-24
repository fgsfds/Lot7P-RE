bits 32

; Insert task sorted.
; EAX: task. Preserve the priority comparisons, intrusive next/previous links, and list-helper ABI.
insert_task_sorted:
    push ebx
    push ecx
    push edx
    push ebp
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    cmp dword [TASK_HEAD], 0
    jne short .nonempty_list
    push 4
    mov edx, TASK_HEAD
    mov ebx, TASK_TAIL
    db 0x33, 0xc9 ; xor ecx, ecx (load-form encoding)
    call INSERT_LIST_NODE
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret
.nonempty_list:
    mov eax, dword [TASK_TAIL]
    mov edx, dword [ebx + 0x18]
    cmp edx, dword [eax + 0x18]
    jl short .visit_node
    push 0
    mov edx, TASK_TAIL
    mov ecx, 4
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    mov ebx, TASK_HEAD
    call INSERT_LIST_NODE
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret
.visit_node:
    mov eax, dword [TASK_HEAD]
    cmp edx, dword [eax + 0x18]
    jl short .prepend
.insert_before:
    mov eax, dword [eax]
    mov edx, dword [ebx + 0x18]
    cmp edx, dword [eax + 0x18]
    jge short .insert_before
.prepend:
    mov ebp, dword [eax + 4]
    test ebp, ebp
    jne short .link_node
    push 4
    mov edx, TASK_HEAD
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    db 0x33, 0xc9 ; xor ecx, ecx (load-form encoding)
    mov ebx, TASK_TAIL
    call INSERT_LIST_NODE
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret
.link_node:
    mov dword [ebx + 4], ebp
    mov dword [ebx], eax
    mov dword [eax + 4], ebx
    mov eax, dword [ebx + 4]
    mov dword [eax], ebx
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret
