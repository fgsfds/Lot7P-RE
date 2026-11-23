bits 32

; Allocate through the heap selector record with retry and expansion paths.
; EAX: byte count. Preserve zero-size, retry/expansion order, and selector-based heap arguments.
allocate_memory:
    push ebx
    push ecx
    push edx
    push es
    push fs
    push gs
    push ebp
    mov ebp, esp
    sub esp, 4
    mov ecx, eax
    test eax, eax
    je short .return
.retry:
    mov byte [ebp - 4], 0
.allocate:
    mov eax, HEAP_SELECTOR_RECORD
    mov edx, ds
    mov ebx, HEAP_STATE
    movzx edx, dx
    mov eax, ecx
    call HEAP_ALLOCATE
    mov ebx, eax
    test eax, eax
    jne short .allocated
    cmp byte [ebp - 4], 0
    jne short .expand
    mov eax, ecx
    call HEAP_RETRY_ALLOCATION
    test eax, eax
    jne short .retry_handler
.expand:
    mov eax, ecx
    call HEAP_EXPAND
    test eax, eax
    je short .allocated
    jmp short .retry
.retry_handler:
    mov byte [ebp - 4], 1
    jmp short .allocate
.allocated:
    mov byte [HEAP_ACTIVITY], 0
    mov eax, ebx
.return:
    leave
    pop gs
    pop fs
    pop es
    pop edx
    pop ecx
    pop ebx
    ret
