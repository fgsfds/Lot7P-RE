bits 32

%define SEND_QUEUE_HEAD (MAP_VERSION - 0x680)
%define SEND_QUEUE_TAIL_PTR (MAP_VERSION - 0x660)
%define SERIAL_STOP_FLAG (MAP_VERSION - 0x507b8)
%define UART_BASE_PTR (MAP_VERSION - 0x650)
%define SERIAL_STATUS_PTR (MAP_VERSION - 0x690)
%define SERIAL_CONTROL_BYTE_PTR (MAP_VERSION - 0x688)
%define SEND_QUEUE_BUFFER (MAP_VERSION - 0x678)
%define SERIAL_IRQ (MAP_VERSION - 0x69c)

%define DISABLE_INTERRUPTS (SET_INTERRUPT_VECTOR - 2)
%define ENABLE_INTERRUPTS (SET_INTERRUPT_VECTOR + 0x2d)
%define RESTORE_SERIAL_STATE 0x117d

; Drain pending output, disable UART interrupts, and restore serial state.
shutdown_serial:
    push ebx
    push ecx
    push edx
.drain_queue:
    mov ebx, [SEND_QUEUE_HEAD]
    mov eax, [SEND_QUEUE_TAIL_PTR]
    mov bx, [ebx]
    cmp bx, [eax]
    jz near .disable_uart
    cmp byte [SERIAL_STOP_FLAG], 0x0
    jnz near .disable_uart
    mov eax, [UART_BASE_PTR]
    movsx eax, word [eax]
    add eax, 0x5
    call READ_PORT
    and eax, 0x40
    test eax, eax
    jna short .drain_queue
    mov eax, [SERIAL_STATUS_PTR]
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
    mov bl, [eax]
    dec bl
    mov [eax], bl
    jmp near .drain_queue
.send_buffered_byte:
    mov eax, [SEND_QUEUE_HEAD]
    movsx ebx, word [eax]
    mov eax, [SEND_QUEUE_BUFFER]
    add eax, ebx
    xor ebx, ebx
    mov bl, [eax]
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    mov eax, ebx
    out dx, al
    mov eax, [SEND_QUEUE_HEAD]
    mov bx, [eax]
    inc ebx
    and bh, 0xf
    mov [eax], bx
    jmp near .drain_queue
.disable_uart:
    call DISABLE_INTERRUPTS
    mov ecx, [SERIAL_IRQ]
    and ecx, 0x7
    mov ebx, 0x1
    shl ebx, cl
    mov edx, 0x21
    in al, dx
    or eax, ebx
    mov edx, 0x21
    out dx, al
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    inc edx
    xor eax, eax
    out dx, al
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x4
    xor eax, eax
    out dx, al
    call ENABLE_INTERRUPTS
    call RESTORE_SERIAL_STATE
    pop edx
    pop ecx
    pop ebx
    ret
