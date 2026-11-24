bits 32

; Runtime library operation at original retail campaign entry 0x3751e; preserve callbacks, ports, register records, and shared returns.
runtime_platform_3751e:
    push ecx
    xor ecx, ecx
.branch_3:
    call FUNCTION_373F0
    pop ecx
    ret
    push ecx
    mov ecx, 1
    jmp short .branch_3
