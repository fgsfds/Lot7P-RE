bits 32

; Music runtime operation at original retail campaign entry 0x3208c; preserve channel fields, callbacks, and record ordering.
music_operation_3208c:
    push ebp
    mov ebp, esp
    push edx
    mov edx, 0xbb
    mov eax, CODE_31F4C
    call FUNCTION_37184
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    lea eax, [byte eax + 0]
