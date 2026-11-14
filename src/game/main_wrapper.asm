bits 32

; Allocate runtime scratch space when the stack limit allows it, prepare
; argv, call main, and pass its return value to the runtime exit routine.
    push edx
    push ebp
    mov ebp, esp
    mov edx, [STACK_BASE + 12]
    add edx, byte 3
    and dl, 0xfc
    call STACK_AVAILABLE
    cmp edx, eax
    jae short .no_scratch
    mov eax, edx
    sub esp, eax
    mov eax, esp
    jmp short .save_scratch
.no_scratch:
    xor eax, eax
.save_scratch:
    mov edx, [STACK_BASE + 12]
    add eax, edx
    mov [STACK_BASE + 16], eax
    call PREPARE_ARGS
    mov edx, [ARGUMENTS]
    mov eax, [ARGUMENTS + 4]
    call GAME_MAIN
    jmp near RUNTIME_EXIT
%if RETAIL_BUILD
    ret
%endif
