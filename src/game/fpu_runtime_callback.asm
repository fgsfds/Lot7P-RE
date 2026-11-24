bits 32

; Conditionally bind the floating-point runtime.
fpu_runtime_callback:
    cmp byte [FPU_PRESENT], 0
    jne short BIND_FPU_RUNTIME
    ret
