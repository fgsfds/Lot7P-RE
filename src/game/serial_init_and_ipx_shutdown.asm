bits 32

%define COM_NUMBER (MAP_VERSION - 0x654)
%define SERIAL_IRQ (MAP_VERSION - 0x69c)
%define SEND_QUEUE_TAIL (MAP_VERSION - 0x67c)
%define RECEIVE_QUEUE_TAIL (MAP_VERSION - 0x65c)
%define SEND_QUEUE_HEAD (MAP_VERSION - 0x680)
%define RECEIVE_QUEUE_HEAD (MAP_VERSION - 0x660)
%define UART_BASE_PTR (MAP_VERSION - 0x650)
%define SERIAL_BAUD (MAP_VERSION - 0x694)
%define FIFO_DEPTH_PTR (MAP_VERSION - 0x68c)
%define SERIAL_STATUS_PTR (MAP_VERSION - 0x690)
%define SERIAL_STATE (MAP_VERSION - 0x698)
%define RECEIVE_STATE (MAP_VERSION - 0x668)
%define OLD_TIMER_SELECTOR (MAP_VERSION + 0x64)
%define OLD_TIMER_OFFSET (MAP_VERSION + 0x60)

%define BIOS_COM_PORTS 0x400
%define UART_CLOCK 115200
%define INITIALIZE_SERIAL_STATE 0x12c1
%define DISABLE_INTERRUPTS (SET_INTERRUPT_VECTOR - 2)
%define ENABLE_INTERRUPTS (SET_INTERRUPT_VECTOR + 0x2d)

; Configure the selected COM port for serial multiplayer.
initialize_serial:
    push ecx
    push edx
    push edi
    push ebp
    mov edx, [COM_NUMBER]
    cmp edx, 0x1
    jl short .invalid_port
    cmp edx, 0x4
    jng short .prepare_port
.invalid_port:
    mov eax, 0xffffffff
    pop ebp
    pop edi
    pop edx
    pop ecx
    ret
.prepare_port:
    mov eax, edx
    and eax, 0x1
    add eax, 0xb
    mov [SERIAL_IRQ], eax
    call INITIALIZE_SERIAL_STATE
    mov eax, [SEND_QUEUE_TAIL]
    mov word [eax], 0x0
    mov eax, [RECEIVE_QUEUE_TAIL]
    mov word [eax], 0x0
    mov eax, [SEND_QUEUE_HEAD]
    mov word [eax], 0x0
    mov eax, [RECEIVE_QUEUE_HEAD]
    mov word [eax], 0x0

    ; Look up the selected COM port in the BIOS data area.
    mov eax, [COM_NUMBER]
    dec eax
    add eax, eax
    add eax, BIOS_COM_PORTS
    mov edx, [UART_BASE_PTR]
    mov ax, [eax]
    mov [edx], ax
    cmp word [edx], 0x0
    jz short .invalid_port
    mov ecx, [SERIAL_BAUD]
    test ecx, ecx
    jng short .invalid_port
    cmp ecx, UART_CLOCK
    jg short .invalid_port

    ; Program the baud divisor, 8N1 framing, and UART FIFO.
    call DISABLE_INTERRUPTS
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x3
    mov eax, 0x80
    out dx, al
    mov eax, UART_CLOCK
    mov edx, eax
    sar edx, 0x1f
    mov edi, [SERIAL_BAUD]
    idiv edi
    mov ecx, eax
    and eax, 0xff
    mov edx, [UART_BASE_PTR]
    movsx edx, word [edx]
    out dx, al
    sar ecx, 0x8
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    inc edx
    mov eax, ecx
    out dx, al
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x3
    mov eax, 0x3
    out dx, al
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x2
    mov eax, 0x87
    out dx, al
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x2
    in al, dx
    and eax, 0xf8
    cmp eax, 0xc0
    jnz short .disable_fifo
    mov eax, [FIFO_DEPTH_PTR]
    mov byte [eax], 0x10
    jmp short .prepare_drain
.disable_fifo:
    mov eax, [FIFO_DEPTH_PTR]
    mov byte [eax], 0x1
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x2
    xor eax, eax
    out dx, al
.prepare_drain:
    mov ecx, [FIFO_DEPTH_PTR]
    mov cl, [ecx]
    and ecx, 0xff
.drain_fifo:
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x5
    in al, dx
    and eax, 0x1
    test eax, eax
    jng short .enable_uart
    test ecx, ecx
    jng short .enable_uart
    mov eax, [UART_BASE_PTR]
    mov ax, [eax]
    movsx edx, ax
    in al, dx
    dec ecx
    jmp short .drain_fifo
.enable_uart:
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x4
    mov eax, 0xb
    out dx, al
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    inc edx
    xor eax, eax
    out dx, al

    ; Unmask the UART IRQ on the primary interrupt controller.
    mov ecx, [SERIAL_IRQ]
    and ecx, 0x7
    mov eax, 0x1
    shl eax, cl
    mov ecx, eax
    mov eax, 0xff
    sub eax, ecx
    mov ecx, eax
    mov edx, 0x21
    in al, dx
    and eax, ecx
    mov edx, 0x21
    out dx, al

    ; Read pending UART status before enabling receive interrupts.
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x6
    in al, dx
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x5
    in al, dx
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    in al, dx
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    add edx, 0x2
    in al, dx
    mov eax, [UART_BASE_PTR]
    movsx edx, word [eax]
    inc edx
    mov eax, 0x3
    out dx, al
    mov edx, 0x20
    mov eax, edx
    out dx, al
    mov eax, [SERIAL_STATUS_PTR]
    mov byte [eax], 0x0
    xor ebp, ebp
    mov [SERIAL_STATE], ebp
    mov [RECEIVE_STATE], ebp
    call ENABLE_INTERRUPTS
    xor eax, eax
    pop ebp
    pop edi
    pop edx
    pop ecx
    ret

; Close the IPX socket and restore the saved timer vector.
shutdown_ipx:
    push ebx
    push ecx
    push edx
    xor eax, eax
    mov ebx, 0x1
    xor ecx, ecx
    mov edx, 0x4949
    int 0x7a
    call DISABLE_INTERRUPTS
    mov cx, [OLD_TIMER_SELECTOR]
    mov ebx, [OLD_TIMER_OFFSET]
    mov eax, 0x1c
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
    pop edx
    pop ecx
    pop ebx
    ret
