bits 32

; Select the music device and dispatch its configuration helper.
; Preserve the selected device and its shared configuration-record address.
select_music_device_block:
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_41
    dd CODE_BASE + .branch_41
    dd CODE_BASE + .branch_4d
    dd CODE_BASE + .branch_59
    dd CODE_BASE + .branch_59
.branch_20:
    push ebx
    mov ebx, edx
    mov dword [MUSIC_DEVICE], eax
    cmp eax, 7
    ja short .branch_59
    jmp dword cs:[eax*4 + SELECT_MUSIC_DEVICE_TABLE]
.branch_35:
    mov edx, MUSIC_CONFIGURATION
    call FUNCTION_247BC
    pop ebx
    ret
.branch_41:
    mov edx, MUSIC_CONFIGURATION
    call FUNCTION_24870
    pop ebx
    ret
.branch_4d:
    mov eax, MUSIC_CONFIGURATION
    call FUNCTION_24910
    pop ebx
    ret
.branch_59:
    mov edx, 2
    mov eax, 0xffffffff
    mov dword [MUSIC_ERROR], edx
    pop ebx
    ret
    nop

select_music_device equ select_music_device_block + 32
