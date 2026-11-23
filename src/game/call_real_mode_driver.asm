bits 32

; Simulate the configured real-mode interrupt and optionally copy its data packet.
; EAX: function, EDX: optional destination for 28 packet bytes. Return low 16 bits of EAX.
; DPMI 0300h uses ES:EDI; INT386X sets ES from SS for the register structure.
call_real_mode_driver:
    push strict dword 0x84
    call CHECK_STACK
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x6c
    mov dword [ebp - 0x10], eax
    mov dword [ebp - 0xc], edx
    mov ebx, 0x32
    xor edx, edx
    lea eax, [ebp - 0x6c]
    call FILL_BYTES
    mov ebx, 0xc
    xor edx, edx
    lea eax, [ebp - 0x1c]
    call FILL_BYTES
    mov ebx, 0x1c
    xor edx, edx
    lea eax, [ebp - 0x38]
    call FILL_BYTES
    call MARK_DRIVER_BUFFER
    mov ax, word [DRIVER_BUFFER_SEGMENT]
    mov word [ebp - 0x4a], ax
    mov dword [ebp - 0x5c], 0
    mov eax, dword [ebp - 0x10]
    mov dword [ebp - 0x50], eax
    mov dword [ebp - 0x54], 0
    mov word [ebp - 0x38], 0x300
    mov al, byte [DRIVER_INTERRUPT]
    mov byte [ebp - 0x34], al
    mov byte [ebp - 0x33], 0
    mov word [ebp - 0x30], 0
    mov ebx, ss
    lea edx, [ebp - 0x6c]
    mov eax, ebx
    mov ebx, edx
    mov edx, eax
    mov eax, ebx
    mov word [ebp - 0x1c], dx
    lea eax, [ebp - 0x6c]
    mov dword [ebp - 0x24], eax
    lea ecx, [ebp - 0x1c]
    lea ebx, [ebp - 0x38]
    lea edx, [ebp - 0x38]
    mov eax, 0x31
    call INT386X
    mov eax, dword [ebp - 0x50]
    and eax, 0xffff
    mov dword [ebp - 4], eax
    cmp dword [ebp - 0xc], 0
    je short .return
    mov edx, 0x1c
    mov eax, dword [ebp - 0xc]
    call COPY_FROM_DRIVER
.return:
    mov eax, dword [ebp - 4]
    mov dword [ebp - 8], eax
    mov eax, dword [ebp - 8]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
