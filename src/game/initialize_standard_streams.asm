bits 32

; Link active standard stream records into the runtime stream list.
initialize_standard_streams:
    push ebx
    push edx
    mov edx, STANDARD_STREAMS
    jmp short .branch_26
.branch_9:
    mov eax, 8
    call FUNCTION_23658
    mov dword [eax + 4], edx
    mov ebx, dword [STREAM_LIST]
    mov dword [eax], ebx
    add edx, 0x1a
    mov dword [STREAM_LIST], eax
.branch_26:
    cmp dword [edx + 0xc], 0
    jne short .branch_9
    and byte [STANDARD_STREAM_BUFFER_FLAGS], 0xf8
    or byte [STANDARD_STREAM_BUFFER_FLAGS], 4
    pop edx
    pop ebx
    ret
