bits 32

; Pass through interrupt-vector setup.
runtime_vector_set:
    push ebp
    mov ebp, esp
    call FUNCTION_2586B
    mov esp, ebp
    pop ebp
    ret
