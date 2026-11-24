bits 32

; Voice support operation at original retail campaign entry 0x36334; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_36334:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    mov ecx, eax
    mov ebx, edx
    pushfw
    cli
    mov edx, ecx
    call FUNCTION_35BFB
    lea eax, [edx*4]
    sub eax, edx
    add dword [eax*4 + STATE_F5DF0], ebx
    call FUNCTION_35C22
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
