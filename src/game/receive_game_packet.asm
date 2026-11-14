bits 32

%define PACKET_OFFSETS (MAP_VERSION - 0xe244c)
%define PACKET_CRC_LOW (MAP_VERSION - 0xe1f2e)
%define PACKET_CRC_HIGH (MAP_VERSION - 0xe1f2d)
%define PACKET_BUFFER (MAP_VERSION - 0xe1f2c)
%define PACKET_PAYLOAD (MAP_VERSION - 0xe1f2b)
%define SERIAL_STATE (MAP_VERSION - 0x698)
%define SERIAL_STATUS_PTR (MAP_VERSION - 0x690)
%define SERIAL_CONTROL_PTR (MAP_VERSION - 0x688)
%define TRANSMIT_HEAD_PTR (MAP_VERSION - 0x680)
%define RECEIVE_HEAD_PTR (MAP_VERSION - 0x67c)
%define TRANSMIT_BUFFER (MAP_VERSION - 0x678)
%define RECEIVE_BUFFER (MAP_VERSION - 0x674)
%define RECEIVE_STATE (MAP_VERSION - 0x668)
%define RECEIVE_TAIL_PTR (MAP_VERSION - 0x65c)
%define UART_BASE_PTR (MAP_VERSION - 0x650)
%define PACKET_INDEX (MAP_VERSION - 0x640)
%define NETWORK_MODE (MAP_VERSION + 0x1092)
%define LOCAL_NODE (MAP_VERSION + 0x10ec)

%define SHOW_STATUS 0x23ea
%define ENABLE_INTERRUPTS (DISABLE_INTERRUPTS + 0x2f)
%define PACKET_CHECKSUM 0x45f
%define HANDLE_CONTROL_PACKET 0x6cd
%define RETURN_PACKET (-0xf178)

; Read a complete game packet from the selected serial or IPX receive ring.
receive_game_packet:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x4
    mov ebp, eax
    mov esi, edx
    mov ah, [NETWORK_MODE]
    test ah, ah
    jnz short .select_transport
    xor al, al
    jmp near .return
.select_transport:
    cmp ah, 0x5
    jnc near .check_ipx_mode
    cmp word [LOCAL_NODE], 0x0
    jnz short .remote_node_zero
    mov word [ebp + 0x0], 0x1
    jmp short .poll_serial
.remote_node_zero:
    mov word [ebp + 0x0], 0x0
.poll_serial:
    mov eax, [RECEIVE_HEAD_PTR]
    mov edx, [RECEIVE_TAIL_PTR]
    mov bx, [eax]
    cmp bx, [edx]
    jz near .no_packet
    movsx edx, word [eax]
    mov ebx, [RECEIVE_BUFFER]
    xor ecx, ecx
    mov cl, [edx + ebx]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    cmp cx, 0x7e
    jz near .decode_serial_packet
    cmp cx, 0x81
    jnz short .check_serial_byte
    inc dword [SERIAL_STATE]
    jmp near .advance_serial_head
.check_serial_byte:
    cmp dword [SERIAL_STATE], 0x0
    jng near .store_serial_byte
    cmp cx, 0x40
    jnz short .check_escaped_delimiter
    mov eax, [PACKET_INDEX]
    mov byte [eax + PACKET_BUFFER], 0x81
.store_escaped_byte:
    inc eax
    mov [PACKET_INDEX], eax
    jmp near .reset_serial_packet
.check_escaped_delimiter:
    cmp cx, 0x41
    jnz short .handle_serial_control
    mov eax, [PACKET_INDEX]
    mov byte [eax + PACKET_BUFFER], 0x7e
    jmp short .store_escaped_byte
.handle_serial_control:
    cmp cx, 0x40
    jnl near .reset_serial_packet
    mov eax, SERIAL_ERROR_MESSAGE
    mov edx, 0x1000
    mov ebx, 0x7f
    call SHOW_STATUS
    movsx eax, cx
    mov cx, [eax*4 + PACKET_OFFSETS]
    add ecx, 0xffe
    and ch, 0xf
    movsx eax, cx
    mov edx, [TRANSMIT_BUFFER]
    mov byte [edx + eax], 0x81
    mov edx, [TRANSMIT_BUFFER]
    mov byte [edx + eax + 0x1], 0x7e
    call DISABLE_INTERRUPTS
    mov eax, [TRANSMIT_HEAD_PTR]
    mov [eax], cx
    mov eax, [UART_BASE_PTR]
    movsx eax, word [eax]
    add eax, 0x5
    call READ_PORT
    and eax, 0x40
    test eax, eax
    jna short .resume_interrupts
    mov eax, [TRANSMIT_HEAD_PTR]
    movsx edx, word [eax]
    mov eax, [TRANSMIT_BUFFER]
    mov bl, [edx + eax]
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    xor eax, eax
    mov al, bl
    out dx, al
    mov eax, [TRANSMIT_HEAD_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
.resume_interrupts:
    call ENABLE_INTERRUPTS
.reset_serial_packet:
    dec dword [SERIAL_STATE]
    jmp short .advance_serial_head
.store_serial_byte:
    mov eax, [PACKET_INDEX]
    mov [eax + PACKET_BUFFER], cl
    inc eax
    mov [PACKET_INDEX], eax
.advance_serial_head:
    cmp dword [PACKET_INDEX], 0x1ff
    jng near .poll_serial
    mov dword [PACKET_INDEX], 0x1ff
    jmp near .poll_serial
.decode_serial_packet:
    cmp dword [SERIAL_STATE], 0x0
    jng short .check_serial_payload
    xor ebx, ebx
    mov [PACKET_INDEX], ebx
    mov [SERIAL_STATE], ebx
    mov [RECEIVE_STATE], ebx
    mov eax, [SERIAL_STATUS_PTR]
    cmp byte [eax], 0x2
    jnz near .poll_serial
    mov byte [eax], 0x0
    jmp near .poll_serial
.check_serial_payload:
    xor ebx, ebx
    mov di, [PACKET_INDEX]
    sub edi, 0x3
    xor edx, edx
    mov dl, [PACKET_BUFFER]
    sar edx, 0x2
    mov eax, [SERIAL_CONTROL_PTR]
    mov al, [eax]
    and eax, 0xff
    cmp edx, eax
    jz short .read_serial_length
    mov ebx, 0x1
.read_serial_length:
    mov al, [PACKET_BUFFER]
    and al, 0x3
    xor edx, edx
    mov dl, al
    mov eax, edi
    xor ah, ah
    and al, 0x3
    cwde
    cmp edx, eax
    jz short .begin_serial_copy
    mov ebx, 0x1
.begin_serial_copy:
    xor ecx, ecx
    jmp short .check_serial_copy
.copy_serial_payload:
    movsx eax, cx
    lea edx, [esi + eax]
    mov al, [eax + PACKET_PAYLOAD]
    mov [edx], al
    inc ecx
.check_serial_copy:
    cmp cx, di
    jl short .copy_serial_payload
    mov eax, [PACKET_INDEX]
    xor edx, edx
    mov dl, [eax + PACKET_CRC_HIGH]
    shl edx, 0x8
    mov al, [eax + PACKET_CRC_LOW]
    and eax, 0xff
    add eax, edx
    mov [esp], eax
    movsx edx, di
    mov eax, esi
    call PACKET_CHECKSUM
    cmp eax, [esp]
    jz short .check_serial_sequence
    mov ebx, 0x1
.check_serial_sequence:
    xor ecx, ecx
    mov [PACKET_INDEX], ecx
    cmp bx, 0x1
    jnz short .advance_serial_sequence
    mov eax, [SERIAL_STATUS_PTR]
    cmp byte [eax], 0x0
    jnz near .poll_serial
    cmp dword [RECEIVE_STATE], 0x0
    jnz near .poll_serial
    mov eax, SERIAL_ERROR_MESSAGE
    mov edx, 0x1000
    mov ebx, 0xff
    call SHOW_STATUS
    mov eax, [SERIAL_STATUS_PTR]
    mov byte [eax], 0x2
    mov dword [RECEIVE_STATE], 0x1
    jmp near .poll_serial
.advance_serial_sequence:
    mov eax, [SERIAL_CONTROL_PTR]
    mov dl, [eax]
    inc dl
    and dl, 0x3f
    mov [eax], dl
.check_control_payload:
    test di, di
    jng short .return_payload
    cmp byte [esi], 0xc8
    jc short .return_payload
    movsx ebx, word [ebp + 0x0]
    movsx eax, di
    mov edx, esi
    call HANDLE_CONTROL_PACKET
.return_payload:
    mov eax, edi
    jmp near .return
.check_ipx_mode:
    jc near .no_packet
.poll_ipx:
    mov eax, [RECEIVE_HEAD_PTR]
    mov edx, [RECEIVE_TAIL_PTR]
    mov bx, [eax]
    cmp bx, [edx]
    jz near .no_packet
    movsx ebx, word [eax]
    mov edx, [RECEIVE_BUFFER]
    movzx di, byte [edx + ebx]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    movsx edx, word [eax]
    mov ebx, [RECEIVE_BUFFER]
    mov dl, [edx + ebx]
    xor dh, dh
    shl edx, 0x8
    add edi, edx
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    movsx eax, word [eax]
    mov edx, ebx
    mov al, [edx + eax]
    xor ah, ah
    mov [ebp + 0x0], ax
    mov eax, [RECEIVE_HEAD_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    dec edi
    movsx ebx, word [eax]
    mov edx, [RECEIVE_BUFFER]
    xor ecx, ecx
    mov cl, [edx + ebx]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    dec edi
    movsx edx, word [eax]
    mov ebx, [RECEIVE_BUFFER]
    cmp byte [edx + ebx], 0xfd
    jz short .check_ipx_sequence
    movsx eax, word [eax]
    cmp byte [ebx + eax], 0xfe
    jnz short .check_ipx_sender
.check_ipx_sequence:
    mov eax, [SERIAL_CONTROL_PTR]
    mov [eax], cl
.check_ipx_sender:
    mov eax, [SERIAL_CONTROL_PTR]
    mov al, [eax]
    xor ah, ah
    mov ax, [ebp + 0x0]
    cmp ax, [LOCAL_NODE]
    jz short .skip_ipx_packet
    mov eax, [SERIAL_CONTROL_PTR]
    mov dl, [eax]
    inc dl
    and dl, 0x3f
    mov [eax], dl
    xor ecx, ecx
    jmp short .check_ipx_copy
.copy_ipx_payload:
    mov eax, [RECEIVE_HEAD_PTR]
    movsx edx, word [eax]
    mov eax, [RECEIVE_BUFFER]
    add edx, eax
    movsx eax, cx
    mov dl, [edx]
    mov [esi + eax], dl
    mov eax, [RECEIVE_HEAD_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    inc ecx
.check_ipx_copy:
    cmp cx, di
    jl short .copy_ipx_payload
    jmp near .check_control_payload
.skip_ipx_packet:
    mov eax, [RECEIVE_HEAD_PTR]
    mov dx, [eax]
    add edx, edi
    and dh, 0xf
    mov [eax], dx
    jmp near .poll_ipx
.no_packet:
    xor eax, eax
.return:
    add esp, 0x4
    jmp near RETURN_PACKET
