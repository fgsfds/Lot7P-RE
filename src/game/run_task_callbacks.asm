bits 32

; Run task callbacks.
; Cache each next pointer in EBX before invoking an active callback.
; The callback must preserve EBX so iteration can continue after task removal.
; Preserve one-period subtraction per invocation and the original callback register contract.
run_task_callbacks:
    push ebx
    push ecx
    push edx
    push edi
    mov edx, dword [TASK_HEAD]
    test edx, edx
    je short .return
.visit_task:
    mov ecx, dword [edx + 0x1c]
    mov ebx, dword [edx]
    test ecx, ecx
    je short .next_task
    mov eax, dword [TASK_TIMER_DIVISOR]
    add dword [edx + 0x14], eax
    mov eax, dword [edx + 0x14]
    mov edi, dword [edx + 0x10]
    db 0x3b, 0xc7 ; cmp eax, edi (load-form encoding)
    jl short .next_task
    sub dword [edx + 0x14], edi
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    call dword [edx + 8]
.next_task:
    db 0x8b, 0xd3 ; mov edx, ebx (load-form encoding)
    test ebx, ebx
    jne short .visit_task
.return:
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
