bits 32

; Patch renderer strides and select the original pixel write instruction fields.
renderer_patch_modes:
.branch_0:
    mov dword [CODE_3C0B8], 0x50
    mov dword [CODE_3C0C6], 0xffffffb0
    mov dword [CODE_3C0F4], 0x50
    mov dword [CODE_3C135], 0x50
    mov dword [CODE_3C20B], 0x50
    mov dword [CODE_3C24A], 0xffffffb0
    mov dword [CODE_3C37D], 0x50
    cmp dword [CODE_3C3C3], -0x50
    jge near .branch_12f
    add dword [CODE_3C3C3], strict dword 0xf0
    add dword [CODE_3C3E3], strict dword 0xf0
    add dword [CODE_3C404], strict dword 0xf0
    add dword [CODE_3C426], strict dword 0xf0
    add dword [CODE_3C443], strict dword 0xf0
    add dword [CODE_3C44C], strict dword 0xf0
    add dword [CODE_3C467], strict dword 0xf0
    add dword [CODE_3C484], strict dword 0xf0
    add dword [CODE_3C48D], strict dword 0xf0
    add dword [CODE_3C4A6], strict dword 0xf0
    add dword [CODE_3C4C3], strict dword 0xf0
    add dword [CODE_3C4CC], strict dword 0xf0
    add dword [CODE_3C4E3], strict dword 0xf0
    add dword [CODE_3C4EC], strict dword 0xf0
    add dword [CODE_3C504], strict dword 0xf0
    add dword [CODE_3C50D], strict dword 0xf0
    add dword [CODE_3C527], strict dword 0xf0
    add dword [CODE_3C543], strict dword 0xf0
    add dword [CODE_3C54D], strict dword 0xf0
    add dword [CODE_3C563], strict dword 0xf0
    add dword [CODE_3C56D], strict dword 0xf0
    add dword [CODE_3C583], strict dword 0xf0
.branch_12f:
    ret
    mov byte [CODE_3C0AC], cl
    mov dword [CODE_3C0AF], eax
    mov dword [CODE_3C0BE], ebx
    inc ch
    jmp short FUNCTION_3C0A8
