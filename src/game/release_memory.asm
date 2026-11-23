bits 32

; Release through the heap selector record and clear heap activity.
; EAX: allocation pointer. Preserve selector extraction and the heap activity-byte write.
release_memory:
    push ebx
    push edx
    mov ebx, eax
    mov eax, HEAP_SELECTOR_RECORD
    mov edx, ds
    movzx edx, dx
    mov eax, ebx
    mov ebx, HEAP_STATE
    call HEAP_RELEASE
    mov byte [HEAP_ACTIVITY], 0
    pop edx
    pop ebx
    ret
