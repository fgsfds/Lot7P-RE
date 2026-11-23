bits 32

; Select sound-effect error strings through two relocated dispatch tables.
; The first seven-entry table precedes a second seven-entry device table.
; Both tables branch within this block; message pointers retain their data-object fixups.
fx_error_message_block:
    dd CODE_BASE + .branch_4d
    dd CODE_BASE + .branch_4d
    dd CODE_BASE + .branch_5d
    dd CODE_BASE + .branch_66
    dd CODE_BASE + .branch_c1
    dd CODE_BASE + .branch_ca
    dd CODE_BASE + .branch_da
    dd CODE_BASE + .branch_78
    dd CODE_BASE + .branch_88
    dd CODE_BASE + .branch_98
    dd CODE_BASE + .branch_e8
    dd CODE_BASE + .branch_e8
    dd CODE_BASE + .branch_a8
    dd CODE_BASE + .branch_b1
.branch_38:
    push edx
    add eax, 2
    cmp eax, 6
    ja near .branch_e3
    jmp dword cs:[eax*4 + FX_ERROR_TABLE]
.branch_4d:
    mov eax, dword [FX_ERROR]
    call .branch_38
    mov edx, eax
    mov eax, edx
    pop edx
    ret
.branch_5d:
    mov edx, FX_OK_MESSAGE
    mov eax, edx
    pop edx
    ret
.branch_66:
    mov eax, dword [FX_DEVICE]
    cmp eax, 6
    ja short .branch_e8
    jmp dword cs:[eax*4 + FX_DEVICE_ERROR_TABLE]
.branch_78:
    mov eax, 0xffffffff
    call FUNCTION_268E0
    mov edx, eax
    mov eax, edx
    pop edx
    ret
.branch_88:
    mov eax, 0xffffffff
    call FUNCTION_27BC4
    mov edx, eax
    mov eax, edx
    pop edx
    ret
.branch_98:
    mov eax, 0xffffffff
    call FUNCTION_28834
    mov edx, eax
    mov eax, edx
    pop edx
    ret
.branch_a8:
    mov edx, ULTRASOUND_ERROR_MESSAGE
    mov eax, edx
    pop edx
    ret
.branch_b1:
    mov eax, 0xffffffff
    call FUNCTION_28D50
    mov edx, eax
    mov eax, edx
    pop edx
    ret
.branch_c1:
    mov edx, INVALID_DEVICE_MESSAGE
    mov eax, edx
    pop edx
    ret
.branch_ca:
    mov eax, 0xffffffff
    call FUNCTION_2924D
    mov edx, eax
    mov eax, edx
    pop edx
    ret
.branch_da:
    mov edx, INVALID_VOC_MESSAGE
    mov eax, edx
    pop edx
    ret
.branch_e3:
    mov edx, UNKNOWN_FX_ERROR_MESSAGE
.branch_e8:
    mov eax, edx
    pop edx
    ret

fx_error_message equ fx_error_message_block + 56
fx_device_error_table equ fx_error_message_block + 28
