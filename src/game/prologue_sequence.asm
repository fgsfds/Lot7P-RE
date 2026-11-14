bits 32

%ifdef SECTOR_UPDATE_EPILOGUE
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
%else

; Advance through the prologue screens when one of the input flags is set.
show_prologue_screens:
    push ebx
    push ecx
    push edx
    mov ecx, 121
    mov eax, 0x13
    int 0x10
    jmp short .show_screen
.consume_input:
    mov byte [INPUT_STATE + 1], 0
    mov byte [INPUT_STATE + 0x39], 0
    mov byte [INPUT_STATE + 0x1c], 0
    mov byte [INPUT_STATE + 0x9c], 0
    inc ecx
    cmp ecx, strict dword 134
    jnl short .done
.show_screen:
    mov eax, ecx
    call SHOW_RESOURCE
    mov eax, 0x37
    xor edx, edx
    mov ebx, 10
    call PLAY_SOUND
.wait_for_input:
    cmp byte [INPUT_STATE + 1], 0
    jnz short .consume_input
    cmp byte [INPUT_STATE + 0x39], 0
    jnz short .consume_input
    cmp byte [INPUT_STATE + 0x1c], 0
    jnz short .consume_input
    cmp byte [INPUT_STATE + 0x9c], 0
    jz short .wait_for_input
    jmp short .consume_input
.done:
    call FINISH_SEQUENCE
    pop edx
    pop ecx
    pop ebx
    ret
%endif
