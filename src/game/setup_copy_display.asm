bits 32

; Program the copy-display VGA timings and framebuffer state.
setup_copy_display:
.entry:
    push edx
    mov eax, 0x13
    int 0x10
    mov eax, 0x101
    call SET_VESA_MODE
    cmp eax, -1
    jne short .program_timings
    push VIDEO_MODE_ERROR
    jmp near REPORT_MODE_ERROR
.program_timings:
    mov edx, 0x3d4
    mov eax, 0x11
    out dx, al
    mov edx, 0x3d5
    in al, dx
    and eax, 0x7f
    mov edx, 0x3d5
    out dx, al
    mov edx, 0x3d4
    mov eax, 6
    out dx, al
    mov edx, 0x3d5
    mov eax, 0xbf
    out dx, al
    mov edx, 0x3d4
    mov eax, 7
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x1f
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x10
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x9c
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x11
    out dx, al
    mov edx, 0x3d5
    mov eax, 0xe
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x12
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x8f
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x15
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x96
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x16
    out dx, al
    mov edx, 0x3d5
    mov eax, 0xb9
    out dx, al
    mov edx, 0x3d4
    mov eax, 9
    out dx, al
    mov edx, 0x3d5
    mov eax, 0x41
    out dx, al
    mov edx, 0x3c4
    mov eax, 4
    out dx, al
    mov edx, 0x3c5
    mov eax, 6
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x14
    out dx, al
    mov edx, 0x3d5
    xor eax, eax
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x17
    out dx, al
    mov edx, 0x3d5
    mov eax, 0xe3
    out dx, al
    pop edx
    ret 
