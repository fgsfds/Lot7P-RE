bits 32

; The initializer visits lowest priorities first. The finalizer visits
; highest priorities first. Each six-byte entry is marked after dispatch.
%macro run_callbacks 4
%1:
    push esi
    push edi
    push ebx
    push es
.restart:
    mov esi, %2
    mov edi, %3
    db 0x8b, 0xdf       ; mov ebx, edi
    mov al, %4
.scan:
    db 0x3b, 0xf7       ; cmp esi, edi
    jae short .dispatch
    cmp byte [esi], 2
    je short .next
%if %4 = 0xff
    cmp [esi + 1], al
%else
    cmp al, [esi + 1]
%endif
    ja short .next
    db 0x8b, 0xde       ; mov ebx, esi
    mov al, [esi + 1]
.next:
    add esi, byte 6
    jmp short .scan
.dispatch:
    db 0x3b, 0xdf       ; cmp ebx, edi
    je short .done
    mov eax, [ebx + 2]
    db 0x0b, 0xc0       ; or eax, eax
    jz short .mark
    call eax
.mark:
    mov byte [ebx], 2
    jmp short .restart
.done:
    pop es
    pop ebx
    pop edi
    pop esi
    ret
%endmacro

run_callbacks initialize, BSS_START - 0x60, BSS_START - 0x30, 0xff
run_callbacks finalize, BSS_START - 0x30, BSS_START - 0x24, 0
