bits 32

; x87 emulator zero, stack transition records, tag masks, and condition-code lookup bytes.
fpu_emulator_constants:
    times 3 db 0 ; align the 80-bit zero constant
    dt 0.0 ; extended-precision zero
.stack_transitions:
%assign reg 0
%rep 8
    dw ((reg+1) % 8)*10, ((reg+7) % 8)*10, reg<<11, reg, 0
%assign reg reg+1
%endrep
.tag_masks:
%assign reg 0
%rep 8
    dw (~(3<<(2*reg)))&0xffff, 1<<(2*reg), 0, 2<<(2*reg), 3<<(2*reg)
%assign reg reg+1
%endrep
.comparison_flags:
    db 0x01, 0x40, 0x00, 0x45
.classification_flags:
    db 0x00, 0x02, 0x40, 0x42, 0x01, 0x03, 0x41, 0x43
    xchg ebx, ebx ; two-byte alignment
