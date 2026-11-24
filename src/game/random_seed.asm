bits 32

; Store EAX as the runtime random-number seed, preserving EDX.
random_seed:
    push edx
    mov edx, eax
    call RANDOM_STATE_ADDRESS
    test eax, eax
    je short .done
    mov dword [eax], edx
.done:
    pop edx
    ret
