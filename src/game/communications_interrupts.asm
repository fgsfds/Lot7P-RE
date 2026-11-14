bits 32

%define LAST_RECEIVE_TICK_PTR (MAP_VERSION + 0x14)
%define CURRENT_TICK (MAP_VERSION + 0x44)
%define RECEIVE_HEADER (MAP_VERSION - 0x6d0)
%define RECEIVE_LENGTH (MAP_VERSION - 0x658)
%define RECEIVE_TAIL_PTR (MAP_VERSION - 0x65c)
%define RECEIVE_BUFFER (MAP_VERSION - 0x674)
%define RECEIVE_COPY_INDEX (MAP_VERSION - 0x6c0)
%define RECEIVE_PAYLOAD (MAP_VERSION - 0x6d4)
%define UART_BASE_PTR (MAP_VERSION - 0x650)
%define UART_INTERRUPT_REASON (MAP_VERSION - 0x664)
%define FIFO_DEPTH_PTR (MAP_VERSION - 0x68c)
%define TRANSMIT_BUDGET (MAP_VERSION - 0x684)
%define SERIAL_STATUS_PTR (MAP_VERSION - 0x690)
%define SERIAL_CONTROL_BYTE_PTR (MAP_VERSION - 0x688)
%define TRANSMIT_HEAD_PTR (MAP_VERSION - 0x680)
%define TRANSMIT_TAIL_PTR (MAP_VERSION - 0x660)
%define TRANSMIT_BUFFER (MAP_VERSION - 0x678)
%define SERIAL_TICK_PTR (MAP_VERSION + 0x18)

%macro interrupt_entry 0
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call RESTORE_DS
%endmacro

; Copy the received IPX payload and its length into the receive ring.
ipx_receive_interrupt:
    interrupt_entry
    mov eax, [LAST_RECEIVE_TICK_PTR]
    mov edx, [CURRENT_TICK]
    mov [eax], edx

    ; Decode the big-endian IPX length and strip the 30-byte header.
    mov eax, [RECEIVE_HEADER]
    xor edx, edx
    mov dl, [eax + 0x2]
    movsx edx, dx
    shl edx, 0x8
    mov al, [eax + 0x3]
    xor ah, ah
    cwde
    add edx, eax
    sub edx, 0x1e
    mov [RECEIVE_LENGTH], edx

    ; Prefix the local ring entry with its little-endian payload length.
    mov bl, [RECEIVE_LENGTH]
    mov edx, [RECEIVE_TAIL_PTR]
    movsx edx, word [edx]
    and edx, 0xfff
    mov eax, [RECEIVE_BUFFER]
    mov [edx + eax], bl
    mov eax, [RECEIVE_LENGTH]
    sar eax, 0x8
    and eax, 0xff
    mov bl, al
    mov edx, [RECEIVE_TAIL_PTR]
    movsx edx, word [edx]
    inc edx
    and edx, 0xfff
    mov eax, [RECEIVE_BUFFER]
    mov [edx + eax], bl
    xor edx, edx
    mov [RECEIVE_COPY_INDEX], edx
    jmp short .check_payload_length
.copy_payload_byte:
    mov edx, [RECEIVE_PAYLOAD]
    add edx, eax
    mov ebx, [RECEIVE_TAIL_PTR]
    movsx ebx, word [ebx]
    add ebx, eax
    add ebx, 0x2
    and ebx, 0xfff
    mov eax, [RECEIVE_BUFFER]
    mov dl, [edx]
    mov [ebx + eax], dl
    inc dword [RECEIVE_COPY_INDEX]
.check_payload_length:
    mov eax, [RECEIVE_COPY_INDEX]
    cmp eax, [RECEIVE_LENGTH]
    jl short .copy_payload_byte
    mov eax, [RECEIVE_TAIL_PTR]
    mov dx, [eax]
    add dx, [RECEIVE_LENGTH]
    add edx, 0x2
    and dh, 0xf
    mov [eax], dx
    jmp near interrupt_return

; Service UART transmit and receive interrupts.
serial_interrupt:
    interrupt_entry
.read_interrupt_reason:
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x2
    in al, dx
    and eax, 0x7
    mov [UART_INTERRUPT_REASON], eax
    cmp eax, 0x2
    jnz near .check_receive_reason

    ; Limit the transmit burst to the detected FIFO depth.
    mov eax, [FIFO_DEPTH_PTR]
    mov al, [eax]
    and eax, 0xff
    mov [TRANSMIT_BUDGET], eax
.check_transmit_budget:
    mov ecx, [TRANSMIT_BUDGET]
    test ecx, ecx
    jng near .check_pending_interrupt
    mov eax, [SERIAL_STATUS_PTR]
    lea esi, [ecx-0x1]
    mov [TRANSMIT_BUDGET], esi
    cmp byte [eax], 0x0
    jna short .send_buffered_byte
    cmp byte [eax], 0x2
    jnz short .check_control_byte
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    mov eax, 0x81
    out dx, al
.check_control_byte:
    mov eax, [SERIAL_STATUS_PTR]
    cmp byte [eax], 0x1
    jnz short .advance_control
    mov eax, [SERIAL_CONTROL_BYTE_PTR]
    mov bl, [eax]
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    xor eax, eax
    mov al, bl
    out dx, al
.advance_control:
    mov eax, [SERIAL_STATUS_PTR]
    mov dl, [eax]
    dec dl
    mov [eax], dl
    jmp short .check_transmit_budget
.send_buffered_byte:
    mov eax, [TRANSMIT_HEAD_PTR]
    mov edx, [TRANSMIT_TAIL_PTR]
    mov bx, [eax]
    cmp bx, [edx]
    jz near .check_pending_interrupt
    movsx edx, word [eax]
    mov eax, [TRANSMIT_BUFFER]
    xor ebx, ebx
    mov bl, [edx + eax]
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    mov eax, ebx
    out dx, al
    mov eax, [TRANSMIT_HEAD_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    jmp near .check_transmit_budget

    ; Drain UART receive bytes and update the timestamp at a delimiter.
.check_receive_reason:
    cmp eax, 0x4
    jnz short .check_pending_interrupt
.receive_byte:
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    in al, dx
    mov edx, [RECEIVE_TAIL_PTR]
    movsx edx, word [edx]
    mov ebx, [RECEIVE_BUFFER]
    mov [edx + ebx], al
    mov eax, [RECEIVE_TAIL_PTR]
    movsx eax, word [eax]
    mov edx, [RECEIVE_BUFFER]
    cmp byte [edx + eax], 0x7e
    jnz short .advance_receive_tail
    mov eax, [SERIAL_TICK_PTR]
    mov edx, [LAST_RECEIVE_TICK_PTR]
    mov eax, [eax]
    mov [edx], eax
.advance_receive_tail:
    mov eax, [RECEIVE_TAIL_PTR]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    mov eax, [FIFO_DEPTH_PTR]
    cmp byte [eax], 0x10
    jnz short .check_pending_interrupt
    mov eax, [UART_BASE_PTR]
    movsx eax, word [eax]
    add eax, 0x5
    call READ_PORT
    and eax, 0x1
    test eax, eax
    ja short .receive_byte
.check_pending_interrupt:
    test byte [UART_INTERRUPT_REASON], 0x1
    jz near .read_interrupt_reason
    mov edx, 0x20
    mov eax, edx
    out dx, al
interrupt_return:
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
