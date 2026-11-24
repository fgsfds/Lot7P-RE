bits 32

; Resize the DOS data segment and update the recorded program break, sharing the outer epilogue.
adjust_program_break:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 4
    push eax
    cmp eax, dword [MIN_PROGRAM_BREAK]
    jb short .failed
    cmp byte [DOS_EXTENDER_KIND], 0
    jne short .page_count
    add eax, 0xf
    shr eax, 4
    mov dword [ebp - 4], eax
    test eax, eax
    jne short .query_selector
    mov dword [ebp - 4], 0xfffffff
.query_selector:
    mov eax, ds
    movzx ebx, ax
    mov ah, 0xed
    int 0x21
    shl eax, 0x1f
    and edi, strict dword 0xffff
    db 0xb, 0xf8 ; or edi, eax (original register encoding)
    test edi, edi
    jge short .resize_data_segment
    mov ebx, dword [ebp - 4]
    mov es, edi
    mov ah, 0x4a
    int 0x21
    rcl eax, 1
    ror eax, 1
    test eax, eax
    jl short .failed
.resize_data_segment:
    mov eax, ds
    mov ebx, dword [ebp - 4]
.resize_segment:
    mov es, eax
    mov ah, 0x4a
    int 0x21
    rcl eax, 1
    ror eax, 1
    test eax, eax
    jge short .update_break
.failed:
    call ERRNO_ADDRESS
    mov dword [eax], 5
    mov eax, 0xffffffff
    jmp short .restore_stack
.page_count:
    lea ebx, [eax + 0xfff]
    shr ebx, 0xc
    test ebx, ebx
    jne short .resize_extender
    mov ebx, 0xfffff
.resize_extender:
    mov eax, ds
    jmp short .resize_segment
.update_break:
    mov ebx, dword [ebp - 8]
    mov eax, dword [PROGRAM_BREAK]
    mov dword [PROGRAM_BREAK], ebx
.restore_stack:
    leave
    pop es
    jmp near ALLOCATE_RUNTIME_REGION_EPILOGUE
