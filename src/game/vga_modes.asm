bits 32

%define MODE_CHANGE_FLAG (SAVED_MODE_HEIGHT - 5)
%define VIDEO_OFFSET (SCREEN_HEIGHT + 4)
%define CRTC_INDEX 0x3d4
%define CRTC_DATA 0x3d5
%define GRAPHICS_INDEX 0x3ce
%define GRAPHICS_DATA 0x3cf
%define FRAMEBUFFER 0xa0000

%macro clear_planes 0
    mov dx, GRAPHICS_INDEX
    shl ax, 8
    out dx, ax
    mov ax, 0xff08
    out dx, ax
    shr ecx, 5
    add edi, FRAMEBUFFER
    rep stosd
%endmacro

; Set BIOS mode 10h and clear the 640-by-350 planar buffer.
set_vga_350:
    push ecx
    push edx
    push esi
    push edi
    cmp dword [SAVED_MODE_HEIGHT], 0x15e
    jz near .save_mode
    cmp dword [MODE_CHANGE_FLAG], 0x0
    jz short .switch_mode
    mov dword [MODE_CHANGE_FLAG], 0x1
.switch_mode:
    mov eax, 0x10
    int 0x10
    xor esi, esi
    mov [VIDEO_OFFSET], esi
    mov dword [SCREEN_HEIGHT], 0x15e
    mov edx, CRTC_INDEX
    mov eax, 0xc
    out dx, al
    mov eax, [VIDEO_OFFSET]
    sar eax, 0xb
    mov edx, CRTC_DATA
    out dx, al
    mov edx, GRAPHICS_INDEX
    xor eax, eax
    out dx, al
    mov edx, GRAPHICS_DATA
    mov eax, 0xf
    out dx, al
    mov edx, GRAPHICS_INDEX
    mov eax, 0x1
    out dx, al
    mov edx, GRAPHICS_DATA
    mov eax, 0xf
    out dx, al
    xor edi, edi
    xor eax, eax
    mov ecx, 0x36b00
    clear_planes
.save_mode:
    mov dword [SAVED_MODE_HEIGHT], 0x15e
    pop edi
    pop esi
    pop edx
    pop ecx
    ret

; Set BIOS mode 12h and program the line compare and display start.
set_vga_480_split:
    push ecx
    push edx
    push esi
    push edi
    cmp dword [SAVED_MODE_HEIGHT], 0x1e0
    jz near .save_mode
    cmp dword [MODE_CHANGE_FLAG], 0x0
    jz short .switch_mode
    mov dword [MODE_CHANGE_FLAG], 0x1
.switch_mode:
    mov eax, 0x12
    int 0x10

    ; Program the three CRTC bits that set the split point.
    mov edx, CRTC_INDEX
    mov eax, 0x18
    out dx, al
    mov edx, CRTC_DATA
    mov eax, 0x4f
    out dx, al
    mov edx, CRTC_INDEX
    mov eax, 0x7
    out dx, al
    mov edx, CRTC_DATA
    in al, dx
    and eax, 0xef
    or al, 0x10
    mov edx, CRTC_DATA
    out dx, al
    mov edx, CRTC_INDEX
    mov eax, 0x9
    out dx, al
    mov edx, CRTC_DATA
    in al, dx
    and eax, 0xbf
    mov edx, CRTC_DATA
    out dx, al

    ; Select the display start used for the split layout.
    mov esi, 0x16800
    mov [VIDEO_OFFSET], esi
    mov edx, CRTC_INDEX
    mov eax, 0xc
    out dx, al
    mov eax, [VIDEO_OFFSET]
    sar eax, 0xb
    mov edx, CRTC_DATA
    out dx, al
    mov edx, GRAPHICS_INDEX
    xor eax, eax
    out dx, al
    mov edx, GRAPHICS_DATA
    mov eax, 0xf
    out dx, al
    mov edx, GRAPHICS_INDEX
    mov eax, 0x1
    out dx, al
    mov edx, GRAPHICS_DATA
    mov eax, 0xf
    out dx, al
    xor edi, edi
    mov eax, 0x8
    mov ecx, esi
    clear_planes
    mov edi, 0x2d00
    xor eax, eax
    mov ecx, 0x34800
    clear_planes
    mov [VIDEO_OFFSET], esi
    mov dword [SCREEN_HEIGHT], 0x150
.save_mode:
    mov dword [SAVED_MODE_HEIGHT], 0x1e0
    pop edi
    pop esi
    pop edx
    pop ecx
    ret

; Clear the current planar drawing area.
clear_planar_screen:
    push ecx
    push edx
    push edi
    mov edi, [VIDEO_OFFSET]
    sar edi, 0x3
    mov edx, [SAVED_MODE_HEIGHT]
    cmp edx, 0x15e
    jnz short .check_split_mode
    xor eax, eax
    mov ecx, 0x36b00
    jmp short .clear
.check_split_mode:
    cmp edx, 0x1e0
    jnz short .done
    xor eax, eax
    mov ecx, 0x34800
.clear:
    clear_planes
.done:
    pop edi
    pop edx
    pop ecx
    ret
