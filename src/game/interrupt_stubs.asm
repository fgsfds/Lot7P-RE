bits 32

; Uniform three-byte software-interrupt slots; INT3 retains its NOP padding.
interrupt_stubs:
%assign vector 0
%rep 256
%if vector == 3
    int3
    nop
%else
    int vector
%endif
    ret
%assign vector vector + 1
%endrep
