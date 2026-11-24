bits 32

; Read a buffered stream byte with access checking, CRLF translation, and control-Z EOF.
read_stream_byte:
    push edx
    mov edx, eax
    test byte [eax + 0xc], 1
    jne short .read_byte
    call ERRNO_ADDRESS
    mov dword [eax], 4
    mov eax, 0xffffffff
    or byte [edx + 0xc], 0x20
    jmp short .translate
.read_byte:
    dec dword [eax + 4]
    cmp dword [eax + 4], 0
    jge short .buffered_byte
    call READ_UNBUFFERED_BYTE
    jmp short .translate
.buffered_byte:
    mov eax, dword [eax]
    mov al, byte [eax]
    movzx eax, al
    inc dword [edx]
.translate:
    test byte [edx + 0xc], 0x40
    jne short .done
    cmp eax, 0xd
    jne short .eof
    dec dword [edx + 4]
    cmp dword [edx + 4], 0
    jge short .check_control_z
    mov eax, edx
    call READ_UNBUFFERED_BYTE
    jmp short .eof
.check_control_z:
    mov eax, dword [edx]
    mov al, byte [eax]
    movzx eax, al
    inc dword [edx]
.eof:
    cmp eax, 0x1a
    jne short .done
    mov eax, 0xffffffff
    or byte [edx + 0xc], 0x10
.done:
    pop edx
    ret
