bits 32

%define NETWORK_MODE (MAP_VERSION + 0x1092)
%define PACKET_SEQUENCE (MAP_VERSION - 0x64c)
%define SERIAL_TAIL_PTR (MAP_VERSION - 0x660)
%define PACKET_OFFSETS (MAP_VERSION - 0xe244c)
%define SERIAL_OUTPUT (MAP_VERSION - 0x678)
%define UART_BASE_PTR (MAP_VERSION - 0x650)
%define SERIAL_HEAD_PTR (MAP_VERSION - 0x680)
%define SEND_DESCRIPTOR (MAP_VERSION - 0x6bc)
%define SEND_PAYLOAD (MAP_VERSION - 0x6cc)
%define LOCAL_NODE (MAP_VERSION + 0x10ec)

%define QUEUE_SERIAL_BYTE (-0x6c7)
%define PACKET_CHECKSUM 0x5fb
%define SEND_IPX (-0x930)
%define ENABLE_INTERRUPTS (DISABLE_INTERRUPTS + 0x2f)

; Frame outgoing game packets for the selected serial or IPX transport.
send_game_packet:
    push ecx
    push esi
    sub esp, 0x4
    mov ecx, eax
    mov esi, edx
    mov [esp], bx
    cmp byte [NETWORK_MODE], 0x0
    jna near .return
    cmp byte [edx], 0xfd
    jz short .reset_sequence
    cmp byte [esi], 0xfe
    jnz short .select_transport
.reset_sequence:
    xor edx, edx
    mov [PACKET_SEQUENCE], edx
.select_transport:
    mov bl, [NETWORK_MODE]
    cmp bl, 0x5
    jnc near .check_ipx_mode
    mov eax, [SERIAL_TAIL_PTR]
    movsx edx, word [eax]
    mov eax, [PACKET_SEQUENCE]
    shl eax, 0x2
    mov [eax + PACKET_OFFSETS], edx
    mov al, [esp]
    and al, 0x3
    mov ah, [PACKET_SEQUENCE]
    shl ah, 0x2
    add al, ah
    and eax, 0xff
    call QUEUE_SERIAL_BYTE
    xor ebx, ebx
    movsx edx, word [esp]
    jmp short .check_payload_length
.queue_payload_byte:
    lea eax, [esi + ebx]
    mov al, [eax]
    and eax, 0xff
    call QUEUE_SERIAL_BYTE
    inc ebx
.check_payload_length:
    cmp ebx, edx
    jl short .queue_payload_byte
    mov eax, esi
    call PACKET_CHECKSUM
    mov edx, eax
    xor eax, eax
    mov al, dl
    call QUEUE_SERIAL_BYTE
    sar edx, 0x8
    xor eax, eax
    mov al, dl
    call QUEUE_SERIAL_BYTE
    mov eax, [SERIAL_TAIL_PTR]
    movsx eax, word [eax]
    mov edx, [SERIAL_OUTPUT]
    mov byte [edx + eax], 0x7e
    mov eax, [SERIAL_TAIL_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    call DISABLE_INTERRUPTS
    mov eax, [UART_BASE_PTR]
    movsx eax, word [eax]
    add eax, 0x5
    call READ_PORT
    and eax, 0x40
    test eax, eax
    jna short .enable_interrupts
    mov eax, [SERIAL_HEAD_PTR]
    mov edx, [SERIAL_TAIL_PTR]
    mov bx, [eax]
    cmp bx, [edx]
    jz short .enable_interrupts
    movsx eax, word [eax]
    mov edx, [SERIAL_OUTPUT]
    mov bl, [edx + eax]
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    xor eax, eax
    mov al, bl
    out dx, al
    mov eax, [SERIAL_HEAD_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
.enable_interrupts:
    call ENABLE_INTERRUPTS
    jmp short .advance_sequence
.check_ipx_mode:
    jc short .advance_sequence
    mov ebx, 0x40000
    mov eax, [SEND_DESCRIPTOR]
    jmp short .check_descriptor
.decrement_timeout:
    dec ebx
    test ebx, ebx
    jng short .write_ipx_header
.check_descriptor:
    cmp byte [eax + 0x8], 0x0
    jnz short .decrement_timeout
.write_ipx_header:
    mov eax, [SEND_PAYLOAD]
    mov dl, [LOCAL_NODE]
    mov [eax], dl
    mov eax, [SEND_PAYLOAD]
    mov dl, [PACKET_SEQUENCE]
    mov [eax + 0x1], dl
    xor ebx, ebx
    jmp short .check_copy_length
.copy_payload_byte:
    mov edx, [SEND_PAYLOAD]
    mov al, [esi + ebx]
    mov [edx + ebx + 0x2], al
    inc ebx
.check_copy_length:
    movsx eax, word [esp]
    cmp ebx, eax
    jl short .copy_payload_byte
    mov eax, [esp]
    add eax, strict dword 0x2
    movsx edx, ax
    movsx eax, cx
    call SEND_IPX
.advance_sequence:
    mov eax, [PACKET_SEQUENCE]
    inc eax
    and eax, 0x3f
    mov [PACKET_SEQUENCE], eax
.return:
    add esp, 0x4
    pop esi
    pop ecx
    ret
