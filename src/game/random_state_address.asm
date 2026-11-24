bits 32

; Return the address of the runtime random-number state.
random_state_address:
    mov eax, RANDOM_STATE
    ret
