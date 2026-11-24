bits 32

; Pass through interrupt-vector retrieval.
runtime_vector_get:
    push ebp
    mov ebp, esp
    call GET_INTERRUPT_VECTOR
    mov esp, ebp
    pop ebp
    ret
