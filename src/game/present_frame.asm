bits 32

; Present or copy the frame using the configured display mode and framebuffer page.
present_frame:
    dd CODE_BASE + .planar_mode
    dd CODE_BASE + .linear_copy
    dd CODE_BASE + .bank_mode_two
    dd CODE_BASE + .bank_mode_three
    dd CODE_BASE + .bank_mode_four
.entry:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov eax, dword [DISPLAY_HEIGHT]
    cmp eax, 0x15e
    jb short .check_200_lines
    jbe near .display_350
    cmp eax, 0x1e0
    je near .display_480
    jmp near .count_frame
.check_200_lines:
    cmp eax, 0xc8
    jne near .count_frame
    mov ecx, dword [DISPLAY_COPY_MODE]
    test ecx, ecx
    je short .dispatch_mode
    mov eax, dword [COPY_PAGE]
    mov edx, FRAMEBUFFER_COPY_STATE
    call FUNCTION_21BDB
    mov ebx, dword [COPY_PAGE]
    cmp ebx, 1
    jne short .finish_copy
    call DISABLE_INTERRUPTS
    mov esi, dword [COPY_FLAGS]
    and esi, ebx
    mov eax, dword [COPY_PHASE]
    and eax, 6
    add esi, eax
    mov dword [COPY_FLAGS], esi
    call ENABLE_INTERRUPTS
    mov eax, dword [COPY_PHASE]
    add eax, 2
    and eax, 7
    mov dword [COPY_PHASE], eax
.finish_copy:
    xor byte [COPY_PAGE], 1
    jmp near .count_frame
; Dispatch the configured 200-line framebuffer mode.
.dispatch_mode:
    cmp byte [DRAW_MODE], 4
    ja near .count_frame
    xor eax, eax
    mov al, byte [DRAW_MODE]
    jmp dword cs:[eax*4 + FRAME_DISPATCH_TABLE]
.planar_mode:
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 6
    mov edx, 0x3d5
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    inc eax
    and eax, 3
    mov dword [DISPLAY_BANK], eax
    jmp near .count_frame
.linear_copy:
    mov dword [PROFILE_INDEX], 8
    mov esi, dword [FRAMEBUFFER]
    mov edi, 0xa0000
    mov ecx, 0x3e80
    rep movsd 
    xor edx, edx
    mov dword [PROFILE_INDEX], edx
    jmp near .count_frame
.bank_mode_two:
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 6
    mov edx, 0x3d5
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    inc eax
    and eax, 3
    mov dword [DISPLAY_BANK], eax
    shl eax, 4
    add eax, dword [DISPLAY_BANK]
    mov edx, 0x3cd
.write_display_start:
    out dx, al
    jmp near .count_frame
.bank_mode_three:
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 6
    mov edx, 0x3d5
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    inc eax
    and eax, 3
    mov dword [DISPLAY_BANK], eax
    mov edx, 0x3ce
    mov eax, 9
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 4
    mov edx, 0x3cf
    jmp short .write_display_start
.bank_mode_four:
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    shl eax, 6
    mov edx, 0x3d5
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    inc eax
    and eax, 3
    mov dword [DISPLAY_BANK], eax
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov eax, dword [DISPLAY_BANK]
    mov edx, 0x3d5
    out dx, al
    cmp byte [STATE_9AD25], 0
    jbe near .count_frame
    mov byte [STATE_9AD25], 2
    mov dword [DISPLAY_BANK], ecx
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov edx, 0x3d5
    xor eax, eax
    out dx, al
    mov edx, 0x3d4
    mov eax, 0x35
    out dx, al
    mov edx, 0x3d5
    xor eax, eax
    out dx, al
    mov eax, dword [STATE_992FC]
    sub eax, dword [STATE_997FC]
    shl eax, 4
    lea eax, [eax + eax*4]
    mov edi, 0xa0000
    mov ecx, eax
    xor eax, eax
    rep stosd 
    jmp short .count_frame
.display_350:
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov eax, dword [DISPLAY_START]
    sar eax, 0xb
    mov edx, 0x3d5
    out dx, al
    mov dx, 0x3da
.wait_350_retrace_end:
    in al, dx
    test al, 8
    jne short .wait_350_retrace_end
.wait_350_retrace_start:
    in al, dx
    test al, 8
    je short .wait_350_retrace_start
    mov eax, 0x37000
    mov ebx, dword [DISPLAY_START]
    sub eax, ebx
    jmp short .save_display_start
.display_480:
    mov edx, 0x3d4
    mov eax, 0xc
    out dx, al
    mov eax, dword [DISPLAY_START]
    sar eax, 0xb
    mov edx, 0x3d5
    out dx, al
    mov dx, 0x3da
.wait_480_retrace_end:
    in al, dx
    test al, 8
    jne short .wait_480_retrace_end
.wait_480_retrace_start:
    in al, dx
    test al, 8
    je short .wait_480_retrace_start
    mov eax, 0x61800
    mov edx, dword [DISPLAY_START]
    sub eax, edx
.save_display_start:
    mov dword [DISPLAY_START], eax
.count_frame:
    inc dword [FRAME_COUNT]
    jmp near RESTORE_REGISTERS
