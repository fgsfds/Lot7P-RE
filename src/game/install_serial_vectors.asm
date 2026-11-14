bits 32

%define SERIAL_IRQ (MAP_VERSION - 0x69c)
%define REAL_MODE_SEGMENT (MAP_VERSION - 0x66c)
%define REAL_MODE_OFFSET (MAP_VERSION - 0x6a4)
%define PROTECTED_MODE_SELECTOR (MAP_VERSION - 0x670)
%define PROTECTED_MODE_OFFSET (MAP_VERSION - 0x6a0)

%define SIMULATE_INTERRUPT (DPMI_REGISTERS + 0x1e)
%define PREPARE_SERIAL_BUFFERS 0x179

; Save the original DOS and DPMI vectors and install the serial handlers.
install_serial_vectors:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x28
    mov eax, 0x3500
    mov edx, [SERIAL_IRQ]
    add eax, edx
    mov [esp], eax
    xor edx, edx
    mov [esp + 0x1c], dx
    mov [esp + 0x22], dx
    mov eax, 0x21
    mov edx, esp
    mov ebx, esp
    lea ecx, [esp + 0x1c]
    call SIMULATE_INTERRUPT
    xor eax, eax
    mov ax, [esp + 0x1c]
    mov [REAL_MODE_SEGMENT], eax
    mov eax, [esp + 0x4]
    mov [REAL_MODE_OFFSET], eax
    mov dword [esp], 0x200
    mov al, [SERIAL_IRQ]
    mov [esp + 0x4], al
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    call DPMI_REGISTERS
    xor eax, eax
    mov ax, [esp + 0x8]
    mov [PROTECTED_MODE_SELECTOR], eax
    xor eax, eax
    mov ax, [esp + 0xc]
    mov [PROTECTED_MODE_OFFSET], eax

    ; Install the real-mode and protected-mode handlers.
    call PREPARE_SERIAL_BUFFERS
    mov esi, eax
    mov eax, 0x2500
    mov ecx, [SERIAL_IRQ]
    add eax, ecx
    mov [esp], eax
    mov edi, SERIAL_HANDLER
    mov [esp + 0xc], edi
    mov edx, cs
    mov eax, edi
    mov [esp + 0x22], dx
    xor ecx, ecx
    mov [esp + 0x1c], cx
    mov eax, 0x21
    mov edx, esp
    mov ebx, esp
    lea ecx, [esp + 0x1c]
    call SIMULATE_INTERRUPT
    mov dword [esp], 0x201
    mov al, [SERIAL_IRQ]
    mov [esp + 0x4], al
    sar esi, 0x4
    and esi, 0xffff
    mov [esp + 0x8], esi
    mov dword [esp + 0xc], 0x15
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    call DPMI_REGISTERS
    add esp, 0x28

return_saved_registers:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
