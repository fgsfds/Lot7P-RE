bits 32

%include "planar_fonts.inc"

%define PROJECTED_DEPTH (NARROW_FONT - 0x1f300)
%define PROJECTED_X (NARROW_FONT - 0x23300)
%define PROJECTED_SPRITE (SPRITES - 0x6b00)
%define PROJECTED_TILE (SPRITES - 0x3b00)
%define TILE_HEIGHT (SPRITES - 0xe300)
%define VIEW_Z (MAP_VERSION - 0x558)
%define VIEW_CENTER_Y (MAP_VERSION - 0x530)
%define LINEAR_VIDEO (SECTOR_COUNT - 0x68)
%define VIDEO_PAGE (MAP_VERSION - 0x57c)
%define LINEAR_FRAMEBUFFER (MAP_VERSION - 0x5a8)
%define RANDOM_SEED (MAP_VERSION + 0x30)
%define SEQUENCER_INDEX 0x3c4
%define SEQUENCER_DATA 0x3c5
%define VGA_FRAMEBUFFER 0xa0000
%define RETURN_POP_8 (-0xa9c0)

; Compute a sprite anchor from projected depth, X, and world height.
project_sprite_anchor:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, edx
    mov esi, ebx
    cwde
    mov edi, eax
    mov ebx, [eax*4 + PROJECTED_DEPTH]
    mov eax, 0x20000
    mov ecx, 0x12
    mov edx, eax
    sar edx, 0x1f
    shld edx, eax, cl
    shl eax, cl
    idiv ebx
    mov ebx, eax
    mov eax, [edi*4 + PROJECTED_X]
    sar eax, 0x8
    mov [ebp + 0x0], eax
    mov edx, edi
    db 0x0f, 0xbf, 0x3c, 0x55  ; movsx edi, word [edx*2 + PROJECTED_SPRITE]
    dd PROJECTED_SPRITE
    mov eax, edi
    shl eax, 0x2
    add eax, edi
    mov eax, [eax*8 + SPRITES + 8]
    mov ecx, [VIEW_Z]
    sub eax, ecx
    mov [esi], eax
    db 0x0f, 0xbf, 0x3c, 0x55  ; movsx edi, word [edx*2 + PROJECTED_SPRITE]
    dd PROJECTED_SPRITE
    mov eax, edi
    shl eax, 0x2
    add eax, edi
    movzx edi, byte [eax*8 + SPRITES + 15]
    db 0x0f, 0xbf, 0x04, 0x55  ; movsx eax, word [edx*2 + PROJECTED_TILE]
    dd PROJECTED_TILE
    db 0x0f, 0xbf, 0x04, 0x45  ; movsx eax, word [eax*2 + TILE_HEIGHT]
    dd TILE_HEIGHT
    imul eax, edi
    add eax, eax
    mov edi, [esi]
    sub edi, eax
    mov [esi], edi
    mov eax, ebx
    mov ebx, edi
    mov ecx, 0x18
    imul ebx
    shrd eax, edx, cl
    mov edx, eax
    mov eax, [VIEW_CENTER_Y]
    add eax, edx
    mov [esi], eax
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret

; Draw individual glyph pixels through the active video layout.
draw_screen_text:
    push esi
    push edi
    push ebp
    sub esp, 0x18
    push edx
    push ebx
    push ecx
    mov [esp + 0x18], eax
    cmp byte [esp + 0x38], 0x1
    jnz short .wide_font
    mov dword [esp + 0x10], NARROW_FONT
    mov dword [esp + 0x14], 0x4
    jmp short .begin_text
.wide_font:
    mov dword [esp + 0x10], WIDE_FONT
    mov dword [esp + 0x14], 0x8
.begin_text:
    xor edi, edi
    mov [esp + 0xc], edi
    jmp near .check_text_length
.read_character:
    mov eax, [esp + 0x34]
    add eax, ebp
    mov al, [eax]
    xor ah, ah
    mov [esp + 0x1c], eax
    xor ebp, ebp
.begin_row:
    xor ebx, ebx
    jmp near .check_glyph_width
.read_glyph_pixel:
    movsx eax, word [esp + 0x1c]
    shl eax, 0x3
    add eax, ebp
    add eax, [esp + 0x10]
    xor edx, edx
    mov dl, [eax]
    mov ecx, 0x7
    sub ecx, ebx
    mov eax, 0x1
    shl eax, cl
    and eax, edx
    test eax, eax
    jng short .background_pixel
    mov eax, [esp + 0x4]
    mov [esp + 0x20], eax
    jmp short .check_color
.background_pixel:
    mov edx, [esp]
    test dx, dx
    jl near .next_pixel
    mov [esp + 0x20], edx
.check_color:
    mov ecx, [esp + 0x20]
    test cx, cx
    jl short .next_pixel
    mov esi, [esp + 0x8]
    add esi, ebp
    mov edi, [esp + 0x18]
    add edi, ebx
    cmp byte [LINEAR_VIDEO], 0x0
    jnz short .linear_destination
    mov edx, SEQUENCER_INDEX
    mov eax, 0x2
    out dx, al
    mov ecx, edi
    and ecx, 0x3
    mov eax, 0x1
    shl eax, cl
    mov edx, SEQUENCER_DATA
    out dx, al
    movsx edx, word [esp + 0x20]
    mov eax, esi
    shl eax, 0x2
    add eax, esi
    shl eax, 0x4
    sar edi, 0x2
    add edi, eax
    mov eax, [VIDEO_PAGE]
    shl eax, 0xe
    add edi, eax
    add edi, VGA_FRAMEBUFFER
    jmp short .write_pixel
.linear_destination:
    movsx edx, cx
    mov eax, esi
    shl eax, 0x2
    add eax, esi
    shl eax, 0x6
    add edi, eax
    add edi, [LINEAR_FRAMEBUFFER]
.write_pixel:
    mov eax, edx
    mov [edi], al
.next_pixel:
    inc ebx
.check_glyph_width:
    mov ecx, [esp + 0x14]
    cmp ebx, ecx
    jl near .read_glyph_pixel
    inc ebp
    cmp ebp, 0x8
    jl near .begin_row
    add [esp + 0x18], ecx
    inc dword [esp + 0xc]
.check_text_length:
    mov eax, [esp + 0x34]
    call STRING_LENGTH
    mov ebp, [esp + 0xc]
    cmp eax, ebp
    ja near .read_character
    add esp, 0x24
    jmp near RETURN_POP_8

; Advance the 16-bit random state with seed = 21 * seed + 1.
next_random:
    push edx
    mov edx, [RANDOM_SEED]
    mov eax, edx
    shl eax, 0x2
    add eax, edx
    shl eax, 0x2
    add eax, edx
    inc eax
    and eax, 0xffff
    mov [RANDOM_SEED], eax
    pop edx
    ret
