bits 32

%define SERIAL_IRQ (MAP_VERSION - 0x69c)
%define REAL_MODE_OFFSET (MAP_VERSION - 0x6a4)
%define REAL_MODE_SEGMENT (MAP_VERSION - 0x66c)
%define PROTECTED_MODE_SELECTOR (MAP_VERSION - 0x670)
%define PROTECTED_MODE_OFFSET (MAP_VERSION - 0x6a0)

; Restore the original real-mode and protected-mode serial vectors.
restore_serial_vectors:
    push ebx
    push ecx
    push edx
    sub esp, 0x28
    mov eax, 0x2500
    mov edx, [SERIAL_IRQ]
    add eax, edx
    mov [esp], eax
    mov eax, [REAL_MODE_OFFSET]
    mov [esp + 0xc], eax
    mov ax, [REAL_MODE_SEGMENT]
    mov [esp + 0x22], ax
    xor edx, edx
    mov [esp + 0x1c], dx
    mov eax, 0x21
    mov edx, esp
    mov ebx, esp
    lea ecx, [esp + 0x1c]
    call SIMULATE_INTERRUPT
    mov dword [esp], 0x201
    mov al, [SERIAL_IRQ]
    mov [esp + 0x4], al
    mov eax, [PROTECTED_MODE_SELECTOR]
    mov [esp + 0x8], eax
    mov eax, [PROTECTED_MODE_OFFSET]
    mov [esp + 0xc], eax
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    call INTERRUPT_REGISTERS
    add esp, 0x28
    pop edx
    pop ecx
    pop ebx
    ret
