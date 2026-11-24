bits 32

; Get logical stream position adjusted for buffered input or output.
tell_stream:
    push ebx
    push edx
    mov edx, eax
    mov eax, dword [eax + 0x10]
    call TELL_HANDLE
    mov ebx, eax
    cmp eax, -1
    je short .done
    cmp dword [edx + 4], 0
    je short .done
    test byte [edx + 0xd], 0x10
    je short .subtract_unread
    mov eax, dword [edx + 4]
    add eax, ebx
    jmp short .done
.subtract_unread:
    sub eax, dword [edx + 4]
.done:
    pop edx
    pop ebx
    ret
