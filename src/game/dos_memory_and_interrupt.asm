bits 32

%define RM_REGISTERS (MAP_VERSION + 0x1116)
%define RM_EAX (MAP_VERSION + 0x1132)
%define RM_EBX (MAP_VERSION + 0x1126)
%define RM_EDX (MAP_VERSION + 0x112e)
%define RM_ECX (MAP_VERSION + 0x112a)
%define DOS_BUFFER (MAP_VERSION - 0x6a8)
%define RM_ESI (MAP_VERSION + 0x111a)
%define DOS_SEGMENT (MAP_VERSION - 0x6ac)
%define RM_DS (MAP_VERSION + 0x113a)
%define RM_ES (MAP_VERSION + 0x1138)

%define SIMULATE_INTERRUPT (DPMI_REGISTERS + 0x1e)

; Allocate conventional memory and return its linear address.
allocate_dos_memory:
    push ebx
    push edx
    sub esp, 0x1c
    mov dword [esp], 0x100
    add eax, 0xf
    sar eax, 0x4
    mov [esp + 0x4], eax
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    call DPMI_REGISTERS
    cmp dword [esp + 0x18], 0x0
    jz short .allocated
    xor eax, eax
    jmp short .return
.allocated:
    mov eax, [esp]
    and eax, 0xffff
    shl eax, 0x4
.return:
    add esp, 0x1c
    pop edx
    pop ebx
    ret

; Marshal the real-mode register block and invoke DPMI function 0300h.
call_real_mode_interrupt:
    push esi
    push edi
    sub esp, 0x2c
    mov [esp + 0x28], al
    mov esi, edx
    mov edi, ebx
    mov eax, RM_REGISTERS
    xor edx, edx
    mov ebx, 0x32
    call FILL_BYTES
    lea eax, [esp + 0x1c]
    xor edx, edx
    mov ebx, 0xc
    call FILL_BYTES
    mov [RM_EAX], esi
    mov [RM_EBX], edi
    mov [RM_EDX], ecx
    mov eax, [esp + 0x38]
    mov [RM_ECX], eax
    mov eax, [DOS_BUFFER]
    mov edx, [esp + 0x3c]
    sub edx, eax
    mov [RM_ESI], edx
    mov edx, [esp + 0x40]
    sub edx, eax
    mov [RM_REGISTERS], edx
    mov ax, [DOS_SEGMENT]
    mov [RM_DS], ax
    mov [RM_ES], ax
    mov word [esp], 0x300
    mov al, [esp + 0x28]
    mov [esp + 0x4], al
    xor ah, ah
    mov [esp + 0x5], ah
    xor ebx, ebx
    mov [esp + 0x8], bx
    mov edx, ds
    mov eax, RM_REGISTERS
    mov [esp + 0x1c], dx
    mov dword [esp + 0x14], RM_REGISTERS
    mov eax, 0x31
    mov edx, esp
    mov ebx, esp
    lea ecx, [esp + 0x1c]
    call SIMULATE_INTERRUPT
    cld
    mov eax, ds
    mov es, eax
    mov eax, [RM_EAX]
    add esp, 0x2c
    pop edi
    pop esi
    ret word 0xc
