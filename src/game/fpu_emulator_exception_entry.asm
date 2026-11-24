bits 32

; Alternate emulator exception entry; retain segment/register saves and its alignment instructions.
fpu_emulator_exception_entry:
.branch_0:
    sti
    pushad
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    push dword [ebp + 0x40]
    push dword [ebp + 0x44]
    mov cx, word [ebp + 0x3c]
    mov word [ebp - 6], cx
    mov ecx, dword [ebp + 0x38]
    mov dword [ebp + 0xc], ecx
    call FUNCTION_37E90
    pop ds
    pop es
    popad
    iretd
    db 0x87, 0xdb ; xchg ebx, ebx (load-form encoding)
    nop
