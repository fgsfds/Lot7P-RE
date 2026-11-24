bits 32

; Program the DMA controller from EAX channel, EDX address, and EBX byte count.
dma_program_transfer:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov ecx, eax
    mov esi, ebx
    call DMA_VALIDATE_CHANNEL
    mov edi, eax
    test eax, eax
    jne near .done
    mov ebx, ecx
    and ecx, 3
    shl ebx, 5
    mov dword [esp + 0xc], ecx
    mov ecx, edx
    add ebx, strict dword DMA_CHANNELS
    sar ecx, 0x10
    mov ebp, dword [ebx + 4]
    and ecx, strict dword 0xff
    cmp ebp, 1
    jne short .byte_channel
    mov eax, edx
    mov dword [esp + 8], ecx
    sar eax, 9
    sar edx, 1
    lea ecx, [esi + ebp]
    and eax, strict dword 0xff
    and edx, strict dword 0xff
    sar ecx, 1
    mov dword [esp + 4], eax
    mov dword [esp], edx
    sub ecx, ebp
    jmp short .program_ports
.byte_channel:
    mov eax, edx
    mov dword [esp + 8], ecx
    sar eax, 8
    and edx, strict dword 0xff
    lea ecx, [esi - 1]
    and eax, strict dword 0xff
    mov dword [esp], edx
    mov dword [esp + 4], eax
.program_ports:
    mov eax, dword [esp + 0xc]
    mov edx, dword [ebx + 8]
    or al, 4
    out dx, al
    mov edx, dword [ebx + 0x10]
    xor al, al
    out dx, al
    mov eax, dword [esp + 0xc]
    mov edx, dword [ebx + 0xc]
    or al, 0x58
    out dx, al
    mov al, byte [esp]
    mov edx, dword [ebx + 0x18]
    out dx, al
    mov al, byte [esp + 4]
    mov edx, dword [ebx + 0x18]
    out dx, al
    mov al, byte [esp + 8]
    mov edx, dword [ebx + 0x14]
    out dx, al
    mov al, cl
    mov edx, dword [ebx + 0x1c]
    out dx, al
    mov eax, ecx
    mov edx, dword [ebx + 0x1c]
    sar eax, 8
    out dx, al
    mov al, byte [esp + 0xc]
    mov edx, dword [ebx + 8]
    out dx, al
.done:
    mov eax, edi
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
    lea eax, [byte eax + 0]
