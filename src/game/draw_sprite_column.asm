bits 32

%define DESTINATION_STRIDE (MAP_VERSION - 0x554)
%define SOURCE_BASE_STEP (MAP_VERSION - 0x550)
%define DESTINATION_FRACTION (MAP_VERSION - 0x54c)
%define SOURCE_CARRY_STEP (MAP_VERSION - 0x548)

; Patch the original loop's immediate operands before drawing a column.
draw_sprite_column:
    push ebp
    mov ebp, [DESTINATION_STRIDE]
    mov [COLUMN_ENTRY + .destination_stride - $$], ebp
    db 0x8b, 0xe8  ; mov ebp, eax
    shl ebp, 16
    mov [COLUMN_ENTRY + .source_fraction - $$], ebp
    db 0x8b, 0xe8  ; mov ebp, eax
    sar ebp, 16
    mov [COLUMN_ENTRY + .source_integer - $$], ebp
    mov ebp, [DESTINATION_FRACTION]
    mov [COLUMN_ENTRY + .destination_fraction - $$], ebp
    mov ebp, [SOURCE_CARRY_STEP]
    mov [COLUMN_ENTRY + .carry_mask - $$], ebp
    mov ebp, [SOURCE_BASE_STEP]
    mov [COLUMN_ENTRY + .base_increment - $$], ebp
    db 0x8b, 0xeb  ; mov ebp, ebx
    sar ebp, 16
    db 0x03, 0xf5  ; add esi, ebp
    shl ebx, 16
    jmp short .pixel
    times 3 nop
.pixel:
    mov al, [esi]
    db 0x81, 0xc2  ; add edx, imm32
.destination_fraction:
    dd 0x88888888
    db 0x1b, 0xed  ; sbb ebp, ebp
    db 0x81, 0xc3  ; add ebx, imm32
.source_fraction:
    dd 0x88888888
    db 0x81, 0xd6  ; adc esi, imm32
.source_integer:
    dd 0x88888888
    db 0x81, 0xe5  ; and ebp, imm32
.carry_mask:
    dd 0x88888888
    cmp al, 0xff
    je near .transparent
    mov [edi], al
.transparent:
    db 0x8d, 0xb4, 0x2e  ; lea esi, [esi + ebp + disp32]
.base_increment:
    dd 0x88888888
    db 0x81, 0xc7  ; add edi, imm32
.destination_stride:
    dd 0x88888888
    sub ecx, 1
    jnc .pixel
    pop ebp
    ret
