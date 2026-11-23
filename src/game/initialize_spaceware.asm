bits 32

; Scan interrupt vectors for SpaceWare, allocate its packet, and invoke initialization.
; Return EAX: one only after detection, packet allocation, and function-zero initialization.
initialize_spaceware:
    push strict dword 0x2c
    call CHECK_STACK
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0xc
    mov dword [ebp - 8], 0
    mov dword [ebp - 4], 0
.scan_vectors:
    cmp dword [ebp - 8], 0
    jne short .scan_done
    cmp dword [ebp - 4], strict dword 0x100
    jl short .detect_vector
.scan_done:
    jmp short .allocate_packet
.next_vector:
    mov eax, dword [ebp - 4]
    inc dword [ebp - 4]
    jmp short .scan_vectors
.detect_vector:
    mov eax, dword [ebp - 4]
    call DETECT_SPACEWARE
    test eax, eax
    je short .continue_scan
    mov eax, dword [ebp - 4]
    mov dword [DRIVER_INTERRUPT], eax
    mov dword [ebp - 8], 1
.continue_scan:
    jmp short .next_vector
.allocate_packet:
    cmp dword [ebp - 8], 0
    je short .not_found
    call ALLOCATE_DRIVER_BUFFER
    test eax, eax
    jne short .initialize_driver
    mov eax, DRIVER_DATA_ERROR
    push eax
    call PRINT_ERROR
    add esp, 4
    mov dword [ebp - 0xc], 0
    jmp short .return
.initialize_driver:
    xor edx, edx
    xor eax, eax
    call CALL_REAL_MODE_DRIVER
    test eax, eax
    jne short .initialized
    mov eax, DRIVER_INIT_ERROR
    push eax
    call PRINT_ERROR
    add esp, 4
    mov dword [ebp - 0xc], 0
    jmp short .return
.initialized:
    mov dword [ebp - 0xc], 1
    jmp short .return
.not_found:
    mov dword [ebp - 0xc], 0
.return:
    mov eax, dword [ebp - 0xc]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
