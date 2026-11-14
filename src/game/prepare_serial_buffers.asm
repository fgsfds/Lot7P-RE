bits 32

%define ALLOCATE_DOS_MEMORY (-0x8c3)
%define RETURN_EAX_ECX_EDX_EBX (-0x5814)
%define RECEIVE_BUFFER (MAP_VERSION - 0x674)
%define TRANSMIT_BUFFER (MAP_VERSION - 0x678)
%define LAST_RECEIVE_TICK_PTR (MAP_VERSION + 0x14)
%define SERIAL_TICK_PTR (MAP_VERSION + 0x18)
%define CURRENT_TICK (MAP_VERSION + 0x44)

; Map conventional-memory fields to the protected-mode globals.
%macro buffer_pointer 2
    lea eax, [ecx + %1]
    mov [%2], eax
%endmacro

prepare_serial_buffers:
    push ebx
    push ecx
    push edx
    mov eax, 0x2180
    call ALLOCATE_DOS_MEMORY
    mov ecx, eax
    test eax, eax
    jne .partition
    push strict dword ALLOCATION_ERROR
    call PRINT_ERROR
    add esp, 4
.partition:
    buffer_pointer 0x180, RECEIVE_BUFFER
    buffer_pointer 0x1180, TRANSMIT_BUFFER
    mov [MAP_VERSION - 0x67c], ecx  ; receive head pointer
    buffer_pointer 2, MAP_VERSION - 0x65c  ; receive tail
    buffer_pointer 4, MAP_VERSION - 0x680  ; transmit head
    buffer_pointer 6, MAP_VERSION - 0x660  ; transmit tail
    buffer_pointer 8, MAP_VERSION - 0x650  ; UART base
    buffer_pointer 10, MAP_VERSION - 0x68c  ; FIFO depth
    buffer_pointer 11, MAP_VERSION - 0x690  ; serial status
    buffer_pointer 12, MAP_VERSION - 0x688  ; serial control byte
    buffer_pointer 13, LAST_RECEIVE_TICK_PTR
    buffer_pointer 17, SERIAL_TICK_PTR
    mov edx, [CURRENT_TICK]
    mov [eax], edx
    mov edx, [SERIAL_TICK_PTR]
    mov eax, [LAST_RECEIVE_TICK_PTR]
    mov edx, [edx]
    mov [eax], edx
    mov eax, ecx
    mov edx, SERIAL_TEMPLATE
    mov ebx, 0x180
    call COPY_BYTES
    jmp near RETURN_EAX_ECX_EDX_EBX
