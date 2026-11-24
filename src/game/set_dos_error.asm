bits 32

; Store the DOS error and translate its low byte or encoded errno to runtime errno.
set_dos_error:
    push ebx
    push edx
    mov edx, eax
    mov bl, al
    movzx eax, al
    mov dword [DOS_ERROR_VALUE], eax
    cmp edx, strict dword 0x100
    jae short .encoded_errno
    cmp byte [DOS_MAJOR_VERSION], 3
    jb short .clamp_error_code
    cmp dl, 0x50
    jne short .check_extended_errors
    mov bl, 0xe
    jmp short .clamp_error_code
.check_extended_errors:
    cmp dl, 0x22
    jb short .check_sharing_errors
    mov bl, 0x13
    jmp short .clamp_error_code
.check_sharing_errors:
    cmp dl, 0x20
    jb short .clamp_error_code
    mov bl, 5
.clamp_error_code:
    cmp bl, 0x13
    jbe short .map_error_code
    mov bl, 0x13
.map_error_code:
    movzx eax, bl
    movsx ax, byte [eax + DOS_ERROR_TABLE]
    movsx edx, ax
    jmp short .store_errno
.encoded_errno:
    shr edx, 8
    and edx, strict dword 0xff
.store_errno:
    call ERRNO_ADDRESS
    mov dword [eax], edx
    mov eax, 0xffffffff
    pop edx
    pop ebx
    ret
