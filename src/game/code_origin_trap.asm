bits 32

; The code-object trap loop and thirteen alignment NOPs.
code_origin_trap:
%if EDITION == 0
.trap:
    int3
    jmp short .trap
    times 13 nop
%elif EDITION == 1
.trap:
    int3
    jmp short .trap
    times 13 nop
%elif EDITION == 2
.trap:
    int3
    jmp short .trap
    times 13 nop
%elif EDITION == 3
.trap:
    int3
    jmp short .trap
    times 13 nop
%endif
