bits 32

%define RECEIVE_PAYLOAD (MAP_VERSION - 0x6d4)
%define RECEIVE_HEADER (MAP_VERSION - 0x6d0)
%define SEND_PAYLOAD (MAP_VERSION - 0x6cc)
%define SEND_HEADER (MAP_VERSION - 0x6c8)
%define TIMER_STUB (MAP_VERSION - 0x6c4)
%define SEND_DESCRIPTOR (MAP_VERSION - 0x6bc)
%define RECEIVE_DESCRIPTOR (MAP_VERSION - 0x6b8)
%define AUX_BUFFER (MAP_VERSION - 0x6b4)
%define AUX_HEADER (MAP_VERSION - 0x6b0)
%define DOS_SEGMENT (MAP_VERSION - 0x6ac)
%define DOS_BUFFER (MAP_VERSION - 0x6a8)
%define SEND_QUEUE_INDEX (MAP_VERSION - 0x67c)
%define RECEIVE_QUEUE_INDEX (MAP_VERSION - 0x65c)
%define OLD_TIMER_OFFSET (MAP_VERSION + 0x60)
%define OLD_TIMER_SELECTOR (MAP_VERSION + 0x64)
%define LOCAL_NODE (MAP_VERSION + 0x10ec)
%define LOCAL_NODE_WORD (MAP_VERSION + 0x10e6)
%define NODE_WORDS (MAP_VERSION - 0x68edc)

; Relative call targets in the original code object.
%define INITIALIZE_NETWORK_STATE 0x1802
%define ALLOCATE_DOS_MEMORY 0xf3f
%define DISABLE_INTERRUPTS (SET_INTERRUPT_VECTOR - 2)
%define ENABLE_INTERRUPTS (SET_INTERRUPT_VECTOR + 0x2d)
%define INITIALIZE_NODE 0xc6c
%define CALL_REAL_MODE_INTERRUPT 0xf7f

; Emit the original repeated stores that construct the real-mode timer stub.
%macro set_stub_byte 2
    mov eax, [TIMER_STUB]
    mov byte [eax + %1], %2
%endmacro

; Detect IPX, prepare DOS buffers, install the timer hook, and post a receive.
initialize_ipx:
    push ebx
    push ecx
    push edx
    push edi
    mov eax, 0x7a00
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx
    int 0x2f
    and eax, 0xff
    cmp eax, 0xff
    jz short .driver_present
    mov eax, 0xffffffff
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.driver_present:
    call INITIALIZE_NETWORK_STATE
    mov eax, 0x5a0
    call ALLOCATE_DOS_MEMORY
    mov [DOS_BUFFER], eax
    test eax, eax
    jnz short .partition_buffer
    push strict dword ALLOC_FAILURE
    call PRINT_ERROR
    add esp, 0x4
.partition_buffer:
    mov eax, [DOS_BUFFER]
    sar eax, 0x4
    mov [DOS_SEGMENT], eax
    mov eax, [DOS_BUFFER]
    mov [RECEIVE_DESCRIPTOR], eax
    add eax, 0x30
    mov [SEND_DESCRIPTOR], eax
    mov eax, [DOS_BUFFER]
    add eax, 0x60
    mov [RECEIVE_HEADER], eax
    mov eax, [DOS_BUFFER]
    add eax, 0x80
    mov [SEND_HEADER], eax
    mov eax, [DOS_BUFFER]
    add eax, 0xa0
    mov [RECEIVE_PAYLOAD], eax
    mov eax, [DOS_BUFFER]
    add eax, 0x2d0
    mov [SEND_PAYLOAD], eax
    mov eax, [DOS_BUFFER]
    add eax, 0x500
    mov [AUX_HEADER], eax
    mov eax, [DOS_BUFFER]
    add eax, 0x510
    mov [AUX_BUFFER], eax
    mov eax, [DOS_BUFFER]
    add eax, 0x560
    mov [TIMER_STUB], eax

    ; Build the real-mode timer stub, including its segment and descriptor offsets.
    mov byte [eax], 0xfb
    set_stub_byte 0x1, 0xcd
    set_stub_byte 0x2, 0x1c
    set_stub_byte 0x3, 0xbb
    set_stub_byte 0x4, 0x4
    set_stub_byte 0x5, 0x0
    set_stub_byte 0x6, 0xbe
    mov dl, [DOS_SEGMENT]
    mov eax, [TIMER_STUB]
    mov [eax + 0x7], dl
    mov eax, [DOS_SEGMENT]
    sar eax, 0x8
    mov dl, al
    mov eax, [TIMER_STUB]
    mov [eax + 0x8], dl
    set_stub_byte 0x9, 0x8e
    set_stub_byte 0xa, 0xc6
    set_stub_byte 0xb, 0xbe
    mov dl, [RECEIVE_DESCRIPTOR]
    sub dl, [DOS_BUFFER]
    mov eax, [TIMER_STUB]
    mov [eax + 0xc], dl
    mov eax, [RECEIVE_DESCRIPTOR]
    sub eax, [DOS_BUFFER]
    sar eax, 0x8
    mov dl, al
    mov eax, [TIMER_STUB]
    mov [eax + 0xd], dl
    set_stub_byte 0xe, 0xcd
    set_stub_byte 0xf, 0x7a
    set_stub_byte 0x10, 0xcb

    ; Save the protected-mode timer vector and install the game handler.
    mov eax, 0x1c
    call GET_INTERRUPT_VECTOR
    mov [OLD_TIMER_SELECTOR], dx
    mov [OLD_TIMER_OFFSET], eax
    call DISABLE_INTERRUPTS
    mov eax, 0x1c
    mov ecx, cs
    mov ebx, TIMER_HANDLER
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
    mov eax, 0xdc00
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx
    int 0x21
    xor ah, ah
    mov [LOCAL_NODE], ax

    ; Open the IPX socket and check the result.
    xor eax, eax
    mov ebx, 0x1
    xor ecx, ecx
    mov edx, 0x4949
    int 0x7a
    mov eax, 0xff
    xor ebx, ebx
    xor ecx, ecx
    mov edx, 0x4949
    int 0x7a
    test al, 0xff
    jz short .socket_ready
    mov eax, 0xfffffffe
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.socket_ready:
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x8], 0x1
    mov eax, [SEND_DESCRIPTOR]
    mov byte [eax + 0x8], 0x0
    mov eax, [SEND_QUEUE_INDEX]
    mov word [eax], 0x0
    mov eax, [RECEIVE_QUEUE_INDEX]
    mov word [eax], 0x0
    movsx eax, word [LOCAL_NODE]
    call INITIALIZE_NODE
    movsx eax, word [LOCAL_NODE]
    db 0x66, 0x8b, 0x04, 0x45  ; mov ax, [eax*2 + NODE_WORDS]
    dd NODE_WORDS
    mov [LOCAL_NODE_WORD], ax
    xor eax, eax
.clear_packet_header:
    movsx edx, ax
    mov ebx, [RECEIVE_HEADER]
    mov byte [edx + ebx], 0x0
    inc eax
    cmp ax, strict word 0x1e
    jl short .clear_packet_header
    xor eax, eax
.clear_receive_descriptor:
    movsx edx, ax
    mov ebx, [RECEIVE_DESCRIPTOR]
    mov byte [edx + ebx], 0x0
    inc eax
    cmp ax, strict word 0x30
    jl short .clear_receive_descriptor

    ; Fill in the receive descriptor and its fragment pointers.
    mov al, [TIMER_STUB]
    mov dl, [DOS_BUFFER]
    sub al, dl
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x4], dl
    mov eax, [TIMER_STUB]
    sub eax, [DOS_BUFFER]
    sar eax, 0x8
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x5], dl
    mov dl, [DOS_SEGMENT]
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x6], dl
    mov eax, [DOS_SEGMENT]
    sar eax, 0x8
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x7], dl
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0xa], 0x49
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0xb], 0x49
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x22], 0x2
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x23], 0x0
    mov dl, [RECEIVE_HEADER]
    sub dl, [DOS_BUFFER]
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x24], dl
    mov eax, [RECEIVE_HEADER]
    sub eax, [DOS_BUFFER]
    sar eax, 0x8
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x25], dl
    mov dl, [DOS_SEGMENT]
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x26], dl
    mov eax, [DOS_SEGMENT]
    sar eax, 0x8
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x27], dl
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x28], 0x1e
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x29], 0x0
    mov dl, [RECEIVE_PAYLOAD]
    sub dl, [DOS_BUFFER]
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x2a], dl
    mov eax, [RECEIVE_PAYLOAD]
    sub eax, [DOS_BUFFER]
    sar eax, 0x8
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x2b], dl
    mov dl, [DOS_SEGMENT]
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x2c], dl
    mov eax, [DOS_SEGMENT]
    sar eax, 0x8
    mov dl, al
    mov eax, [RECEIVE_DESCRIPTOR]
    mov [eax + 0x2d], dl
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x2e], 0x22
    mov eax, [RECEIVE_DESCRIPTOR]
    mov byte [eax + 0x2f], 0x2
    push dword 0x0
    mov edi, [RECEIVE_DESCRIPTOR]
    push edi
    push dword 0x0
    mov eax, 0x7a
    xor edx, edx
    mov ebx, 0x4
    xor ecx, ecx
    call CALL_REAL_MODE_INTERRUPT
    xor eax, eax
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
