bits 32

; Count streams matching EAX flags and flush their pending output.
flush_streams_with_flags:
    push ebx
    push ecx
    push edx
    mov ecx, eax
    mov edx, dword [STREAM_LIST]
    xor ebx, ebx
    jmp short .more_streams
.visit_stream:
    mov eax, dword [edx + 4]
    test dword [eax + 0xc], ecx
    je short .next_stream
    inc ebx
    test byte [eax + 0xd], 0x10
    je short .next_stream
    call FLUSH_STREAM
.next_stream:
    mov edx, dword [edx]
.more_streams:
    test edx, edx
    jne short .visit_stream
    mov eax, ebx
    pop edx
    pop ecx
    pop ebx
    ret
