bits 32

%define NODE_WORDS (MAP_VERSION - 0x68edc)
%define NODE_ADDRESSES (MAP_VERSION - 0xe256c)
%define NETWORK_ADDRESSES (MAP_VERSION - 0xe250c)
%define SEND_PAYLOAD (MAP_VERSION - 0x6cc)
%define SEND_HEADER (MAP_VERSION - 0x6c8)
%define SEND_DESCRIPTOR (MAP_VERSION - 0x6bc)
%define DOS_SEGMENT (MAP_VERSION - 0x6ac)
%define DOS_BUFFER (MAP_VERSION - 0x6a8)
%define SERIAL_BUFFER (MAP_VERSION - 0x678)
%define SERIAL_TAIL (MAP_VERSION - 0x660)

%define CALL_REAL_MODE_INTERRUPT 0x865

; Prepare the two-fragment IPX send descriptor and invoke the DOS driver.
send_ipx:
    push ebx
    push ecx
    sub esp, 0x4
    mov ecx, eax
    mov [esp], dx
    mov eax, 0x7fff
    mov edx, [SEND_DESCRIPTOR]
.wait_descriptor:
    cmp byte [edx + 0x8], 0x0
    jz short .begin_packet
    test ax, ax
    jng short .begin_packet
    dec eax
    jmp short .wait_descriptor
.begin_packet:
    xor eax, eax
.clear_header:
    movsx ebx, ax
    mov edx, [SEND_HEADER]
    mov byte [edx + ebx], 0x0
    inc eax
    cmp ax, strict word 0x1e
    jl short .clear_header
    xor eax, eax
.clear_descriptor:
    movsx ebx, ax
    mov edx, [SEND_DESCRIPTOR]
    mov byte [edx + ebx], 0x0
    inc eax
    cmp ax, strict word 0x30
    jl short .clear_descriptor
    mov eax, [SEND_HEADER]
    mov byte [eax + 0x5], 0x4
    movsx eax, cx
    cmp eax, 0xffffffffffffffff
    jnz short .addressed_header
    mov eax, [SEND_HEADER]
    add eax, 0x6
    mov edx, NETWORK_ADDRESSES
    mov ebx, 0x4
    call COPY_BYTES
    mov eax, [SEND_HEADER]
    mov byte [eax + 0xa], 0xff
    mov eax, [SEND_HEADER]
    mov byte [eax + 0xb], 0xff
    mov edx, [SEND_HEADER]
    mov byte [edx + 0xc], 0xff
    mov eax, [SEND_HEADER]
    mov byte [eax + 0xd], 0xff
    mov eax, [SEND_HEADER]
    mov byte [eax + 0xe], 0xff
    mov eax, [SEND_HEADER]
    mov byte [eax + 0xf], 0xff
    mov edx, [SEND_HEADER]
    mov byte [edx + 0x10], 0x49
    mov edx, [SEND_HEADER]
    mov byte [edx + 0x11], 0x49
    jmp short .set_socket
.addressed_header:
    db 0x0f, 0xbf, 0x1c, 0x45  ; movsx ebx, word [eax*2 + NODE_WORDS]
    dd NODE_WORDS
    mov edx, ebx
    shl edx, 0x2
    sub edx, ebx
    shl edx, 0x2
    add edx, NETWORK_ADDRESSES
    mov eax, [SEND_HEADER]
    add eax, 0x6
    mov ebx, 0xc
    call COPY_BYTES
.set_socket:
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0xa], 0x49
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0xb], 0x49
    movsx edx, cx
    cmp edx, 0xffffffffffffffff
    jnz short .addressed_descriptor
    mov edx, [SEND_DESCRIPTOR]
    mov byte [edx + 0x1c], 0xff
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0x1d], 0xff
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0x1e], 0xff
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0x1f], 0xff
    mov edx, [SEND_DESCRIPTOR]
    mov byte [edx + 0x20], 0xff
    mov edx, [SEND_DESCRIPTOR]
    mov byte [edx + 0x21], 0xff
    jmp short .set_fragments
.addressed_descriptor:
    db 0x0f, 0xbf, 0x1c, 0x55  ; movsx ebx, word [edx*2 + NODE_WORDS]
    dd NODE_WORDS
    mov edx, ebx
    shl edx, 0x2
    sub edx, ebx
    add edx, edx
    add edx, NODE_ADDRESSES
    mov eax, [SEND_DESCRIPTOR]
    add eax, 0x1c
    mov ebx, 0x6
    call COPY_BYTES
.set_fragments:
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0x22], 0x2
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0x23], 0x0
    mov al, [SEND_HEADER]
    sub al, [DOS_BUFFER]
    mov edx, [SEND_DESCRIPTOR]
    mov [edx + 0x24], al
    mov eax, [SEND_HEADER]
    sub eax, [DOS_BUFFER]
    sar eax, 0x8
    mov edx, [SEND_DESCRIPTOR]
    mov [edx + 0x25], al
    mov al, [DOS_SEGMENT]
    mov edx, [SEND_DESCRIPTOR]
    mov [edx + 0x26], al
    mov eax, [DOS_SEGMENT]
    sar eax, 0x8
    mov dl, al
    mov eax, [SEND_DESCRIPTOR]
    mov [eax + 0x27], dl
    mov edx, [SEND_DESCRIPTOR]
    mov byte [edx + 0x28], 0x1e
    mov edx, [SEND_DESCRIPTOR]
    mov byte [edx + 0x29], 0x0
    mov al, [SEND_PAYLOAD]
    sub al, [DOS_BUFFER]
    mov edx, [SEND_DESCRIPTOR]
    mov [edx + 0x2a], al
    mov eax, [SEND_PAYLOAD]
    sub eax, [DOS_BUFFER]
    sar eax, 0x8
    mov edx, [SEND_DESCRIPTOR]
    mov [edx + 0x2b], al
    mov al, [DOS_SEGMENT]
    mov edx, [SEND_DESCRIPTOR]
    mov [edx + 0x2c], al
    mov eax, [DOS_SEGMENT]
    sar eax, 0x8
    mov dl, al
    mov eax, [SEND_DESCRIPTOR]
    mov [eax + 0x2d], dl
    mov dl, [esp]
    mov eax, [SEND_DESCRIPTOR]
    mov [eax + 0x2e], dl
    movsx eax, word [esp]
    sar eax, 0x8
    mov dl, al
    mov eax, [SEND_DESCRIPTOR]
    mov [eax + 0x2f], dl
    push dword 0x0
    mov ecx, [SEND_DESCRIPTOR]
    push ecx
    push dword 0x0
    mov eax, 0x7a
    xor edx, edx
    mov ebx, 0x3
    xor ecx, ecx
    call CALL_REAL_MODE_INTERRUPT
    add esp, 0x4
    pop ecx
    pop ebx
    ret

; Escape reserved serial bytes and append to the 4 KiB output ring.
queue_serial_byte:
    push ebx
    push edx
    mov bl, al
    cmp al, 0x81
    jnz short .check_second_escape
    mov eax, [SERIAL_TAIL]
    movsx edx, word [eax]
    mov eax, [SERIAL_BUFFER]
    mov [edx + eax], bl
    mov eax, [SERIAL_TAIL]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    movsx eax, word [eax]
    mov edx, [SERIAL_BUFFER]
    mov byte [edx + eax], 0x40
    jmp short .advance_tail
.check_second_escape:
    cmp al, 0x7e
    jnz short .queue_literal
    mov eax, [SERIAL_TAIL]
    movsx eax, word [eax]
    mov edx, [SERIAL_BUFFER]
    mov byte [edx + eax], 0x81
    mov eax, [SERIAL_TAIL]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    movsx edx, word [eax]
    mov eax, [SERIAL_BUFFER]
    mov byte [edx + eax], 0x41
    jmp short .advance_tail
.queue_literal:
    mov eax, [SERIAL_TAIL]
    movsx edx, word [eax]
    mov eax, [SERIAL_BUFFER]
    mov [edx + eax], bl
.advance_tail:
    mov eax, [SERIAL_TAIL]
    mov dx, [eax]
    inc edx
    and dh, 0xf
    mov [eax], dx
    xor eax, eax
    pop edx
    pop ebx
    ret
