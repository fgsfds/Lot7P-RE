bits 32

; Stop music services, release a retained allocation, and dispatch device shutdown.
; Preserve service calls, retained-pointer cleanup, and the selected-device dispatch.
stop_music_device_block:
    dd CODE_BASE + .branch_56
    dd CODE_BASE + .branch_65
    dd CODE_BASE + .branch_4c
    dd CODE_BASE + .branch_79
    dd CODE_BASE + .branch_5b
    dd CODE_BASE + .branch_74
.branch_18:
    push ebx
    push edx
    call FUNCTION_2BB60
    mov ebx, dword [MUSIC_ALLOCATION]
    xor edx, edx
    test ebx, ebx
    je short .branch_3a
    je short .branch_3a
    mov eax, ebx
    call FUNCTION_24E4E
    mov dword [MUSIC_ALLOCATION], edx
.branch_3a:
    mov eax, dword [MUSIC_DEVICE]
    cmp eax, 5
    ja short .branch_79
    jmp dword cs:[eax*4 + STOP_MUSIC_DEVICE_TABLE]
.branch_4c:
    call FUNCTION_2CBD8
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_56:
    call FUNCTION_2CBD8
.branch_5b:
    call FUNCTION_27560
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_65:
    call FUNCTION_2CBD8
    call FUNCTION_28650
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_74:
    call FUNCTION_2D9E8
.branch_79:
    mov eax, edx
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)

stop_music_device equ stop_music_device_block + 24
