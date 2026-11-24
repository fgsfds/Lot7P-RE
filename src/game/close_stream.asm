bits 32

; Close EAX stream and release its slot; NULL returns -1.
close_stream:
    push ebx
    push edx
    mov edx, eax
    test eax, eax
    je short .null_stream
    call CLOSE_STREAM_INTERNAL
    mov ebx, eax
    mov eax, edx
    call RELEASE_STREAM_SLOT
    jmp short .done
.null_stream:
    mov ebx, 0xffffffff
.done:
    mov eax, ebx
    pop edx
    pop ebx
    ret
