bits 32

; Campaign game logic, edition-selected instructions, switch tables, and shared continuations.
campaign_game_logic:
%if EDITION == 0
.branch_0:
; Symbolic code-pointer dispatch table
    dd CODE_27C1_W2
    dd CODE_27D7_W2
    dd CODE_27FA_W2
    dd CODE_281D_W2
    dd CODE_2829_W2
    dd CODE_2849_W2
    dd CODE_285F_W2
; Descending word case values, adjacent to the following dispatch table
    dw 2612, 2608, 2356, 2352, 2096, 1844, 1840, 1374
    dw 1369, 1364, 1358, 1354, 1345, 1341, 1335, 1328
    dw 1259, 1225, 1214, 1203, 1192, 1179, 1166, 1156
    dw 1146, 1136, 1126, 1116, 249
; Symbolic code-pointer dispatch table
    dd CODE_3674_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    dd CODE_366A_W2
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x18
    mov dword [STATE_EB500_W4], 0x11
    mov dword [STATE_EB4F0_W4], 0
    cmp word [STATE_175B_W2], 6
    je short .branch_fe
    cmp dword [STATE_183C_W2], 0
    je short .branch_128
.branch_fe:
    push strict dword STATE_872C_W2
    push strict dword STATE_8710_W2
    mov edx, STATE_493C_W2
    mov ebx, STATE_494C_W2
    mov ecx, STATE_495C_W2
    call FUNCTION_14A26
    cmp eax, -1
    jne short .branch_161
    mov eax, 4
    jmp short .branch_157
.branch_128:
    push strict dword STATE_872C_W2
    push strict dword STATE_8710_W2
    movsx eax, word [STATE_175D_W2]
    mov edx, STATE_493C_W2
    mov ebx, STATE_494C_W2
    mov ecx, STATE_495C_W2
    call FUNCTION_22EA
    cmp eax, -1
    jne short .branch_161
    mov eax, 1
.branch_157:
    mov edx, STATE_BC_W2
    call .branch_1267
.branch_161:
    call FUNCTION_20B65
    mov dword [esp + 0xc], 0
.branch_16e:
    mov edx, dword [esp + 0xc]
    mov eax, dword [STATE_493C_W2]
    mov dword [edx*4 + STATE_493C_W2], eax
    mov eax, dword [STATE_494C_W2]
    mov dword [edx*4 + STATE_494C_W2], eax
    mov eax, dword [STATE_495C_W2]
    mov dword [edx*4 + STATE_495C_W2], eax
    mov eax, edx
    mov bx, word [STATE_8710_W2]
    mov word [nosplit edx*2 + STATE_8710_W2], bx
    mov bx, word [STATE_872C_W2]
    mov word [nosplit edx*2 + STATE_872C_W2], bx
    mov word [nosplit edx*2 + STATE_8728_W2], bx
    mov dword [edx*4 + STATE_4984_W2], 0x64
    mov byte [edx + STATE_8A84_W2], 3
    mov dword [edx*4 + STATE_4974_W2], 0x300
    mov word [nosplit edx*2 + STATE_8718_W2], 0xffff
    mov byte [edx + STATE_8A88_W2], 0
    mov byte [edx + STATE_8A86_W2], 0
    mov word [nosplit edx*2 + STATE_87FC_W2], 0
    mov word [nosplit edx*2 + STATE_8800_W2], 0
    mov word [nosplit edx*2 + STATE_87F8_W2], 0
    mov dword [edx*4 + STATE_6A74_W2], 0x64
    mov dx, word [STATE_16C1_W2]
    mov word [nosplit eax*2 + STATE_87F0_W2], dx
    mov word [nosplit eax*2 + STATE_87D0_W2], dx
    mov word [nosplit eax*2 + STATE_87CC_W2], 6
    mov word [nosplit eax*2 + STATE_87C8_W2], 0xd
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 2
    jl near .branch_16e
    call .branch_ac81
    mov dword [esp + 0xc], 0
.branch_263:
    mov eax, dword [esp + 0xc]
    mov byte [eax + STATE_8AA2_W2], 0
    mov byte [eax + STATE_8A9C_W2], 0
    mov byte [eax + STATE_8A96_W2], 0
    mov word [nosplit eax*2 + STATE_8A60_W2], 0
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 3
    jl short .branch_263
    mov dword [esp + 0xc], 0
.branch_299:
    mov eax, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_518C_W2], 1
    mov word [nosplit eax*2 + STATE_498C_W2], 1
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x400
    jl short .branch_299
    mov byte [STATE_EC5E5_W4], 0xf
    mov word [STATE_182C_W2], 0
    mov ax, word [STATE_16C1_W2]
    sub eax, 0x12
    cmp ax, strict word 6
    ja near .branch_3bc
    movzx eax, ax
    jmp dword cs:[eax*4 + CODE_24D4_W2]
.branch_2ed:
    mov dword [STATE_87AC_W2], 9
    mov dword [STATE_87B4_W2], 0x13
    jmp short .branch_33a
.branch_303:
    mov dword [STATE_87AC_W2], 7
    mov dword [STATE_87B4_W2], 0xf
    mov dword [STATE_87B0_W2], 0x15
    jmp near .branch_3da
.branch_326:
    mov dword [STATE_87AC_W2], 9
.branch_330:
    mov dword [STATE_87B4_W2], 0x12
.branch_33a:
    mov dword [STATE_87B0_W2], 0x12
    jmp near .branch_3da
.branch_349:
    mov dword [STATE_87AC_W2], 8
    jmp short .branch_330
.branch_355:
    mov dword [STATE_87AC_W2], 6
    mov dword [STATE_87B4_W2], 0xd
    mov dword [STATE_87B0_W2], 0x11
    jmp short .branch_3da
.branch_375:
    mov dword [STATE_87AC_W2], 6
    mov dword [STATE_87B4_W2], 0xf
    jmp short .branch_3d0
.branch_38b:
    movzx eax, word [STATE_8A8A_W2]
    mov dword [STATE_87AC_W2], eax
    movzx edx, word [STATE_8A8E_W2]
    add edx, eax
    mov dword [STATE_87B4_W2], edx
    movzx eax, word [STATE_8A8C_W2]
    mov edx, dword [STATE_87AC_W2]
    add eax, edx
    mov dword [STATE_87B0_W2], eax
    jmp short .branch_3da
.branch_3bc:
    mov dword [STATE_87AC_W2], 9
    mov dword [STATE_87B4_W2], 0x12
.branch_3d0:
    mov dword [STATE_87B0_W2], 0x10
.branch_3da:
    mov dword [esp + 0xc], 0
.branch_3e2:
    mov eax, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_873C_W2], 0
    mov word [nosplit eax*2 + STATE_8730_W2], 0
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 6
    jl short .branch_3e2
    mov word [STATE_176F_W2], 0
    mov word [STATE_1771_W2], 0
    mov word [STATE_1828_W2], 0
    mov word [STATE_175B_W2], 0
    mov dword [STATE_1755_W2], 0
    mov word [STATE_1759_W2], 0
    mov word [STATE_176F_W2], 0
    mov word [STATE_1771_W2], 0
    mov word [STATE_1773_W2], 0
    mov word [STATE_1775_W2], 0
    mov word [STATE_1777_W2], 0
    mov dword [esp + 0xc], 0
.branch_471:
    mov eax, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_86FC_W2], 0
    mov word [nosplit eax*2 + STATE_86F0_W2], 0xffff
    mov word [nosplit eax*2 + STATE_86EC_W2], 0
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 2
    jl short .branch_471
    mov word [STATE_182E_W2], 0
    mov word [STATE_1830_W2], 0
    mov word [STATE_1832_W2], 0
    mov word [STATE_1834_W2], 0
    mov word [STATE_1836_W2], 0
    mov word [STATE_8A7C_W2], 0
    mov word [STATE_8A7A_W2], 0
    mov word [STATE_8A78_W2], 0
    mov word [STATE_8A74_W2], 0
    mov word [STATE_8A72_W2], 0
    mov word [STATE_8A70_W2], 0
    mov word [STATE_8A6E_W2], 0
    mov word [STATE_8A6C_W2], 0
    mov dword [esp + 0xc], 0
    jmp near .branch_f3f
.branch_520:
    cmp byte [STATE_176C_W2], 0
    je near .branch_5bd
    mov eax, dword [esp + 0xc]
    shl eax, 5
    mov dx, word [eax + STATE_C2E08_W4]
    cmp dx, strict word 0xfb
    jb short .branch_54d
    jbe short .branch_556
    cmp dx, strict word 0xfe
    je short .branch_561
    jmp short .branch_575
.branch_54d:
    cmp dx, strict word 0xfa
    je short .branch_56c
    jmp short .branch_575
.branch_556:
    mov word [eax + STATE_C2E08_W4], 0xff
    jmp short .branch_575
.branch_561:
    mov word [eax + STATE_C2E08_W4], 0xfd
    jmp short .branch_575
.branch_56c:
    mov word [eax + STATE_C2E08_W4], 0xfc
.branch_575:
    mov eax, dword [esp + 0xc]
    shl eax, 5
    mov dx, word [eax + STATE_C2E14_W4]
    cmp dx, strict word 0xfb
    jb short .branch_595
    jbe short .branch_59e
    cmp dx, strict word 0xfe
    je short .branch_5a9
    jmp short .branch_5bd
.branch_595:
    cmp dx, strict word 0xfa
    je short .branch_5b4
    jmp short .branch_5bd
.branch_59e:
    mov word [eax + STATE_C2E14_W4], 0xff
    jmp short .branch_5bd
.branch_5a9:
    mov word [eax + STATE_C2E14_W4], 0xfd
    jmp short .branch_5bd
.branch_5b4:
    mov word [eax + STATE_C2E14_W4], 0xfc
.branch_5bd:
    mov ecx, dword [esp + 0xc]
    shl ecx, 5
    mov ebp, dword [ecx + STATE_C2E18_W4]
    and ebp, strict dword 0xffff
    cmp ebp, 0xc
    jb short .branch_5fd
    jbe near .branch_6a4
    cmp ebp, 0xe
    jb near .branch_955
    jbe near .branch_b27
    cmp ebp, 0xf
    jbe near .branch_c01
    cmp ebp, 0x1e
    je short .branch_65e
    jmp near .branch_f3b
.branch_5fd:
    cmp ebp, 0xa
    jb short .branch_606
    jbe short .branch_63b
    jmp short .branch_681
.branch_606:
    cmp ebp, 4
    jb near .branch_f3b
    cmp ebp, 5
    ja near .branch_f3b
    mov dx, word [STATE_8A74_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_4564_W2], bx
    inc edx
    mov word [STATE_8A74_W2], dx
    jmp near .branch_f3b
.branch_63b:
    mov dx, word [STATE_8A7C_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_4604_W2], bx
    inc edx
    mov word [STATE_8A7C_W2], dx
    jmp near .branch_f3b
.branch_65e:
    mov dx, word [STATE_8A7A_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_45C4_W2], bx
    inc edx
    mov word [STATE_8A7A_W2], dx
    jmp near .branch_f3b
.branch_681:
    mov dx, word [STATE_8A78_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_45A4_W2], bx
    inc edx
    mov word [STATE_8A78_W2], dx
    jmp near .branch_f3b
.branch_6a4:
    mov ebp, 0x7fffffff
    mov dword [esp + 8], ebp
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov ax, word [ecx + STATE_C2DFC_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C2DFE_W4]
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp short .branch_73b
.branch_6da:
    mov eax, ecx
    shl eax, 5
    cmp ebp, dword [eax + STATE_CADFC_W4]
    jle short .branch_6ed
    mov ebp, dword [eax + STATE_CADFC_W4]
.branch_6ed:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_702
    mov dword [esp + 8], edx
.branch_702:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_717
    mov dword [esp + 4], edx
.branch_717:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [esp]
    jle short .branch_72a
    mov dword [esp], edx
.branch_72a:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CAE18_W4], 3
    jne short .branch_73a
    mov edi, ecx
.branch_73a:
    inc ecx
.branch_73b:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle short .branch_6da
    mov eax, edi
    shl eax, 5
    cmp ebp, dword [eax + STATE_CADFC_W4]
    jne short .branch_762
    movsx eax, word [STATE_8A72_W2]
    mov word [nosplit eax*2 + STATE_4544_W2], 0xfff0
.branch_762:
    mov eax, edi
    shl eax, 5
    mov eax, dword [eax + STATE_CAE00_W4]
    cmp eax, dword [esp + 8]
    jne short .branch_784
    movsx eax, word [STATE_8A72_W2]
    mov word [nosplit eax*2 + STATE_4534_W2], 0xfff0
.branch_784:
    mov eax, edi
    shl eax, 5
    mov eax, dword [eax + STATE_CADFC_W4]
    cmp eax, dword [esp + 4]
    jne short .branch_7a6
    movsx eax, word [STATE_8A72_W2]
    mov word [nosplit eax*2 + STATE_4544_W2], 0x10
.branch_7a6:
    mov eax, edi
    shl eax, 5
    mov eax, dword [eax + STATE_CAE00_W4]
    cmp eax, dword [esp]
    jne short .branch_7c7
    movsx eax, word [STATE_8A72_W2]
    mov word [nosplit eax*2 + STATE_4534_W2], 0x10
.branch_7c7:
    movsx eax, word [esp + 0x14]
    shl eax, 5
    mov dx, word [eax + STATE_CAE10_W4]
    movsx eax, word [STATE_8A72_W2]
    mov dword [eax*4 + STATE_4624_W2], 0x7fffffff
    mov dword [eax*4 + STATE_4664_W2], 0x7fffffff
    mov dword [eax*4 + STATE_4644_W2], 0x80000000
    mov dword [eax*4 + STATE_4684_W2], 0x80000000
    movsx eax, dx
    shl eax, 5
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x14], edx
    add dx, word [eax + STATE_C2DFE_W4]
    mov eax, edx
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp near .branch_8bf
.branch_832:
    movsx eax, word [STATE_8A72_W2]
    shl eax, 2
    mov edx, ecx
    shl edx, 5
    mov ebx, dword [edx + STATE_CADFC_W4]
    cmp ebx, dword [eax + STATE_4624_W2]
    jge short .branch_855
    mov dword [eax + STATE_4624_W2], ebx
.branch_855:
    mov eax, ecx
    shl eax, 5
    movsx edx, word [STATE_8A72_W2]
    shl edx, 2
    mov ebx, dword [eax + STATE_CAE00_W4]
    cmp ebx, dword [edx + STATE_4664_W2]
    jge short .branch_878
    mov dword [edx + STATE_4664_W2], ebx
.branch_878:
    movsx eax, word [STATE_8A72_W2]
    shl eax, 2
    mov edx, ecx
    shl edx, 5
    mov ebx, dword [edx + STATE_CADFC_W4]
    cmp ebx, dword [eax + STATE_4644_W2]
    jle short .branch_89b
    mov dword [eax + STATE_4644_W2], ebx
.branch_89b:
    mov eax, ecx
    shl eax, 5
    movsx edx, word [STATE_8A72_W2]
    shl edx, 2
    mov ebx, dword [eax + STATE_CAE00_W4]
    cmp ebx, dword [edx + STATE_4684_W2]
    jle short .branch_8be
    mov dword [edx + STATE_4684_W2], ebx
.branch_8be:
    inc ecx
.branch_8bf:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle near .branch_832
    movsx eax, word [STATE_8A72_W2]
    mov ebx, dword [esp + 0xc]
    shl ebx, 5
    movzx edx, word [ebx + STATE_C2DFC_W4]
    shl edx, 5
    mov ecx, dword [edx + STATE_CADFC_W4]
    sub ecx, ebp
    add dword [eax*4 + STATE_4624_W2], ecx
    mov ecx, dword [edx + STATE_CAE00_W4]
    sub ecx, dword [esp + 8]
    add dword [eax*4 + STATE_4664_W2], ecx
    mov ecx, dword [esp + 4]
    sub ecx, dword [edx + STATE_CADFC_W4]
    sub dword [eax*4 + STATE_4644_W2], ecx
    mov ecx, dword [esp]
    sub ecx, dword [edx + STATE_CAE00_W4]
    sub dword [eax*4 + STATE_4684_W2], ecx
    mov edx, dword [ebx + STATE_C2E10_W4]
    mov dword [eax*4 + STATE_3884_W2], edx
    mov dx, word [STATE_8A72_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_4554_W2], bx
    inc edx
    mov word [STATE_8A72_W2], dx
    jmp near .branch_f3b
.branch_955:
    mov ax, word [ecx + STATE_C2DFC_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C2DFE_W4]
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp near .branch_b15
.branch_976:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CAE18_W4], 4
    jne near .branch_b14
    movsx ebx, word [eax + STATE_CAE04_W4]
    shl ebx, 5
    movsx esi, word [ebx + STATE_CAE04_W4]
    shl esi, 5
    movsx edi, word [esi + STATE_CAE04_W4]
    shl edi, 5
    movsx edi, word [edi + STATE_CAE04_W4]
    shl edi, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    cmp edx, dword [edi + STATE_CADFC_W4]
    jne short .branch_a29
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [edi + STATE_CAE00_W4]
    jne short .branch_a29
    movsx ebp, word [STATE_8A70_W2]
    mov edx, ebp
    shl edx, 4
    mov word [edx + STATE_3DB4_W2], cx
    mov ax, word [eax + STATE_CAE04_W4]
    mov word [edx + STATE_3DB6_W2], ax
    mov ax, word [ebx + STATE_CAE04_W4]
    mov word [edx + STATE_3DB8_W2], ax
    mov ax, word [esi + STATE_CAE04_W4]
    mov word [edx + STATE_3DBA_W2], ax
    mov word [nosplit ebp*2 + STATE_38FC_W2], 0x600
    mov word [nosplit ebp*2 + STATE_3B0C_W2], 0
    mov word [nosplit ebp*2 + STATE_395C_W2], 0xffff
    jmp short .branch_aa2
.branch_a29:
    mov edx, ecx
    shl edx, 5
    movsx eax, word [STATE_8A70_W2]
    shl eax, 4
    mov dx, word [edx + STATE_CAE04_W4]
    mov word [eax + STATE_3DB4_W2], dx
    mov word [eax + STATE_3DB6_W2], cx
    mov eax, ecx
    call FUNCTION_1BCEA
    mov edx, eax
    movsx eax, word [STATE_8A70_W2]
    shl eax, 4
    mov word [eax + STATE_3DB8_W2], dx
    movsx eax, dx
    call FUNCTION_1BCEA
    mov edx, eax
    movsx ebx, word [STATE_8A70_W2]
    mov eax, ebx
    shl eax, 4
    mov word [eax + STATE_3DBA_W2], dx
    mov word [nosplit ebx*2 + STATE_38FC_W2], 0x200
    mov word [nosplit ebx*2 + STATE_3B0C_W2], 0
    mov word [nosplit ebx*2 + STATE_395C_W2], 1
.branch_aa2:
    xor edi, edi
    movsx ebx, word [STATE_8A70_W2]
.branch_aab:
    mov edx, ebx
    shl edx, 4
    mov eax, edi
    movsx eax, word [nosplit edx + eax*2 + STATE_3DB4_W2]
    shl eax, 5
    mov edx, ebx
    shl edx, 5
    mov esi, edi
    shl esi, 2
    add edx, esi
    mov esi, dword [eax + STATE_CADFC_W4]
    mov dword [edx + STATE_3F34_W2], esi
    mov eax, dword [eax + STATE_CAE00_W4]
    mov dword [edx + STATE_4234_W2], eax
    inc edi
    cmp edi, 4
    jl short .branch_aab
    mov eax, dword [esp + 0xc]
    mov word [nosplit ebx*2 + STATE_3D84_W2], ax
    mov ax, word [nosplit ebx*2 + STATE_3B0C_W2]
    mov word [nosplit ebx*2 + STATE_38AC_W2], ax
    mov word [nosplit ebx*2 + STATE_392C_W2], 0
    inc word [STATE_8A70_W2]
.branch_b14:
    inc ecx
.branch_b15:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle near .branch_976
    jmp near .branch_f3b
.branch_b27:
    mov ax, word [ecx + STATE_C2DFC_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C2DFE_W4]
    dec eax
    mov dword [esp + 0x10], eax
    xor ebp, ebp
    mov dword [esp + 8], ebp
    movsx ecx, word [esp + 0x14]
    jmp short .branch_b61
.branch_b4b:
    mov eax, ecx
    shl eax, 5
    add ebp, dword [eax + STATE_CADFC_W4]
    mov eax, dword [eax + STATE_CAE00_W4]
    add dword [esp + 8], eax
    inc ecx
.branch_b61:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle short .branch_b4b
    movsx edx, word [esp + 0x14]
    sub eax, edx
    lea ecx, [eax + 1]
    mov eax, ebp
    mov edx, ebp
    sar edx, 0x1f
    idiv ecx
    movsx ebx, word [STATE_8A6E_W2]
    mov dword [ebx*4 + STATE_38DC_W2], eax
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov dword [ebx*4 + STATE_38EC_W2], eax
    xor edi, edi
    movsx ecx, word [STATE_8A6E_W2]
.branch_ba6:
    movsx edx, word [esp + 0x14]
    add edx, edi
    shl edx, 5
    mov ebx, ecx
    shl ebx, 2
    sub ebx, ecx
    shl ebx, 4
    mov eax, edi
    shl eax, 2
    add eax, ebx
    mov ebx, dword [edx + STATE_CADFC_W4]
    mov dword [eax + STATE_398C_W2], ebx
    mov edx, dword [edx + STATE_CAE00_W4]
    mov dword [eax + STATE_3A4C_W2], edx
    inc edi
    cmp edi, 0xc
    jl short .branch_ba6
    mov eax, dword [esp + 0xc]
    mov word [nosplit ecx*2 + STATE_3D7C_W2], ax
    mov word [nosplit ecx*2 + STATE_38A4_W2], 0
    inc word [STATE_8A6E_W2]
    jmp near .branch_f3b
.branch_c01:
    movsx edx, word [STATE_8A6C_W2]
    mov eax, edx
    shl eax, 8
    mov ebx, dword [esp + 0xc]
    mov word [eax + STATE_3B7C_W2], bx
    mov dword [edx*4 + STATE_386C_W2], 0
    mov ebp, 0x7fffffff
    mov dword [esp + 8], ebp
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov ax, word [ecx + STATE_C2DFC_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C2DFE_W4]
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp short .branch_caa
.branch_c59:
    mov eax, ecx
    shl eax, 5
    cmp ebp, dword [eax + STATE_CADFC_W4]
    jle short .branch_c6c
    mov ebp, dword [eax + STATE_CADFC_W4]
.branch_c6c:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_c81
    mov dword [esp + 8], edx
.branch_c81:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_c96
    mov dword [esp + 4], edx
.branch_c96:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [esp]
    jle short .branch_ca9
    mov dword [esp], edx
.branch_ca9:
    inc ecx
.branch_caa:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle short .branch_c59
    movsx ecx, word [esp + 0x14]
    jmp near .branch_d41
.branch_cbd:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CAE18_W4], 5
    jne near .branch_d40
    cmp ebp, dword [eax + STATE_CADFC_W4]
    jge short .branch_d10
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [esp + 8]
    jle short .branch_d10
    mov edx, dword [eax + STATE_CADFC_W4]
    cmp edx, dword [esp + 4]
    jge short .branch_d10
    mov edx, dword [eax + STATE_CAE00_W4]
    cmp edx, dword [esp]
    jge short .branch_d10
    movsx edx, word [STATE_8A6C_W2]
    mov eax, dword [eax + STATE_CADFC_W4]
    mov dword [edx*4 + STATE_387C_W2], eax
    jmp short .branch_d40
.branch_d10:
    mov ebx, ecx
    shl ebx, 5
    movsx edx, word [STATE_8A6C_W2]
    mov eax, edx
    mov esi, dword [edx*4 + STATE_386C_W2]
    shl esi, 2
    shl edx, 5
    add edx, esi
    mov ebx, dword [ebx + STATE_CADFC_W4]
    mov dword [edx + STATE_3B3C_W2], ebx
    inc dword [eax*4 + STATE_386C_W2]
.branch_d40:
    inc ecx
.branch_d41:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle near .branch_cbd
    mov ecx, 1
    jmp short .branch_d97
.branch_d55:
    xor edi, edi
    jmp short .branch_d92
.branch_d59:
    movsx edx, word [STATE_8A6C_W2]
    shl edx, 5
    mov eax, ecx
    shl eax, 2
    add eax, edx
    mov ebx, edi
    shl ebx, 2
    add edx, ebx
    mov ebx, dword [eax + STATE_3B3C_W2]
    cmp ebx, dword [edx + STATE_3B3C_W2]
    jge short .branch_d91
    mov esi, dword [edx + STATE_3B3C_W2]
    mov dword [eax + STATE_3B3C_W2], esi
    mov dword [edx + STATE_3B3C_W2], ebx
.branch_d91:
    inc edi
.branch_d92:
    cmp edi, ecx
    jl short .branch_d59
    inc ecx
.branch_d97:
    movsx eax, word [STATE_8A6C_W2]
    shl eax, 2
    cmp ecx, dword [eax + STATE_386C_W2]
    jl short .branch_d55
    mov dword [eax + STATE_3874_W2], 0
    xor ecx, ecx
    jmp short .branch_df8
.branch_db7:
    mov esi, eax
    shl esi, 5
    mov eax, ecx
    mov eax, dword [esi + eax*4 + STATE_3B3C_W2]
    sub eax, dword [edx + STATE_387C_W2]
    call FUNCTION_253F9
    mov ebx, eax
    mov eax, dword [edx + STATE_3874_W2]
    shl eax, 2
    mov eax, dword [esi + eax + STATE_3B3C_W2]
    sub eax, dword [edx + STATE_387C_W2]
    call FUNCTION_253F9
    cmp ebx, eax
    jge short .branch_df7
    mov dword [edx + STATE_3874_W2], ecx
.branch_df7:
    inc ecx
.branch_df8:
    movsx eax, word [STATE_8A6C_W2]
    mov edx, eax
    shl edx, 2
    cmp ecx, dword [edx + STATE_386C_W2]
    jl short .branch_db7
    mov dword [edx + STATE_3844_W2], ebp
    mov ebx, dword [esp + 8]
    mov dword [edx + STATE_3854_W2], ebx
    mov ebx, dword [esp + 4]
    mov dword [edx + STATE_384C_W2], ebx
    mov ebx, dword [esp]
    mov dword [edx + STATE_385C_W2], ebx
    mov word [nosplit eax*2 + STATE_86F4_W2], 1
    xor ecx, ecx
    jmp near .branch_f08
.branch_e40:
    cmp ecx, dword [esp + 0xc]
    je near .branch_f07
    mov ebx, ecx
    shl ebx, 5
    mov ax, word [ebx + STATE_C2DFC_W4]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    movsx edx, word [STATE_8A6C_W2]
    shl edx, 2
    mov esi, dword [eax + STATE_CADFC_W4]
    cmp esi, dword [edx + STATE_3844_W2]
    jle near .branch_f07
    mov esi, dword [eax + STATE_CAE00_W4]
    cmp esi, dword [edx + STATE_3854_W2]
    jle near .branch_f07
    mov esi, dword [eax + STATE_CADFC_W4]
    cmp esi, dword [edx + STATE_384C_W2]
    jge short .branch_f07
    mov eax, dword [eax + STATE_CAE00_W4]
    cmp eax, dword [edx + STATE_385C_W2]
    jge short .branch_f07
    cmp dword [ebx + STATE_C2E18_W4], 0x10
    jne short .branch_ebb
    mov dword [ebx + STATE_C2E18_W4], 0x11
.branch_ebb:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [esp + 0xc]
    shl edx, 5
    mov ebx, dword [eax + STATE_C2E10_W4]
    cmp ebx, dword [edx + STATE_C2E10_W4]
    je short .branch_ee3
    or byte [eax + STATE_C2E00_W4], 0x40
    or byte [eax + STATE_C2E0C_W4], 0x40
.branch_ee3:
    movsx edx, word [STATE_8A6C_W2]
    mov eax, edx
    movsx ebx, word [nosplit edx*2 + STATE_86F4_W2]
    shl edx, 8
    mov word [nosplit edx + ebx*2 + STATE_3B7C_W2], cx
    inc word [nosplit eax*2 + STATE_86F4_W2]
.branch_f07:
    inc ecx
.branch_f08:
    movsx eax, word [STATE_EC5C6_W4]
    cmp ecx, eax
    jl near .branch_e40
    movsx eax, word [STATE_8A6C_W2]
    mov dword [eax*4 + STATE_3864_W2], 0x40
    mov dword [eax*4 + STATE_383C_W2], 0x2d0
    inc word [STATE_8A6C_W2]
.branch_f3b:
    inc dword [esp + 0xc]
.branch_f3f:
    movsx eax, word [STATE_EC5C6_W4]
    cmp eax, dword [esp + 0xc]
    jg near .branch_520
    mov word [STATE_8A76_W2], 0
    mov dword [esp + 0xc], 0
    jmp short .branch_f95
.branch_f63:
    mov eax, dword [esp + 0xc]
    shl eax, 5
    cmp dword [eax + STATE_CAE18_W4], 1
    jne short .branch_f91
    mov dx, word [STATE_8A76_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_4584_W2], bx
    inc edx
    mov word [STATE_8A76_W2], dx
.branch_f91:
    inc dword [esp + 0xc]
.branch_f95:
    movsx eax, word [STATE_EC5C4_W4]
    cmp eax, dword [esp + 0xc]
    jg short .branch_f63
    mov dword [esp + 0xc], 0
.branch_faa:
    mov eax, dword [esp + 0xc]
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    shl ebx, 3
    cmp word [ebx + STATE_9AE1A_W4], 0x20
    jge near .branch_11a0
    mov ax, word [ebx + STATE_9AE0C_W4]
    cmp ax, strict word 0x700
    jb short .branch_fff
    jbe near .branch_1049
    cmp ax, strict word 0x900
    jb short .branch_ff4
    jbe near .branch_108e
    cmp ax, strict word 0xa00
    je near .branch_10af
    jmp near .branch_10f4
.branch_ff4:
    cmp ax, strict word 0x800
    je short .branch_106d
    jmp near .branch_10f4
.branch_fff:
    cmp ax, strict word 0x582
    jb short .branch_1016
    jbe near .branch_10d0
    cmp ax, strict word 0x600
    je short .branch_1025
    jmp near .branch_10f4
.branch_1016:
    cmp ax, strict word 0xe8
    je near .branch_10d0
    jmp near .branch_10f4
.branch_1025:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1AA3A
    mov dword [ebx + STATE_9AE1C_W4], 0x18
    inc word [STATE_873E_W2]
    jmp near .branch_10f4
.branch_1049:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1AA3A
    mov dword [ebx + STATE_9AE1C_W4], 0x30
    inc word [STATE_8740_W2]
    jmp near .branch_10f4
.branch_106d:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1AA3A
    mov dword [ebx + STATE_9AE1C_W4], 0x48
    inc word [STATE_8742_W2]
    jmp short .branch_10f4
.branch_108e:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1AA3A
    mov dword [ebx + STATE_9AE1C_W4], 0xf0
    inc word [STATE_8744_W2]
    jmp short .branch_10f4
.branch_10af:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1AA3A
    mov dword [ebx + STATE_9AE1C_W4], 0x1e0
    inc word [STATE_8746_W2]
    jmp short .branch_10f4
.branch_10d0:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1AA3A
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x270f
.branch_10f4:
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x640
    jb short .branch_1135
    jbe short .branch_1151
    cmp ax, strict word 0x800
    jb short .branch_1127
    jbe short .branch_1151
    cmp ax, strict word 0x900
    jb short .branch_1164
    jbe short .branch_1151
    cmp ax, strict word 0xa00
.branch_1123:
    je short .branch_1151
    jmp short .branch_1164
.branch_1127:
    cmp ax, strict word 0x6a4
    jb short .branch_1164
    jbe short .branch_1151
    cmp ax, strict word 0x700
    jmp short .branch_1123
.branch_1135:
    cmp ax, strict word 0xe8
    jb short .branch_114b
    jbe short .branch_1151
    cmp ax, strict word 0x582
    jb short .branch_1164
    jbe short .branch_1151
    cmp ax, strict word 0x600
    jmp short .branch_1123
.branch_114b:
    cmp ax, strict word 0x32
    jne short .branch_1164
.branch_1151:
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    or byte [eax*8 + STATE_9AE08_W4], 1
.branch_1164:
    cmp word [STATE_175B_W2], 6
    jne short .branch_11a0
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    mov ecx, 0x1e
    mov edi, CODE_24F0_W2
    db 0xf2, 0x66, 0xaf ; repne scasw  (original prefix order)
    jmp dword cs:[ecx*4 + CODE_252A_W2]
.branch_1196:
    movsx eax, word [esp + 0xc]
    call FUNCTION_1A816
.branch_11a0:
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x400
    jl near .branch_faa
    mov dword [esp + 0xc], 0
.branch_11ba:
    mov eax, dword [esp + 0xc]
    mov byte [eax + STATE_828DC_W4], 0xff
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x80
    jl short .branch_11ba
    mov dword [esp + 0xc], 0
.branch_11db:
    mov eax, dword [esp + 0xc]
    mov byte [eax + STATE_826DC_W4], 0xff
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x80
    jl short .branch_11db
    mov byte [STATE_EC5E3_W4], 1
    mov eax, dword [STATE_8808_W2]
    mov dword [STATE_8708_W2], eax
    movsx eax, word [STATE_1838_W2]
    movsx edx, word [nosplit eax*2 + STATE_8714_W2]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov dword [esp + 4], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 8], ebx
    add eax, ebx
    dec eax
    mov dword [esp], eax
    mov eax, ebp
    mov edx, ebx
    mov ebx, dword [esp + 4]
    mov ecx, dword [esp]
    call FUNCTION_20A72
    add esp, 0x18
    jmp near .branch_962a
.branch_1267:
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x54
    mov ebx, eax
    mov ecx, 0x14
    mov edi, esp
    mov esi, CODE_10_W2
    rep movsd
    movsb
    cmp ax, strict word 4
    jb short .branch_12b9
    jbe short .branch_12e2
    cmp ax, strict word 7
    jb short .branch_12ae
    jbe near .branch_12f0
    cmp ax, strict word 0xa
    jb near .branch_1342
    jbe short .branch_12f7
    cmp ax, strict word 0x63
    je near .branch_1317
    jmp near .branch_1342
.branch_12ae:
    cmp ax, strict word 6
    je short .branch_12e9
    jmp near .branch_1342
.branch_12b9:
    cmp ax, strict word 1
    jb near .branch_1342
    jbe short .branch_12cd
    cmp ax, strict word 2
    jbe short .branch_12d4
    jmp short .branch_12db
.branch_12cd:
    push strict dword STATE_2D9_W2
    jmp short .branch_1335
.branch_12d4:
    push strict dword STATE_310_W2
    jmp short .branch_1335
.branch_12db:
    push strict dword STATE_346_W2
    jmp short .branch_1335
.branch_12e2:
    push strict dword STATE_37D_W2
    jmp short .branch_1335
.branch_12e9:
    push strict dword STATE_3B2_W2
    jmp short .branch_1335
.branch_12f0:
    push strict dword STATE_3FF_W2
    jmp short .branch_1335
.branch_12f7:
    mov eax, edx
    call FUNCTION_25234
    shr eax, 1
    mov ecx, 0x28
    sub ecx, eax
    mov eax, ecx
    mov ecx, esp
    add eax, ecx
    call FUNCTION_251FC
    mov eax, esp
    push eax
    jmp short .branch_1335
.branch_1317:
    mov eax, edx
    call FUNCTION_25234
    shr eax, 1
    mov ecx, 0x28
    sub ecx, eax
    mov eax, ecx
    mov ecx, esp
    add eax, ecx
    call FUNCTION_251FC
    mov eax, esp
    push eax
.branch_1335:
    push strict dword STATE_698C_W2
    call FUNCTION_2540E
    add esp, 8
.branch_1342:
    mov eax, 3
    int 0x10
    push strict dword STATE_440_W2
    call FUNCTION_239BE
    add esp, 4
    push strict dword STATE_491_W2
    call FUNCTION_239BE
    add esp, 4
    push strict dword STATE_698C_W2
    push strict dword STATE_4E3_W2
    call FUNCTION_239BE
    add esp, 8
    push strict dword STATE_4E7_W2
    call FUNCTION_239BE
    add esp, 4
    push strict dword STATE_539_W2
    call FUNCTION_239BE
    add esp, 4
    cmp bx, 0x63
    je short .branch_13d4
    cmp word [STATE_1765_W2], 0
    je short .branch_13bc
    mov eax, 0x3e8
    call .branch_cf2d
    xor eax, eax
    xor edx, edx
    call FUNCTION_100CA
    call FUNCTION_532
    call FUNCTION_15DBB
.branch_13bc:
    cmp dword [STATE_16B4_W2], 0
    je short .branch_13ca
    call FUNCTION_22BE6
.branch_13ca:
    mov eax, 0x63
    jmp near FUNCTION_239E3
.branch_13d4:
    cmp byte [STATE_9ACFD_W4], 0
    jne short .branch_140a
    cmp byte [STATE_9AD18_W4], 0
    jne short .branch_140a
    cmp byte [STATE_9AD98_W4], 0
    jne short .branch_140a
    cmp byte [STATE_9AD35_W4], 0
    jne short .branch_140a
    cmp byte [STATE_9AD34_W4], 0
    jne short .branch_140a
    cmp byte [STATE_9AD19_W4], 0
    je short .branch_13d4
.branch_140a:
    add esp, 0x54
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_1412:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 4
    push eax
    cwde
    add eax, eax
    cmp word [eax + STATE_872C_W2], 0
    jl near .branch_1acc
    mov dx, word [eax + STATE_872C_W2]
    cmp dx, word [STATE_EC5C6_W4]
    jge near .branch_1acc
    movsx esi, dx
    movsx esi, word [nosplit esi*2 + STATE_EB55A_W4]
    movsx ecx, word [esp]
.branch_144f:
    cmp esi, -1
    je near .branch_1acc
    movsx eax, word [nosplit esi*2 + STATE_86AFC_W4]
    mov dword [esp + 4], eax
    mov edx, ecx
    shl edx, 2
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    mov eax, dword [edx + STATE_493C_W2]
    sub eax, dword [edi + STATE_9ADFC_W4]
    call FUNCTION_253F9
    mov ebx, eax
    mov eax, dword [edx + STATE_494C_W2]
    sub eax, dword [edi + STATE_9AE00_W4]
    call FUNCTION_253F9
    add eax, ebx
    cmp eax, strict dword 0x200
    jge near .branch_1ac3
    movsx eax, word [edi + STATE_9AE0C_W4]
    movsx eax, word [nosplit eax*2 + STATE_8CAFC_W4]
    sar eax, 1
    mov ebx, dword [edi + STATE_9AE04_W4]
    sar ebx, 8
    sub ebx, eax
    mov eax, dword [edx + STATE_495C_W2]
    sar eax, 8
    sub eax, ebx
    call FUNCTION_253F9
    cmp eax, 0x28
    jg near .branch_1ac3
    mov ax, word [edi + STATE_9AE0C_W4]
    cmp ax, strict word 0x2be
    jb near .branch_1578
    jbe near .branch_177e
    cmp ax, strict word 0x2c7
    jb short .branch_153a
    jbe near .branch_19de
    cmp ax, strict word 0x2ca
    jb short .branch_152b
    jbe near .branch_1a8e
    cmp ax, strict word 0x2d0
    jb near .branch_1ac3
    cmp ax, strict word 0x2d5
    jbe near .branch_15e9
    cmp ax, strict word 0x2d7
    je near .branch_1684
    jmp near .branch_1ac3
.branch_152b:
    cmp ax, strict word 0x2c8
    jbe near .branch_1a1c
    jmp near .branch_1a57
.branch_153a:
    cmp ax, strict word 0x2c2
    jb short .branch_155f
    jbe near .branch_17f3
    cmp ax, strict word 0x2c3
    jbe near .branch_17fa
    cmp ax, strict word 0x2c6
    je near .branch_19a0
    jmp near .branch_1ac3
.branch_155f:
    cmp ax, strict word 0x2bf
    jbe near .branch_1785
    cmp ax, strict word 0x2c1
    je near .branch_17cb
    jmp near .branch_1ac3
.branch_1578:
    cmp ax, strict word 0x25e
    jb short .branch_15b4
    jbe near .branch_187a
    cmp ax, strict word 0x261
    jb short .branch_15a5
    jbe near .branch_18fb
    cmp ax, strict word 0x2bc
    jb near .branch_1ac3
    jbe near .branch_1750
    jmp near .branch_1777
.branch_15a5:
    cmp ax, strict word 0x25f
    jbe near .branch_18a7
    jmp near .branch_18d1
.branch_15b4:
    cmp ax, strict word 0x25b
    jb short .branch_15cf
    jbe near .branch_1959
    cmp ax, strict word 0x25c
    jbe near .branch_1820
    jmp near .branch_184d
.branch_15cf:
    cmp ax, strict word 0x259
    jb near .branch_1ac3
    jbe near .branch_1925
    mov edx, 0x1e
    jmp near .branch_192a
.branch_15e9:
    call FUNCTION_253BE
    mov edx, eax
    mov ebx, 0x64
    sar edx, 0x1f
    idiv ebx
    add edx, 0x3c
    movsx edx, dx
    mov eax, ecx
    call FUNCTION_20D3
    call FUNCTION_253BE
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    add edx, 0x3c
    movsx edx, dx
    mov eax, ecx
    call FUNCTION_227E
    mov eax, 0x32
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    mov eax, 0x1d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    mov eax, 0x32
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    mov eax, 0x1d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    inc word [STATE_182C_W2]
    cmp word [edi + STATE_9AE0C_W4], strict word 0x2d5
    jne near .branch_1ac3
    mov word [STATE_182A_W2], 1
    jmp near .branch_1ac3
.branch_1684:
    mov eax, ecx
    mov edx, 1
    mov ebx, 0x1e
    call FUNCTION_220A
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_58A
    mov eax, ecx
    mov edx, 2
    mov ebx, 0x1e
    call FUNCTION_220A
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_58A
    mov eax, ecx
    mov edx, 3
    mov ebx, 0x1e
    call FUNCTION_220A
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_58A
    mov eax, ecx
    mov edx, 4
    mov ebx, 0x1e
    call FUNCTION_220A
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_58A
    mov eax, ecx
    mov edx, 5
    mov ebx, 0x1e
    call FUNCTION_220A
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_58A
    mov eax, ecx
    mov edx, 6
    mov ebx, 0x1e
    call FUNCTION_220A
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    jmp near .branch_1947
.branch_1750:
    mov edx, 0x32
.branch_1755:
    movsx eax, word [esp]
    call FUNCTION_20D3
    test eax, eax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x32
    jmp near .branch_1947
.branch_1777:
    mov edx, 0x20
    jmp short .branch_1755
.branch_177e:
    mov edx, 0x10
    jmp short .branch_1755
.branch_1785:
    mov edx, 8
    movsx eax, word [esp]
    call FUNCTION_20D3
    test eax, eax
    je near .branch_1ac3
    mov ebx, 0x32
    mov edx, 8
    mov eax, ebx
    call FUNCTION_58A
    mov ebx, 0x32
    xor edx, edx
    mov eax, ebx
    call FUNCTION_58A
    mov ebx, 0x32
    mov edx, 0x10
    mov eax, ebx
    jmp near .branch_1947
.branch_17cb:
    mov edx, 0x19
.branch_17d0:
    movsx eax, word [esp]
    call FUNCTION_227E
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x1d
    jmp near .branch_1947
.branch_17f3:
    mov edx, 0xc
    jmp short .branch_17d0
.branch_17fa:
    mov eax, ecx
    mov edx, 5
    call FUNCTION_227E
    test ax, ax
    je near .branch_1ac3
    mov eax, 0x1d
    xor edx, edx
    mov ebx, 0xa
    jmp near .branch_1947
.branch_1820:
    mov ebx, 0xc
    mov edx, 1
    movsx eax, word [esp]
    call FUNCTION_220A
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x38
    jmp near .branch_1947
.branch_184d:
    mov ebx, 0xa
    mov edx, 2
    movsx eax, word [esp]
    call FUNCTION_220A
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x1a
    jmp near .branch_1947
.branch_187a:
    mov ebx, 0xa
    mov edx, 3
    movsx eax, word [esp]
    call FUNCTION_220A
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x1b
    jmp near .branch_1947
.branch_18a7:
    mov ebx, 8
    mov edx, 4
    movsx eax, word [esp]
    call FUNCTION_220A
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x20
    jmp short .branch_1947
.branch_18d1:
    mov ebx, 6
    mov edx, 5
    movsx eax, word [esp]
    call FUNCTION_220A
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x23
    jmp short .branch_1947
.branch_18fb:
    mov ebx, 3
    mov edx, 6
    movsx eax, word [esp]
    call FUNCTION_220A
    test ax, ax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x5a
    jmp short .branch_1947
.branch_1925:
    mov edx, 0xa
.branch_192a:
    movsx eax, word [esp]
    call FUNCTION_20D3
    test eax, eax
    je near .branch_1ac3
    mov ebx, 0xa
    xor edx, edx
.branch_1942:
    mov eax, 0x33
.branch_1947:
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    jmp near .branch_1ac3
.branch_1959:
    mov edx, 0x64
    movsx eax, word [esp]
    call FUNCTION_20D3
    test eax, eax
    je near .branch_1ac3
    mov ebx, 0xa
    mov edx, 8
    mov eax, 0x33
    call FUNCTION_58A
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x33
    call FUNCTION_58A
    mov ebx, 0xa
    mov edx, 0x18
    jmp short .branch_1942
.branch_19a0:
    cmp word [STATE_1707_W2], 0
    jne near .branch_1ac3
    mov eax, ecx
    mov edx, 0x19
    call FUNCTION_227E
    mov eax, 0x3a
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    mov word [STATE_1707_W2], 1
    jmp near .branch_1ac3
.branch_19de:
    cmp word [STATE_1709_W2], 0
    jne near .branch_1ac3
    mov eax, ecx
    mov edx, 0x23
    call FUNCTION_227E
    mov eax, 0x3b
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    mov word [STATE_1709_W2], 1
    jmp near .branch_1ac3
.branch_1a1c:
    cmp word [STATE_170B_W2], 0
    jne near .branch_1ac3
    mov eax, ecx
    mov edx, 0x32
    call FUNCTION_227E
    mov eax, 0x3c
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    mov word [STATE_170B_W2], 1
    jmp short .branch_1ac3
.branch_1a57:
    cmp word [STATE_170D_W2], 0
    jne short .branch_1ac3
    mov eax, ecx
    mov edx, 0x4b
    call FUNCTION_227E
    mov eax, 0x3d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    mov word [STATE_170D_W2], 1
    jmp short .branch_1ac3
.branch_1a8e:
    cmp word [STATE_170F_W2], 0
    jne short .branch_1ac3
    mov eax, ecx
    mov edx, 0x64
    call FUNCTION_227E
    mov eax, 0x3e
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, si
    call FUNCTION_1A816
    mov word [STATE_170F_W2], 1
.branch_1ac3:
    mov esi, dword [esp + 4]
    jmp near .branch_144f
.branch_1acc:
    add esp, 8
    jmp near .branch_962b
; Symbolic code-pointer dispatch table
    dd CODE_4017_W2
    dd CODE_41F3_W2
    dd CODE_41F3_W2
    dd CODE_41F3_W2
    dd CODE_41F3_W2
    dd CODE_41F3_W2
    dd CODE_41F3_W2
    dd CODE_4376_W2
    dd CODE_4376_W2
    dd CODE_44AF_W2
    dd CODE_45E1_W2
    dd CODE_4743_W2
    dd CODE_4A17_W2
    dd CODE_433A_W2
    dd CODE_4344_W2
    dd CODE_434E_W2
    dd CODE_4358_W2
    dd CODE_4362_W2
    dd CODE_436C_W2
.branch_1b20:
    push esi
    push edi
    push ebp
    sub esp, 0x20
    push eax
    mov esi, edx
    mov edi, ebx
    cmp byte [esp + 0x40], 0xc
    ja near .branch_274f
    movzx eax, byte [esp + 0x40]
    jmp dword cs:[eax*4 + CODE_3FA8_W2]
.branch_1b43:
    mov eax, 0x64
    sub eax, dword [esp + 0x38]
    imul edx, eax, 0x7d0
    lea eax, [esp + 4]
    push eax
    lea eax, [esp + 0xc]
    push eax
    lea eax, [esp + 0x14]
    push eax
    lea eax, [esp + 0x24]
    push eax
    lea eax, [esp + 0x30]
    push eax
    lea eax, [esp + 0x30]
    push eax
    push edx
    movsx ebp, word [esp + 0x50]
    lea eax, [ebp + 0x800]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    push eax
    lea eax, [ebp + 0xa00]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    push eax
    movsx eax, word [esp + 0x60]
    mov dword [esp + 0x34], eax
    mov eax, esi
    mov edx, ebx
    mov ebx, ecx
    mov ecx, dword [esp + 0x34]
    call FUNCTION_1ADA7
    cmp word [esp + 0x20], 0
    jle near .branch_1cec
    cmp word [esp + 0x1c], 0
    jle near .branch_1cec
    cmp word [esp + 0x18], 0
    jge near .branch_1cec
    mov eax, dword [esp + 0xc]
    sub eax, esi
    call FUNCTION_253F9
    mov edx, eax
    mov eax, dword [esp + 8]
    sub eax, edi
    call FUNCTION_253F9
    add eax, edx
    cmp eax, strict dword 0x258
    jge near .branch_1cec
    movsx eax, word [esp + 0x1c]
    mov edx, 3
    call FUNCTION_1A6C3
    mov ecx, eax
    mov edx, eax
    shl edx, 2
    add edx, eax
    mov eax, dword [esp + 0xc]
    mov dword [edx*8 + STATE_9ADFC_W4], eax
    mov eax, dword [esp + 8]
    mov dword [edx*8 + STATE_9AE00_W4], eax
    mov eax, dword [esp + 4]
    add eax, strict dword 0xa00
    mov dword [edx*8 + STATE_9AE04_W4], eax
    mov byte [edx*8 + STATE_9AE08_W4], 2
    mov word [edx*8 + STATE_9AE0C_W4], 0x53d
    mov byte [edx*8 + STATE_9AE09_W4], 0xfc
    mov byte [edx*8 + STATE_9AE0A_W4], 0x28
    mov byte [edx*8 + STATE_9AE0B_W4], 0x28
    mov eax, dword [esp + 0x34]
    mov word [edx*8 + STATE_9AE0E_W4], ax
    mov word [edx*8 + STATE_9AE10_W4], 0
    mov word [edx*8 + STATE_9AE12_W4], 0
    mov word [edx*8 + STATE_9AE14_W4], 0
    mov eax, dword [esp]
    add ah, 0x10
    mov word [edx*8 + STATE_9AE16_W4], ax
    mov dword [edx*8 + STATE_9AE1C_W4], 0x3f
    push 4
    push 1
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    movsx ebx, word [nosplit ebp*2 + STATE_99CFC_W4]
    sar ebx, 7
    neg ebx
    lea edx, [ebp + 0x200]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 7
    neg edx
    mov eax, ecx
    xor ecx, ecx
    call FUNCTION_1A44E
.branch_1cec:
    movsx eax, word [esp]
    inc word [nosplit eax*2 + STATE_8794_W2]
    mov byte [nosplit eax*2 + STATE_8795_W2], 0
    and byte [nosplit eax*2 + STATE_8794_W2], 3
    movsx eax, word [nosplit eax*2 + STATE_8794_W2]
    add eax, 0x2d
.branch_1d13:
    xor edx, edx
    mov ebx, 0xa
    jmp near .branch_1fca
.branch_1d1f:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov dword [eax + STATE_9ADFC_W4], esi
    mov dword [eax + STATE_9AE00_W4], edi
    add ecx, strict dword 0xd00
    mov dword [eax + STATE_9AE04_W4], ecx
    mov byte [eax + STATE_9AE08_W4], 0
    movsx edx, word [esp]
    movsx edx, word [nosplit edx*2 + STATE_87F0_W2]
    mov dx, word [nosplit edx*2 + STATE_1719_W2]
    add edx, 6
    mov word [eax + STATE_9AE0C_W4], dx
    mov byte [eax + STATE_9AE09_W4], 0xe8
    mov byte [eax + STATE_9AE0A_W4], 0x40
    mov byte [eax + STATE_9AE0B_W4], 0x40
    mov edx, dword [esp + 0x34]
    mov word [eax + STATE_9AE0E_W4], dx
    movsx ebx, dx
    lea edx, [ebx + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax + STATE_9AE10_W4], dx
    lea edx, [ebx + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax + STATE_9AE12_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    shl edx, 6
    mov word [eax + STATE_9AE14_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax + STATE_9AE16_W4], dx
    cmp byte [esp + 0x40], 4
    jae short .branch_1e05
    movzx edx, byte [esp + 0x40]
    add edx, 4
    jmp short .branch_1e10
.branch_1e05:
    movzx edx, byte [esp + 0x40]
    shl edx, 3
    sub edx, 0x18
.branch_1e10:
    mov dword [eax + STATE_9AE1C_W4], edx
    movzx ax, byte [esp + 0x40]
    movsx edx, ax
    movsx ecx, word [esp]
    mov eax, ecx
    mov ebx, 0xffffffff
    call FUNCTION_220A
    movzx eax, byte [esp + 0x40]
    cmp word [nosplit eax*2 + STATE_16F7_W2], 0
    jne short .branch_1e4d
    mov ax, word [STATE_16C1_W2]
    mov word [nosplit ecx*2 + STATE_87F0_W2], ax
.branch_1e4d:
    mov al, byte [esp + 0x40]
    dec al
    cmp al, 5
    ja near .branch_274f
    movzx eax, al
    jmp dword cs:[eax*4 + CODE_3FDC_W2]
.branch_1e66:
    mov eax, 0x50
    jmp near .branch_1d13
.branch_1e70:
    mov eax, 0x51
    jmp near .branch_1d13
.branch_1e7a:
    mov eax, 0x52
    jmp near .branch_1d13
.branch_1e84:
    mov eax, 0x53
    jmp near .branch_1d13
.branch_1e8e:
    mov eax, 0x54
    jmp near .branch_1d13
.branch_1e98:
    mov eax, 0x55
    jmp near .branch_1d13
.branch_1ea2:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9ADFC_W4], esi
    mov dword [eax*8 + STATE_9AE00_W4], edi
    add ecx, strict dword 0xe00
    mov dword [eax*8 + STATE_9AE04_W4], ecx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    movsx ebx, word [esp]
    movsx edx, word [nosplit ebx*2 + STATE_87F0_W2]
    mov dx, word [nosplit edx*2 + STATE_1719_W2]
    add edx, 9
    mov word [eax*8 + STATE_9AE0C_W4], dx
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x30
    mov byte [eax*8 + STATE_9AE0B_W4], 0x30
    mov edx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    movsx esi, dx
    lea edx, [esi + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9AE10_W4], dx
    lea edx, [esi + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9AE12_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov word [eax*8 + STATE_9AE14_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9AE16_W4], dx
    movzx edx, byte [esp + 0x40]
    shl edx, 3
    sub edx, 0x30
    mov dword [eax*8 + STATE_9AE1C_W4], edx
    mov eax, ebx
    mov edx, 0xfffffffe
    call FUNCTION_227E
    mov word [nosplit ebx*2 + STATE_87A8_W2], 0
    cmp byte [esp + 0x40], 7
    jne short .branch_1fd4
    mov eax, 0x39
.branch_1fc6:
    xor edx, edx
    xor ebx, ebx
.branch_1fca:
    call FUNCTION_58A
    jmp near .branch_274f
.branch_1fd4:
    mov eax, 0x3a
    jmp short .branch_1fc6
.branch_1fdb:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    xor ebx, ebx
    add word [esp + 0x34], strict word 0x740
.branch_1ff5:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9ADFC_W4], esi
    mov dword [eax*8 + STATE_9AE00_W4], edi
    lea edx, [ecx + 0x1400]
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0x4b3
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x18
    mov byte [eax*8 + STATE_9AE0B_W4], 0x18
    mov edx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    movsx edx, dx
    add edx, strict dword 0x200
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9AE10_W4], dx
    mov edx, dword [esp + 0x34]
    and dh, 7
    movsx edx, dx
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9AE12_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov word [eax*8 + STATE_9AE14_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 5
    add word [esp + 0x34], 0x40
    inc ebx
    cmp bx, 7
    jl near .branch_1ff5
    movsx ebx, word [esp]
    mov eax, ebx
    mov edx, 0xfffffff9
    call FUNCTION_227E
    mov word [nosplit ebx*2 + STATE_87A8_W2], 0
    mov eax, 0x3b
    jmp near .branch_1fc6
.branch_210d:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    xor ebx, ebx
    movsx eax, word [esp + 0x34]
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 4
    add esi, eax
    mov eax, dword [esp + 0x34]
    and ah, 7
    cwde
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 4
    add edi, eax
    add byte [esp + 0x35], 5
.branch_2156:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9ADFC_W4], esi
    mov dword [eax*8 + STATE_9AE00_W4], edi
    lea edx, [ecx + 0x1400]
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0x4be
    mov byte [eax*8 + STATE_9AE09_W4], 0xe8
    mov byte [eax*8 + STATE_9AE0A_W4], 0x18
    mov byte [eax*8 + STATE_9AE0B_W4], 0x18
    mov edx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    movsx edx, dx
    add edx, strict dword 0x200
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 6
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9AE10_W4], dx
    mov edx, dword [esp + 0x34]
    and dh, 7
    movsx edx, dx
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 6
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9AE12_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov word [eax*8 + STATE_9AE14_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0xa
    add word [esp + 0x34], strict word 0xc0
    inc ebx
    cmp bx, 9
    jl near .branch_2156
    movsx ebx, word [esp]
    mov eax, ebx
    mov edx, 0xfffffff6
    call FUNCTION_227E
    mov word [nosplit ebx*2 + STATE_87A8_W2], 0
    mov eax, 0x3c
    jmp near .branch_1fc6
.branch_226f:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    movsx eax, word [esp]
    add eax, eax
    cmp word [eax + STATE_878C_W2], 5
    je short .branch_229a
    cmp word [eax + STATE_878C_W2], 6
    jne short .branch_22a8
.branch_229a:
    mov eax, 0x3d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_22a8:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    movsx eax, word [esp + 0x34]
    mov dword [esp + 0x10], eax
    add eax, strict dword 0xb00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 5
    lea ebx, [esi + eax]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9ADFC_W4], ebx
    mov edx, dword [esp + 0x10]
    add edx, strict dword 0x900
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    add edx, edi
    mov dword [eax*8 + STATE_9AE00_W4], edx
    lea edx, [ecx + 0x2000]
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    movsx edx, word [esp]
    add edx, edx
    mov ebx, 0x4c9
    add bx, word [edx + STATE_878C_W2]
    mov word [eax*8 + STATE_9AE0C_W4], bx
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x20
    mov byte [eax*8 + STATE_9AE0B_W4], 0x20
    mov ebx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9AE0E_W4], bx
    mov ebx, dword [esp + 0x10]
    add ebx, strict dword 0xa00
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_99CFC_W4]
    sar ebx, 8
    mov dword [esp + 0x14], ebx
    mov ebx, dword [esp + 0x14]
    mov word [eax*8 + STATE_9AE10_W4], bx
    mov ebx, dword [esp + 0x10]
    add ebx, strict dword 0x800
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_99CFC_W4]
    sar ebx, 8
    mov dword [esp + 0x14], ebx
    mov ebx, dword [esp + 0x14]
    mov word [eax*8 + STATE_9AE12_W4], bx
    mov ebx, 0x64
    sub ebx, dword [esp + 0x38]
    imul ebx, ebx, 0x32
    mov word [eax*8 + STATE_9AE14_W4], bx
    mov ebx, dword [esp]
    add bh, 0x10
    mov word [eax*8 + STATE_9AE16_W4], bx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x30
    inc word [edx + STATE_878C_W2]
    cmp word [edx + STATE_878C_W2], 8
    jle short .branch_23fc
    mov word [edx + STATE_878C_W2], 0
.branch_23fc:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    movsx ebx, word [esp + 0x34]
    lea eax, [ebx + 0x900]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 5
    add esi, eax
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9ADFC_W4], esi
    lea edx, [ebx + 0x700]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    add edi, edx
    mov dword [eax*8 + STATE_9AE00_W4], edi
    add ecx, strict dword 0x2000
    mov dword [eax*8 + STATE_9AE04_W4], ecx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    movsx edx, word [esp]
    add edx, edx
    mov ecx, 0x4c9
    add cx, word [edx + STATE_878C_W2]
    mov word [eax*8 + STATE_9AE0C_W4], cx
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x20
    mov byte [eax*8 + STATE_9AE0B_W4], 0x20
    mov ecx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9AE0E_W4], cx
    lea ecx, [ebx + 0xa00]
    and ecx, strict dword 0x7ff
    movsx ecx, word [nosplit ecx*2 + STATE_99CFC_W4]
    sar ecx, 8
    mov word [eax*8 + STATE_9AE10_W4], cx
    add ebx, strict dword 0x800
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_99CFC_W4]
    sar ebx, 8
    mov word [eax*8 + STATE_9AE12_W4], bx
    mov ebx, 0x64
    sub ebx, dword [esp + 0x38]
    imul ebx, ebx, 0x32
    mov word [eax*8 + STATE_9AE14_W4], bx
    mov ebx, dword [esp]
    add bh, 0x10
    mov word [eax*8 + STATE_9AE16_W4], bx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x30
    inc word [edx + STATE_878C_W2]
    cmp word [edx + STATE_878C_W2], 8
    jle short .branch_2530
    mov word [edx + STATE_878C_W2], 0
.branch_2530:
    movsx eax, word [esp]
    mov edx, 0xfffffffe
    call FUNCTION_227E
    jmp near .branch_274f
.branch_2543:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A6C3
    mov edx, eax
    mov ebp, eax
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov dword [eax + STATE_9ADFC_W4], esi
    mov dword [eax + STATE_9AE00_W4], edi
    add ecx, strict dword 0xe00
    mov dword [eax + STATE_9AE04_W4], ecx
    mov byte [eax + STATE_9AE08_W4], 0
    mov word [eax + STATE_9AE0C_W4], 0x4eb
    mov byte [eax + STATE_9AE09_W4], 0xe9
    mov byte [eax + STATE_9AE0A_W4], 0x40
    mov byte [eax + STATE_9AE0B_W4], 0x40
    movsx ebx, word [STATE_EBD5E_W4]
    cmp ebx, -1
    je near .branch_26a9
    mov edx, ebx
    shl edx, 2
    add edx, ebx
    shl edx, 3
    cmp word [edx + STATE_9AE0C_W4], strict word 0x600
    je short .branch_2601
    cmp word [edx + STATE_9AE0C_W4], strict word 0x700
    je short .branch_2601
    cmp word [edx + STATE_9AE0C_W4], strict word 0x800
    je short .branch_2601
    cmp word [edx + STATE_9AE0C_W4], strict word 0x900
    je short .branch_2601
    cmp word [edx + STATE_9AE0C_W4], strict word 0xa00
    jne near .branch_268e
.branch_2601:
    mov eax, ebx
    shl eax, 2
    add eax, ebx
    movsx edx, word [esp]
    mov ebx, dword [eax*8 + STATE_9AE00_W4]
    sub ebx, dword [edx*4 + STATE_494C_W2]
    mov eax, dword [eax*8 + STATE_9ADFC_W4]
    sub eax, dword [edx*4 + STATE_493C_W2]
    mov edx, ebx
    call FUNCTION_17140
    and ah, 7
    mov ebx, eax
    mov eax, ebp
    shl eax, 2
    add eax, ebp
    mov word [eax*8 + STATE_9AE0E_W4], bx
    movsx edx, bx
    add edx, strict dword 0xa00
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9AE10_W4], dx
    movsx edx, word [eax*8 + STATE_9AE0E_W4]
    add edx, strict dword 0x800
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9AE12_W4], dx
    jmp short .branch_26f3
.branch_268e:
    mov edx, dword [esp + 0x34]
    add edx, strict dword 0x780
    and dh, 7
    mov word [eax + STATE_9AE0E_W4], dx
    movsx ebx, word [esp + 0x34]
    jmp short .branch_26b7
.branch_26a9:
    mov edx, dword [esp + 0x34]
    mov word [eax + STATE_9AE0E_W4], dx
    movsx ebx, dx
.branch_26b7:
    lea edx, [ebx + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax + STATE_9AE10_W4], dx
    lea edx, [ebx + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    sar edx, 5
    mov word [eax + STATE_9AE12_W4], dx
.branch_26f3:
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov eax, ebp
    shl eax, 2
    add eax, ebp
    mov word [eax*8 + STATE_9AE14_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x36
    movsx ebx, word [esp]
    mov eax, ebx
    mov edx, 0xffffffec
    call FUNCTION_227E
    mov word [nosplit ebx*2 + STATE_87A8_W2], 0
    mov eax, 0x3e
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_274f:
    add esp, 0x24
    pop ebp
    pop edi
    pop esi
    ret 0x10
.branch_2758:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    push eax
    push edx
    call FUNCTION_253BE
    mov dword [esp + 8], eax
    mov dword [esp + 0x1c], 0
    cmp word [STATE_182A_W2], 1
    jne near .branch_292d
    xor ebp, ebp
    jmp near .branch_2906
.branch_2788:
    movsx esi, word [nosplit ebp*2 + STATE_942FC_W4]
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov dx, word [edx*8 + STATE_9AE0C_W4]
    cmp dx, strict word 0x700
    jb short .branch_27c4
    jbe short .branch_27e8
    cmp dx, strict word 0x900
    jb short .branch_27bd
    jbe short .branch_27e8
    cmp dx, strict word 0xa00
.branch_27b6:
    je short .branch_27e8
    jmp near .branch_28de
.branch_27bd:
    cmp dx, strict word 0x800
    jmp short .branch_27b6
.branch_27c4:
    cmp dx, strict word 0x153
    jb short .branch_27d8
    jbe near .branch_286a
    cmp dx, strict word 0x600
    jmp short .branch_27b6
.branch_27d8:
    cmp dx, strict word 0x113
    je near .branch_286a
    jmp near .branch_28de
.branch_27e8:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    cmp word [edx + STATE_9AE0C_W4], strict word 0x900
    je short .branch_2808
    cmp word [edx + STATE_9AE0C_W4], strict word 0xa00
    jne short .branch_281a
.branch_2808:
    mov edx, esi
    shl edx, 2
    add edx, esi
    add word [edx*8 + STATE_9AE0C_W4], 0x1c
    jmp short .branch_2832
.branch_281a:
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9AE0C_W4], ax
.branch_2832:
    mov edx, esi
    shl edx, 2
    add edx, esi
    and byte [edx*8 + STATE_9AE08_W4], 0xfc
    mov dword [edx*8 + STATE_9AE1C_W4], 0xf0
    mov ax, word [edx*8 + STATE_9AE0C_W4]
    mov word [edx*8 + STATE_9AE16_W4], ax
    mov eax, esi
    mov edx, 0x14
    call FUNCTION_1AA3A
    jmp short .branch_28de
.branch_286a:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    movsx ebx, word [edx + STATE_9AE0E_W4]
    movsx eax, word [esp]
    add ebx, strict dword 0xc80
    sub ebx, eax
    mov eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    lea esi, [byte ebp + ebp + 0]
    cmp eax, 3
    jg short .branch_28be
    mov eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_972FC_W4], ax
    and byte [edx + STATE_9AE08_W4], 0xfb
    jmp short .branch_28de
.branch_28be:
    mov eax, 8
    sub eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_972FC_W4], ax
    or byte [edx + STATE_9AE08_W4], 4
.branch_28de:
    mov ebx, 5
    mov eax, ebp
    mov edx, ebp
    sar edx, 0x1f
    idiv ebx
    cmp edx, 1
    jne short .branch_2905
    call FUNCTION_253BE
    and eax, 7
    add eax, 0xc
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_2905:
    inc ebp
.branch_2906:
    cmp ebp, dword [STATE_EB4F4_W4]
    jl near .branch_2788
    movsx eax, word [esp + 4]
    mov edx, 0xffffff38
    call FUNCTION_227E
    inc word [STATE_182A_W2]
    jmp near .branch_322a
.branch_292d:
    xor ebp, ebp
    jmp near .branch_321e
.branch_2934:
    movsx esi, word [nosplit ebp*2 + STATE_942FC_W4]
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    mov ax, word [edx + STATE_9AE0C_W4]
    cmp ax, strict word 0x700
    jb short .branch_297a
    jbe near .branch_2d46
    cmp ax, strict word 0x900
    jb short .branch_2974
    jbe near .branch_2d46
    cmp ax, strict word 0xa00
.branch_2969:
    je near .branch_2d46
    jmp near .branch_321d
.branch_2974:
    cmp ax, strict word 0x800
    jmp short .branch_2969
.branch_297a:
    cmp ax, strict word 0x153
    jb short .branch_2991
    jbe near .branch_31ac
    cmp ax, strict word 0x600
    je short .branch_29a0
    jmp near .branch_321d
.branch_2991:
    cmp ax, strict word 0x113
    je near .branch_31ac
    jmp near .branch_321d
.branch_29a0:
    movsx ebx, word [edx + STATE_9AE0E_W4]
    movsx eax, word [esp]
    add ebx, strict dword 0xc80
    sub ebx, eax
    mov eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    mov dword [esp + 0x20], 1
    movsx ecx, word [esp + 4]
    mov eax, dword [ecx*4 + STATE_493C_W2]
    sub eax, dword [edx + STATE_9ADFC_W4]
    call FUNCTION_253F9
    mov ebx, eax
    mov eax, dword [ecx*4 + STATE_494C_W2]
    sub eax, dword [edx + STATE_9AE00_W4]
    call FUNCTION_253F9
    add eax, ebx
    cmp eax, strict dword 0x3e8
    jge near .branch_2b4b
    mov dword [esp + 0x1c], 1
    cmp word [nosplit ecx*2 + STATE_8788_W2], 2
    jne near .branch_2b4b
    mov eax, dword [STATE_87AC_W2]
    sub dword [edx + STATE_9AE1C_W4], eax
    cmp dword [edx + STATE_9AE1C_W4], 0
    jg short .branch_2a7e
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9AE0C_W4], ax
    and byte [edx + STATE_9AE08_W4], 0xfc
    mov dword [edx + STATE_9AE1C_W4], 0xf0
    mov ax, word [edx + STATE_9AE0C_W4]
    mov word [edx + STATE_9AE16_W4], ax
    mov eax, esi
    mov edx, 0x14
    call FUNCTION_1AA3A
    mov eax, 0xe
    mov edx, esi
    call .branch_ad29
.branch_2a7e:
    cmp dword [esp + 0x18], 1
    jle short .branch_2a8c
    cmp dword [esp + 0x18], 7
    jl short .branch_2adb
.branch_2a8c:
    mov ebx, dword [STATE_8808_W2]
    mov dword [esi*4 + STATE_598C_W2], ebx
    mov edi, esi
    shl edi, 2
    add edi, esi
    movsx edx, word [esp + 4]
    add word [nosplit ebp*2 + STATE_972FC_W4], 0x1c
    mov ebx, dword [edx*4 + STATE_494C_W2]
    sub ebx, dword [edi*8 + STATE_9AE00_W4]
    mov eax, dword [edx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    mov edx, ebx
    call FUNCTION_17140
    mov word [edi*8 + STATE_9AE0E_W4], ax
    jmp short .branch_2b05
.branch_2adb:
    mov dword [esp + 0x20], 0
    movsx eax, word [esp + 4]
    mov ax, word [nosplit eax*2 + STATE_8710_W2]
    add ah, 4
    and ah, 7
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov word [edx*8 + STATE_9AE0E_W4], ax
.branch_2b05:
    mov word [nosplit esi*2 + STATE_518C_W2], 2
    movsx edx, word [esp + 4]
    inc word [nosplit edx*2 + STATE_8788_W2]
    inc word [nosplit edx*2 + STATE_8794_W2]
    mov byte [nosplit edx*2 + STATE_8795_W2], 0
    and byte [nosplit edx*2 + STATE_8794_W2], 3
    movsx eax, word [nosplit edx*2 + STATE_8794_W2]
    add eax, 0x2d
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
.branch_2b4b:
    mov ebx, 0xa
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov cl, dl
    cmp dl, 9
    jne short .branch_2baa
    lea eax, [esi + esi]
    cmp word [eax + STATE_518C_W2], 1
    je short .branch_2baa
    cmp word [eax + STATE_518C_W2], 2
    jne short .branch_2b8c
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [esi*4 + STATE_598C_W2]
    cmp eax, strict dword 0xb4
    jg short .branch_2b9b
.branch_2b8c:
    cmp word [nosplit esi*2 + STATE_518C_W2], 0
    jne near .branch_2cec
.branch_2b9b:
    mov word [nosplit esi*2 + STATE_518C_W2], 1
    jmp near .branch_2cdf
.branch_2baa:
    test cl, cl
    jne near .branch_2c4c
    cmp dword [esp + 0x18], 1
    jle short .branch_2bc4
    cmp dword [esp + 0x18], 7
    jl near .branch_2c4c
.branch_2bc4:
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [esi*4 + STATE_598C_W2]
    cmp edx, 0x3c
    jle near .branch_2cec
    mov dword [esp + 0x20], 0
    mov word [nosplit esi*2 + STATE_518C_W2], 0
    add word [nosplit ebp*2 + STATE_972FC_W4], 0x14
    cmp word [esp + 0x1c], 0
    je near .branch_2cdf
    call FUNCTION_253BE
    test al, 1
    jne near .branch_2cdf
    movsx eax, word [esp + 4]
    mov edx, 0xffffffff
    call FUNCTION_20D3
    mov eax, 0x1f
    mov edx, esi
    call .branch_ad29
    cmp dword [STATE_16B4_W2], 0
    je near .branch_2cdf
    mov eax, 0x1f4
    mov edx, 0xa
    mov ebx, edx
    call FUNCTION_22E4C
    jmp near .branch_2cdf
.branch_2c4c:
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [esi*4 + STATE_598C_W2]
    cmp eax, 0x78
    jle near .branch_2cec
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    movsx edx, word [esp + 4]
    mov ebx, dword [edx*4 + STATE_494C_W2]
    sub ebx, dword [edi + STATE_9AE00_W4]
    mov eax, dword [edx*4 + STATE_493C_W2]
    sub eax, dword [edi + STATE_9ADFC_W4]
    mov edx, ebx
    call FUNCTION_17140
    mov word [edi + STATE_9AE0E_W4], ax
    lea edx, [esi + esi]
    cmp word [edx + STATE_518C_W2], 1
    jne short .branch_2caf
    mov edx, eax
    sub edx, strict dword 0x200
    jmp short .branch_2cbe
.branch_2caf:
    cmp word [edx + STATE_518C_W2], 2
    jne short .branch_2cd1
    mov edx, eax
    add dh, 2
.branch_2cbe:
    movzx ax, cl
    shl eax, 7
    add eax, edx
    and ah, 7
    mov word [edi + STATE_9AE0E_W4], ax
.branch_2cd1:
    shl dword [esp + 8], 5
    call FUNCTION_253BE
    add dword [esp + 8], eax
.branch_2cdf:
    mov edx, dword [STATE_8808_W2]
    mov dword [esi*4 + STATE_598C_W2], edx
.branch_2cec:
    cmp word [esp + 0x20], 0
    je near .branch_321d
    mov eax, esi
    shl esi, 2
    add esi, eax
    shl esi, 3
    lea edx, [byte ebp + ebp + 0]
    cmp dword [esp + 0x18], 4
    jg short .branch_2d27
.branch_2d0d:
    mov eax, dword [esp + 0x18]
    shl eax, 2
    add word [edx + STATE_972FC_W4], ax
    and byte [esi + STATE_9AE08_W4], 0xfb
    jmp near .branch_321d
.branch_2d27:
    mov eax, 8
    sub eax, dword [esp + 0x18]
    shl eax, 2
    add word [edx + STATE_972FC_W4], ax
    or byte [esi + STATE_9AE08_W4], 4
    jmp near .branch_321d
.branch_2d46:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    movsx eax, word [edx + STATE_9AE0E_W4]
    movsx ebx, word [esp]
    add eax, strict dword 0xc80
    sub eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    mov dword [esp + 0x20], 1
    movsx ebx, word [esp + 4]
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edx + STATE_9ADFC_W4]
    call FUNCTION_253F9
    mov ecx, eax
    mov eax, dword [ebx*4 + STATE_494C_W2]
    sub eax, dword [edx + STATE_9AE00_W4]
    call FUNCTION_253F9
    add eax, ecx
    cmp eax, strict dword 0x3e8
    jge near .branch_2f5b
    cmp word [nosplit ebx*2 + STATE_8788_W2], 2
    jne near .branch_2f5b
    mov eax, dword [STATE_87AC_W2]
    sub dword [edx + STATE_9AE1C_W4], eax
    cmp dword [edx + STATE_9AE1C_W4], 0
    jg near .branch_2e8e
    cmp word [edx + STATE_9AE0C_W4], strict word 0x900
    je short .branch_2dee
    cmp word [edx + STATE_9AE0C_W4], strict word 0xa00
    jne short .branch_2e00
.branch_2dee:
    mov edx, esi
    shl edx, 2
    add edx, esi
    add word [edx*8 + STATE_9AE0C_W4], 0x1c
    jmp short .branch_2e18
.branch_2e00:
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9AE0C_W4], ax
.branch_2e18:
    mov edi, esi
    shl edi, 2
    add edi, esi
    and byte [edi*8 + STATE_9AE08_W4], 0xfc
    mov dword [edi*8 + STATE_9AE1C_W4], 0xf0
    mov ax, word [edi*8 + STATE_9AE0C_W4]
    mov word [edi*8 + STATE_9AE16_W4], ax
    mov eax, esi
    mov edx, 0x14
    call FUNCTION_1AA3A
    mov ax, word [edi*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_2e6e
    jbe short .branch_2e74
    cmp ax, strict word 0x900
    jb short .branch_2e8e
    jbe short .branch_2e7b
    cmp ax, strict word 0xa00
    je short .branch_2e82
    jmp short .branch_2e8e
.branch_2e6e:
    cmp ax, strict word 0x700
    jne short .branch_2e8e
.branch_2e74:
    mov eax, 0x11
    jmp short .branch_2e87
.branch_2e7b:
    mov eax, 0xe
    jmp short .branch_2e87
.branch_2e82:
    mov eax, 0x12
.branch_2e87:
    mov edx, esi
    call .branch_ad29
.branch_2e8e:
    cmp dword [esp + 0x18], 1
    jle short .branch_2e9c
    cmp dword [esp + 0x18], 7
    jl short .branch_2eeb
.branch_2e9c:
    mov ebx, dword [STATE_8808_W2]
    mov dword [esi*4 + STATE_598C_W2], ebx
    mov edi, esi
    shl edi, 2
    add edi, esi
    movsx edx, word [esp + 4]
    add word [nosplit ebp*2 + STATE_972FC_W4], 0x1c
    mov ebx, dword [edx*4 + STATE_494C_W2]
    sub ebx, dword [edi*8 + STATE_9AE00_W4]
    mov eax, dword [edx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    mov edx, ebx
    call FUNCTION_17140
    mov word [edi*8 + STATE_9AE0E_W4], ax
    jmp short .branch_2f15
.branch_2eeb:
    mov dword [esp + 0x20], 0
    movsx eax, word [esp + 4]
    mov ax, word [nosplit eax*2 + STATE_8710_W2]
    add ah, 4
    and ah, 7
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov word [edx*8 + STATE_9AE0E_W4], ax
.branch_2f15:
    mov word [nosplit esi*2 + STATE_498C_W2], 2
    movsx edx, word [esp + 4]
    inc word [nosplit edx*2 + STATE_8788_W2]
    inc word [nosplit edx*2 + STATE_8794_W2]
    mov byte [nosplit edx*2 + STATE_8795_W2], 0
    and byte [nosplit edx*2 + STATE_8794_W2], 3
    movsx eax, word [nosplit edx*2 + STATE_8794_W2]
    add eax, 0x2d
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
.branch_2f5b:
    mov ebx, 0xa
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov cl, dl
    cmp dl, 9
    jne short .branch_2fba
    lea edi, [esi + esi]
    cmp word [edi + STATE_498C_W2], 1
    je short .branch_2fba
    cmp word [edi + STATE_498C_W2], 2
    jne short .branch_2f9c
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [esi*4 + STATE_598C_W2]
    cmp eax, strict dword 0xb4
    jg short .branch_2fab
.branch_2f9c:
    cmp word [nosplit esi*2 + STATE_498C_W2], 0
    jne near .branch_3182
.branch_2fab:
    mov word [nosplit esi*2 + STATE_498C_W2], 1
    jmp near .branch_3175
.branch_2fba:
    test cl, cl
    jne near .branch_30d9
    cmp dword [esp + 0x18], 1
    jle short .branch_2fd4
    cmp dword [esp + 0x18], 7
    jl near .branch_30d9
.branch_2fd4:
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    lea eax, [esi + esi]
    mov dword [esp + 0x14], eax
    lea eax, [byte ebp + ebp + 0]
    mov dword [esp + 0xc], eax
    test byte [edi + STATE_9AE08_W4], 0x80
    je short .branch_3014
    mov eax, dword [esp + 0x14]
    mov word [eax + STATE_498C_W2], 0
    mov eax, dword [esp + 0xc]
    add word [eax + STATE_972FC_W4], 0x14
    jmp near .branch_3182
.branch_3014:
    movsx eax, word [edi + STATE_9AE18_W4]
    push eax
    movsx eax, word [edi + STATE_9AE0C_W4]
    movsx eax, word [nosplit eax*2 + STATE_8CAFC_W4]
    shl eax, 7
    mov edx, dword [edi + STATE_9AE04_W4]
    sub edx, eax
    push edx
    push dword [edi + STATE_9AE00_W4]
    push dword [edi + STATE_9ADFC_W4]
    movsx edx, word [esp + 0x14]
    movsx ecx, word [nosplit edx*2 + STATE_872C_W2]
    shl edx, 2
    mov dword [esp + 0x20], edx
    mov ebx, dword [edx + STATE_495C_W2]
    mov edx, dword [edx + STATE_494C_W2]
    mov eax, dword [esp + 0x20]
    mov eax, dword [eax + STATE_493C_W2]
    call FUNCTION_1AC2B
    cmp eax, 1
    jne near .branch_3182
    call FUNCTION_253BE
    test al, 3
    jne near .branch_3182
    mov eax, dword [esp + 0x14]
    mov word [eax + STATE_498C_W2], 0
    or byte [edi + STATE_9AE08_W4], 0x80
    mov eax, dword [esp + 0xc]
    add word [eax + STATE_972FC_W4], 0x14
    mov edx, dword [esp + 0x10]
    mov edx, dword [edx + STATE_494C_W2]
    sub edx, dword [edi + STATE_9AE00_W4]
    mov eax, dword [esp + 0x10]
    mov eax, dword [eax + STATE_493C_W2]
    sub eax, dword [edi + STATE_9ADFC_W4]
    call FUNCTION_17140
    mov word [edi + STATE_9AE0E_W4], ax
    jmp near .branch_3182
.branch_30d9:
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [esi*4 + STATE_598C_W2]
    cmp edx, 0x78
    jle near .branch_3182
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    movsx eax, word [esp + 4]
    mov edx, dword [eax*4 + STATE_494C_W2]
    sub edx, dword [edi + STATE_9AE00_W4]
    mov eax, dword [eax*4 + STATE_493C_W2]
    sub eax, dword [edi + STATE_9ADFC_W4]
    call FUNCTION_17140
    mov word [edi + STATE_9AE0E_W4], ax
    lea eax, [esi + esi]
    cmp word [eax + STATE_498C_W2], 1
    jne short .branch_3140
    mov dx, word [edi + STATE_9AE0E_W4]
    sub edx, strict dword 0x200
    jmp short .branch_3154
.branch_3140:
    cmp word [eax + STATE_498C_W2], 2
    jne short .branch_3167
    mov dx, word [edi + STATE_9AE0E_W4]
    add dh, 2
.branch_3154:
    movzx ax, cl
    shl eax, 7
    add eax, edx
    and ah, 7
    mov word [edi + STATE_9AE0E_W4], ax
.branch_3167:
    shl dword [esp + 8], 5
    call FUNCTION_253BE
    add dword [esp + 8], eax
.branch_3175:
    mov edx, dword [STATE_8808_W2]
    mov dword [esi*4 + STATE_598C_W2], edx
.branch_3182:
    cmp word [esp + 0x20], 0
    je near .branch_321d
    mov eax, esi
    shl esi, 2
    add esi, eax
    shl esi, 3
    lea edx, [byte ebp + ebp + 0]
    cmp dword [esp + 0x18], 4
    jle near .branch_2d0d
    jmp near .branch_2d27
.branch_31ac:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    movsx eax, word [edx + STATE_9AE0E_W4]
    movsx ebx, word [esp]
    add eax, strict dword 0xc80
    sub eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    lea esi, [byte ebp + ebp + 0]
    cmp eax, 3
    jg short .branch_31fd
    mov eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_972FC_W4], ax
    and byte [edx + STATE_9AE08_W4], 0xfb
    jmp short .branch_321d
.branch_31fd:
    mov eax, 8
    sub eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_972FC_W4], ax
    or byte [edx + STATE_9AE08_W4], 4
.branch_321d:
    inc ebp
.branch_321e:
    cmp ebp, dword [STATE_EB4F4_W4]
    jl near .branch_2934
.branch_322a:
    add esp, 0x24
    jmp near FUNCTION_11B0
.branch_3232:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x20
    mov ax, word [STATE_EC5BA_W4]
.branch_3241:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_347e
    add eax, eax
    movsx edx, word [eax + STATE_872C_W2]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E18_W4]
    and edx, strict dword 0xffff
    cmp edx, 1
    jne near .branch_3338
    xor edi, edi
    jmp short .branch_32be
.branch_3278:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov ebx, dword [eax + STATE_C2E18_W4]
    or bx, 0xffff
    mov eax, edi
    shl eax, 5
    mov edx, dword [eax + STATE_C2E18_W4]
    or dx, 0xffff
    cmp edx, ebx
    jne short .branch_32bd
    mov eax, dword [eax + STATE_C2E18_W4]
    and eax, strict dword 0xffff
    cmp eax, 1
    je short .branch_32bd
    movsx eax, di
    call FUNCTION_157C
.branch_32bd:
    inc edi
.branch_32be:
    movsx eax, word [STATE_EC5C6_W4]
    cmp edi, eax
    jl short .branch_3278
    movsx edi, word [STATE_EBD5C_W4]
.branch_32d0:
    cmp edi, -1
    je short .branch_3319
    movsx edx, word [nosplit edi*2 + STATE_902FC_W4]
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov ecx, dword [eax + STATE_C2E18_W4]
    or cx, 0xffff
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov eax, dword [eax*8 + STATE_9AE1C_W4]
    or ax, strict word 0xffff
    cmp eax, ecx
    jne short .branch_3315
    movsx eax, di
    call FUNCTION_2079
.branch_3315:
    mov edi, edx
    jmp short .branch_32d0
.branch_3319:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov dword [eax + STATE_C2E18_W4], 0
    jmp near .branch_345c
.branch_3338:
    cmp edx, 2
    jne near .branch_33fe
    mov dx, word [eax + STATE_872C_W2]
    cmp dx, word [eax + STATE_8728_W2]
    je near .branch_33fe
    xor edi, edi
    jmp short .branch_339f
.branch_3359:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov edx, dword [eax + STATE_C2E18_W4]
    or dx, 0xffff
    mov eax, edi
    shl eax, 5
    mov ebx, dword [eax + STATE_C2E18_W4]
    or bx, 0xffff
    cmp ebx, edx
    jne short .branch_339e
    mov eax, dword [eax + STATE_C2E18_W4]
    and eax, strict dword 0xffff
    cmp eax, 1
    je short .branch_339e
    movsx eax, di
    call FUNCTION_157C
.branch_339e:
    inc edi
.branch_339f:
    movsx eax, word [STATE_EC5C6_W4]
    cmp edi, eax
    jl short .branch_3359
    movsx edi, word [STATE_EBD5C_W4]
.branch_33b1:
    cmp edi, -1
    je near .branch_345c
    movsx edx, word [nosplit edi*2 + STATE_902FC_W4]
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov ecx, dword [eax + STATE_C2E18_W4]
    or cx, 0xffff
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov eax, dword [eax*8 + STATE_9AE1C_W4]
    or ax, strict word 0xffff
    cmp eax, ecx
    jne short .branch_33fa
    movsx eax, di
    call FUNCTION_2079
.branch_33fa:
    mov edi, edx
    jmp short .branch_33b1
.branch_33fe:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E18_W4]
    and eax, strict dword 0xffff
    cmp eax, 0x63
    jne short .branch_3430
    mov byte [STATE_EC5E5_W4], 0xf
    mov word [STATE_175B_W2], 1
    jmp short .branch_345c
.branch_3430:
    cmp eax, 0x62
    jne short .branch_3447
    mov byte [STATE_EC5E5_W4], 0xf
    mov word [STATE_175B_W2], 2
    jmp short .branch_345c
.branch_3447:
    cmp eax, 0x61
    jne short .branch_345c
    mov byte [STATE_EC5E5_W4], 0xf
    mov word [STATE_175B_W2], 3
.branch_345c:
    movsx eax, word [esp + 0x1c]
    mov dx, word [nosplit eax*2 + STATE_872C_W2]
    mov word [nosplit eax*2 + STATE_8728_W2], dx
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_3241
.branch_347e:
    xor edi, edi
    jmp near .branch_34fc
.branch_3485:
    mov ax, word [nosplit edi*2 + STATE_45C4_W2]
    mov dword [esp + 0x14], eax
    mov eax, dword [STATE_8708_W2]
    and eax, 0x7f
    sar eax, 2
    mov dword [esp + 0xc], eax
    cmp eax, 0x10
    jl short .branch_34b2
    mov eax, 0x1f
    sub eax, dword [esp + 0xc]
    mov dword [esp + 0xc], eax
.branch_34b2:
    movsx eax, word [esp + 0x14]
    shl eax, 5
    mov dl, byte [esp + 0xc]
    mov byte [eax + STATE_C2E03_W4], dl
    mov byte [eax + STATE_C2E0F_W4], dl
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C2DFE_W4]
    dec ecx
    movsx edx, dx
    mov bl, byte [esp + 0xc]
    jmp short .branch_34f4
.branch_34e8:
    mov eax, edx
    shl eax, 5
    mov byte [eax + STATE_CAE07_W4], bl
    inc edx
.branch_34f4:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_34e8
    inc edi
.branch_34fc:
    movsx eax, word [STATE_8A7A_W2]
    cmp edi, eax
    jl near .branch_3485
    xor edi, edi
    jmp near .branch_3589
.branch_3512:
    mov ax, word [nosplit edi*2 + STATE_4604_W2]
    mov dword [esp + 0x14], eax
    mov eax, dword [STATE_8708_W2]
    and eax, 0x7f
    sar eax, 2
    mov dword [esp + 0xc], eax
    cmp eax, 0x10
    jl short .branch_353f
    mov eax, 0x1f
    sub eax, dword [esp + 0xc]
    mov dword [esp + 0xc], eax
.branch_353f:
    movsx eax, word [esp + 0x14]
    shl eax, 5
    mov dl, byte [esp + 0xc]
    mov byte [eax + STATE_C2E03_W4], dl
    mov byte [eax + STATE_C2E0F_W4], dl
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C2DFE_W4]
    dec ecx
    movsx edx, dx
    mov bl, byte [esp + 0xc]
    jmp short .branch_3581
.branch_3575:
    mov eax, edx
    shl eax, 5
    mov byte [eax + STATE_CAE07_W4], bl
    inc edx
.branch_3581:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_3575
    inc edi
.branch_3589:
    movsx eax, word [STATE_8A7C_W2]
    cmp edi, eax
    jl near .branch_3512
    mov ax, word [STATE_EC5BA_W4]
.branch_359e:
    mov dword [esp + 0x1c], eax
    movsx edi, word [esp + 0x1c]
    cmp edi, -1
    je near .branch_37ca
    lea eax, [edi + edi]
    movsx edx, word [eax + STATE_872C_W2]
    shl edx, 5
    cmp dword [edx + STATE_C2E18_W4], 0xa
    jne near .branch_37af
    cmp word [eax + STATE_86FC_W2], 0
    jne near .branch_37b8
    mov edx, dword [edi*4 + STATE_494C_W2]
    mov eax, dword [edi*4 + STATE_493C_W2]
    call .branch_ab4d
    mov edx, eax
    mov eax, STATE_542_W2
    call FUNCTION_22092
    xor edi, edi
    movsx ebx, word [STATE_8A7C_W2]
    jmp short .branch_363b
.branch_3602:
    movsx eax, word [esp + 0x1c]
    add eax, eax
    lea edx, [edi + edi]
    mov cx, word [edx + STATE_4604_W2]
    cmp cx, word [eax + STATE_872C_W2]
    jne short .branch_363a
    dec ebx
    cmp edi, ebx
    jne short .branch_3631
    mov dx, word [STATE_4604_W2]
.branch_3628:
    mov word [eax + STATE_872C_W2], dx
    jmp short .branch_363f
.branch_3631:
    mov dx, word [edx + STATE_4606_W2]
    jmp short .branch_3628
.branch_363a:
    inc edi
.branch_363b:
    cmp edi, ebx
    jl short .branch_3602
.branch_363f:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C2DFE_W4]
    dec ecx
    mov dword [esp + 4], 0
    mov dword [esp], 0
    movsx edx, dx
    jmp short .branch_369d
.branch_3678:
    mov ebx, edx
    shl ebx, 5
    mov eax, dword [ebx + STATE_CADFC_W4]
    add dword [esp + 4], eax
    mov eax, dword [ebx + STATE_CAE00_W4]
    add dword [esp], eax
    cmp word [ebx + STATE_CAE10_W4], 0
    jl short .branch_369c
    mov edi, edx
.branch_369c:
    inc edx
.branch_369d:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_3678
    movsx edx, word [esp + 0x18]
    sub eax, edx
    lea ebx, [eax + 1]
    mov eax, dword [esp + 4]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    movsx esi, word [esp + 0x1c]
    mov ecx, esi
    mov dword [esi*4 + STATE_493C_W2], eax
    mov eax, dword [esp]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esi*4 + STATE_494C_W2], eax
    add esi, esi
    movsx eax, word [esi + STATE_872C_W2]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0x2000
    mov dword [ecx*4 + STATE_495C_W2], eax
    mov ebx, STATE_872C_W2
    add ebx, esi
    mov edx, dword [ecx*4 + STATE_494C_W2]
    mov eax, dword [ecx*4 + STATE_493C_W2]
    call FUNCTION_1CCF8
    shl edi, 5
    movsx eax, word [edi + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [edi + STATE_CADFC_W4]
    add edx, dword [eax + STATE_CADFC_W4]
    sar edx, 1
    mov dword [esp + 4], edx
    mov edx, dword [edi + STATE_CAE00_W4]
    add edx, dword [eax + STATE_CAE00_W4]
    sar edx, 1
    mov dword [esp], edx
    sub edx, dword [ecx*4 + STATE_494C_W2]
    mov eax, dword [esp + 4]
    sub eax, dword [ecx*4 + STATE_493C_W2]
    call FUNCTION_17140
    mov word [esi + STATE_8710_W2], ax
    mov edi, dword [ecx*4 + STATE_495C_W2]
    add edi, strict dword 0x2000
    mov ebx, dword [ecx*4 + STATE_494C_W2]
    mov edx, dword [ecx*4 + STATE_493C_W2]
    movsx eax, word [esi + STATE_8718_W2]
    mov ecx, edi
    call FUNCTION_1A3E7
    movsx edx, word [esi + STATE_8718_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [esi + STATE_8710_W2]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    mov word [esi + STATE_86FC_W2], 1
    jmp short .branch_37b8
.branch_37af:
    mov word [eax + STATE_86FC_W2], 0
.branch_37b8:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_359e
.branch_37ca:
    xor edi, edi
    jmp short .branch_381b
.branch_37ce:
    mov ax, word [nosplit edi*2 + STATE_45A4_W2]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C2DFE_W4]
    dec ecx
    movsx edx, dx
    jmp short .branch_3813
.branch_37f8:
    mov eax, dword [STATE_8708_W2]
    sar eax, 2
    and eax, strict dword 0xff
    mov bl, al
    mov eax, edx
    shl eax, 5
    mov byte [eax + STATE_CAE0A_W4], bl
    inc edx
.branch_3813:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_37f8
    inc edi
.branch_381b:
    movsx eax, word [STATE_8A78_W2]
    cmp edi, eax
    jl short .branch_37ce
    xor edi, edi
    jmp short .branch_3844
.branch_382a:
    mov dl, byte [STATE_8708_W2]
    not dl
    movsx eax, word [nosplit edi*2 + STATE_4584_W2]
    shl eax, 5
    mov byte [eax + STATE_CAE0B_W4], dl
    inc edi
.branch_3844:
    movsx eax, word [STATE_8A76_W2]
    cmp edi, eax
    jl short .branch_382a
    xor edi, edi
    jmp short .branch_387a
.branch_3853:
    mov eax, dword [STATE_8708_W2]
    sar eax, 2
    and eax, strict dword 0xff
    mov dl, al
    movsx eax, word [nosplit edi*2 + STATE_4564_W2]
    shl eax, 5
    mov byte [eax + STATE_C2E0D_W4], dl
    mov byte [eax + STATE_C2E0E_W4], dl
    inc edi
.branch_387a:
    movsx eax, word [STATE_8A74_W2]
    cmp edi, eax
    jl short .branch_3853
    xor edi, edi
    jmp near .branch_3abf
.branch_388c:
    lea eax, [edi + edi]
    mov dx, word [eax + STATE_4554_W2]
    mov dword [esp + 0x14], edx
    movsx edx, dx
    shl edx, 5
    mov bx, word [edx + STATE_C2DFC_W4]
    mov dword [esp + 0x18], ebx
    mov ecx, ebx
    add cx, word [edx + STATE_C2DFE_W4]
    dec ecx
    movsx edx, bx
    shl edx, 5
    movsx ebx, word [eax + STATE_4544_W2]
    add ebx, dword [edx + STATE_CADFC_W4]
    cmp ebx, dword [edi*4 + STATE_4624_W2]
    jge short .branch_38da
    mov word [eax + STATE_4544_W2], 0x10
.branch_38da:
    movsx edx, word [esp + 0x18]
    shl edx, 5
    lea eax, [edi + edi]
    movsx ebx, word [eax + STATE_4534_W2]
    add ebx, dword [edx + STATE_CAE00_W4]
    cmp ebx, dword [edi*4 + STATE_4664_W2]
    jge short .branch_3904
    mov word [eax + STATE_4534_W2], 0x10
.branch_3904:
    movsx edx, word [esp + 0x18]
    shl edx, 5
    lea eax, [edi + edi]
    movsx ebx, word [eax + STATE_4544_W2]
    add ebx, dword [edx + STATE_CADFC_W4]
    cmp ebx, dword [edi*4 + STATE_4644_W2]
    jle short .branch_392e
    mov word [eax + STATE_4544_W2], 0xfff0
.branch_392e:
    movsx edx, word [esp + 0x18]
    shl edx, 5
    lea eax, [edi + edi]
    movsx ebx, word [eax + STATE_4534_W2]
    add ebx, dword [edx + STATE_CAE00_W4]
    cmp ebx, dword [edi*4 + STATE_4684_W2]
    jle short .branch_3958
    mov word [eax + STATE_4534_W2], 0xfff0
.branch_3958:
    movsx eax, word [esp + 0x18]
    mov dword [esp + 0xc], eax
    jmp short .branch_3993
.branch_3963:
    mov edx, dword [esp + 0xc]
    shl edx, 5
    movsx ebx, word [eax + STATE_4534_W2]
    add ebx, dword [edx + STATE_CAE00_W4]
    movsx eax, word [eax + STATE_4544_W2]
    mov edx, dword [edx + STATE_CADFC_W4]
    add edx, eax
    mov eax, dword [esp + 0xc]
    call FUNCTION_1BC39
    inc dword [esp + 0xc]
.branch_3993:
    movsx edx, cx
    lea eax, [edi + edi]
    cmp edx, dword [esp + 0xc]
    jge short .branch_3963
    movsx edx, word [esp + 0x14]
    shl edx, 5
    movsx ecx, word [eax + STATE_4544_W2]
    sar ecx, 2
    movzx ebx, byte [edx + STATE_C2E0D_W4]
    sub ebx, ecx
    mov byte [edx + STATE_C2E0D_W4], bl
    movsx ebx, word [eax + STATE_4534_W2]
    sar ebx, 2
    movzx eax, byte [edx + STATE_C2E0E_W4]
    sub eax, ebx
    mov byte [edx + STATE_C2E0E_W4], al
    mov eax, dword [edx + STATE_C2E10_W4]
    mov dword [esp + 0xc], eax
    mov eax, dword [STATE_8708_W2]
    shl eax, 4
    and eax, strict dword 0x7ff
    movsx ebx, word [nosplit eax*2 + STATE_99CFC_W4]
    sar ebx, 3
    add ebx, dword [edi*4 + STATE_3884_W2]
    mov dword [edx + STATE_C2E10_W4], ebx
    mov ax, word [STATE_EC5BA_W4]
.branch_3a0e:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_3abe
    lea esi, [eax + eax]
    mov dx, word [esi + STATE_872C_W2]
    cmp dx, word [esp + 0x14]
    jne short .branch_3aac
    movsx ebx, word [nosplit edi*2 + STATE_4544_W2]
    add dword [eax*4 + STATE_493C_W2], ebx
    movsx edx, word [nosplit edi*2 + STATE_4534_W2]
    add dword [eax*4 + STATE_494C_W2], edx
    movsx edx, word [esp + 0x14]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E10_W4]
    sub edx, dword [esp + 0xc]
    add dword [eax*4 + STATE_495C_W2], edx
    mov ecx, dword [eax*4 + STATE_495C_W2]
    add ecx, strict dword 0x2000
    mov ebx, dword [eax*4 + STATE_494C_W2]
    mov edx, dword [eax*4 + STATE_493C_W2]
    movsx eax, word [esi + STATE_8718_W2]
    call FUNCTION_1A3E7
    movsx edx, word [esi + STATE_8718_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [esi + STATE_8710_W2]
    mov word [eax*8 + STATE_9AE0E_W4], dx
.branch_3aac:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_3a0e
.branch_3abe:
    inc edi
.branch_3abf:
    movsx eax, word [STATE_8A72_W2]
    cmp edi, eax
    jl near .branch_388c
    xor edi, edi
    jmp near .branch_3d23
.branch_3ad5:
    lea eax, [edi + edi]
    cmp word [eax + STATE_392C_W2], 0
    je near .branch_3d22
    mov ax, word [eax + STATE_38AC_W2]
    mov dword [esp + 0x10], eax
    mov dword [esp + 0xc], 0
    jmp short .branch_3b59
.branch_3afb:
    lea ecx, [edi + edi]
    mov ax, word [ecx + STATE_38AC_W2]
    add ah, 8
    add ax, word [ecx + STATE_392C_W2]
    and ah, 7
    mov word [ecx + STATE_38AC_W2], ax
    cmp ax, word [ecx + STATE_3B0C_W2]
    jne short .branch_3b39
    mov eax, 0x15
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    mov word [ecx + STATE_392C_W2], 0
.branch_3b39:
    lea eax, [edi + edi]
    mov dx, word [eax + STATE_38AC_W2]
    cmp dx, word [eax + STATE_38FC_W2]
    jne short .branch_3b55
    mov word [eax + STATE_392C_W2], 0
.branch_3b55:
    inc dword [esp + 0xc]
.branch_3b59:
    movzx eax, byte [STATE_8C08_W2]
    shl eax, 2
    cmp eax, dword [esp + 0xc]
    jg short .branch_3afb
    mov esi, 1
.branch_3b6e:
    mov edx, edi
    shl edx, 4
    mov eax, esi
    movsx eax, word [nosplit edx + eax*2 + STATE_3DB4_W2]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    lea edx, [eax + 4]
    push edx
    push eax
    lea ebp, [edi + edi]
    movsx eax, word [ebp + STATE_38AC_W2]
    push eax
    mov eax, edi
    shl eax, 5
    mov edx, esi
    mov ecx, dword [eax + edx*4 + STATE_4234_W2]
    mov ebx, dword [eax + edx*4 + STATE_3F34_W2]
    mov edx, dword [eax + STATE_4234_W2]
    mov eax, dword [eax + STATE_3F34_W2]
    call FUNCTION_1CDAE
    inc esi
    cmp esi, 3
    jle short .branch_3b6e
    cmp word [ebp + STATE_392C_W2], 0
    je near .branch_3d22
    mov ax, word [STATE_EC5BA_W4]
.branch_3bd5:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_3d22
    mov ax, word [nosplit eax*2 + STATE_872C_W2]
    cmp ax, word [nosplit edi*2 + STATE_3D84_W2]
    jne near .branch_3d10
    mov dword [esp + 8], 1
    mov esi, 1
.branch_3c0a:
    mov eax, edi
    shl eax, 4
    mov edx, esi
    movsx edx, word [nosplit eax + edx*2 + STATE_3DB4_W2]
    shl edx, 5
    movsx eax, word [esp + 0x1c]
    mov ebx, dword [edx + STATE_CADFC_W4]
    sub ebx, dword [eax*4 + STATE_493C_W2]
    add ebx, 0x40
    mov dword [esp + 4], ebx
    mov ebx, dword [edx + STATE_CAE00_W4]
    sub ebx, dword [eax*4 + STATE_494C_W2]
    add ebx, 0x40
    mov dword [esp], ebx
    movsx edx, word [edx + STATE_CAE04_W4]
    shl edx, 5
    mov ebx, dword [edx + STATE_CADFC_W4]
    sub ebx, dword [eax*4 + STATE_493C_W2]
    add ebx, 0x40
    mov edx, dword [edx + STATE_CAE00_W4]
    sub edx, dword [eax*4 + STATE_494C_W2]
    lea ecx, [edx + 0x40]
    push strict dword 0x80
    mov eax, dword [esp + 8]
    mov edx, dword [esp + 4]
    call FUNCTION_16A36
    cmp eax, 1
    je short .branch_3c9a
    inc esi
    cmp esi, 3
    jle near .branch_3c0a
    cmp dword [esp + 8], 0
    jne short .branch_3d10
.branch_3c9a:
    mov edx, dword [esp + 0x10]
    mov word [nosplit edi*2 + STATE_38AC_W2], dx
    mov esi, 1
.branch_3cab:
    mov edx, edi
    shl edx, 4
    mov eax, esi
    movsx eax, word [nosplit edx + eax*2 + STATE_3DB4_W2]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    lea edx, [eax + 4]
    push edx
    push eax
    lea ebp, [edi + edi]
    movsx eax, word [ebp + STATE_38AC_W2]
    push eax
    mov eax, edi
    shl eax, 5
    mov edx, esi
    mov ecx, dword [eax + edx*4 + STATE_4234_W2]
    mov ebx, dword [eax + edx*4 + STATE_3F34_W2]
    mov edx, dword [eax + STATE_4234_W2]
    mov eax, dword [eax + STATE_3F34_W2]
    call FUNCTION_1CDAE
    inc esi
    cmp esi, 3
    jle short .branch_3cab
    mov ax, word [ebp + STATE_392C_W2]
    neg eax
    mov word [ebp + STATE_392C_W2], ax
    jmp short .branch_3d22
.branch_3d10:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_3bd5
.branch_3d22:
    inc edi
.branch_3d23:
    movsx eax, word [STATE_8A70_W2]
    cmp edi, eax
    jl near .branch_3ad5
    xor edi, edi
    jmp near .branch_3f2f
.branch_3d39:
    movsx edx, word [nosplit edi*2 + STATE_3D7C_W2]
    shl edx, 5
    mov dx, word [edx + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov bx, word [nosplit edi*2 + STATE_38A4_W2]
    add bh, 8
    movzx dx, byte [STATE_8C08_W2]
    shl edx, 2
    sub ebx, edx
    mov edx, ebx
    and dh, 7
    mov word [nosplit edi*2 + STATE_38A4_W2], dx
    xor esi, esi
.branch_3d76:
    mov eax, esp
    push eax
    lea eax, [esp + 8]
    push eax
    movsx eax, word [nosplit edi*2 + STATE_38A4_W2]
    push eax
    mov edx, edi
    shl edx, 2
    sub edx, edi
    shl edx, 4
    mov eax, esi
    mov ecx, dword [edx + eax*4 + STATE_3A4C_W2]
    mov ebx, dword [edx + eax*4 + STATE_398C_W2]
    mov edx, dword [edi*4 + STATE_38EC_W2]
    mov eax, dword [edi*4 + STATE_38DC_W2]
    call FUNCTION_1CDAE
    movsx eax, word [esp + 0x18]
    add eax, esi
    mov edx, dword [esp + 4]
    mov ebx, dword [esp]
    call FUNCTION_1BC39
    inc esi
    cmp esi, 0xc
    jl short .branch_3d76
    mov ax, word [STATE_EC5BA_W4]
.branch_3dd3:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_3f2e
    add eax, eax
    mov bx, word [eax + STATE_872C_W2]
    cmp bx, word [nosplit edi*2 + STATE_3D7C_W2]
    je short .branch_3e0d
    movsx edx, word [esp + 0x18]
    shl edx, 5
    cmp bx, word [edx + STATE_CAE10_W4]
    jne near .branch_3f1c
.branch_3e0d:
    mov ebp, 0x100
.branch_3e12:
    mov dword [esp + 8], 1
    xor esi, esi
.branch_3e1c:
    movsx edx, word [esp + 0x18]
    add edx, esi
    shl edx, 5
    movsx eax, word [esp + 0x1c]
    mov ebx, dword [edx + STATE_CADFC_W4]
    sub ebx, dword [eax*4 + STATE_493C_W2]
    add ebx, 0x40
    mov dword [esp + 4], ebx
    mov ebx, dword [edx + STATE_CAE00_W4]
    sub ebx, dword [eax*4 + STATE_494C_W2]
    add ebx, 0x40
    mov dword [esp], ebx
    movsx edx, word [edx + STATE_CAE04_W4]
    shl edx, 5
    mov ebx, dword [edx + STATE_CADFC_W4]
    sub ebx, dword [eax*4 + STATE_493C_W2]
    add ebx, 0x40
    mov edx, dword [edx + STATE_CAE00_W4]
    sub edx, dword [eax*4 + STATE_494C_W2]
    lea ecx, [edx + 0x40]
    push strict dword 0x80
    mov eax, dword [esp + 8]
    mov edx, dword [esp + 4]
    call FUNCTION_16A36
    cmp eax, 1
    jne short .branch_3f03
    mov dx, word [nosplit edi*2 + STATE_38A4_W2]
    inc edx
    and dh, 7
    mov word [nosplit edi*2 + STATE_38A4_W2], dx
    xor esi, esi
.branch_3ea9:
    mov eax, esp
    push eax
    lea eax, [esp + 8]
    push eax
    movsx eax, word [nosplit edi*2 + STATE_38A4_W2]
    push eax
    mov eax, edi
    shl eax, 2
    sub eax, edi
    shl eax, 4
    mov edx, esi
    mov ecx, dword [eax + edx*4 + STATE_3A4C_W2]
    mov ebx, dword [eax + edx*4 + STATE_398C_W2]
    mov edx, dword [edi*4 + STATE_38EC_W2]
    mov eax, dword [edi*4 + STATE_38DC_W2]
    call FUNCTION_1CDAE
    movsx eax, word [esp + 0x18]
    add eax, esi
    mov edx, dword [esp + 4]
    mov ebx, dword [esp]
    call FUNCTION_1BC39
    inc esi
    cmp esi, 0xc
    jl short .branch_3ea9
    dec ebp
    jmp short .branch_3f14
.branch_3f03:
    inc esi
    cmp esi, 0xc
    jl near .branch_3e1c
    cmp dword [esp + 8], 0
    jne short .branch_3f1c
.branch_3f14:
    test ebp, ebp
    jg near .branch_3e12
.branch_3f1c:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_3dd3
.branch_3f2e:
    inc edi
.branch_3f2f:
    movsx eax, word [STATE_8A6E_W2]
    cmp edi, eax
    jl near .branch_3d39
    xor edi, edi
    jmp near .branch_435e
.branch_3f45:
    mov eax, edi
    shl eax, 8
    mov ax, word [eax + STATE_3B7C_W2]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C2DFE_W4]
    dec ecx
    movsx esi, dx
    jmp short .branch_3fc5
.branch_3f73:
    mov eax, esi
    shl eax, 5
    mov edx, edi
    shl edx, 2
    mov ebx, dword [eax + STATE_CADFC_W4]
    cmp ebx, dword [edx + STATE_3844_W2]
    jle short .branch_3fc4
    mov ebx, dword [eax + STATE_CAE00_W4]
    cmp ebx, dword [edx + STATE_3854_W2]
    jle short .branch_3fc4
    mov ebx, dword [eax + STATE_CADFC_W4]
    cmp ebx, dword [edx + STATE_384C_W2]
    jge short .branch_3fc4
    mov ebx, dword [eax + STATE_CAE00_W4]
    cmp ebx, dword [edx + STATE_385C_W2]
    jge short .branch_3fc4
    mov edx, dword [edx + STATE_3864_W2]
    and dl, 0xfc
    add dword [eax + STATE_CADFC_W4], edx
.branch_3fc4:
    inc esi
.branch_3fc5:
    movsx eax, cx
    cmp esi, eax
    jle short .branch_3f73
    mov dword [esp + 0xc], 1
    jmp near .branch_4063
.branch_3fd9:
    mov eax, edi
    shl eax, 8
    mov edx, dword [esp + 0xc]
    mov ax, word [nosplit eax + edx*2 + STATE_3B7C_W2]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C2DFE_W4]
    dec ecx
    movsx esi, dx
    jmp short .branch_4022
.branch_400c:
    mov eax, esi
    shl eax, 5
    mov edx, dword [edi*4 + STATE_3864_W2]
    and dl, 0xfc
    add dword [eax + STATE_CADFC_W4], edx
    inc esi
.branch_4022:
    movsx eax, cx
    cmp esi, eax
    jle short .branch_400c
    movsx edx, word [esp + 0x14]
    movsx edx, word [nosplit edx*2 + STATE_EB55A_W4]
.branch_4036:
    cmp edx, -1
    je short .branch_405f
    movsx esi, word [nosplit edx*2 + STATE_86AFC_W4]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov edx, dword [edi*4 + STATE_3864_W2]
    and dl, 0xfc
    add dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, esi
    jmp short .branch_4036
.branch_405f:
    inc dword [esp + 0xc]
.branch_4063:
    movsx eax, word [nosplit edi*2 + STATE_86F4_W2]
    cmp eax, dword [esp + 0xc]
    jg near .branch_3fd9
    mov ax, word [STATE_EC5BA_W4]
.branch_407b:
    mov dword [esp + 0x1c], eax
    movsx ebx, word [esp + 0x1c]
    mov edx, edi
    shl edx, 2
    cmp ebx, -1
    je near .branch_416d
    lea esi, [ebx + ebx]
    mov eax, edi
    shl eax, 8
    mov cx, word [esi + STATE_872C_W2]
    cmp cx, word [eax + STATE_3B7C_W2]
    je near .branch_415b
    movsx ecx, cx
    shl ecx, 5
    movsx eax, word [eax + STATE_3B7C_W2]
    shl eax, 5
    mov ecx, dword [ecx + STATE_C2E10_W4]
    cmp ecx, dword [eax + STATE_C2E10_W4]
    je near .branch_415b
    mov eax, ebx
    shl eax, 2
    mov ebx, dword [eax + STATE_493C_W2]
    cmp ebx, dword [edx + STATE_3844_W2]
    jle near .branch_415b
    mov ebx, dword [eax + STATE_494C_W2]
    cmp ebx, dword [edx + STATE_3854_W2]
    jle short .branch_415b
    mov ebx, dword [eax + STATE_493C_W2]
    cmp ebx, dword [edx + STATE_384C_W2]
    jge short .branch_415b
    mov ebx, dword [eax + STATE_494C_W2]
    cmp ebx, dword [edx + STATE_385C_W2]
    jge short .branch_415b
    mov edx, dword [edx + STATE_3864_W2]
    and dl, 0xfc
    add dword [eax + STATE_493C_W2], edx
    mov ecx, dword [eax + STATE_495C_W2]
    add ecx, strict dword 0x2000
    mov edx, dword [eax + STATE_493C_W2]
    movsx eax, word [esi + STATE_8718_W2]
    call FUNCTION_1A3E7
    movsx edx, word [esi + STATE_8718_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [esi + STATE_8710_W2]
    mov word [eax*8 + STATE_9AE0E_W4], dx
.branch_415b:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_407b
.branch_416d:
    mov eax, dword [edx + STATE_3864_W2]
    and al, 0xfc
    add dword [edx + STATE_387C_W2], eax
    mov ebx, dword [edx + STATE_3874_W2]
    mov eax, edi
    shl eax, 5
    mov esi, dword [eax + ebx*4 + STATE_3B3C_W2]
    sub esi, dword [edx + STATE_387C_W2]
    mov eax, esi
    sar eax, 4
    test esi, esi
    jle short .branch_41bb
    cmp esi, strict dword 0x800
    jle short .branch_41b8
    cmp dword [edx + STATE_3864_W2], strict dword 0x80
    jge short .branch_41dd
    inc dword [edx + STATE_3864_W2]
    jmp short .branch_41dd
.branch_41b8:
    inc eax
    jmp short .branch_41d7
.branch_41bb:
    jge short .branch_41dd
    cmp esi, strict dword 0xfffff800
    jge short .branch_41d6
    cmp dword [edx + STATE_3864_W2], -0x80
    jle short .branch_41dd
    dec dword [edx + STATE_3864_W2]
    jmp short .branch_41dd
.branch_41d6:
    dec eax
.branch_41d7:
    mov dword [edx + STATE_3864_W2], eax
.branch_41dd:
    mov edx, edi
    shl edx, 2
    mov eax, dword [edx + STATE_3864_W2]
    sar eax, 2
    test eax, eax
    jne near .branch_435d
    mov eax, esi
    call FUNCTION_253F9
    cmp eax, strict dword 0x800
    jge near .branch_435d
    cmp dword [edx + STATE_383C_W2], strict dword 0x2d0
    jne short .branch_426a
    mov dword [esp + 0xc], 1
    jmp short .branch_425c
.branch_421b:
    mov eax, edi
    shl eax, 8
    mov edx, dword [esp + 0xc]
    mov ax, word [nosplit eax + edx*2 + STATE_3B7C_W2]
    mov dword [esp + 0x14], eax
    cwde
    mov edx, eax
    shl edx, 5
    cmp dword [edx + STATE_C2E18_W4], 0x11
    jne short .branch_4258
    mov dword [edx + STATE_C2E18_W4], 0x10
    call FUNCTION_157C
    mov dword [edx + STATE_C2E18_W4], 0x11
.branch_4258:
    inc dword [esp + 0xc]
.branch_425c:
    movsx eax, word [nosplit edi*2 + STATE_86F4_W2]
    cmp eax, dword [esp + 0xc]
    jg short .branch_421b
.branch_426a:
    mov eax, edi
    shl eax, 2
    cmp dword [eax + STATE_383C_W2], 0x78
    jl short .branch_42e5
    movzx edx, byte [STATE_8C08_W2]
    mov eax, dword [eax + STATE_383C_W2]
    sub eax, edx
    cmp eax, 0x78
    jge short .branch_42e5
    mov dword [esp + 0xc], 1
    jmp short .branch_42d7
.branch_4296:
    mov edx, edi
    shl edx, 8
    mov eax, dword [esp + 0xc]
    mov ax, word [nosplit edx + eax*2 + STATE_3B7C_W2]
    mov dword [esp + 0x14], eax
    cwde
    mov edx, eax
    shl edx, 5
    cmp dword [edx + STATE_C2E18_W4], 0x11
    jne short .branch_42d3
    mov dword [edx + STATE_C2E18_W4], 0x10
    call FUNCTION_157C
    mov dword [edx + STATE_C2E18_W4], 0x11
.branch_42d3:
    inc dword [esp + 0xc]
.branch_42d7:
    movsx eax, word [nosplit edi*2 + STATE_86F4_W2]
    cmp eax, dword [esp + 0xc]
    jg short .branch_4296
.branch_42e5:
    mov eax, edi
    shl eax, 2
    movzx edx, byte [STATE_8C08_W2]
    sub dword [eax + STATE_383C_W2], edx
    cmp dword [eax + STATE_383C_W2], 0
    jge short .branch_435d
    mov dword [eax + STATE_383C_W2], 0x2d0
    cmp dword [eax + STATE_3864_W2], 0
    jge short .branch_432c
    dec dword [eax + STATE_3874_W2]
    cmp dword [eax + STATE_3874_W2], 0
    jge short .branch_432c
    mov dword [eax + STATE_3874_W2], 1
.branch_432c:
    mov eax, edi
    shl eax, 2
    cmp dword [eax + STATE_3864_W2], 0
    jle short .branch_435d
    inc dword [eax + STATE_3874_W2]
    mov edx, dword [eax + STATE_3874_W2]
    cmp edx, dword [eax + STATE_386C_W2]
    jl short .branch_435d
    mov edx, dword [eax + STATE_386C_W2]
    sub edx, 2
    mov dword [eax + STATE_3874_W2], edx
.branch_435d:
    inc edi
.branch_435e:
    movsx eax, word [STATE_8A6C_W2]
    cmp edi, eax
    jl near .branch_3f45
    add esp, 0x20
    jmp near .branch_962a
.branch_4375:
    push esi
    push edi
    sub esp, 8
    mov esi, edx
    mov dword [esp + 4], 0
    mov dword [esp], 0
    movsx edx, ax
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov edi, dword [edx*4 + STATE_493C_W2]
    sub edi, dword [eax*8 + STATE_9ADFC_W4]
    mov esi, dword [edx*4 + STATE_494C_W2]
    sub esi, dword [eax*8 + STATE_9AE00_W4]
    mov eax, edi
    sub eax, dword [ebx]
    mov edx, esi
    sub edx, dword [ecx]
    cmp dword [ebx], 0
    jge short .branch_43c5
    cmp eax, strict dword 0xfffffea2
    jl short .branch_43d1
.branch_43c5:
    cmp dword [ebx], 0
    jle short .branch_43d9
    cmp eax, strict dword 0x15e
    jle short .branch_43d9
.branch_43d1:
    mov dword [esp + 4], 1
.branch_43d9:
    cmp dword [ecx], 0
    jge short .branch_43e6
    cmp edx, strict dword 0xfffffea2
    jl short .branch_43f3
.branch_43e6:
    cmp dword [ecx], 0
    jle short .branch_43fa
    cmp edx, strict dword 0x15e
    jle short .branch_43fa
.branch_43f3:
    mov dword [esp], 1
.branch_43fa:
    cmp word [esp + 4], 0
    jne short .branch_4442
    test edi, edi
    jge short .branch_440e
    lea edx, [edi + 0x15e]
    jmp short .branch_4414
.branch_440e:
    lea edx, [edi - 0x15e]
.branch_4414:
    mov eax, dword [ebx]
    call FUNCTION_253F9
    cmp eax, dword [ebx]
    sete al
    movzx eax, al
    mov edi, eax
    mov eax, edx
    call FUNCTION_253F9
    cmp eax, edx
    sete al
    movzx eax, al
    cmp eax, edi
    je short .branch_4440
    mov dword [ebx], 0
    jmp short .branch_4442
.branch_4440:
    mov dword [ebx], edx
.branch_4442:
    cmp word [esp], 0
    jne short .branch_4489
    test esi, esi
    jge short .branch_4455
    lea edx, [esi + 0x15e]
    jmp short .branch_445b
.branch_4455:
    lea edx, [esi - 0x15e]
.branch_445b:
    mov eax, dword [ecx]
    call FUNCTION_253F9
    cmp eax, dword [ecx]
    sete al
    movzx eax, al
    mov ebx, eax
    mov eax, edx
    call FUNCTION_253F9
    cmp eax, edx
    sete al
    movzx eax, al
    cmp eax, ebx
    je short .branch_4487
    mov dword [ecx], 0
    jmp short .branch_4489
.branch_4487:
    mov dword [ecx], edx
.branch_4489:
    add esp, 8
    pop edi
    pop esi
    ret
.branch_448f:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x30
    mov dword [esp + 0x28], 0
    movsx esi, word [STATE_EBD5E_W4]
.branch_44a7:
    cmp esi, -1
    je near .branch_5220
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov ebp, 0x7fffffff
    mov ax, word [STATE_EC5BA_W4]
    mov dword [esp + 0x2c], eax
    mov dword [esp + 0x20], eax
    inc dword [esp + 0x28]
.branch_44d3:
    movsx eax, word [esp + 0x20]
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    cmp eax, -1
    je short .branch_4533
    mov edx, eax
    shl edx, 2
    mov eax, dword [edi + STATE_9ADFC_W4]
    sub eax, dword [edx + STATE_493C_W2]
    call FUNCTION_253F9
    mov ebx, eax
    mov eax, dword [edi + STATE_9AE00_W4]
    sub eax, dword [edx + STATE_494C_W2]
    call FUNCTION_253F9
    add eax, ebx
    cmp eax, ebp
    jge short .branch_4520
    mov ebp, eax
    mov eax, dword [esp + 0x20]
    mov dword [esp + 0x2c], eax
.branch_4520:
    movsx eax, word [esp + 0x20]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    mov dword [esp + 0x20], eax
    jmp short .branch_44d3
.branch_4533:
    mov ax, word [edi + STATE_9AE0C_W4]
    cmp ax, strict word 0x700
    jb short .branch_4567
    jbe near .branch_46a6
    cmp ax, strict word 0x900
    jb short .branch_4561
    jbe near .branch_46a6
    cmp ax, strict word 0xa00
.branch_4556:
    je near .branch_46a6
    jmp near .branch_51f8
.branch_4561:
    cmp ax, strict word 0x800
    jmp short .branch_4556
.branch_4567:
    mov ebx, dword [esp + 0x28]
    dec ebx
    cmp ax, strict word 0x582
    jb short .branch_4583
    jbe near .branch_4e5b
    cmp ax, strict word 0x600
    je short .branch_4592
    jmp near .branch_51f8
.branch_4583:
    cmp ax, strict word 0xe8
    je near .branch_504e
    jmp near .branch_51f8
.branch_4592:
    movsx eax, word [edi + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    mov dword [edi + STATE_9AE04_W4], eax
    cmp word [nosplit esi*2 + STATE_518C_W2], 0
    je near .branch_51f8
    movsx eax, word [edi + STATE_9AE0E_W4]
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 9
    mov dword [esp + 4], eax
    mov ax, word [edi + STATE_9AE0E_W4]
    and ah, 7
    cwde
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 9
    mov dword [esp], eax
    movsx eax, word [esp + 0x2c]
    mov dword [esp + 0x10], eax
    mov edx, esi
    lea ebx, [esp + 4]
    mov ecx, esp
    call .branch_4375
    movsx eax, word [edi + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    mov dword [edi + STATE_9AE04_W4], eax
    movzx eax, byte [STATE_8C08_W2]
    push eax
    push 2
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    mov eax, esi
    mov edx, dword [esp + 0x18]
    mov ebx, dword [esp + 0x14]
    xor ecx, ecx
    call FUNCTION_1A44E
    test eax, eax
    je near .branch_51f8
    call FUNCTION_253BE
    test al, 3
    jne short .branch_468d
    mov eax, dword [esp + 0x10]
    mov edx, dword [eax*4 + STATE_494C_W2]
    sub edx, dword [edi + STATE_9AE00_W4]
    mov eax, dword [eax*4 + STATE_493C_W2]
    sub eax, dword [edi + STATE_9ADFC_W4]
    call FUNCTION_17140
    mov word [edi + STATE_9AE0E_W4], ax
    and byte [edi + STATE_9AE08_W4], 0xbf
    jmp near .branch_51f8
.branch_468d:
    mov ax, word [edi + STATE_9AE0E_W4]
    add ah, 4
.branch_4697:
    and ah, 7
    mov word [edi + STATE_9AE0E_W4], ax
    jmp near .branch_51f8
.branch_46a6:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    shl ebx, 3
    test byte [ebx + STATE_9AE08_W4], 0x80
    je near .branch_4d33
    mov cx, word [ebx + STATE_9AE0C_W4]
    lea eax, [esi + esi]
    cmp cx, strict word 0x800
    jb short .branch_46f5
    jbe near .branch_488d
    cmp cx, strict word 0x900
    jb near .branch_4d33
    jbe near .branch_4a1a
    cmp cx, strict word 0xa00
    je near .branch_4ba4
    jmp near .branch_4d33
.branch_46f5:
    cmp cx, strict word 0x700
    jne near .branch_4d33
    mov word [eax + STATE_498C_W2], 0
    movsx eax, word [ebx + STATE_9AE18_W4]
    mov edx, 6
    call FUNCTION_1A6C3
    mov ecx, eax
    mov edi, eax
    shl edi, 2
    add edi, eax
    mov eax, dword [ebx + STATE_9ADFC_W4]
    mov dword [edi*8 + STATE_9ADFC_W4], eax
    mov eax, dword [ebx + STATE_9AE00_W4]
    mov dword [edi*8 + STATE_9AE00_W4], eax
    movsx eax, word [ebx + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0xe00
    mov dword [edi*8 + STATE_9AE04_W4], eax
    mov byte [edi*8 + STATE_9AE08_W4], 0
    mov word [edi*8 + STATE_9AE0C_W4], 0x730
    mov byte [edi*8 + STATE_9AE09_W4], 0xec
    mov byte [edi*8 + STATE_9AE0A_W4], 0x20
    mov byte [edi*8 + STATE_9AE0B_W4], 0x20
    call FUNCTION_253BE
    xor ah, ah
    and al, 3
    mov dword [esp + 0x24], eax
    movsx ebx, word [esp + 0x2c]
    mov edx, dword [ebx*4 + STATE_494C_W2]
    sub edx, dword [edi*8 + STATE_9AE00_W4]
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    call FUNCTION_17140
    add eax, dword [esp + 0x24]
    add eax, strict dword 0x7f0
    and ah, 7
    mov word [edi*8 + STATE_9AE0E_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE10_W4], ax
    movsx eax, word [edi*8 + STATE_9AE0E_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE12_W4], ax
    mov edx, dword [ebx*4 + STATE_495C_W2]
    add edx, strict dword 0x800
    sub edx, dword [edi*8 + STATE_9AE04_W4]
    shl edx, 8
    mov eax, dword [ebx*4 + STATE_494C_W2]
    mov dword [esp + 0x1c], eax
    mov eax, dword [edi*8 + STATE_9AE00_W4]
    sub dword [esp + 0x1c], eax
    mov eax, dword [esp + 0x1c]
    imul eax, eax
    mov dword [esp + 0x1c], eax
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    imul eax, eax
    add eax, dword [esp + 0x1c]
    call FUNCTION_17226
    mov ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov word [edi*8 + STATE_9AE14_W4], ax
    mov word [edi*8 + STATE_9AE16_W4], si
    mov dword [edi*8 + STATE_9AE1C_W4], 0xfffffffc
    mov eax, 6
    jmp near .branch_4d2c
.branch_488d:
    mov word [eax + STATE_498C_W2], 0
    movsx eax, word [ebx + STATE_9AE18_W4]
    mov edx, 6
    call FUNCTION_1A6C3
    mov ecx, eax
    mov edi, eax
    shl edi, 2
    add edi, eax
    mov eax, dword [ebx + STATE_9ADFC_W4]
    mov dword [edi*8 + STATE_9ADFC_W4], eax
    mov eax, dword [ebx + STATE_9AE00_W4]
    mov dword [edi*8 + STATE_9AE00_W4], eax
    movsx eax, word [ebx + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0xc00
    mov dword [edi*8 + STATE_9AE04_W4], eax
    mov byte [edi*8 + STATE_9AE08_W4], 0
    mov word [edi*8 + STATE_9AE0C_W4], 0x830
    mov byte [edi*8 + STATE_9AE09_W4], 0xec
    mov byte [edi*8 + STATE_9AE0A_W4], 0x40
    mov byte [edi*8 + STATE_9AE0B_W4], 0x40
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    mov dword [esp + 0x24], eax
    movsx ebx, word [esp + 0x2c]
    mov edx, dword [ebx*4 + STATE_494C_W2]
    sub edx, dword [edi*8 + STATE_9AE00_W4]
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    call FUNCTION_17140
    add eax, dword [esp + 0x24]
    add eax, strict dword 0x7f0
    and ah, 7
    mov word [edi*8 + STATE_9AE0E_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE10_W4], ax
    movsx eax, word [edi*8 + STATE_9AE0E_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE12_W4], ax
    mov edx, dword [ebx*4 + STATE_495C_W2]
    add edx, strict dword 0x800
    sub edx, dword [edi*8 + STATE_9AE04_W4]
    shl edx, 8
    mov eax, dword [ebx*4 + STATE_494C_W2]
    mov dword [esp + 0x1c], eax
    mov eax, dword [edi*8 + STATE_9AE00_W4]
    sub dword [esp + 0x1c], eax
    mov eax, dword [esp + 0x1c]
    imul eax, eax
    mov dword [esp + 0x1c], eax
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    imul eax, eax
    add eax, dword [esp + 0x1c]
    call FUNCTION_17226
    mov ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov word [edi*8 + STATE_9AE14_W4], ax
    mov word [edi*8 + STATE_9AE16_W4], si
    mov dword [edi*8 + STATE_9AE1C_W4], 0xfffffff8
    mov eax, 8
    jmp near .branch_4d2c
.branch_4a1a:
    mov word [eax + STATE_498C_W2], 0
    movsx eax, word [ebx + STATE_9AE18_W4]
    mov edx, 6
    call FUNCTION_1A6C3
    mov ecx, eax
    mov edi, eax
    shl edi, 2
    add edi, eax
    mov eax, dword [ebx + STATE_9ADFC_W4]
    mov dword [edi*8 + STATE_9ADFC_W4], eax
    mov eax, dword [ebx + STATE_9AE00_W4]
    mov dword [edi*8 + STATE_9AE00_W4], eax
    movsx eax, word [ebx + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0xa00
    mov dword [edi*8 + STATE_9AE04_W4], eax
    mov byte [edi*8 + STATE_9AE08_W4], 0
    mov word [edi*8 + STATE_9AE0C_W4], 0x930
    mov byte [edi*8 + STATE_9AE09_W4], 0xec
    mov byte [edi*8 + STATE_9AE0A_W4], 0x40
    mov byte [edi*8 + STATE_9AE0B_W4], 0x40
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    mov dword [esp + 0x24], eax
    movsx ebx, word [esp + 0x2c]
    mov edx, dword [ebx*4 + STATE_494C_W2]
    sub edx, dword [edi*8 + STATE_9AE00_W4]
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    call FUNCTION_17140
    add eax, dword [esp + 0x24]
    add eax, strict dword 0x7f8
    and ah, 7
    mov word [edi*8 + STATE_9AE0E_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE10_W4], ax
    movsx eax, word [edi*8 + STATE_9AE0E_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE12_W4], ax
    mov edx, dword [ebx*4 + STATE_495C_W2]
    add edx, strict dword 0x800
    sub edx, dword [edi*8 + STATE_9AE04_W4]
    shl edx, 8
    mov eax, dword [ebx*4 + STATE_494C_W2]
    mov dword [esp + 0x1c], eax
    mov eax, dword [edi*8 + STATE_9AE00_W4]
    sub dword [esp + 0x1c], eax
    mov eax, dword [esp + 0x1c]
    imul eax, eax
    mov dword [esp + 0x1c], eax
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    imul eax, eax
    add eax, dword [esp + 0x1c]
    call FUNCTION_17226
    mov ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov word [edi*8 + STATE_9AE14_W4], ax
    mov word [edi*8 + STATE_9AE16_W4], si
    mov dword [edi*8 + STATE_9AE1C_W4], 0xfffffff0
    xor eax, eax
    jmp near .branch_4d2c
.branch_4ba4:
    mov word [eax + STATE_498C_W2], 0
    movsx eax, word [ebx + STATE_9AE18_W4]
    mov edx, 6
    call FUNCTION_1A6C3
    mov ecx, eax
    mov edi, eax
    shl edi, 2
    add edi, eax
    mov eax, dword [ebx + STATE_9ADFC_W4]
    mov dword [edi*8 + STATE_9ADFC_W4], eax
    mov eax, dword [ebx + STATE_9AE00_W4]
    mov dword [edi*8 + STATE_9AE00_W4], eax
    movsx eax, word [ebx + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0xa00
    mov dword [edi*8 + STATE_9AE04_W4], eax
    mov byte [edi*8 + STATE_9AE08_W4], 0
    mov word [edi*8 + STATE_9AE0C_W4], 0xa30
    mov byte [edi*8 + STATE_9AE09_W4], 0xe7
    mov byte [edi*8 + STATE_9AE0A_W4], 0x40
    mov byte [edi*8 + STATE_9AE0B_W4], 0x40
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    mov dword [esp + 0x24], eax
    movsx ebx, word [esp + 0x2c]
    mov edx, dword [ebx*4 + STATE_494C_W2]
    sub edx, dword [edi*8 + STATE_9AE00_W4]
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    call FUNCTION_17140
    add eax, dword [esp + 0x24]
    add eax, strict dword 0x7f8
    and ah, 7
    mov word [edi*8 + STATE_9AE0E_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE10_W4], ax
    movsx eax, word [edi*8 + STATE_9AE0E_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [edi*8 + STATE_9AE12_W4], ax
    mov edx, dword [ebx*4 + STATE_495C_W2]
    add edx, strict dword 0x800
    sub edx, dword [edi*8 + STATE_9AE04_W4]
    shl edx, 8
    mov eax, dword [ebx*4 + STATE_494C_W2]
    mov dword [esp + 0x1c], eax
    mov eax, dword [edi*8 + STATE_9AE00_W4]
    sub dword [esp + 0x1c], eax
    mov eax, dword [esp + 0x1c]
    imul eax, eax
    mov dword [esp + 0x1c], eax
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edi*8 + STATE_9ADFC_W4]
    imul eax, eax
    add eax, dword [esp + 0x1c]
    call FUNCTION_17226
    mov ebx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov word [edi*8 + STATE_9AE14_W4], ax
    mov word [edi*8 + STATE_9AE16_W4], si
    mov dword [edi*8 + STATE_9AE1C_W4], 0xffffffe0
    mov eax, 2
.branch_4d2c:
    mov edx, ecx
    call .branch_ad29
.branch_4d33:
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    movsx eax, word [edi + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    mov dword [edi + STATE_9AE04_W4], eax
    cmp word [nosplit esi*2 + STATE_498C_W2], 0
    je near .branch_51f8
    movsx eax, word [edi + STATE_9AE0E_W4]
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 9
    mov dword [esp + 4], eax
    mov ax, word [edi + STATE_9AE0E_W4]
    and ah, 7
    cwde
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 9
    mov dword [esp], eax
    movsx eax, word [esp + 0x2c]
    mov dword [esp + 8], eax
    mov edx, esi
    lea ebx, [esp + 4]
    mov ecx, esp
    call .branch_4375
    movzx eax, byte [STATE_8C08_W2]
    push eax
    push 2
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    mov eax, esi
    mov edx, dword [esp + 0x18]
    mov ebx, dword [esp + 0x14]
    xor ecx, ecx
    call FUNCTION_1A44E
    test eax, eax
    je near .branch_51f8
    mov eax, dword [esp + 8]
    mov edx, dword [eax*4 + STATE_494C_W2]
    sub edx, dword [edi + STATE_9AE00_W4]
    mov eax, dword [eax*4 + STATE_493C_W2]
    sub eax, dword [edi + STATE_9ADFC_W4]
    call FUNCTION_17140
    and ah, 7
    mov edx, eax
    movsx eax, word [edi + STATE_9AE0E_W4]
    movsx edx, dx
    add eax, strict dword 0x800
    sub eax, edx
    and eax, strict dword 0x7ff
    cmp eax, strict dword 0x400
    jge short .branch_4e45
    mov dx, word [edi + STATE_9AE0E_W4]
    add dh, 8
    movzx ax, byte [STATE_8C08_W2]
    add eax, eax
    sub edx, eax
    mov eax, edx
    jmp near .branch_4697
.branch_4e45:
    movzx ax, byte [STATE_8C08_W2]
    add eax, eax
    add ax, word [edi + STATE_9AE0E_W4]
    jmp near .branch_4697
.branch_4e5b:
    movsx edx, word [edi + STATE_9AE18_W4]
    push edx
    cwde
    movsx eax, word [nosplit eax*2 + STATE_8CAFC_W4]
    shl eax, 7
    mov dword [esp + 0x2c], ebx
    mov edx, dword [edi + STATE_9AE04_W4]
    sub edx, eax
    push edx
    push dword [edi + STATE_9AE00_W4]
    push dword [edi + STATE_9ADFC_W4]
    movsx edx, word [esp + 0x3c]
    movsx ecx, word [nosplit edx*2 + STATE_872C_W2]
    shl edx, 2
    mov dword [esp + 0x28], edx
    mov ebx, dword [edx + STATE_495C_W2]
    mov edx, dword [edx + STATE_494C_W2]
    mov eax, dword [esp + 0x28]
    mov eax, dword [eax + STATE_493C_W2]
    call FUNCTION_1AC2B
    cmp eax, 1
    jne near .branch_51f8
    call FUNCTION_253BE
    test al, 7
    jne near .branch_51f8
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 6
    call FUNCTION_1A6C3
    mov ecx, eax
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9ADFC_W4]
    mov dword [ebx*8 + STATE_9ADFC_W4], eax
    mov eax, dword [edi + STATE_9AE00_W4]
    mov dword [ebx*8 + STATE_9AE00_W4], eax
    movsx eax, word [edi + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0xa00
    mov dword [ebx*8 + STATE_9AE04_W4], eax
    mov byte [ebx*8 + STATE_9AE08_W4], 0
    mov word [ebx*8 + STATE_9AE0C_W4], 0x52a
    mov byte [ebx*8 + STATE_9AE09_W4], 0xec
    mov byte [ebx*8 + STATE_9AE0A_W4], 0x20
    mov byte [ebx*8 + STATE_9AE0B_W4], 0x20
    call FUNCTION_253BE
    mov edi, eax
    and edi, 1
    mov edx, dword [esp + 0x18]
    mov edx, dword [edx + STATE_494C_W2]
    sub edx, dword [ebx*8 + STATE_9AE00_W4]
    mov eax, dword [esp + 0x18]
    mov eax, dword [eax + STATE_493C_W2]
    sub eax, dword [ebx*8 + STATE_9ADFC_W4]
    call FUNCTION_17140
    add eax, edi
    add eax, strict dword 0x7f8
    and ah, 7
    mov word [ebx*8 + STATE_9AE0E_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9AE10_W4], ax
    movsx eax, word [ebx*8 + STATE_9AE0E_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9AE12_W4], ax
    mov edx, dword [esp + 0x18]
    mov edx, dword [edx + STATE_495C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9AE04_W4]
    shl edx, 8
    mov eax, dword [esp + 0x18]
    mov eax, dword [eax + STATE_494C_W2]
    sub eax, dword [ebx*8 + STATE_9AE00_W4]
    imul eax, eax
    mov dword [esp + 0x1c], eax
    mov eax, dword [esp + 0x18]
    mov eax, dword [eax + STATE_493C_W2]
    sub eax, dword [ebx*8 + STATE_9ADFC_W4]
    imul eax, eax
    add eax, dword [esp + 0x1c]
    call FUNCTION_17226
    mov edi, eax
    mov eax, edx
    sar edx, 0x1f
    idiv edi
    mov word [ebx*8 + STATE_9AE14_W4], ax
    mov word [ebx*8 + STATE_9AE16_W4], si
    mov dword [ebx*8 + STATE_9AE1C_W4], 0xfffffff0
    xor eax, eax
    mov edx, ecx
    call .branch_ad29
    jmp near .branch_51f8
.branch_504e:
    movsx edx, word [edi + STATE_9AE18_W4]
    push edx
    cwde
    movsx eax, word [nosplit eax*2 + STATE_8CAFC_W4]
    shl eax, 7
    mov dword [esp + 0x2c], ebx
    mov edx, dword [edi + STATE_9AE04_W4]
    sub edx, eax
    push edx
    push dword [edi + STATE_9AE00_W4]
    push dword [edi + STATE_9ADFC_W4]
    movsx edx, word [esp + 0x3c]
    movsx ecx, word [nosplit edx*2 + STATE_872C_W2]
    shl edx, 2
    mov dword [esp + 0x24], edx
    mov ebx, dword [edx + STATE_495C_W2]
    mov edx, dword [edx + STATE_494C_W2]
    mov eax, dword [esp + 0x24]
    mov eax, dword [eax + STATE_493C_W2]
    call FUNCTION_1AC2B
    cmp eax, 1
    jne near .branch_51f8
    call FUNCTION_253BE
    test al, 3
    jne near .branch_51f8
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 6
    call FUNCTION_1A6C3
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9ADFC_W4]
    mov dword [ebx*8 + STATE_9ADFC_W4], eax
    mov eax, dword [edi + STATE_9AE00_W4]
    mov dword [ebx*8 + STATE_9AE00_W4], eax
    movsx eax, word [edi + STATE_9AE18_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    sub eax, strict dword 0xa00
    mov dword [ebx*8 + STATE_9AE04_W4], eax
    mov byte [ebx*8 + STATE_9AE08_W4], 0
    mov word [ebx*8 + STATE_9AE0C_W4], 0x49b
    mov byte [ebx*8 + STATE_9AE09_W4], 0xec
    mov byte [ebx*8 + STATE_9AE0A_W4], 0x20
    mov byte [ebx*8 + STATE_9AE0B_W4], 0x20
    call FUNCTION_253BE
    and ah, 7
    mov word [ebx*8 + STATE_9AE0E_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9AE10_W4], ax
    movsx eax, word [ebx*8 + STATE_9AE0E_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9AE12_W4], ax
    mov edx, dword [esp + 0x14]
    mov edx, dword [edx + STATE_495C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9AE04_W4]
    shl edx, 8
    mov ecx, dword [esp + 0x14]
    mov ecx, dword [ecx + STATE_494C_W2]
    sub ecx, dword [ebx*8 + STATE_9AE00_W4]
    imul ecx, ecx
    mov eax, dword [esp + 0x14]
    mov eax, dword [eax + STATE_493C_W2]
    sub eax, dword [ebx*8 + STATE_9ADFC_W4]
    imul eax, eax
    add eax, ecx
    call FUNCTION_17226
    mov ecx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [ebx*8 + STATE_9AE14_W4], ax
    mov word [ebx*8 + STATE_9AE16_W4], si
    mov dword [ebx*8 + STATE_9AE1C_W4], 0xfffffff8
.branch_51f8:
    mov esi, dword [esp + 0xc]
    cmp esi, -1
    jne near .branch_44a7
    cmp word [esp + 0x28], 1
    jg near .branch_44a7
    mov eax, dword [STATE_8808_W2]
    mov dword [STATE_8798_W2], eax
    jmp near .branch_44a7
.branch_5220:
    movsx eax, word [esp + 0x28]
    mov dword [STATE_8824_W2], eax
    movsx eax, word [STATE_1767_W2]
    mov dword [STATE_881C_W2], eax
    movsx edx, word [STATE_175D_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    movzx edx, byte [eax + STATE_177D_W2]
    mov dword [STATE_8820_W2], edx
    cmp word [esp + 0x28], 1
    jg short .branch_52b1
    movzx ax, byte [eax + STATE_177D_W2]
    cmp ax, word [STATE_1767_W2]
    je short .branch_52b1
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [STATE_8798_W2]
    mov dword [STATE_8828_W2], eax
    cmp eax, strict dword 0x1f4
    jle short .branch_5297
    mov edx, dword [STATE_881C_W2]
    cmp edx, esi
    je short .branch_5297
    mov eax, 0x7d0
    call .branch_cf2d
    jmp short .branch_52d7
.branch_5297:
    cmp eax, strict dword 0x30c
    jle short .branch_52d7
    movsx edx, word [STATE_175D_W2]
    mov eax, edx
    movzx eax, byte [edx + eax*4 + STATE_177D_W2]
    jmp short .branch_52c8
.branch_52b1:
    cmp word [esp + 0x28], 1
    jle short .branch_52d7
    cmp word [STATE_1767_W2], 8
    je short .branch_52d7
    mov eax, 8
.branch_52c8:
    mov edx, 1
    mov ebx, 0x3e8
    call .branch_ced1
.branch_52d7:
    movsx esi, word [STATE_EBD68_W4]
.branch_52de:
    cmp esi, -1
    je near .branch_67bd
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    cmp word [edx + STATE_9AE0C_W4], strict word 0x48e
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x484
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x470
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x45c
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x49b
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x4a8
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x4b3
    je short .branch_5359
    cmp word [edx + STATE_9AE0C_W4], strict word 0x4be
    jne near .branch_541c
.branch_5359:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9AE14_W4]
    add dword [eax + STATE_9AE04_W4], edx
    movzx dx, byte [STATE_8C08_W2]
    shl edx, 5
    add word [eax + STATE_9AE14_W4], dx
    movsx edx, word [eax + STATE_9AE18_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E04_W4]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9AE04_W4]
    jle short .branch_53b8
    mov dword [eax + STATE_9AE04_W4], edx
    movsx edx, word [eax + STATE_9AE14_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9AE14_W4], dx
.branch_53b8:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9AE18_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E10_W4]
    sub edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9AE04_W4]
    jge short .branch_53f8
    mov dword [eax + STATE_9AE04_W4], edx
    movsx edx, word [eax + STATE_9AE14_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9AE14_W4], dx
.branch_53f8:
    mov eax, esi
    shl eax, 2
    lea edx, [esi + eax]
    shl edx, 3
    movsx eax, word [edx + STATE_9AE10_W4]
    mov dword [esp + 4], eax
    movsx eax, word [edx + STATE_9AE12_W4]
    mov dword [esp], eax
    xor ecx, ecx
    jmp short .branch_5484
.branch_541c:
    cmp word [edx + STATE_9AE0C_W4], strict word 0x4eb
    jne short .branch_5468
    add word [edx + STATE_9AE0E_W4], 0x10
    movsx ebx, word [edx + STATE_9AE0E_W4]
    lea eax, [ebx + 0xa00]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 5
    mov dword [esp + 4], eax
    lea eax, [ebx + 0x800]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    sar eax, 5
    jmp short .branch_547a
.branch_5468:
    movsx eax, word [edx + STATE_9AE10_W4]
    mov dword [esp + 4], eax
    movsx eax, word [edx + STATE_9AE12_W4]
.branch_547a:
    mov dword [esp], eax
    movsx ecx, word [edx + STATE_9AE14_W4]
.branch_5484:
    movzx eax, byte [STATE_8C08_W2]
    push eax
    push 1
    push strict dword 0x400
    push strict dword 0x400
    push 0x40
    mov eax, esi
    mov edx, dword [esp + 0x18]
    mov ebx, dword [esp + 0x14]
    call FUNCTION_1A44E
    mov ecx, eax
    test eax, eax
    je near .branch_64af
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    mov ax, word [edi + STATE_9AE0C_W4]
    cmp ax, strict word 0x4b3
    jb near .branch_5548
    jbe near .branch_56cc
    cmp ax, strict word 0x52a
    jb short .branch_551a
    jbe near .branch_5bff
    cmp ax, strict word 0x830
    jb short .branch_550b
    jbe near .branch_5b49
    cmp ax, strict word 0x930
    jb near .branch_5d4e
    jbe near .branch_5bff
    cmp ax, strict word 0xa30
    je near .branch_5c88
    jmp near .branch_5d4e
.branch_550b:
    cmp ax, strict word 0x730
    je near .branch_5a8d
    jmp near .branch_5d4e
.branch_551a:
    cmp ax, strict word 0x4c9
    jb short .branch_5539
    cmp ax, strict word 0x4d1
    jbe near .branch_583d
    cmp ax, strict word 0x4eb
    je near .branch_590e
    jmp near .branch_5d4e
.branch_5539:
    cmp ax, strict word 0x4be
    je near .branch_5782
    jmp near .branch_5d4e
.branch_5548:
    cmp ax, strict word 0x47a
    jb short .branch_558a
    jbe near .branch_59c3
    cmp ax, strict word 0x48e
    jb short .branch_557b
    jbe near .branch_59c3
    cmp ax, strict word 0x49b
    jb near .branch_5d4e
    jbe short .branch_55a2
    cmp ax, strict word 0x4a8
    je near .branch_5658
    jmp near .branch_5d4e
.branch_557b:
    cmp ax, strict word 0x484
.branch_557f:
    je near .branch_59c3
    jmp near .branch_5d4e
.branch_558a:
    cmp ax, strict word 0x466
    jb short .branch_559c
    jbe near .branch_59c3
    cmp ax, strict word 0x470
    jmp short .branch_557f
.branch_559c:
    cmp ax, strict word 0x45c
    jmp short .branch_557f
.branch_55a2:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9AE0C_W4], 0x54e
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    add edx, strict dword 0xa00
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov byte [eax*8 + STATE_9AE09_W4], 0xe8
    mov byte [eax*8 + STATE_9AE0A_W4], 0x80
    mov byte [eax*8 + STATE_9AE0B_W4], 0x80
.branch_5611:
    mov word [eax*8 + STATE_9AE0E_W4], 0
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edi + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x40
    jmp near .branch_5d4e
.branch_5658:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9AE0C_W4], 0x541
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    add edx, strict dword 0xa00
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov byte [eax*8 + STATE_9AE09_W4], 0xe8
    mov byte [eax*8 + STATE_9AE0A_W4], 0x48
    mov byte [eax*8 + STATE_9AE0B_W4], 0x48
    jmp near .branch_5611
.branch_56cc:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9AE0C_W4], 0x54a
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    add edx, strict dword 0x600
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov byte [eax*8 + STATE_9AE09_W4], 0xe8
    mov byte [eax*8 + STATE_9AE0A_W4], 0x48
    mov byte [eax*8 + STATE_9AE0B_W4], 0x48
    mov word [eax*8 + STATE_9AE0E_W4], 0
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edi + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x50
    jmp near .branch_5d4e
.branch_5782:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9AE0C_W4], 0x559
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    add edx, strict dword 0x800
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov byte [eax*8 + STATE_9AE09_W4], 0xe8
    mov byte [eax*8 + STATE_9AE0A_W4], 0x40
    mov byte [eax*8 + STATE_9AE0B_W4], 0x40
    mov dx, word [edi + STATE_9AE0E_W4]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edi + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x64
    jmp near .branch_5d4e
.branch_583d:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    call FUNCTION_253BE
    xor ah, ah
    and al, 3
    mov ebx, 0x55e
    add ebx, eax
    mov eax, edx
    shl edx, 2
    add edx, eax
    mov word [edx*8 + STATE_9AE0C_W4], bx
    mov eax, dword [edi + STATE_9ADFC_W4]
    mov dword [edx*8 + STATE_9ADFC_W4], eax
    mov eax, dword [edi + STATE_9AE00_W4]
    mov dword [edx*8 + STATE_9AE00_W4], eax
    mov eax, dword [edi + STATE_9AE04_W4]
    add eax, strict dword 0x1000
    mov dword [edx*8 + STATE_9AE04_W4], eax
    mov byte [edx*8 + STATE_9AE08_W4], 0
    mov byte [edx*8 + STATE_9AE09_W4], 0xe8
    mov byte [edx*8 + STATE_9AE0A_W4], 0x30
    mov byte [edx*8 + STATE_9AE0B_W4], 0x30
    mov ax, word [edi + STATE_9AE0E_W4]
    mov word [edx*8 + STATE_9AE0E_W4], ax
    mov word [edx*8 + STATE_9AE10_W4], 0
    mov word [edx*8 + STATE_9AE12_W4], 0
    mov word [edx*8 + STATE_9AE14_W4], 0
    mov ax, word [edi + STATE_9AE16_W4]
    mov word [edx*8 + STATE_9AE16_W4], ax
    call FUNCTION_253BE
    and eax, 0x7f
    add eax, 0x64
.branch_5902:
    mov dword [edx*8 + STATE_9AE1C_W4], eax
    jmp near .branch_5d4e
.branch_590e:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl edx, 2
    add edx, eax
    mov word [edx*8 + STATE_9AE0C_W4], 0x530
    mov eax, dword [edi + STATE_9ADFC_W4]
    mov dword [edx*8 + STATE_9ADFC_W4], eax
    mov eax, dword [edi + STATE_9AE00_W4]
    mov dword [edx*8 + STATE_9AE00_W4], eax
    mov eax, dword [edi + STATE_9AE04_W4]
    add eax, strict dword 0x1400
    mov dword [edx*8 + STATE_9AE04_W4], eax
    mov byte [edx*8 + STATE_9AE08_W4], 0
    mov byte [edx*8 + STATE_9AE09_W4], 0xe8
    mov byte [edx*8 + STATE_9AE0A_W4], 0x48
    mov byte [edx*8 + STATE_9AE0B_W4], 0x48
    mov word [edx*8 + STATE_9AE0E_W4], 0
    mov word [edx*8 + STATE_9AE10_W4], 0
    mov word [edx*8 + STATE_9AE12_W4], 0
    mov word [edx*8 + STATE_9AE14_W4], 0
    mov ax, word [edi + STATE_9AE16_W4]
    mov word [edx*8 + STATE_9AE16_W4], ax
    call FUNCTION_253BE
    and eax, 0x3f
    add eax, 0xc
    jmp near .branch_5902
.branch_59c3:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    movsx eax, word [ebx*8 + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [ebx*8 + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [ebx*8 + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [ebx*8 + STATE_9AE04_W4]
    add edx, strict dword 0xd00
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0x554
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x60
    mov byte [eax*8 + STATE_9AE0B_W4], 0x60
    mov word [eax*8 + STATE_9AE0E_W4], 0
.branch_5a47:
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [ebx*8 + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x3f
    movsx edx, word [ebx*8 + STATE_9AE16_W4]
    jmp near .branch_5d3f
.branch_5a8d:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0x734
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x20
    mov byte [eax*8 + STATE_9AE0B_W4], 0x20
    mov dx, word [edi + STATE_9AE0E_W4]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edi + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x3f
.branch_5b3d:
    movsx edx, word [edi + STATE_9AE16_W4]
    jmp near .branch_5d3f
.branch_5b49:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    add edx, strict dword 0xd00
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0x554
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x10
    mov byte [eax*8 + STATE_9AE0B_W4], 0x10
    mov word [eax*8 + STATE_9AE0E_W4], 0
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edi + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x30
    jmp near .branch_5b3d
.branch_5bff:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    movsx eax, word [ebx*8 + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [ebx*8 + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [ebx*8 + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [ebx*8 + STATE_9AE04_W4]
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0x934
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x20
    mov byte [eax*8 + STATE_9AE0B_W4], 0x20
    mov dx, word [ebx*8 + STATE_9AE0E_W4]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    jmp near .branch_5a47
.branch_5c88:
    movsx eax, word [edi + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [edi + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], edx
    mov edx, dword [edi + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], edx
    mov edx, dword [edi + STATE_9AE04_W4]
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0C_W4], 0xa34
    mov byte [eax*8 + STATE_9AE09_W4], 0xe9
    mov byte [eax*8 + STATE_9AE0A_W4], 0x18
    mov byte [eax*8 + STATE_9AE0B_W4], 0x18
    mov dx, word [edi + STATE_9AE0E_W4]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edi + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov dword [eax*8 + STATE_9AE1C_W4], 0x3f
    movsx edx, word [edi + STATE_9AE16_W4]
.branch_5d3f:
    mov eax, edx
    shl eax, 2
    add eax, edx
    and byte [eax*8 + STATE_9AE08_W4], 0x7f
.branch_5d4e:
    mov eax, ecx
    and eax, strict dword 0xc000
    cmp eax, strict dword 0x4000
    je short .branch_5d67
    cmp eax, strict dword 0x8000
    jne near .branch_5e8a
.branch_5d67:
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x4b3
    jb short .branch_5de4
    jbe near .branch_5e25
    cmp ax, strict word 0x52a
    jb short .branch_5dc8
    jbe near .branch_5e1e
    cmp ax, strict word 0x830
    jb short .branch_5db9
    jbe near .branch_5e32
    cmp ax, strict word 0x930
    jb near .branch_5e3e
    jbe near .branch_5e1e
    cmp ax, strict word 0xa30
.branch_5dae:
    je near .branch_5e25
    jmp near .branch_5e3e
.branch_5db9:
    cmp ax, strict word 0x730
    je near .branch_5e1e
    jmp near .branch_5e3e
.branch_5dc8:
    cmp ax, strict word 0x4c9
    jb short .branch_5dde
    cmp ax, strict word 0x4d1
    jbe near .branch_5e25
    cmp ax, strict word 0x4eb
    jmp short .branch_5dae
.branch_5dde:
    cmp ax, strict word 0x4be
    jmp short .branch_5dae
.branch_5de4:
    cmp ax, strict word 0x47a
    jb short .branch_5e0a
    jbe short .branch_5e32
    cmp ax, strict word 0x48e
    jb short .branch_5e02
    jbe short .branch_5e32
    cmp ax, strict word 0x49b
    jb short .branch_5e3e
    jbe short .branch_5e25
    cmp ax, strict word 0x4a8
    jmp short .branch_5dae
.branch_5e02:
    cmp ax, strict word 0x484
.branch_5e06:
    je short .branch_5e32
    jmp short .branch_5e3e
.branch_5e0a:
    cmp ax, strict word 0x466
    jb short .branch_5e18
    jbe short .branch_5e32
    cmp ax, strict word 0x470
    jmp short .branch_5e06
.branch_5e18:
    cmp ax, strict word 0x45c
    jmp short .branch_5e06
.branch_5e1e:
    mov eax, 0x27
    jmp short .branch_5e37
.branch_5e25:
    call FUNCTION_253BE
    and eax, 7
    add eax, 0x25
    jmp short .branch_5e37
.branch_5e32:
    mov eax, 0x31
.branch_5e37:
    mov edx, esi
    call .branch_ad29
.branch_5e3e:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4eb
    jne near .branch_67ac
    and ecx, strict dword 0xc000
    cmp ecx, strict dword 0x4000
    je near .branch_67ac
    mov dx, word [eax + STATE_9AE0E_W4]
    add dh, 0xa
    and dh, 7
    mov word [eax + STATE_9AE0E_W4], dx
    sub word [eax + STATE_9AE14_W4], 2
    jmp near .branch_67b4
.branch_5e8a:
    cmp eax, strict dword 0xc000
    jne near .branch_5f98
    mov edi, ecx
    and edi, strict dword 0xfff
    mov eax, edi
    shl eax, 2
    add eax, edi
    shl eax, 3
    cmp word [eax + STATE_9AE0C_W4], strict word 0x100
    jl near .branch_5f36
    cmp word [eax + STATE_9AE0C_W4], strict word 0x140
    jge near .branch_5f36
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x4b3
    jb short .branch_5ef9
    jbe short .branch_5f0f
    cmp ax, strict word 0x4c9
    jb short .branch_5ef3
    cmp ax, strict word 0x4d1
    jbe short .branch_5f0f
    cmp ax, strict word 0x4eb
.branch_5eec:
    je short .branch_5f0f
    jmp near .branch_67ac
.branch_5ef3:
    cmp ax, strict word 0x4be
    jmp short .branch_5eec
.branch_5ef9:
    cmp ax, strict word 0x49b
    jb near .branch_67ac
    jbe short .branch_5f0f
    cmp ax, strict word 0x4a8
    jne near .branch_67ac
.branch_5f0f:
    call FUNCTION_253BE
    and eax, 7
    add eax, 0x25
    mov edx, esi
    call .branch_ad29
    mov eax, edi
    shl eax, 2
    add eax, edi
    add word [eax*8 + STATE_9AE0C_W4], 0x40
    jmp near .branch_67ac
.branch_5f36:
    mov eax, esi
    shl eax, 2
    add eax, esi
    movsx eax, word [eax*8 + STATE_9AE16_W4]
    cmp eax, edi
    je short .branch_5f98
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_5f6e
    jbe short .branch_5f98
    cmp ax, strict word 0x900
    jb short .branch_5f7c
    jbe short .branch_5f98
    cmp ax, strict word 0xa00
    jmp short .branch_5f7a
.branch_5f6e:
    cmp ax, strict word 0x600
    jb short .branch_5f7c
    jbe short .branch_5f98
    cmp ax, strict word 0x700
.branch_5f7a:
    je short .branch_5f98
.branch_5f7c:
    mov eax, esi
    shl eax, 2
    add eax, esi
    cmp word [eax*8 + STATE_9AE0C_W4], strict word 0x4eb
    je near .branch_67b4
    jmp near .branch_67ac
.branch_5f98:
    mov edi, ecx
    and edi, strict dword 0xfff
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9AE16_W4]
    cmp edx, edi
    je near .branch_64af
    cmp word [eax + STATE_9AE0C_W4], strict word 0x730
    je near .branch_64af
    cmp word [eax + STATE_9AE0C_W4], strict word 0x830
    je near .branch_64af
    cmp word [eax + STATE_9AE0C_W4], strict word 0x930
    je near .branch_64af
    cmp word [eax + STATE_9AE0C_W4], strict word 0xa30
    je near .branch_64af
    cmp word [eax + STATE_9AE0C_W4], strict word 0x52a
    je near .branch_64af
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_6032
    jbe short .branch_6048
    cmp ax, strict word 0x900
    jb near .branch_64af
    jbe short .branch_6048
    cmp ax, strict word 0xa00
    je short .branch_6048
    jmp near .branch_64af
.branch_6032:
    cmp ax, strict word 0x600
    jb near .branch_64af
    jbe short .branch_6048
    cmp ax, strict word 0x700
    jne near .branch_64af
.branch_6048:
    mov eax, edi
    shl eax, 2
    add eax, edi
    shl eax, 3
    cmp dword [eax + STATE_9AE1C_W4], 0
    jle short .branch_609a
    mov edx, esi
    shl edx, 2
    lea ebx, [esi + edx]
    shl ebx, 3
    mov edx, dword [STATE_87B0_W2]
    add edx, dword [ebx + STATE_9AE1C_W4]
    sub dword [eax + STATE_9AE1C_W4], edx
    mov byte [STATE_8C09_W2], 0x20
    and byte [eax + STATE_9AE08_W4], 7
    add byte [eax + STATE_9AE08_W4], 0x20
    mov edx, dword [STATE_8808_W2]
    mov dword [edi*4 + STATE_598C_W2], edx
.branch_609a:
    mov eax, edi
    shl eax, 2
    lea edx, [edi + eax]
    shl edx, 3
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [edx + STATE_9AE1C_W4], 0
    jle near .branch_6279
    cmp word [eax + STATE_9AE0C_W4], strict word 0x49b
    je short .branch_6117
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4a8
    je short .branch_6117
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4b3
    je short .branch_6117
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4be
    je short .branch_6117
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4c9
    jl short .branch_60fe
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4d1
    jle short .branch_6117
.branch_60fe:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4eb
    jne near .branch_6184
.branch_6117:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_6145
    jbe short .branch_6170
    cmp ax, strict word 0x900
    jb near .branch_6229
    jbe short .branch_617a
    cmp ax, strict word 0xa00
    je short .branch_615c
    jmp near .branch_6229
.branch_6145:
    cmp ax, strict word 0x600
    jb near .branch_6229
    jbe short .branch_615c
    cmp ax, strict word 0x700
    je short .branch_6166
    jmp near .branch_6229
.branch_615c:
    mov eax, 0xc
    jmp near .branch_6222
.branch_6166:
    mov eax, 0x44
    jmp near .branch_6222
.branch_6170:
    mov eax, 0x46
    jmp near .branch_6222
.branch_617a:
    mov eax, 0x49
    jmp near .branch_6222
.branch_6184:
    cmp word [eax + STATE_9AE0C_W4], strict word 0x48e
    je short .branch_61ca
    cmp word [eax + STATE_9AE0C_W4], strict word 0x484
    je short .branch_61ca
    cmp word [eax + STATE_9AE0C_W4], strict word 0x47a
    je short .branch_61ca
    cmp word [eax + STATE_9AE0C_W4], strict word 0x470
    je short .branch_61ca
    cmp word [eax + STATE_9AE0C_W4], strict word 0x466
    je short .branch_61ca
    cmp word [eax + STATE_9AE0C_W4], strict word 0x45c
    jne near .branch_6229
.branch_61ca:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_61f1
    jbe short .branch_620f
    cmp ax, strict word 0x900
    jb short .branch_6229
    jbe short .branch_6216
    cmp ax, strict word 0xa00
    je short .branch_621d
    jmp short .branch_6229
.branch_61f1:
    cmp ax, strict word 0x600
    jb short .branch_6229
    jbe short .branch_6201
    cmp ax, strict word 0x700
    je short .branch_6208
    jmp short .branch_6229
.branch_6201:
    mov eax, 0x41
    jmp short .branch_6222
.branch_6208:
    mov eax, 0x42
    jmp short .branch_6222
.branch_620f:
    mov eax, 0x45
    jmp short .branch_6222
.branch_6216:
    mov eax, 0x48
    jmp short .branch_6222
.branch_621d:
    mov eax, 0x44
.branch_6222:
    mov edx, edi
    call .branch_ad29
.branch_6229:
    mov eax, edi
    shl eax, 2
    add eax, edi
    shl eax, 3
    cmp dword [eax + STATE_9AE1C_W4], 0xc
    jg short .branch_6243
    and byte [eax + STATE_9AE08_W4], 0xfd
.branch_6243:
    movsx eax, word [esp + 0x2c]
    movsx edx, word [nosplit eax*2 + STATE_8718_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [eax*8 + STATE_9AE0E_W4]
    add dh, 4
    and dh, 7
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov word [eax*8 + STATE_9AE0E_W4], dx
    jmp near .branch_67ac
.branch_6279:
    cmp word [eax + STATE_9AE0C_W4], strict word 0x49b
    je short .branch_62d4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4a8
    je short .branch_62d4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4b3
    je short .branch_62d4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4be
    je short .branch_62d4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4c9
    jl short .branch_62bb
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4d1
    jle short .branch_62d4
.branch_62bb:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9AE0C_W4], strict word 0x4eb
    jne near .branch_6375
.branch_62d4:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_6302
    jbe short .branch_6349
    cmp ax, strict word 0x900
    jb near .branch_642a
    jbe short .branch_6361
    cmp ax, strict word 0xa00
    je short .branch_636b
    jmp near .branch_642a
.branch_6302:
    cmp ax, strict word 0x600
    jb near .branch_642a
    jbe short .branch_6319
    cmp ax, strict word 0x700
    je short .branch_6331
    jmp near .branch_642a
.branch_6319:
    mov eax, 0xb
.branch_631e:
    mov edx, edi
    call .branch_ad29
    inc word [STATE_8732_W2]
    jmp near .branch_642a
.branch_6331:
    mov eax, 0x10
.branch_6336:
    mov edx, edi
    call .branch_ad29
    inc word [STATE_8734_W2]
    jmp near .branch_642a
.branch_6349:
    mov eax, 0xb
.branch_634e:
    mov edx, edi
    call .branch_ad29
    inc word [STATE_8736_W2]
    jmp near .branch_642a
.branch_6361:
    mov eax, 0x10
    jmp near .branch_641c
.branch_636b:
    mov eax, 0x13
    jmp near .branch_641c
.branch_6375:
    cmp word [eax + STATE_9AE0C_W4], strict word 0x48e
    je short .branch_63bb
    cmp word [eax + STATE_9AE0C_W4], strict word 0x484
    je short .branch_63bb
    cmp word [eax + STATE_9AE0C_W4], strict word 0x47a
    je short .branch_63bb
    cmp word [eax + STATE_9AE0C_W4], strict word 0x470
    je short .branch_63bb
    cmp word [eax + STATE_9AE0C_W4], strict word 0x466
    je short .branch_63bb
    cmp word [eax + STATE_9AE0C_W4], strict word 0x45c
    jne near .branch_642a
.branch_63bb:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_63e2
    jbe short .branch_6406
    cmp ax, strict word 0x900
    jb short .branch_642a
    jbe short .branch_6410
    cmp ax, strict word 0xa00
    je short .branch_6417
    jmp short .branch_642a
.branch_63e2:
    cmp ax, strict word 0x600
    jb short .branch_642a
    jbe short .branch_63f2
    cmp ax, strict word 0x700
    je short .branch_63fc
    jmp short .branch_642a
.branch_63f2:
    mov eax, 0xf
    jmp near .branch_631e
.branch_63fc:
    mov eax, 0x12
    jmp near .branch_6336
.branch_6406:
    mov eax, 0xf
    jmp near .branch_634e
.branch_6410:
    mov eax, 0x12
    jmp short .branch_641c
.branch_6417:
    mov eax, 0xb
.branch_641c:
    mov edx, edi
    call .branch_ad29
    inc word [STATE_8738_W2]
.branch_642a:
    mov edx, edi
    shl edx, 2
    add edx, edi
    shl edx, 3
    cmp word [edx + STATE_9AE0C_W4], strict word 0x900
    je short .branch_644a
    cmp word [edx + STATE_9AE0C_W4], strict word 0xa00
    jne short .branch_645c
.branch_644a:
    mov eax, edi
    shl eax, 2
    add eax, edi
    add word [eax*8 + STATE_9AE0C_W4], 0x1c
    jmp short .branch_6474
.branch_645c:
    call FUNCTION_253BE
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9AE0C_W4], ax
.branch_6474:
    mov eax, edi
    shl eax, 2
    add eax, edi
    and byte [eax*8 + STATE_9AE08_W4], 0xfc
    mov dword [eax*8 + STATE_9AE1C_W4], 0xf0
    mov dx, word [eax*8 + STATE_9AE0C_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
    mov eax, edi
    mov edx, 0x14
    call FUNCTION_1AA3A
    jmp near .branch_67ac
.branch_64af:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9AE0C_W4], strict word 0x730
    je short .branch_64f4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x830
    je short .branch_64f4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x52a
    je short .branch_64f4
    cmp word [eax + STATE_9AE0C_W4], strict word 0xa30
    je short .branch_64f4
    cmp word [eax + STATE_9AE0C_W4], strict word 0x930
    jne near .branch_67b4
.branch_64f4:
    movsx ebx, word [esp + 0x2c]
    mov eax, esi
    shl eax, 2
    lea edx, [esi + eax]
    shl edx, 3
    mov eax, dword [ebx*4 + STATE_493C_W2]
    sub eax, dword [edx + STATE_9ADFC_W4]
    call FUNCTION_253F9
    mov ecx, eax
    mov eax, dword [ebx*4 + STATE_494C_W2]
    sub eax, dword [edx + STATE_9AE00_W4]
    call FUNCTION_253F9
    add eax, ecx
    cmp eax, strict dword 0x100
    jge near .branch_67b4
    cmp dword [STATE_16B4_W2], 0
    je short .branch_6554
    mov eax, 0x7d0
    mov edx, 0x14
    mov ebx, 0x1e
    call FUNCTION_22E4C
.branch_6554:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    shl ebx, 3
    cmp word [ebx + STATE_9AE0C_W4], strict word 0x830
    jne near .branch_6616
    mov ax, word [STATE_EC5BA_W4]
.branch_6573:
    mov dword [esp + 0x20], eax
    movsx eax, word [esp + 0x20]
    cmp eax, -1
    je short .branch_65d3
    mov edx, eax
    shl edx, 2
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    mov eax, dword [edi + STATE_9ADFC_W4]
    sub eax, dword [edx + STATE_493C_W2]
    call FUNCTION_253F9
    mov ebx, eax
    mov eax, dword [edi + STATE_9AE00_W4]
    sub eax, dword [edx + STATE_494C_W2]
    call FUNCTION_253F9
    add eax, ebx
    cmp eax, ebp
    jge short .branch_65c4
    mov ebp, eax
    mov eax, dword [esp + 0x20]
    mov dword [esp + 0x2c], eax
.branch_65c4:
    movsx eax, word [esp + 0x20]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp short .branch_6573
.branch_65d3:
    mov eax, dword [STATE_882C_W2]
    call FUNCTION_89
    movsx eax, word [esp + 0x2c]
    mov word [nosplit eax*2 + STATE_8784_W2], 1
    mov ebx, dword [STATE_8808_W2]
    mov dword [eax*4 + STATE_69DC_W2], ebx
    mov byte [eax + STATE_8A90_W2], 0xb8
    mov eax, 7
    mov edx, 8
    xor ebx, ebx
    call FUNCTION_58A
    jmp near .branch_677b
.branch_6616:
    movsx eax, word [ebx + STATE_9AE18_W4]
    mov edx, 5
    call FUNCTION_1A6C3
    mov edx, eax
    mov edi, eax
    mov bx, word [ebx + STATE_9AE0C_W4]
    shl eax, 2
    add eax, edx
    shl eax, 3
    cmp bx, strict word 0x930
    jb short .branch_664f
    jbe short .branch_6689
    cmp bx, strict word 0xa30
    je short .branch_66b8
    jmp near .branch_66fd
.branch_664f:
    cmp bx, strict word 0x730
    jne near .branch_66fd
    mov word [eax + STATE_9AE0C_W4], 0x734
    mov byte [eax + STATE_9AE09_W4], 0xee
    mov byte [eax + STATE_9AE0A_W4], 0x18
    mov byte [eax + STATE_9AE0B_W4], 0x18
    mov dword [eax + STATE_9AE1C_W4], 0x40
    mov eax, 0x21
    jmp short .branch_66e5
.branch_6689:
    mov word [eax + STATE_9AE0C_W4], 0x934
    mov byte [eax + STATE_9AE09_W4], 0xf0
    mov byte [eax + STATE_9AE0A_W4], 0x20
    mov byte [eax + STATE_9AE0B_W4], 0x20
    mov dword [eax + STATE_9AE1C_W4], 0xa0
    mov eax, 1
    jmp short .branch_66e5
.branch_66b8:
    mov word [eax + STATE_9AE0C_W4], 0xa34
    mov byte [eax + STATE_9AE09_W4], 0xf0
    mov byte [eax + STATE_9AE0A_W4], 0x20
    mov byte [eax + STATE_9AE0B_W4], 0x20
    mov dword [eax + STATE_9AE1C_W4], 0xa0
    mov eax, 5
.branch_66e5:
    mov edx, 0x18
    xor ebx, ebx
    call FUNCTION_58A
    movsx eax, word [esp + 0x2c]
    mov byte [eax + STATE_8A90_W2], 0x9c
.branch_66fd:
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ebx, dword [edx*8 + STATE_9ADFC_W4]
    mov dword [eax*8 + STATE_9ADFC_W4], ebx
    mov ebx, dword [edx*8 + STATE_9AE00_W4]
    mov dword [eax*8 + STATE_9AE00_W4], ebx
    mov ebx, dword [edx*8 + STATE_9AE04_W4]
    add ebx, strict dword 0x800
    mov dword [eax*8 + STATE_9AE04_W4], ebx
    mov byte [eax*8 + STATE_9AE08_W4], 0
    mov word [eax*8 + STATE_9AE0E_W4], 0
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    mov dx, word [edx*8 + STATE_9AE16_W4]
    mov word [eax*8 + STATE_9AE16_W4], dx
.branch_677b:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    shl ebx, 3
    movsx edx, word [ebx + STATE_9AE1C_W4]
    movsx eax, word [esp + 0x2c]
    call FUNCTION_20D3
    movsx edx, word [ebx + STATE_9AE16_W4]
    mov eax, edx
    shl eax, 2
    add eax, edx
    and byte [eax*8 + STATE_9AE08_W4], 0x7f
.branch_67ac:
    movsx eax, si
    call FUNCTION_1A816
.branch_67b4:
    mov esi, dword [esp + 0xc]
    jmp near .branch_52de
.branch_67bd:
    movsx edi, word [STATE_EC5BA_W4]
.branch_67c4:
    cmp edi, -1
    je short .branch_67d3
    movsx edi, word [nosplit edi*2 + STATE_826BC_W4]
    jmp short .branch_67c4
.branch_67d3:
    movsx esi, word [STATE_EBD60_W4]
.branch_67da:
    cmp esi, -1
    je near .branch_696c
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov ax, word [STATE_EC5BA_W4]
.branch_67f5:
    mov dword [esp + 0x20], eax
    movsx ebx, word [esp + 0x20]
    cmp ebx, -1
    je near .branch_6963
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx ebp, word [eax + STATE_9AE0E_W4]
    lea edx, [ebp + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    mov dword [esp + 0x1c], edx
    mov edi, ebx
    shl edi, 2
    mov edx, dword [edi + STATE_494C_W2]
    sub edx, dword [eax + STATE_9AE00_W4]
    mov ecx, dword [esp + 0x1c]
    imul ecx, edx
    lea edx, [ebp + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    mov dword [esp + 0x1c], edx
    mov edx, dword [edi + STATE_493C_W2]
    sub edx, dword [eax + STATE_9ADFC_W4]
    imul edx, dword [esp + 0x1c]
    add ecx, edx
    test ecx, ecx
    jl near .branch_6951
    movsx edx, word [eax + STATE_9AE18_W4]
    push edx
    movsx edx, word [eax + STATE_9AE0C_W4]
    movsx edx, word [nosplit edx*2 + STATE_8CAFC_W4]
    shl edx, 7
    mov ecx, dword [eax + STATE_9AE04_W4]
    sub ecx, edx
    push ecx
    push dword [eax + STATE_9AE00_W4]
    push dword [eax + STATE_9ADFC_W4]
    movsx ecx, word [nosplit ebx*2 + STATE_872C_W2]
    mov ebx, dword [edi + STATE_495C_W2]
    mov edx, dword [edi + STATE_494C_W2]
    mov eax, dword [edi + STATE_493C_W2]
    call FUNCTION_1AC2B
    cmp eax, 1
    jne near .branch_6951
    cmp word [STATE_1767_W2], 8
    je short .branch_68e6
    mov eax, 0x1f4
    call .branch_cf2d
.branch_68e6:
    mov eax, esi
    mov edx, 1
    call FUNCTION_1AA3A
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov ax, word [eax*8 + STATE_9AE0C_W4]
    cmp ax, strict word 0x800
    jb short .branch_6919
    jbe short .branch_6937
    cmp ax, strict word 0x900
    jb short .branch_6951
    jbe short .branch_693e
    cmp ax, strict word 0xa00
    je short .branch_6945
    jmp short .branch_6951
.branch_6919:
    cmp ax, strict word 0x600
    jb short .branch_6951
    jbe short .branch_6929
    cmp ax, strict word 0x700
    je short .branch_6930
    jmp short .branch_6951
.branch_6929:
    mov eax, 0x1c
    jmp short .branch_694a
.branch_6930:
    mov eax, 0x22
    jmp short .branch_694a
.branch_6937:
    mov eax, 0x35
    jmp short .branch_694a
.branch_693e:
    mov eax, 0x34
    jmp short .branch_694a
.branch_6945:
    mov eax, 0x3f
.branch_694a:
    mov edx, esi
    call .branch_ad29
.branch_6951:
    movsx eax, word [esp + 0x20]
    mov ax, word [nosplit eax*2 + STATE_826BC_W4]
    jmp near .branch_67f5
.branch_6963:
    mov esi, dword [esp + 0xc]
    jmp near .branch_67da
.branch_696c:
    movsx esi, word [STATE_EBD62_W4]
.branch_6973:
    test esi, esi
    jl short .branch_69bb
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    movzx edx, byte [STATE_8C08_W2]
    mov ebx, edx
    shl ebx, 6
    sub dword [eax*8 + STATE_9AE04_W4], ebx
    sub dword [eax*8 + STATE_9AE1C_W4], edx
    cmp dword [eax*8 + STATE_9AE1C_W4], 0
    jge short .branch_69b5
    mov eax, esi
    call FUNCTION_1A816
.branch_69b5:
    mov esi, dword [esp + 0xc]
    jmp short .branch_6973
.branch_69bb:
    movsx esi, word [STATE_EBD64_W4]
.branch_69c2:
    test esi, esi
    jl short .branch_6a1b
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    movzx edx, byte [STATE_8C08_W2]
    sub dword [eax*8 + STATE_9AE1C_W4], edx
    mov edx, 0x3f
    sub edx, dword [eax*8 + STATE_9AE1C_W4]
    sar edx, 4
    add edx, strict dword 0x90
    mov word [eax*8 + STATE_9AE0C_W4], dx
    cmp dword [eax*8 + STATE_9AE1C_W4], 0
    jge short .branch_6a15
    mov eax, esi
    call FUNCTION_1A816
.branch_6a15:
    mov esi, dword [esp + 0xc]
    jmp short .branch_69c2
.branch_6a1b:
    movsx esi, word [STATE_EBD66_W4]
.branch_6a22:
    test esi, esi
    jl short .branch_6a5e
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    movzx edx, byte [STATE_8C08_W2]
    sub dword [eax*8 + STATE_9AE1C_W4], edx
    cmp dword [eax*8 + STATE_9AE1C_W4], 0
    jge short .branch_6a58
    mov eax, esi
    call FUNCTION_1A816
.branch_6a58:
    mov esi, dword [esp + 0xc]
    jmp short .branch_6a22
.branch_6a5e:
    movsx esi, word [STATE_EBD6A_W4]
.branch_6a65:
    test esi, esi
    jl near .branch_6b9c
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx ebx, word [eax + STATE_9AE10_W4]
    movzx edx, byte [STATE_8C08_W2]
    imul ebx, edx
    sar ebx, 4
    add dword [eax + STATE_9ADFC_W4], ebx
    movsx ebx, word [eax + STATE_9AE12_W4]
    imul ebx, edx
    sar ebx, 4
    add dword [eax + STATE_9AE00_W4], ebx
    movsx ebx, word [eax + STATE_9AE14_W4]
    imul edx, ebx
    sar edx, 4
    add dword [eax + STATE_9AE04_W4], edx
    movzx dx, byte [STATE_8C08_W2]
    shl edx, 7
    add word [eax + STATE_9AE14_W4], dx
    movsx edx, word [eax + STATE_9AE18_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E04_W4]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9AE04_W4]
    jle short .branch_6b0b
    mov dword [eax + STATE_9AE04_W4], edx
    movsx edx, word [eax + STATE_9AE14_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9AE14_W4], dx
.branch_6b0b:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9AE18_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E10_W4]
    sub edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9AE04_W4]
    jge short .branch_6b4b
    mov dword [eax + STATE_9AE04_W4], edx
    movsx edx, word [eax + STATE_9AE14_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9AE14_W4], dx
.branch_6b4b:
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov edx, dword [eax*8 + STATE_9AE1C_W4]
    sar edx, 2
    mov byte [eax*8 + STATE_9AE0A_W4], dl
    mov edx, dword [eax*8 + STATE_9AE1C_W4]
    sar edx, 2
    mov byte [eax*8 + STATE_9AE0B_W4], dl
    movzx edx, byte [STATE_8C08_W2]
    sub dword [eax*8 + STATE_9AE1C_W4], edx
    cmp dword [eax*8 + STATE_9AE1C_W4], 0
    jge short .branch_6b93
    mov eax, esi
    call FUNCTION_1A816
.branch_6b93:
    mov esi, dword [esp + 0xc]
    jmp near .branch_6a65
.branch_6b9c:
    movsx esi, word [STATE_EBD84_W4]
.branch_6ba3:
    cmp esi, -1
    je near .branch_6c84
    movsx eax, word [nosplit esi*2 + STATE_902FC_W4]
    mov dword [esp + 0xc], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movzx edx, byte [STATE_8C08_W2]
    sub dword [eax + STATE_9AE1C_W4], edx
    cmp dword [eax + STATE_9AE1C_W4], strict dword 0xd2
    jge short .branch_6bfb
    cmp dword [eax + STATE_9AE1C_W4], strict dword 0xaf
    jle short .branch_6bfb
    mov dx, word [eax + STATE_9AE16_W4]
    inc edx
.branch_6bef:
    mov word [eax + STATE_9AE0C_W4], dx
    jmp near .branch_6c7b
.branch_6bfb:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [eax + STATE_9AE1C_W4], strict dword 0x9b
    jge short .branch_6c26
    cmp dword [eax + STATE_9AE1C_W4], 0x78
    jle short .branch_6c26
    mov dx, word [eax + STATE_9AE16_W4]
    add edx, 2
    jmp short .branch_6bef
.branch_6c26:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [eax + STATE_9AE1C_W4], 0x4b
    jge short .branch_6c4e
    cmp dword [eax + STATE_9AE1C_W4], 0x2d
    jle short .branch_6c4e
    mov dx, word [eax + STATE_9AE16_W4]
    add edx, 3
    jmp short .branch_6bef
.branch_6c4e:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [eax + STATE_9AE1C_W4], 0
    jge short .branch_6c7b
    mov dx, word [eax + STATE_9AE16_W4]
    add edx, 8
    mov word [eax + STATE_9AE0C_W4], dx
    mov eax, esi
    xor edx, edx
    call FUNCTION_1AA3A
.branch_6c7b:
    mov esi, dword [esp + 0xc]
    jmp near .branch_6ba3
.branch_6c84:
    add esp, 0x30
    jmp near .branch_962a
; Symbolic code-pointer dispatch table
    dd CODE_9DDA_W2
    dd CODE_9E50_W2
    dd CODE_9DF4_W2
    dd CODE_9E50_W2
    dd CODE_9E0E_W2
    dd CODE_9E1E_W2
    dd CODE_9E29_W2
    dd CODE_9E39_W2
    dd CODE_AC0D_W2
    dd CODE_AADC_W2
    dd CODE_AB19_W2
    dd CODE_AB87_W2
.branch_6cbc:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x28
    mov esi, eax
    mov dword [esp + 0x24], 0
    movsx edi, ax
    lea eax, [edi + edi]
    cmp byte [edi + STATE_8A90_W2], 0
    je near .branch_6d8a
    movzx edx, byte [STATE_8C08_W2]
    lea ebx, [edx + edx]
    add edx, ebx
    movsx ebp, word [eax + STATE_8710_W2]
    lea ebx, [ebp + 0xa00]
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_99CFC_W4]
    mov dword [esp + 4], ebx
    movsx ebx, byte [edi + STATE_8A90_W2]
    imul ebx, edx
    mov ecx, dword [esp + 4]
    imul ecx, ebx
    sar ecx, 4
    lea edx, [ebp + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_99CFC_W4]
    imul ebx, edx
    sar ebx, 4
    mov dl, byte [edi + STATE_8A90_W2]
    mov byte [edi + STATE_8AA5_W2], dl
    push 0
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    push ebx
    push ecx
    mov ecx, STATE_872C_W2
    add ecx, eax
    mov eax, edi
    shl eax, 2
    mov ebx, STATE_495C_W2
    add ebx, eax
    mov edx, STATE_494C_W2
    add edx, eax
    add eax, strict dword STATE_493C_W2
    call FUNCTION_1BD23
    mov byte [edi + STATE_8A90_W2], 0
    jmp near .branch_6eb0
.branch_6d8a:
    movsx ebx, byte [edi + STATE_8AA5_W2]
    movsx edx, byte [edi + STATE_8A9F_W2]
    or edx, ebx
    je near .branch_6eb0
    mov ax, word [eax + STATE_8A66_W2]
    xor al, al
    and ah, 1
    test ax, ax
    setg al
    movzx ecx, al
    movzx eax, byte [STATE_8C08_W2]
    lea edx, [eax + eax]
    add edx, eax
    shl edx, cl
    xor ecx, ecx
    xor ebx, ebx
    movsx eax, si
    cmp byte [eax + STATE_8AA5_W2], 0
    je short .branch_6e18
    movsx edi, word [nosplit eax*2 + STATE_8710_W2]
    lea ebx, [edi + 0xa00]
    and ebx, strict dword 0x7ff
    movsx ecx, word [nosplit ebx*2 + STATE_99CFC_W4]
    movsx ebx, byte [eax + STATE_8AA5_W2]
    imul ebx, edx
    imul ecx, ebx
    sar ecx, 4
    lea eax, [edi + 0x800]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    imul ebx, eax
    sar ebx, 4
.branch_6e18:
    movsx eax, si
    cmp byte [eax + STATE_8A9F_W2], 0
    je short .branch_6e76
    movsx edi, word [nosplit eax*2 + STATE_8710_W2]
    mov dword [esp + 4], edi
    add edi, strict dword 0x800
    and edi, strict dword 0x7ff
    movsx edi, word [nosplit edi*2 + STATE_99CFC_W4]
    movsx eax, byte [eax + STATE_8A9F_W2]
    imul edx, eax
    mov eax, edx
    imul eax, edi
    sar eax, 4
    add ecx, eax
    mov eax, dword [esp + 4]
    add eax, strict dword 0x600
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_99CFC_W4]
    imul eax, edx
    sar eax, 4
    add ebx, eax
.branch_6e76:
    push 0
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    push ebx
    push ecx
    movsx eax, si
    lea ecx, [eax + eax]
    add ecx, strict dword STATE_872C_W2
    shl eax, 2
    mov ebx, STATE_495C_W2
    add ebx, eax
    mov edx, STATE_494C_W2
    add edx, eax
    add eax, strict dword STATE_493C_W2
    call FUNCTION_1BD23
.branch_6eb0:
    movsx ebx, si
    lea eax, [ebx + ebx]
    movsx edx, word [eax + STATE_872C_W2]
    shl edx, 5
    mov ecx, dword [edx + STATE_C2E10_W4]
    mov dword [esp + 0x14], ecx
    mov edx, dword [edx + STATE_C2E04_W4]
    mov dword [esp + 0x10], edx
    cmp word [esp + 0x24], 0
    jne short .branch_6f3e
    test byte [eax + STATE_8A67_W2], 2
    jne short .branch_6f3e
    cmp byte [ebx + STATE_8A99_W2], 0
    je short .branch_6f3e
    movzx edx, byte [STATE_8C08_W2]
    mov ax, word [eax + STATE_8A66_W2]
    xor al, al
    and ah, 1
    test ax, ax
    jle short .branch_6f0c
    mov eax, edx
    sar eax, 1
    add edx, eax
.branch_6f0c:
    movsx ebx, si
    mov eax, ebx
    movsx ebx, byte [ebx + STATE_8A99_W2]
    imul ebx, edx
    sar ebx, 4
    movsx edx, word [nosplit eax*2 + STATE_8710_W2]
    add edx, ebx
    mov word [nosplit eax*2 + STATE_8710_W2], dx
    add dh, 8
    and dh, 7
    mov word [nosplit eax*2 + STATE_8710_W2], dx
.branch_6f3e:
    movsx eax, si
    lea edx, [eax + eax]
    test byte [edx + STATE_8A66_W2], 8
    jne near .branch_6fdf
    test byte [edx + STATE_8A66_W2], 4
    jne near .branch_6fdf
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], 0x64
    je near .branch_6fdf
    cmp word [edx + STATE_87DC_W2], 0
    jle near .branch_6fdf
    cmp dword [eax + STATE_4984_W2], 0x64
    jge short .branch_6f99
    cmp dword [eax + STATE_4984_W2], 0x5c
    jl short .branch_6f99
    inc dword [eax + STATE_4984_W2]
    jmp near .branch_702d
.branch_6f99:
    movsx eax, si
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], 0x64
    jle short .branch_6fbc
    cmp dword [eax + STATE_4984_W2], 0x6c
    jg short .branch_6fbc
    dec dword [eax + STATE_4984_W2]
    jmp near .branch_702d
.branch_6fbc:
    movsx eax, si
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], 0x6c
    jle short .branch_6fd4
.branch_6fcb:
    sub dword [eax + STATE_4984_W2], 8
    jmp short .branch_702d
.branch_6fd4:
    cmp dword [eax + STATE_4984_W2], 0x5c
    jge short .branch_702d
    jmp short .branch_7026
.branch_6fdf:
    movsx edx, si
    mov ax, word [nosplit edx*2 + STATE_8A66_W2]
    xor ah, ah
    and al, 8
    test ax, ax
    jle short .branch_7001
    mov eax, edx
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], 0
    jg short .branch_6fcb
.branch_7001:
    movsx edx, si
    mov ax, word [nosplit edx*2 + STATE_8A66_W2]
    xor ah, ah
    and al, 4
    test ax, ax
    jle short .branch_702d
    mov eax, edx
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], strict dword 0xc8
    jge short .branch_702d
.branch_7026:
    add dword [eax + STATE_4984_W2], 8
.branch_702d:
    mov edi, dword [esp + 0x14]
    sub edi, strict dword 0x2000
    mov word [STATE_1759_W2], 0
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    cmp dword [eax + STATE_C2E18_W4], 4
    je short .branch_7064
    cmp dword [eax + STATE_C2E18_W4], 5
    jne near .branch_7140
.branch_7064:
    movsx edx, si
    mov ecx, dword [STATE_8808_W2]
    sub ecx, dword [edx*4 + STATE_6A44_W2]
    cmp ecx, 0x78
    jle short .branch_70b5
    lea eax, [edx + edx]
    movsx ebx, word [eax + STATE_872C_W2]
    shl ebx, 5
    cmp dword [ebx + STATE_C2E18_W4], 4
    jne short .branch_70a5
    cmp word [eax + STATE_87DC_W2], 0
    jle short .branch_70a5
    mov eax, edx
    mov edx, 0xfffffffd
    call FUNCTION_20D3
.branch_70a5:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    mov dword [eax*4 + STATE_6A44_W2], edx
.branch_70b5:
    sar ecx, 5
    mov dword [STATE_1755_W2], ecx
    cmp ecx, 2
    jle short .branch_70cd
    mov dword [STATE_1755_W2], 1
.branch_70cd:
    mov word [STATE_1759_W2], 1
    mov eax, 8
    add eax, dword [STATE_1755_W2]
    shl eax, 8
    mov edi, dword [esp + 0x14]
    sub edi, eax
    movsx ebx, si
    mov eax, ebx
    shl eax, 2
    lea edx, [edi - 0x200]
    cmp edx, dword [eax + STATE_495C_W2]
    jg short .branch_7140
    push 0
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    movzx edx, byte [STATE_8C08_W2]
    shl edx, 0xe
    neg edx
    push edx
    push edx
    add ebx, ebx
    mov ecx, STATE_872C_W2
    add ecx, ebx
    mov ebx, STATE_495C_W2
    add ebx, eax
    mov edx, STATE_494C_W2
    add edx, eax
    add eax, strict dword STATE_493C_W2
    call FUNCTION_1BD23
.branch_7140:
    mov eax, dword [esp + 0x10]
    add eax, strict dword 0x1000
    cmp edi, eax
    jge short .branch_7157
    mov edi, dword [esp + 0x14]
    add edi, dword [esp + 0x10]
    sar edi, 1
.branch_7157:
    movsx eax, si
    add eax, eax
    mov dx, word [eax + STATE_8A66_W2]
    xor dh, dh
    and dl, 1
    test dx, dx
    jle short .branch_718a
    mov ax, word [eax + STATE_8A66_W2]
    xor al, al
    and ah, 1
    sub edi, strict dword 0x1000
    test ax, ax
    jle short .branch_718a
    sub edi, strict dword 0x1800
.branch_718a:
    movsx eax, si
    add eax, eax
    mov dx, word [eax + STATE_8A66_W2]
    xor dh, dh
    and dl, 2
    test dx, dx
    jle short .branch_71bd
    mov ax, word [eax + STATE_8A66_W2]
    xor al, al
    and ah, 1
    add edi, strict dword 0xc00
    test ax, ax
    jle short .branch_71bd
    add edi, strict dword 0xc00
.branch_71bd:
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    mov dl, byte [eax + STATE_C2E0C_W4]
    and dl, 2
    test dl, dl
    jbe short .branch_7234
    movsx edx, word [eax + STATE_C2E16_W4]
    cmp dword [edx*4 + STATE_7E5F4_W4], -1
    jne short .branch_71f0
    mov eax, edx
    call FUNCTION_1640F
.branch_71f0:
    movsx ebx, si
    movsx eax, word [nosplit ebx*2 + STATE_872C_W2]
    shl eax, 5
    movsx edx, word [eax + STATE_C2E16_W4]
    mov eax, ebx
    mov ebx, dword [ebx*4 + STATE_493C_W2]
    sar ebx, 4
    and ebx, 0x3f
    shl ebx, 6
    add ebx, dword [edx*4 + STATE_7E5F4_W4]
    mov eax, dword [eax*4 + STATE_494C_W2]
    sar eax, 4
    and eax, 0x3f
    movzx eax, byte [ebx + eax]
    shl eax, 8
    sub edi, eax
.branch_7234:
    movsx eax, si
    shl eax, 2
    cmp edi, dword [eax + STATE_495C_W2]
    je near .branch_732b
    cmp byte [STATE_176C_W2], 0
    je near .branch_7325
    cmp edi, dword [eax + STATE_495C_W2]
    jle short .branch_726b
    movzx edx, byte [STATE_8C08_W2]
    shl edx, 6
    add dword [eax + STATE_4964_W2], edx
.branch_726b:
    cmp word [STATE_1759_W2], 0
    je short .branch_729e
    movsx eax, si
    shl eax, 2
    cmp edi, dword [eax + STATE_495C_W2]
    jge short .branch_72c7
    sub edi, dword [eax + STATE_495C_W2]
    movzx edx, byte [STATE_8C08_W2]
    imul edi, edx
    sar edi, 5
    add dword [eax + STATE_4964_W2], edi
    jmp short .branch_72c7
.branch_729e:
    movsx eax, si
    shl eax, 2
    cmp edi, dword [eax + STATE_495C_W2]
    jge short .branch_72c7
    mov edx, edi
    sub edx, dword [eax + STATE_495C_W2]
    movzx ebx, byte [STATE_8C08_W2]
    imul edx, ebx
    sar edx, 5
    mov dword [eax + STATE_4964_W2], edx
.branch_72c7:
    movsx eax, si
    shl eax, 2
    mov edx, dword [eax + STATE_4964_W2]
    add dword [eax + STATE_495C_W2], edx
    mov edx, dword [esp + 0x14]
    sub edx, strict dword 0x400
    cmp edx, dword [eax + STATE_495C_W2]
    jge short .branch_72fb
    mov dword [eax + STATE_495C_W2], edx
    mov dword [eax + STATE_4964_W2], 0
.branch_72fb:
    movsx eax, si
    shl eax, 2
    mov edx, dword [esp + 0x10]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_495C_W2]
    jle short .branch_732b
    mov dword [eax + STATE_495C_W2], edx
    mov dword [eax + STATE_4964_W2], 0
    jmp short .branch_732b
.branch_7325:
    mov dword [eax + STATE_495C_W2], edi
.branch_732b:
    movsx eax, si
    lea edi, [eax + eax]
    cmp byte [eax + STATE_8A84_W2], 2
    jne short .branch_73a7
    mov dx, word [edi + STATE_8A66_W2]
    xor dh, dh
    and dl, 0x20
    test dx, dx
    jle short .branch_7366
    shl eax, 2
    cmp dword [eax + STATE_4974_W2], 0x30
    jle short .branch_7366
    mov edx, dword [eax + STATE_4974_W2]
    sar edx, 4
    sub dword [eax + STATE_4974_W2], edx
.branch_7366:
    movsx edx, si
    mov ax, word [nosplit edx*2 + STATE_8A66_W2]
    xor ah, ah
    and al, 0x10
    test ax, ax
    jle near .branch_759e
    mov eax, edx
    shl eax, 2
    cmp dword [eax + STATE_4974_W2], strict dword 0x1000
    jge near .branch_759e
    mov edx, dword [eax + STATE_4974_W2]
    sar edx, 4
    add dword [eax + STATE_4974_W2], edx
    jmp near .branch_759e
.branch_73a7:
    mov ax, word [edi + STATE_8A66_W2]
    xor ah, ah
    and al, 0x20
    test ax, ax
    jle near .branch_74e7
    cmp word [edi + STATE_8714_W2], 0x40
    jle near .branch_74e7
    sub word [edi + STATE_8714_W2], 8
    cmp si, word [STATE_1838_W2]
    jne near .branch_74e7
    movsx edx, word [edi + STATE_8714_W2]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov dword [esp + 0x1c], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 0x20], ebx
    add eax, ebx
    dec eax
    mov dword [esp + 0x18], eax
    mov eax, ebp
    mov edx, ebx
    mov ebx, dword [esp + 0x1c]
    mov ecx, dword [esp + 0x18]
    call FUNCTION_20A72
    movsx edx, word [edi + STATE_8714_W2]
    add edx, 8
    mov eax, edx
    sar eax, 1
    mov ecx, 0xa0
    sub ecx, eax
    lea eax, [edx + ebp - 1]
    mov dword [esp], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 8], ebx
    add eax, dword [esp + 0x20]
    lea edi, [eax - 1]
    push edi
    lea eax, [ebp - 1]
    push eax
    push ebx
    push ecx
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18DDE
    push edi
    push dword [esp + 4]
    push dword [esp + 0x10]
    mov eax, dword [esp + 0x28]
    inc eax
    push eax
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18DDE
    mov eax, dword [esp + 0x20]
    dec eax
    push eax
    push dword [esp + 0x20]
    push dword [esp + 0x10]
    push ebp
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18DDE
    push edi
    push dword [esp + 0x20]
    mov eax, dword [esp + 0x20]
    inc eax
    push eax
    push ebp
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18DDE
.branch_74e7:
    movsx eax, si
    add eax, eax
    mov dx, word [eax + STATE_8A66_W2]
    xor dh, dh
    and dl, 0x10
    test dx, dx
    jle near .branch_759e
    cmp word [eax + STATE_8714_W2], strict word 0x140
    jg near .branch_759e
    add word [eax + STATE_8714_W2], 8
    cmp si, word [STATE_1838_W2]
    jne near .branch_759e
    cmp word [eax + STATE_8714_W2], strict word 0x140
    jle short .branch_7548
    xor ebp, ebp
    mov dword [esp + 0x20], ebp
    mov dword [esp + 0x1c], 0x13f
    mov dword [esp + 0x18], 0xc7
    jmp short .branch_758b
.branch_7548:
    movsx edx, word [eax + STATE_8714_W2]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov dword [esp + 0x1c], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 0x20], ebx
    add eax, ebx
    dec eax
    mov dword [esp + 0x18], eax
.branch_758b:
    mov eax, ebp
    mov edx, dword [esp + 0x20]
    mov ebx, dword [esp + 0x1c]
    mov ecx, dword [esp + 0x18]
    call FUNCTION_20A72
.branch_759e:
    movsx eax, si
    mov dword [esp + 0xc], eax
    mov edi, eax
    shl edi, 2
    mov ecx, dword [edi + STATE_495C_W2]
    add ecx, strict dword 0x2000
    mov ebx, dword [edi + STATE_494C_W2]
    mov edx, dword [edi + STATE_493C_W2]
    lea ebp, [eax + eax]
    movsx eax, word [ebp + STATE_8718_W2]
    call FUNCTION_1A3E7
    movsx edx, word [ebp + STATE_8718_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [ebp + STATE_8710_W2]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    cmp word [ebp + STATE_872C_W2], 0
    jl short .branch_7608
    mov ax, word [ebp + STATE_872C_W2]
    cmp ax, word [STATE_EC5C6_W4]
    jl short .branch_763b
.branch_7608:
    movsx ebx, si
    mov edx, dword [ebx*4 + STATE_494C_W2]
    mov eax, dword [ebx*4 + STATE_493C_W2]
    call .branch_ab4d
    mov edx, eax
    mov eax, STATE_54B_W2
    call FUNCTION_22092
    movzx ax, byte [STATE_8C08_W2]
    neg eax
    movsx edx, ax
    mov eax, ebx
    jmp short .branch_7678
.branch_763b:
    mov eax, dword [esp + 0x10]
    add eax, strict dword 0x800
    cmp eax, dword [esp + 0x14]
    jle short .branch_767d
    mov edx, dword [edi + STATE_494C_W2]
    mov eax, dword [edi + STATE_493C_W2]
    call .branch_ab4d
    mov edx, eax
    mov eax, STATE_54B_W2
    call FUNCTION_22092
    movzx ax, byte [STATE_8C08_W2]
    neg eax
    movsx edx, ax
    mov eax, dword [esp + 0xc]
.branch_7678:
    call FUNCTION_20D3
.branch_767d:
    movsx edi, si
    lea ebp, [edi + edi]
    mov ax, word [ebp + STATE_8A66_W2]
    xor al, al
    and ah, 4
    test ax, ax
    jle near .branch_7988
    push strict dword 0x400
    push strict dword STATE_8700_W2
    push strict dword STATE_8A7E_W2
    push strict dword STATE_8A82_W2
    push strict dword STATE_8A80_W2
    movsx eax, word [ebp + STATE_8710_W2]
    push eax
    movsx ecx, word [ebp + STATE_872C_W2]
    shl edi, 2
    mov ebx, dword [edi + STATE_495C_W2]
    mov edx, dword [edi + STATE_494C_W2]
    mov eax, dword [edi + STATE_493C_W2]
    call FUNCTION_1B407
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    cmp dword [eax + STATE_CAE18_W4], 7
    jne near .branch_77d9
    cmp word [eax + STATE_CAE0E_W4], 0x36
    jne short .branch_772d
    mov edx, dword [edi + STATE_494C_W2]
    mov eax, dword [edi + STATE_493C_W2]
    call .branch_ab4d
    mov edx, eax
    mov eax, STATE_554_W2
    call FUNCTION_22092
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    mov word [eax + STATE_CAE0E_W4], 0x35
    jmp short .branch_7767
.branch_772d:
    cmp word [eax + STATE_CAE0C_W4], 0x36
    jne short .branch_7774
    mov edx, dword [edi + STATE_494C_W2]
    mov eax, dword [edi + STATE_493C_W2]
    call .branch_ab4d
    mov edx, eax
    mov eax, STATE_554_W2
    call FUNCTION_22092
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    mov word [eax + STATE_CAE0C_W4], 0x35
.branch_7767:
    mov ax, word [STATE_8A82_W2]
    mov word [ebp + STATE_86F0_W2], ax
.branch_7774:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_86F0_W2], 0
    jl short .branch_77d9
    movzx dx, byte [STATE_8C08_W2]
    sub word [eax + STATE_86EC_W2], dx
.branch_7792:
    movsx edi, si
    lea edx, [edi + edi]
    cmp word [edx + STATE_86EC_W2], 0
    jge short .branch_77d9
    mov ebx, dword [edi*4 + STATE_494C_W2]
    mov eax, dword [edi*4 + STATE_493C_W2]
    add word [edx + STATE_86EC_W2], 0x78
    mov edx, ebx
    call .branch_ab4d
    mov edx, eax
    mov eax, STATE_554_W2
    call FUNCTION_22092
    mov eax, edi
    mov edx, 2
    call FUNCTION_20D3
    jmp short .branch_7792
.branch_77d9:
    movsx eax, si
    cmp byte [eax + STATE_8A88_W2], 0
    jne near .branch_798e
    cmp word [STATE_8A80_W2], 0
    jl short .branch_7819
    movsx eax, word [STATE_8A80_W2]
    mov edx, eax
    shl edx, 5
    test word [edx + STATE_C2E1A_W4], 0xffff
    jne short .branch_780f
    call FUNCTION_157C
.branch_780f:
    movsx eax, si
    mov byte [eax + STATE_8A88_W2], 1
.branch_7819:
    cmp word [STATE_8A82_W2], 0
    jl near .branch_798e
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    mov eax, dword [eax + STATE_CAE18_W4]
    and eax, strict dword 0xffff
    cmp eax, 2
    jne near .branch_798e
    xor edx, edx
    jmp short .branch_7889
.branch_7849:
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    mov ebx, dword [eax + STATE_CAE18_W4]
    or bx, 0xffff
    mov eax, edx
    shl eax, 5
    mov ecx, dword [eax + STATE_C2E18_W4]
    or cx, 0xffff
    cmp ecx, ebx
    jne short .branch_7888
    mov eax, dword [eax + STATE_C2E18_W4]
    and eax, strict dword 0xffff
    cmp eax, 1
    je short .branch_7888
    movsx eax, dx
    call FUNCTION_157C
.branch_7888:
    inc edx
.branch_7889:
    movsx eax, word [STATE_EC5C6_W4]
    cmp edx, eax
    jl short .branch_7849
    movsx edx, word [STATE_EBD5C_W4]
.branch_789b:
    cmp edx, -1
    je short .branch_78de
    movsx ecx, word [nosplit edx*2 + STATE_902FC_W4]
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    mov ebx, dword [eax + STATE_CAE18_W4]
    or bx, 0xffff
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov eax, dword [eax*8 + STATE_9AE1C_W4]
    or ax, strict word 0xffff
    cmp eax, ebx
    jne short .branch_78da
    movsx eax, dx
    call FUNCTION_2079
.branch_78da:
    mov edx, ecx
    jmp short .branch_789b
.branch_78de:
    movsx eax, word [STATE_8A82_W2]
    shl eax, 5
    movsx edx, word [eax + STATE_CAE0E_W4]
    sub edx, strict dword 0x2da
    cmp edx, 7
    ja near .branch_797c
    jmp dword cs:[edx*4 + CODE_9160_W2]
.branch_7906:
    mov word [eax + STATE_CAE0E_W4], 0x2db
    mov dword [eax + STATE_CAE18_W4], 0
    mov eax, 0x14
    jmp short .branch_7973
.branch_7920:
    mov word [eax + STATE_CAE0E_W4], 0x2dd
    mov dword [eax + STATE_CAE18_W4], 0
    mov eax, 0x19
    jmp short .branch_7973
.branch_793a:
    mov word [eax + STATE_CAE0E_W4], 0x2df
.branch_7943:
    mov eax, 0x57
    jmp short .branch_7973
.branch_794a:
    mov word [eax + STATE_CAE0E_W4], 0x2de
    jmp short .branch_7943
.branch_7955:
    mov word [eax + STATE_CAE0E_W4], 0x2e1
    mov eax, 0x55
    jmp short .branch_7973
.branch_7965:
    mov word [eax + STATE_CAE0E_W4], 0x2e0
    mov eax, 0x55
.branch_7973:
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_797c:
    movsx eax, si
    mov byte [eax + STATE_8A88_W2], 1
    jmp short .branch_798e
.branch_7988:
    mov byte [edi + STATE_8A88_W2], al
.branch_798e:
    movsx ebx, si
    lea eax, [ebx + ebx]
    mov dx, word [eax + STATE_8A66_W2]
    xor dl, dl
    and dh, 8
    test dx, dx
    jle near .branch_7aa6
    cmp word [eax + STATE_87FC_W2], 0
    jne near .branch_7a9f
    movsx edx, word [eax + STATE_872C_W2]
    shl edx, 5
    cmp dword [edx + STATE_C2E18_W4], 4
    je near .branch_7a9f
    cmp dword [edx + STATE_C2E18_W4], 5
    je near .branch_7a9f
    mov edx, ebx
    mov ebx, dword [STATE_8808_W2]
    mov dword [edx*4 + STATE_6A54_W2], ebx
    mov dword [edx*4 + STATE_69E4_W2], ebx
    mov word [eax + STATE_8790_W2], 1
    mov dx, word [eax + STATE_8790_W2]
    mov word [eax + STATE_8788_W2], dx
    mov word [eax + STATE_87FC_W2], dx
    cmp word [eax + STATE_87F0_W2], 6
    jge short .branch_7a2b
    movsx eax, word [eax + STATE_87F0_W2]
    cmp word [nosplit eax*2 + STATE_16F7_W2], 0
    je short .branch_7a60
.branch_7a2b:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_87F0_W2], 6
    jle short .branch_7a87
    cmp word [eax + STATE_87F0_W2], 0x11
    jge short .branch_7a87
    cmp word [eax + STATE_87E0_W2], 0
    jle short .branch_7a60
    movsx eax, word [eax + STATE_87F0_W2]
    cmp word [nosplit eax*2 + STATE_16F7_W2], 0
    jne short .branch_7a87
.branch_7a60:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_8790_W2], 0
    mov dx, word [nosplit eax*2 + STATE_8790_W2]
    mov word [nosplit eax*2 + STATE_8788_W2], dx
    mov word [nosplit eax*2 + STATE_87FC_W2], dx
    jmp short .branch_7a9f
.branch_7a87:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_87F0_W2], 0xb
    jne short .branch_7a9f
    mov word [eax + STATE_878C_W2], 0
.branch_7a9f:
    mov byte [STATE_9AD19_W4], 0
.branch_7aa6:
    movsx ebx, si
    lea eax, [ebx + ebx]
    mov edx, ebx
    shl edx, 2
    cmp word [eax + STATE_87FC_W2], 0
    je near .branch_853f
    movsx ebx, word [eax + STATE_87F0_W2]
    mov bx, word [nosplit ebx*2 + STATE_1719_W2]
    cmp bx, strict word 0x460
    jb near .branch_7b70
    jbe near .branch_7f4b
    cmp bx, strict word 0x492
    jb short .branch_7b3b
    jbe near .branch_8060
    cmp bx, strict word 0x4b5
    jb short .branch_7b1a
    jbe near .branch_8060
    cmp bx, strict word 0x4c0
    jb near .branch_85e4
    jbe near .branch_8116
    cmp bx, strict word 0x4dc
    je near .branch_83cd
    jmp near .branch_85e4
.branch_7b1a:
    cmp bx, strict word 0x49f
    jb near .branch_85e4
    jbe near .branch_8060
    cmp bx, strict word 0x4aa
    je near .branch_8060
    jmp near .branch_85e4
.branch_7b3b:
    cmp bx, strict word 0x474
    jb short .branch_7b69
    jbe near .branch_7f4b
    cmp bx, strict word 0x47e
    jb near .branch_85e4
    jbe near .branch_7f4b
    cmp bx, strict word 0x488
.branch_7b5e:
    je near .branch_7f4b
    jmp near .branch_85e4
.branch_7b69:
    cmp bx, strict word 0x46a
    jmp short .branch_7b5e
.branch_7b70:
    cmp bx, strict word 0x42e
    jb short .branch_7bae
    jbe near .branch_7eb6
    cmp bx, strict word 0x442
    jb short .branch_7b9e
    jbe short .branch_7bec
    cmp bx, strict word 0x44c
    jb near .branch_85e4
    jbe near .branch_7d48
    cmp bx, strict word 0x456
    jmp short .branch_7b5e
.branch_7b9e:
    cmp bx, strict word 0x438
    je near .branch_7f0a
    jmp near .branch_85e4
.branch_7bae:
    cmp bx, strict word 0x410
    jb short .branch_7bdc
    jbe near .branch_7d48
    cmp bx, strict word 0x41a
    jb near .branch_85e4
    jbe near .branch_7e1a
    cmp bx, strict word 0x424
    je near .branch_7e75
    jmp near .branch_85e4
.branch_7bdc:
    cmp bx, strict word 0x406
    je near .branch_7dbd
    jmp near .branch_85e4
.branch_7bec:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    jne short .branch_7c6d
.branch_7c10:
    xor eax, eax
    push eax
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    push eax
    movsx eax, si
    push dword [eax*4 + STATE_4984_W2]
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_8710_W2]
    push eax
    movsx eax, si
    mov ecx, dword [eax*4 + STATE_495C_W2]
    movsx eax, si
    mov ebx, dword [eax*4 + STATE_494C_W2]
    movsx eax, si
    mov edx, dword [eax*4 + STATE_493C_W2]
    movsx eax, si
    call .branch_1b20
    movsx eax, si
    mov word [nosplit eax*2 + STATE_8790_W2], 0
    jmp near .branch_85d9
.branch_7c6d:
    cmp dword [STATE_87A4_W2], 0x64
    jle short .branch_7ca2
.branch_7c76:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87FC_W2], 0
    movsx eax, si
    mov word [nosplit eax*2 + STATE_8788_W2], 9
    jmp near .branch_85e4
.branch_7ca2:
    cmp dword [STATE_87A4_W2], 0x58
    jle short .branch_7cbd
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 6
    jmp near .branch_85d9
.branch_7cbd:
    cmp dword [STATE_87A4_W2], 0x46
    jle short .branch_7cd8
.branch_7cc6:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 5
    jmp near .branch_85d9
.branch_7cd8:
    cmp dword [STATE_87A4_W2], 0x38
    jle short .branch_7cf3
.branch_7ce1:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 4
    jmp near .branch_85d9
.branch_7cf3:
    cmp dword [STATE_87A4_W2], 0x30
    jle short .branch_7d0e
.branch_7cfc:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 3
    jmp near .branch_85d9
.branch_7d0e:
    cmp dword [STATE_87A4_W2], 0x20
    jle short .branch_7d29
.branch_7d17:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 2
    jmp near .branch_85d9
.branch_7d29:
    cmp dword [STATE_87A4_W2], 0xa
    jle near .branch_83bb
.branch_7d36:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 1
    jmp near .branch_85e4
.branch_7d48:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    je near .branch_7c10
    cmp dword [STATE_87A4_W2], 0x58
    jg near .branch_7c76
.branch_7d7d:
    cmp dword [STATE_87A4_W2], 0x46
    jg near .branch_7cc6
    cmp dword [STATE_87A4_W2], 0x38
.branch_7d91:
    jg near .branch_7ce1
    cmp dword [STATE_87A4_W2], 0x30
.branch_7d9e:
    jg near .branch_7cfc
.branch_7da4:
    cmp dword [STATE_87A4_W2], 0x20
    jg near .branch_7d17
    cmp dword [STATE_87A4_W2], 0xa
    jmp near .branch_83b5
.branch_7dbd:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    je near .branch_7c10
    cmp dword [STATE_87A4_W2], 0x58
    jle short .branch_7d7d
.branch_7dee:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87FC_W2], 0
    movsx eax, si
    mov word [nosplit eax*2 + STATE_8788_W2], 3
    jmp near .branch_85e4
.branch_7e1a:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    je near .branch_7c10
    cmp dword [STATE_87A4_W2], 0x64
    jg near .branch_7c76
    cmp dword [STATE_87A4_W2], 0x58
    jg near .branch_7cc6
    cmp dword [STATE_87A4_W2], 0x3c
    jg near .branch_7ce1
    cmp dword [STATE_87A4_W2], 0x3c
    jmp near .branch_7d9e
.branch_7e75:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    je near .branch_7c10
    cmp dword [STATE_87A4_W2], 0x58
    jg near .branch_7dee
    cmp dword [STATE_87A4_W2], 0x42
    jmp near .branch_7d91
.branch_7eb6:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    je near .branch_7c10
    cmp dword [STATE_87A4_W2], 0x44
    jg near .branch_7c76
    cmp dword [STATE_87A4_W2], 0x30
    jle near .branch_7da4
.branch_7ef8:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 3
    jmp near .branch_85e4
.branch_7f0a:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 2
    je near .branch_7c10
    cmp dword [STATE_87A4_W2], 0x58
    jg near .branch_7c76
    cmp dword [STATE_87A4_W2], 0x3c
    jmp near .branch_7d91
.branch_7f4b:
    movsx edx, si
    mov eax, edx
    shl eax, 2
    mov ebx, dword [STATE_8808_W2]
    sub ebx, dword [eax + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], ebx
    lea edi, [edx + edx]
    cmp word [edi + STATE_8788_W2], 0
    jne short .branch_7fb8
.branch_7f72:
    movzx ebx, byte [edi + STATE_87F0_W2]
    push ebx
    movsx ebx, word [edi + STATE_872C_W2]
    push ebx
    push dword [eax + STATE_4984_W2]
    movsx ebx, word [edi + STATE_8710_W2]
    push ebx
    mov ecx, dword [eax + STATE_495C_W2]
    mov ebp, dword [eax + STATE_494C_W2]
    mov ebx, dword [eax + STATE_493C_W2]
    mov eax, edx
    mov edx, ebx
    mov ebx, ebp
    call .branch_1b20
    mov word [edi + STATE_8790_W2], 0
    jmp short .branch_7ff3
.branch_7fb8:
    cmp dword [STATE_87A4_W2], 0x6c
    jle short .branch_7fe1
.branch_7fc1:
    mov word [edi + STATE_87F8_W2], 0
    mov word [edi + STATE_87FC_W2], 0
    mov word [edi + STATE_8788_W2], 9
    jmp near .branch_85e4
.branch_7fe1:
    cmp dword [STATE_87A4_W2], 0x48
    jle short .branch_7fff
.branch_7fea:
    mov word [edi + STATE_87F8_W2], 5
.branch_7ff3:
    dec word [edi + STATE_8788_W2]
    jmp near .branch_85e4
.branch_7fff:
    cmp dword [STATE_87A4_W2], 0x3c
    jle short .branch_8013
    mov word [edi + STATE_87F8_W2], 4
    jmp short .branch_7ff3
.branch_8013:
    cmp dword [STATE_87A4_W2], 0x30
    jle short .branch_8027
    mov word [edi + STATE_87F8_W2], 3
    jmp short .branch_7ff3
.branch_8027:
    cmp dword [STATE_87A4_W2], 0x20
    jle short .branch_803b
    mov word [edi + STATE_87F8_W2], 2
    jmp short .branch_7ff3
.branch_803b:
    cmp dword [STATE_87A4_W2], 0x10
    jle short .branch_8052
.branch_8044:
    mov word [edi + STATE_87F8_W2], 1
    jmp near .branch_85e4
.branch_8052:
    mov word [edi + STATE_87F8_W2], 0
    jmp near .branch_85e4
.branch_8060:
    movsx edx, si
    mov eax, edx
    shl eax, 2
    mov ebx, dword [STATE_8808_W2]
    sub ebx, dword [eax + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], ebx
    lea edi, [edx + edx]
    cmp word [edi + STATE_8788_W2], 0
    je near .branch_7f72
    cmp dword [STATE_87A4_W2], strict dword 0x86
    jg near .branch_7fc1
    cmp dword [STATE_87A4_W2], 0x6e
    jle short .branch_80b2
    mov word [edi + STATE_87F8_W2], 6
    jmp near .branch_7ff3
.branch_80b2:
    cmp dword [STATE_87A4_W2], 0x5e
    jg near .branch_7fea
    cmp dword [STATE_87A4_W2], 0x52
    jle short .branch_80d6
    mov word [edi + STATE_87F8_W2], 4
    jmp near .branch_85e4
.branch_80d6:
    cmp dword [STATE_87A4_W2], 0x46
    jle short .branch_80ed
    mov word [edi + STATE_87F8_W2], 3
    jmp near .branch_85e4
.branch_80ed:
    cmp dword [STATE_87A4_W2], 0x20
    jle short .branch_8104
    mov word [edi + STATE_87F8_W2], 2
    jmp near .branch_85e4
.branch_8104:
    cmp dword [STATE_87A4_W2], 0xc
    jg near .branch_8044
    jmp near .branch_8052
.branch_8116:
    movsx eax, si
    mov edx, dword [STATE_8808_W2]
    sub edx, dword [eax*4 + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 0
    jne short .branch_81ab
.branch_813a:
    movsx eax, si
    movzx eax, byte [nosplit eax*2 + STATE_87F0_W2]
    push eax
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    push eax
    movsx eax, si
    push dword [eax*4 + STATE_4984_W2]
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_8710_W2]
    push eax
    movsx eax, si
    mov ecx, dword [eax*4 + STATE_495C_W2]
    movsx eax, si
    mov ebx, dword [eax*4 + STATE_494C_W2]
    movsx eax, si
    mov edx, dword [eax*4 + STATE_493C_W2]
    movsx eax, si
    call .branch_1b20
    movsx eax, si
    mov word [nosplit eax*2 + STATE_8790_W2], 0
.branch_819b:
    movsx eax, si
    dec word [nosplit eax*2 + STATE_8788_W2]
    jmp near .branch_85e4
.branch_81ab:
    cmp dword [STATE_87A4_W2], strict dword 0x2d0
    jg near .branch_7c76
    cmp dword [STATE_87A4_W2], strict dword 0x2bc
    jg near .branch_7d36
    cmp dword [STATE_87A4_W2], strict dword 0x2ad
    jle short .branch_81e9
.branch_81d7:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 2
    jmp near .branch_85e4
.branch_81e9:
    cmp dword [STATE_87A4_W2], strict dword 0x294
    jg near .branch_7ef8
    cmp dword [STATE_87A4_W2], strict dword 0x27e
    jle short .branch_8217
.branch_8205:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 4
    jmp near .branch_85e4
.branch_8217:
    cmp dword [STATE_87A4_W2], strict dword 0x274
    jle short .branch_8235
.branch_8223:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 5
    jmp near .branch_85e4
.branch_8235:
    cmp dword [STATE_87A4_W2], strict dword 0x258
    jle short .branch_8253
.branch_8241:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 6
    jmp near .branch_85e4
.branch_8253:
    cmp dword [STATE_87A4_W2], strict dword 0x244
    jle short .branch_8283
.branch_825f:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_8788_W2], 1
    jne near .branch_85e4
    jmp near .branch_819b
.branch_8283:
    cmp dword [STATE_87A4_W2], strict dword 0x226
    jle short .branch_82ae
.branch_828f:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 6
    movsx eax, si
    mov word [nosplit eax*2 + STATE_8788_W2], 1
    jmp near .branch_85e4
.branch_82ae:
    cmp dword [STATE_87A4_W2], strict dword 0x208
    jg short .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0x1ea
    jg short .branch_828f
    cmp dword [STATE_87A4_W2], strict dword 0x1cc
    jg short .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0x1ae
    jg short .branch_828f
    cmp dword [STATE_87A4_W2], strict dword 0x190
    jg near .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0x172
    jg short .branch_828f
    cmp dword [STATE_87A4_W2], strict dword 0x154
    jg near .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0x136
    jg near .branch_828f
    cmp dword [STATE_87A4_W2], strict dword 0x118
    jg near .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0xfa
    jg near .branch_828f
    cmp dword [STATE_87A4_W2], strict dword 0xdc
    jg near .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0xbe
    jg near .branch_828f
    cmp dword [STATE_87A4_W2], strict dword 0xa0
    jg near .branch_825f
    cmp dword [STATE_87A4_W2], strict dword 0x82
    jg near .branch_828f
    cmp dword [STATE_87A4_W2], 0x64
    jg near .branch_825f
    cmp dword [STATE_87A4_W2], 0x56
    jg near .branch_8205
    cmp dword [STATE_87A4_W2], 0x46
    jg near .branch_7ef8
    cmp dword [STATE_87A4_W2], 0x2e
.branch_83a8:
    jg near .branch_81d7
    cmp dword [STATE_87A4_W2], 0xc
.branch_83b5:
    jg near .branch_7d36
.branch_83bb:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0
    jmp near .branch_85e4
.branch_83cd:
    mov ebx, dword [STATE_8808_W2]
    sub ebx, dword [edx + STATE_6A54_W2]
    mov dword [STATE_87A4_W2], ebx
    cmp word [eax + STATE_8788_W2], 0
    je near .branch_813a
    cmp dword [STATE_87A4_W2], strict dword 0xf0
    jg near .branch_7c76
    cmp dword [STATE_87A4_W2], strict dword 0xe4
    jle short .branch_841b
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0xf
    jmp near .branch_819b
.branch_841b:
    cmp dword [STATE_87A4_W2], strict dword 0xd0
    jle short .branch_8439
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0xe
    jmp near .branch_819b
.branch_8439:
    cmp dword [STATE_87A4_W2], strict dword 0xb4
    jle short .branch_8457
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0xd
    jmp near .branch_819b
.branch_8457:
    cmp dword [STATE_87A4_W2], strict dword 0xa0
    jle short .branch_8475
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0xc
    jmp near .branch_85e4
.branch_8475:
    cmp dword [STATE_87A4_W2], strict dword 0x90
    jle short .branch_8493
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0xb
    jmp near .branch_85e4
.branch_8493:
    cmp dword [STATE_87A4_W2], 0x7e
    jle short .branch_84ae
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 0xa
    jmp near .branch_85e4
.branch_84ae:
    cmp dword [STATE_87A4_W2], 0x74
    jle short .branch_84c9
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 9
    jmp near .branch_85e4
.branch_84c9:
    cmp dword [STATE_87A4_W2], 0x6a
    jle short .branch_84e4
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 8
    jmp near .branch_85e4
.branch_84e4:
    cmp dword [STATE_87A4_W2], 0x60
    jle short .branch_84ff
    movsx eax, si
    mov word [nosplit eax*2 + STATE_87F8_W2], 7
    jmp near .branch_85e4
.branch_84ff:
    cmp dword [STATE_87A4_W2], 0x48
    jg near .branch_8241
    cmp dword [STATE_87A4_W2], 0x40
    jg near .branch_8223
    cmp dword [STATE_87A4_W2], 0x32
    jg near .branch_8205
    cmp dword [STATE_87A4_W2], 0x24
    jg near .branch_7ef8
    cmp dword [STATE_87A4_W2], 0x18
    jmp near .branch_83a8
.branch_853f:
    cmp word [eax + STATE_8788_W2], 9
    jne near .branch_85e4
    cmp word [eax + STATE_8790_W2], 0
    je near .branch_85e4
    movsx ecx, word [eax + STATE_87F0_W2]
    cmp word [nosplit ecx*2 + STATE_1719_W2], strict word 0x438
    jge short .branch_859e
    push 0
    movsx ecx, word [eax + STATE_872C_W2]
    push ecx
    push dword [edx + STATE_4984_W2]
    movsx eax, word [eax + STATE_8710_W2]
    push eax
    mov ecx, dword [edx + STATE_495C_W2]
    mov edi, dword [edx + STATE_494C_W2]
    mov edx, dword [edx + STATE_493C_W2]
    mov eax, ebx
    mov ebx, edi
    jmp short .branch_85d4
.branch_859e:
    movzx ecx, byte [eax + STATE_87F0_W2]
    push ecx
    movsx ecx, word [eax + STATE_872C_W2]
    push ecx
    push dword [edx + STATE_4984_W2]
    movsx eax, word [eax + STATE_8710_W2]
    push eax
    mov edi, dword [edx + STATE_495C_W2]
    mov ecx, dword [edx + STATE_494C_W2]
    mov edx, dword [edx + STATE_493C_W2]
    mov eax, ebx
    mov ebx, ecx
    mov ecx, edi
.branch_85d4:
    call .branch_1b20
.branch_85d9:
    movsx eax, si
    inc word [nosplit eax*2 + STATE_8788_W2]
.branch_85e4:
    movsx ebx, si
    lea eax, [ebx + ebx]
    movsx edx, word [eax + STATE_8A66_W2]
    sar edx, 0xe
    and edx, 3
    cmp edx, 3
    ja near .branch_8739
    jmp dword cs:[edx*4 + CODE_9180_W2]
.branch_8608:
    mov dx, word [eax + STATE_87F0_W2]
    cmp dx, word [STATE_16C1_W2]
    je near .branch_8739
    mov dx, word [STATE_16C1_W2]
    mov word [eax + STATE_87EC_W2], dx
    mov word [eax + STATE_87E4_W2], 1
.branch_8633:
    mov edx, dword [STATE_8808_W2]
    mov dword [ebx*4 + STATE_6A4C_W2], edx
    jmp near .branch_8739
.branch_8645:
    xor ebx, ebx
    mov ax, word [eax + STATE_87CC_W2]
    inc eax
    cmp ax, strict word 6
    jle short .branch_865a
    mov eax, 1
.branch_865a:
    cmp bx, 6
    jge short .branch_867d
    movsx edx, ax
    cmp word [nosplit edx*2 + STATE_16F7_W2], 0
    jne short .branch_867d
    inc eax
    cmp ax, strict word 6
    jle short .branch_867a
    mov eax, 1
.branch_867a:
    inc ebx
    jmp short .branch_865a
.branch_867d:
    cmp bx, 5
    jl short .branch_8694
    movsx edx, si
    cmp ax, word [nosplit edx*2 + STATE_87F0_W2]
    je near .branch_8739
.branch_8694:
    movsx ebx, si
    mov word [nosplit ebx*2 + STATE_87CC_W2], ax
    mov word [nosplit ebx*2 + STATE_87EC_W2], ax
    mov word [nosplit ebx*2 + STATE_87E4_W2], 1
    jmp short .branch_8633
.branch_86b3:
    xor ebx, ebx
    mov ax, word [eax + STATE_87C8_W2]
    inc eax
    cmp ax, strict word 0xc
    jle short .branch_86c8
    mov eax, 7
.branch_86c8:
    cmp bx, 6
    jge short .branch_86eb
    movsx edx, ax
    cmp word [nosplit edx*2 + STATE_16F7_W2], 0
    jne short .branch_86eb
    inc eax
    cmp ax, strict word 0xc
    jle short .branch_86e8
    mov eax, 7
.branch_86e8:
    inc ebx
    jmp short .branch_86c8
.branch_86eb:
    cmp bx, 5
    jl short .branch_86fe
    movsx edx, si
    cmp ax, word [nosplit edx*2 + STATE_87F0_W2]
    je short .branch_8739
.branch_86fe:
    movsx ebx, si
    mov word [nosplit ebx*2 + STATE_87C8_W2], ax
    mov word [nosplit ebx*2 + STATE_87EC_W2], ax
    mov word [nosplit ebx*2 + STATE_87E4_W2], 1
    mov edx, dword [STATE_8808_W2]
    mov dword [ebx*4 + STATE_6A4C_W2], edx
    mov eax, 0x37
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
.branch_8739:
    cmp word [STATE_174F_W2], 0
    jne short .branch_875f
    movsx eax, si
    cmp byte [eax + STATE_8AA5_W2], 0x7b
    jge short .branch_875f
    movsx edx, byte [eax + STATE_8AA5_W2]
    cmp edx, -0x7b
    jg near .branch_8808
.branch_875f:
    movsx edx, si
    cmp byte [edx + STATE_8A94_W2], 4
    jb near .branch_87f4
    lea eax, [edx + edx]
    mov bx, word [eax + STATE_8800_W2]
    inc ebx
    xor bh, bh
    and bl, 0xf
    mov word [eax + STATE_8800_W2], bx
    cmp word [eax + STATE_87E4_W2], 0
    jne short .branch_87b8
    movsx eax, bx
    mov ebx, 8
    sub ebx, eax
    mov eax, ebx
    call FUNCTION_253F2
    mov ebx, 8
    sub ebx, eax
    add ebx, ebx
    mov dword [edx*4 + STATE_6A6C_W2], ebx
    mov dword [edx*4 + STATE_6A64_W2], ebx
.branch_87b8:
    movsx eax, si
    mov edx, eax
    movsx eax, word [nosplit eax*2 + STATE_8800_W2]
    mov ebx, 8
    sub ebx, eax
    mov eax, ebx
    call FUNCTION_253F2
    mov ebx, 8
    sub ebx, eax
    lea eax, [ebx + ebx]
    add eax, dword [edx*4 + STATE_6A74_W2]
    mov dword [edx*4 + STATE_4984_W2], eax
    mov word [STATE_174F_W2], 1
.branch_87f4:
    movsx eax, si
    mov word [STATE_174F_W2], 0
    inc byte [eax + STATE_8A94_W2]
    jmp short .branch_8835
.branch_8808:
    mov byte [eax + STATE_8A94_W2], 0
    mov word [nosplit eax*2 + STATE_8800_W2], 0
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], 0x64
    jge short .branch_882d
    inc dword [eax + STATE_4984_W2]
    jmp short .branch_8835
.branch_882d:
    jle short .branch_8835
    dec dword [eax + STATE_4984_W2]
.branch_8835:
    movsx edx, si
    lea eax, [edx + edx]
    cmp word [eax + STATE_87E4_W2], 0
    je near .branch_88f0
    mov word [eax + STATE_87FC_W2], 0
    shl edx, 2
    cmp word [eax + STATE_87EC_W2], 0x64
    jge short .branch_88b4
    mov ebx, dword [STATE_8808_W2]
    sub ebx, dword [edx + STATE_6A4C_W2]
    add ebx, ebx
    mov dword [edx + STATE_6A64_W2], ebx
    movsx ebx, word [eax + STATE_87F0_W2]
    movsx ebx, word [nosplit ebx*2 + STATE_16C5_W2]
    cmp ebx, dword [edx + STATE_6A64_W2]
    jg short .branch_88f0
    mov bx, word [eax + STATE_87EC_W2]
    mov word [eax + STATE_87F0_W2], bx
    mov word [eax + STATE_87EC_W2], 0x3e7
    mov eax, dword [STATE_8808_W2]
    mov dword [edx + STATE_6A4C_W2], eax
    mov dword [edx + STATE_6A54_W2], eax
    jmp short .branch_88f0
.branch_88b4:
    movsx ebx, word [eax + STATE_87F0_W2]
    movsx ecx, word [nosplit ebx*2 + STATE_16C5_W2]
    mov ebx, dword [STATE_8808_W2]
    sub ebx, dword [edx + STATE_6A4C_W2]
    add ebx, ebx
    sub ecx, ebx
    mov dword [edx + STATE_6A64_W2], ecx
    test ecx, ecx
    jg short .branch_88f0
    mov word [eax + STATE_87E4_W2], 0
    mov dword [edx + STATE_6A64_W2], 0
.branch_88f0:
    movsx eax, si
    lea edx, [eax + eax]
    cmp word [edx + STATE_8784_W2], 0
    je short .branch_892a
    mov ebx, dword [STATE_8808_W2]
    sub ebx, dword [eax*4 + STATE_69DC_W2]
    cmp ebx, 0x20
    jle short .branch_892a
    mov eax, dword [STATE_8830_W2]
    call FUNCTION_89
    call FUNCTION_1503B
    mov word [edx + STATE_8784_W2], 0
.branch_892a:
    movsx eax, si
    mov dx, word [nosplit eax*2 + STATE_8A66_W2]
    xor dl, dl
    and dh, 0x10
    test dx, dx
    jle short .branch_8989
    cmp byte [eax + STATE_8A86_W2], 0
    jne short .branch_898f
    cmp byte [eax + STATE_8A84_W2], 3
    jne short .branch_8968
    mov byte [eax + STATE_8A84_W2], 2
    cmp si, word [STATE_1838_W2]
    jne short .branch_897d
    call FUNCTION_1D508
    jmp short .branch_897d
.branch_8968:
    mov byte [eax + STATE_8A84_W2], 3
    cmp si, word [STATE_1838_W2]
    jne short .branch_897d
    call .branch_ac81
.branch_897d:
    movsx eax, si
    mov byte [eax + STATE_8A86_W2], 1
    jmp short .branch_898f
.branch_8989:
    mov byte [eax + STATE_8A86_W2], dl
.branch_898f:
    add esp, 0x28
    jmp near .branch_962a
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x30
    mov edi, eax
    mov ebx, edx
    test edx, edx
    jge short .branch_89ab
    xor ebx, edx
    jmp short .branch_89b8
.branch_89ab:
    cmp edx, strict dword 0x100
    jle short .branch_89b8
    mov ebx, 0x100
.branch_89b8:
    movsx edx, word [STATE_EC5BA_W4]
.branch_89bf:
    cmp edx, -1
    je near .branch_8aa0
    mov ecx, dword [edx*4 + STATE_493C_W2]
    sub ecx, dword [edx*4 + STATE_4934_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_4934_W2]
    mov dword [esp + edx*4 + 0x20], ecx
    mov ecx, dword [edx*4 + STATE_494C_W2]
    sub ecx, dword [edx*4 + STATE_4944_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_4944_W2]
    mov dword [esp + edx*4 + 8], ecx
    mov ecx, dword [edx*4 + STATE_495C_W2]
    sub ecx, dword [edx*4 + STATE_4954_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_4954_W2]
    mov dword [esp + edx*4], ecx
    mov ecx, dword [edx*4 + STATE_4984_W2]
    sub ecx, dword [edx*4 + STATE_497C_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_497C_W2]
    mov dword [esp + edx*4 + 0x18], ecx
    movsx esi, word [nosplit edx*2 + STATE_8710_W2]
    movsx ecx, word [nosplit edx*2 + STATE_870C_W2]
    add esi, strict dword 0x400
    sub esi, ecx
    and esi, strict dword 0x7ff
    sub esi, strict dword 0x400
    imul esi, ebx
    sar esi, 8
    add ecx, esi
    mov word [nosplit esp + edx*2 + 0x28], cx
    mov ecx, dword [edx*4 + STATE_4974_W2]
    sub ecx, dword [edx*4 + STATE_496C_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_496C_W2]
    mov dword [esp + edx*4 + 0x10], ecx
    movsx edx, word [nosplit edx*2 + STATE_826BC_W4]
    jmp near .branch_89bf
.branch_8aa0:
    movsx ebx, di
    mov eax, ebx
    shl eax, 2
    lea edx, [ebx + ebx]
    cmp byte [ebx + STATE_8A84_W2], 3
    jne near .branch_8dca
    mov bx, word [esp + edx + 0x28]
    mov word [STATE_8A92_W2], bx
    mov bx, word [STATE_16BA_W2]
    add word [esp + edx + 0x28], bx
    cmp word [STATE_16BD_W2], 0
    je short .branch_8b0c
    mov edx, dword [esp + eax + 0x18]
    mov dword [STATE_87E8_W2], edx
    mov edx, dword [esp + eax]
    mov dword [STATE_87D8_W2], edx
    mov dword [esp + eax + 0x18], 0
    movsx edx, word [esp + 0x2c]
    shl edx, 5
    mov edx, dword [edx + STATE_C2E04_W4]
    add edx, strict dword 0x400
    mov dword [esp + eax], edx
.branch_8b0c:
    movsx ebp, di
    lea esi, [byte ebp + ebp + 0]
    mov ax, word [esi + STATE_872C_W2]
    mov dword [esp + 0x2c], eax
    lea eax, [esp + 0x2c]
    push eax
    push dword [esp + ebp*4 + 0x1c]
    movsx ecx, word [esp + esi + 0x30]
    mov ebx, dword [esp + ebp*4 + 8]
    mov edx, dword [esp + ebp*4 + 0x10]
    mov eax, dword [esp + ebp*4 + 0x28]
    call FUNCTION_10264
    cmp word [esi + STATE_87DC_W2], 0
    jle short .branch_8b63
    movsx edx, word [esp + esi + 0x28]
    mov eax, ebp
    call .branch_2758
    mov ax, word [STATE_8A92_W2]
    mov word [esp + esi + 0x28], ax
    call FUNCTION_17817
.branch_8b63:
    cmp word [STATE_16BD_W2], 0
    je short .branch_8b83
    movsx eax, di
    mov edx, dword [STATE_87E8_W2]
    mov dword [esp + eax*4 + 0x18], edx
    mov edx, dword [STATE_87D8_W2]
    mov dword [esp + eax*4], edx
.branch_8b83:
    movsx eax, word [STATE_1838_W2]
    cmp word [nosplit eax*2 + STATE_87DC_W2], 0
    jg near .branch_8d5d
    movsx eax, di
    shl eax, 2
    cmp dword [eax + STATE_4984_W2], strict dword 0x12c
    jge short .branch_8bb2
    add dword [eax + STATE_4984_W2], 4
.branch_8bb2:
    movsx edx, di
    movsx eax, word [nosplit edx*2 + STATE_872C_W2]
    shl eax, 5
    mov ebx, dword [eax + STATE_C2E10_W4]
    sub ebx, strict dword 0x400
    mov eax, edx
    shl eax, 2
    cmp ebx, dword [eax + STATE_495C_W2]
    jle short .branch_8be3
    add dword [eax + STATE_495C_W2], strict dword 0x100
.branch_8be3:
    movsx eax, di
    cmp dword [eax*4 + STATE_4984_W2], strict dword 0xc8
    jl short .branch_8c28
    cmp word [STATE_1828_W2], 1
    je short .branch_8c28
    mov eax, dword [STATE_8808_W2]
    mov dword [STATE_87B8_W2], eax
    mov word [STATE_1828_W2], 1
    mov dword [STATE_87A4_W2], 0
    mov eax, 0x5b
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_8c28:
    cmp dword [STATE_87A4_W2], strict dword 0x180
    jge near .branch_8cbd
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [STATE_87B8_W2]
    mov dword [STATE_87A4_W2], eax
    mov ecx, dword [STATE_87A4_W2]
    shl ecx, 4
    cmp dword [STATE_87A4_W2], strict dword 0x80
    jge short .branch_8c77
    push strict dword 0x262
    mov ebx, dword [STATE_87A4_W2]
    shl ebx, 9
    mov eax, 0xa00000
    mov edx, 0x640000
    jmp short .branch_8cb8
.branch_8c77:
    cmp dword [STATE_87A4_W2], strict dword 0x100
    jge short .branch_8c9b
    push strict dword 0x262
    mov eax, 0xa00000
    mov edx, 0x640000
    mov ebx, 0x10000
    xor ecx, ecx
    jmp short .branch_8cb8
.branch_8c9b:
    push strict dword 0x262
    mov ebx, 0x180
    sub ebx, dword [STATE_87A4_W2]
    shl ebx, 9
    mov eax, 0xa00000
    mov edx, 0x640000
.branch_8cb8:
    call FUNCTION_21375
.branch_8cbd:
    cmp byte [STATE_9ACFD_W4], 0
    jbe near .branch_8deb
    mov word [STATE_87DC_W2], 0xa0
    mov word [STATE_87E0_W2], 0xa0
    mov word [STATE_16F9_W2], 0x64
    mov word [STATE_16FB_W2], 0
    mov word [STATE_16FD_W2], 0
    mov word [STATE_16FF_W2], 0
    mov word [STATE_1701_W2], 0
    mov word [STATE_1703_W2], 0
    mov word [STATE_1705_W2], 1
    mov word [STATE_1707_W2], 0
    mov word [STATE_1709_W2], 0
    mov word [STATE_170B_W2], 0
    mov word [STATE_170D_W2], 0
    mov word [STATE_170F_W2], 0
    mov word [STATE_175B_W2], 9
    mov byte [STATE_9ACFD_W4], 0
    jmp near .branch_8deb
.branch_8d5d:
    cmp word [STATE_16BF_W2], 0
    je short .branch_8d86
    push 2
    mov eax, 3
    xor edx, edx
    mov ebx, 0x258
    xor ecx, ecx
    call FUNCTION_189FA
    movsx eax, di
    call .branch_b00f
    jmp short .branch_8deb
.branch_8d86:
    cmp word [STATE_16BA_W2], 0
    jne short .branch_8deb
    movsx edx, di
    mov eax, edx
    call .branch_b00f
    cmp word [STATE_16BD_W2], 0
    jne short .branch_8deb
    movsx eax, word [nosplit edx*2 + STATE_872C_W2]
    shl eax, 5
    cmp dword [eax + STATE_C2E18_W4], 4
    je short .branch_8deb
    cmp dword [eax + STATE_C2E18_W4], 5
    je short .branch_8deb
    mov eax, edx
    call .branch_b0ac
    jmp short .branch_8deb
.branch_8dca:
    cmp byte [ebx + STATE_8A84_W2], 2
    jne short .branch_8deb
    push 0
    mov ecx, dword [esp + eax + 0x14]
    movsx ebx, word [esp + edx + 0x2c]
    mov edx, dword [esp + eax + 0xc]
    mov eax, dword [esp + eax + 0x24]
    call FUNCTION_1D95C
.branch_8deb:
    cmp dword [STATE_8808_W2], strict dword 0x640
    jge short .branch_8e1e
    push 1
    movsx eax, word [STATE_1763_W2]
    push eax
    movsx ecx, word [STATE_1761_W2]
    movsx ebx, word [STATE_175F_W2]
    mov eax, 0xffffffe2
    mov edx, 0xb4
    call .branch_8e7b
.branch_8e1e:
    mov ax, word [STATE_176F_W2]
    cmp ax, strict word 4
    jb short .branch_8e3c
    jbe short .branch_8e49
    cmp ax, strict word 6
    jb short .branch_8e6e
    jbe short .branch_8e49
    cmp ax, strict word 8
    je short .branch_8e50
    jmp short .branch_8e6e
.branch_8e3c:
    cmp ax, strict word 1
    jne short .branch_8e6e
    call .branch_8f63
    jmp short .branch_8e6e
.branch_8e49:
    call .branch_94f2
    jmp short .branch_8e6e
.branch_8e50:
    cmp word [STATE_1771_W2], 2
    je short .branch_8e64
    cmp word [STATE_1771_W2], 3
    jne short .branch_8e69
.branch_8e64:
    call .branch_94f2
.branch_8e69:
    call .branch_92ba
.branch_8e6e:
    call FUNCTION_15ECC
    add esp, 0x30
    jmp near FUNCTION_11B0
.branch_8e7b:
    push esi
    push edi
    push ebp
    sub esp, 4
    mov edi, eax
    mov esi, edx
    mov ebp, ebx
    mov dword [esp], ecx
    push 2
    add eax, 0x58
    mov ebx, 0x264
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    lea eax, [edi + 0x86]
    mov edx, esi
    mov ebx, 0x265
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    lea eax, [edi + 0x9d]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    lea eax, [edi + 0xcb]
    mov edx, esi
    mov ebx, 0x266
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    lea eax, [edi + 0xe2]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    lea eax, [edi + 0x110]
    mov edx, esi
    mov ebx, 0x267
    xor ecx, ecx
    call FUNCTION_189FA
    cmp dword [esp + 0x18], 0
    je near FUNCTION_24CB
    push 2
    lea ebx, [ebp + 0x267]
    lea eax, [edi + 0x6f]
    mov edx, esi
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    mov ebx, dword [esp + 4]
    add ebx, strict dword 0x267
    lea eax, [edi + 0xb4]
    mov edx, esi
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    mov ebx, dword [esp + 0x18]
    add ebx, strict dword 0x267
    lea eax, [edi + 0xf9]
    mov edx, esi
    xor ecx, ecx
    call FUNCTION_189FA
    jmp near FUNCTION_24CB
.branch_8f63:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x14
    mov ecx, 5
    mov edi, esp
    mov esi, CODE_61_W2
    rep movsd
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 4]
    mov ebx, 0x285
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 4]
    mov ebx, 0x286
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 8]
    mov ebx, 0x287
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 8]
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 0xc]
    mov ebx, 0x289
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 0xc]
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 0x10]
    mov ebx, 0x28b
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 0x10]
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 0x14]
    mov ebx, 0x28c
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 0x14]
    mov ebx, 0x28d
    xor ecx, ecx
    call FUNCTION_189FA
    push 1
    movsx eax, word [STATE_1763_W2]
    push eax
    movsx ecx, word [STATE_1761_W2]
    movsx ebx, word [STATE_175F_W2]
    mov eax, 0xffffffe2
    mov edx, 0xb4
    call .branch_8e7b
    push 3
    movsx ebx, word [STATE_1775_W2]
    add ebx, strict dword 0x272
    movsx eax, word [STATE_1771_W2]
    mov edx, dword [esp + eax*4 + 4]
    mov eax, 0x45
    xor ecx, ecx
    call FUNCTION_189FA
    mov eax, 1
    sub ax, word [STATE_1775_W2]
    mov word [STATE_1775_W2], ax
    add esp, 0x14
    jmp near .branch_962b
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
; Symbolic code-pointer dispatch table
    dd CODE_B6DC_W2
    dd CODE_B70C_W2
    dd CODE_B6F6_W2
    dd CODE_B701_W2
    dd CODE_B70C_W2
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jge short .branch_9103
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [STATE_8708_W2]
    cmp eax, strict dword 0xff
    jle short .branch_90fe
    mov eax, 0xff
.branch_90fe:
    mov byte [STATE_8C08_W2], al
.branch_9103:
    cmp byte [STATE_9AD44_W4], 0
    ja short .branch_9127
    cmp byte [STATE_9ADC4_W4], 0
    ja short .branch_9127
    cmp byte [STATE_9AD49_W4], 0
    ja short .branch_9127
    cmp byte [STATE_9ADC9_W4], 0
    jbe short .branch_916e
.branch_9127:
    dec word [STATE_1771_W2]
    cmp word [STATE_1771_W2], 0
    jge short .branch_9141
    mov word [STATE_1771_W2], 4
.branch_9141:
    mov eax, 0x28
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9AD44_W4], 0
    mov byte [STATE_9ADC4_W4], 0
    mov byte [STATE_9AD49_W4], 0
    mov byte [STATE_9ADC9_W4], 0
.branch_916e:
    cmp byte [STATE_9AD4C_W4], 0
    ja short .branch_9192
    cmp byte [STATE_9ADCC_W4], 0
    ja short .branch_9192
    cmp byte [STATE_9AD47_W4], 0
    ja short .branch_9192
    cmp byte [STATE_9ADC7_W4], 0
    jbe short .branch_91d9
.branch_9192:
    inc word [STATE_1771_W2]
    cmp word [STATE_1771_W2], 4
    jle short .branch_91ac
    mov word [STATE_1771_W2], 0
.branch_91ac:
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9AD4C_W4], 0
    mov byte [STATE_9ADCC_W4], 0
    mov byte [STATE_9AD47_W4], 0
    mov byte [STATE_9ADC7_W4], 0
.branch_91d9:
    cmp byte [STATE_9AD18_W4], 0
    ja short .branch_91ef
    cmp byte [STATE_9AD98_W4], 0
    jbe near .branch_926a
.branch_91ef:
    cmp word [STATE_1771_W2], 4
    ja short .branch_9241
    movzx eax, word [STATE_1771_W2]
    jmp dword cs:[eax*4 + CODE_B59C_W2]
.branch_9208:
    call .branch_9f28
    mov eax, dword [STATE_87C0_W2]
    mov dword [STATE_8808_W2], eax
    mov word [STATE_176F_W2], 0
    jmp short .branch_9241
.branch_9222:
    mov word [STATE_176F_W2], 4
    jmp short .branch_9241
.branch_922d:
    mov word [STATE_176F_W2], 6
    jmp short .branch_9241
.branch_9238:
    mov word [STATE_176F_W2], 8
.branch_9241:
    mov eax, dword [STATE_8808_W2]
    mov dword [STATE_879C_W2], eax
    mov eax, 0x29
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9AD18_W4], 0
    mov byte [STATE_9AD98_W4], 0
.branch_926a:
    cmp byte [STATE_9ACFD_W4], 0
    jbe short .branch_929e
    mov eax, dword [STATE_87C0_W2]
    mov dword [STATE_8808_W2], eax
    mov word [STATE_176F_W2], 0
    mov byte [STATE_9ACFD_W4], 0
    mov eax, 0x2d
.branch_9292:
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
.branch_929e:
    movsx eax, cx
    mov byte [eax + STATE_8AA5_W2], 0
    mov byte [eax + STATE_8A9F_W2], 0
    mov byte [eax + STATE_8A99_W2], 0
    pop edx
    pop ecx
    pop ebx
    ret
.branch_92ba:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x18
    lea edi, [esp + 0xc]
    mov esi, CODE_75_W2
    movsd
    movsd
    movsw
    mov edi, esp
    mov esi, CODE_7F_W2
    movsd
    movsd
    movsw
    push 3
    mov eax, 0x30
    mov edx, 0x64
    mov ebx, 0x28e
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    movsx eax, word [STATE_1771_W2]
    movsx ebx, word [nosplit esp + eax*2 + 0x10]
    mov eax, 0x7a
    mov edx, 0x64
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    movsx eax, word [STATE_1771_W2]
    movsx ebx, word [nosplit esp + eax*2 + 4]
    mov eax, 0xc4
    mov edx, 0x64
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0x10e
    mov edx, 0x64
    mov ebx, 0x28f
    xor ecx, ecx
    call FUNCTION_189FA
    add esp, 0x18
    jmp near .branch_962b
; Symbolic code-pointer dispatch table
    dd CODE_B889_W2
    dd CODE_B921_W2
    dd CODE_B94C_W2
    dd CODE_B980_W2
    dd CODE_B9AF_W2
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jge short .branch_938b
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [STATE_8708_W2]
    cmp eax, strict dword 0xff
    jle short .branch_9386
    mov eax, 0xff
.branch_9386:
    mov byte [STATE_8C08_W2], al
.branch_938b:
    cmp byte [STATE_9AD11_W4], 0
    jbe near .branch_93d9
    cmp word [STATE_1771_W2], 4
    ja near .branch_93d9
    movzx eax, word [STATE_1771_W2]
    jmp dword cs:[eax*4 + CODE_B824_W2]
.branch_93b5:
    mov word [STATE_176F_W2], 0
    mov eax, dword [STATE_87C0_W2]
    mov dword [STATE_8808_W2], eax
    mov eax, 0x25
    xor edx, edx
    mov ebx, 0xa
.branch_93d4:
    call FUNCTION_58A
.branch_93d9:
    cmp byte [STATE_9ACFD_W4], 0
    ja short .branch_9401
    cmp byte [STATE_9AD2D_W4], 0
    ja short .branch_9401
    cmp byte [STATE_9AD98_W4], 0
    ja short .branch_9401
    cmp byte [STATE_9AD18_W4], 0
    jbe near .branch_929e
.branch_9401:
    mov eax, dword [STATE_87C0_W2]
    mov dword [STATE_8808_W2], eax
    mov word [STATE_176F_W2], 0
    mov byte [STATE_9ACFD_W4], 0
    mov eax, 0x2e
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9ACFD_W4], 0
    mov byte [STATE_9AD2D_W4], 0
    mov byte [STATE_9AD98_W4], 0
    mov byte [STATE_9AD18_W4], 0
    jmp near .branch_929e
.branch_944d:
    mov word [STATE_176F_W2], 9
    mov eax, 0x27
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    xor eax, eax
    mov edx, 1
.branch_946e:
    call .branch_9a90
    jmp near .branch_93d9
.branch_9478:
    mov word [STATE_176F_W2], 0
    mov eax, 0x2a
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    movsx eax, word [STATE_1773_W2]
    call .branch_97e4
    mov word [STATE_175B_W2], 6
    jmp near .branch_93d9
.branch_94ac:
    mov word [STATE_176F_W2], 0
    mov eax, dword [STATE_87C0_W2]
    mov dword [STATE_8808_W2], eax
    mov eax, 0x2b
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    movsx eax, word [STATE_1773_W2]
    xor edx, edx
    jmp short .branch_946e
.branch_94db:
    mov word [STATE_176F_W2], 9
    mov eax, 0x5b
    xor edx, edx
    xor ebx, ebx
    jmp near .branch_93d4
.branch_94f2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov edx, 0x28b
    mov ax, word [STATE_1771_W2]
    cmp ax, strict word 2
    jb short .branch_951b
    jbe short .branch_9516
    cmp ax, strict word 3
    jne short .branch_951b
    jmp short .branch_951b
.branch_9516:
    mov edx, 0x289
.branch_951b:
    push 3
    movsx ebx, dx
    mov eax, 0x7a
    mov edx, 0x32
    xor ecx, ecx
    call FUNCTION_189FA
    push 3
    mov eax, 0xc4
    mov edx, 0x32
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_189FA
    xor esi, esi
.branch_954b:
    push 2
    lea ebx, [esi + 0x268]
    imul edi, esi, 0x14
    add edi, 0xb
    mov eax, 0x3a
    mov edx, edi
    xor ecx, ecx
    call FUNCTION_189FA
    imul ecx, esi, 0x27
    movzx edx, byte [ecx + STATE_8ABF_W2]
    mov ebx, edx
    movzx bx, byte [edx + ebx*4 + STATE_1779_W2]
    movsx edx, bx
    mov ebp, 0x64
    mov eax, edx
    sar edx, 0x1f
    idiv ebp
    mov ebp, eax
    mov dword [esp + 8], 0x64
    mov eax, ebx
    cwd
    idiv word [esp + 8]
    movsx ebx, dx
    mov dword [esp + 4], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp + 4]
    mov dword [esp], eax
    mov dword [esp + 4], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp + 4]
    mov ebx, edx
    movzx edx, byte [ecx + STATE_8AA8_W2]
    push edx
    push dword [esp + 4]
    xor eax, eax
    mov edx, edi
    mov ecx, ebp
    call .branch_8e7b
    inc esi
    cmp esi, 9
    jl near .branch_954b
    push 2
    movsx ebx, word [STATE_1775_W2]
    add ebx, strict dword 0x272
    movsx edx, word [STATE_1773_W2]
    imul edx, edx, 0x14
    add edx, 2
    mov eax, 9
    xor ecx, ecx
    call FUNCTION_189FA
    mov eax, 1
    sub ax, word [STATE_1775_W2]
    mov word [STATE_1775_W2], ax
.branch_9627:
    add esp, 0xc
.branch_962a:
    pop ebp
.branch_962b:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jge short .branch_9658
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [STATE_8708_W2]
    cmp eax, strict dword 0xff
    jle short .branch_9653
    mov eax, 0xff
.branch_9653:
    mov byte [STATE_8C08_W2], al
.branch_9658:
    cmp byte [STATE_9AD44_W4], 0
    ja short .branch_967c
    cmp byte [STATE_9ADC4_W4], 0
    ja short .branch_967c
    cmp byte [STATE_9AD49_W4], 0
    ja short .branch_967c
    cmp byte [STATE_9ADC9_W4], 0
    jbe short .branch_96c3
.branch_967c:
    dec word [STATE_1773_W2]
    cmp word [STATE_1773_W2], 0
    jge short .branch_9696
    mov word [STATE_1773_W2], 8
.branch_9696:
    mov eax, 0x28
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9AD44_W4], 0
    mov byte [STATE_9ADC4_W4], 0
    mov byte [STATE_9AD49_W4], 0
    mov byte [STATE_9ADC9_W4], 0
.branch_96c3:
    cmp byte [STATE_9AD4C_W4], 0
    ja short .branch_96e7
    cmp byte [STATE_9ADCC_W4], 0
    ja short .branch_96e7
    cmp byte [STATE_9AD47_W4], 0
    ja short .branch_96e7
    cmp byte [STATE_9ADC7_W4], 0
    jbe short .branch_972e
.branch_96e7:
    inc word [STATE_1773_W2]
    cmp word [STATE_1773_W2], 8
    jle short .branch_9701
    mov word [STATE_1773_W2], 0
.branch_9701:
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9AD4C_W4], 0
    mov byte [STATE_9ADCC_W4], 0
    mov byte [STATE_9AD47_W4], 0
    mov byte [STATE_9ADC7_W4], 0
.branch_972e:
    cmp byte [STATE_9AD18_W4], 0
    ja short .branch_9740
    cmp byte [STATE_9AD98_W4], 0
    jbe short .branch_978e
.branch_9740:
    cmp word [STATE_1771_W2], 2
    jne short .branch_9766
    movsx eax, word [STATE_1773_W2]
    imul eax, eax, 0x27
    cmp byte [eax + STATE_8AA8_W2], 0
    je short .branch_976f
    mov word [STATE_1777_W2], 1
.branch_9766:
    mov word [STATE_176F_W2], 8
.branch_976f:
    mov eax, 0x29
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    mov byte [STATE_9AD18_W4], 0
    mov byte [STATE_9AD98_W4], 0
.branch_978e:
    cmp byte [STATE_9ACFD_W4], 0
    jbe near .branch_929e
    mov eax, dword [STATE_87C0_W2]
    mov dword [STATE_8808_W2], eax
    mov word [STATE_176F_W2], 0
    mov byte [STATE_9ACFD_W4], 0
    mov eax, 0x2f
    jmp near .branch_9292
    nop
; Symbolic code-pointer dispatch table
    dd CODE_BEC3_W2
    dd CODE_BECF_W2
    dd CODE_BEDB_W2
    dd CODE_BEE7_W2
    dd CODE_BEF3_W2
    dd CODE_BEFF_W2
    dd CODE_BF0B_W2
    dd CODE_BF17_W2
    dd CODE_BF23_W2
.branch_97e4:
    push ebx
    push ecx
    push edx
    push esi
    sub esp, 4
    mov esi, eax
    movsx ebx, ax
    imul ebx, ebx, 0x27
    cmp byte [ebx + STATE_8AA8_W2], 0
    je near .branch_99da
    movzx ax, byte [ebx + STATE_8ABF_W2]
    mov word [STATE_175D_W2], ax
    movzx edx, byte [ebx + STATE_8ABF_W2]
    mov eax, edx
    movzx ecx, byte [edx + eax*4 + STATE_1779_W2]
    mov dword [esp], 0x64
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1761_W2], ax
    mov dword [esp], 0x64
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp]
    mov ecx, edx
    mov dword [esp], 0xa
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1763_W2], ax
    mov dword [esp], 0xa
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_175F_W2], dx
    movzx ax, byte [ebx + STATE_8ABA_W2]
    mov word [STATE_16C1_W2], ax
    movzx ax, byte [ebx + STATE_8ABE_W2]
    mov word [STATE_16C3_W2], ax
    cmp word [STATE_16C1_W2], 0x18
    jne short .branch_98c6
    movzx ax, byte [ebx + STATE_8ABB_W2]
    mov word [STATE_8A8A_W2], ax
    movzx ax, byte [ebx + STATE_8ABC_W2]
    mov word [STATE_8A8E_W2], ax
    movzx ax, byte [ebx + STATE_8ABD_W2]
    mov word [STATE_8A8C_W2], ax
.branch_98c6:
    movsx eax, si
    imul eax, eax, 0x27
    movzx dx, byte [eax + STATE_8AAC_W2]
    mov word [STATE_87DC_W2], dx
    movzx dx, byte [eax + STATE_8AAD_W2]
    mov word [STATE_87E0_W2], dx
    movzx dx, byte [eax + STATE_8AAE_W2]
    mov word [STATE_16F9_W2], dx
    movzx dx, byte [eax + STATE_8AAF_W2]
    mov word [STATE_16FB_W2], dx
    movzx dx, byte [eax + STATE_8AB0_W2]
    mov word [STATE_16FD_W2], dx
    movzx dx, byte [eax + STATE_8AB1_W2]
    mov word [STATE_16FF_W2], dx
    movzx dx, byte [eax + STATE_8AB2_W2]
    mov word [STATE_1701_W2], dx
    movzx dx, byte [eax + STATE_8AB3_W2]
    mov word [STATE_1703_W2], dx
    cmp byte [eax + STATE_8AB4_W2], 2
    seta al
    movzx ax, al
    mov word [STATE_1705_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_8AB5_W2], 4
    seta al
    movzx ax, al
    mov word [STATE_1707_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_8AB6_W2], 8
    seta al
    movzx ax, al
    mov word [STATE_1709_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_8AB7_W2], 0x10
    seta al
    movzx ax, al
    mov word [STATE_170B_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_8AB8_W2], 0x20
    seta al
    movzx ax, al
    mov word [STATE_170D_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_8AB9_W2], 0x40
    seta al
    movzx ax, al
    mov word [STATE_170F_W2], ax
.branch_99da:
    cmp si, 8
    ja near .branch_9a63
    movzx eax, si
    jmp dword cs:[eax*4 + CODE_BC94_W2]
.branch_99ef:
    mov eax, STATE_48E4_W2
    mov edx, STATE_55E_W2
    jmp short .branch_9a59
.branch_99fb:
    mov eax, STATE_48E4_W2
    mov edx, STATE_56B_W2
    jmp short .branch_9a59
.branch_9a07:
    mov eax, STATE_48E4_W2
    mov edx, STATE_578_W2
    jmp short .branch_9a59
.branch_9a13:
    mov eax, STATE_48E4_W2
    mov edx, STATE_585_W2
    jmp short .branch_9a59
.branch_9a1f:
    mov eax, STATE_48E4_W2
    mov edx, STATE_592_W2
    jmp short .branch_9a59
.branch_9a2b:
    mov eax, STATE_48E4_W2
    mov edx, STATE_59F_W2
    jmp short .branch_9a59
.branch_9a37:
    mov eax, STATE_48E4_W2
    mov edx, STATE_5AC_W2
    jmp short .branch_9a59
.branch_9a43:
    mov eax, STATE_48E4_W2
    mov edx, STATE_5B9_W2
    jmp short .branch_9a59
.branch_9a4f:
    mov eax, STATE_48E4_W2
    mov edx, STATE_5C6_W2
.branch_9a59:
    mov ebx, 0xc
    call FUNCTION_25441
.branch_9a63:
    add esp, 4
.branch_9a66:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_C36A_W2
    dd CODE_C373_W2
    dd CODE_C37C_W2
    dd CODE_C385_W2
    dd CODE_C38E_W2
    dd CODE_C397_W2
    dd CODE_C3A0_W2
    dd CODE_C3A9_W2
    dd CODE_C3B2_W2
.branch_9a90:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov edi, eax
    mov dword [esp + 0x10], edx
    call FUNCTION_253BE
    mov edx, eax
    mov ebx, eax
    cmp word [esp + 0x10], 0
    jne near .branch_9d41
    mov ecx, 0xfa
    sar edx, 0x1f
    idiv ecx
    inc edx
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AA8_W2], dl
    mov dl, byte [STATE_175D_W2]
    mov byte [eax + STATE_8ABF_W2], dl
    mov dl, byte [STATE_16C1_W2]
    mov byte [eax + STATE_8ABA_W2], dl
    mov dl, byte [STATE_16C3_W2]
    mov byte [eax + STATE_8ABE_W2], dl
    cmp word [STATE_16C1_W2], 0x18
    je short .branch_9b54
    call FUNCTION_253BE
    mov word [STATE_8A8C_W2], ax
    movzx esi, ax
    mov ecx, 9
    mov eax, esi
    mov edx, esi
    sar edx, 0x1f
    idiv ecx
    add edx, 7
    mov word [STATE_8A8A_W2], dx
    mov edx, esi
    sar edx, 3
    mov ecx, 4
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    add edx, 7
    mov word [STATE_8A8E_W2], dx
    mov edx, esi
    sar edx, 5
    mov ecx, 5
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    add edx, 6
    mov word [STATE_8A8C_W2], dx
.branch_9b54:
    movsx eax, di
    imul eax, eax, 0x27
    mov dl, byte [STATE_8A8A_W2]
    mov byte [eax + STATE_8ABB_W2], dl
    mov dl, byte [STATE_8A8E_W2]
    mov byte [eax + STATE_8ABC_W2], dl
    mov dl, byte [STATE_8A8C_W2]
    mov byte [eax + STATE_8ABD_W2], dl
    mov dl, byte [STATE_87DC_W2]
    mov byte [eax + STATE_8AAC_W2], dl
    mov dl, byte [STATE_87E0_W2]
    mov byte [eax + STATE_8AAD_W2], dl
    mov dl, byte [STATE_16F9_W2]
    mov byte [eax + STATE_8AAE_W2], dl
    mov dl, byte [STATE_16FB_W2]
    mov byte [eax + STATE_8AAF_W2], dl
    mov dl, byte [STATE_16FD_W2]
    mov byte [eax + STATE_8AB0_W2], dl
    mov dl, byte [STATE_16FF_W2]
    mov byte [eax + STATE_8AB1_W2], dl
    mov dl, byte [STATE_1701_W2]
    mov byte [eax + STATE_8AB2_W2], dl
    mov dl, byte [STATE_1703_W2]
    mov byte [eax + STATE_8AB3_W2], dl
    cmp word [STATE_1705_W2], 0
    je short .branch_9bfb
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 3]
    jmp short .branch_9c0b
.branch_9bfb:
    mov ecx, 3
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9c0b:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AB4_W2], cl
    sar ebx, 3
    cmp word [STATE_1707_W2], 0
    je short .branch_9c37
    mov ecx, 0x4a
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 5]
    jmp short .branch_9c47
.branch_9c37:
    mov ecx, 5
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9c47:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AB5_W2], cl
    sar ebx, 3
    cmp word [STATE_1709_W2], 0
    je short .branch_9c73
    mov ecx, 0x6e
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    add edx, 9
    jmp short .branch_9c81
.branch_9c73:
    mov ecx, 9
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
.branch_9c81:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AB6_W2], dl
    sar ebx, 3
    cmp word [STATE_170B_W2], 0
    je short .branch_9cad
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 0x11]
    jmp short .branch_9cbd
.branch_9cad:
    mov ecx, 0x11
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9cbd:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AB7_W2], cl
    sar ebx, 3
    cmp word [STATE_170D_W2], 0
    je short .branch_9ce9
    mov ecx, 0x5a
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 0x21]
    jmp short .branch_9cf9
.branch_9ce9:
    mov ecx, 0x21
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9cf9:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AB8_W2], cl
    sar ebx, 3
    cmp word [STATE_170F_W2], 0
    je short .branch_9d25
    mov ecx, 0x37
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 0x41]
    jmp short .branch_9d35
.branch_9d25:
    mov ecx, 0x41
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9d35:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_8AB9_W2], cl
.branch_9d41:
    mov eax, STATE_5D7_W2
    mov edx, STATE_5D3_W2
    call FUNCTION_250A2
    mov esi, eax
    mov ebp, eax
    test eax, eax
    je near .branch_9e79
    mov eax, STATE_8748_W2
    mov edx, 0x17
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8AA8_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8ACF_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8AF6_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8B1D_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8B44_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8B6B_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8B92_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8BB9_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov eax, STATE_8BE0_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25467
    mov cl, byte [STATE_1682_W2]
    add cl, 4
    mov al, byte [STATE_1680_W2]
    shl al, cl
    mov byte [STATE_176B_W2], al
    cmp word [esp + 0x10], 0
    je short .branch_9e5c
    mov byte [STATE_176D_W2], 2
.branch_9e5c:
    mov eax, STATE_1769_W2
    mov edx, 6
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_25467
    mov eax, ebp
    call FUNCTION_25284
.branch_9e79:
    cmp word [esp + 0x10], 0
    jne near .branch_9f20
    cmp di, 8
    ja short .branch_9eef
    movzx eax, di
    jmp dword cs:[eax*4 + CODE_BF40_W2]
.branch_9e96:
    mov eax, esp
    mov edx, STATE_55E_W2
    jmp short .branch_9ee5
.branch_9e9f:
    mov eax, esp
    mov edx, STATE_56B_W2
    jmp short .branch_9ee5
.branch_9ea8:
    mov eax, esp
    mov edx, STATE_578_W2
    jmp short .branch_9ee5
.branch_9eb1:
    mov eax, esp
    mov edx, STATE_585_W2
    jmp short .branch_9ee5
.branch_9eba:
    mov eax, esp
    mov edx, STATE_592_W2
    jmp short .branch_9ee5
.branch_9ec3:
    mov eax, esp
    mov edx, STATE_59F_W2
    jmp short .branch_9ee5
.branch_9ecc:
    mov eax, esp
    mov edx, STATE_5AC_W2
    jmp short .branch_9ee5
.branch_9ed5:
    mov eax, esp
    mov edx, STATE_5B9_W2
    jmp short .branch_9ee5
.branch_9ede:
    mov eax, esp
    mov edx, STATE_5C6_W2
.branch_9ee5:
    mov ebx, 0xc
    call FUNCTION_25441
.branch_9eef:
    mov byte [esp + 0xc], 0
    push strict dword STATE_872C_W2
    push strict dword STATE_8710_W2
    lea eax, [esp + 8]
    mov edx, STATE_493C_W2
    mov ebx, STATE_494C_W2
    mov ecx, STATE_495C_W2
    call FUNCTION_14BD2
    cmp eax, -1
    jne short .branch_9f20
    mov eax, 2
.branch_9f20:
    add esp, 0x14
    jmp near FUNCTION_11B0
.branch_9f28:
    push ebx
    push ecx
    push edx
    mov ecx, 0x79
    mov eax, 0x13
    int 0x10
    jmp short .branch_9f5e
.branch_9f39:
    mov byte [STATE_9ACFD_W4], 0
    mov byte [STATE_9AD35_W4], 0
    mov byte [STATE_9AD18_W4], 0
    mov byte [STATE_9AD98_W4], 0
    inc ecx
    cmp ecx, strict dword 0x86
    jge short .branch_9f9c
.branch_9f5e:
    mov eax, ecx
    call FUNCTION_1D9
    mov eax, 0x37
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
.branch_9f76:
    cmp byte [STATE_9ACFD_W4], 0
    jne short .branch_9f39
    cmp byte [STATE_9AD35_W4], 0
    jne short .branch_9f39
    cmp byte [STATE_9AD18_W4], 0
    jne short .branch_9f39
    cmp byte [STATE_9AD98_W4], 0
    je short .branch_9f76
    jmp short .branch_9f39
.branch_9f9c:
    call FUNCTION_1503B
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push edx
    mov al, byte [STATE_8C08_W2]
    mov byte [STATE_8C07_W2], al
    mov ax, word [STATE_EC5BA_W4]
.branch_9fb7:
    movsx edx, ax
    cmp edx, -1
    je short .branch_a01f
    mov ebx, dword [edx*4 + STATE_493C_W2]
    mov dword [edx*4 + STATE_4934_W2], ebx
    mov ebx, dword [edx*4 + STATE_494C_W2]
    mov dword [edx*4 + STATE_4944_W2], ebx
    mov ebx, dword [edx*4 + STATE_495C_W2]
    mov dword [edx*4 + STATE_4954_W2], ebx
    mov ebx, dword [edx*4 + STATE_4984_W2]
    mov dword [edx*4 + STATE_497C_W2], ebx
    mov bx, word [nosplit edx*2 + STATE_8710_W2]
    mov word [nosplit edx*2 + STATE_870C_W2], bx
    mov ebx, dword [edx*4 + STATE_4974_W2]
    mov dword [edx*4 + STATE_496C_W2], ebx
    mov ax, word [nosplit edx*2 + STATE_826BC_W4]
    jmp short .branch_9fb7
.branch_a01f:
    movzx eax, byte [STATE_8C08_W2]
    add dword [STATE_8708_W2], eax
    mov ax, word [STATE_EC5BA_W4]
.branch_a032:
    movsx edx, ax
    cmp edx, -1
    je short .branch_a052
    mov eax, edx
    call .branch_6cbc
    mov eax, edx
    call .branch_1412
    mov ax, word [nosplit edx*2 + STATE_826BC_W4]
    jmp short .branch_a032
.branch_a052:
    movzx eax, byte [STATE_8C08_W2]
    call FUNCTION_1060F
    call .branch_3232
    call .branch_448f
    mov byte [STATE_8C08_W2], 0
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov edi, eax
    cmp byte [STATE_9ACFE_W4], 0
    jbe short .branch_a09b
    cwde
    mov dword [eax*4 + STATE_871C_W2], 1
    mov byte [STATE_9ACFE_W4], 0
    jmp short .branch_a0e3
.branch_a09b:
    cmp byte [STATE_9ACFF_W4], 0
    jbe short .branch_a0b9
    cwde
    mov dword [eax*4 + STATE_871C_W2], 2
    mov byte [STATE_9ACFF_W4], 0
    jmp short .branch_a0e3
.branch_a0b9:
    cmp byte [STATE_9AD00_W4], 0
    jbe short .branch_a0d7
    cwde
    mov dword [eax*4 + STATE_871C_W2], 3
    mov byte [STATE_9AD00_W4], 0
    jmp short .branch_a0e3
.branch_a0d7:
    cwde
    mov dword [eax*4 + STATE_871C_W2], 0
.branch_a0e3:
    movsx ecx, di
    mov al, byte [STATE_EB50C_W4]
    mov byte [ecx + STATE_8AA5_W2], al
    mov al, byte [STATE_EB508_W4]
    mov byte [ecx + STATE_8A9F_W2], al
    mov al, byte [STATE_EB504_W4]
    mov byte [ecx + STATE_8A99_W2], al
    mov ax, word [STATE_EC5C2_W4]
    cmp ax, strict word 1
    jb short .branch_a124
    jbe short .branch_a136
    cmp ax, strict word 2
    je near .branch_a1a9
    jmp near .branch_a2e6
.branch_a124:
    test ax, ax
    jne near .branch_a2e6
    mov dword [esp + 4], eax
    jmp near .branch_a2e6
.branch_a136:
    lea eax, [esp + 8]
    mov edx, esp
    lea ebx, [esp + 4]
    call FUNCTION_1CE76
    movsx ecx, byte [ecx + STATE_8A99_W2]
    movsx eax, word [esp + 8]
    shl eax, 3
    add ecx, eax
    cmp ecx, -0x80
    jge short .branch_a162
    mov ecx, 0xffffff80
    jmp short .branch_a16c
.branch_a162:
    cmp ecx, 0x7f
    jle short .branch_a16c
    mov ecx, 0x7f
.branch_a16c:
    movsx eax, di
    mov byte [eax + STATE_8A99_W2], cl
    movsx ecx, byte [eax + STATE_8AA5_W2]
    movsx eax, word [esp]
    shl eax, 3
    sub ecx, eax
    cmp ecx, -0x80
    jge short .branch_a191
    mov ecx, 0xffffff80
    jmp short .branch_a19b
.branch_a191:
    cmp ecx, 0x7f
    jle short .branch_a19b
    mov ecx, 0x7f
.branch_a19b:
    movsx eax, di
    mov byte [eax + STATE_8AA5_W2], cl
    jmp near .branch_a2e6
.branch_a1a9:
    mov eax, 0xb
    mov edx, STATE_8C26_W2
    call FUNCTION_227A0
    cmp dword [STATE_8C2A_W2], 0
    jne short .branch_a1cd
    mov eax, STATE_8C26_W2
    mov edx, STATE_8C0A_W2
    jmp short .branch_a1d7
.branch_a1cd:
    mov eax, STATE_8C0A_W2
    mov edx, STATE_8C26_W2
.branch_a1d7:
    mov ebx, 0x1c
    call FUNCTION_255C1
    mov ax, word [STATE_8C2E_W2]
    mov dword [esp + 4], eax
    movsx eax, word [STATE_8C36_W2]
    call FUNCTION_253F9
    cmp eax, strict dword 0x1000
    jle near .branch_a2ab
    xor ecx, ecx
    movsx ebx, word [STATE_8C38_W2]
    mov eax, ebx
    call FUNCTION_253F9
    mov esi, eax
    movsx edx, word [STATE_8C34_W2]
    mov eax, edx
    call FUNCTION_253F9
    mov ebp, eax
    mov eax, ebx
    call FUNCTION_253F9
    cmp ebp, eax
    jle short .branch_a23d
    mov ecx, 1
    mov eax, edx
    call FUNCTION_253F9
    mov esi, eax
.branch_a23d:
    movsx eax, word [STATE_8C30_W2]
    call FUNCTION_253F9
    cmp eax, esi
    jg short .branch_a298
    cmp ecx, 1
    jb short .branch_a25e
    jbe short .branch_a27f
    cmp ecx, 2
    je short .branch_a298
    jmp near .branch_a2e6
.branch_a25e:
    test ecx, ecx
    jne near .branch_a2e6
    movsx eax, word [STATE_8C38_W2]
    sar eax, 6
    neg eax
    mov dl, al
    movsx eax, di
    mov byte [eax + STATE_8A99_W2], dl
    jmp short .branch_a2e6
.branch_a27f:
    movsx eax, word [STATE_8C34_W2]
    sar eax, 4
    neg eax
    mov dl, al
    movsx eax, di
    mov byte [eax + STATE_8AA5_W2], dl
    jmp short .branch_a2e6
.branch_a298:
    movsx eax, word [STATE_8C30_W2]
    sar eax, 4
    neg eax
    mov dl, al
    movsx eax, di
    jmp short .branch_a2e0
.branch_a2ab:
    movsx eax, word [STATE_8C38_W2]
    sar eax, 6
    neg eax
    mov dl, al
    movsx eax, di
    mov byte [eax + STATE_8A99_W2], dl
    movsx edx, word [STATE_8C34_W2]
    sar edx, 4
    neg edx
    mov byte [eax + STATE_8AA5_W2], dl
    movsx edx, word [STATE_8C30_W2]
    sar edx, 4
    neg edx
.branch_a2e0:
    mov byte [eax + STATE_8A9F_W2], dl
.branch_a2e6:
    movsx eax, di
    mov dx, word [eax*4 + STATE_871C_W2]
    shl edx, 0xe
    mov word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD1A_W4]
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD28_W4]
    add edx, edx
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD4A_W4]
    shl edx, 2
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD46_W4]
    shl edx, 3
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD09_W4]
    shl edx, 4
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD08_W4]
    shl edx, 5
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx bx, byte [STATE_9AD26_W4]
    movzx dx, byte [STATE_9AD32_W4]
    or edx, ebx
    shl edx, 8
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    movzx dx, byte [STATE_9AD34_W4]
    shl edx, 9
    add word [nosplit eax*2 + STATE_8A66_W2], dx
    mov edx, dword [esp + 4]
    xor dh, dh
    and dl, 6
    movsx edx, dx
    mov bx, word [STATE_183A_W2]
    xor bh, bh
    and bl, 6
    movsx ebx, bx
    lea eax, [nosplit eax*2 + STATE_8A66_W2]
    cmp edx, ebx
    setg dl
    movzx dx, dl
    mov ebx, edx
    cmp byte [STATE_9AD35_W4], 1
    sete dl
    movzx dx, dl
    or edx, ebx
    shl edx, 0xa
    add word [eax], dx
    movsx eax, di
    mov edx, dword [esp + 4]
    xor dh, dh
    and dl, 1
    movsx ebx, dx
    mov dx, word [STATE_183A_W2]
    xor dh, dh
    and dl, 1
    movsx edx, dx
    lea eax, [nosplit eax*2 + STATE_8A66_W2]
    cmp ebx, edx
    setg dl
    movzx dx, dl
    mov ebx, edx
    cmp byte [STATE_9AD19_W4], 1
    sete dl
    movzx dx, dl
    or edx, ebx
    shl edx, 0xb
    add word [eax], dx
    mov eax, dword [esp + 4]
    mov word [STATE_183A_W2], ax
    cmp di, 2
    jge short .branch_a45f
    mov ecx, dword [STATE_8808_W2]
    sub ecx, dword [STATE_8708_W2]
    cmp ecx, strict dword 0xff
    jle short .branch_a44c
    mov ecx, 0xff
.branch_a44c:
    mov ebx, 3
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv ebx
    mov byte [STATE_8C08_W2], al
.branch_a45f:
    cmp byte [STATE_9AD3B_W4], 0
    jbe short .branch_a481
    mov byte [STATE_9AD3B_W4], 0
    mov word [STATE_16BA_W2], 0
    mov word [STATE_16BD_W2], 0
.branch_a481:
    cmp byte [STATE_9AD3C_W4], 0
    jbe short .branch_a4a3
    mov byte [STATE_9AD3C_W4], 0
    mov word [STATE_16BA_W2], 0x400
    mov word [STATE_16BD_W2], 0
.branch_a4a3:
    cmp byte [STATE_9AD3D_W4], 0
    jbe short .branch_a4c5
    mov byte [STATE_9AD3D_W4], 0
    mov word [STATE_16BA_W2], 0x600
    mov word [STATE_16BD_W2], 0
.branch_a4c5:
    cmp byte [STATE_9AD3E_W4], 0
    jbe short .branch_a4e7
    mov byte [STATE_9AD3E_W4], 0
    mov word [STATE_16BA_W2], 0x200
    mov word [STATE_16BD_W2], 0
.branch_a4e7:
    cmp byte [STATE_9AD3F_W4], 0
    jbe short .branch_a509
    mov byte [STATE_9AD3F_W4], 0
    mov word [STATE_16BA_W2], 0
    mov word [STATE_16BD_W2], 1
.branch_a509:
    cmp byte [STATE_9ADCF_W4], 0
    jbe near .branch_a59e
    movsx ecx, di
    mov eax, ecx
    mov edx, 0xfffffffd
    call FUNCTION_20D3
    mov eax, ecx
    mov edx, 0xfffffffd
    call FUNCTION_227E
    mov eax, ecx
    mov edx, 1
    mov ebx, 0xfffffffd
    call FUNCTION_220A
    mov eax, ecx
    mov edx, 2
    mov ebx, 0xfffffffd
    call FUNCTION_220A
    mov eax, ecx
    mov edx, 3
    mov ebx, 0xfffffffd
    call FUNCTION_220A
    mov eax, ecx
    mov edx, 4
    mov ebx, 0xfffffffd
    call FUNCTION_220A
    mov eax, ecx
    mov edx, 5
    mov ebx, 0xfffffffd
    call FUNCTION_220A
    mov eax, ecx
    mov edx, 6
    mov ebx, 0xfffffffd
    call FUNCTION_220A
    mov byte [STATE_9ADCF_W4], 0
.branch_a59e:
    cmp word [STATE_1828_W2], 5
    jge near .branch_a6cf
    cmp byte [STATE_9AD41_W4], 0
    jbe near .branch_a6cf
    cmp byte [STATE_9AD41_W4], 0
    jbe short .branch_a5e3
    cmp byte [STATE_9AD21_W4], 0
    jbe short .branch_a5e3
    mov word [STATE_1828_W2], 1
    mov eax, dword [STATE_8808_W2]
    mov dword [STATE_87B8_W2], eax
    jmp near .branch_a6cf
.branch_a5e3:
    cmp byte [STATE_9AD12_W4], 0
    jbe short .branch_a604
    cmp word [STATE_1828_W2], 1
    jne short .branch_a604
    mov word [STATE_1828_W2], 2
    jmp near .branch_a6cf
.branch_a604:
    cmp byte [STATE_9AD14_W4], 0
    jbe near .branch_a6b4
    cmp word [STATE_1828_W2], 2
    jne near .branch_a6b4
    mov word [STATE_1828_W2], 5
    movsx eax, di
    mov word [nosplit eax*2 + STATE_87DC_W2], 0xa0
    mov word [nosplit eax*2 + STATE_87E0_W2], 0xa0
    mov word [STATE_16F9_W2], 0xa0
    mov word [STATE_16FB_W2], 0xa0
    mov word [STATE_16FD_W2], 0xa0
    mov word [STATE_16FF_W2], 0xa0
    mov word [STATE_1701_W2], 0xa0
    mov word [STATE_1703_W2], 0xa0
    mov word [STATE_1705_W2], 1
    mov word [STATE_1707_W2], 1
    mov word [STATE_1709_W2], 1
    mov word [STATE_170B_W2], 1
    mov word [STATE_170D_W2], 1
    mov word [STATE_170F_W2], 1
    mov byte [STATE_EC5E5_W4], 0xf
    jmp short .branch_a6cf
.branch_a6b4:
    mov eax, dword [STATE_8808_W2]
    sub eax, dword [STATE_87B8_W2]
    cmp eax, strict dword 0x258
    jle short .branch_a6cf
    mov word [STATE_1828_W2], 0
.branch_a6cf:
    cmp word [STATE_182E_W2], 3
    jge near .branch_a887
    cmp byte [STATE_9ADC3_W4], 0
    jbe near .branch_a887
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a715
    cmp byte [STATE_9AD4B_W4], 0
    jbe short .branch_a715
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 1
    jmp near .branch_a80c
.branch_a715:
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a740
    cmp byte [STATE_9AD4C_W4], 0
    jbe short .branch_a740
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 2
    jmp near .branch_a80c
.branch_a740:
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a76b
    cmp byte [STATE_9AD4D_W4], 0
    jbe short .branch_a76b
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 3
    jmp near .branch_a80c
.branch_a76b:
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a796
    cmp byte [STATE_9AD47_W4], 0
    jbe short .branch_a796
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 4
    jmp near .branch_a80c
.branch_a796:
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a7be
    cmp byte [STATE_9AD48_W4], 0
    jbe short .branch_a7be
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 5
    jmp short .branch_a80c
.branch_a7be:
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a7e6
    cmp byte [STATE_9AD49_W4], 0
    jbe short .branch_a7e6
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 6
    jmp short .branch_a80c
.branch_a7e6:
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a81b
    cmp byte [STATE_9AD43_W4], 0
    jbe short .branch_a81b
    mov dx, word [STATE_182E_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_1830_W2], 7
.branch_a80c:
    inc edx
    mov word [STATE_182E_W2], dx
    mov byte [STATE_9ADC3_W4], 0
.branch_a81b:
    cmp word [STATE_182E_W2], 3
    jl short .branch_a887
    xor ebx, ebx
    mov ecx, 1
    movsx eax, word [STATE_1832_W2]
    imul eax, eax, 0x64
    movsx edx, word [STATE_1834_W2]
    imul edx, edx, 0xa
    add eax, edx
    movsx esi, word [STATE_1830_W2]
    add esi, eax
    jmp short .branch_a857
.branch_a84d:
    inc ecx
    test ebx, ebx
    jne short .branch_a87e
    cmp ecx, 0x23
    jge short .branch_a87e
.branch_a857:
    mov edx, ecx
    mov eax, ecx
    movzx eax, byte [edx + eax*4 + STATE_1779_W2]
    cmp esi, eax
    jne short .branch_a84d
    mov ebx, 1
    mov word [STATE_1836_W2], cx
    mov word [STATE_175B_W2], 7
    jmp short .branch_a84d
.branch_a87e:
    mov word [STATE_182E_W2], 0
.branch_a887:
    cmp byte [STATE_9AD25_W4], 0
    jbe short .branch_a8b9
    cmp byte [STATE_9AD99_W4], 0
    jbe short .branch_a8b9
    cmp byte [STATE_9ADB4_W4], 0
    jbe short .branch_a8b9
    cmp byte [STATE_9AD1A_W4], 0
    jbe short .branch_a8b9
    mov word [STATE_175B_W2], 1
    jmp near .branch_a915
.branch_a8b9:
    cmp byte [STATE_9AD25_W4], 0
    jbe short .branch_a8e8
    cmp byte [STATE_9AD99_W4], 0
    jbe short .branch_a8e8
    cmp byte [STATE_9ADB4_W4], 0
    jbe short .branch_a8e8
    cmp byte [STATE_9AD2C_W4], 0
    jbe short .branch_a8e8
    mov word [STATE_175B_W2], 2
    jmp short .branch_a915
.branch_a8e8:
    cmp byte [STATE_9AD25_W4], 0
    jbe short .branch_a915
    cmp byte [STATE_9AD99_W4], 0
    jbe short .branch_a915
    cmp byte [STATE_9ADB4_W4], 0
    jbe short .branch_a915
    cmp byte [STATE_9AD2A_W4], 0
    jbe short .branch_a915
    mov word [STATE_175B_W2], 3
.branch_a915:
    cmp byte [STATE_9AD36_W4], 0
    jbe short .branch_a959
    cmp byte [STATE_9ADC3_W4], 0
    jbe short .branch_a959
    cmp byte [STATE_9AD0F_W4], 0
    jbe short .branch_a959
    cmp byte [STATE_9AD12_W4], 0
    jbe short .branch_a959
    cmp byte [STATE_9AD2D_W4], 0
    jbe short .branch_a959
    movsx eax, di
    cmp word [nosplit eax*2 + STATE_87E0_W2], 0
    jle short .branch_a959
    mov word [STATE_182A_W2], 1
.branch_a959:
    cmp byte [STATE_9AD36_W4], 0
    jbe short .branch_a988
    cmp byte [STATE_9AD41_W4], 0
    jbe short .branch_a988
    cmp byte [STATE_9AD53_W4], 0
    jbe short .branch_a988
    cmp byte [STATE_9AD54_W4], 0
    jbe short .branch_a988
    movsx eax, di
    add byte [nosplit eax*2 + STATE_8A67_W2], 0x10
.branch_a988:
    cmp byte [STATE_9AD16_W4], 0
    jbe short .branch_a9c5
    dec word [STATE_1682_W2]
    cmp word [STATE_1682_W2], 0
    jge short .branch_a9ab
    mov word [STATE_1682_W2], 0
.branch_a9ab:
    movsx eax, word [STATE_1682_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    call FUNCTION_23F94
    mov byte [STATE_9AD16_W4], 0
.branch_a9c5:
    cmp byte [STATE_9AD17_W4], 0
    jbe short .branch_aa02
    inc word [STATE_1682_W2]
    cmp word [STATE_1682_W2], 9
    jle short .branch_a9e8
    mov word [STATE_1682_W2], 9
.branch_a9e8:
    movsx eax, word [STATE_1682_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    call FUNCTION_23F94
    mov byte [STATE_9AD17_W4], 0
.branch_aa02:
    cmp byte [STATE_9AD2F_W4], 0
    jbe short .branch_aa3f
    dec word [STATE_1680_W2]
    cmp word [STATE_1680_W2], 0
    jge short .branch_aa25
    mov word [STATE_1680_W2], 0
.branch_aa25:
    movsx eax, word [STATE_1680_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    call FUNCTION_246EC
    mov byte [STATE_9AD2F_W4], 0
.branch_aa3f:
    cmp byte [STATE_9AD30_W4], 0
    jbe short .branch_aa7c
    inc word [STATE_1680_W2]
    cmp word [STATE_1680_W2], 9
    jle short .branch_aa62
    mov word [STATE_1680_W2], 9
.branch_aa62:
    movsx eax, word [STATE_1680_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    call FUNCTION_246EC
    mov byte [STATE_9AD30_W4], 0
.branch_aa7c:
    cmp byte [STATE_9ACFD_W4], 0
    jbe short .branch_aaad
    mov eax, dword [STATE_8808_W2]
    mov dword [STATE_87C0_W2], eax
    mov word [STATE_176F_W2], 1
    mov word [STATE_1771_W2], 0
    mov byte [STATE_9ACFD_W4], 0
    jmp near .branch_9627
.branch_aaad:
    cmp byte [STATE_9AD38_W4], 0
    jbe short .branch_aad4
    mov word [STATE_176F_W2], 8
    mov word [STATE_1771_W2], 1
    mov byte [STATE_9AD38_W4], 0
    jmp near .branch_9627
.branch_aad4:
    cmp byte [STATE_9AD39_W4], 0
    jbe short .branch_aafb
    mov word [STATE_176F_W2], 4
    mov word [STATE_1771_W2], 2
    mov byte [STATE_9AD39_W4], 0
    jmp near .branch_9627
.branch_aafb:
    cmp byte [STATE_9AD3A_W4], 0
    jbe short .branch_ab22
    mov word [STATE_176F_W2], 6
    mov word [STATE_1771_W2], 3
    mov byte [STATE_9AD3A_W4], 0
    jmp near .branch_9627
.branch_ab22:
    cmp byte [STATE_9AD40_W4], 0
    jbe near .branch_9627
    mov word [STATE_176F_W2], 8
    mov word [STATE_1771_W2], 4
    mov byte [STATE_9AD40_W4], 0
    jmp near .branch_9627
.branch_ab4d:
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    movsx eax, word [STATE_1838_W2]
    mov edx, dword [eax*4 + STATE_493C_W2]
    sub edx, ebx
    imul edx, edx
    mov eax, dword [eax*4 + STATE_494C_W2]
    sub eax, ecx
    imul eax, eax
    add edx, eax
    cmp edx, strict dword 0x200000
    jge short .branch_ab84
    mov eax, 0xff
    pop ecx
    pop ebx
    ret
.branch_ab84:
    sar edx, 0x15
    lea ebx, [edx + 4]
    mov eax, 0x3ff
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    mov si, word [STATE_EC5BA_W4]
.branch_aba4:
    movsx ecx, si
    cmp ecx, -1
    je near .branch_9a66
    mov ebx, ecx
    movsx eax, word [nosplit ecx*2 + STATE_872C_W2]
    xor edx, edx
    call FUNCTION_1A6C3
    mov word [nosplit ecx*2 + STATE_8718_W2], ax
    movsx ecx, ax
    mov eax, ecx
    shl eax, 2
    add eax, ecx
    mov ecx, dword [ebx*4 + STATE_493C_W2]
    mov dword [eax*8 + STATE_9ADFC_W4], ecx
    mov ecx, dword [ebx*4 + STATE_494C_W2]
    mov dword [eax*8 + STATE_9AE00_W4], ecx
    mov edx, dword [ebx*4 + STATE_495C_W2]
    add edx, strict dword 0x2000
    mov dword [eax*8 + STATE_9AE04_W4], edx
    mov byte [eax*8 + STATE_9AE08_W4], 1
    mov word [eax*8 + STATE_9AE0C_W4], 0xf9
    mov byte [eax*8 + STATE_9AE09_W4], 0
    mov byte [eax*8 + STATE_9AE0A_W4], 0x40
    mov byte [eax*8 + STATE_9AE0B_W4], 0x40
    mov dx, word [nosplit ebx*2 + STATE_8710_W2]
    mov word [eax*8 + STATE_9AE0E_W4], dx
    mov word [eax*8 + STATE_9AE10_W4], 0
    mov word [eax*8 + STATE_9AE12_W4], 0
    mov word [eax*8 + STATE_9AE14_W4], 0
    add esi, strict dword 0x1000
    mov word [eax*8 + STATE_9AE16_W4], si
    mov dword [eax*8 + STATE_9AE1C_W4], 0
    mov si, word [nosplit ebx*2 + STATE_826BC_W4]
    jmp near .branch_aba4
.branch_ac81:
    push ebx
    push ecx
    push edx
    push esi
    call FUNCTION_1503B
    movsx eax, word [STATE_1838_W2]
    add eax, eax
    cmp word [eax + STATE_8714_W2], strict word 0x140
    jle short .branch_acae
    xor ebx, ebx
    xor edx, edx
    mov esi, 0x13f
    mov ecx, 0xc7
    jmp short .branch_acea
.branch_acae:
    movsx edx, word [eax + STATE_8714_W2]
    mov ebx, edx
    sar ebx, 1
    mov eax, 0xa0
    sub eax, ebx
    mov ebx, eax
    lea esi, [eax + edx - 1]
    imul edx, edx, 0xc8
    mov ecx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    sar edx, 1
    mov ecx, 0x64
    sub ecx, edx
    mov edx, ecx
    add eax, ecx
    lea ecx, [eax - 1]
.branch_acea:
    mov eax, ebx
    mov ebx, esi
    call FUNCTION_20A72
    movsx eax, word [STATE_1838_W2]
    cmp word [nosplit eax*2 + STATE_8714_W2], strict word 0x140
    jge short .branch_ad24
    push strict dword 0xc7
    push strict dword 0x13f
    push 0
    push 0
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18DDE
.branch_ad24:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_ad29:
    push ebx
    push ecx
    push esi
    sub esp, 4
    mov ecx, eax
    mov ebx, edx
    cmp word [STATE_167C_W2], 0
    je near .branch_adde
    movsx edx, word [STATE_1838_W2]
    movsx eax, word [nosplit edx*2 + STATE_8710_W2]
    mov dword [esp], eax
    mov eax, ebx
    shl ebx, 2
    add ebx, eax
    mov eax, edx
    mov esi, dword [ebx*8 + STATE_9AE00_W4]
    sub esi, dword [edx*4 + STATE_494C_W2]
    mov edx, dword [ebx*8 + STATE_9ADFC_W4]
    sub edx, dword [eax*4 + STATE_493C_W2]
    mov eax, edx
    mov edx, esi
    call FUNCTION_17140
    lea esi, [eax + 0x800]
    sub esi, dword [esp]
    and esi, strict dword 0x7ff
    movsx eax, word [STATE_1838_W2]
    mov edx, dword [eax*4 + STATE_493C_W2]
    sub edx, dword [ebx*8 + STATE_9ADFC_W4]
    imul edx, edx
    mov eax, dword [eax*4 + STATE_494C_W2]
    sub eax, dword [ebx*8 + STATE_9AE00_W4]
    imul eax, eax
    add edx, eax
    cmp edx, strict dword 0xc80000
    jle short .branch_adcb
    sar edx, 0x13
    add edx, 0x64
    jmp short .branch_adce
.branch_adcb:
    sar edx, 0x11
.branch_adce:
    mov ebx, edx
    sar ebx, 1
    mov edx, esi
    sar edx, 6
    mov eax, ecx
    call FUNCTION_58A
.branch_adde:
    add esp, 4
    pop esi
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
; Symbolic code-pointer dispatch table
    dd CODE_D45B_W2
    dd CODE_D45B_W2
    dd CODE_D45B_W2
    dd CODE_D464_W2
    dd CODE_D46D_W2
    dd CODE_D476_W2
    dd CODE_D47F_W2
    dd CODE_D488_W2
    dd CODE_D4B0_W2
    dd CODE_D4B0_W2
    dd CODE_D4B0_W2
    dd CODE_D4B9_W2
    dd CODE_D4C2_W2
    dd CODE_D4CB_W2
    push ebx
    push ecx
    push edx
    push esi
    sub esp, 0x54
    mov word [esp + 0x3c], 0
    mov word [esp + 0x40], 0
    mov word [esp + 0x50], 5
    mov word [esp + 0x4c], 3
    mov word [esp + 0x44], 0
    mov word [esp + 0x48], 0
    mov eax, STATE_5E4_W2
    mov edx, STATE_5E1_W2
    call FUNCTION_250A2
    mov esi, eax
    test eax, eax
    jne short .branch_aea1
    call FUNCTION_1A129
    call FUNCTION_15DBB
    call FUNCTION_22012
    cmp dword [STATE_16B4_W2], 0
    je short .branch_ae83
    call FUNCTION_22BE6
.branch_ae83:
    mov eax, 3
    int 0x10
    push strict dword STATE_5EB_W2
    call FUNCTION_239BE
    add esp, 4
    mov eax, 1
    jmp near FUNCTION_239E3
.branch_aea1:
    mov eax, esp
    mov edx, 1
    mov ebx, 0x3a
    mov ecx, esi
    call FUNCTION_23862
    lea eax, [esp + 0x50]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_23862
    mov al, byte [esp + 0x50]
    mov byte [STATE_EC563_W4], al
    lea eax, [esp + 0x4c]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_23862
    mov al, byte [esp + 0x4c]
    mov byte [STATE_EC55E_W4], al
    lea eax, [esp + 0x3c]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_23862
    mov al, byte [esp + 0x3c]
    mov byte [STATE_EC561_W4], al
    lea eax, [esp + 0x48]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_23862
    mov al, byte [esp + 0x48]
    mov byte [STATE_EC55F_W4], al
    lea eax, [esp + 0x44]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_23862
    mov al, byte [esp + 0x44]
    mov byte [STATE_EC560_W4], al
    lea eax, [esp + 0x40]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_23862
    mov al, byte [esp + 0x40]
    mov byte [STATE_EC562_W4], al
    mov eax, esi
    call FUNCTION_25284
    cmp byte [STATE_EC55F_W4], 7
    ja short .branch_afbd
    movzx esi, byte [STATE_EC55F_W4]
    jmp dword cs:[esi*4 + CODE_D2BC_W2]
.branch_af87:
    mov byte [STATE_EC55F_W4], 0
    jmp short .branch_afc4
.branch_af90:
    mov byte [STATE_EC55F_W4], 1
    jmp short .branch_afc4
.branch_af99:
    mov byte [STATE_EC55F_W4], 2
    jmp short .branch_afc4
.branch_afa2:
    mov byte [STATE_EC55F_W4], 3
    jmp short .branch_afc4
.branch_afab:
    mov byte [STATE_EC55F_W4], 4
    jmp short .branch_afc4
.branch_afb4:
    mov byte [STATE_EC55F_W4], 5
    jmp short .branch_afc4
.branch_afbd:
    mov byte [STATE_EC55F_W4], 8
.branch_afc4:
    cmp byte [STATE_EC560_W4], 5
    ja short .branch_b000
    movzx esi, byte [STATE_EC560_W4]
    jmp dword cs:[esi*4 + CODE_D2DC_W2]
.branch_afdc:
    mov byte [STATE_EC560_W4], 0
    jmp short .branch_b007
.branch_afe5:
    mov byte [STATE_EC560_W4], 1
    jmp short .branch_b007
.branch_afee:
    mov byte [STATE_EC560_W4], 5
    jmp short .branch_b007
.branch_aff7:
    mov byte [STATE_EC560_W4], 6
    jmp short .branch_b007
.branch_b000:
    mov byte [STATE_EC560_W4], 8
.branch_b007:
    add esp, 0x54
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b00f:
    push ebx
    push ecx
    push edx
    push esi
    movsx esi, ax
    add esi, esi
    cmp word [esi + STATE_87F0_W2], 6
    jg short .branch_b060
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x280
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    movsx eax, word [esi + STATE_87DC_W2]
    neg eax
    xor edx, edx
    mov ebx, 0x282
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    movsx esi, word [esi + STATE_87F0_W2]
    movsx eax, word [nosplit esi*2 + STATE_16F7_W2]
    jmp short .branch_b094
.branch_b060:
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x281
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    movsx eax, word [esi + STATE_87DC_W2]
    neg eax
    xor edx, edx
    mov ebx, 0x282
    xor ecx, ecx
    call FUNCTION_189FA
    push 2
    movsx eax, word [esi + STATE_87E0_W2]
.branch_b094:
    add eax, strict dword 0xa0
    xor edx, edx
    mov ebx, 0x282
    xor ecx, ecx
    call FUNCTION_189FA
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b0ac:
    push ebx
    push ecx
    push edx
    push esi
    mov esi, eax
    cmp byte [STATE_176C_W2], 0
    je near .branch_c99b
    cwde
    movsx eax, word [nosplit eax*2 + STATE_87F0_W2]
    mov ax, word [nosplit eax*2 + STATE_1719_W2]
    cmp ax, strict word 0x460
    jb near .branch_b170
    jbe near .branch_bdf3
    cmp ax, strict word 0x492
    jb short .branch_b136
    jbe near .branch_c022
    cmp ax, strict word 0x4b5
    jb short .branch_b117
    jbe near .branch_c4a8
    cmp ax, strict word 0x4c0
    jb near .branch_cecc
    jbe near .branch_c603
    cmp ax, strict word 0x4dc
    je near .branch_c761
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b117:
    cmp ax, strict word 0x49f
    jb near .branch_cecc
    jbe near .branch_c1a0
    cmp ax, strict word 0x4aa
    je near .branch_c329
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b136:
    cmp ax, strict word 0x474
    jb short .branch_b161
    jbe near .branch_bbf4
    cmp ax, strict word 0x47e
    jb near .branch_cecc
    jbe near .branch_badf
    cmp ax, strict word 0x488
    je near .branch_b9ca
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b161:
    cmp ax, strict word 0x46a
    je near .branch_bd0b
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b170:
    cmp ax, strict word 0x42e
    jb short .branch_b1b2
    jbe near .branch_b80d
    cmp ax, strict word 0x442
    jb short .branch_b1a3
    jbe short .branch_b1ec
    cmp ax, strict word 0x44c
    jb near .branch_cecc
    jbe near .branch_b32b
    cmp ax, strict word 0x456
    je near .branch_bf0d
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b1a3:
    cmp ax, strict word 0x438
    je near .branch_b8e0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b1b2:
    cmp ax, strict word 0x410
    jb short .branch_b1dd
    jbe near .branch_b555
    cmp ax, strict word 0x41a
    jb near .branch_cecc
    jbe near .branch_b616
    cmp ax, strict word 0x424
    je near .branch_b71c
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b1dd:
    cmp ax, strict word 0x406
    je near .branch_b445
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b1ec:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b2fd
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_b21f
    push 2
    xor ecx, ecx
    mov ebx, 0x448
    mov edx, 0x9e
    jmp near .branch_bc48
.branch_b21f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_b240
    push 2
    xor ecx, ecx
    mov ebx, 0x447
    mov edx, 0x81
    jmp near .branch_bc48
.branch_b240:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_b261
    push 2
    xor ecx, ecx
    mov ebx, 0x446
    mov edx, 0x5f
    jmp near .branch_bc48
.branch_b261:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b287
    push 2
    xor ecx, ecx
    mov ebx, 0x445
    mov edx, 0x4d
.branch_b27d:
    mov eax, 0x31
    jmp near .branch_cec7
.branch_b287:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b2ad
    push 2
    xor ecx, ecx
    mov ebx, 0x444
    mov edx, 0x50
    mov eax, 0x9b
    jmp near .branch_cec7
.branch_b2ad:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b2d3
    push 2
    xor ecx, ecx
    mov ebx, 0x443
    mov edx, 0x1c
    mov eax, 0xd4
    jmp near .branch_cec7
.branch_b2d3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x442
    mov edx, 0x3c
.branch_b2f3:
    mov eax, 0x86
    jmp near .branch_cec7
.branch_b2fd:
    push 2
    xor ecx, ecx
    mov ebx, 0x442
    movsx eax, si
    mov edx, 0x3c
.branch_b30e:
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x86
.branch_b31d:
    add esi, dword [eax*4 + STATE_6A6C_W2]
    mov eax, esi
    jmp near .branch_cec7
.branch_b32b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b420
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_b363
    push 2
    xor ecx, ecx
    mov ebx, 0x451
    mov edx, 0x84
    mov eax, 0x9e
    jmp near .branch_cec7
.branch_b363:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_b389
    push 2
    xor ecx, ecx
    mov ebx, 0x450
    mov edx, 0xa5
    mov eax, 0xf7
    jmp near .branch_cec7
.branch_b389:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b3af
    push 2
    xor ecx, ecx
    mov ebx, 0x44f
    mov edx, 0x88
    mov eax, 0x7b
    jmp near .branch_cec7
.branch_b3af:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b3d5
    push 2
    xor ecx, ecx
    mov ebx, 0x44e
    mov edx, 0x81
    mov eax, 0x53
    jmp near .branch_cec7
.branch_b3d5:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b3f6
    push 2
    xor ecx, ecx
    mov ebx, 0x44d
    mov edx, 0x7c
    jmp near .branch_bc48
.branch_b3f6:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x44c
    mov edx, 0x2f
    mov eax, 0x29
    jmp near .branch_cec7
.branch_b420:
    push 2
    xor ecx, ecx
    mov ebx, 0x44c
    movsx eax, si
    mov edx, 0x2f
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x29
    jmp near .branch_b31d
.branch_b445:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b530
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_b478
    push 2
    xor ecx, ecx
    mov ebx, 0x40b
    mov edx, 0x80
    jmp near .branch_bc48
.branch_b478:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_b499
    push 2
    xor ecx, ecx
    mov ebx, 0x40a
    mov edx, 0x55
    jmp near .branch_bc48
.branch_b499:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b4ba
    push 2
    xor ecx, ecx
    mov ebx, 0x409
    mov edx, 0x3c
    jmp near .branch_b27d
.branch_b4ba:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b4e0
    push 2
    xor ecx, ecx
    mov ebx, 0x408
    mov edx, 0x41
.branch_b4d6:
    mov eax, 0x98
    jmp near .branch_cec7
.branch_b4e0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b506
    push 2
    xor ecx, ecx
    mov ebx, 0x407
.branch_b4f7:
    mov edx, 0x25
    mov eax, 0xfc
    jmp near .branch_cec7
.branch_b506:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x406
    mov edx, 0x6b
    mov eax, 0xbe
    jmp near .branch_cec7
.branch_b530:
    push 2
    xor ecx, ecx
    mov ebx, 0x406
    movsx eax, si
    mov edx, 0x6b
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0xbe
    jmp near .branch_b31d
.branch_b555:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b5f1
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b58d
    push 2
    xor ecx, ecx
    mov ebx, 0x413
.branch_b57e:
    mov edx, 0x41
.branch_b583:
    mov eax, 0x2e
    jmp near .branch_cec7
.branch_b58d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b5b3
    push 2
    xor ecx, ecx
    mov ebx, 0x412
    mov edx, 0x36
    mov eax, 0x17
    jmp near .branch_cec7
.branch_b5b3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b5d4
    push 2
    xor ecx, ecx
    mov ebx, 0x411
    mov edx, 0x31
    jmp near .branch_bc48
.branch_b5d4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x410
    jmp short .branch_b57e
.branch_b5f1:
    push 2
    xor ecx, ecx
    mov ebx, 0x410
    movsx eax, si
    mov edx, 0x41
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x2e
    jmp near .branch_b31d
.branch_b616:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b6f7
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_b649
    push 2
    xor ecx, ecx
    mov ebx, 0x41f
    mov edx, 0x8c
    jmp near .branch_bc48
.branch_b649:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_b66a
    push 2
    xor ecx, ecx
    mov ebx, 0x41e
    mov edx, 0x60
    jmp near .branch_bc48
.branch_b66a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b690
    push 2
    xor ecx, ecx
    mov ebx, 0x41d
    mov edx, 0x48
    mov eax, 0x3c
    jmp near .branch_cec7
.branch_b690:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b6b1
    push 2
    xor ecx, ecx
    mov ebx, 0x41c
    mov edx, 0x4b
    jmp near .branch_b4d6
.branch_b6b1:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b6cd
    push 2
    xor ecx, ecx
    mov ebx, 0x41b
    jmp near .branch_b4f7
.branch_b6cd:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x41a
    mov edx, 0x6c
    mov eax, 0xa7
    jmp near .branch_cec7
.branch_b6f7:
    push 2
    xor ecx, ecx
    mov ebx, 0x41a
    movsx eax, si
    mov edx, 0x6c
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0xa7
    jmp near .branch_b31d
.branch_b71c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b7e6
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_b754
    push 2
    xor ecx, ecx
    mov ebx, 0x428
    mov edx, 0x84
    mov eax, 0xf0
    jmp near .branch_cec7
.branch_b754:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b77a
    push 2
    xor ecx, ecx
    mov ebx, 0x427
    mov edx, 0x6f
    mov eax, 0xa8
    jmp near .branch_cec7
.branch_b77a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b7a0
    push 2
    xor ecx, ecx
    mov ebx, 0x426
    mov edx, 0x66
    mov eax, 0x67
    jmp near .branch_cec7
.branch_b7a0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b7c1
    push 2
    xor ecx, ecx
    mov ebx, 0x425
    mov edx, 0x6c
    jmp near .branch_bc48
.branch_b7c1:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x424
.branch_b7dc:
    mov edx, 0x85
    jmp near .branch_bc48
.branch_b7e6:
    push 2
    xor ecx, ecx
    mov ebx, 0x424
    movsx eax, si
    mov edx, 0x85
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov eax, dword [eax*4 + STATE_6A6C_W2]
    jmp near .branch_cec7
.branch_b80d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b8bb
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b845
    push 2
    xor ecx, ecx
    mov ebx, 0x431
    mov edx, 0x70
    mov eax, 0x8f
    jmp near .branch_cec7
.branch_b845:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b86b
    push 2
    xor ecx, ecx
    mov ebx, 0x430
    mov edx, 0x76
    mov eax, 0x95
    jmp near .branch_cec7
.branch_b86b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b891
    push 2
    xor ecx, ecx
    mov ebx, 0x42f
    mov edx, 0x87
    mov eax, 0xc0
    jmp near .branch_cec7
.branch_b891:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x42e
    mov edx, 0x84
    mov eax, 0xca
    jmp near .branch_cec7
.branch_b8bb:
    push 2
    xor ecx, ecx
    mov ebx, 0x42e
    movsx eax, si
    mov edx, 0x84
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0xca
    jmp near .branch_b31d
.branch_b8e0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_b9a5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_b90e
    push 2
    xor ecx, ecx
    mov ebx, 0x43c
    jmp near .branch_b7dc
.branch_b90e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_b92f
    push 2
    xor ecx, ecx
    mov ebx, 0x43b
    mov edx, 0x6d
    jmp near .branch_bc48
.branch_b92f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_b955
    push 2
    xor ecx, ecx
    mov ebx, 0x43a
    mov edx, 0x6c
    mov eax, 0x22
    jmp near .branch_cec7
.branch_b955:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_b97b
    push 2
    xor ecx, ecx
    mov ebx, 0x439
    mov edx, 0x69
.branch_b971:
    mov eax, 0x4e
    jmp near .branch_cec7
.branch_b97b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x438
    mov edx, 0x30
    mov eax, 0xad
    jmp near .branch_cec7
.branch_b9a5:
    push 2
    xor ecx, ecx
    mov ebx, 0x438
    movsx eax, si
    mov edx, 0x30
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0xad
    jmp near .branch_b31d
.branch_b9ca:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_baba
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_ba02
    push 2
    xor ecx, ecx
    mov ebx, 0x48d
    mov edx, 0x9b
    mov eax, 0xf3
    jmp near .branch_cec7
.branch_ba02:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_ba23
    push 2
    xor ecx, ecx
    mov ebx, 0x48c
    mov edx, 0xb4
    jmp near .branch_bc48
.branch_ba23:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_ba49
    push 2
    xor ecx, ecx
    mov ebx, 0x48b
    mov edx, 0x96
    mov eax, 0x1c
    jmp near .branch_cec7
.branch_ba49:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_ba6a
    push 2
    xor ecx, ecx
    mov ebx, 0x48a
    mov edx, 0x7d
    jmp near .branch_b583
.branch_ba6a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_ba90
    push 2
    xor ecx, ecx
    mov ebx, 0x489
    mov edx, 0x65
    mov eax, 0x6d
    jmp near .branch_cec7
.branch_ba90:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x488
    mov edx, 0x63
    mov eax, 0x92
    jmp near .branch_cec7
.branch_baba:
    push 2
    xor ecx, ecx
    mov ebx, 0x488
    movsx eax, si
    mov edx, 0x63
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x92
    jmp near .branch_b31d
.branch_badf:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_bbcf
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_bb12
    push 2
    xor ecx, ecx
    mov ebx, 0x483
    mov edx, 0x97
    jmp near .branch_bc48
.branch_bb12:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_bb38
    push 2
    xor ecx, ecx
    mov ebx, 0x482
    mov edx, 0xb1
    mov eax, 0x10f
    jmp near .branch_cec7
.branch_bb38:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_bb5e
    push 2
    xor ecx, ecx
    mov ebx, 0x481
    mov edx, 0x96
    mov eax, 0xd7
    jmp near .branch_cec7
.branch_bb5e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_bb84
    push 2
    xor ecx, ecx
    mov ebx, 0x480
    mov edx, 0x7d
    mov eax, 0x9d
    jmp near .branch_cec7
.branch_bb84:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_bba5
    push 2
    xor ecx, ecx
    mov ebx, 0x47f
    mov edx, 0x6a
    jmp near .branch_b971
.branch_bba5:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x47e
    mov edx, 0x53
    mov eax, 6
    jmp near .branch_cec7
.branch_bbcf:
    push 2
    xor ecx, ecx
    mov ebx, 0x47e
    movsx eax, si
    mov edx, 0x53
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 6
    jmp near .branch_b31d
.branch_bbf4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_bce6
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_bc2c
    push 2
    xor ecx, ecx
    mov ebx, 0x479
    mov edx, 0x7a
    mov eax, 0x107
    jmp near .branch_cec7
.branch_bc2c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_bc4f
    push 2
    xor ecx, ecx
    mov ebx, 0x478
.branch_bc43:
    mov edx, 0xb3
.branch_bc48:
    xor eax, eax
    jmp near .branch_cec7
.branch_bc4f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_bc75
    push 2
    xor ecx, ecx
    mov ebx, 0x477
.branch_bc66:
    mov edx, 0xa1
    mov eax, 4
    jmp near .branch_cec7
.branch_bc75:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_bc9b
    push 2
    xor ecx, ecx
    mov ebx, 0x476
.branch_bc8c:
    mov edx, 0x8b
    mov eax, 0x32
    jmp near .branch_cec7
.branch_bc9b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_bcbc
    push 2
    xor ecx, ecx
    mov ebx, 0x475
    mov edx, 0x60
    jmp near .branch_b971
.branch_bcbc:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x474
    mov edx, 0x39
    mov eax, 0x93
    jmp near .branch_cec7
.branch_bce6:
    push 2
    xor ecx, ecx
    mov ebx, 0x474
    movsx eax, si
    mov edx, 0x39
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x93
    jmp near .branch_b31d
.branch_bd0b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_bddd
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_bd43
    push 2
    xor ecx, ecx
    mov ebx, 0x46f
    mov edx, 0x73
    mov eax, 0xc2
    jmp near .branch_cec7
.branch_bd43:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_bd5f
    push 2
    xor ecx, ecx
    mov ebx, 0x46e
    jmp near .branch_bc43
.branch_bd5f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_bd7b
    push 2
    xor ecx, ecx
    mov ebx, 0x46d
    jmp near .branch_bc66
.branch_bd7b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_bd97
    push 2
    xor ecx, ecx
    mov ebx, 0x46c
    jmp near .branch_bc8c
.branch_bd97:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_bdb8
    push 2
    xor ecx, ecx
    mov ebx, 0x46b
    mov edx, 0x68
    jmp near .branch_b971
.branch_bdb8:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x46a
    mov edx, 0x44
    jmp near .branch_b2f3
.branch_bddd:
    push 2
    xor ecx, ecx
    mov ebx, 0x46a
    movsx eax, si
    mov edx, 0x44
    jmp near .branch_b30e
.branch_bdf3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_bee8
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_be26
    push 2
    xor ecx, ecx
    mov ebx, 0x465
    mov edx, 0x68
    jmp near .branch_bc48
.branch_be26:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_be4c
    push 2
    xor ecx, ecx
    mov ebx, 0x464
    mov edx, 0xb3
    mov eax, 0x111
    jmp near .branch_cec7
.branch_be4c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_be72
    push 2
    xor ecx, ecx
    mov ebx, 0x463
    mov edx, 0xa1
    mov eax, 0xcd
    jmp near .branch_cec7
.branch_be72:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_be98
    push 2
    xor ecx, ecx
    mov ebx, 0x462
    mov edx, 0x8b
    mov eax, 0x85
    jmp near .branch_cec7
.branch_be98:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_bebe
    push 2
    xor ecx, ecx
    mov ebx, 0x461
    mov edx, 0x69
    mov eax, 0x18
    jmp near .branch_cec7
.branch_bebe:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x460
    mov edx, 0x22
    mov eax, 0xc
    jmp near .branch_cec7
.branch_bee8:
    push 2
    xor ecx, ecx
    mov ebx, 0x460
    movsx eax, si
    mov edx, 0x22
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0xc
    jmp near .branch_b31d
.branch_bf0d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_bffd
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_bf45
    push 2
    xor ecx, ecx
    mov ebx, 0x45b
    mov edx, 0x77
    mov eax, 0xb6
    jmp near .branch_cec7
.branch_bf45:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_bf66
    push 2
    xor ecx, ecx
    mov ebx, 0x45a
    mov edx, 0xb0
    jmp near .branch_bc48
.branch_bf66:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_bf8c
    push 2
    xor ecx, ecx
    mov ebx, 0x459
    mov edx, 0x91
    mov eax, 0x23
    jmp near .branch_cec7
.branch_bf8c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_bfb2
    push 2
    xor ecx, ecx
    mov ebx, 0x458
    mov edx, 0x78
    mov eax, 0x38
    jmp near .branch_cec7
.branch_bfb2:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_bfd3
    push 2
    xor ecx, ecx
    mov ebx, 0x457
    mov edx, 0x59
    jmp near .branch_b971
.branch_bfd3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0
    jne near .branch_cecc
    push 2
    xor ecx, ecx
    mov ebx, 0x456
    mov edx, 0x40
    mov eax, 0x58
    jmp near .branch_cec7
.branch_bffd:
    push 2
    xor ecx, ecx
    mov ebx, 0x456
    movsx eax, si
    mov edx, 0x40
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x58
    jmp near .branch_b31d
.branch_c022:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_c17b
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_c069
    push 2
    xor ecx, ecx
    mov ebx, 0x49a
    mov edx, 0x5e
    mov eax, 0x65
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x32
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c069:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_c09e
    push 2
    xor ecx, ecx
    mov ebx, 0x499
    mov edx, 0x62
    mov eax, 0x68
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x2b
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c09e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_c0d3
    push 2
    xor ecx, ecx
    mov ebx, 0x498
    mov edx, 0x7b
    mov eax, 0x8a
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x19
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c0d3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_c108
    push 2
    xor ecx, ecx
    mov ebx, 0x497
    mov edx, 0x84
    mov eax, 0xb1
.branch_c0f4:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x14
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c108:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_c12e
    push 2
    xor ecx, ecx
    mov ebx, 0x496
    mov edx, 0x84
    mov eax, 0xf1
    jmp near .branch_c283
.branch_c12e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_c154
    push 2
    xor ecx, ecx
    mov ebx, 0x495
    mov edx, 0x87
    mov eax, 0x8b
    jmp near .branch_c6fb
.branch_c154:
    push 2
    xor ecx, ecx
    mov ebx, 0x492
    mov edx, 0x7b
    mov eax, 0x74
.branch_c167:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xec
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c17b:
    push 2
    xor ecx, ecx
    mov ebx, 0x492
    movsx eax, si
    mov edx, 0x7b
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x74
    jmp near .branch_b31d
.branch_c1a0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_c2d5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_c1e7
    push 2
    xor ecx, ecx
    mov ebx, 0x4a7
    mov edx, 0x5d
    mov eax, 0x2c
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x20
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c1e7:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_c20d
    push 2
    xor ecx, ecx
    mov ebx, 0x4a6
    mov edx, 0x60
    mov eax, 0x2d
    jmp near .branch_c633
.branch_c20d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_c233
    push 2
    xor ecx, ecx
    mov ebx, 0x4a5
    mov edx, 0x6f
    mov eax, 7
    jmp near .branch_c0f4
.branch_c233:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_c265
    push 2
    xor ecx, ecx
    mov ebx, 0x4a4
    mov edx, 0x7f
    xor eax, eax
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x28
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c265:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_c297
    push 2
    xor ecx, ecx
    mov ebx, 0x4a3
    mov edx, 0x91
.branch_c281:
    xor eax, eax
.branch_c283:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xdc
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c297:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_c2bd
    push 2
    xor ecx, ecx
    mov ebx, 0x4a2
    mov edx, 0x87
    mov eax, 0x1d
    jmp near .branch_c6fb
.branch_c2bd:
    push 2
    xor ecx, ecx
    mov ebx, 0x49f
    mov edx, 0x74
    mov eax, 0x19
    jmp near .branch_c167
.branch_c2d5:
    push 2
    xor ecx, ecx
    movsx eax, word [STATE_1751_W2]
    sub eax, 2
    call FUNCTION_253F2
    lea ebx, [eax + 0x49f]
    movsx eax, si
    mov edx, 0x74
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x19
.branch_c305:
    add esi, dword [eax*4 + STATE_6A6C_W2]
    mov eax, esi
    call FUNCTION_189FA
    mov ax, word [STATE_1751_W2]
    inc eax
    xor ah, ah
    and al, 3
    mov word [STATE_1751_W2], ax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c329:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_c473
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_c370
    push 2
    xor ecx, ecx
    mov ebx, 0x4b2
    mov edx, 0x5e
    mov eax, 0x65
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x23
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c370:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_c396
    push 2
    xor ecx, ecx
    mov ebx, 0x4b1
    mov edx, 0x62
    mov eax, 0x68
    jmp near .branch_c4db
.branch_c396:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_c3cb
    push 2
    xor ecx, ecx
    mov ebx, 0x4b0
    mov edx, 0x74
    mov eax, 0x86
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xa
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c3cb:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_c3f1
    push 2
    xor ecx, ecx
    mov ebx, 0x4af
    mov edx, 0x7f
    mov eax, 0xb3
    jmp near .branch_c0f4
.branch_c3f1:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_c417
    push 2
    xor ecx, ecx
    mov ebx, 0x4ae
.branch_c408:
    mov edx, 0x91
    mov eax, 0xf1
    jmp near .branch_c6c9
.branch_c417:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_c44c
    push 2
    xor ecx, ecx
    mov ebx, 0x4ad
    mov edx, 0x87
    mov eax, 0x8b
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c44c:
    push 2
    xor ecx, ecx
    mov ebx, 0x4aa
    mov edx, 0x76
    mov eax, 0x6f
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe2
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c473:
    push 2
    xor ecx, ecx
    movsx eax, word [STATE_1751_W2]
    sub eax, 2
    call FUNCTION_253F2
    lea ebx, [eax + 0x4aa]
    movsx eax, si
    mov edx, 0x76
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x6f
    jmp near .branch_c305
.branch_c4a8:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_c5ce
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_c4ef
    push 2
    xor ecx, ecx
    mov ebx, 0x4bd
    mov edx, 0x5e
.branch_c4d6:
    mov eax, 0x65
.branch_c4db:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x18
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c4ef:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_c50d
    push 2
    xor ecx, ecx
    mov ebx, 0x4bc
    mov edx, 0x64
    jmp short .branch_c4d6
.branch_c50d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_c530
    push 2
    xor ecx, ecx
    mov ebx, 0x4bb
    mov edx, 0x72
    mov eax, 0x80
    jmp short .branch_c4db
.branch_c530:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_c565
    push 2
    xor ecx, ecx
    mov ebx, 0x4ba
    mov edx, 0x7d
    mov eax, 0x9a
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x1c
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c565:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_c581
    push 2
    xor ecx, ecx
    mov ebx, 0x4b9
    jmp near .branch_c408
.branch_c581:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_c5a7
    push 2
    xor ecx, ecx
    mov ebx, 0x4b8
    mov edx, 0x87
    mov eax, 0xa0
    jmp near .branch_c6fb
.branch_c5a7:
    push 2
    xor ecx, ecx
    mov ebx, 0x4b5
    mov edx, 0x75
    mov eax, 0x65
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xd6
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c5ce:
    push 2
    xor ecx, ecx
    movsx eax, word [STATE_1751_W2]
    sub eax, 2
    call FUNCTION_253F2
    lea ebx, [eax + 0x4b5]
    movsx eax, si
    mov edx, 0x75
    add edx, dword [eax*4 + STATE_6A64_W2]
    movsx eax, si
    mov esi, 0x65
    jmp near .branch_c305
.branch_c603:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_cecc
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 7
    jne short .branch_c647
    push 2
    xor ecx, ecx
    mov ebx, 0x4c7
    mov edx, 0x61
.branch_c631:
    xor eax, eax
.branch_c633:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x40
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c647:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_c679
    push 2
    xor ecx, ecx
    mov ebx, 0x4c6
    mov edx, 0x6c
    xor eax, eax
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x1e
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c679:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_c6ab
    push 2
    xor ecx, ecx
    mov ebx, 0x4c5
.branch_c690:
    mov edx, 0x80
    xor eax, eax
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe4
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c6ab:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_c6dd
    push 2
    xor ecx, ecx
    mov ebx, 0x4c4
    mov edx, 0x82
.branch_c6c7:
    xor eax, eax
.branch_c6c9:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xf4
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c6dd:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_c70f
    push 2
    xor ecx, ecx
    mov ebx, 0x4c3
    mov edx, 0x92
.branch_c6f9:
    xor eax, eax
.branch_c6fb:
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe8
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c70f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_c72d
    push 2
    xor ecx, ecx
    mov ebx, 0x4c2
    mov edx, 0x81
    jmp short .branch_c6f9
.branch_c72d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_c74e
    push 2
    xor ecx, ecx
    mov ebx, 0x4c1
    mov edx, 0x84
    jmp near .branch_c6c7
.branch_c74e:
    push 2
    xor ecx, ecx
    mov ebx, 0x4c0
    mov edx, 0x84
    jmp near .branch_c281
.branch_c761:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_cecc
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0xe
    jne short .branch_c794
    push 2
    xor ecx, ecx
    mov ebx, 0x4ea
    mov edx, 0x59
    jmp near .branch_c631
.branch_c794:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0xd
    jne short .branch_c7b5
    push 2
    xor ecx, ecx
    mov ebx, 0x4e9
    mov edx, 0x60
    jmp near .branch_c631
.branch_c7b5:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0xc
    jne short .branch_c7d6
    push 2
    xor ecx, ecx
    mov ebx, 0x4e8
    mov edx, 0x6f
    jmp near .branch_c631
.branch_c7d6:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0xb
    jne short .branch_c7f7
    push 2
    xor ecx, ecx
    mov ebx, 0x4e7
    mov edx, 0x7a
    jmp near .branch_c631
.branch_c7f7:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 0xa
    jne short .branch_c815
    push 2
    xor ecx, ecx
    mov ebx, 0x4e6
    mov edx, 0x86
    jmp short .branch_c84f
.branch_c815:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 9
    jne short .branch_c833
    push 2
    xor ecx, ecx
    mov ebx, 0x4e5
    mov edx, 0x8e
    jmp short .branch_c84f
.branch_c833:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 8
    jne short .branch_c865
    push 2
    xor ecx, ecx
    mov ebx, 0x4e4
.branch_c84a:
    mov edx, 0x8b
.branch_c84f:
    xor eax, eax
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c865:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 7
    jne short .branch_c883
    push 2
    xor ecx, ecx
    mov ebx, 0x4e3
    mov edx, 0x87
    jmp short .branch_c84f
.branch_c883:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_c89c
    push 2
    xor ecx, ecx
    mov ebx, 0x4e2
    jmp short .branch_c84a
.branch_c89c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_c8ce
    push 2
    xor ecx, ecx
    mov ebx, 0x4e1
    mov edx, 0x8e
    xor eax, eax
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xf5
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c8ce:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_c903
    push 2
    xor ecx, ecx
    mov ebx, 0x4e0
    mov edx, 0x8e
    mov eax, 0x2c
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xee
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c903:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_c938
    push 2
    xor ecx, ecx
    mov ebx, 0x4df
    mov edx, 0x87
    mov eax, 0x52
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xf6
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c938:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_c96a
    push 2
    xor ecx, ecx
    mov ebx, 0x4de
    mov edx, 0x7c
    xor eax, eax
    call FUNCTION_189FA
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xd0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c96a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_c98d
    push 2
    xor ecx, ecx
    mov ebx, 0x4dd
    mov edx, 0x80
    xor eax, eax
    jmp near .branch_c167
.branch_c98d:
    push 2
    xor ecx, ecx
    mov ebx, 0x4dc
    jmp near .branch_c690
.branch_c99b:
    movsx edx, ax
    lea eax, [edx + edx]
    cmp word [eax + STATE_87FC_W2], 0
    je near .branch_ce88
    movsx ebx, word [eax + STATE_87F0_W2]
    mov bx, word [nosplit ebx*2 + STATE_1719_W2]
    cmp bx, strict word 0x4aa
    jb short .branch_c9f8
    jbe near .branch_cb88
    cmp bx, strict word 0x4c0
    jb short .branch_c9e8
    jbe near .branch_cce4
    cmp bx, strict word 0x4dc
    je near .branch_cd8f
    jmp near .branch_ce88
.branch_c9e8:
    cmp bx, strict word 0x4b5
    je near .branch_cc4c
    jmp near .branch_ce88
.branch_c9f8:
    cmp bx, strict word 0x492
    jb near .branch_ce88
    jbe short .branch_ca15
    cmp bx, strict word 0x49f
    je near .branch_cae4
    jmp near .branch_ce88
.branch_ca15:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_ce88
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_ca44
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x32
    jmp near .branch_ce88
.branch_ca44:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_ca61
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x2b
    jmp near .branch_ce88
.branch_ca61:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_ca7e
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x19
    jmp near .branch_ce88
.branch_ca7e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_ca9b
.branch_ca8c:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x14
    jmp near .branch_ce88
.branch_ca9b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_cab8
.branch_caa9:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xdc
    jmp near .branch_ce88
.branch_cab8:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_cad5
.branch_cac6:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe8
    jmp near .branch_ce88
.branch_cad5:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xec
    jmp near .branch_ce88
.branch_cae4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_ce88
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_cb13
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x20
    jmp near .branch_ce88
.branch_cb13:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_cb30
.branch_cb21:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x40
    jmp near .branch_ce88
.branch_cb30:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    je near .branch_ca8c
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_cb5f
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x28
    jmp near .branch_ce88
.branch_cb5f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    je near .branch_caa9
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    je near .branch_cac6
    jmp near .branch_cad5
.branch_cb88:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_ce88
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_cbb7
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x23
    jmp near .branch_ce88
.branch_cbb7:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_cbd4
.branch_cbc5:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x18
    jmp near .branch_ce88
.branch_cbd4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    jne short .branch_cbf1
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xa
    jmp near .branch_ce88
.branch_cbf1:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    je near .branch_ca8c
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    jne short .branch_cc20
.branch_cc11:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xf4
    jmp near .branch_ce88
.branch_cc20:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    jne short .branch_cc3d
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe0
    jmp near .branch_ce88
.branch_cc3d:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe2
    jmp near .branch_ce88
.branch_cc4c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_ce88
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    je near .branch_cbc5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    je near .branch_cbc5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    je near .branch_cbc5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    jne short .branch_ccb1
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x1c
    jmp near .branch_ce88
.branch_ccb1:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    je near .branch_cc11
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    je near .branch_cac6
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xd6
    jmp near .branch_ce88
.branch_cce4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87FC_W2], 0
    je near .branch_ce88
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 7
    je near .branch_cb21
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 6
    jne short .branch_cd25
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0x1e
    jmp near .branch_ce88
.branch_cd25:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 5
    jne short .branch_cd42
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0xe4
    jmp near .branch_ce88
.branch_cd42:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 4
    je near .branch_cc11
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 3
    je near .branch_cac6
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 2
    je near .branch_cac6
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_87F8_W2], 1
    je near .branch_cc11
    jmp near .branch_caa9
.branch_cd8f:
    cmp word [eax + STATE_87FC_W2], 0
    je near .branch_ce88
    cmp word [eax + STATE_87F8_W2], 0xe
    je near .branch_cb21
    cmp word [eax + STATE_87F8_W2], 0xd
    je near .branch_cb21
    cmp word [eax + STATE_87F8_W2], 0xc
    je near .branch_cb21
    cmp word [eax + STATE_87F8_W2], 0xb
    je near .branch_cb21
    cmp word [eax + STATE_87F8_W2], 0xa
    jne short .branch_cdee
.branch_cddf:
    movsx eax, si
    mov byte [eax + STATE_8A90_W2], 0
    jmp near .branch_ce88
.branch_cdee:
    cmp word [eax + STATE_87F8_W2], 9
    je short .branch_cddf
    cmp word [eax + STATE_87F8_W2], 8
    jne short .branch_ce0e
.branch_ce02:
    mov byte [edx + STATE_8A90_W2], 0
    jmp near .branch_ce88
.branch_ce0e:
    cmp word [eax + STATE_87F8_W2], 7
    je short .branch_ce02
    cmp word [eax + STATE_87F8_W2], 6
    je short .branch_ce02
    cmp word [eax + STATE_87F8_W2], 5
    jne short .branch_ce35
    mov byte [edx + STATE_8A90_W2], 0xf5
    jmp short .branch_ce88
.branch_ce35:
    cmp word [eax + STATE_87F8_W2], 4
    jne short .branch_ce48
    mov byte [edx + STATE_8A90_W2], 0xee
    jmp short .branch_ce88
.branch_ce48:
    cmp word [eax + STATE_87F8_W2], 3
    jne short .branch_ce5b
    mov byte [edx + STATE_8A90_W2], 0xf6
    jmp short .branch_ce88
.branch_ce5b:
    cmp word [eax + STATE_87F8_W2], 2
    jne short .branch_ce6e
    mov byte [edx + STATE_8A90_W2], 0xd0
    jmp short .branch_ce88
.branch_ce6e:
    cmp word [eax + STATE_87F8_W2], 1
    jne short .branch_ce81
    mov byte [edx + STATE_8A90_W2], 0xec
    jmp short .branch_ce88
.branch_ce81:
    mov byte [edx + STATE_8A90_W2], 0xe4
.branch_ce88:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_87F0_W2], 0x11
    jl short .branch_ceac
    push 2
    mov eax, 0x9b
    mov edx, 6
    mov ebx, 0x294
    xor ecx, ecx
    jmp short .branch_cec7
.branch_ceac:
    push 2
    movsx ebx, word [eax + STATE_87F0_W2]
    add ebx, strict dword 0x294
    mov eax, 0x9b
    mov edx, 6
    xor ecx, ecx
.branch_cec7:
    call FUNCTION_189FA
.branch_cecc:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_ced1:
    push ecx
    mov ecx, eax
    cmp word [STATE_167E_W2], 0
    je short .branch_cf2b
    cmp ax, word [STATE_1767_W2]
    je short .branch_cf2b
    call FUNCTION_24AC0
    test eax, eax
    jne short .branch_cf2b
    call FUNCTION_2473C
    movsx eax, cx
    shl eax, 2
    cmp dword [eax + STATE_6A7C_W2], 0
    je short .branch_cf0f
    mov eax, dword [eax + STATE_6A7C_W2]
    call FUNCTION_24770
.branch_cf0f:
    movsx eax, word [STATE_1680_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    mov edx, ebx
    call FUNCTION_249F8
    mov word [STATE_1767_W2], cx
.branch_cf2b:
    pop ecx
    ret
.branch_cf2d:
    push edx
    mov edx, eax
    cmp word [STATE_167E_W2], 0
    je short .branch_cf4a
    xor eax, eax
    call FUNCTION_249F8
    mov word [STATE_1767_W2], 0xffff
.branch_cf4a:
    pop edx
    ret
%elif EDITION == 1
%elif EDITION == 2
.branch_0:
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
; Symbolic code-pointer dispatch table
    dd CODE_2741_W2
    dd CODE_2757_W2
    dd CODE_277A_W2
    dd CODE_279D_W2
    dd CODE_27A9_W2
    dd CODE_27C9_W2
    dd CODE_27DF_W2
; Descending word case values, adjacent to the following dispatch table
    dw 2612, 2608, 2356, 2352, 2096, 1844, 1840, 1374
    dw 1369, 1364, 1358, 1354, 1345, 1341, 1335, 1328
    dw 1259, 1225, 1214, 1203, 1192, 1179, 1166, 1156
    dw 1146, 1136, 1126, 1116, 249
; Symbolic code-pointer dispatch table
    dd CODE_35EB_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    dd CODE_35E1_W2
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x18
    mov dword [STATE_EDC14_W4], 0x11
    mov dword [STATE_EDC04_W4], 0
    cmp word [STATE_151D_W2], 6
    je short .branch_100
    cmp dword [STATE_333E_W2], 0
    je short .branch_12a
.branch_100:
    push strict dword STATE_AE34_W2
    push strict dword STATE_AE10_W2
    mov edx, STATE_704C_W2
    mov ebx, STATE_7054_W2
    mov ecx, STATE_705C_W2
    call FUNCTION_148C9
    cmp eax, -1
    jne short .branch_163
    mov eax, 4
    jmp short .branch_159
.branch_12a:
    push strict dword STATE_AE34_W2
    push strict dword STATE_AE10_W2
    movsx eax, word [STATE_151F_W2]
    mov edx, STATE_704C_W2
    mov ebx, STATE_7054_W2
    mov ecx, STATE_705C_W2
    call FUNCTION_2268
    cmp eax, -1
    jne short .branch_163
    mov eax, 1
.branch_159:
    mov edx, STATE_BC_W2
    call .branch_1260
.branch_163:
    call FUNCTION_20A08
    mov dword [esp + 0xc], 0
.branch_170:
    mov edx, dword [esp + 0xc]
    mov eax, dword [STATE_704C_W2]
    mov dword [edx*4 + STATE_704C_W2], eax
    mov eax, dword [STATE_7054_W2]
    mov dword [edx*4 + STATE_7054_W2], eax
    mov eax, dword [STATE_705C_W2]
    mov dword [edx*4 + STATE_705C_W2], eax
    mov eax, edx
    mov bx, word [STATE_AE10_W2]
    mov word [nosplit edx*2 + STATE_AE10_W2], bx
    mov bx, word [STATE_AE34_W2]
    mov word [nosplit edx*2 + STATE_AE34_W2], bx
    mov word [nosplit edx*2 + STATE_AE30_W2], bx
    mov dword [edx*4 + STATE_7874_W2], 0x64
    mov byte [edx + STATE_B18C_W2], 3
    mov dword [edx*4 + STATE_706C_W2], 0x300
    mov word [nosplit edx*2 + STATE_AE2C_W2], 0xffff
    mov byte [edx + STATE_B190_W2], 0
    mov byte [edx + STATE_B18E_W2], 0
    mov word [nosplit edx*2 + STATE_AF04_W2], 0
    mov word [nosplit edx*2 + STATE_AF08_W2], 0
    mov word [nosplit edx*2 + STATE_AEDC_W2], 0
    mov dword [edx*4 + STATE_9164_W2], 0x64
    mov dx, word [STATE_1483_W2]
    mov word [nosplit eax*2 + STATE_AEFC_W2], dx
    mov word [nosplit eax*2 + STATE_AEC4_W2], dx
    mov word [nosplit eax*2 + STATE_AEC0_W2], 6
    mov word [nosplit eax*2 + STATE_AEBC_W2], 0xd
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 2
    jl near .branch_170
    call .branch_ab90
    mov dword [esp + 0xc], 0
.branch_265:
    mov eax, dword [esp + 0xc]
    mov byte [eax + STATE_B1B8_W2], 0
    mov byte [eax + STATE_B1B2_W2], 0
    mov byte [eax + STATE_B1AC_W2], 0
    mov word [nosplit eax*2 + STATE_B168_W2], 0
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 3
    jl short .branch_265
    mov dword [esp + 0xc], 0
.branch_29b:
    mov eax, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_887C_W2], 1
    mov word [nosplit eax*2 + STATE_7074_W2], 1
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x400
    jl short .branch_29b
    mov byte [STATE_EECF9_W4], 0xf
    mov word [STATE_15EE_W2], 0
    mov ax, word [STATE_1483_W2]
    sub eax, 0x12
    cmp ax, strict word 6
    ja near .branch_3be
    movzx eax, ax
    jmp dword cs:[eax*4 + CODE_2454_W2]
.branch_2ef:
    mov dword [STATE_AECC_W2], 9
    mov dword [STATE_AED4_W2], 0x13
    jmp short .branch_33c
.branch_305:
    mov dword [STATE_AECC_W2], 7
    mov dword [STATE_AED4_W2], 0xf
    mov dword [STATE_AED0_W2], 0x15
    jmp near .branch_3dc
.branch_328:
    mov dword [STATE_AECC_W2], 9
.branch_332:
    mov dword [STATE_AED4_W2], 0x12
.branch_33c:
    mov dword [STATE_AED0_W2], 0x12
    jmp near .branch_3dc
.branch_34b:
    mov dword [STATE_AECC_W2], 8
    jmp short .branch_332
.branch_357:
    mov dword [STATE_AECC_W2], 6
    mov dword [STATE_AED4_W2], 0xd
    mov dword [STATE_AED0_W2], 0x11
    jmp short .branch_3dc
.branch_377:
    mov dword [STATE_AECC_W2], 6
    mov dword [STATE_AED4_W2], 0xf
    jmp short .branch_3d2
.branch_38d:
    movzx eax, word [STATE_B194_W2]
    mov dword [STATE_AECC_W2], eax
    movzx edx, word [STATE_B198_W2]
    add edx, eax
    mov dword [STATE_AED4_W2], edx
    movzx eax, word [STATE_B196_W2]
    mov edx, dword [STATE_AECC_W2]
    add eax, edx
    mov dword [STATE_AED0_W2], eax
    jmp short .branch_3dc
.branch_3be:
    mov dword [STATE_AECC_W2], 9
    mov dword [STATE_AED4_W2], 0x12
.branch_3d2:
    mov dword [STATE_AED0_W2], 0x10
.branch_3dc:
    mov dword [esp + 0xc], 0
.branch_3e4:
    mov eax, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_AE44_W2], 0
    mov word [nosplit eax*2 + STATE_AE38_W2], 0
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 6
    jl short .branch_3e4
    mov word [STATE_1531_W2], 0
    mov word [STATE_1533_W2], 1
    mov word [STATE_15EA_W2], 0
    mov word [STATE_151D_W2], 0
    mov dword [STATE_1517_W2], 0
    mov word [STATE_151B_W2], 0
    mov word [STATE_1531_W2], 0
    mov word [STATE_1535_W2], 0
    mov word [STATE_1537_W2], 0
    mov word [STATE_1539_W2], 0
    mov dword [esp + 0xc], 0
.branch_46a:
    mov eax, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_ADF8_W2], 0
    mov word [nosplit eax*2 + STATE_ADE4_W2], 0xffff
    mov word [nosplit eax*2 + STATE_ADE0_W2], 0
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], 2
    jl short .branch_46a
    mov word [STATE_15F0_W2], 0
    mov word [STATE_15F2_W2], 0
    mov word [STATE_15F4_W2], 0
    mov word [STATE_15F6_W2], 0
    mov word [STATE_15F8_W2], 0
    mov word [STATE_B184_W2], 0
    mov word [STATE_B182_W2], 0
    mov word [STATE_B180_W2], 0
    mov word [STATE_B17C_W2], 0
    mov word [STATE_B17A_W2], 0
    mov word [STATE_B178_W2], 0
    mov word [STATE_B176_W2], 0
    mov word [STATE_B174_W2], 0
    mov dword [esp + 0xc], 0
    jmp near .branch_f38
.branch_519:
    cmp byte [STATE_152E_W2], 0
    je near .branch_5b6
    mov eax, dword [esp + 0xc]
    shl eax, 5
    mov dx, word [eax + STATE_C551C_W4]
    cmp dx, strict word 0xfb
    jb short .branch_546
    jbe short .branch_54f
    cmp dx, strict word 0xfe
    je short .branch_55a
    jmp short .branch_56e
.branch_546:
    cmp dx, strict word 0xfa
    je short .branch_565
    jmp short .branch_56e
.branch_54f:
    mov word [eax + STATE_C551C_W4], 0xff
    jmp short .branch_56e
.branch_55a:
    mov word [eax + STATE_C551C_W4], 0xfd
    jmp short .branch_56e
.branch_565:
    mov word [eax + STATE_C551C_W4], 0xfc
.branch_56e:
    mov eax, dword [esp + 0xc]
    shl eax, 5
    mov dx, word [eax + STATE_C5528_W4]
    cmp dx, strict word 0xfb
    jb short .branch_58e
    jbe short .branch_597
    cmp dx, strict word 0xfe
    je short .branch_5a2
    jmp short .branch_5b6
.branch_58e:
    cmp dx, strict word 0xfa
    je short .branch_5ad
    jmp short .branch_5b6
.branch_597:
    mov word [eax + STATE_C5528_W4], 0xff
    jmp short .branch_5b6
.branch_5a2:
    mov word [eax + STATE_C5528_W4], 0xfd
    jmp short .branch_5b6
.branch_5ad:
    mov word [eax + STATE_C5528_W4], 0xfc
.branch_5b6:
    mov ecx, dword [esp + 0xc]
    shl ecx, 5
    mov ebp, dword [ecx + STATE_C552C_W4]
    and ebp, strict dword 0xffff
    cmp ebp, 0xc
    jb short .branch_5f6
    jbe near .branch_69d
    cmp ebp, 0xe
    jb near .branch_94e
    jbe near .branch_b20
    cmp ebp, 0xf
    jbe near .branch_bfa
    cmp ebp, 0x1e
    je short .branch_657
    jmp near .branch_f34
.branch_5f6:
    cmp ebp, 0xa
    jb short .branch_5ff
    jbe short .branch_634
    jmp short .branch_67a
.branch_5ff:
    cmp ebp, 4
    jb near .branch_f34
    cmp ebp, 5
    ja near .branch_f34
    mov dx, word [STATE_B17C_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_6194_W2], bx
    inc edx
    mov word [STATE_B17C_W2], dx
    jmp near .branch_f34
.branch_634:
    mov dx, word [STATE_B184_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_6D74_W2], bx
    inc edx
    mov word [STATE_B184_W2], dx
    jmp near .branch_f34
.branch_657:
    mov dx, word [STATE_B182_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_6D34_W2], bx
    inc edx
    mov word [STATE_B182_W2], dx
    jmp near .branch_f34
.branch_67a:
    mov dx, word [STATE_B180_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_6D14_W2], bx
    inc edx
    mov word [STATE_B180_W2], dx
    jmp near .branch_f34
.branch_69d:
    mov ebp, 0x7fffffff
    mov dword [esp + 8], ebp
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov ax, word [ecx + STATE_C5510_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C5512_W4]
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp short .branch_734
.branch_6d3:
    mov eax, ecx
    shl eax, 5
    cmp ebp, dword [eax + STATE_CD510_W4]
    jle short .branch_6e6
    mov ebp, dword [eax + STATE_CD510_W4]
.branch_6e6:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_6fb
    mov dword [esp + 8], edx
.branch_6fb:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_710
    mov dword [esp + 4], edx
.branch_710:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [esp]
    jle short .branch_723
    mov dword [esp], edx
.branch_723:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CD52C_W4], 3
    jne short .branch_733
    mov edi, ecx
.branch_733:
    inc ecx
.branch_734:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle short .branch_6d3
    mov eax, edi
    shl eax, 5
    cmp ebp, dword [eax + STATE_CD510_W4]
    jne short .branch_75b
    movsx eax, word [STATE_B17A_W2]
    mov word [nosplit eax*2 + STATE_6114_W2], 0xfff0
.branch_75b:
    mov eax, edi
    shl eax, 5
    mov eax, dword [eax + STATE_CD514_W4]
    cmp eax, dword [esp + 8]
    jne short .branch_77d
    movsx eax, word [STATE_B17A_W2]
    mov word [nosplit eax*2 + STATE_60F4_W2], 0xfff0
.branch_77d:
    mov eax, edi
    shl eax, 5
    mov eax, dword [eax + STATE_CD510_W4]
    cmp eax, dword [esp + 4]
    jne short .branch_79f
    movsx eax, word [STATE_B17A_W2]
    mov word [nosplit eax*2 + STATE_6114_W2], 0x10
.branch_79f:
    mov eax, edi
    shl eax, 5
    mov eax, dword [eax + STATE_CD514_W4]
    cmp eax, dword [esp]
    jne short .branch_7c0
    movsx eax, word [STATE_B17A_W2]
    mov word [nosplit eax*2 + STATE_60F4_W2], 0x10
.branch_7c0:
    movsx eax, word [esp + 0x14]
    shl eax, 5
    mov dx, word [eax + STATE_CD524_W4]
    movsx eax, word [STATE_B17A_W2]
    mov dword [eax*4 + STATE_61F4_W2], 0x7fffffff
    mov dword [eax*4 + STATE_6274_W2], 0x7fffffff
    mov dword [eax*4 + STATE_6234_W2], 0x80000000
    mov dword [eax*4 + STATE_62B4_W2], 0x80000000
    movsx eax, dx
    shl eax, 5
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x14], edx
    add dx, word [eax + STATE_C5512_W4]
    mov eax, edx
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp near .branch_8b8
.branch_82b:
    movsx eax, word [STATE_B17A_W2]
    shl eax, 2
    mov edx, ecx
    shl edx, 5
    mov ebx, dword [edx + STATE_CD510_W4]
    cmp ebx, dword [eax + STATE_61F4_W2]
    jge short .branch_84e
    mov dword [eax + STATE_61F4_W2], ebx
.branch_84e:
    mov eax, ecx
    shl eax, 5
    movsx edx, word [STATE_B17A_W2]
    shl edx, 2
    mov ebx, dword [eax + STATE_CD514_W4]
    cmp ebx, dword [edx + STATE_6274_W2]
    jge short .branch_871
    mov dword [edx + STATE_6274_W2], ebx
.branch_871:
    movsx eax, word [STATE_B17A_W2]
    shl eax, 2
    mov edx, ecx
    shl edx, 5
    mov ebx, dword [edx + STATE_CD510_W4]
    cmp ebx, dword [eax + STATE_6234_W2]
    jle short .branch_894
    mov dword [eax + STATE_6234_W2], ebx
.branch_894:
    mov eax, ecx
    shl eax, 5
    movsx edx, word [STATE_B17A_W2]
    shl edx, 2
    mov ebx, dword [eax + STATE_CD514_W4]
    cmp ebx, dword [edx + STATE_62B4_W2]
    jle short .branch_8b7
    mov dword [edx + STATE_62B4_W2], ebx
.branch_8b7:
    inc ecx
.branch_8b8:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle near .branch_82b
    movsx eax, word [STATE_B17A_W2]
    mov ebx, dword [esp + 0xc]
    shl ebx, 5
    movzx edx, word [ebx + STATE_C5510_W4]
    shl edx, 5
    mov ecx, dword [edx + STATE_CD510_W4]
    sub ecx, ebp
    add dword [eax*4 + STATE_61F4_W2], ecx
    mov ecx, dword [edx + STATE_CD514_W4]
    sub ecx, dword [esp + 8]
    add dword [eax*4 + STATE_6274_W2], ecx
    mov ecx, dword [esp + 4]
    sub ecx, dword [edx + STATE_CD510_W4]
    sub dword [eax*4 + STATE_6234_W2], ecx
    mov ecx, dword [esp]
    sub ecx, dword [edx + STATE_CD514_W4]
    sub dword [eax*4 + STATE_62B4_W2], ecx
    mov edx, dword [ebx + STATE_C5524_W4]
    mov dword [eax*4 + STATE_5FB4_W2], edx
    mov dx, word [STATE_B17A_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_6174_W2], bx
    inc edx
    mov word [STATE_B17A_W2], dx
    jmp near .branch_f34
.branch_94e:
    mov ax, word [ecx + STATE_C5510_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C5512_W4]
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp near .branch_b0e
.branch_96f:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CD52C_W4], 4
    jne near .branch_b0d
    movsx ebx, word [eax + STATE_CD518_W4]
    shl ebx, 5
    movsx esi, word [ebx + STATE_CD518_W4]
    shl esi, 5
    movsx edi, word [esi + STATE_CD518_W4]
    shl edi, 5
    movsx edi, word [edi + STATE_CD518_W4]
    shl edi, 5
    mov edx, dword [eax + STATE_CD510_W4]
    cmp edx, dword [edi + STATE_CD510_W4]
    jne short .branch_a22
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [edi + STATE_CD514_W4]
    jne short .branch_a22
    movsx ebp, word [STATE_B178_W2]
    mov edx, ebp
    shl edx, 4
    mov word [edx + STATE_62F4_W2], cx
    mov ax, word [eax + STATE_CD518_W4]
    mov word [edx + STATE_62F6_W2], ax
    mov ax, word [ebx + STATE_CD518_W4]
    mov word [edx + STATE_62F8_W2], ax
    mov ax, word [esi + STATE_CD518_W4]
    mov word [edx + STATE_62FA_W2], ax
    mov word [nosplit ebp*2 + STATE_6034_W2], 0x600
    mov word [nosplit ebp*2 + STATE_6134_W2], 0
    mov word [nosplit ebp*2 + STATE_60B4_W2], 0xffff
    jmp short .branch_a9b
.branch_a22:
    mov edx, ecx
    shl edx, 5
    movsx eax, word [STATE_B178_W2]
    shl eax, 4
    mov dx, word [edx + STATE_CD518_W4]
    mov word [eax + STATE_62F4_W2], dx
    mov word [eax + STATE_62F6_W2], cx
    mov eax, ecx
    call FUNCTION_1BB8D
    mov edx, eax
    movsx eax, word [STATE_B178_W2]
    shl eax, 4
    mov word [eax + STATE_62F8_W2], dx
    movsx eax, dx
    call FUNCTION_1BB8D
    mov edx, eax
    movsx ebx, word [STATE_B178_W2]
    mov eax, ebx
    shl eax, 4
    mov word [eax + STATE_62FA_W2], dx
    mov word [nosplit ebx*2 + STATE_6034_W2], 0x200
    mov word [nosplit ebx*2 + STATE_6134_W2], 0
    mov word [nosplit ebx*2 + STATE_60B4_W2], 1
.branch_a9b:
    xor edi, edi
    movsx ebx, word [STATE_B178_W2]
.branch_aa4:
    mov edx, ebx
    shl edx, 4
    mov eax, edi
    movsx eax, word [nosplit edx + eax*2 + STATE_62F4_W2]
    shl eax, 5
    mov edx, ebx
    shl edx, 5
    mov esi, edi
    shl esi, 2
    add edx, esi
    mov esi, dword [eax + STATE_CD510_W4]
    mov dword [edx + STATE_64F4_W2], esi
    mov eax, dword [eax + STATE_CD514_W4]
    mov dword [edx + STATE_68F4_W2], eax
    inc edi
    cmp edi, 4
    jl short .branch_aa4
    mov eax, dword [esp + 0xc]
    mov word [nosplit ebx*2 + STATE_61B4_W2], ax
    mov ax, word [nosplit ebx*2 + STATE_6134_W2]
    mov word [nosplit ebx*2 + STATE_5FF4_W2], ax
    mov word [nosplit ebx*2 + STATE_6074_W2], 0
    inc word [STATE_B178_W2]
.branch_b0d:
    inc ecx
.branch_b0e:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle near .branch_96f
    jmp near .branch_f34
.branch_b20:
    mov ax, word [ecx + STATE_C5510_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C5512_W4]
    dec eax
    mov dword [esp + 0x10], eax
    xor ebp, ebp
    mov dword [esp + 8], ebp
    movsx ecx, word [esp + 0x14]
    jmp short .branch_b5a
.branch_b44:
    mov eax, ecx
    shl eax, 5
    add ebp, dword [eax + STATE_CD510_W4]
    mov eax, dword [eax + STATE_CD514_W4]
    add dword [esp + 8], eax
    inc ecx
.branch_b5a:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle short .branch_b44
    movsx edx, word [esp + 0x14]
    sub eax, edx
    lea ecx, [eax + 1]
    mov eax, ebp
    mov edx, ebp
    sar edx, 0x1f
    idiv ecx
    movsx ebx, word [STATE_B176_W2]
    mov dword [ebx*4 + STATE_58F4_W2], eax
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov dword [ebx*4 + STATE_5904_W2], eax
    xor edi, edi
    movsx ecx, word [STATE_B176_W2]
.branch_b9f:
    movsx edx, word [esp + 0x14]
    add edx, edi
    shl edx, 5
    mov ebx, ecx
    shl ebx, 2
    sub ebx, ecx
    shl ebx, 4
    mov eax, edi
    shl eax, 2
    add eax, ebx
    mov ebx, dword [edx + STATE_CD510_W4]
    mov dword [eax + STATE_5974_W2], ebx
    mov edx, dword [edx + STATE_CD514_W4]
    mov dword [eax + STATE_5A34_W2], edx
    inc edi
    cmp edi, 0xc
    jl short .branch_b9f
    mov eax, dword [esp + 0xc]
    mov word [nosplit ecx*2 + STATE_5F94_W2], ax
    mov word [nosplit ecx*2 + STATE_58EC_W2], 0
    inc word [STATE_B176_W2]
    jmp near .branch_f34
.branch_bfa:
    movsx edx, word [STATE_B174_W2]
    mov eax, edx
    shl eax, 8
    mov ebx, dword [esp + 0xc]
    mov word [eax + STATE_5B94_W2], bx
    mov dword [edx*4 + STATE_5AF4_W2], 0
    mov ebp, 0x7fffffff
    mov dword [esp + 8], ebp
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov ax, word [ecx + STATE_C5510_W4]
    mov dword [esp + 0x14], eax
    add ax, word [ecx + STATE_C5512_W4]
    dec eax
    mov dword [esp + 0x10], eax
    movsx ecx, word [esp + 0x14]
    jmp short .branch_ca3
.branch_c52:
    mov eax, ecx
    shl eax, 5
    cmp ebp, dword [eax + STATE_CD510_W4]
    jle short .branch_c65
    mov ebp, dword [eax + STATE_CD510_W4]
.branch_c65:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_c7a
    mov dword [esp + 8], edx
.branch_c7a:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_c8f
    mov dword [esp + 4], edx
.branch_c8f:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [esp]
    jle short .branch_ca2
    mov dword [esp], edx
.branch_ca2:
    inc ecx
.branch_ca3:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle short .branch_c52
    movsx ecx, word [esp + 0x14]
    jmp near .branch_d3a
.branch_cb6:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CD52C_W4], 5
    jne near .branch_d39
    cmp ebp, dword [eax + STATE_CD510_W4]
    jge short .branch_d09
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [esp + 8]
    jle short .branch_d09
    mov edx, dword [eax + STATE_CD510_W4]
    cmp edx, dword [esp + 4]
    jge short .branch_d09
    mov edx, dword [eax + STATE_CD514_W4]
    cmp edx, dword [esp]
    jge short .branch_d09
    movsx edx, word [STATE_B174_W2]
    mov eax, dword [eax + STATE_CD510_W4]
    mov dword [edx*4 + STATE_5F9C_W2], eax
    jmp short .branch_d39
.branch_d09:
    mov ebx, ecx
    shl ebx, 5
    movsx edx, word [STATE_B174_W2]
    mov eax, edx
    mov esi, dword [edx*4 + STATE_5AF4_W2]
    shl esi, 2
    shl edx, 5
    add edx, esi
    mov ebx, dword [ebx + STATE_CD510_W4]
    mov dword [edx + STATE_5B14_W2], ebx
    inc dword [eax*4 + STATE_5AF4_W2]
.branch_d39:
    inc ecx
.branch_d3a:
    movsx eax, word [esp + 0x10]
    cmp ecx, eax
    jle near .branch_cb6
    mov ecx, 1
    jmp short .branch_d90
.branch_d4e:
    xor edi, edi
    jmp short .branch_d8b
.branch_d52:
    movsx edx, word [STATE_B174_W2]
    shl edx, 5
    mov eax, ecx
    shl eax, 2
    add eax, edx
    mov ebx, edi
    shl ebx, 2
    add edx, ebx
    mov ebx, dword [eax + STATE_5B14_W2]
    cmp ebx, dword [edx + STATE_5B14_W2]
    jge short .branch_d8a
    mov esi, dword [edx + STATE_5B14_W2]
    mov dword [eax + STATE_5B14_W2], esi
    mov dword [edx + STATE_5B14_W2], ebx
.branch_d8a:
    inc edi
.branch_d8b:
    cmp edi, ecx
    jl short .branch_d52
    inc ecx
.branch_d90:
    movsx eax, word [STATE_B174_W2]
    shl eax, 2
    cmp ecx, dword [eax + STATE_5AF4_W2]
    jl short .branch_d4e
    mov dword [eax + STATE_5B04_W2], 0
    xor ecx, ecx
    jmp short .branch_df1
.branch_db0:
    mov esi, eax
    shl esi, 5
    mov eax, ecx
    mov eax, dword [esi + eax*4 + STATE_5B14_W2]
    sub eax, dword [edx + STATE_5F9C_W2]
    call FUNCTION_252A4
    mov ebx, eax
    mov eax, dword [edx + STATE_5B04_W2]
    shl eax, 2
    mov eax, dword [esi + eax + STATE_5B14_W2]
    sub eax, dword [edx + STATE_5F9C_W2]
    call FUNCTION_252A4
    cmp ebx, eax
    jge short .branch_df0
    mov dword [edx + STATE_5B04_W2], ecx
.branch_df0:
    inc ecx
.branch_df1:
    movsx eax, word [STATE_B174_W2]
    mov edx, eax
    shl edx, 2
    cmp ecx, dword [edx + STATE_5AF4_W2]
    jl short .branch_db0
    mov dword [edx + STATE_5924_W2], ebp
    mov ebx, dword [esp + 8]
    mov dword [edx + STATE_5944_W2], ebx
    mov ebx, dword [esp + 4]
    mov dword [edx + STATE_5934_W2], ebx
    mov ebx, dword [esp]
    mov dword [edx + STATE_5954_W2], ebx
    mov word [nosplit eax*2 + STATE_5FAC_W2], 1
    xor ecx, ecx
    jmp near .branch_f01
.branch_e39:
    cmp ecx, dword [esp + 0xc]
    je near .branch_f00
    mov ebx, ecx
    shl ebx, 5
    mov ax, word [ebx + STATE_C5510_W4]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    movsx edx, word [STATE_B174_W2]
    shl edx, 2
    mov esi, dword [eax + STATE_CD510_W4]
    cmp esi, dword [edx + STATE_5924_W2]
    jle near .branch_f00
    mov esi, dword [eax + STATE_CD514_W4]
    cmp esi, dword [edx + STATE_5944_W2]
    jle near .branch_f00
    mov esi, dword [eax + STATE_CD510_W4]
    cmp esi, dword [edx + STATE_5934_W2]
    jge short .branch_f00
    mov eax, dword [eax + STATE_CD514_W4]
    cmp eax, dword [edx + STATE_5954_W2]
    jge short .branch_f00
    cmp dword [ebx + STATE_C552C_W4], 0x10
    jne short .branch_eb4
    mov dword [ebx + STATE_C552C_W4], 0x11
.branch_eb4:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [esp + 0xc]
    shl edx, 5
    mov ebx, dword [eax + STATE_C5524_W4]
    cmp ebx, dword [edx + STATE_C5524_W4]
    je short .branch_edc
    or byte [eax + STATE_C5514_W4], 0x40
    or byte [eax + STATE_C5520_W4], 0x40
.branch_edc:
    movsx edx, word [STATE_B174_W2]
    mov eax, edx
    movsx ebx, word [nosplit edx*2 + STATE_5FAC_W2]
    shl edx, 8
    mov word [nosplit edx + ebx*2 + STATE_5B94_W2], cx
    inc word [nosplit eax*2 + STATE_5FAC_W2]
.branch_f00:
    inc ecx
.branch_f01:
    movsx eax, word [STATE_EECDA_W4]
    cmp ecx, eax
    jl near .branch_e39
    movsx eax, word [STATE_B174_W2]
    mov dword [eax*4 + STATE_5964_W2], 0x40
    mov dword [eax*4 + STATE_5914_W2], 0x2d0
    inc word [STATE_B174_W2]
.branch_f34:
    inc dword [esp + 0xc]
.branch_f38:
    movsx eax, word [STATE_EECDA_W4]
    cmp eax, dword [esp + 0xc]
    jg near .branch_519
    mov word [STATE_B17E_W2], 0
    mov dword [esp + 0xc], 0
    jmp short .branch_f8e
.branch_f5c:
    mov eax, dword [esp + 0xc]
    shl eax, 5
    cmp dword [eax + STATE_CD52C_W4], 1
    jne short .branch_f8a
    mov dx, word [STATE_B17E_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0xc]
    mov word [nosplit eax*2 + STATE_6CF4_W2], bx
    inc edx
    mov word [STATE_B17E_W2], dx
.branch_f8a:
    inc dword [esp + 0xc]
.branch_f8e:
    movsx eax, word [STATE_EECD8_W4]
    cmp eax, dword [esp + 0xc]
    jg short .branch_f5c
    mov dword [esp + 0xc], 0
.branch_fa3:
    mov eax, dword [esp + 0xc]
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    shl ebx, 3
    cmp word [ebx + STATE_9D52E_W4], 0x20
    jge near .branch_1199
    mov ax, word [ebx + STATE_9D520_W4]
    cmp ax, strict word 0x700
    jb short .branch_ff8
    jbe near .branch_1042
    cmp ax, strict word 0x900
    jb short .branch_fed
    jbe near .branch_1087
    cmp ax, strict word 0xa00
    je near .branch_10a8
    jmp near .branch_10ed
.branch_fed:
    cmp ax, strict word 0x800
    je short .branch_1066
    jmp near .branch_10ed
.branch_ff8:
    cmp ax, strict word 0x582
    jb short .branch_100f
    jbe near .branch_10c9
    cmp ax, strict word 0x600
    je short .branch_101e
    jmp near .branch_10ed
.branch_100f:
    cmp ax, strict word 0xe8
    je near .branch_10c9
    jmp near .branch_10ed
.branch_101e:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1A8DD
    mov dword [ebx + STATE_9D530_W4], 0x18
    inc word [STATE_AE46_W2]
    jmp near .branch_10ed
.branch_1042:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1A8DD
    mov dword [ebx + STATE_9D530_W4], 0x30
    inc word [STATE_AE48_W2]
    jmp near .branch_10ed
.branch_1066:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1A8DD
    mov dword [ebx + STATE_9D530_W4], 0x48
    inc word [STATE_AE4A_W2]
    jmp short .branch_10ed
.branch_1087:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1A8DD
    mov dword [ebx + STATE_9D530_W4], 0xf0
    inc word [STATE_AE4C_W2]
    jmp short .branch_10ed
.branch_10a8:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1A8DD
    mov dword [ebx + STATE_9D530_W4], 0x1e0
    inc word [STATE_AE4E_W2]
    jmp short .branch_10ed
.branch_10c9:
    mov eax, dword [esp + 0xc]
    mov edx, 2
    call FUNCTION_1A8DD
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D530_W4], 0x270f
.branch_10ed:
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x640
    jb short .branch_112e
    jbe short .branch_114a
    cmp ax, strict word 0x800
    jb short .branch_1120
    jbe short .branch_114a
    cmp ax, strict word 0x900
    jb short .branch_115d
    jbe short .branch_114a
    cmp ax, strict word 0xa00
.branch_111c:
    je short .branch_114a
    jmp short .branch_115d
.branch_1120:
    cmp ax, strict word 0x6a4
    jb short .branch_115d
    jbe short .branch_114a
    cmp ax, strict word 0x700
    jmp short .branch_111c
.branch_112e:
    cmp ax, strict word 0xe8
    jb short .branch_1144
    jbe short .branch_114a
    cmp ax, strict word 0x582
    jb short .branch_115d
    jbe short .branch_114a
    cmp ax, strict word 0x600
    jmp short .branch_111c
.branch_1144:
    cmp ax, strict word 0x32
    jne short .branch_115d
.branch_114a:
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    or byte [eax*8 + STATE_9D51C_W4], 1
.branch_115d:
    cmp word [STATE_151D_W2], 6
    jne short .branch_1199
    mov edx, dword [esp + 0xc]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov ax, word [eax*8 + STATE_9D520_W4]
    mov ecx, 0x1e
    mov edi, CODE_2470_W2
    db 0xf2, 0x66, 0xaf ; repne scasw  (original prefix order)
    jmp dword cs:[ecx*4 + CODE_24AA_W2]
.branch_118f:
    movsx eax, word [esp + 0xc]
    call FUNCTION_1A6B9
.branch_1199:
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x400
    jl near .branch_fa3
    mov dword [esp + 0xc], 0
.branch_11b3:
    mov eax, dword [esp + 0xc]
    mov byte [eax + STATE_84FF0_W4], 0xff
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x80
    jl short .branch_11b3
    mov dword [esp + 0xc], 0
.branch_11d4:
    mov eax, dword [esp + 0xc]
    mov byte [eax + STATE_84DF0_W4], 0xff
    inc dword [esp + 0xc]
    cmp dword [esp + 0xc], strict dword 0x80
    jl short .branch_11d4
    mov byte [STATE_EECF7_W4], 1
    mov eax, dword [STATE_AF10_W2]
    mov dword [STATE_ADF0_W2], eax
    movsx eax, word [STATE_333A_W2]
    movsx edx, word [nosplit eax*2 + STATE_AE00_W2]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov dword [esp + 4], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 8], ebx
    add eax, ebx
    dec eax
    mov dword [esp], eax
    mov eax, ebp
    mov edx, ebx
    mov ebx, dword [esp + 4]
    mov ecx, dword [esp]
    call FUNCTION_20915
    add esp, 0x18
    jmp near .branch_952c
.branch_1260:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    push eax
    xor ecx, ecx
    cmp ax, strict word 0x64
    je short .branch_127e
    cmp ax, strict word 4
    je short .branch_127e
    cmp ax, strict word 5
    jne near .branch_133e
.branch_127e:
    mov eax, 3
    int 0x10
    push strict dword STATE_201_W2
    call FUNCTION_2384E
    add esp, 4
    xor ebp, ebp
.branch_1294:
    xor esi, esi
.branch_1296:
    mov edx, ecx
    mov edi, ebp
    shl edi, 2
    add edi, ebp
    shl edi, 4
    inc ecx
    add edi, esi
    add edi, edi
    mov eax, dword [STATE_3346_W2]
    mov dl, byte [edx + STATE_334A_W2]
    mov byte [edi + eax], dl
    mov edx, ecx
    inc ecx
    mov eax, dword [STATE_3346_W2]
    mov dl, byte [edx + STATE_334A_W2]
    mov byte [edi + eax + 1], dl
    inc esi
    cmp esi, 0x50
    jl short .branch_1296
    inc ebp
    cmp ebp, 8
    jl short .branch_1294
    cmp word [esp], 5
    jb short .branch_12e5
    jbe short .branch_1308
    cmp word [esp], 0x64
    je short .branch_12ee
    jmp short .branch_131a
.branch_12e5:
    cmp word [esp], 4
    je short .branch_1301
    jmp short .branch_131a
.branch_12ee:
    mov ecx, 0x12
    mov edi, STATE_907C_W2
    mov esi, STATE_217_W2
    rep movsd
    jmp short .branch_131a
.branch_1301:
    push strict dword STATE_25F_W2
    jmp short .branch_130d
.branch_1308:
    push strict dword STATE_2B0_W2
.branch_130d:
    push strict dword STATE_907C_W2
    call FUNCTION_252B9
    add esp, 8
.branch_131a:
    xor ecx, ecx
    mov esi, 4
.branch_1321:
    mov edx, ecx
    mov ebx, esi
    mov eax, dword [STATE_3346_W2]
    inc ecx
    mov dl, byte [edx + STATE_907C_W2]
    mov byte [nosplit eax + ebx*2 + 0x280], dl
    inc esi
    cmp esi, 0x4c
    jl short .branch_1321
.branch_133e:
    cmp word [esp], 0x63
    je short .branch_1384
    cmp word [STATE_1527_W2], 0
    je short .branch_136c
    mov eax, 0x3e8
    call .branch_ce5d
    xor eax, eax
    xor edx, edx
    call FUNCTION_FF6D
    call FUNCTION_4E2
    call FUNCTION_15C5E
.branch_136c:
    cmp dword [STATE_1474_W2], 0
    je short .branch_137a
    call FUNCTION_22A89
.branch_137a:
    mov eax, 0x63
    jmp near FUNCTION_23873
.branch_1384:
    add esp, 4
    jmp near FUNCTION_112E
.branch_138c:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 4
    push eax
    cwde
    add eax, eax
    cmp word [eax + STATE_AE34_W2], 0
    jl near .branch_1a46
    mov dx, word [eax + STATE_AE34_W2]
    cmp dx, word [STATE_EECDA_W4]
    jge near .branch_1a46
    movsx esi, dx
    movsx esi, word [nosplit esi*2 + STATE_EDC6E_W4]
    movsx ecx, word [esp]
.branch_13c9:
    cmp esi, -1
    je near .branch_1a46
    movsx eax, word [nosplit esi*2 + STATE_89210_W4]
    mov dword [esp + 4], eax
    mov edx, ecx
    shl edx, 2
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    mov eax, dword [edx + STATE_704C_W2]
    sub eax, dword [edi + STATE_9D510_W4]
    call FUNCTION_252A4
    mov ebx, eax
    mov eax, dword [edx + STATE_7054_W2]
    sub eax, dword [edi + STATE_9D514_W4]
    call FUNCTION_252A4
    add eax, ebx
    cmp eax, strict dword 0x200
    jge near .branch_1a3d
    movsx eax, word [edi + STATE_9D520_W4]
    movsx eax, word [nosplit eax*2 + STATE_8F210_W4]
    sar eax, 1
    mov ebx, dword [edi + STATE_9D518_W4]
    sar ebx, 8
    sub ebx, eax
    mov eax, dword [edx + STATE_705C_W2]
    sar eax, 8
    sub eax, ebx
    call FUNCTION_252A4
    cmp eax, 0x28
    jg near .branch_1a3d
    mov ax, word [edi + STATE_9D520_W4]
    cmp ax, strict word 0x2be
    jb near .branch_14f2
    jbe near .branch_16f8
    cmp ax, strict word 0x2c7
    jb short .branch_14b4
    jbe near .branch_1958
    cmp ax, strict word 0x2ca
    jb short .branch_14a5
    jbe near .branch_1a08
    cmp ax, strict word 0x2d0
    jb near .branch_1a3d
    cmp ax, strict word 0x2d5
    jbe near .branch_1563
    cmp ax, strict word 0x2d7
    je near .branch_15fe
    jmp near .branch_1a3d
.branch_14a5:
    cmp ax, strict word 0x2c8
    jbe near .branch_1996
    jmp near .branch_19d1
.branch_14b4:
    cmp ax, strict word 0x2c2
    jb short .branch_14d9
    jbe near .branch_176d
    cmp ax, strict word 0x2c3
    jbe near .branch_1774
    cmp ax, strict word 0x2c6
    je near .branch_191a
    jmp near .branch_1a3d
.branch_14d9:
    cmp ax, strict word 0x2bf
    jbe near .branch_16ff
    cmp ax, strict word 0x2c1
    je near .branch_1745
    jmp near .branch_1a3d
.branch_14f2:
    cmp ax, strict word 0x25e
    jb short .branch_152e
    jbe near .branch_17f4
    cmp ax, strict word 0x261
    jb short .branch_151f
    jbe near .branch_1875
    cmp ax, strict word 0x2bc
    jb near .branch_1a3d
    jbe near .branch_16ca
    jmp near .branch_16f1
.branch_151f:
    cmp ax, strict word 0x25f
    jbe near .branch_1821
    jmp near .branch_184b
.branch_152e:
    cmp ax, strict word 0x25b
    jb short .branch_1549
    jbe near .branch_18d3
    cmp ax, strict word 0x25c
    jbe near .branch_179a
    jmp near .branch_17c7
.branch_1549:
    cmp ax, strict word 0x259
    jb near .branch_1a3d
    jbe near .branch_189f
    mov edx, 0x1e
    jmp near .branch_18a4
.branch_1563:
    call FUNCTION_2524E
    mov edx, eax
    mov ebx, 0x64
    sar edx, 0x1f
    idiv ebx
    add edx, 0x3c
    movsx edx, dx
    mov eax, ecx
    call FUNCTION_2051
    call FUNCTION_2524E
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    add edx, 0x3c
    movsx edx, dx
    mov eax, ecx
    call FUNCTION_21FC
    mov eax, 0x32
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    mov eax, 0x1d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    mov eax, 0x32
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    mov eax, 0x1d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    inc word [STATE_15EE_W2]
    cmp word [edi + STATE_9D520_W4], strict word 0x2d5
    jne near .branch_1a3d
    mov word [STATE_15EC_W2], 1
    jmp near .branch_1a3d
.branch_15fe:
    mov eax, ecx
    mov edx, 1
    mov ebx, 0x1e
    call FUNCTION_2188
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_53A
    mov eax, ecx
    mov edx, 2
    mov ebx, 0x1e
    call FUNCTION_2188
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_53A
    mov eax, ecx
    mov edx, 3
    mov ebx, 0x1e
    call FUNCTION_2188
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_53A
    mov eax, ecx
    mov edx, 4
    mov ebx, 0x1e
    call FUNCTION_2188
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_53A
    mov eax, ecx
    mov edx, 5
    mov ebx, 0x1e
    call FUNCTION_2188
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    call FUNCTION_53A
    mov eax, ecx
    mov edx, 6
    mov ebx, 0x1e
    call FUNCTION_2188
    mov eax, 0x31
    xor edx, edx
    mov ebx, 0x1e
    jmp near .branch_18c1
.branch_16ca:
    mov edx, 0x32
.branch_16cf:
    movsx eax, word [esp]
    call FUNCTION_2051
    test eax, eax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x32
    jmp near .branch_18c1
.branch_16f1:
    mov edx, 0x20
    jmp short .branch_16cf
.branch_16f8:
    mov edx, 0x10
    jmp short .branch_16cf
.branch_16ff:
    mov edx, 8
    movsx eax, word [esp]
    call FUNCTION_2051
    test eax, eax
    je near .branch_1a3d
    mov ebx, 0x32
    mov edx, 8
    mov eax, ebx
    call FUNCTION_53A
    mov ebx, 0x32
    xor edx, edx
    mov eax, ebx
    call FUNCTION_53A
    mov ebx, 0x32
    mov edx, 0x10
    mov eax, ebx
    jmp near .branch_18c1
.branch_1745:
    mov edx, 0x19
.branch_174a:
    movsx eax, word [esp]
    call FUNCTION_21FC
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x1d
    jmp near .branch_18c1
.branch_176d:
    mov edx, 0xc
    jmp short .branch_174a
.branch_1774:
    mov eax, ecx
    mov edx, 5
    call FUNCTION_21FC
    test ax, ax
    je near .branch_1a3d
    mov eax, 0x1d
    xor edx, edx
    mov ebx, 0xa
    jmp near .branch_18c1
.branch_179a:
    mov ebx, 0xc
    mov edx, 1
    movsx eax, word [esp]
    call FUNCTION_2188
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x38
    jmp near .branch_18c1
.branch_17c7:
    mov ebx, 0xa
    mov edx, 2
    movsx eax, word [esp]
    call FUNCTION_2188
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x1a
    jmp near .branch_18c1
.branch_17f4:
    mov ebx, 0xa
    mov edx, 3
    movsx eax, word [esp]
    call FUNCTION_2188
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x1b
    jmp near .branch_18c1
.branch_1821:
    mov ebx, 8
    mov edx, 4
    movsx eax, word [esp]
    call FUNCTION_2188
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x20
    jmp short .branch_18c1
.branch_184b:
    mov ebx, 6
    mov edx, 5
    movsx eax, word [esp]
    call FUNCTION_2188
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x23
    jmp short .branch_18c1
.branch_1875:
    mov ebx, 3
    mov edx, 6
    movsx eax, word [esp]
    call FUNCTION_2188
    test ax, ax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x5a
    jmp short .branch_18c1
.branch_189f:
    mov edx, 0xa
.branch_18a4:
    movsx eax, word [esp]
    call FUNCTION_2051
    test eax, eax
    je near .branch_1a3d
    mov ebx, 0xa
    xor edx, edx
.branch_18bc:
    mov eax, 0x33
.branch_18c1:
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    jmp near .branch_1a3d
.branch_18d3:
    mov edx, 0x64
    movsx eax, word [esp]
    call FUNCTION_2051
    test eax, eax
    je near .branch_1a3d
    mov ebx, 0xa
    mov edx, 8
    mov eax, 0x33
    call FUNCTION_53A
    mov ebx, 0xa
    xor edx, edx
    mov eax, 0x33
    call FUNCTION_53A
    mov ebx, 0xa
    mov edx, 0x18
    jmp short .branch_18bc
.branch_191a:
    cmp word [STATE_14C9_W2], 0
    jne near .branch_1a3d
    mov eax, ecx
    mov edx, 0x19
    call FUNCTION_21FC
    mov eax, 0x3a
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    mov word [STATE_14C9_W2], 1
    jmp near .branch_1a3d
.branch_1958:
    cmp word [STATE_14CB_W2], 0
    jne near .branch_1a3d
    mov eax, ecx
    mov edx, 0x23
    call FUNCTION_21FC
    mov eax, 0x3b
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    mov word [STATE_14CB_W2], 1
    jmp near .branch_1a3d
.branch_1996:
    cmp word [STATE_14CD_W2], 0
    jne near .branch_1a3d
    mov eax, ecx
    mov edx, 0x32
    call FUNCTION_21FC
    mov eax, 0x3c
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    mov word [STATE_14CD_W2], 1
    jmp short .branch_1a3d
.branch_19d1:
    cmp word [STATE_14CF_W2], 0
    jne short .branch_1a3d
    mov eax, ecx
    mov edx, 0x4b
    call FUNCTION_21FC
    mov eax, 0x3d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    mov word [STATE_14CF_W2], 1
    jmp short .branch_1a3d
.branch_1a08:
    cmp word [STATE_14D1_W2], 0
    jne short .branch_1a3d
    mov eax, ecx
    mov edx, 0x64
    call FUNCTION_21FC
    mov eax, 0x3e
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, si
    call FUNCTION_1A6B9
    mov word [STATE_14D1_W2], 1
.branch_1a3d:
    mov esi, dword [esp + 4]
    jmp near .branch_13c9
.branch_1a46:
    add esp, 8
    jmp near .branch_952d
; Symbolic code-pointer dispatch table
    dd CODE_3F0F_W2
    dd CODE_40EB_W2
    dd CODE_40EB_W2
    dd CODE_40EB_W2
    dd CODE_40EB_W2
    dd CODE_40EB_W2
    dd CODE_40EB_W2
    dd CODE_426E_W2
    dd CODE_426E_W2
    dd CODE_43A7_W2
    dd CODE_44D9_W2
    dd CODE_463B_W2
    dd CODE_490F_W2
    dd CODE_4232_W2
    dd CODE_423C_W2
    dd CODE_4246_W2
    dd CODE_4250_W2
    dd CODE_425A_W2
    dd CODE_4264_W2
.branch_1a9a:
    push esi
    push edi
    push ebp
    sub esp, 0x20
    push eax
    mov esi, edx
    mov edi, ebx
    cmp byte [esp + 0x40], 0xc
    ja near .branch_26c9
    movzx eax, byte [esp + 0x40]
    jmp dword cs:[eax*4 + CODE_3EA0_W2]
.branch_1abd:
    mov eax, 0x64
    sub eax, dword [esp + 0x38]
    imul edx, eax, 0x7d0
    lea eax, [esp + 4]
    push eax
    lea eax, [esp + 0xc]
    push eax
    lea eax, [esp + 0x14]
    push eax
    lea eax, [esp + 0x24]
    push eax
    lea eax, [esp + 0x30]
    push eax
    lea eax, [esp + 0x30]
    push eax
    push edx
    movsx ebp, word [esp + 0x50]
    lea eax, [ebp + 0x800]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    push eax
    lea eax, [ebp + 0xa00]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    push eax
    movsx eax, word [esp + 0x60]
    mov dword [esp + 0x34], eax
    mov eax, esi
    mov edx, ebx
    mov ebx, ecx
    mov ecx, dword [esp + 0x34]
    call FUNCTION_1AC4A
    cmp word [esp + 0x20], 0
    jle near .branch_1c66
    cmp word [esp + 0x1c], 0
    jle near .branch_1c66
    cmp word [esp + 0x18], 0
    jge near .branch_1c66
    mov eax, dword [esp + 0xc]
    sub eax, esi
    call FUNCTION_252A4
    mov edx, eax
    mov eax, dword [esp + 8]
    sub eax, edi
    call FUNCTION_252A4
    add eax, edx
    cmp eax, strict dword 0x258
    jge near .branch_1c66
    movsx eax, word [esp + 0x1c]
    mov edx, 3
    call FUNCTION_1A566
    mov ecx, eax
    mov edx, eax
    shl edx, 2
    add edx, eax
    mov eax, dword [esp + 0xc]
    mov dword [edx*8 + STATE_9D510_W4], eax
    mov eax, dword [esp + 8]
    mov dword [edx*8 + STATE_9D514_W4], eax
    mov eax, dword [esp + 4]
    add eax, strict dword 0xa00
    mov dword [edx*8 + STATE_9D518_W4], eax
    mov byte [edx*8 + STATE_9D51C_W4], 2
    mov word [edx*8 + STATE_9D520_W4], 0x53d
    mov byte [edx*8 + STATE_9D51D_W4], 0xfc
    mov byte [edx*8 + STATE_9D51E_W4], 0x28
    mov byte [edx*8 + STATE_9D51F_W4], 0x28
    mov eax, dword [esp + 0x34]
    mov word [edx*8 + STATE_9D522_W4], ax
    mov word [edx*8 + STATE_9D524_W4], 0
    mov word [edx*8 + STATE_9D526_W4], 0
    mov word [edx*8 + STATE_9D528_W4], 0
    mov eax, dword [esp]
    add ah, 0x10
    mov word [edx*8 + STATE_9D52A_W4], ax
    mov dword [edx*8 + STATE_9D530_W4], 0x3f
    push 4
    push 1
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    movsx ebx, word [nosplit ebp*2 + STATE_9C410_W4]
    sar ebx, 7
    neg ebx
    lea edx, [ebp + 0x200]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 7
    neg edx
    mov eax, ecx
    xor ecx, ecx
    call FUNCTION_1A2F1
.branch_1c66:
    movsx eax, word [esp]
    inc word [nosplit eax*2 + STATE_AEA0_W2]
    mov byte [nosplit eax*2 + STATE_AEA1_W2], 0
    and byte [nosplit eax*2 + STATE_AEA0_W2], 3
    movsx eax, word [nosplit eax*2 + STATE_AEA0_W2]
    add eax, 0x2d
.branch_1c8d:
    xor edx, edx
    mov ebx, 0xa
    jmp near .branch_1f44
.branch_1c99:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov dword [eax + STATE_9D510_W4], esi
    mov dword [eax + STATE_9D514_W4], edi
    add ecx, strict dword 0xd00
    mov dword [eax + STATE_9D518_W4], ecx
    mov byte [eax + STATE_9D51C_W4], 0
    movsx edx, word [esp]
    movsx edx, word [nosplit edx*2 + STATE_AEFC_W2]
    mov dx, word [nosplit edx*2 + STATE_14DB_W2]
    add edx, 6
    mov word [eax + STATE_9D520_W4], dx
    mov byte [eax + STATE_9D51D_W4], 0xe8
    mov byte [eax + STATE_9D51E_W4], 0x40
    mov byte [eax + STATE_9D51F_W4], 0x40
    mov edx, dword [esp + 0x34]
    mov word [eax + STATE_9D522_W4], dx
    movsx ebx, dx
    lea edx, [ebx + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax + STATE_9D524_W4], dx
    lea edx, [ebx + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax + STATE_9D526_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    shl edx, 6
    mov word [eax + STATE_9D528_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax + STATE_9D52A_W4], dx
    cmp byte [esp + 0x40], 4
    jae short .branch_1d7f
    movzx edx, byte [esp + 0x40]
    add edx, 4
    jmp short .branch_1d8a
.branch_1d7f:
    movzx edx, byte [esp + 0x40]
    shl edx, 3
    sub edx, 0x18
.branch_1d8a:
    mov dword [eax + STATE_9D530_W4], edx
    movzx ax, byte [esp + 0x40]
    movsx edx, ax
    movsx ecx, word [esp]
    mov eax, ecx
    mov ebx, 0xffffffff
    call FUNCTION_2188
    movzx eax, byte [esp + 0x40]
    cmp word [nosplit eax*2 + STATE_14B9_W2], 0
    jne short .branch_1dc7
    mov ax, word [STATE_1483_W2]
    mov word [nosplit ecx*2 + STATE_AEFC_W2], ax
.branch_1dc7:
    mov al, byte [esp + 0x40]
    dec al
    cmp al, 5
    ja near .branch_26c9
    movzx eax, al
    jmp dword cs:[eax*4 + CODE_3ED4_W2]
.branch_1de0:
    mov eax, 0x50
    jmp near .branch_1c8d
.branch_1dea:
    mov eax, 0x51
    jmp near .branch_1c8d
.branch_1df4:
    mov eax, 0x52
    jmp near .branch_1c8d
.branch_1dfe:
    mov eax, 0x53
    jmp near .branch_1c8d
.branch_1e08:
    mov eax, 0x54
    jmp near .branch_1c8d
.branch_1e12:
    mov eax, 0x55
    jmp near .branch_1c8d
.branch_1e1c:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D510_W4], esi
    mov dword [eax*8 + STATE_9D514_W4], edi
    add ecx, strict dword 0xe00
    mov dword [eax*8 + STATE_9D518_W4], ecx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    movsx ebx, word [esp]
    movsx edx, word [nosplit ebx*2 + STATE_AEFC_W2]
    mov dx, word [nosplit edx*2 + STATE_14DB_W2]
    add edx, 9
    mov word [eax*8 + STATE_9D520_W4], dx
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x30
    mov byte [eax*8 + STATE_9D51F_W4], 0x30
    mov edx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9D522_W4], dx
    movsx esi, dx
    lea edx, [esi + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9D524_W4], dx
    lea edx, [esi + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9D526_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov word [eax*8 + STATE_9D528_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9D52A_W4], dx
    movzx edx, byte [esp + 0x40]
    shl edx, 3
    sub edx, 0x30
    mov dword [eax*8 + STATE_9D530_W4], edx
    mov eax, ebx
    mov edx, 0xfffffffe
    call FUNCTION_21FC
    mov word [nosplit ebx*2 + STATE_AEC8_W2], 0
    cmp byte [esp + 0x40], 7
    jne short .branch_1f4e
    mov eax, 0x39
.branch_1f40:
    xor edx, edx
    xor ebx, ebx
.branch_1f44:
    call FUNCTION_53A
    jmp near .branch_26c9
.branch_1f4e:
    mov eax, 0x3a
    jmp short .branch_1f40
.branch_1f55:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    xor ebx, ebx
    add word [esp + 0x34], strict word 0x740
.branch_1f6f:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D510_W4], esi
    mov dword [eax*8 + STATE_9D514_W4], edi
    lea edx, [ecx + 0x1400]
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0x4b3
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x18
    mov byte [eax*8 + STATE_9D51F_W4], 0x18
    mov edx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9D522_W4], dx
    movsx edx, dx
    add edx, strict dword 0x200
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9D524_W4], dx
    mov edx, dword [esp + 0x34]
    and dh, 7
    movsx edx, dx
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9D526_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov word [eax*8 + STATE_9D528_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 5
    add word [esp + 0x34], 0x40
    inc ebx
    cmp bx, 7
    jl near .branch_1f6f
    movsx ebx, word [esp]
    mov eax, ebx
    mov edx, 0xfffffff9
    call FUNCTION_21FC
    mov word [nosplit ebx*2 + STATE_AEC8_W2], 0
    mov eax, 0x3b
    jmp near .branch_1f40
.branch_2087:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    xor ebx, ebx
    movsx eax, word [esp + 0x34]
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 4
    add esi, eax
    mov eax, dword [esp + 0x34]
    and ah, 7
    cwde
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 4
    add edi, eax
    add byte [esp + 0x35], 5
.branch_20d0:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D510_W4], esi
    mov dword [eax*8 + STATE_9D514_W4], edi
    lea edx, [ecx + 0x1400]
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0x4be
    mov byte [eax*8 + STATE_9D51D_W4], 0xe8
    mov byte [eax*8 + STATE_9D51E_W4], 0x18
    mov byte [eax*8 + STATE_9D51F_W4], 0x18
    mov edx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9D522_W4], dx
    movsx edx, dx
    add edx, strict dword 0x200
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 6
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9D524_W4], dx
    mov edx, dword [esp + 0x34]
    and dh, 7
    movsx edx, dx
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 6
    mov dword [esp + 0x10], edx
    mov edx, dword [esp + 0x10]
    mov word [eax*8 + STATE_9D526_W4], dx
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov word [eax*8 + STATE_9D528_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0xa
    add word [esp + 0x34], strict word 0xc0
    inc ebx
    cmp bx, 9
    jl near .branch_20d0
    movsx ebx, word [esp]
    mov eax, ebx
    mov edx, 0xfffffff6
    call FUNCTION_21FC
    mov word [nosplit ebx*2 + STATE_AEC8_W2], 0
    mov eax, 0x3c
    jmp near .branch_1f40
.branch_21e9:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    movsx eax, word [esp]
    add eax, eax
    cmp word [eax + STATE_AE98_W2], 5
    je short .branch_2214
    cmp word [eax + STATE_AE98_W2], 6
    jne short .branch_2222
.branch_2214:
    mov eax, 0x3d
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_2222:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    movsx eax, word [esp + 0x34]
    mov dword [esp + 0x10], eax
    add eax, strict dword 0xb00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 5
    lea ebx, [esi + eax]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D510_W4], ebx
    mov edx, dword [esp + 0x10]
    add edx, strict dword 0x900
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    add edx, edi
    mov dword [eax*8 + STATE_9D514_W4], edx
    lea edx, [ecx + 0x2000]
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    movsx edx, word [esp]
    add edx, edx
    mov ebx, 0x4c9
    add bx, word [edx + STATE_AE98_W2]
    mov word [eax*8 + STATE_9D520_W4], bx
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x20
    mov byte [eax*8 + STATE_9D51F_W4], 0x20
    mov ebx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9D522_W4], bx
    mov ebx, dword [esp + 0x10]
    add ebx, strict dword 0xa00
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_9C410_W4]
    sar ebx, 8
    mov dword [esp + 0x14], ebx
    mov ebx, dword [esp + 0x14]
    mov word [eax*8 + STATE_9D524_W4], bx
    mov ebx, dword [esp + 0x10]
    add ebx, strict dword 0x800
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_9C410_W4]
    sar ebx, 8
    mov dword [esp + 0x14], ebx
    mov ebx, dword [esp + 0x14]
    mov word [eax*8 + STATE_9D526_W4], bx
    mov ebx, 0x64
    sub ebx, dword [esp + 0x38]
    imul ebx, ebx, 0x32
    mov word [eax*8 + STATE_9D528_W4], bx
    mov ebx, dword [esp]
    add bh, 0x10
    mov word [eax*8 + STATE_9D52A_W4], bx
    mov dword [eax*8 + STATE_9D530_W4], 0x30
    inc word [edx + STATE_AE98_W2]
    cmp word [edx + STATE_AE98_W2], 8
    jle short .branch_2376
    mov word [edx + STATE_AE98_W2], 0
.branch_2376:
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    movsx ebx, word [esp + 0x34]
    lea eax, [ebx + 0x900]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 5
    add esi, eax
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D510_W4], esi
    lea edx, [ebx + 0x700]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    add edi, edx
    mov dword [eax*8 + STATE_9D514_W4], edi
    add ecx, strict dword 0x2000
    mov dword [eax*8 + STATE_9D518_W4], ecx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    movsx edx, word [esp]
    add edx, edx
    mov ecx, 0x4c9
    add cx, word [edx + STATE_AE98_W2]
    mov word [eax*8 + STATE_9D520_W4], cx
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x20
    mov byte [eax*8 + STATE_9D51F_W4], 0x20
    mov ecx, dword [esp + 0x34]
    mov word [eax*8 + STATE_9D522_W4], cx
    lea ecx, [ebx + 0xa00]
    and ecx, strict dword 0x7ff
    movsx ecx, word [nosplit ecx*2 + STATE_9C410_W4]
    sar ecx, 8
    mov word [eax*8 + STATE_9D524_W4], cx
    add ebx, strict dword 0x800
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_9C410_W4]
    sar ebx, 8
    mov word [eax*8 + STATE_9D526_W4], bx
    mov ebx, 0x64
    sub ebx, dword [esp + 0x38]
    imul ebx, ebx, 0x32
    mov word [eax*8 + STATE_9D528_W4], bx
    mov ebx, dword [esp]
    add bh, 0x10
    mov word [eax*8 + STATE_9D52A_W4], bx
    mov dword [eax*8 + STATE_9D530_W4], 0x30
    inc word [edx + STATE_AE98_W2]
    cmp word [edx + STATE_AE98_W2], 8
    jle short .branch_24aa
    mov word [edx + STATE_AE98_W2], 0
.branch_24aa:
    movsx eax, word [esp]
    mov edx, 0xfffffffe
    call FUNCTION_21FC
    jmp near .branch_26c9
.branch_24bd:
    mov eax, 0x24
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    movsx eax, word [esp + 0x3c]
    mov edx, 6
    call FUNCTION_1A566
    mov edx, eax
    mov ebp, eax
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov dword [eax + STATE_9D510_W4], esi
    mov dword [eax + STATE_9D514_W4], edi
    add ecx, strict dword 0xe00
    mov dword [eax + STATE_9D518_W4], ecx
    mov byte [eax + STATE_9D51C_W4], 0
    mov word [eax + STATE_9D520_W4], 0x4eb
    mov byte [eax + STATE_9D51D_W4], 0xe9
    mov byte [eax + STATE_9D51E_W4], 0x40
    mov byte [eax + STATE_9D51F_W4], 0x40
    movsx ebx, word [STATE_EE472_W4]
    cmp ebx, -1
    je near .branch_2623
    mov edx, ebx
    shl edx, 2
    add edx, ebx
    shl edx, 3
    cmp word [edx + STATE_9D520_W4], strict word 0x600
    je short .branch_257b
    cmp word [edx + STATE_9D520_W4], strict word 0x700
    je short .branch_257b
    cmp word [edx + STATE_9D520_W4], strict word 0x800
    je short .branch_257b
    cmp word [edx + STATE_9D520_W4], strict word 0x900
    je short .branch_257b
    cmp word [edx + STATE_9D520_W4], strict word 0xa00
    jne near .branch_2608
.branch_257b:
    mov eax, ebx
    shl eax, 2
    add eax, ebx
    movsx edx, word [esp]
    mov ebx, dword [eax*8 + STATE_9D514_W4]
    sub ebx, dword [edx*4 + STATE_7054_W2]
    mov eax, dword [eax*8 + STATE_9D510_W4]
    sub eax, dword [edx*4 + STATE_704C_W2]
    mov edx, ebx
    call FUNCTION_16FE3
    and ah, 7
    mov ebx, eax
    mov eax, ebp
    shl eax, 2
    add eax, ebp
    mov word [eax*8 + STATE_9D522_W4], bx
    movsx edx, bx
    add edx, strict dword 0xa00
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9D524_W4], dx
    movsx edx, word [eax*8 + STATE_9D522_W4]
    add edx, strict dword 0x800
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax*8 + STATE_9D526_W4], dx
    jmp short .branch_266d
.branch_2608:
    mov edx, dword [esp + 0x34]
    add edx, strict dword 0x780
    and dh, 7
    mov word [eax + STATE_9D522_W4], dx
    movsx ebx, word [esp + 0x34]
    jmp short .branch_2631
.branch_2623:
    mov edx, dword [esp + 0x34]
    mov word [eax + STATE_9D522_W4], dx
    movsx ebx, dx
.branch_2631:
    lea edx, [ebx + 0xa00]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax + STATE_9D524_W4], dx
    lea edx, [ebx + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    sar edx, 5
    mov word [eax + STATE_9D526_W4], dx
.branch_266d:
    mov edx, 0x64
    sub edx, dword [esp + 0x38]
    imul edx, edx, 0x32
    mov eax, ebp
    shl eax, 2
    add eax, ebp
    mov word [eax*8 + STATE_9D528_W4], dx
    mov edx, dword [esp]
    add dh, 0x10
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x36
    movsx ebx, word [esp]
    mov eax, ebx
    mov edx, 0xffffffec
    call FUNCTION_21FC
    mov word [nosplit ebx*2 + STATE_AEC8_W2], 0
    mov eax, 0x3e
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_26c9:
    add esp, 0x24
    pop ebp
    pop edi
    pop esi
    ret 0x10
.branch_26d2:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    push eax
    push edx
    call FUNCTION_2524E
    mov dword [esp + 8], eax
    mov dword [esp + 0x1c], 0
    cmp word [STATE_15EC_W2], 1
    jne near .branch_28a7
    xor ebp, ebp
    jmp near .branch_2880
.branch_2702:
    movsx esi, word [nosplit ebp*2 + STATE_96A10_W4]
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov dx, word [edx*8 + STATE_9D520_W4]
    cmp dx, strict word 0x700
    jb short .branch_273e
    jbe short .branch_2762
    cmp dx, strict word 0x900
    jb short .branch_2737
    jbe short .branch_2762
    cmp dx, strict word 0xa00
.branch_2730:
    je short .branch_2762
    jmp near .branch_2858
.branch_2737:
    cmp dx, strict word 0x800
    jmp short .branch_2730
.branch_273e:
    cmp dx, strict word 0x153
    jb short .branch_2752
    jbe near .branch_27e4
    cmp dx, strict word 0x600
    jmp short .branch_2730
.branch_2752:
    cmp dx, strict word 0x113
    je near .branch_27e4
    jmp near .branch_2858
.branch_2762:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    cmp word [edx + STATE_9D520_W4], strict word 0x900
    je short .branch_2782
    cmp word [edx + STATE_9D520_W4], strict word 0xa00
    jne short .branch_2794
.branch_2782:
    mov edx, esi
    shl edx, 2
    add edx, esi
    add word [edx*8 + STATE_9D520_W4], 0x1c
    jmp short .branch_27ac
.branch_2794:
    call FUNCTION_2524E
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9D520_W4], ax
.branch_27ac:
    mov edx, esi
    shl edx, 2
    add edx, esi
    and byte [edx*8 + STATE_9D51C_W4], 0xfc
    mov dword [edx*8 + STATE_9D530_W4], 0xf0
    mov ax, word [edx*8 + STATE_9D520_W4]
    mov word [edx*8 + STATE_9D52A_W4], ax
    mov eax, esi
    mov edx, 0x14
    call FUNCTION_1A8DD
    jmp short .branch_2858
.branch_27e4:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    movsx ebx, word [edx + STATE_9D522_W4]
    movsx eax, word [esp]
    add ebx, strict dword 0xc80
    sub ebx, eax
    mov eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    lea esi, [byte ebp + ebp + 0]
    cmp eax, 3
    jg short .branch_2838
    mov eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_99A10_W4], ax
    and byte [edx + STATE_9D51C_W4], 0xfb
    jmp short .branch_2858
.branch_2838:
    mov eax, 8
    sub eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_99A10_W4], ax
    or byte [edx + STATE_9D51C_W4], 4
.branch_2858:
    mov ebx, 5
    mov eax, ebp
    mov edx, ebp
    sar edx, 0x1f
    idiv ebx
    cmp edx, 1
    jne short .branch_287f
    call FUNCTION_2524E
    and eax, 7
    add eax, 0xc
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_287f:
    inc ebp
.branch_2880:
    cmp ebp, dword [STATE_EDC08_W4]
    jl near .branch_2702
    movsx eax, word [esp + 4]
    mov edx, 0xffffff38
    call FUNCTION_21FC
    inc word [STATE_15EC_W2]
    jmp near .branch_31a4
.branch_28a7:
    xor ebp, ebp
    jmp near .branch_3198
.branch_28ae:
    movsx esi, word [nosplit ebp*2 + STATE_96A10_W4]
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    mov ax, word [edx + STATE_9D520_W4]
    cmp ax, strict word 0x700
    jb short .branch_28f4
    jbe near .branch_2cc0
    cmp ax, strict word 0x900
    jb short .branch_28ee
    jbe near .branch_2cc0
    cmp ax, strict word 0xa00
.branch_28e3:
    je near .branch_2cc0
    jmp near .branch_3197
.branch_28ee:
    cmp ax, strict word 0x800
    jmp short .branch_28e3
.branch_28f4:
    cmp ax, strict word 0x153
    jb short .branch_290b
    jbe near .branch_3126
    cmp ax, strict word 0x600
    je short .branch_291a
    jmp near .branch_3197
.branch_290b:
    cmp ax, strict word 0x113
    je near .branch_3126
    jmp near .branch_3197
.branch_291a:
    movsx ebx, word [edx + STATE_9D522_W4]
    movsx eax, word [esp]
    add ebx, strict dword 0xc80
    sub ebx, eax
    mov eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    mov dword [esp + 0x20], 1
    movsx ecx, word [esp + 4]
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [edx + STATE_9D510_W4]
    call FUNCTION_252A4
    mov ebx, eax
    mov eax, dword [ecx*4 + STATE_7054_W2]
    sub eax, dword [edx + STATE_9D514_W4]
    call FUNCTION_252A4
    add eax, ebx
    cmp eax, strict dword 0x3e8
    jge near .branch_2ac5
    mov dword [esp + 0x1c], 1
    cmp word [nosplit ecx*2 + STATE_AE90_W2], 2
    jne near .branch_2ac5
    mov eax, dword [STATE_AECC_W2]
    sub dword [edx + STATE_9D530_W4], eax
    cmp dword [edx + STATE_9D530_W4], 0
    jg short .branch_29f8
    call FUNCTION_2524E
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9D520_W4], ax
    and byte [edx + STATE_9D51C_W4], 0xfc
    mov dword [edx + STATE_9D530_W4], 0xf0
    mov ax, word [edx + STATE_9D520_W4]
    mov word [edx + STATE_9D52A_W4], ax
    mov eax, esi
    mov edx, 0x14
    call FUNCTION_1A8DD
    mov eax, 0xe
    mov edx, esi
    call .branch_ac38
.branch_29f8:
    cmp dword [esp + 0x18], 1
    jle short .branch_2a06
    cmp dword [esp + 0x18], 7
    jl short .branch_2a55
.branch_2a06:
    mov ebx, dword [STATE_AF10_W2]
    mov dword [esi*4 + STATE_787C_W2], ebx
    mov edi, esi
    shl edi, 2
    add edi, esi
    movsx edx, word [esp + 4]
    add word [nosplit ebp*2 + STATE_99A10_W4], 0x1c
    mov ebx, dword [edx*4 + STATE_7054_W2]
    sub ebx, dword [edi*8 + STATE_9D514_W4]
    mov eax, dword [edx*4 + STATE_704C_W2]
    sub eax, dword [edi*8 + STATE_9D510_W4]
    mov edx, ebx
    call FUNCTION_16FE3
    mov word [edi*8 + STATE_9D522_W4], ax
    jmp short .branch_2a7f
.branch_2a55:
    mov dword [esp + 0x20], 0
    movsx eax, word [esp + 4]
    mov ax, word [nosplit eax*2 + STATE_AE10_W2]
    add ah, 4
    and ah, 7
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov word [edx*8 + STATE_9D522_W4], ax
.branch_2a7f:
    mov word [nosplit esi*2 + STATE_887C_W2], 2
    movsx edx, word [esp + 4]
    inc word [nosplit edx*2 + STATE_AE90_W2]
    inc word [nosplit edx*2 + STATE_AEA0_W2]
    mov byte [nosplit edx*2 + STATE_AEA1_W2], 0
    and byte [nosplit edx*2 + STATE_AEA0_W2], 3
    movsx eax, word [nosplit edx*2 + STATE_AEA0_W2]
    add eax, 0x2d
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
.branch_2ac5:
    mov ebx, 0xa
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov cl, dl
    cmp dl, 9
    jne short .branch_2b24
    lea eax, [esi + esi]
    cmp word [eax + STATE_887C_W2], 1
    je short .branch_2b24
    cmp word [eax + STATE_887C_W2], 2
    jne short .branch_2b06
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [esi*4 + STATE_787C_W2]
    cmp eax, strict dword 0xb4
    jg short .branch_2b15
.branch_2b06:
    cmp word [nosplit esi*2 + STATE_887C_W2], 0
    jne near .branch_2c66
.branch_2b15:
    mov word [nosplit esi*2 + STATE_887C_W2], 1
    jmp near .branch_2c59
.branch_2b24:
    test cl, cl
    jne near .branch_2bc6
    cmp dword [esp + 0x18], 1
    jle short .branch_2b3e
    cmp dword [esp + 0x18], 7
    jl near .branch_2bc6
.branch_2b3e:
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [esi*4 + STATE_787C_W2]
    cmp edx, 0x3c
    jle near .branch_2c66
    mov dword [esp + 0x20], 0
    mov word [nosplit esi*2 + STATE_887C_W2], 0
    add word [nosplit ebp*2 + STATE_99A10_W4], 0x14
    cmp word [esp + 0x1c], 0
    je near .branch_2c59
    call FUNCTION_2524E
    test al, 1
    jne near .branch_2c59
    movsx eax, word [esp + 4]
    mov edx, 0xffffffff
    call FUNCTION_2051
    mov eax, 0x1f
    mov edx, esi
    call .branch_ac38
    cmp dword [STATE_1474_W2], 0
    je near .branch_2c59
    mov eax, 0x1f4
    mov edx, 0xa
    mov ebx, edx
    call FUNCTION_22CEF
    jmp near .branch_2c59
.branch_2bc6:
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [esi*4 + STATE_787C_W2]
    cmp eax, 0x78
    jle near .branch_2c66
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    movsx edx, word [esp + 4]
    mov ebx, dword [edx*4 + STATE_7054_W2]
    sub ebx, dword [edi + STATE_9D514_W4]
    mov eax, dword [edx*4 + STATE_704C_W2]
    sub eax, dword [edi + STATE_9D510_W4]
    mov edx, ebx
    call FUNCTION_16FE3
    mov word [edi + STATE_9D522_W4], ax
    lea edx, [esi + esi]
    cmp word [edx + STATE_887C_W2], 1
    jne short .branch_2c29
    mov edx, eax
    sub edx, strict dword 0x200
    jmp short .branch_2c38
.branch_2c29:
    cmp word [edx + STATE_887C_W2], 2
    jne short .branch_2c4b
    mov edx, eax
    add dh, 2
.branch_2c38:
    movzx ax, cl
    shl eax, 7
    add eax, edx
    and ah, 7
    mov word [edi + STATE_9D522_W4], ax
.branch_2c4b:
    shl dword [esp + 8], 5
    call FUNCTION_2524E
    add dword [esp + 8], eax
.branch_2c59:
    mov edx, dword [STATE_AF10_W2]
    mov dword [esi*4 + STATE_787C_W2], edx
.branch_2c66:
    cmp word [esp + 0x20], 0
    je near .branch_3197
    mov eax, esi
    shl esi, 2
    add esi, eax
    shl esi, 3
    lea edx, [byte ebp + ebp + 0]
    cmp dword [esp + 0x18], 4
    jg short .branch_2ca1
.branch_2c87:
    mov eax, dword [esp + 0x18]
    shl eax, 2
    add word [edx + STATE_99A10_W4], ax
    and byte [esi + STATE_9D51C_W4], 0xfb
    jmp near .branch_3197
.branch_2ca1:
    mov eax, 8
    sub eax, dword [esp + 0x18]
    shl eax, 2
    add word [edx + STATE_99A10_W4], ax
    or byte [esi + STATE_9D51C_W4], 4
    jmp near .branch_3197
.branch_2cc0:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    movsx eax, word [edx + STATE_9D522_W4]
    movsx ebx, word [esp]
    add eax, strict dword 0xc80
    sub eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    mov dword [esp + 0x20], 1
    movsx ebx, word [esp + 4]
    mov eax, dword [ebx*4 + STATE_704C_W2]
    sub eax, dword [edx + STATE_9D510_W4]
    call FUNCTION_252A4
    mov ecx, eax
    mov eax, dword [ebx*4 + STATE_7054_W2]
    sub eax, dword [edx + STATE_9D514_W4]
    call FUNCTION_252A4
    add eax, ecx
    cmp eax, strict dword 0x3e8
    jge near .branch_2ed5
    cmp word [nosplit ebx*2 + STATE_AE90_W2], 2
    jne near .branch_2ed5
    mov eax, dword [STATE_AECC_W2]
    sub dword [edx + STATE_9D530_W4], eax
    cmp dword [edx + STATE_9D530_W4], 0
    jg near .branch_2e08
    cmp word [edx + STATE_9D520_W4], strict word 0x900
    je short .branch_2d68
    cmp word [edx + STATE_9D520_W4], strict word 0xa00
    jne short .branch_2d7a
.branch_2d68:
    mov edx, esi
    shl edx, 2
    add edx, esi
    add word [edx*8 + STATE_9D520_W4], 0x1c
    jmp short .branch_2d92
.branch_2d7a:
    call FUNCTION_2524E
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9D520_W4], ax
.branch_2d92:
    mov edi, esi
    shl edi, 2
    add edi, esi
    and byte [edi*8 + STATE_9D51C_W4], 0xfc
    mov dword [edi*8 + STATE_9D530_W4], 0xf0
    mov ax, word [edi*8 + STATE_9D520_W4]
    mov word [edi*8 + STATE_9D52A_W4], ax
    mov eax, esi
    mov edx, 0x14
    call FUNCTION_1A8DD
    mov ax, word [edi*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_2de8
    jbe short .branch_2dee
    cmp ax, strict word 0x900
    jb short .branch_2e08
    jbe short .branch_2df5
    cmp ax, strict word 0xa00
    je short .branch_2dfc
    jmp short .branch_2e08
.branch_2de8:
    cmp ax, strict word 0x700
    jne short .branch_2e08
.branch_2dee:
    mov eax, 0x11
    jmp short .branch_2e01
.branch_2df5:
    mov eax, 0xe
    jmp short .branch_2e01
.branch_2dfc:
    mov eax, 0x12
.branch_2e01:
    mov edx, esi
    call .branch_ac38
.branch_2e08:
    cmp dword [esp + 0x18], 1
    jle short .branch_2e16
    cmp dword [esp + 0x18], 7
    jl short .branch_2e65
.branch_2e16:
    mov ebx, dword [STATE_AF10_W2]
    mov dword [esi*4 + STATE_787C_W2], ebx
    mov edi, esi
    shl edi, 2
    add edi, esi
    movsx edx, word [esp + 4]
    add word [nosplit ebp*2 + STATE_99A10_W4], 0x1c
    mov ebx, dword [edx*4 + STATE_7054_W2]
    sub ebx, dword [edi*8 + STATE_9D514_W4]
    mov eax, dword [edx*4 + STATE_704C_W2]
    sub eax, dword [edi*8 + STATE_9D510_W4]
    mov edx, ebx
    call FUNCTION_16FE3
    mov word [edi*8 + STATE_9D522_W4], ax
    jmp short .branch_2e8f
.branch_2e65:
    mov dword [esp + 0x20], 0
    movsx eax, word [esp + 4]
    mov ax, word [nosplit eax*2 + STATE_AE10_W2]
    add ah, 4
    and ah, 7
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov word [edx*8 + STATE_9D522_W4], ax
.branch_2e8f:
    mov word [nosplit esi*2 + STATE_7074_W2], 2
    movsx edx, word [esp + 4]
    inc word [nosplit edx*2 + STATE_AE90_W2]
    inc word [nosplit edx*2 + STATE_AEA0_W2]
    mov byte [nosplit edx*2 + STATE_AEA1_W2], 0
    and byte [nosplit edx*2 + STATE_AEA0_W2], 3
    movsx eax, word [nosplit edx*2 + STATE_AEA0_W2]
    add eax, 0x2d
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
.branch_2ed5:
    mov ebx, 0xa
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov cl, dl
    cmp dl, 9
    jne short .branch_2f34
    lea edi, [esi + esi]
    cmp word [edi + STATE_7074_W2], 1
    je short .branch_2f34
    cmp word [edi + STATE_7074_W2], 2
    jne short .branch_2f16
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [esi*4 + STATE_787C_W2]
    cmp eax, strict dword 0xb4
    jg short .branch_2f25
.branch_2f16:
    cmp word [nosplit esi*2 + STATE_7074_W2], 0
    jne near .branch_30fc
.branch_2f25:
    mov word [nosplit esi*2 + STATE_7074_W2], 1
    jmp near .branch_30ef
.branch_2f34:
    test cl, cl
    jne near .branch_3053
    cmp dword [esp + 0x18], 1
    jle short .branch_2f4e
    cmp dword [esp + 0x18], 7
    jl near .branch_3053
.branch_2f4e:
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    lea eax, [esi + esi]
    mov dword [esp + 0x14], eax
    lea eax, [byte ebp + ebp + 0]
    mov dword [esp + 0xc], eax
    test byte [edi + STATE_9D51C_W4], 0x80
    je short .branch_2f8e
    mov eax, dword [esp + 0x14]
    mov word [eax + STATE_7074_W2], 0
    mov eax, dword [esp + 0xc]
    add word [eax + STATE_99A10_W4], 0x14
    jmp near .branch_30fc
.branch_2f8e:
    movsx eax, word [edi + STATE_9D52C_W4]
    push eax
    movsx eax, word [edi + STATE_9D520_W4]
    movsx eax, word [nosplit eax*2 + STATE_8F210_W4]
    shl eax, 7
    mov edx, dword [edi + STATE_9D518_W4]
    sub edx, eax
    push edx
    push dword [edi + STATE_9D514_W4]
    push dword [edi + STATE_9D510_W4]
    movsx edx, word [esp + 0x14]
    movsx ecx, word [nosplit edx*2 + STATE_AE34_W2]
    shl edx, 2
    mov dword [esp + 0x20], edx
    mov ebx, dword [edx + STATE_705C_W2]
    mov edx, dword [edx + STATE_7054_W2]
    mov eax, dword [esp + 0x20]
    mov eax, dword [eax + STATE_704C_W2]
    call FUNCTION_1AACE
    cmp eax, 1
    jne near .branch_30fc
    call FUNCTION_2524E
    test al, 3
    jne near .branch_30fc
    mov eax, dword [esp + 0x14]
    mov word [eax + STATE_7074_W2], 0
    or byte [edi + STATE_9D51C_W4], 0x80
    mov eax, dword [esp + 0xc]
    add word [eax + STATE_99A10_W4], 0x14
    mov edx, dword [esp + 0x10]
    mov edx, dword [edx + STATE_7054_W2]
    sub edx, dword [edi + STATE_9D514_W4]
    mov eax, dword [esp + 0x10]
    mov eax, dword [eax + STATE_704C_W2]
    sub eax, dword [edi + STATE_9D510_W4]
    call FUNCTION_16FE3
    mov word [edi + STATE_9D522_W4], ax
    jmp near .branch_30fc
.branch_3053:
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [esi*4 + STATE_787C_W2]
    cmp edx, 0x78
    jle near .branch_30fc
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    movsx eax, word [esp + 4]
    mov edx, dword [eax*4 + STATE_7054_W2]
    sub edx, dword [edi + STATE_9D514_W4]
    mov eax, dword [eax*4 + STATE_704C_W2]
    sub eax, dword [edi + STATE_9D510_W4]
    call FUNCTION_16FE3
    mov word [edi + STATE_9D522_W4], ax
    lea eax, [esi + esi]
    cmp word [eax + STATE_7074_W2], 1
    jne short .branch_30ba
    mov dx, word [edi + STATE_9D522_W4]
    sub edx, strict dword 0x200
    jmp short .branch_30ce
.branch_30ba:
    cmp word [eax + STATE_7074_W2], 2
    jne short .branch_30e1
    mov dx, word [edi + STATE_9D522_W4]
    add dh, 2
.branch_30ce:
    movzx ax, cl
    shl eax, 7
    add eax, edx
    and ah, 7
    mov word [edi + STATE_9D522_W4], ax
.branch_30e1:
    shl dword [esp + 8], 5
    call FUNCTION_2524E
    add dword [esp + 8], eax
.branch_30ef:
    mov edx, dword [STATE_AF10_W2]
    mov dword [esi*4 + STATE_787C_W2], edx
.branch_30fc:
    cmp word [esp + 0x20], 0
    je near .branch_3197
    mov eax, esi
    shl esi, 2
    add esi, eax
    shl esi, 3
    lea edx, [byte ebp + ebp + 0]
    cmp dword [esp + 0x18], 4
    jle near .branch_2c87
    jmp near .branch_2ca1
.branch_3126:
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    movsx eax, word [edx + STATE_9D522_W4]
    movsx ebx, word [esp]
    add eax, strict dword 0xc80
    sub eax, ebx
    and eax, strict dword 0x7ff
    sar eax, 8
    and eax, 7
    mov dword [esp + 0x18], eax
    lea esi, [byte ebp + ebp + 0]
    cmp eax, 3
    jg short .branch_3177
    mov eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_99A10_W4], ax
    and byte [edx + STATE_9D51C_W4], 0xfb
    jmp short .branch_3197
.branch_3177:
    mov eax, 8
    sub eax, dword [esp + 0x18]
    add eax, strict dword 3
    xor ah, ah
    and al, 4
    add word [esi + STATE_99A10_W4], ax
    or byte [edx + STATE_9D51C_W4], 4
.branch_3197:
    inc ebp
.branch_3198:
    cmp ebp, dword [STATE_EDC08_W4]
    jl near .branch_28ae
.branch_31a4:
    add esp, 0x24
    jmp near FUNCTION_112E
.branch_31ac:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x20
    mov ax, word [STATE_EECCE_W4]
.branch_31bb:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_33f8
    add eax, eax
    movsx edx, word [eax + STATE_AE34_W2]
    shl edx, 5
    mov edx, dword [edx + STATE_C552C_W4]
    and edx, strict dword 0xffff
    cmp edx, 1
    jne near .branch_32b2
    xor edi, edi
    jmp short .branch_3238
.branch_31f2:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov ebx, dword [eax + STATE_C552C_W4]
    or bx, 0xffff
    mov eax, edi
    shl eax, 5
    mov edx, dword [eax + STATE_C552C_W4]
    or dx, 0xffff
    cmp edx, ebx
    jne short .branch_3237
    mov eax, dword [eax + STATE_C552C_W4]
    and eax, strict dword 0xffff
    cmp eax, 1
    je short .branch_3237
    movsx eax, di
    call FUNCTION_14FA
.branch_3237:
    inc edi
.branch_3238:
    movsx eax, word [STATE_EECDA_W4]
    cmp edi, eax
    jl short .branch_31f2
    movsx edi, word [STATE_EE470_W4]
.branch_324a:
    cmp edi, -1
    je short .branch_3293
    movsx edx, word [nosplit edi*2 + STATE_92A10_W4]
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov ecx, dword [eax + STATE_C552C_W4]
    or cx, 0xffff
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov eax, dword [eax*8 + STATE_9D530_W4]
    or ax, strict word 0xffff
    cmp eax, ecx
    jne short .branch_328f
    movsx eax, di
    call FUNCTION_1FF7
.branch_328f:
    mov edi, edx
    jmp short .branch_324a
.branch_3293:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov dword [eax + STATE_C552C_W4], 0
    jmp near .branch_33d6
.branch_32b2:
    cmp edx, 2
    jne near .branch_3378
    mov dx, word [eax + STATE_AE34_W2]
    cmp dx, word [eax + STATE_AE30_W2]
    je near .branch_3378
    xor edi, edi
    jmp short .branch_3319
.branch_32d3:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov edx, dword [eax + STATE_C552C_W4]
    or dx, 0xffff
    mov eax, edi
    shl eax, 5
    mov ebx, dword [eax + STATE_C552C_W4]
    or bx, 0xffff
    cmp ebx, edx
    jne short .branch_3318
    mov eax, dword [eax + STATE_C552C_W4]
    and eax, strict dword 0xffff
    cmp eax, 1
    je short .branch_3318
    movsx eax, di
    call FUNCTION_14FA
.branch_3318:
    inc edi
.branch_3319:
    movsx eax, word [STATE_EECDA_W4]
    cmp edi, eax
    jl short .branch_32d3
    movsx edi, word [STATE_EE470_W4]
.branch_332b:
    cmp edi, -1
    je near .branch_33d6
    movsx edx, word [nosplit edi*2 + STATE_92A10_W4]
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov ecx, dword [eax + STATE_C552C_W4]
    or cx, 0xffff
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov eax, dword [eax*8 + STATE_9D530_W4]
    or ax, strict word 0xffff
    cmp eax, ecx
    jne short .branch_3374
    movsx eax, di
    call FUNCTION_1FF7
.branch_3374:
    mov edi, edx
    jmp short .branch_332b
.branch_3378:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov eax, dword [eax + STATE_C552C_W4]
    and eax, strict dword 0xffff
    cmp eax, 0x63
    jne short .branch_33aa
    mov byte [STATE_EECF9_W4], 0xf
    mov word [STATE_151D_W2], 1
    jmp short .branch_33d6
.branch_33aa:
    cmp eax, 0x62
    jne short .branch_33c1
    mov byte [STATE_EECF9_W4], 0xf
    mov word [STATE_151D_W2], 2
    jmp short .branch_33d6
.branch_33c1:
    cmp eax, 0x61
    jne short .branch_33d6
    mov byte [STATE_EECF9_W4], 0xf
    mov word [STATE_151D_W2], 3
.branch_33d6:
    movsx eax, word [esp + 0x1c]
    mov dx, word [nosplit eax*2 + STATE_AE34_W2]
    mov word [nosplit eax*2 + STATE_AE30_W2], dx
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_31bb
.branch_33f8:
    xor edi, edi
    jmp near .branch_3476
.branch_33ff:
    mov ax, word [nosplit edi*2 + STATE_6D34_W2]
    mov dword [esp + 0x14], eax
    mov eax, dword [STATE_ADF0_W2]
    and eax, 0x7f
    sar eax, 2
    mov dword [esp + 0xc], eax
    cmp eax, 0x10
    jl short .branch_342c
    mov eax, 0x1f
    sub eax, dword [esp + 0xc]
    mov dword [esp + 0xc], eax
.branch_342c:
    movsx eax, word [esp + 0x14]
    shl eax, 5
    mov dl, byte [esp + 0xc]
    mov byte [eax + STATE_C5517_W4], dl
    mov byte [eax + STATE_C5523_W4], dl
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C5512_W4]
    dec ecx
    movsx edx, dx
    mov bl, byte [esp + 0xc]
    jmp short .branch_346e
.branch_3462:
    mov eax, edx
    shl eax, 5
    mov byte [eax + STATE_CD51B_W4], bl
    inc edx
.branch_346e:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_3462
    inc edi
.branch_3476:
    movsx eax, word [STATE_B182_W2]
    cmp edi, eax
    jl near .branch_33ff
    xor edi, edi
    jmp near .branch_3503
.branch_348c:
    mov ax, word [nosplit edi*2 + STATE_6D74_W2]
    mov dword [esp + 0x14], eax
    mov eax, dword [STATE_ADF0_W2]
    and eax, 0x7f
    sar eax, 2
    mov dword [esp + 0xc], eax
    cmp eax, 0x10
    jl short .branch_34b9
    mov eax, 0x1f
    sub eax, dword [esp + 0xc]
    mov dword [esp + 0xc], eax
.branch_34b9:
    movsx eax, word [esp + 0x14]
    shl eax, 5
    mov dl, byte [esp + 0xc]
    mov byte [eax + STATE_C5517_W4], dl
    mov byte [eax + STATE_C5523_W4], dl
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C5512_W4]
    dec ecx
    movsx edx, dx
    mov bl, byte [esp + 0xc]
    jmp short .branch_34fb
.branch_34ef:
    mov eax, edx
    shl eax, 5
    mov byte [eax + STATE_CD51B_W4], bl
    inc edx
.branch_34fb:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_34ef
    inc edi
.branch_3503:
    movsx eax, word [STATE_B184_W2]
    cmp edi, eax
    jl near .branch_348c
    mov ax, word [STATE_EECCE_W4]
.branch_3518:
    mov dword [esp + 0x1c], eax
    movsx edi, word [esp + 0x1c]
    cmp edi, -1
    je near .branch_3744
    lea eax, [edi + edi]
    movsx edx, word [eax + STATE_AE34_W2]
    shl edx, 5
    cmp dword [edx + STATE_C552C_W4], 0xa
    jne near .branch_3729
    cmp word [eax + STATE_ADF8_W2], 0
    jne near .branch_3732
    mov edx, dword [edi*4 + STATE_7054_W2]
    mov eax, dword [edi*4 + STATE_704C_W2]
    call .branch_aa5c
    mov edx, eax
    mov eax, STATE_301_W2
    call FUNCTION_21F35
    xor edi, edi
    movsx ebx, word [STATE_B184_W2]
    jmp short .branch_35b5
.branch_357c:
    movsx eax, word [esp + 0x1c]
    add eax, eax
    lea edx, [edi + edi]
    mov cx, word [edx + STATE_6D74_W2]
    cmp cx, word [eax + STATE_AE34_W2]
    jne short .branch_35b4
    dec ebx
    cmp edi, ebx
    jne short .branch_35ab
    mov dx, word [STATE_6D74_W2]
.branch_35a2:
    mov word [eax + STATE_AE34_W2], dx
    jmp short .branch_35b9
.branch_35ab:
    mov dx, word [edx + STATE_6D76_W2]
    jmp short .branch_35a2
.branch_35b4:
    inc edi
.branch_35b5:
    cmp edi, ebx
    jl short .branch_357c
.branch_35b9:
    movsx eax, word [esp + 0x1c]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C5512_W4]
    dec ecx
    mov dword [esp + 4], 0
    mov dword [esp], 0
    movsx edx, dx
    jmp short .branch_3617
.branch_35f2:
    mov ebx, edx
    shl ebx, 5
    mov eax, dword [ebx + STATE_CD510_W4]
    add dword [esp + 4], eax
    mov eax, dword [ebx + STATE_CD514_W4]
    add dword [esp], eax
    cmp word [ebx + STATE_CD524_W4], 0
    jl short .branch_3616
    mov edi, edx
.branch_3616:
    inc edx
.branch_3617:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_35f2
    movsx edx, word [esp + 0x18]
    sub eax, edx
    lea ebx, [eax + 1]
    mov eax, dword [esp + 4]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    movsx esi, word [esp + 0x1c]
    mov ecx, esi
    mov dword [esi*4 + STATE_704C_W2], eax
    mov eax, dword [esp]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esi*4 + STATE_7054_W2], eax
    add esi, esi
    movsx eax, word [esi + STATE_AE34_W2]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0x2000
    mov dword [ecx*4 + STATE_705C_W2], eax
    mov ebx, STATE_AE34_W2
    add ebx, esi
    mov edx, dword [ecx*4 + STATE_7054_W2]
    mov eax, dword [ecx*4 + STATE_704C_W2]
    call FUNCTION_1CB9B
    shl edi, 5
    movsx eax, word [edi + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [edi + STATE_CD510_W4]
    add edx, dword [eax + STATE_CD510_W4]
    sar edx, 1
    mov dword [esp + 4], edx
    mov edx, dword [edi + STATE_CD514_W4]
    add edx, dword [eax + STATE_CD514_W4]
    sar edx, 1
    mov dword [esp], edx
    sub edx, dword [ecx*4 + STATE_7054_W2]
    mov eax, dword [esp + 4]
    sub eax, dword [ecx*4 + STATE_704C_W2]
    call FUNCTION_16FE3
    mov word [esi + STATE_AE10_W2], ax
    mov edi, dword [ecx*4 + STATE_705C_W2]
    add edi, strict dword 0x2000
    mov ebx, dword [ecx*4 + STATE_7054_W2]
    mov edx, dword [ecx*4 + STATE_704C_W2]
    movsx eax, word [esi + STATE_AE2C_W2]
    mov ecx, edi
    call FUNCTION_1A28A
    movsx edx, word [esi + STATE_AE2C_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [esi + STATE_AE10_W2]
    mov word [eax*8 + STATE_9D522_W4], dx
    mov word [esi + STATE_ADF8_W2], 1
    jmp short .branch_3732
.branch_3729:
    mov word [eax + STATE_ADF8_W2], 0
.branch_3732:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_3518
.branch_3744:
    xor edi, edi
    jmp short .branch_3795
.branch_3748:
    mov ax, word [nosplit edi*2 + STATE_6D14_W2]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C5512_W4]
    dec ecx
    movsx edx, dx
    jmp short .branch_378d
.branch_3772:
    mov eax, dword [STATE_ADF0_W2]
    sar eax, 2
    and eax, strict dword 0xff
    mov bl, al
    mov eax, edx
    shl eax, 5
    mov byte [eax + STATE_CD51E_W4], bl
    inc edx
.branch_378d:
    movsx eax, cx
    cmp edx, eax
    jle short .branch_3772
    inc edi
.branch_3795:
    movsx eax, word [STATE_B180_W2]
    cmp edi, eax
    jl short .branch_3748
    xor edi, edi
    jmp short .branch_37be
.branch_37a4:
    mov dl, byte [STATE_ADF0_W2]
    not dl
    movsx eax, word [nosplit edi*2 + STATE_6CF4_W2]
    shl eax, 5
    mov byte [eax + STATE_CD51F_W4], dl
    inc edi
.branch_37be:
    movsx eax, word [STATE_B17E_W2]
    cmp edi, eax
    jl short .branch_37a4
    xor edi, edi
    jmp short .branch_37f4
.branch_37cd:
    mov eax, dword [STATE_ADF0_W2]
    sar eax, 2
    and eax, strict dword 0xff
    mov dl, al
    movsx eax, word [nosplit edi*2 + STATE_6194_W2]
    shl eax, 5
    mov byte [eax + STATE_C5521_W4], dl
    mov byte [eax + STATE_C5522_W4], dl
    inc edi
.branch_37f4:
    movsx eax, word [STATE_B17C_W2]
    cmp edi, eax
    jl short .branch_37cd
    xor edi, edi
    jmp near .branch_3a39
.branch_3806:
    lea eax, [edi + edi]
    mov dx, word [eax + STATE_6174_W2]
    mov dword [esp + 0x14], edx
    movsx edx, dx
    shl edx, 5
    mov bx, word [edx + STATE_C5510_W4]
    mov dword [esp + 0x18], ebx
    mov ecx, ebx
    add cx, word [edx + STATE_C5512_W4]
    dec ecx
    movsx edx, bx
    shl edx, 5
    movsx ebx, word [eax + STATE_6114_W2]
    add ebx, dword [edx + STATE_CD510_W4]
    cmp ebx, dword [edi*4 + STATE_61F4_W2]
    jge short .branch_3854
    mov word [eax + STATE_6114_W2], 0x10
.branch_3854:
    movsx edx, word [esp + 0x18]
    shl edx, 5
    lea eax, [edi + edi]
    movsx ebx, word [eax + STATE_60F4_W2]
    add ebx, dword [edx + STATE_CD514_W4]
    cmp ebx, dword [edi*4 + STATE_6274_W2]
    jge short .branch_387e
    mov word [eax + STATE_60F4_W2], 0x10
.branch_387e:
    movsx edx, word [esp + 0x18]
    shl edx, 5
    lea eax, [edi + edi]
    movsx ebx, word [eax + STATE_6114_W2]
    add ebx, dword [edx + STATE_CD510_W4]
    cmp ebx, dword [edi*4 + STATE_6234_W2]
    jle short .branch_38a8
    mov word [eax + STATE_6114_W2], 0xfff0
.branch_38a8:
    movsx edx, word [esp + 0x18]
    shl edx, 5
    lea eax, [edi + edi]
    movsx ebx, word [eax + STATE_60F4_W2]
    add ebx, dword [edx + STATE_CD514_W4]
    cmp ebx, dword [edi*4 + STATE_62B4_W2]
    jle short .branch_38d2
    mov word [eax + STATE_60F4_W2], 0xfff0
.branch_38d2:
    movsx eax, word [esp + 0x18]
    mov dword [esp + 0xc], eax
    jmp short .branch_390d
.branch_38dd:
    mov edx, dword [esp + 0xc]
    shl edx, 5
    movsx ebx, word [eax + STATE_60F4_W2]
    add ebx, dword [edx + STATE_CD514_W4]
    movsx eax, word [eax + STATE_6114_W2]
    mov edx, dword [edx + STATE_CD510_W4]
    add edx, eax
    mov eax, dword [esp + 0xc]
    call FUNCTION_1BADC
    inc dword [esp + 0xc]
.branch_390d:
    movsx edx, cx
    lea eax, [edi + edi]
    cmp edx, dword [esp + 0xc]
    jge short .branch_38dd
    movsx edx, word [esp + 0x14]
    shl edx, 5
    movsx ecx, word [eax + STATE_6114_W2]
    sar ecx, 2
    movzx ebx, byte [edx + STATE_C5521_W4]
    sub ebx, ecx
    mov byte [edx + STATE_C5521_W4], bl
    movsx ebx, word [eax + STATE_60F4_W2]
    sar ebx, 2
    movzx eax, byte [edx + STATE_C5522_W4]
    sub eax, ebx
    mov byte [edx + STATE_C5522_W4], al
    mov eax, dword [edx + STATE_C5524_W4]
    mov dword [esp + 0xc], eax
    mov eax, dword [STATE_ADF0_W2]
    shl eax, 4
    and eax, strict dword 0x7ff
    movsx ebx, word [nosplit eax*2 + STATE_9C410_W4]
    sar ebx, 3
    add ebx, dword [edi*4 + STATE_5FB4_W2]
    mov dword [edx + STATE_C5524_W4], ebx
    mov ax, word [STATE_EECCE_W4]
.branch_3988:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_3a38
    lea esi, [eax + eax]
    mov dx, word [esi + STATE_AE34_W2]
    cmp dx, word [esp + 0x14]
    jne short .branch_3a26
    movsx ebx, word [nosplit edi*2 + STATE_6114_W2]
    add dword [eax*4 + STATE_704C_W2], ebx
    movsx edx, word [nosplit edi*2 + STATE_60F4_W2]
    add dword [eax*4 + STATE_7054_W2], edx
    movsx edx, word [esp + 0x14]
    shl edx, 5
    mov edx, dword [edx + STATE_C5524_W4]
    sub edx, dword [esp + 0xc]
    add dword [eax*4 + STATE_705C_W2], edx
    mov ecx, dword [eax*4 + STATE_705C_W2]
    add ecx, strict dword 0x2000
    mov ebx, dword [eax*4 + STATE_7054_W2]
    mov edx, dword [eax*4 + STATE_704C_W2]
    movsx eax, word [esi + STATE_AE2C_W2]
    call FUNCTION_1A28A
    movsx edx, word [esi + STATE_AE2C_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [esi + STATE_AE10_W2]
    mov word [eax*8 + STATE_9D522_W4], dx
.branch_3a26:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_3988
.branch_3a38:
    inc edi
.branch_3a39:
    movsx eax, word [STATE_B17A_W2]
    cmp edi, eax
    jl near .branch_3806
    xor edi, edi
    jmp near .branch_3c9d
.branch_3a4f:
    lea eax, [edi + edi]
    cmp word [eax + STATE_6074_W2], 0
    je near .branch_3c9c
    mov ax, word [eax + STATE_5FF4_W2]
    mov dword [esp + 0x10], eax
    mov dword [esp + 0xc], 0
    jmp short .branch_3ad3
.branch_3a75:
    lea ecx, [edi + edi]
    mov ax, word [ecx + STATE_5FF4_W2]
    add ah, 8
    add ax, word [ecx + STATE_6074_W2]
    and ah, 7
    mov word [ecx + STATE_5FF4_W2], ax
    cmp ax, word [ecx + STATE_6134_W2]
    jne short .branch_3ab3
    mov eax, 0x15
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    mov word [ecx + STATE_6074_W2], 0
.branch_3ab3:
    lea eax, [edi + edi]
    mov dx, word [eax + STATE_5FF4_W2]
    cmp dx, word [eax + STATE_6034_W2]
    jne short .branch_3acf
    mov word [eax + STATE_6074_W2], 0
.branch_3acf:
    inc dword [esp + 0xc]
.branch_3ad3:
    movzx eax, byte [STATE_B31E_W2]
    shl eax, 2
    cmp eax, dword [esp + 0xc]
    jg short .branch_3a75
    mov esi, 1
.branch_3ae8:
    mov edx, edi
    shl edx, 4
    mov eax, esi
    movsx eax, word [nosplit edx + eax*2 + STATE_62F4_W2]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    lea edx, [eax + 4]
    push edx
    push eax
    lea ebp, [edi + edi]
    movsx eax, word [ebp + STATE_5FF4_W2]
    push eax
    mov eax, edi
    shl eax, 5
    mov edx, esi
    mov ecx, dword [eax + edx*4 + STATE_68F4_W2]
    mov ebx, dword [eax + edx*4 + STATE_64F4_W2]
    mov edx, dword [eax + STATE_68F4_W2]
    mov eax, dword [eax + STATE_64F4_W2]
    call FUNCTION_1CC51
    inc esi
    cmp esi, 3
    jle short .branch_3ae8
    cmp word [ebp + STATE_6074_W2], 0
    je near .branch_3c9c
    mov ax, word [STATE_EECCE_W4]
.branch_3b4f:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_3c9c
    mov ax, word [nosplit eax*2 + STATE_AE34_W2]
    cmp ax, word [nosplit edi*2 + STATE_61B4_W2]
    jne near .branch_3c8a
    mov dword [esp + 8], 1
    mov esi, 1
.branch_3b84:
    mov eax, edi
    shl eax, 4
    mov edx, esi
    movsx edx, word [nosplit eax + edx*2 + STATE_62F4_W2]
    shl edx, 5
    movsx eax, word [esp + 0x1c]
    mov ebx, dword [edx + STATE_CD510_W4]
    sub ebx, dword [eax*4 + STATE_704C_W2]
    add ebx, 0x40
    mov dword [esp + 4], ebx
    mov ebx, dword [edx + STATE_CD514_W4]
    sub ebx, dword [eax*4 + STATE_7054_W2]
    add ebx, 0x40
    mov dword [esp], ebx
    movsx edx, word [edx + STATE_CD518_W4]
    shl edx, 5
    mov ebx, dword [edx + STATE_CD510_W4]
    sub ebx, dword [eax*4 + STATE_704C_W2]
    add ebx, 0x40
    mov edx, dword [edx + STATE_CD514_W4]
    sub edx, dword [eax*4 + STATE_7054_W2]
    lea ecx, [edx + 0x40]
    push strict dword 0x80
    mov eax, dword [esp + 8]
    mov edx, dword [esp + 4]
    call FUNCTION_168D9
    cmp eax, 1
    je short .branch_3c14
    inc esi
    cmp esi, 3
    jle near .branch_3b84
    cmp dword [esp + 8], 0
    jne short .branch_3c8a
.branch_3c14:
    mov edx, dword [esp + 0x10]
    mov word [nosplit edi*2 + STATE_5FF4_W2], dx
    mov esi, 1
.branch_3c25:
    mov edx, edi
    shl edx, 4
    mov eax, esi
    movsx eax, word [nosplit edx + eax*2 + STATE_62F4_W2]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    lea edx, [eax + 4]
    push edx
    push eax
    lea ebp, [edi + edi]
    movsx eax, word [ebp + STATE_5FF4_W2]
    push eax
    mov eax, edi
    shl eax, 5
    mov edx, esi
    mov ecx, dword [eax + edx*4 + STATE_68F4_W2]
    mov ebx, dword [eax + edx*4 + STATE_64F4_W2]
    mov edx, dword [eax + STATE_68F4_W2]
    mov eax, dword [eax + STATE_64F4_W2]
    call FUNCTION_1CC51
    inc esi
    cmp esi, 3
    jle short .branch_3c25
    mov ax, word [ebp + STATE_6074_W2]
    neg eax
    mov word [ebp + STATE_6074_W2], ax
    jmp short .branch_3c9c
.branch_3c8a:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_3b4f
.branch_3c9c:
    inc edi
.branch_3c9d:
    movsx eax, word [STATE_B178_W2]
    cmp edi, eax
    jl near .branch_3a4f
    xor edi, edi
    jmp near .branch_3ea9
.branch_3cb3:
    movsx edx, word [nosplit edi*2 + STATE_5F94_W2]
    shl edx, 5
    mov dx, word [edx + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov bx, word [nosplit edi*2 + STATE_58EC_W2]
    add bh, 8
    movzx dx, byte [STATE_B31E_W2]
    shl edx, 2
    sub ebx, edx
    mov edx, ebx
    and dh, 7
    mov word [nosplit edi*2 + STATE_58EC_W2], dx
    xor esi, esi
.branch_3cf0:
    mov eax, esp
    push eax
    lea eax, [esp + 8]
    push eax
    movsx eax, word [nosplit edi*2 + STATE_58EC_W2]
    push eax
    mov edx, edi
    shl edx, 2
    sub edx, edi
    shl edx, 4
    mov eax, esi
    mov ecx, dword [edx + eax*4 + STATE_5A34_W2]
    mov ebx, dword [edx + eax*4 + STATE_5974_W2]
    mov edx, dword [edi*4 + STATE_5904_W2]
    mov eax, dword [edi*4 + STATE_58F4_W2]
    call FUNCTION_1CC51
    movsx eax, word [esp + 0x18]
    add eax, esi
    mov edx, dword [esp + 4]
    mov ebx, dword [esp]
    call FUNCTION_1BADC
    inc esi
    cmp esi, 0xc
    jl short .branch_3cf0
    mov ax, word [STATE_EECCE_W4]
.branch_3d4d:
    mov dword [esp + 0x1c], eax
    movsx eax, word [esp + 0x1c]
    cmp eax, -1
    je near .branch_3ea8
    add eax, eax
    mov bx, word [eax + STATE_AE34_W2]
    cmp bx, word [nosplit edi*2 + STATE_5F94_W2]
    je short .branch_3d87
    movsx edx, word [esp + 0x18]
    shl edx, 5
    cmp bx, word [edx + STATE_CD524_W4]
    jne near .branch_3e96
.branch_3d87:
    mov ebp, 0x100
.branch_3d8c:
    mov dword [esp + 8], 1
    xor esi, esi
.branch_3d96:
    movsx edx, word [esp + 0x18]
    add edx, esi
    shl edx, 5
    movsx eax, word [esp + 0x1c]
    mov ebx, dword [edx + STATE_CD510_W4]
    sub ebx, dword [eax*4 + STATE_704C_W2]
    add ebx, 0x40
    mov dword [esp + 4], ebx
    mov ebx, dword [edx + STATE_CD514_W4]
    sub ebx, dword [eax*4 + STATE_7054_W2]
    add ebx, 0x40
    mov dword [esp], ebx
    movsx edx, word [edx + STATE_CD518_W4]
    shl edx, 5
    mov ebx, dword [edx + STATE_CD510_W4]
    sub ebx, dword [eax*4 + STATE_704C_W2]
    add ebx, 0x40
    mov edx, dword [edx + STATE_CD514_W4]
    sub edx, dword [eax*4 + STATE_7054_W2]
    lea ecx, [edx + 0x40]
    push strict dword 0x80
    mov eax, dword [esp + 8]
    mov edx, dword [esp + 4]
    call FUNCTION_168D9
    cmp eax, 1
    jne short .branch_3e7d
    mov dx, word [nosplit edi*2 + STATE_58EC_W2]
    inc edx
    and dh, 7
    mov word [nosplit edi*2 + STATE_58EC_W2], dx
    xor esi, esi
.branch_3e23:
    mov eax, esp
    push eax
    lea eax, [esp + 8]
    push eax
    movsx eax, word [nosplit edi*2 + STATE_58EC_W2]
    push eax
    mov eax, edi
    shl eax, 2
    sub eax, edi
    shl eax, 4
    mov edx, esi
    mov ecx, dword [eax + edx*4 + STATE_5A34_W2]
    mov ebx, dword [eax + edx*4 + STATE_5974_W2]
    mov edx, dword [edi*4 + STATE_5904_W2]
    mov eax, dword [edi*4 + STATE_58F4_W2]
    call FUNCTION_1CC51
    movsx eax, word [esp + 0x18]
    add eax, esi
    mov edx, dword [esp + 4]
    mov ebx, dword [esp]
    call FUNCTION_1BADC
    inc esi
    cmp esi, 0xc
    jl short .branch_3e23
    dec ebp
    jmp short .branch_3e8e
.branch_3e7d:
    inc esi
    cmp esi, 0xc
    jl near .branch_3d96
    cmp dword [esp + 8], 0
    jne short .branch_3e96
.branch_3e8e:
    test ebp, ebp
    jg near .branch_3d8c
.branch_3e96:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_3d4d
.branch_3ea8:
    inc edi
.branch_3ea9:
    movsx eax, word [STATE_B176_W2]
    cmp edi, eax
    jl near .branch_3cb3
    xor edi, edi
    jmp near .branch_42d8
.branch_3ebf:
    mov eax, edi
    shl eax, 8
    mov ax, word [eax + STATE_5B94_W2]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C5512_W4]
    dec ecx
    movsx esi, dx
    jmp short .branch_3f3f
.branch_3eed:
    mov eax, esi
    shl eax, 5
    mov edx, edi
    shl edx, 2
    mov ebx, dword [eax + STATE_CD510_W4]
    cmp ebx, dword [edx + STATE_5924_W2]
    jle short .branch_3f3e
    mov ebx, dword [eax + STATE_CD514_W4]
    cmp ebx, dword [edx + STATE_5944_W2]
    jle short .branch_3f3e
    mov ebx, dword [eax + STATE_CD510_W4]
    cmp ebx, dword [edx + STATE_5934_W2]
    jge short .branch_3f3e
    mov ebx, dword [eax + STATE_CD514_W4]
    cmp ebx, dword [edx + STATE_5954_W2]
    jge short .branch_3f3e
    mov edx, dword [edx + STATE_5964_W2]
    and dl, 0xfc
    add dword [eax + STATE_CD510_W4], edx
.branch_3f3e:
    inc esi
.branch_3f3f:
    movsx eax, cx
    cmp esi, eax
    jle short .branch_3eed
    mov dword [esp + 0xc], 1
    jmp near .branch_3fdd
.branch_3f53:
    mov eax, edi
    shl eax, 8
    mov edx, dword [esp + 0xc]
    mov ax, word [nosplit eax + edx*2 + STATE_5B94_W2]
    mov dword [esp + 0x14], eax
    cwde
    shl eax, 5
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x18], edx
    mov ecx, edx
    add cx, word [eax + STATE_C5512_W4]
    dec ecx
    movsx esi, dx
    jmp short .branch_3f9c
.branch_3f86:
    mov eax, esi
    shl eax, 5
    mov edx, dword [edi*4 + STATE_5964_W2]
    and dl, 0xfc
    add dword [eax + STATE_CD510_W4], edx
    inc esi
.branch_3f9c:
    movsx eax, cx
    cmp esi, eax
    jle short .branch_3f86
    movsx edx, word [esp + 0x14]
    movsx edx, word [nosplit edx*2 + STATE_EDC6E_W4]
.branch_3fb0:
    cmp edx, -1
    je short .branch_3fd9
    movsx esi, word [nosplit edx*2 + STATE_89210_W4]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov edx, dword [edi*4 + STATE_5964_W2]
    and dl, 0xfc
    add dword [eax*8 + STATE_9D510_W4], edx
    mov edx, esi
    jmp short .branch_3fb0
.branch_3fd9:
    inc dword [esp + 0xc]
.branch_3fdd:
    movsx eax, word [nosplit edi*2 + STATE_5FAC_W2]
    cmp eax, dword [esp + 0xc]
    jg near .branch_3f53
    mov ax, word [STATE_EECCE_W4]
.branch_3ff5:
    mov dword [esp + 0x1c], eax
    movsx ebx, word [esp + 0x1c]
    mov edx, edi
    shl edx, 2
    cmp ebx, -1
    je near .branch_40e7
    lea esi, [ebx + ebx]
    mov eax, edi
    shl eax, 8
    mov cx, word [esi + STATE_AE34_W2]
    cmp cx, word [eax + STATE_5B94_W2]
    je near .branch_40d5
    movsx ecx, cx
    shl ecx, 5
    movsx eax, word [eax + STATE_5B94_W2]
    shl eax, 5
    mov ecx, dword [ecx + STATE_C5524_W4]
    cmp ecx, dword [eax + STATE_C5524_W4]
    je near .branch_40d5
    mov eax, ebx
    shl eax, 2
    mov ebx, dword [eax + STATE_704C_W2]
    cmp ebx, dword [edx + STATE_5924_W2]
    jle near .branch_40d5
    mov ebx, dword [eax + STATE_7054_W2]
    cmp ebx, dword [edx + STATE_5944_W2]
    jle short .branch_40d5
    mov ebx, dword [eax + STATE_704C_W2]
    cmp ebx, dword [edx + STATE_5934_W2]
    jge short .branch_40d5
    mov ebx, dword [eax + STATE_7054_W2]
    cmp ebx, dword [edx + STATE_5954_W2]
    jge short .branch_40d5
    mov edx, dword [edx + STATE_5964_W2]
    and dl, 0xfc
    add dword [eax + STATE_704C_W2], edx
    mov ecx, dword [eax + STATE_705C_W2]
    add ecx, strict dword 0x2000
    mov edx, dword [eax + STATE_704C_W2]
    movsx eax, word [esi + STATE_AE2C_W2]
    call FUNCTION_1A28A
    movsx edx, word [esi + STATE_AE2C_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [esi + STATE_AE10_W2]
    mov word [eax*8 + STATE_9D522_W4], dx
.branch_40d5:
    movsx eax, word [esp + 0x1c]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_3ff5
.branch_40e7:
    mov eax, dword [edx + STATE_5964_W2]
    and al, 0xfc
    add dword [edx + STATE_5F9C_W2], eax
    mov ebx, dword [edx + STATE_5B04_W2]
    mov eax, edi
    shl eax, 5
    mov esi, dword [eax + ebx*4 + STATE_5B14_W2]
    sub esi, dword [edx + STATE_5F9C_W2]
    mov eax, esi
    sar eax, 4
    test esi, esi
    jle short .branch_4135
    cmp esi, strict dword 0x800
    jle short .branch_4132
    cmp dword [edx + STATE_5964_W2], strict dword 0x80
    jge short .branch_4157
    inc dword [edx + STATE_5964_W2]
    jmp short .branch_4157
.branch_4132:
    inc eax
    jmp short .branch_4151
.branch_4135:
    jge short .branch_4157
    cmp esi, strict dword 0xfffff800
    jge short .branch_4150
    cmp dword [edx + STATE_5964_W2], -0x80
    jle short .branch_4157
    dec dword [edx + STATE_5964_W2]
    jmp short .branch_4157
.branch_4150:
    dec eax
.branch_4151:
    mov dword [edx + STATE_5964_W2], eax
.branch_4157:
    mov edx, edi
    shl edx, 2
    mov eax, dword [edx + STATE_5964_W2]
    sar eax, 2
    test eax, eax
    jne near .branch_42d7
    mov eax, esi
    call FUNCTION_252A4
    cmp eax, strict dword 0x800
    jge near .branch_42d7
    cmp dword [edx + STATE_5914_W2], strict dword 0x2d0
    jne short .branch_41e4
    mov dword [esp + 0xc], 1
    jmp short .branch_41d6
.branch_4195:
    mov eax, edi
    shl eax, 8
    mov edx, dword [esp + 0xc]
    mov ax, word [nosplit eax + edx*2 + STATE_5B94_W2]
    mov dword [esp + 0x14], eax
    cwde
    mov edx, eax
    shl edx, 5
    cmp dword [edx + STATE_C552C_W4], 0x11
    jne short .branch_41d2
    mov dword [edx + STATE_C552C_W4], 0x10
    call FUNCTION_14FA
    mov dword [edx + STATE_C552C_W4], 0x11
.branch_41d2:
    inc dword [esp + 0xc]
.branch_41d6:
    movsx eax, word [nosplit edi*2 + STATE_5FAC_W2]
    cmp eax, dword [esp + 0xc]
    jg short .branch_4195
.branch_41e4:
    mov eax, edi
    shl eax, 2
    cmp dword [eax + STATE_5914_W2], 0x78
    jl short .branch_425f
    movzx edx, byte [STATE_B31E_W2]
    mov eax, dword [eax + STATE_5914_W2]
    sub eax, edx
    cmp eax, 0x78
    jge short .branch_425f
    mov dword [esp + 0xc], 1
    jmp short .branch_4251
.branch_4210:
    mov edx, edi
    shl edx, 8
    mov eax, dword [esp + 0xc]
    mov ax, word [nosplit edx + eax*2 + STATE_5B94_W2]
    mov dword [esp + 0x14], eax
    cwde
    mov edx, eax
    shl edx, 5
    cmp dword [edx + STATE_C552C_W4], 0x11
    jne short .branch_424d
    mov dword [edx + STATE_C552C_W4], 0x10
    call FUNCTION_14FA
    mov dword [edx + STATE_C552C_W4], 0x11
.branch_424d:
    inc dword [esp + 0xc]
.branch_4251:
    movsx eax, word [nosplit edi*2 + STATE_5FAC_W2]
    cmp eax, dword [esp + 0xc]
    jg short .branch_4210
.branch_425f:
    mov eax, edi
    shl eax, 2
    movzx edx, byte [STATE_B31E_W2]
    sub dword [eax + STATE_5914_W2], edx
    cmp dword [eax + STATE_5914_W2], 0
    jge short .branch_42d7
    mov dword [eax + STATE_5914_W2], 0x2d0
    cmp dword [eax + STATE_5964_W2], 0
    jge short .branch_42a6
    dec dword [eax + STATE_5B04_W2]
    cmp dword [eax + STATE_5B04_W2], 0
    jge short .branch_42a6
    mov dword [eax + STATE_5B04_W2], 1
.branch_42a6:
    mov eax, edi
    shl eax, 2
    cmp dword [eax + STATE_5964_W2], 0
    jle short .branch_42d7
    inc dword [eax + STATE_5B04_W2]
    mov edx, dword [eax + STATE_5B04_W2]
    cmp edx, dword [eax + STATE_5AF4_W2]
    jl short .branch_42d7
    mov edx, dword [eax + STATE_5AF4_W2]
    sub edx, 2
    mov dword [eax + STATE_5B04_W2], edx
.branch_42d7:
    inc edi
.branch_42d8:
    movsx eax, word [STATE_B174_W2]
    cmp edi, eax
    jl near .branch_3ebf
    add esp, 0x20
    jmp near .branch_952c
.branch_42ef:
    push esi
    push edi
    sub esp, 8
    mov esi, edx
    mov dword [esp + 4], 0
    mov dword [esp], 0
    movsx edx, ax
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov edi, dword [edx*4 + STATE_704C_W2]
    sub edi, dword [eax*8 + STATE_9D510_W4]
    mov esi, dword [edx*4 + STATE_7054_W2]
    sub esi, dword [eax*8 + STATE_9D514_W4]
    mov eax, edi
    sub eax, dword [ebx]
    mov edx, esi
    sub edx, dword [ecx]
    cmp dword [ebx], 0
    jge short .branch_433f
    cmp eax, strict dword 0xfffffea2
    jl short .branch_434b
.branch_433f:
    cmp dword [ebx], 0
    jle short .branch_4353
    cmp eax, strict dword 0x15e
    jle short .branch_4353
.branch_434b:
    mov dword [esp + 4], 1
.branch_4353:
    cmp dword [ecx], 0
    jge short .branch_4360
    cmp edx, strict dword 0xfffffea2
    jl short .branch_436d
.branch_4360:
    cmp dword [ecx], 0
    jle short .branch_4374
    cmp edx, strict dword 0x15e
    jle short .branch_4374
.branch_436d:
    mov dword [esp], 1
.branch_4374:
    cmp word [esp + 4], 0
    jne short .branch_43bc
    test edi, edi
    jge short .branch_4388
    lea edx, [edi + 0x15e]
    jmp short .branch_438e
.branch_4388:
    lea edx, [edi - 0x15e]
.branch_438e:
    mov eax, dword [ebx]
    call FUNCTION_252A4
    cmp eax, dword [ebx]
    sete al
    movzx eax, al
    mov edi, eax
    mov eax, edx
    call FUNCTION_252A4
    cmp eax, edx
    sete al
    movzx eax, al
    cmp eax, edi
    je short .branch_43ba
    mov dword [ebx], 0
    jmp short .branch_43bc
.branch_43ba:
    mov dword [ebx], edx
.branch_43bc:
    cmp word [esp], 0
    jne short .branch_4403
    test esi, esi
    jge short .branch_43cf
    lea edx, [esi + 0x15e]
    jmp short .branch_43d5
.branch_43cf:
    lea edx, [esi - 0x15e]
.branch_43d5:
    mov eax, dword [ecx]
    call FUNCTION_252A4
    cmp eax, dword [ecx]
    sete al
    movzx eax, al
    mov ebx, eax
    mov eax, edx
    call FUNCTION_252A4
    cmp eax, edx
    sete al
    movzx eax, al
    cmp eax, ebx
    je short .branch_4401
    mov dword [ecx], 0
    jmp short .branch_4403
.branch_4401:
    mov dword [ecx], edx
.branch_4403:
    add esp, 8
    pop edi
    pop esi
    ret
.branch_4409:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x30
    mov dword [esp + 0x2c], 0
    movsx esi, word [STATE_EE472_W4]
.branch_4421:
    cmp esi, -1
    je near .branch_516f
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov ebp, 0x7fffffff
    mov ax, word [STATE_EECCE_W4]
    mov dword [esp + 0x28], eax
    mov dword [esp + 0x24], eax
    inc dword [esp + 0x2c]
.branch_444d:
    movsx eax, word [esp + 0x24]
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    cmp eax, -1
    je short .branch_44ad
    mov edx, eax
    shl edx, 2
    mov eax, dword [edi + STATE_9D510_W4]
    sub eax, dword [edx + STATE_704C_W2]
    call FUNCTION_252A4
    mov ebx, eax
    mov eax, dword [edi + STATE_9D514_W4]
    sub eax, dword [edx + STATE_7054_W2]
    call FUNCTION_252A4
    add eax, ebx
    cmp eax, ebp
    jge short .branch_449a
    mov ebp, eax
    mov eax, dword [esp + 0x24]
    mov dword [esp + 0x28], eax
.branch_449a:
    movsx eax, word [esp + 0x24]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    mov dword [esp + 0x24], eax
    jmp short .branch_444d
.branch_44ad:
    mov ax, word [edi + STATE_9D520_W4]
    cmp ax, strict word 0x700
    jb short .branch_44e1
    jbe near .branch_4620
    cmp ax, strict word 0x900
    jb short .branch_44db
    jbe near .branch_4620
    cmp ax, strict word 0xa00
.branch_44d0:
    je near .branch_4620
    jmp near .branch_5147
.branch_44db:
    cmp ax, strict word 0x800
    jmp short .branch_44d0
.branch_44e1:
    mov ebx, dword [esp + 0x2c]
    dec ebx
    cmp ax, strict word 0x582
    jb short .branch_44fd
    jbe near .branch_4da6
    cmp ax, strict word 0x600
    je short .branch_450c
    jmp near .branch_5147
.branch_44fd:
    cmp ax, strict word 0xe8
    je near .branch_4f9d
    jmp near .branch_5147
.branch_450c:
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    mov dword [edi + STATE_9D518_W4], eax
    cmp word [nosplit esi*2 + STATE_887C_W2], 0
    je near .branch_5147
    movsx eax, word [edi + STATE_9D522_W4]
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 9
    mov dword [esp + 4], eax
    mov ax, word [edi + STATE_9D522_W4]
    and ah, 7
    cwde
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 9
    mov dword [esp], eax
    movsx eax, word [esp + 0x28]
    mov dword [esp + 0x10], eax
    mov edx, esi
    lea ebx, [esp + 4]
    mov ecx, esp
    call .branch_42ef
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    mov dword [edi + STATE_9D518_W4], eax
    movzx eax, byte [STATE_B31E_W2]
    push eax
    push 2
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    mov eax, esi
    mov edx, dword [esp + 0x18]
    mov ebx, dword [esp + 0x14]
    xor ecx, ecx
    call FUNCTION_1A2F1
    test eax, eax
    je near .branch_5147
    call FUNCTION_2524E
    test al, 3
    jne short .branch_4607
    mov eax, dword [esp + 0x10]
    mov edx, dword [eax*4 + STATE_7054_W2]
    sub edx, dword [edi + STATE_9D514_W4]
    mov eax, dword [eax*4 + STATE_704C_W2]
    sub eax, dword [edi + STATE_9D510_W4]
    call FUNCTION_16FE3
    mov word [edi + STATE_9D522_W4], ax
    and byte [edi + STATE_9D51C_W4], 0xbf
    jmp near .branch_5147
.branch_4607:
    mov ax, word [edi + STATE_9D522_W4]
    add ah, 4
.branch_4611:
    and ah, 7
    mov word [edi + STATE_9D522_W4], ax
    jmp near .branch_5147
.branch_4620:
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    test byte [edi + STATE_9D51C_W4], 0x80
    je near .branch_4c77
    mov dx, word [edi + STATE_9D520_W4]
    lea eax, [esi + esi]
    cmp dx, strict word 0x800
    jb short .branch_466f
    jbe near .branch_47fc
    cmp dx, strict word 0x900
    jb near .branch_4c77
    jbe near .branch_497a
    cmp dx, strict word 0xa00
    je near .branch_4af5
    jmp near .branch_4c77
.branch_466f:
    cmp dx, strict word 0x700
    jne near .branch_4c77
    mov word [eax + STATE_7074_W2], 0
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 6
    call FUNCTION_1A566
    mov dword [esp + 0x14], eax
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [ebx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [ebx*8 + STATE_9D514_W4], eax
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0xe00
    mov dword [ebx*8 + STATE_9D518_W4], eax
    mov byte [ebx*8 + STATE_9D51C_W4], 0
    mov word [ebx*8 + STATE_9D520_W4], 0x730
    mov byte [ebx*8 + STATE_9D51D_W4], 0xec
    mov byte [ebx*8 + STATE_9D51E_W4], 0x20
    mov byte [ebx*8 + STATE_9D51F_W4], 0x20
    call FUNCTION_2524E
    mov edi, eax
    and edi, 3
    movsx ecx, word [esp + 0x28]
    mov edx, dword [ecx*4 + STATE_7054_W2]
    sub edx, dword [ebx*8 + STATE_9D514_W4]
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    call FUNCTION_16FE3
    add eax, edi
    add eax, strict dword 0x7f0
    and ah, 7
    mov word [ebx*8 + STATE_9D522_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D524_W4], ax
    movsx eax, word [ebx*8 + STATE_9D522_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D526_W4], ax
    mov edx, dword [ecx*4 + STATE_705C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9D518_W4]
    shl edx, 8
    mov eax, dword [ecx*4 + STATE_7054_W2]
    sub eax, dword [ebx*8 + STATE_9D514_W4]
    imul eax, eax
    mov dword [esp + 8], eax
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    imul eax, eax
    add eax, dword [esp + 8]
    call FUNCTION_170C9
    mov ecx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [ebx*8 + STATE_9D528_W4], ax
    mov word [ebx*8 + STATE_9D52A_W4], si
    mov dword [ebx*8 + STATE_9D530_W4], 0xfffffffc
    mov eax, 6
.branch_47f3:
    mov edx, dword [esp + 0x14]
    jmp near .branch_4c72
.branch_47fc:
    mov word [eax + STATE_7074_W2], 0
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 6
    call FUNCTION_1A566
    mov dword [esp + 0x14], eax
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [ebx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [ebx*8 + STATE_9D514_W4], eax
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0xc00
    mov dword [ebx*8 + STATE_9D518_W4], eax
    mov byte [ebx*8 + STATE_9D51C_W4], 0
    mov word [ebx*8 + STATE_9D520_W4], 0x830
    mov byte [ebx*8 + STATE_9D51D_W4], 0xec
    mov byte [ebx*8 + STATE_9D51E_W4], 0x40
    mov byte [ebx*8 + STATE_9D51F_W4], 0x40
    call FUNCTION_2524E
    mov edi, eax
    and edi, 1
    movsx ecx, word [esp + 0x28]
    mov edx, dword [ecx*4 + STATE_7054_W2]
    sub edx, dword [ebx*8 + STATE_9D514_W4]
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    call FUNCTION_16FE3
    add eax, edi
    add eax, strict dword 0x7f0
    and ah, 7
    mov word [ebx*8 + STATE_9D522_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D524_W4], ax
    movsx eax, word [ebx*8 + STATE_9D522_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D526_W4], ax
    mov edx, dword [ecx*4 + STATE_705C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9D518_W4]
    shl edx, 8
    mov eax, dword [ecx*4 + STATE_7054_W2]
    sub eax, dword [ebx*8 + STATE_9D514_W4]
    imul eax, eax
    mov dword [esp + 8], eax
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    imul eax, eax
    add eax, dword [esp + 8]
    call FUNCTION_170C9
    mov ecx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [ebx*8 + STATE_9D528_W4], ax
    mov word [ebx*8 + STATE_9D52A_W4], si
    mov dword [ebx*8 + STATE_9D530_W4], 0xfffffff8
    mov eax, 8
    jmp near .branch_47f3
.branch_497a:
    mov word [eax + STATE_7074_W2], 0
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 6
    call FUNCTION_1A566
    mov dword [esp + 0x14], eax
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [ebx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [ebx*8 + STATE_9D514_W4], eax
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0xa00
    mov dword [ebx*8 + STATE_9D518_W4], eax
    mov byte [ebx*8 + STATE_9D51C_W4], 0
    mov word [ebx*8 + STATE_9D520_W4], 0x930
    mov byte [ebx*8 + STATE_9D51D_W4], 0xec
    mov byte [ebx*8 + STATE_9D51E_W4], 0x40
    mov byte [ebx*8 + STATE_9D51F_W4], 0x40
    call FUNCTION_2524E
    mov edi, eax
    and edi, 1
    movsx ecx, word [esp + 0x28]
    mov edx, dword [ecx*4 + STATE_7054_W2]
    sub edx, dword [ebx*8 + STATE_9D514_W4]
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    call FUNCTION_16FE3
    add eax, edi
    add eax, strict dword 0x7f8
    and ah, 7
    mov word [ebx*8 + STATE_9D522_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D524_W4], ax
    movsx eax, word [ebx*8 + STATE_9D522_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D526_W4], ax
    mov edx, dword [ecx*4 + STATE_705C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9D518_W4]
    shl edx, 8
    mov eax, dword [ecx*4 + STATE_7054_W2]
    sub eax, dword [ebx*8 + STATE_9D514_W4]
    imul eax, eax
    mov dword [esp + 8], eax
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    imul eax, eax
    add eax, dword [esp + 8]
    call FUNCTION_170C9
    mov ecx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [ebx*8 + STATE_9D528_W4], ax
    mov word [ebx*8 + STATE_9D52A_W4], si
    mov dword [ebx*8 + STATE_9D530_W4], 0xfffffff0
    xor eax, eax
    jmp near .branch_47f3
.branch_4af5:
    mov word [eax + STATE_7074_W2], 0
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 6
    call FUNCTION_1A566
    mov dword [esp + 8], eax
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [ebx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [ebx*8 + STATE_9D514_W4], eax
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0xa00
    mov dword [ebx*8 + STATE_9D518_W4], eax
    mov byte [ebx*8 + STATE_9D51C_W4], 0
    mov word [ebx*8 + STATE_9D520_W4], 0xa30
    mov byte [ebx*8 + STATE_9D51D_W4], 0xe7
    mov byte [ebx*8 + STATE_9D51E_W4], 0x40
    mov byte [ebx*8 + STATE_9D51F_W4], 0x40
    call FUNCTION_2524E
    mov edi, eax
    and edi, 1
    movsx ecx, word [esp + 0x28]
    mov edx, dword [ecx*4 + STATE_7054_W2]
    sub edx, dword [ebx*8 + STATE_9D514_W4]
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    call FUNCTION_16FE3
    add eax, edi
    add eax, strict dword 0x7f8
    and ah, 7
    mov word [ebx*8 + STATE_9D522_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D524_W4], ax
    movsx eax, word [ebx*8 + STATE_9D522_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D526_W4], ax
    mov edx, dword [ecx*4 + STATE_705C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9D518_W4]
    shl edx, 8
    mov eax, dword [ecx*4 + STATE_7054_W2]
    sub eax, dword [ebx*8 + STATE_9D514_W4]
    imul eax, eax
    mov dword [esp + 0x14], eax
    mov eax, dword [ecx*4 + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    imul eax, eax
    add eax, dword [esp + 0x14]
    call FUNCTION_170C9
    mov ecx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [ebx*8 + STATE_9D528_W4], ax
    mov word [ebx*8 + STATE_9D52A_W4], si
    mov dword [ebx*8 + STATE_9D530_W4], 0xffffffe0
    mov eax, 2
    mov edx, dword [esp + 8]
.branch_4c72:
    call .branch_ac38
.branch_4c77:
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    mov dword [edi + STATE_9D518_W4], eax
    cmp word [nosplit esi*2 + STATE_7074_W2], 0
    je near .branch_5147
    movsx eax, word [edi + STATE_9D522_W4]
    add eax, strict dword 0x200
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 9
    mov dword [esp + 4], eax
    mov ax, word [edi + STATE_9D522_W4]
    and ah, 7
    cwde
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 9
    mov dword [esp], eax
    movsx eax, word [esp + 0x28]
    mov dword [esp + 0xc], eax
    mov edx, esi
    lea ebx, [esp + 4]
    mov ecx, esp
    call .branch_42ef
    movzx eax, byte [STATE_B31E_W2]
    push eax
    push 2
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    mov eax, esi
    mov edx, dword [esp + 0x18]
    mov ebx, dword [esp + 0x14]
    xor ecx, ecx
    call FUNCTION_1A2F1
    test eax, eax
    je near .branch_5147
    mov eax, dword [esp + 0xc]
    mov edx, dword [eax*4 + STATE_7054_W2]
    sub edx, dword [edi + STATE_9D514_W4]
    mov eax, dword [eax*4 + STATE_704C_W2]
    sub eax, dword [edi + STATE_9D510_W4]
    call FUNCTION_16FE3
    and ah, 7
    movsx edx, word [edi + STATE_9D522_W4]
    cwde
    add edx, strict dword 0x800
    sub edx, eax
    and edx, strict dword 0x7ff
    cmp edx, strict dword 0x400
    jge short .branch_4d90
    mov dx, word [edi + STATE_9D522_W4]
    add dh, 8
    movzx ax, byte [STATE_B31E_W2]
    add eax, eax
    sub edx, eax
    and dh, 7
    mov word [edi + STATE_9D522_W4], dx
    jmp near .branch_5147
.branch_4d90:
    movzx ax, byte [STATE_B31E_W2]
    add eax, eax
    add ax, word [edi + STATE_9D522_W4]
    jmp near .branch_4611
.branch_4da6:
    movsx edx, word [edi + STATE_9D52C_W4]
    push edx
    cwde
    movsx eax, word [nosplit eax*2 + STATE_8F210_W4]
    shl eax, 7
    mov dword [esp + 0x30], ebx
    mov edx, dword [edi + STATE_9D518_W4]
    sub edx, eax
    push edx
    push dword [edi + STATE_9D514_W4]
    push dword [edi + STATE_9D510_W4]
    movsx edx, word [esp + 0x38]
    movsx ecx, word [nosplit edx*2 + STATE_AE34_W2]
    shl edx, 2
    mov dword [esp + 0x28], edx
    mov ebx, dword [edx + STATE_705C_W2]
    mov eax, dword [edx + STATE_7054_W2]
    mov dword [esp + 0x24], eax
    mov eax, dword [edx + STATE_704C_W2]
    mov edx, dword [esp + 0x24]
    call FUNCTION_1AACE
    cmp eax, 1
    jne near .branch_5147
    call FUNCTION_2524E
    test al, 7
    jne near .branch_5147
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 6
    call FUNCTION_1A566
    mov ecx, eax
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [ebx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [ebx*8 + STATE_9D514_W4], eax
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0xa00
    mov dword [ebx*8 + STATE_9D518_W4], eax
    mov byte [ebx*8 + STATE_9D51C_W4], 0
    mov word [ebx*8 + STATE_9D520_W4], 0x52a
    mov byte [ebx*8 + STATE_9D51D_W4], 0xec
    mov byte [ebx*8 + STATE_9D51E_W4], 0x20
    mov byte [ebx*8 + STATE_9D51F_W4], 0x20
    call FUNCTION_2524E
    mov edi, eax
    and edi, 1
    mov edx, dword [esp + 0x18]
    mov edx, dword [edx + STATE_7054_W2]
    sub edx, dword [ebx*8 + STATE_9D514_W4]
    mov eax, dword [esp + 0x18]
    mov eax, dword [eax + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    call FUNCTION_16FE3
    add eax, edi
    add eax, strict dword 0x7f8
    and ah, 7
    mov word [ebx*8 + STATE_9D522_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D524_W4], ax
    movsx eax, word [ebx*8 + STATE_9D522_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D526_W4], ax
    mov edx, dword [esp + 0x18]
    mov edx, dword [edx + STATE_705C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9D518_W4]
    shl edx, 8
    mov eax, dword [esp + 0x18]
    mov eax, dword [eax + STATE_7054_W2]
    sub eax, dword [ebx*8 + STATE_9D514_W4]
    imul eax, eax
    mov dword [esp + 0x14], eax
    mov eax, dword [esp + 0x18]
    mov eax, dword [eax + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    imul eax, eax
    add eax, dword [esp + 0x14]
    call FUNCTION_170C9
    mov edi, eax
    mov eax, edx
    sar edx, 0x1f
    idiv edi
    mov word [ebx*8 + STATE_9D528_W4], ax
    mov word [ebx*8 + STATE_9D52A_W4], si
    mov dword [ebx*8 + STATE_9D530_W4], 0xfffffff0
    xor eax, eax
    mov edx, ecx
    call .branch_ac38
    jmp near .branch_5147
.branch_4f9d:
    movsx edx, word [edi + STATE_9D52C_W4]
    push edx
    cwde
    movsx eax, word [nosplit eax*2 + STATE_8F210_W4]
    shl eax, 7
    mov dword [esp + 0x30], ebx
    mov edx, dword [edi + STATE_9D518_W4]
    sub edx, eax
    push edx
    push dword [edi + STATE_9D514_W4]
    push dword [edi + STATE_9D510_W4]
    movsx edx, word [esp + 0x38]
    movsx ecx, word [nosplit edx*2 + STATE_AE34_W2]
    shl edx, 2
    mov dword [esp + 0x30], edx
    mov ebx, dword [edx + STATE_705C_W2]
    mov edx, dword [edx + STATE_7054_W2]
    mov eax, dword [esp + 0x30]
    mov eax, dword [eax + STATE_704C_W2]
    call FUNCTION_1AACE
    cmp eax, 1
    jne near .branch_5147
    call FUNCTION_2524E
    test al, 3
    jne near .branch_5147
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 6
    call FUNCTION_1A566
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [ebx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [ebx*8 + STATE_9D514_W4], eax
    movsx eax, word [edi + STATE_9D52C_W4]
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    sub eax, strict dword 0xa00
    mov dword [ebx*8 + STATE_9D518_W4], eax
    mov byte [ebx*8 + STATE_9D51C_W4], 0
    mov word [ebx*8 + STATE_9D520_W4], 0x49b
    mov byte [ebx*8 + STATE_9D51D_W4], 0xec
    mov byte [ebx*8 + STATE_9D51E_W4], 0x20
    mov byte [ebx*8 + STATE_9D51F_W4], 0x20
    call FUNCTION_2524E
    and ah, 7
    mov word [ebx*8 + STATE_9D522_W4], ax
    cwde
    add eax, strict dword 0xa00
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D524_W4], ax
    movsx eax, word [ebx*8 + STATE_9D522_W4]
    add eax, strict dword 0x800
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 6
    mov word [ebx*8 + STATE_9D526_W4], ax
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_705C_W2]
    add edx, strict dword 0x800
    sub edx, dword [ebx*8 + STATE_9D518_W4]
    shl edx, 8
    mov ecx, dword [esp + 0x20]
    mov ecx, dword [ecx + STATE_7054_W2]
    sub ecx, dword [ebx*8 + STATE_9D514_W4]
    imul ecx, ecx
    mov eax, dword [esp + 0x20]
    mov eax, dword [eax + STATE_704C_W2]
    sub eax, dword [ebx*8 + STATE_9D510_W4]
    imul eax, eax
    add eax, ecx
    call FUNCTION_170C9
    mov ecx, eax
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [ebx*8 + STATE_9D528_W4], ax
    mov word [ebx*8 + STATE_9D52A_W4], si
    mov dword [ebx*8 + STATE_9D530_W4], 0xfffffff8
.branch_5147:
    mov esi, dword [esp + 0x1c]
    cmp esi, -1
    jne near .branch_4421
    cmp word [esp + 0x2c], 1
    jg near .branch_4421
    mov eax, dword [STATE_AF10_W2]
    mov dword [STATE_AEA4_W2], eax
    jmp near .branch_4421
.branch_516f:
    cmp word [esp + 0x2c], 1
    jg short .branch_51d5
    movsx edx, word [STATE_151F_W2]
    mov eax, edx
    movzx ax, byte [edx + eax*4 + STATE_153F_W2]
    cmp ax, word [STATE_1529_W2]
    je short .branch_51d5
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [STATE_AEA4_W2]
    cmp eax, strict dword 0xfa
    jle short .branch_51bb
    movsx edx, word [STATE_1529_W2]
    cmp edx, esi
    je short .branch_51bb
    mov eax, 0x3e8
    call .branch_ce5d
    jmp short .branch_51fb
.branch_51bb:
    cmp eax, strict dword 0x30c
    jle short .branch_51fb
    movsx edx, word [STATE_151F_W2]
    mov eax, edx
    movzx eax, byte [edx + eax*4 + STATE_153F_W2]
    jmp short .branch_51ec
.branch_51d5:
    cmp word [esp + 0x2c], 1
    jle short .branch_51fb
    cmp word [STATE_1529_W2], 8
    je short .branch_51fb
    mov eax, 8
.branch_51ec:
    mov edx, 1
    mov ebx, 0x3e8
    call .branch_ce03
.branch_51fb:
    movsx esi, word [STATE_EE47C_W4]
.branch_5202:
    cmp esi, -1
    je near .branch_66e2
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov edx, esi
    shl edx, 2
    add edx, esi
    shl edx, 3
    cmp word [edx + STATE_9D520_W4], strict word 0x48e
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x484
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x470
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x45c
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x49b
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x4a8
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x4b3
    je short .branch_527d
    cmp word [edx + STATE_9D520_W4], strict word 0x4be
    jne near .branch_5340
.branch_527d:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9D528_W4]
    add dword [eax + STATE_9D518_W4], edx
    movzx dx, byte [STATE_B31E_W2]
    shl edx, 5
    add word [eax + STATE_9D528_W4], dx
    movsx edx, word [eax + STATE_9D52C_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C5518_W4]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9D518_W4]
    jle short .branch_52dc
    mov dword [eax + STATE_9D518_W4], edx
    movsx edx, word [eax + STATE_9D528_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9D528_W4], dx
.branch_52dc:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9D52C_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C5524_W4]
    sub edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9D518_W4]
    jge short .branch_531c
    mov dword [eax + STATE_9D518_W4], edx
    movsx edx, word [eax + STATE_9D528_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9D528_W4], dx
.branch_531c:
    mov eax, esi
    shl eax, 2
    lea edx, [esi + eax]
    shl edx, 3
    movsx eax, word [edx + STATE_9D524_W4]
    mov dword [esp + 4], eax
    movsx eax, word [edx + STATE_9D526_W4]
    mov dword [esp], eax
    xor ecx, ecx
    jmp short .branch_53a8
.branch_5340:
    cmp word [edx + STATE_9D520_W4], strict word 0x4eb
    jne short .branch_538c
    add word [edx + STATE_9D522_W4], 0x10
    movsx ebx, word [edx + STATE_9D522_W4]
    lea eax, [ebx + 0xa00]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 5
    mov dword [esp + 4], eax
    lea eax, [ebx + 0x800]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    sar eax, 5
    jmp short .branch_539e
.branch_538c:
    movsx eax, word [edx + STATE_9D524_W4]
    mov dword [esp + 4], eax
    movsx eax, word [edx + STATE_9D526_W4]
.branch_539e:
    mov dword [esp], eax
    movsx ecx, word [edx + STATE_9D528_W4]
.branch_53a8:
    movzx eax, byte [STATE_B31E_W2]
    push eax
    push 1
    push strict dword 0x400
    push strict dword 0x400
    push 0x40
    mov eax, esi
    mov edx, dword [esp + 0x18]
    mov ebx, dword [esp + 0x14]
    call FUNCTION_1A2F1
    mov ecx, eax
    test eax, eax
    je near .branch_63d3
    mov edi, esi
    shl edi, 2
    add edi, esi
    shl edi, 3
    mov ax, word [edi + STATE_9D520_W4]
    cmp ax, strict word 0x4b3
    jb near .branch_546c
    jbe near .branch_55f0
    cmp ax, strict word 0x52a
    jb short .branch_543e
    jbe near .branch_5b23
    cmp ax, strict word 0x830
    jb short .branch_542f
    jbe near .branch_5a6d
    cmp ax, strict word 0x930
    jb near .branch_5c72
    jbe near .branch_5b23
    cmp ax, strict word 0xa30
    je near .branch_5bac
    jmp near .branch_5c72
.branch_542f:
    cmp ax, strict word 0x730
    je near .branch_59b1
    jmp near .branch_5c72
.branch_543e:
    cmp ax, strict word 0x4c9
    jb short .branch_545d
    cmp ax, strict word 0x4d1
    jbe near .branch_5761
    cmp ax, strict word 0x4eb
    je near .branch_5832
    jmp near .branch_5c72
.branch_545d:
    cmp ax, strict word 0x4be
    je near .branch_56a6
    jmp near .branch_5c72
.branch_546c:
    cmp ax, strict word 0x47a
    jb short .branch_54ae
    jbe near .branch_58e7
    cmp ax, strict word 0x48e
    jb short .branch_549f
    jbe near .branch_58e7
    cmp ax, strict word 0x49b
    jb near .branch_5c72
    jbe short .branch_54c6
    cmp ax, strict word 0x4a8
    je near .branch_557c
    jmp near .branch_5c72
.branch_549f:
    cmp ax, strict word 0x484
.branch_54a3:
    je near .branch_58e7
    jmp near .branch_5c72
.branch_54ae:
    cmp ax, strict word 0x466
    jb short .branch_54c0
    jbe near .branch_58e7
    cmp ax, strict word 0x470
    jmp short .branch_54a3
.branch_54c0:
    cmp ax, strict word 0x45c
    jmp short .branch_54a3
.branch_54c6:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9D520_W4], 0x54e
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    add edx, strict dword 0xa00
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov byte [eax*8 + STATE_9D51D_W4], 0xe8
    mov byte [eax*8 + STATE_9D51E_W4], 0x80
    mov byte [eax*8 + STATE_9D51F_W4], 0x80
.branch_5535:
    mov word [eax*8 + STATE_9D522_W4], 0
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edi + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x40
    jmp near .branch_5c72
.branch_557c:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9D520_W4], 0x541
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    add edx, strict dword 0xa00
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov byte [eax*8 + STATE_9D51D_W4], 0xe8
    mov byte [eax*8 + STATE_9D51E_W4], 0x48
    mov byte [eax*8 + STATE_9D51F_W4], 0x48
    jmp near .branch_5535
.branch_55f0:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9D520_W4], 0x54a
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    add edx, strict dword 0x600
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov byte [eax*8 + STATE_9D51D_W4], 0xe8
    mov byte [eax*8 + STATE_9D51E_W4], 0x48
    mov byte [eax*8 + STATE_9D51F_W4], 0x48
    mov word [eax*8 + STATE_9D522_W4], 0
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edi + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x50
    jmp near .branch_5c72
.branch_56a6:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov word [eax*8 + STATE_9D520_W4], 0x559
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    add edx, strict dword 0x800
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov byte [eax*8 + STATE_9D51D_W4], 0xe8
    mov byte [eax*8 + STATE_9D51E_W4], 0x40
    mov byte [eax*8 + STATE_9D51F_W4], 0x40
    mov dx, word [edi + STATE_9D522_W4]
    mov word [eax*8 + STATE_9D522_W4], dx
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edi + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x64
    jmp near .branch_5c72
.branch_5761:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    call FUNCTION_2524E
    xor ah, ah
    and al, 3
    mov ebx, 0x55e
    add ebx, eax
    mov eax, edx
    shl edx, 2
    add edx, eax
    mov word [edx*8 + STATE_9D520_W4], bx
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [edx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [edx*8 + STATE_9D514_W4], eax
    mov eax, dword [edi + STATE_9D518_W4]
    add eax, strict dword 0x1000
    mov dword [edx*8 + STATE_9D518_W4], eax
    mov byte [edx*8 + STATE_9D51C_W4], 0
    mov byte [edx*8 + STATE_9D51D_W4], 0xe8
    mov byte [edx*8 + STATE_9D51E_W4], 0x30
    mov byte [edx*8 + STATE_9D51F_W4], 0x30
    mov ax, word [edi + STATE_9D522_W4]
    mov word [edx*8 + STATE_9D522_W4], ax
    mov word [edx*8 + STATE_9D524_W4], 0
    mov word [edx*8 + STATE_9D526_W4], 0
    mov word [edx*8 + STATE_9D528_W4], 0
    mov ax, word [edi + STATE_9D52A_W4]
    mov word [edx*8 + STATE_9D52A_W4], ax
    call FUNCTION_2524E
    and eax, 0x7f
    add eax, 0x64
.branch_5826:
    mov dword [edx*8 + STATE_9D530_W4], eax
    jmp near .branch_5c72
.branch_5832:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl edx, 2
    add edx, eax
    mov word [edx*8 + STATE_9D520_W4], 0x530
    mov eax, dword [edi + STATE_9D510_W4]
    mov dword [edx*8 + STATE_9D510_W4], eax
    mov eax, dword [edi + STATE_9D514_W4]
    mov dword [edx*8 + STATE_9D514_W4], eax
    mov eax, dword [edi + STATE_9D518_W4]
    add eax, strict dword 0x1400
    mov dword [edx*8 + STATE_9D518_W4], eax
    mov byte [edx*8 + STATE_9D51C_W4], 0
    mov byte [edx*8 + STATE_9D51D_W4], 0xe8
    mov byte [edx*8 + STATE_9D51E_W4], 0x48
    mov byte [edx*8 + STATE_9D51F_W4], 0x48
    mov word [edx*8 + STATE_9D522_W4], 0
    mov word [edx*8 + STATE_9D524_W4], 0
    mov word [edx*8 + STATE_9D526_W4], 0
    mov word [edx*8 + STATE_9D528_W4], 0
    mov ax, word [edi + STATE_9D52A_W4]
    mov word [edx*8 + STATE_9D52A_W4], ax
    call FUNCTION_2524E
    and eax, 0x3f
    add eax, 0xc
    jmp near .branch_5826
.branch_58e7:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    movsx eax, word [ebx*8 + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [ebx*8 + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [ebx*8 + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [ebx*8 + STATE_9D518_W4]
    add edx, strict dword 0xd00
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0x554
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x60
    mov byte [eax*8 + STATE_9D51F_W4], 0x60
    mov word [eax*8 + STATE_9D522_W4], 0
.branch_596b:
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [ebx*8 + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x3f
    movsx edx, word [ebx*8 + STATE_9D52A_W4]
    jmp near .branch_5c63
.branch_59b1:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0x734
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x20
    mov byte [eax*8 + STATE_9D51F_W4], 0x20
    mov dx, word [edi + STATE_9D522_W4]
    mov word [eax*8 + STATE_9D522_W4], dx
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edi + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x3f
.branch_5a61:
    movsx edx, word [edi + STATE_9D52A_W4]
    jmp near .branch_5c63
.branch_5a6d:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    add edx, strict dword 0xd00
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0x554
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x10
    mov byte [eax*8 + STATE_9D51F_W4], 0x10
    mov word [eax*8 + STATE_9D522_W4], 0
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edi + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x30
    jmp near .branch_5a61
.branch_5b23:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    movsx eax, word [ebx*8 + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [ebx*8 + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [ebx*8 + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [ebx*8 + STATE_9D518_W4]
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0x934
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x20
    mov byte [eax*8 + STATE_9D51F_W4], 0x20
    mov dx, word [ebx*8 + STATE_9D522_W4]
    mov word [eax*8 + STATE_9D522_W4], dx
    jmp near .branch_596b
.branch_5bac:
    movsx eax, word [edi + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    shl eax, 2
    add eax, edx
    mov edx, dword [edi + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], edx
    mov edx, dword [edi + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], edx
    mov edx, dword [edi + STATE_9D518_W4]
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D520_W4], 0xa34
    mov byte [eax*8 + STATE_9D51D_W4], 0xe9
    mov byte [eax*8 + STATE_9D51E_W4], 0x18
    mov byte [eax*8 + STATE_9D51F_W4], 0x18
    mov dx, word [edi + STATE_9D522_W4]
    mov word [eax*8 + STATE_9D522_W4], dx
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edi + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov dword [eax*8 + STATE_9D530_W4], 0x3f
    movsx edx, word [edi + STATE_9D52A_W4]
.branch_5c63:
    mov eax, edx
    shl eax, 2
    add eax, edx
    and byte [eax*8 + STATE_9D51C_W4], 0x7f
.branch_5c72:
    mov eax, ecx
    and eax, strict dword 0xc000
    cmp eax, strict dword 0x4000
    je short .branch_5c8b
    cmp eax, strict dword 0x8000
    jne near .branch_5dae
.branch_5c8b:
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x4b3
    jb short .branch_5d08
    jbe near .branch_5d49
    cmp ax, strict word 0x52a
    jb short .branch_5cec
    jbe near .branch_5d42
    cmp ax, strict word 0x830
    jb short .branch_5cdd
    jbe near .branch_5d56
    cmp ax, strict word 0x930
    jb near .branch_5d62
    jbe near .branch_5d42
    cmp ax, strict word 0xa30
.branch_5cd2:
    je near .branch_5d49
    jmp near .branch_5d62
.branch_5cdd:
    cmp ax, strict word 0x730
    je near .branch_5d42
    jmp near .branch_5d62
.branch_5cec:
    cmp ax, strict word 0x4c9
    jb short .branch_5d02
    cmp ax, strict word 0x4d1
    jbe near .branch_5d49
    cmp ax, strict word 0x4eb
    jmp short .branch_5cd2
.branch_5d02:
    cmp ax, strict word 0x4be
    jmp short .branch_5cd2
.branch_5d08:
    cmp ax, strict word 0x47a
    jb short .branch_5d2e
    jbe short .branch_5d56
    cmp ax, strict word 0x48e
    jb short .branch_5d26
    jbe short .branch_5d56
    cmp ax, strict word 0x49b
    jb short .branch_5d62
    jbe short .branch_5d49
    cmp ax, strict word 0x4a8
    jmp short .branch_5cd2
.branch_5d26:
    cmp ax, strict word 0x484
.branch_5d2a:
    je short .branch_5d56
    jmp short .branch_5d62
.branch_5d2e:
    cmp ax, strict word 0x466
    jb short .branch_5d3c
    jbe short .branch_5d56
    cmp ax, strict word 0x470
    jmp short .branch_5d2a
.branch_5d3c:
    cmp ax, strict word 0x45c
    jmp short .branch_5d2a
.branch_5d42:
    mov eax, 0x27
    jmp short .branch_5d5b
.branch_5d49:
    call FUNCTION_2524E
    and eax, 7
    add eax, 0x25
    jmp short .branch_5d5b
.branch_5d56:
    mov eax, 0x31
.branch_5d5b:
    mov edx, esi
    call .branch_ac38
.branch_5d62:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9D520_W4], strict word 0x4eb
    jne near .branch_66d1
    and ecx, strict dword 0xc000
    cmp ecx, strict dword 0x4000
    je near .branch_66d1
    mov dx, word [eax + STATE_9D522_W4]
    add dh, 0xa
    and dh, 7
    mov word [eax + STATE_9D522_W4], dx
    sub word [eax + STATE_9D528_W4], 2
    jmp near .branch_66d9
.branch_5dae:
    cmp eax, strict dword 0xc000
    jne near .branch_5ebc
    mov edi, ecx
    and edi, strict dword 0xfff
    mov eax, edi
    shl eax, 2
    add eax, edi
    shl eax, 3
    cmp word [eax + STATE_9D520_W4], strict word 0x100
    jl near .branch_5e5a
    cmp word [eax + STATE_9D520_W4], strict word 0x140
    jge near .branch_5e5a
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x4b3
    jb short .branch_5e1d
    jbe short .branch_5e33
    cmp ax, strict word 0x4c9
    jb short .branch_5e17
    cmp ax, strict word 0x4d1
    jbe short .branch_5e33
    cmp ax, strict word 0x4eb
.branch_5e10:
    je short .branch_5e33
    jmp near .branch_66d1
.branch_5e17:
    cmp ax, strict word 0x4be
    jmp short .branch_5e10
.branch_5e1d:
    cmp ax, strict word 0x49b
    jb near .branch_66d1
    jbe short .branch_5e33
    cmp ax, strict word 0x4a8
    jne near .branch_66d1
.branch_5e33:
    call FUNCTION_2524E
    and eax, 7
    add eax, 0x25
    mov edx, esi
    call .branch_ac38
    mov eax, edi
    shl eax, 2
    add eax, edi
    add word [eax*8 + STATE_9D520_W4], 0x40
    jmp near .branch_66d1
.branch_5e5a:
    mov eax, esi
    shl eax, 2
    add eax, esi
    movsx eax, word [eax*8 + STATE_9D52A_W4]
    cmp eax, edi
    je short .branch_5ebc
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_5e92
    jbe short .branch_5ebc
    cmp ax, strict word 0x900
    jb short .branch_5ea0
    jbe short .branch_5ebc
    cmp ax, strict word 0xa00
    jmp short .branch_5e9e
.branch_5e92:
    cmp ax, strict word 0x600
    jb short .branch_5ea0
    jbe short .branch_5ebc
    cmp ax, strict word 0x700
.branch_5e9e:
    je short .branch_5ebc
.branch_5ea0:
    mov eax, esi
    shl eax, 2
    add eax, esi
    cmp word [eax*8 + STATE_9D520_W4], strict word 0x4eb
    je near .branch_66d9
    jmp near .branch_66d1
.branch_5ebc:
    mov edi, ecx
    and edi, strict dword 0xfff
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9D52A_W4]
    cmp edx, edi
    je near .branch_63d3
    cmp word [eax + STATE_9D520_W4], strict word 0x730
    je near .branch_63d3
    cmp word [eax + STATE_9D520_W4], strict word 0x830
    je near .branch_63d3
    cmp word [eax + STATE_9D520_W4], strict word 0x930
    je near .branch_63d3
    cmp word [eax + STATE_9D520_W4], strict word 0xa30
    je near .branch_63d3
    cmp word [eax + STATE_9D520_W4], strict word 0x52a
    je near .branch_63d3
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_5f56
    jbe short .branch_5f6c
    cmp ax, strict word 0x900
    jb near .branch_63d3
    jbe short .branch_5f6c
    cmp ax, strict word 0xa00
    je short .branch_5f6c
    jmp near .branch_63d3
.branch_5f56:
    cmp ax, strict word 0x600
    jb near .branch_63d3
    jbe short .branch_5f6c
    cmp ax, strict word 0x700
    jne near .branch_63d3
.branch_5f6c:
    mov eax, edi
    shl eax, 2
    add eax, edi
    shl eax, 3
    cmp dword [eax + STATE_9D530_W4], 0
    jle short .branch_5fbe
    mov edx, esi
    shl edx, 2
    lea ebx, [esi + edx]
    shl ebx, 3
    mov edx, dword [STATE_AED0_W2]
    add edx, dword [ebx + STATE_9D530_W4]
    sub dword [eax + STATE_9D530_W4], edx
    mov byte [STATE_B31F_W2], 0x20
    and byte [eax + STATE_9D51C_W4], 7
    add byte [eax + STATE_9D51C_W4], 0x20
    mov edx, dword [STATE_AF10_W2]
    mov dword [edi*4 + STATE_787C_W2], edx
.branch_5fbe:
    mov eax, edi
    shl eax, 2
    lea edx, [edi + eax]
    shl edx, 3
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [edx + STATE_9D530_W4], 0
    jle near .branch_619d
    cmp word [eax + STATE_9D520_W4], strict word 0x49b
    je short .branch_603b
    cmp word [eax + STATE_9D520_W4], strict word 0x4a8
    je short .branch_603b
    cmp word [eax + STATE_9D520_W4], strict word 0x4b3
    je short .branch_603b
    cmp word [eax + STATE_9D520_W4], strict word 0x4be
    je short .branch_603b
    cmp word [eax + STATE_9D520_W4], strict word 0x4c9
    jl short .branch_6022
    cmp word [eax + STATE_9D520_W4], strict word 0x4d1
    jle short .branch_603b
.branch_6022:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9D520_W4], strict word 0x4eb
    jne near .branch_60a8
.branch_603b:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_6069
    jbe short .branch_6094
    cmp ax, strict word 0x900
    jb near .branch_614d
    jbe short .branch_609e
    cmp ax, strict word 0xa00
    je short .branch_6080
    jmp near .branch_614d
.branch_6069:
    cmp ax, strict word 0x600
    jb near .branch_614d
    jbe short .branch_6080
    cmp ax, strict word 0x700
    je short .branch_608a
    jmp near .branch_614d
.branch_6080:
    mov eax, 0xc
    jmp near .branch_6146
.branch_608a:
    mov eax, 0x44
    jmp near .branch_6146
.branch_6094:
    mov eax, 0x46
    jmp near .branch_6146
.branch_609e:
    mov eax, 0x49
    jmp near .branch_6146
.branch_60a8:
    cmp word [eax + STATE_9D520_W4], strict word 0x48e
    je short .branch_60ee
    cmp word [eax + STATE_9D520_W4], strict word 0x484
    je short .branch_60ee
    cmp word [eax + STATE_9D520_W4], strict word 0x47a
    je short .branch_60ee
    cmp word [eax + STATE_9D520_W4], strict word 0x470
    je short .branch_60ee
    cmp word [eax + STATE_9D520_W4], strict word 0x466
    je short .branch_60ee
    cmp word [eax + STATE_9D520_W4], strict word 0x45c
    jne near .branch_614d
.branch_60ee:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_6115
    jbe short .branch_6133
    cmp ax, strict word 0x900
    jb short .branch_614d
    jbe short .branch_613a
    cmp ax, strict word 0xa00
    je short .branch_6141
    jmp short .branch_614d
.branch_6115:
    cmp ax, strict word 0x600
    jb short .branch_614d
    jbe short .branch_6125
    cmp ax, strict word 0x700
    je short .branch_612c
    jmp short .branch_614d
.branch_6125:
    mov eax, 0x41
    jmp short .branch_6146
.branch_612c:
    mov eax, 0x42
    jmp short .branch_6146
.branch_6133:
    mov eax, 0x45
    jmp short .branch_6146
.branch_613a:
    mov eax, 0x48
    jmp short .branch_6146
.branch_6141:
    mov eax, 0x44
.branch_6146:
    mov edx, edi
    call .branch_ac38
.branch_614d:
    mov eax, edi
    shl eax, 2
    add eax, edi
    shl eax, 3
    cmp dword [eax + STATE_9D530_W4], 0xc
    jg short .branch_6167
    and byte [eax + STATE_9D51C_W4], 0xfd
.branch_6167:
    movsx eax, word [esp + 0x28]
    movsx edx, word [nosplit eax*2 + STATE_AE2C_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [eax*8 + STATE_9D522_W4]
    add dh, 4
    and dh, 7
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov word [eax*8 + STATE_9D522_W4], dx
    jmp near .branch_66d1
.branch_619d:
    cmp word [eax + STATE_9D520_W4], strict word 0x49b
    je short .branch_61f8
    cmp word [eax + STATE_9D520_W4], strict word 0x4a8
    je short .branch_61f8
    cmp word [eax + STATE_9D520_W4], strict word 0x4b3
    je short .branch_61f8
    cmp word [eax + STATE_9D520_W4], strict word 0x4be
    je short .branch_61f8
    cmp word [eax + STATE_9D520_W4], strict word 0x4c9
    jl short .branch_61df
    cmp word [eax + STATE_9D520_W4], strict word 0x4d1
    jle short .branch_61f8
.branch_61df:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9D520_W4], strict word 0x4eb
    jne near .branch_6299
.branch_61f8:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_6226
    jbe short .branch_626d
    cmp ax, strict word 0x900
    jb near .branch_634e
    jbe short .branch_6285
    cmp ax, strict word 0xa00
    je short .branch_628f
    jmp near .branch_634e
.branch_6226:
    cmp ax, strict word 0x600
    jb near .branch_634e
    jbe short .branch_623d
    cmp ax, strict word 0x700
    je short .branch_6255
    jmp near .branch_634e
.branch_623d:
    mov eax, 0xb
.branch_6242:
    mov edx, edi
    call .branch_ac38
    inc word [STATE_AE3A_W2]
    jmp near .branch_634e
.branch_6255:
    mov eax, 0x10
.branch_625a:
    mov edx, edi
    call .branch_ac38
    inc word [STATE_AE3C_W2]
    jmp near .branch_634e
.branch_626d:
    mov eax, 0xb
.branch_6272:
    mov edx, edi
    call .branch_ac38
    inc word [STATE_AE3E_W2]
    jmp near .branch_634e
.branch_6285:
    mov eax, 0x10
    jmp near .branch_6340
.branch_628f:
    mov eax, 0x13
    jmp near .branch_6340
.branch_6299:
    cmp word [eax + STATE_9D520_W4], strict word 0x48e
    je short .branch_62df
    cmp word [eax + STATE_9D520_W4], strict word 0x484
    je short .branch_62df
    cmp word [eax + STATE_9D520_W4], strict word 0x47a
    je short .branch_62df
    cmp word [eax + STATE_9D520_W4], strict word 0x470
    je short .branch_62df
    cmp word [eax + STATE_9D520_W4], strict word 0x466
    je short .branch_62df
    cmp word [eax + STATE_9D520_W4], strict word 0x45c
    jne near .branch_634e
.branch_62df:
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_6306
    jbe short .branch_632a
    cmp ax, strict word 0x900
    jb short .branch_634e
    jbe short .branch_6334
    cmp ax, strict word 0xa00
    je short .branch_633b
    jmp short .branch_634e
.branch_6306:
    cmp ax, strict word 0x600
    jb short .branch_634e
    jbe short .branch_6316
    cmp ax, strict word 0x700
    je short .branch_6320
    jmp short .branch_634e
.branch_6316:
    mov eax, 0xf
    jmp near .branch_6242
.branch_6320:
    mov eax, 0x12
    jmp near .branch_625a
.branch_632a:
    mov eax, 0xf
    jmp near .branch_6272
.branch_6334:
    mov eax, 0x12
    jmp short .branch_6340
.branch_633b:
    mov eax, 0xb
.branch_6340:
    mov edx, edi
    call .branch_ac38
    inc word [STATE_AE40_W2]
.branch_634e:
    mov edx, edi
    shl edx, 2
    add edx, edi
    shl edx, 3
    cmp word [edx + STATE_9D520_W4], strict word 0x900
    je short .branch_636e
    cmp word [edx + STATE_9D520_W4], strict word 0xa00
    jne short .branch_6380
.branch_636e:
    mov eax, edi
    shl eax, 2
    add eax, edi
    add word [eax*8 + STATE_9D520_W4], 0x1c
    jmp short .branch_6398
.branch_6380:
    call FUNCTION_2524E
    xor ah, ah
    and al, 1
    shl eax, 2
    add eax, strict dword 0x1c
    add word [edx + STATE_9D520_W4], ax
.branch_6398:
    mov eax, edi
    shl eax, 2
    add eax, edi
    and byte [eax*8 + STATE_9D51C_W4], 0xfc
    mov dword [eax*8 + STATE_9D530_W4], 0xf0
    mov dx, word [eax*8 + STATE_9D520_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
    mov eax, edi
    mov edx, 0x14
    call FUNCTION_1A8DD
    jmp near .branch_66d1
.branch_63d3:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp word [eax + STATE_9D520_W4], strict word 0x730
    je short .branch_6418
    cmp word [eax + STATE_9D520_W4], strict word 0x830
    je short .branch_6418
    cmp word [eax + STATE_9D520_W4], strict word 0x52a
    je short .branch_6418
    cmp word [eax + STATE_9D520_W4], strict word 0xa30
    je short .branch_6418
    cmp word [eax + STATE_9D520_W4], strict word 0x930
    jne near .branch_66d9
.branch_6418:
    movsx edx, word [esp + 0x28]
    mov eax, esi
    shl eax, 2
    lea ebx, [esi + eax]
    shl ebx, 3
    mov eax, dword [edx*4 + STATE_704C_W2]
    sub eax, dword [ebx + STATE_9D510_W4]
    call FUNCTION_252A4
    mov ecx, eax
    mov eax, dword [edx*4 + STATE_7054_W2]
    sub eax, dword [ebx + STATE_9D514_W4]
    call FUNCTION_252A4
    add eax, ecx
    cmp eax, strict dword 0x100
    jge near .branch_66d9
    cmp dword [STATE_1474_W2], 0
    je short .branch_6478
    mov eax, 0x7d0
    mov edx, 0x14
    mov ebx, 0x1e
    call FUNCTION_22CEF
.branch_6478:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    shl ebx, 3
    cmp word [ebx + STATE_9D520_W4], strict word 0x830
    jne near .branch_653b
    mov ax, word [STATE_EECCE_W4]
.branch_6497:
    mov dword [esp + 0x24], eax
    movsx eax, word [esp + 0x24]
    cmp eax, -1
    je short .branch_64f8
    mov edi, eax
    shl edi, 2
    mov eax, esi
    shl eax, 2
    lea edx, [esi + eax]
    shl edx, 3
    mov eax, dword [edx + STATE_9D510_W4]
    sub eax, dword [edi + STATE_704C_W2]
    call FUNCTION_252A4
    mov ebx, eax
    mov eax, dword [edx + STATE_9D514_W4]
    sub eax, dword [edi + STATE_7054_W2]
    call FUNCTION_252A4
    add eax, ebx
    cmp eax, ebp
    jge short .branch_64e9
    mov ebp, eax
    mov eax, dword [esp + 0x24]
    mov dword [esp + 0x28], eax
.branch_64e9:
    movsx eax, word [esp + 0x24]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp short .branch_6497
.branch_64f8:
    mov eax, dword [STATE_AF34_W2]
    call FUNCTION_38
    movsx eax, word [esp + 0x28]
    mov word [nosplit eax*2 + STATE_AE8C_W2], 1
    mov ebx, dword [STATE_AF10_W2]
    mov dword [eax*4 + STATE_90CC_W2], ebx
    mov byte [eax + STATE_B1A0_W2], 0xb8
    mov eax, 7
    mov edx, 8
    xor ebx, ebx
    call FUNCTION_53A
    jmp near .branch_66a0
.branch_653b:
    movsx eax, word [ebx + STATE_9D52C_W4]
    mov edx, 5
    call FUNCTION_1A566
    mov edx, eax
    mov edi, eax
    mov bx, word [ebx + STATE_9D520_W4]
    shl eax, 2
    add eax, edx
    shl eax, 3
    cmp bx, strict word 0x930
    jb short .branch_6574
    jbe short .branch_65ae
    cmp bx, strict word 0xa30
    je short .branch_65dd
    jmp near .branch_6622
.branch_6574:
    cmp bx, strict word 0x730
    jne near .branch_6622
    mov word [eax + STATE_9D520_W4], 0x734
    mov byte [eax + STATE_9D51D_W4], 0xee
    mov byte [eax + STATE_9D51E_W4], 0x18
    mov byte [eax + STATE_9D51F_W4], 0x18
    mov dword [eax + STATE_9D530_W4], 0x40
    mov eax, 0x21
    jmp short .branch_660a
.branch_65ae:
    mov word [eax + STATE_9D520_W4], 0x934
    mov byte [eax + STATE_9D51D_W4], 0xf0
    mov byte [eax + STATE_9D51E_W4], 0x20
    mov byte [eax + STATE_9D51F_W4], 0x20
    mov dword [eax + STATE_9D530_W4], 0xa0
    mov eax, 1
    jmp short .branch_660a
.branch_65dd:
    mov word [eax + STATE_9D520_W4], 0xa34
    mov byte [eax + STATE_9D51D_W4], 0xf0
    mov byte [eax + STATE_9D51E_W4], 0x20
    mov byte [eax + STATE_9D51F_W4], 0x20
    mov dword [eax + STATE_9D530_W4], 0xa0
    mov eax, 5
.branch_660a:
    mov edx, 0x18
    xor ebx, ebx
    call FUNCTION_53A
    movsx eax, word [esp + 0x28]
    mov byte [eax + STATE_B1A0_W2], 0x9c
.branch_6622:
    mov edx, esi
    shl edx, 2
    add edx, esi
    mov eax, edi
    shl eax, 2
    add eax, edi
    mov ebx, dword [edx*8 + STATE_9D510_W4]
    mov dword [eax*8 + STATE_9D510_W4], ebx
    mov ebx, dword [edx*8 + STATE_9D514_W4]
    mov dword [eax*8 + STATE_9D514_W4], ebx
    mov ebx, dword [edx*8 + STATE_9D518_W4]
    add ebx, strict dword 0x800
    mov dword [eax*8 + STATE_9D518_W4], ebx
    mov byte [eax*8 + STATE_9D51C_W4], 0
    mov word [eax*8 + STATE_9D522_W4], 0
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    mov dx, word [edx*8 + STATE_9D52A_W4]
    mov word [eax*8 + STATE_9D52A_W4], dx
.branch_66a0:
    mov ebx, esi
    shl ebx, 2
    add ebx, esi
    shl ebx, 3
    movsx edx, word [ebx + STATE_9D530_W4]
    movsx eax, word [esp + 0x28]
    call FUNCTION_2051
    movsx edx, word [ebx + STATE_9D52A_W4]
    mov eax, edx
    shl eax, 2
    add eax, edx
    and byte [eax*8 + STATE_9D51C_W4], 0x7f
.branch_66d1:
    movsx eax, si
    call FUNCTION_1A6B9
.branch_66d9:
    mov esi, dword [esp + 0x1c]
    jmp near .branch_5202
.branch_66e2:
    movsx edi, word [STATE_EECCE_W4]
.branch_66e9:
    cmp edi, -1
    je short .branch_66f8
    movsx edi, word [nosplit edi*2 + STATE_84DD0_W4]
    jmp short .branch_66e9
.branch_66f8:
    movsx esi, word [STATE_EE474_W4]
.branch_66ff:
    cmp esi, -1
    je near .branch_6889
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov ax, word [STATE_EECCE_W4]
.branch_671a:
    mov dword [esp + 0x24], eax
    movsx ebx, word [esp + 0x24]
    cmp ebx, -1
    je near .branch_6880
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx ebp, word [eax + STATE_9D522_W4]
    lea edx, [ebp + 0x800]
    and edx, strict dword 0x7ff
    movsx ecx, word [nosplit edx*2 + STATE_9C410_W4]
    mov edi, ebx
    shl edi, 2
    mov edx, dword [edi + STATE_7054_W2]
    sub edx, dword [eax + STATE_9D514_W4]
    imul edx, ecx
    mov dword [esp + 0x14], edx
    lea edx, [ebp + 0xa00]
    and edx, strict dword 0x7ff
    movsx ecx, word [nosplit edx*2 + STATE_9C410_W4]
    mov edx, dword [edi + STATE_704C_W2]
    sub edx, dword [eax + STATE_9D510_W4]
    imul edx, ecx
    add edx, dword [esp + 0x14]
    test edx, edx
    jl near .branch_686e
    movsx edx, word [eax + STATE_9D52C_W4]
    push edx
    movsx edx, word [eax + STATE_9D520_W4]
    movsx edx, word [nosplit edx*2 + STATE_8F210_W4]
    shl edx, 7
    mov ecx, dword [eax + STATE_9D518_W4]
    sub ecx, edx
    push ecx
    push dword [eax + STATE_9D514_W4]
    push dword [eax + STATE_9D510_W4]
    movsx ecx, word [nosplit ebx*2 + STATE_AE34_W2]
    mov ebx, dword [edi + STATE_705C_W2]
    mov edx, dword [edi + STATE_7054_W2]
    mov eax, dword [edi + STATE_704C_W2]
    call FUNCTION_1AACE
    cmp eax, 1
    jne near .branch_686e
    cmp word [STATE_1529_W2], 8
    je short .branch_6803
    mov eax, 0x1f4
    call .branch_ce5d
.branch_6803:
    mov eax, esi
    mov edx, 1
    call FUNCTION_1A8DD
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov ax, word [eax*8 + STATE_9D520_W4]
    cmp ax, strict word 0x800
    jb short .branch_6836
    jbe short .branch_6854
    cmp ax, strict word 0x900
    jb short .branch_686e
    jbe short .branch_685b
    cmp ax, strict word 0xa00
    je short .branch_6862
    jmp short .branch_686e
.branch_6836:
    cmp ax, strict word 0x600
    jb short .branch_686e
    jbe short .branch_6846
    cmp ax, strict word 0x700
    je short .branch_684d
    jmp short .branch_686e
.branch_6846:
    mov eax, 0x1c
    jmp short .branch_6867
.branch_684d:
    mov eax, 0x22
    jmp short .branch_6867
.branch_6854:
    mov eax, 0x35
    jmp short .branch_6867
.branch_685b:
    mov eax, 0x34
    jmp short .branch_6867
.branch_6862:
    mov eax, 0x3f
.branch_6867:
    mov edx, esi
    call .branch_ac38
.branch_686e:
    movsx eax, word [esp + 0x24]
    mov ax, word [nosplit eax*2 + STATE_84DD0_W4]
    jmp near .branch_671a
.branch_6880:
    mov esi, dword [esp + 0x1c]
    jmp near .branch_66ff
.branch_6889:
    movsx esi, word [STATE_EE476_W4]
.branch_6890:
    test esi, esi
    jl short .branch_68d8
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    movzx edx, byte [STATE_B31E_W2]
    mov ebx, edx
    shl ebx, 6
    sub dword [eax*8 + STATE_9D518_W4], ebx
    sub dword [eax*8 + STATE_9D530_W4], edx
    cmp dword [eax*8 + STATE_9D530_W4], 0
    jge short .branch_68d2
    mov eax, esi
    call FUNCTION_1A6B9
.branch_68d2:
    mov esi, dword [esp + 0x1c]
    jmp short .branch_6890
.branch_68d8:
    movsx esi, word [STATE_EE478_W4]
.branch_68df:
    test esi, esi
    jl short .branch_6938
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    movzx edx, byte [STATE_B31E_W2]
    sub dword [eax*8 + STATE_9D530_W4], edx
    mov edx, 0x3f
    sub edx, dword [eax*8 + STATE_9D530_W4]
    sar edx, 4
    add edx, strict dword 0x90
    mov word [eax*8 + STATE_9D520_W4], dx
    cmp dword [eax*8 + STATE_9D530_W4], 0
    jge short .branch_6932
    mov eax, esi
    call FUNCTION_1A6B9
.branch_6932:
    mov esi, dword [esp + 0x1c]
    jmp short .branch_68df
.branch_6938:
    movsx esi, word [STATE_EE47A_W4]
.branch_693f:
    test esi, esi
    jl short .branch_697b
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    movzx edx, byte [STATE_B31E_W2]
    sub dword [eax*8 + STATE_9D530_W4], edx
    cmp dword [eax*8 + STATE_9D530_W4], 0
    jge short .branch_6975
    mov eax, esi
    call FUNCTION_1A6B9
.branch_6975:
    mov esi, dword [esp + 0x1c]
    jmp short .branch_693f
.branch_697b:
    movsx esi, word [STATE_EE47E_W4]
.branch_6982:
    test esi, esi
    jl near .branch_6ab9
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx ebx, word [eax + STATE_9D524_W4]
    movzx edx, byte [STATE_B31E_W2]
    imul ebx, edx
    sar ebx, 4
    add dword [eax + STATE_9D510_W4], ebx
    movsx ebx, word [eax + STATE_9D526_W4]
    imul ebx, edx
    sar ebx, 4
    add dword [eax + STATE_9D514_W4], ebx
    movsx ebx, word [eax + STATE_9D528_W4]
    imul edx, ebx
    sar edx, 4
    add dword [eax + STATE_9D518_W4], edx
    movzx dx, byte [STATE_B31E_W2]
    shl edx, 7
    add word [eax + STATE_9D528_W4], dx
    movsx edx, word [eax + STATE_9D52C_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C5518_W4]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9D518_W4]
    jle short .branch_6a28
    mov dword [eax + STATE_9D518_W4], edx
    movsx edx, word [eax + STATE_9D528_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9D528_W4], dx
.branch_6a28:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movsx edx, word [eax + STATE_9D52C_W4]
    shl edx, 5
    mov edx, dword [edx + STATE_C5524_W4]
    sub edx, strict dword 0x400
    cmp edx, dword [eax + STATE_9D518_W4]
    jge short .branch_6a68
    mov dword [eax + STATE_9D518_W4], edx
    movsx edx, word [eax + STATE_9D528_W4]
    sar edx, 1
    neg edx
    mov word [eax + STATE_9D528_W4], dx
.branch_6a68:
    mov eax, esi
    shl eax, 2
    add eax, esi
    mov edx, dword [eax*8 + STATE_9D530_W4]
    sar edx, 2
    mov byte [eax*8 + STATE_9D51E_W4], dl
    mov edx, dword [eax*8 + STATE_9D530_W4]
    sar edx, 2
    mov byte [eax*8 + STATE_9D51F_W4], dl
    movzx edx, byte [STATE_B31E_W2]
    sub dword [eax*8 + STATE_9D530_W4], edx
    cmp dword [eax*8 + STATE_9D530_W4], 0
    jge short .branch_6ab0
    mov eax, esi
    call FUNCTION_1A6B9
.branch_6ab0:
    mov esi, dword [esp + 0x1c]
    jmp near .branch_6982
.branch_6ab9:
    movsx esi, word [STATE_EE498_W4]
.branch_6ac0:
    cmp esi, -1
    je near .branch_6ba1
    movsx eax, word [nosplit esi*2 + STATE_92A10_W4]
    mov dword [esp + 0x1c], eax
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    movzx edx, byte [STATE_B31E_W2]
    sub dword [eax + STATE_9D530_W4], edx
    cmp dword [eax + STATE_9D530_W4], strict dword 0xd2
    jge short .branch_6b18
    cmp dword [eax + STATE_9D530_W4], strict dword 0xaf
    jle short .branch_6b18
    mov dx, word [eax + STATE_9D52A_W4]
    inc edx
.branch_6b0c:
    mov word [eax + STATE_9D520_W4], dx
    jmp near .branch_6b98
.branch_6b18:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [eax + STATE_9D530_W4], strict dword 0x9b
    jge short .branch_6b43
    cmp dword [eax + STATE_9D530_W4], 0x78
    jle short .branch_6b43
    mov dx, word [eax + STATE_9D52A_W4]
    add edx, 2
    jmp short .branch_6b0c
.branch_6b43:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [eax + STATE_9D530_W4], 0x4b
    jge short .branch_6b6b
    cmp dword [eax + STATE_9D530_W4], 0x2d
    jle short .branch_6b6b
    mov dx, word [eax + STATE_9D52A_W4]
    add edx, 3
    jmp short .branch_6b0c
.branch_6b6b:
    mov eax, esi
    shl eax, 2
    add eax, esi
    shl eax, 3
    cmp dword [eax + STATE_9D530_W4], 0
    jge short .branch_6b98
    mov dx, word [eax + STATE_9D52A_W4]
    add edx, 8
    mov word [eax + STATE_9D520_W4], dx
    mov eax, esi
    xor edx, edx
    call FUNCTION_1A8DD
.branch_6b98:
    mov esi, dword [esp + 0x1c]
    jmp near .branch_6ac0
.branch_6ba1:
    add esp, 0x30
    jmp near .branch_952c
    nop
; Symbolic code-pointer dispatch table
    dd CODE_9CC3_W2
    dd CODE_9D39_W2
    dd CODE_9CDD_W2
    dd CODE_9D39_W2
    dd CODE_9CF7_W2
    dd CODE_9D07_W2
    dd CODE_9D12_W2
    dd CODE_9D22_W2
    dd CODE_AA8E_W2
    dd CODE_A95D_W2
    dd CODE_A99A_W2
    dd CODE_AA08_W2
.branch_6bda:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x28
    mov esi, eax
    mov dword [esp + 0x24], 0
    movsx edi, ax
    lea eax, [edi + edi]
    cmp byte [edi + STATE_B1A0_W2], 0
    je near .branch_6ca8
    movzx edx, byte [STATE_B31E_W2]
    lea ebx, [edx + edx]
    add edx, ebx
    movsx ebp, word [eax + STATE_AE10_W2]
    lea ebx, [ebp + 0xa00]
    and ebx, strict dword 0x7ff
    movsx ebx, word [nosplit ebx*2 + STATE_9C410_W4]
    mov dword [esp + 4], ebx
    movsx ebx, byte [edi + STATE_B1A0_W2]
    imul ebx, edx
    mov ecx, dword [esp + 4]
    imul ecx, ebx
    sar ecx, 4
    lea edx, [ebp + 0x800]
    and edx, strict dword 0x7ff
    movsx edx, word [nosplit edx*2 + STATE_9C410_W4]
    imul ebx, edx
    sar ebx, 4
    mov dl, byte [edi + STATE_B1A0_W2]
    mov byte [edi + STATE_B1BB_W2], dl
    push 0
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    push ebx
    push ecx
    mov ecx, STATE_AE34_W2
    add ecx, eax
    mov eax, edi
    shl eax, 2
    mov ebx, STATE_705C_W2
    add ebx, eax
    mov edx, STATE_7054_W2
    add edx, eax
    add eax, strict dword STATE_704C_W2
    call FUNCTION_1BBC6
    mov byte [edi + STATE_B1A0_W2], 0
    jmp near .branch_6dcc
.branch_6ca8:
    movsx ebx, byte [edi + STATE_B1BB_W2]
    movsx edx, byte [edi + STATE_B1B5_W2]
    or edx, ebx
    je near .branch_6dcc
    mov ax, word [eax + STATE_B16E_W2]
    xor al, al
    and ah, 1
    test ax, ax
    setg al
    movzx ecx, al
    movzx eax, byte [STATE_B31E_W2]
    lea edx, [eax + eax]
    add edx, eax
    shl edx, cl
    xor ecx, ecx
    xor ebx, ebx
    movsx eax, si
    cmp byte [eax + STATE_B1BB_W2], 0
    je short .branch_6d36
    movsx edi, word [nosplit eax*2 + STATE_AE10_W2]
    lea ebx, [edi + 0xa00]
    and ebx, strict dword 0x7ff
    movsx ecx, word [nosplit ebx*2 + STATE_9C410_W4]
    movsx ebx, byte [eax + STATE_B1BB_W2]
    imul ebx, edx
    imul ecx, ebx
    sar ecx, 4
    lea eax, [edi + 0x800]
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    imul ebx, eax
    sar ebx, 4
.branch_6d36:
    movsx eax, si
    cmp byte [eax + STATE_B1B5_W2], 0
    je short .branch_6d92
    movsx edi, word [nosplit eax*2 + STATE_AE10_W2]
    mov dword [esp + 4], edi
    add edi, strict dword 0x800
    and edi, strict dword 0x7ff
    movsx edi, word [nosplit edi*2 + STATE_9C410_W4]
    movsx eax, byte [eax + STATE_B1B5_W2]
    imul edx, eax
    imul edi, edx
    sar edi, 4
    add ecx, edi
    mov eax, dword [esp + 4]
    add eax, strict dword 0x600
    and eax, strict dword 0x7ff
    movsx eax, word [nosplit eax*2 + STATE_9C410_W4]
    imul eax, edx
    sar eax, 4
    add ebx, eax
.branch_6d92:
    push 0
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    push ebx
    push ecx
    movsx eax, si
    lea ecx, [eax + eax]
    add ecx, strict dword STATE_AE34_W2
    shl eax, 2
    mov ebx, STATE_705C_W2
    add ebx, eax
    mov edx, STATE_7054_W2
    add edx, eax
    add eax, strict dword STATE_704C_W2
    call FUNCTION_1BBC6
.branch_6dcc:
    movsx ebx, si
    lea eax, [ebx + ebx]
    movsx edx, word [eax + STATE_AE34_W2]
    shl edx, 5
    mov ecx, dword [edx + STATE_C5524_W4]
    mov dword [esp + 0x1c], ecx
    mov edx, dword [edx + STATE_C5518_W4]
    mov dword [esp + 0x14], edx
    cmp word [esp + 0x24], 0
    jne short .branch_6e60
    test byte [eax + STATE_B16F_W2], 2
    jne short .branch_6e60
    cmp byte [ebx + STATE_B1AF_W2], 0
    je short .branch_6e60
    movzx edx, byte [STATE_B31E_W2]
    mov ax, word [eax + STATE_B16E_W2]
    xor al, al
    and ah, 1
    test ax, ax
    jle short .branch_6e28
    mov eax, edx
    sar eax, 1
    add edx, eax
.branch_6e28:
    movsx eax, si
    movsx ebx, byte [eax + STATE_B1AF_W2]
    imul edx, ebx
    sar edx, 4
    mov dword [STATE_AF28_W2], edx
    mov ebx, edx
    movsx edx, word [nosplit eax*2 + STATE_AE10_W2]
    add edx, ebx
    mov word [nosplit eax*2 + STATE_AE10_W2], dx
    add dh, 8
    and dh, 7
    mov word [nosplit eax*2 + STATE_AE10_W2], dx
.branch_6e60:
    movsx eax, si
    lea edx, [eax + eax]
    test byte [edx + STATE_B16E_W2], 8
    jne near .branch_6f01
    test byte [edx + STATE_B16E_W2], 4
    jne near .branch_6f01
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], 0x64
    je near .branch_6f01
    cmp word [edx + STATE_AEEC_W2], 0
    jle near .branch_6f01
    cmp dword [eax + STATE_7874_W2], 0x64
    jge short .branch_6ebb
    cmp dword [eax + STATE_7874_W2], 0x5c
    jl short .branch_6ebb
    inc dword [eax + STATE_7874_W2]
    jmp near .branch_6f4f
.branch_6ebb:
    movsx eax, si
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], 0x64
    jle short .branch_6ede
    cmp dword [eax + STATE_7874_W2], 0x6c
    jg short .branch_6ede
    dec dword [eax + STATE_7874_W2]
    jmp near .branch_6f4f
.branch_6ede:
    movsx eax, si
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], 0x6c
    jle short .branch_6ef6
.branch_6eed:
    sub dword [eax + STATE_7874_W2], 8
    jmp short .branch_6f4f
.branch_6ef6:
    cmp dword [eax + STATE_7874_W2], 0x5c
    jge short .branch_6f4f
    jmp short .branch_6f48
.branch_6f01:
    movsx edx, si
    mov ax, word [nosplit edx*2 + STATE_B16E_W2]
    xor ah, ah
    and al, 8
    test ax, ax
    jle short .branch_6f23
    mov eax, edx
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], 0
    jg short .branch_6eed
.branch_6f23:
    movsx edx, si
    mov ax, word [nosplit edx*2 + STATE_B16E_W2]
    xor ah, ah
    and al, 4
    test ax, ax
    jle short .branch_6f4f
    mov eax, edx
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], strict dword 0xc8
    jge short .branch_6f4f
.branch_6f48:
    add dword [eax + STATE_7874_W2], 8
.branch_6f4f:
    mov edi, dword [esp + 0x1c]
    sub edi, strict dword 0x2000
    mov word [STATE_151B_W2], 0
    movsx edx, si
    movsx eax, word [nosplit edx*2 + STATE_AE34_W2]
    shl eax, 5
    cmp dword [eax + STATE_C552C_W4], 4
    je short .branch_6f86
    cmp dword [eax + STATE_C552C_W4], 5
    jne near .branch_7066
.branch_6f86:
    movsx edx, si
    mov ecx, dword [STATE_AF10_W2]
    sub ecx, dword [edx*4 + STATE_9134_W2]
    cmp ecx, 0x78
    jle short .branch_6fd7
    lea eax, [edx + edx]
    movsx ebx, word [eax + STATE_AE34_W2]
    shl ebx, 5
    cmp dword [ebx + STATE_C552C_W4], 4
    jne short .branch_6fc7
    cmp word [eax + STATE_AEEC_W2], 0
    jle short .branch_6fc7
    mov eax, edx
    mov edx, 0xfffffffd
    call FUNCTION_2051
.branch_6fc7:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    mov dword [eax*4 + STATE_9134_W2], edx
.branch_6fd7:
    sar ecx, 5
    mov dword [STATE_1517_W2], ecx
    cmp ecx, 2
    jle short .branch_6fef
    mov dword [STATE_1517_W2], 1
.branch_6fef:
    mov word [STATE_151B_W2], 1
    mov edi, 8
    add edi, dword [STATE_1517_W2]
    shl edi, 8
    mov eax, dword [esp + 0x1c]
    sub eax, edi
    mov edi, eax
    movsx edx, si
    mov eax, edx
    shl eax, 2
    lea ebx, [edi - 0x200]
    cmp ebx, dword [eax + STATE_705C_W2]
    jg short .branch_7075
    push 0
    push strict dword 0x400
    push strict dword 0x400
    push strict dword 0x80
    movzx ebx, byte [STATE_B31E_W2]
    shl ebx, 0xe
    neg ebx
    push ebx
    push ebx
    add edx, edx
    mov ecx, STATE_AE34_W2
    add ecx, edx
    mov ebx, STATE_705C_W2
    add ebx, eax
    mov edx, STATE_7054_W2
    add edx, eax
    add eax, strict dword STATE_704C_W2
    call FUNCTION_1BBC6
    jmp short .branch_7075
.branch_7066:
    mov eax, edx
    mov edx, dword [STATE_AF10_W2]
    mov dword [eax*4 + STATE_9134_W2], edx
.branch_7075:
    mov eax, dword [esp + 0x14]
    add eax, strict dword 0x1000
    cmp edi, eax
    jge short .branch_708c
    mov edi, dword [esp + 0x1c]
    add edi, dword [esp + 0x14]
    sar edi, 1
.branch_708c:
    movsx eax, si
    add eax, eax
    mov dx, word [eax + STATE_B16E_W2]
    xor dh, dh
    and dl, 1
    test dx, dx
    jle short .branch_70bf
    mov ax, word [eax + STATE_B16E_W2]
    xor al, al
    and ah, 1
    sub edi, strict dword 0x1000
    test ax, ax
    jle short .branch_70bf
    sub edi, strict dword 0x1800
.branch_70bf:
    movsx eax, si
    add eax, eax
    mov dx, word [eax + STATE_B16E_W2]
    xor dh, dh
    and dl, 2
    test dx, dx
    jle short .branch_70f2
    mov ax, word [eax + STATE_B16E_W2]
    xor al, al
    and ah, 1
    add edi, strict dword 0xc00
    test ax, ax
    jle short .branch_70f2
    add edi, strict dword 0xc00
.branch_70f2:
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    mov dl, byte [eax + STATE_C5520_W4]
    and dl, 2
    test dl, dl
    jbe short .branch_7169
    movsx edx, word [eax + STATE_C552A_W4]
    cmp dword [edx*4 + STATE_80D08_W4], -1
    jne short .branch_7125
    mov eax, edx
    call FUNCTION_162B2
.branch_7125:
    movsx ebx, si
    movsx eax, word [nosplit ebx*2 + STATE_AE34_W2]
    shl eax, 5
    movsx edx, word [eax + STATE_C552A_W4]
    mov eax, ebx
    mov ebx, dword [ebx*4 + STATE_704C_W2]
    sar ebx, 4
    and ebx, 0x3f
    shl ebx, 6
    add ebx, dword [edx*4 + STATE_80D08_W4]
    mov eax, dword [eax*4 + STATE_7054_W2]
    sar eax, 4
    and eax, 0x3f
    movzx eax, byte [ebx + eax]
    shl eax, 8
    sub edi, eax
.branch_7169:
    movsx eax, si
    shl eax, 2
    cmp edi, dword [eax + STATE_705C_W2]
    je near .branch_7294
    cmp byte [STATE_152E_W2], 0
    je near .branch_7248
    cmp edi, dword [eax + STATE_705C_W2]
    jle short .branch_71a0
    movzx edx, byte [STATE_B31E_W2]
    shl edx, 6
    add dword [eax + STATE_7064_W2], edx
.branch_71a0:
    cmp word [STATE_151B_W2], 0
    je short .branch_71d3
    movsx eax, si
    shl eax, 2
    cmp edi, dword [eax + STATE_705C_W2]
    jge short .branch_71fa
    sub edi, dword [eax + STATE_705C_W2]
    movzx edx, byte [STATE_B31E_W2]
    imul edx, edi
    sar edx, 5
    add dword [eax + STATE_7064_W2], edx
    jmp short .branch_71fa
.branch_71d3:
    movsx eax, si
    shl eax, 2
    cmp edi, dword [eax + STATE_705C_W2]
    jge short .branch_71fa
    sub edi, dword [eax + STATE_705C_W2]
    movzx edx, byte [STATE_B31E_W2]
    imul edx, edi
    sar edx, 5
    mov dword [eax + STATE_7064_W2], edx
.branch_71fa:
    movsx eax, si
    shl eax, 2
    mov edx, dword [eax + STATE_7064_W2]
    add dword [eax + STATE_705C_W2], edx
    mov edx, dword [esp + 0x1c]
    sub edx, strict dword 0x400
    cmp edx, dword [eax + STATE_705C_W2]
    jge short .branch_722e
    mov dword [eax + STATE_705C_W2], edx
    mov dword [eax + STATE_7064_W2], 0
.branch_722e:
    movsx eax, si
    shl eax, 2
    mov edx, dword [esp + 0x14]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_705C_W2]
    jle short .branch_7294
    jmp short .branch_7284
.branch_7248:
    mov dword [eax + STATE_705C_W2], edi
    mov edx, dword [esp + 0x1c]
    sub edx, strict dword 0x400
    cmp edx, edi
    jge short .branch_726c
    mov dword [eax + STATE_705C_W2], edx
    mov dword [eax + STATE_7064_W2], 0
.branch_726c:
    movsx eax, si
    shl eax, 2
    mov edx, dword [esp + 0x14]
    add edx, strict dword 0x400
    cmp edx, dword [eax + STATE_705C_W2]
    jle short .branch_7294
.branch_7284:
    mov dword [eax + STATE_705C_W2], edx
    mov dword [eax + STATE_7064_W2], 0
.branch_7294:
    movsx eax, si
    lea edi, [eax + eax]
    cmp byte [eax + STATE_B18C_W2], 2
    jne short .branch_7310
    mov dx, word [edi + STATE_B16E_W2]
    xor dh, dh
    and dl, 0x20
    test dx, dx
    jle short .branch_72cf
    shl eax, 2
    cmp dword [eax + STATE_706C_W2], 0x30
    jle short .branch_72cf
    mov edx, dword [eax + STATE_706C_W2]
    sar edx, 4
    sub dword [eax + STATE_706C_W2], edx
.branch_72cf:
    movsx edx, si
    mov ax, word [nosplit edx*2 + STATE_B16E_W2]
    xor ah, ah
    and al, 0x10
    test ax, ax
    jle near .branch_7507
    mov eax, edx
    shl eax, 2
    cmp dword [eax + STATE_706C_W2], strict dword 0x1000
    jge near .branch_7507
    mov edx, dword [eax + STATE_706C_W2]
    sar edx, 4
    add dword [eax + STATE_706C_W2], edx
    jmp near .branch_7507
.branch_7310:
    mov ax, word [edi + STATE_B16E_W2]
    xor ah, ah
    and al, 0x20
    test ax, ax
    jle near .branch_7450
    cmp word [edi + STATE_AE00_W2], 0x40
    jle near .branch_7450
    sub word [edi + STATE_AE00_W2], 8
    cmp si, word [STATE_333A_W2]
    jne near .branch_7450
    movsx edx, word [edi + STATE_AE00_W2]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov dword [esp + 0x20], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 8], ebx
    add eax, ebx
    dec eax
    mov dword [esp + 0x18], eax
    mov eax, ebp
    mov edx, ebx
    mov ebx, dword [esp + 0x20]
    mov ecx, dword [esp + 0x18]
    call FUNCTION_20915
    movsx edx, word [edi + STATE_AE00_W2]
    add edx, 8
    mov eax, edx
    sar eax, 1
    mov ecx, 0xa0
    sub ecx, eax
    lea eax, [edx + ebp - 1]
    mov dword [esp], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 0xc], ebx
    add eax, dword [esp + 8]
    lea edi, [eax - 1]
    push edi
    lea eax, [ebp - 1]
    push eax
    push ebx
    push ecx
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18C81
    push edi
    push dword [esp + 4]
    push dword [esp + 0x14]
    mov eax, dword [esp + 0x2c]
    inc eax
    push eax
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18C81
    mov eax, dword [esp + 8]
    dec eax
    push eax
    push dword [esp + 0x24]
    push dword [esp + 0x14]
    push ebp
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18C81
    push edi
    push dword [esp + 0x24]
    mov eax, dword [esp + 0x20]
    inc eax
    push eax
    push ebp
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18C81
.branch_7450:
    movsx eax, si
    add eax, eax
    mov dx, word [eax + STATE_B16E_W2]
    xor dh, dh
    and dl, 0x10
    test dx, dx
    jle near .branch_7507
    cmp word [eax + STATE_AE00_W2], strict word 0x140
    jg near .branch_7507
    add word [eax + STATE_AE00_W2], 8
    cmp si, word [STATE_333A_W2]
    jne near .branch_7507
    cmp word [eax + STATE_AE00_W2], strict word 0x140
    jle short .branch_74b1
    xor ebp, ebp
    mov dword [esp + 8], ebp
    mov dword [esp + 0x20], 0x13f
    mov dword [esp + 0x18], 0xc7
    jmp short .branch_74f4
.branch_74b1:
    movsx edx, word [eax + STATE_AE00_W2]
    mov ebp, edx
    sar ebp, 1
    mov eax, 0xa0
    sub eax, ebp
    mov ebp, eax
    add eax, edx
    dec eax
    mov dword [esp + 0x20], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 8], ebx
    add eax, ebx
    dec eax
    mov dword [esp + 0x18], eax
.branch_74f4:
    mov eax, ebp
    mov edx, dword [esp + 8]
    mov ebx, dword [esp + 0x20]
    mov ecx, dword [esp + 0x18]
    call FUNCTION_20915
.branch_7507:
    movsx eax, si
    mov dword [esp + 0x10], eax
    mov edi, eax
    shl edi, 2
    mov ecx, dword [edi + STATE_705C_W2]
    add ecx, strict dword 0x2000
    mov ebx, dword [edi + STATE_7054_W2]
    mov edx, dword [edi + STATE_704C_W2]
    lea ebp, [eax + eax]
    movsx eax, word [ebp + STATE_AE2C_W2]
    call FUNCTION_1A28A
    movsx edx, word [ebp + STATE_AE2C_W2]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dx, word [ebp + STATE_AE10_W2]
    mov word [eax*8 + STATE_9D522_W4], dx
    cmp word [ebp + STATE_AE34_W2], 0
    jl short .branch_7571
    mov ax, word [ebp + STATE_AE34_W2]
    cmp ax, word [STATE_EECDA_W4]
    jl short .branch_75a4
.branch_7571:
    movsx ebx, si
    mov edx, dword [ebx*4 + STATE_7054_W2]
    mov eax, dword [ebx*4 + STATE_704C_W2]
    call .branch_aa5c
    mov edx, eax
    mov eax, STATE_30A_W2
    call FUNCTION_21F35
    movzx ax, byte [STATE_B31E_W2]
    neg eax
    movsx edx, ax
    mov eax, ebx
    jmp short .branch_75e1
.branch_75a4:
    mov eax, dword [esp + 0x14]
    add eax, strict dword 0x800
    cmp eax, dword [esp + 0x1c]
    jle short .branch_75e6
    mov edx, dword [edi + STATE_7054_W2]
    mov eax, dword [edi + STATE_704C_W2]
    call .branch_aa5c
    mov edx, eax
    mov eax, STATE_30A_W2
    call FUNCTION_21F35
    movzx ax, byte [STATE_B31E_W2]
    neg eax
    movsx edx, ax
    mov eax, dword [esp + 0x10]
.branch_75e1:
    call FUNCTION_2051
.branch_75e6:
    movsx edi, si
    lea ebp, [edi + edi]
    mov ax, word [ebp + STATE_B16E_W2]
    xor al, al
    and ah, 4
    test ax, ax
    jle near .branch_78f3
    push strict dword 0x400
    push strict dword STATE_ADE8_W2
    push strict dword STATE_B186_W2
    push strict dword STATE_B18A_W2
    push strict dword STATE_B188_W2
    movsx eax, word [ebp + STATE_AE10_W2]
    push eax
    movsx ecx, word [ebp + STATE_AE34_W2]
    shl edi, 2
    mov ebx, dword [edi + STATE_705C_W2]
    mov edx, dword [edi + STATE_7054_W2]
    mov eax, dword [edi + STATE_704C_W2]
    call FUNCTION_1B2AA
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    cmp dword [eax + STATE_CD52C_W4], 7
    jne near .branch_7742
    cmp word [eax + STATE_CD522_W4], 0x36
    jne short .branch_7696
    mov edx, dword [edi + STATE_7054_W2]
    mov eax, dword [edi + STATE_704C_W2]
    call .branch_aa5c
    mov edx, eax
    mov eax, STATE_313_W2
    call FUNCTION_21F35
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    mov word [eax + STATE_CD522_W4], 0x35
    jmp short .branch_76d0
.branch_7696:
    cmp word [eax + STATE_CD520_W4], 0x36
    jne short .branch_76dd
    mov edx, dword [edi + STATE_7054_W2]
    mov eax, dword [edi + STATE_704C_W2]
    call .branch_aa5c
    mov edx, eax
    mov eax, STATE_313_W2
    call FUNCTION_21F35
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    mov word [eax + STATE_CD520_W4], 0x35
.branch_76d0:
    mov ax, word [STATE_B18A_W2]
    mov word [ebp + STATE_ADE4_W2], ax
.branch_76dd:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_ADE4_W2], 0
    jl short .branch_7742
    movzx dx, byte [STATE_B31E_W2]
    sub word [eax + STATE_ADE0_W2], dx
.branch_76fb:
    movsx edi, si
    lea edx, [edi + edi]
    cmp word [edx + STATE_ADE0_W2], 0
    jge short .branch_7742
    mov ebx, dword [edi*4 + STATE_7054_W2]
    mov eax, dword [edi*4 + STATE_704C_W2]
    add word [edx + STATE_ADE0_W2], 0x78
    mov edx, ebx
    call .branch_aa5c
    mov edx, eax
    mov eax, STATE_313_W2
    call FUNCTION_21F35
    mov eax, edi
    mov edx, 2
    call FUNCTION_2051
    jmp short .branch_76fb
.branch_7742:
    movsx eax, si
    cmp byte [eax + STATE_B190_W2], 0
    jne near .branch_78f9
    cmp word [STATE_B188_W2], 0
    jl short .branch_7784
    movsx edx, word [STATE_B188_W2]
    mov eax, edx
    shl eax, 5
    test word [eax + STATE_C552E_W4], 0xffff
    jne short .branch_777a
    mov eax, edx
    call FUNCTION_14FA
.branch_777a:
    movsx eax, si
    mov byte [eax + STATE_B190_W2], 1
.branch_7784:
    cmp word [STATE_B18A_W2], 0
    jl near .branch_78f9
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    mov eax, dword [eax + STATE_CD52C_W4]
    and eax, strict dword 0xffff
    cmp eax, 2
    jne near .branch_78f9
    xor edx, edx
    jmp short .branch_77f4
.branch_77b4:
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    mov ecx, dword [eax + STATE_CD52C_W4]
    or cx, 0xffff
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C552C_W4]
    or bx, 0xffff
    cmp ebx, ecx
    jne short .branch_77f3
    mov eax, dword [eax + STATE_C552C_W4]
    and eax, strict dword 0xffff
    cmp eax, 1
    je short .branch_77f3
    movsx eax, dx
    call FUNCTION_14FA
.branch_77f3:
    inc edx
.branch_77f4:
    movsx eax, word [STATE_EECDA_W4]
    cmp edx, eax
    jl short .branch_77b4
    movsx edx, word [STATE_EE470_W4]
.branch_7806:
    cmp edx, -1
    je short .branch_7849
    movsx ebx, word [nosplit edx*2 + STATE_92A10_W4]
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    mov ecx, dword [eax + STATE_CD52C_W4]
    or cx, 0xffff
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov eax, dword [eax*8 + STATE_9D530_W4]
    or ax, strict word 0xffff
    cmp eax, ecx
    jne short .branch_7845
    movsx eax, dx
    call FUNCTION_1FF7
.branch_7845:
    mov edx, ebx
    jmp short .branch_7806
.branch_7849:
    movsx eax, word [STATE_B18A_W2]
    shl eax, 5
    movsx edx, word [eax + STATE_CD522_W4]
    sub edx, strict dword 0x2da
    cmp edx, 7
    ja near .branch_78e7
    jmp dword cs:[edx*4 + CODE_8FFC_W2]
.branch_7871:
    mov word [eax + STATE_CD522_W4], 0x2db
    mov dword [eax + STATE_CD52C_W4], 0
    mov eax, 0x14
    jmp short .branch_78de
.branch_788b:
    mov word [eax + STATE_CD522_W4], 0x2dd
    mov dword [eax + STATE_CD52C_W4], 0
    mov eax, 0x19
    jmp short .branch_78de
.branch_78a5:
    mov word [eax + STATE_CD522_W4], 0x2df
.branch_78ae:
    mov eax, 0x57
    jmp short .branch_78de
.branch_78b5:
    mov word [eax + STATE_CD522_W4], 0x2de
    jmp short .branch_78ae
.branch_78c0:
    mov word [eax + STATE_CD522_W4], 0x2e1
    mov eax, 0x55
    jmp short .branch_78de
.branch_78d0:
    mov word [eax + STATE_CD522_W4], 0x2e0
    mov eax, 0x55
.branch_78de:
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_78e7:
    movsx eax, si
    mov byte [eax + STATE_B190_W2], 1
    jmp short .branch_78f9
.branch_78f3:
    mov byte [edi + STATE_B190_W2], al
.branch_78f9:
    movsx ebx, si
    lea eax, [ebx + ebx]
    mov dx, word [eax + STATE_B16E_W2]
    xor dl, dl
    and dh, 8
    test dx, dx
    jle near .branch_7a0a
    cmp word [eax + STATE_AF04_W2], 0
    jne near .branch_7a0a
    movsx edx, word [eax + STATE_AE34_W2]
    shl edx, 5
    cmp dword [edx + STATE_C552C_W4], 4
    je near .branch_7a0a
    cmp dword [edx + STATE_C552C_W4], 5
    je near .branch_7a0a
    mov edx, ebx
    mov ebx, dword [STATE_AF10_W2]
    mov dword [edx*4 + STATE_9144_W2], ebx
    mov dword [edx*4 + STATE_90D4_W2], ebx
    mov word [eax + STATE_AE9C_W2], 1
    mov dx, word [eax + STATE_AE9C_W2]
    mov word [eax + STATE_AE90_W2], dx
    mov word [eax + STATE_AF04_W2], dx
    cmp word [eax + STATE_AEFC_W2], 6
    jge short .branch_7996
    movsx eax, word [eax + STATE_AEFC_W2]
    cmp word [nosplit eax*2 + STATE_14B9_W2], 0
    je short .branch_79cb
.branch_7996:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_AEFC_W2], 6
    jle short .branch_79f2
    cmp word [eax + STATE_AEFC_W2], 0x11
    jge short .branch_79f2
    cmp word [eax + STATE_AEF0_W2], 0
    jle short .branch_79cb
    movsx eax, word [eax + STATE_AEFC_W2]
    cmp word [nosplit eax*2 + STATE_14B9_W2], 0
    jne short .branch_79f2
.branch_79cb:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AE9C_W2], 0
    mov dx, word [nosplit eax*2 + STATE_AE9C_W2]
    mov word [nosplit eax*2 + STATE_AE90_W2], dx
    mov word [nosplit eax*2 + STATE_AF04_W2], dx
    jmp short .branch_7a0a
.branch_79f2:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_AEFC_W2], 0xb
    jne short .branch_7a0a
    mov word [eax + STATE_AE98_W2], 0
.branch_7a0a:
    movsx ebx, si
    lea eax, [ebx + ebx]
    mov edx, ebx
    shl edx, 2
    cmp word [eax + STATE_AF04_W2], 0
    je near .branch_8478
    movsx ebx, word [eax + STATE_AEFC_W2]
    mov bx, word [nosplit ebx*2 + STATE_14DB_W2]
    cmp bx, strict word 0x460
    jb near .branch_7ad4
    jbe near .branch_7e4f
    cmp bx, strict word 0x492
    jb short .branch_7a9f
    jbe near .branch_7f62
    cmp bx, strict word 0x4b5
    jb short .branch_7a7e
    jbe near .branch_7f62
    cmp bx, strict word 0x4c0
    jb near .branch_84e7
    jbe near .branch_804f
    cmp bx, strict word 0x4dc
    je near .branch_8306
    jmp near .branch_84e7
.branch_7a7e:
    cmp bx, strict word 0x49f
    jb near .branch_84e7
    jbe near .branch_7f62
    cmp bx, strict word 0x4aa
    je near .branch_7f62
    jmp near .branch_84e7
.branch_7a9f:
    cmp bx, strict word 0x474
    jb short .branch_7acd
    jbe near .branch_7e4f
    cmp bx, strict word 0x47e
    jb near .branch_84e7
    jbe near .branch_7e4f
    cmp bx, strict word 0x488
.branch_7ac2:
    je near .branch_7e4f
    jmp near .branch_84e7
.branch_7acd:
    cmp bx, strict word 0x46a
    jmp short .branch_7ac2
.branch_7ad4:
    cmp bx, strict word 0x42e
    jb short .branch_7b12
    jbe near .branch_7dba
    cmp bx, strict word 0x442
    jb short .branch_7b02
    jbe short .branch_7b50
    cmp bx, strict word 0x44c
    jb near .branch_84e7
    jbe near .branch_7cac
    cmp bx, strict word 0x456
    jmp short .branch_7ac2
.branch_7b02:
    cmp bx, strict word 0x438
    je near .branch_7e0e
    jmp near .branch_84e7
.branch_7b12:
    cmp bx, strict word 0x410
    jb short .branch_7b40
    jbe near .branch_7cac
    cmp bx, strict word 0x41a
    jb near .branch_84e7
    jbe near .branch_7d21
    cmp bx, strict word 0x424
    je near .branch_7d79
    jmp near .branch_84e7
.branch_7b40:
    cmp bx, strict word 0x406
    je near .branch_7cac
    jmp near .branch_84e7
.branch_7b50:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 2
    jne short .branch_7bd1
.branch_7b74:
    xor eax, eax
    push eax
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    push eax
    movsx eax, si
    push dword [eax*4 + STATE_7874_W2]
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_AE10_W2]
    push eax
    movsx eax, si
    mov ecx, dword [eax*4 + STATE_705C_W2]
    movsx eax, si
    mov ebx, dword [eax*4 + STATE_7054_W2]
    movsx eax, si
    mov edx, dword [eax*4 + STATE_704C_W2]
    movsx eax, si
    call .branch_1a9a
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AE9C_W2], 0
    jmp near .branch_84dc
.branch_7bd1:
    cmp dword [STATE_AE94_W2], 0x64
    jle short .branch_7c06
.branch_7bda:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AF04_W2], 0
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AE90_W2], 9
    jmp near .branch_84e7
.branch_7c06:
    cmp dword [STATE_AE94_W2], 0x58
    jle short .branch_7c21
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 6
    jmp near .branch_84dc
.branch_7c21:
    cmp dword [STATE_AE94_W2], 0x46
    jle short .branch_7c3c
.branch_7c2a:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 5
    jmp near .branch_84dc
.branch_7c3c:
    cmp dword [STATE_AE94_W2], 0x38
    jle short .branch_7c57
.branch_7c45:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 4
    jmp near .branch_84dc
.branch_7c57:
    cmp dword [STATE_AE94_W2], 0x30
    jle short .branch_7c72
.branch_7c60:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 3
    jmp near .branch_84dc
.branch_7c72:
    cmp dword [STATE_AE94_W2], 0x20
    jle short .branch_7c8d
.branch_7c7b:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 2
    jmp near .branch_84dc
.branch_7c8d:
    cmp dword [STATE_AE94_W2], 0xa
    jle near .branch_82f4
.branch_7c9a:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 1
    jmp near .branch_84e7
.branch_7cac:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 2
    je near .branch_7b74
    cmp dword [STATE_AE94_W2], 0x58
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], 0x46
    jg near .branch_7c2a
    cmp dword [STATE_AE94_W2], 0x38
.branch_7cf5:
    jg near .branch_7c45
    cmp dword [STATE_AE94_W2], 0x30
.branch_7d02:
    jg near .branch_7c60
.branch_7d08:
    cmp dword [STATE_AE94_W2], 0x20
    jg near .branch_7c7b
    cmp dword [STATE_AE94_W2], 0xa
    jmp near .branch_82ee
.branch_7d21:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 2
    je near .branch_7b74
    cmp dword [STATE_AE94_W2], 0x64
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], 0x58
    jg near .branch_7c2a
    cmp dword [STATE_AE94_W2], 0x3c
    jg near .branch_7c45
    cmp dword [STATE_AE94_W2], 0x3c
    jmp short .branch_7d02
.branch_7d79:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 2
    je near .branch_7b74
    cmp dword [STATE_AE94_W2], 0x58
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], 0x42
    jmp near .branch_7cf5
.branch_7dba:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 2
    je near .branch_7b74
    cmp dword [STATE_AE94_W2], 0x44
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], 0x30
    jle near .branch_7d08
.branch_7dfc:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 3
    jmp near .branch_84e7
.branch_7e0e:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 2
    je near .branch_7b74
    cmp dword [STATE_AE94_W2], 0x58
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], 0x3c
    jmp near .branch_7cf5
.branch_7e4f:
    movsx edx, si
    mov eax, edx
    shl eax, 2
    mov ebx, dword [STATE_AF10_W2]
    sub ebx, dword [eax + STATE_9144_W2]
    mov dword [STATE_AE94_W2], ebx
    lea edi, [edx + edx]
    cmp word [edi + STATE_AE90_W2], 0
    jne short .branch_7eba
    movzx ebx, byte [edi + STATE_AEFC_W2]
    push ebx
    movsx ebx, word [edi + STATE_AE34_W2]
    push ebx
    push dword [eax + STATE_7874_W2]
    movsx ebx, word [edi + STATE_AE10_W2]
    push ebx
    mov ecx, dword [eax + STATE_705C_W2]
    mov ebx, dword [eax + STATE_7054_W2]
    mov ebp, dword [eax + STATE_704C_W2]
    mov eax, edx
    mov edx, ebp
.branch_7eaa:
    call .branch_1a9a
    mov word [edi + STATE_AE9C_W2], 0
    jmp short .branch_7ef5
.branch_7eba:
    cmp dword [STATE_AE94_W2], 0x6c
    jle short .branch_7ee3
.branch_7ec3:
    mov word [edi + STATE_AEDC_W2], 0
    mov word [edi + STATE_AF04_W2], 0
    mov word [edi + STATE_AE90_W2], 9
    jmp near .branch_84e7
.branch_7ee3:
    cmp dword [STATE_AE94_W2], 0x48
    jle short .branch_7f01
.branch_7eec:
    mov word [edi + STATE_AEDC_W2], 5
.branch_7ef5:
    dec word [edi + STATE_AE90_W2]
    jmp near .branch_84e7
.branch_7f01:
    cmp dword [STATE_AE94_W2], 0x3c
    jle short .branch_7f15
    mov word [edi + STATE_AEDC_W2], 4
    jmp short .branch_7ef5
.branch_7f15:
    cmp dword [STATE_AE94_W2], 0x30
    jle short .branch_7f29
    mov word [edi + STATE_AEDC_W2], 3
    jmp short .branch_7ef5
.branch_7f29:
    cmp dword [STATE_AE94_W2], 0x20
    jle short .branch_7f3d
    mov word [edi + STATE_AEDC_W2], 2
    jmp short .branch_7ef5
.branch_7f3d:
    cmp dword [STATE_AE94_W2], 0x10
    jle short .branch_7f54
.branch_7f46:
    mov word [edi + STATE_AEDC_W2], 1
    jmp near .branch_84e7
.branch_7f54:
    mov word [edi + STATE_AEDC_W2], 0
    jmp near .branch_84e7
.branch_7f62:
    movsx edx, si
    mov eax, edx
    shl eax, 2
    mov ebx, dword [STATE_AF10_W2]
    sub ebx, dword [eax + STATE_9144_W2]
    mov dword [STATE_AE94_W2], ebx
    lea edi, [edx + edx]
    cmp word [edi + STATE_AE90_W2], 0
    jne short .branch_7fc4
    movzx ebx, byte [edi + STATE_AEFC_W2]
    push ebx
    movsx ebx, word [edi + STATE_AE34_W2]
    push ebx
    push dword [eax + STATE_7874_W2]
    movsx ebx, word [edi + STATE_AE10_W2]
    push ebx
    mov ecx, dword [eax + STATE_705C_W2]
    mov ebp, dword [eax + STATE_7054_W2]
    mov ebx, dword [eax + STATE_704C_W2]
    mov eax, edx
    mov edx, ebx
    mov ebx, ebp
    jmp near .branch_7eaa
.branch_7fc4:
    cmp dword [STATE_AE94_W2], strict dword 0x86
    jg near .branch_7ec3
    cmp dword [STATE_AE94_W2], 0x6e
    jle short .branch_7feb
    mov word [edi + STATE_AEDC_W2], 6
    jmp near .branch_7ef5
.branch_7feb:
    cmp dword [STATE_AE94_W2], 0x5e
    jg near .branch_7eec
    cmp dword [STATE_AE94_W2], 0x52
    jle short .branch_800f
    mov word [edi + STATE_AEDC_W2], 4
    jmp near .branch_84e7
.branch_800f:
    cmp dword [STATE_AE94_W2], 0x46
    jle short .branch_8026
    mov word [edi + STATE_AEDC_W2], 3
    jmp near .branch_84e7
.branch_8026:
    cmp dword [STATE_AE94_W2], 0x20
    jle short .branch_803d
    mov word [edi + STATE_AEDC_W2], 2
    jmp near .branch_84e7
.branch_803d:
    cmp dword [STATE_AE94_W2], 0xc
    jg near .branch_7f46
    jmp near .branch_7f54
.branch_804f:
    movsx eax, si
    mov edx, dword [STATE_AF10_W2]
    sub edx, dword [eax*4 + STATE_9144_W2]
    mov dword [STATE_AE94_W2], edx
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 0
    jne short .branch_80e4
.branch_8073:
    movsx eax, si
    movzx eax, byte [nosplit eax*2 + STATE_AEFC_W2]
    push eax
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    push eax
    movsx eax, si
    push dword [eax*4 + STATE_7874_W2]
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_AE10_W2]
    push eax
    movsx eax, si
    mov ecx, dword [eax*4 + STATE_705C_W2]
    movsx eax, si
    mov ebx, dword [eax*4 + STATE_7054_W2]
    movsx eax, si
    mov edx, dword [eax*4 + STATE_704C_W2]
    movsx eax, si
    call .branch_1a9a
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AE9C_W2], 0
.branch_80d4:
    movsx eax, si
    dec word [nosplit eax*2 + STATE_AE90_W2]
    jmp near .branch_84e7
.branch_80e4:
    cmp dword [STATE_AE94_W2], strict dword 0x2d0
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], strict dword 0x2bc
    jg near .branch_7c9a
    cmp dword [STATE_AE94_W2], strict dword 0x2ad
    jle short .branch_8122
.branch_8110:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 2
    jmp near .branch_84e7
.branch_8122:
    cmp dword [STATE_AE94_W2], strict dword 0x294
    jg near .branch_7dfc
    cmp dword [STATE_AE94_W2], strict dword 0x27e
    jle short .branch_8150
.branch_813e:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 4
    jmp near .branch_84e7
.branch_8150:
    cmp dword [STATE_AE94_W2], strict dword 0x274
    jle short .branch_816e
.branch_815c:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 5
    jmp near .branch_84e7
.branch_816e:
    cmp dword [STATE_AE94_W2], strict dword 0x258
    jle short .branch_818c
.branch_817a:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 6
    jmp near .branch_84e7
.branch_818c:
    cmp dword [STATE_AE94_W2], strict dword 0x244
    jle short .branch_81bc
.branch_8198:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AE90_W2], 1
    jne near .branch_84e7
    jmp near .branch_80d4
.branch_81bc:
    cmp dword [STATE_AE94_W2], strict dword 0x226
    jle short .branch_81e7
.branch_81c8:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 6
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AE90_W2], 1
    jmp near .branch_84e7
.branch_81e7:
    cmp dword [STATE_AE94_W2], strict dword 0x208
    jg short .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0x1ea
    jg short .branch_81c8
    cmp dword [STATE_AE94_W2], strict dword 0x1cc
    jg short .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0x1ae
    jg short .branch_81c8
    cmp dword [STATE_AE94_W2], strict dword 0x190
    jg near .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0x172
    jg short .branch_81c8
    cmp dword [STATE_AE94_W2], strict dword 0x154
    jg near .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0x136
    jg near .branch_81c8
    cmp dword [STATE_AE94_W2], strict dword 0x118
    jg near .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0xfa
    jg near .branch_81c8
    cmp dword [STATE_AE94_W2], strict dword 0xdc
    jg near .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0xbe
    jg near .branch_81c8
    cmp dword [STATE_AE94_W2], strict dword 0xa0
    jg near .branch_8198
    cmp dword [STATE_AE94_W2], strict dword 0x82
    jg near .branch_81c8
    cmp dword [STATE_AE94_W2], 0x64
    jg near .branch_8198
    cmp dword [STATE_AE94_W2], 0x56
    jg near .branch_813e
    cmp dword [STATE_AE94_W2], 0x46
    jg near .branch_7dfc
    cmp dword [STATE_AE94_W2], 0x2e
.branch_82e1:
    jg near .branch_8110
    cmp dword [STATE_AE94_W2], 0xc
.branch_82ee:
    jg near .branch_7c9a
.branch_82f4:
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0
    jmp near .branch_84e7
.branch_8306:
    mov ebx, dword [STATE_AF10_W2]
    sub ebx, dword [edx + STATE_9144_W2]
    mov dword [STATE_AE94_W2], ebx
    cmp word [eax + STATE_AE90_W2], 0
    je near .branch_8073
    cmp dword [STATE_AE94_W2], strict dword 0xf0
    jg near .branch_7bda
    cmp dword [STATE_AE94_W2], strict dword 0xe4
    jle short .branch_8354
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0xf
    jmp near .branch_80d4
.branch_8354:
    cmp dword [STATE_AE94_W2], strict dword 0xd0
    jle short .branch_8372
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0xe
    jmp near .branch_80d4
.branch_8372:
    cmp dword [STATE_AE94_W2], strict dword 0xb4
    jle short .branch_8390
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0xd
    jmp near .branch_80d4
.branch_8390:
    cmp dword [STATE_AE94_W2], strict dword 0xa0
    jle short .branch_83ae
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0xc
    jmp near .branch_84e7
.branch_83ae:
    cmp dword [STATE_AE94_W2], strict dword 0x90
    jle short .branch_83cc
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0xb
    jmp near .branch_84e7
.branch_83cc:
    cmp dword [STATE_AE94_W2], 0x7e
    jle short .branch_83e7
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 0xa
    jmp near .branch_84e7
.branch_83e7:
    cmp dword [STATE_AE94_W2], 0x74
    jle short .branch_8402
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 9
    jmp near .branch_84e7
.branch_8402:
    cmp dword [STATE_AE94_W2], 0x6a
    jle short .branch_841d
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 8
    jmp near .branch_84e7
.branch_841d:
    cmp dword [STATE_AE94_W2], 0x60
    jle short .branch_8438
    movsx eax, si
    mov word [nosplit eax*2 + STATE_AEDC_W2], 7
    jmp near .branch_84e7
.branch_8438:
    cmp dword [STATE_AE94_W2], 0x48
    jg near .branch_817a
    cmp dword [STATE_AE94_W2], 0x40
    jg near .branch_815c
    cmp dword [STATE_AE94_W2], 0x32
    jg near .branch_813e
    cmp dword [STATE_AE94_W2], 0x24
    jg near .branch_7dfc
    cmp dword [STATE_AE94_W2], 0x18
    jmp near .branch_82e1
.branch_8478:
    cmp word [eax + STATE_AE90_W2], 9
    jne short .branch_84e7
    cmp word [eax + STATE_AE9C_W2], 0
    je short .branch_84e7
    movsx ecx, word [eax + STATE_AEFC_W2]
    cmp word [nosplit ecx*2 + STATE_14DB_W2], strict word 0x438
    jge short .branch_84a3
    push 0
    jmp short .branch_84ab
.branch_84a3:
    movzx ecx, byte [eax + STATE_AEFC_W2]
    push ecx
.branch_84ab:
    movsx ecx, word [eax + STATE_AE34_W2]
    push ecx
    push dword [edx + STATE_7874_W2]
    movsx eax, word [eax + STATE_AE10_W2]
    push eax
    mov ecx, dword [edx + STATE_705C_W2]
    mov edi, dword [edx + STATE_7054_W2]
    mov edx, dword [edx + STATE_704C_W2]
    mov eax, ebx
    mov ebx, edi
    call .branch_1a9a
.branch_84dc:
    movsx eax, si
    inc word [nosplit eax*2 + STATE_AE90_W2]
.branch_84e7:
    movsx ebx, si
    lea eax, [ebx + ebx]
    movsx edx, word [eax + STATE_B16E_W2]
    sar edx, 0xe
    and edx, 3
    cmp edx, 3
    ja near .branch_863c
    jmp dword cs:[edx*4 + CODE_901C_W2]
.branch_850b:
    mov dx, word [eax + STATE_AEFC_W2]
    cmp dx, word [STATE_1483_W2]
    je near .branch_863c
    mov dx, word [STATE_1483_W2]
    mov word [eax + STATE_AED8_W2], dx
    mov word [eax + STATE_AEF4_W2], 1
.branch_8536:
    mov edx, dword [STATE_AF10_W2]
    mov dword [ebx*4 + STATE_913C_W2], edx
    jmp near .branch_863c
.branch_8548:
    xor ebx, ebx
    mov ax, word [eax + STATE_AEC0_W2]
    inc eax
    cmp ax, strict word 6
    jle short .branch_855d
    mov eax, 1
.branch_855d:
    cmp bx, 6
    jge short .branch_8580
    movsx edx, ax
    cmp word [nosplit edx*2 + STATE_14B9_W2], 0
    jne short .branch_8580
    inc eax
    cmp ax, strict word 6
    jle short .branch_857d
    mov eax, 1
.branch_857d:
    inc ebx
    jmp short .branch_855d
.branch_8580:
    cmp bx, 5
    jl short .branch_8597
    movsx edx, si
    cmp ax, word [nosplit edx*2 + STATE_AEFC_W2]
    je near .branch_863c
.branch_8597:
    movsx ebx, si
    mov word [nosplit ebx*2 + STATE_AEC0_W2], ax
    mov word [nosplit ebx*2 + STATE_AED8_W2], ax
    mov word [nosplit ebx*2 + STATE_AEF4_W2], 1
    jmp short .branch_8536
.branch_85b6:
    xor ebx, ebx
    mov ax, word [eax + STATE_AEBC_W2]
    inc eax
    cmp ax, strict word 0xc
    jle short .branch_85cb
    mov eax, 7
.branch_85cb:
    cmp bx, 6
    jge short .branch_85ee
    movsx edx, ax
    cmp word [nosplit edx*2 + STATE_14B9_W2], 0
    jne short .branch_85ee
    inc eax
    cmp ax, strict word 0xc
    jle short .branch_85eb
    mov eax, 7
.branch_85eb:
    inc ebx
    jmp short .branch_85cb
.branch_85ee:
    cmp bx, 5
    jl short .branch_8601
    movsx edx, si
    cmp ax, word [nosplit edx*2 + STATE_AEFC_W2]
    je short .branch_863c
.branch_8601:
    movsx ebx, si
    mov word [nosplit ebx*2 + STATE_AEBC_W2], ax
    mov word [nosplit ebx*2 + STATE_AED8_W2], ax
    mov word [nosplit ebx*2 + STATE_AEF4_W2], 1
    mov edx, dword [STATE_AF10_W2]
    mov dword [ebx*4 + STATE_913C_W2], edx
    mov eax, 0x37
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
.branch_863c:
    cmp word [STATE_1511_W2], 0
    jne short .branch_8662
    movsx eax, si
    cmp byte [eax + STATE_B1BB_W2], 0x7b
    jge short .branch_8662
    movsx edx, byte [eax + STATE_B1BB_W2]
    cmp edx, -0x7b
    jg near .branch_870b
.branch_8662:
    movsx edx, si
    cmp byte [edx + STATE_B1A6_W2], 4
    jb near .branch_86f7
    lea eax, [edx + edx]
    mov bx, word [eax + STATE_AF08_W2]
    inc ebx
    xor bh, bh
    and bl, 0xf
    mov word [eax + STATE_AF08_W2], bx
    cmp word [eax + STATE_AEF4_W2], 0
    jne short .branch_86bb
    movsx eax, bx
    mov ebx, 8
    sub ebx, eax
    mov eax, ebx
    call FUNCTION_2529D
    mov ebx, 8
    sub ebx, eax
    add ebx, ebx
    mov dword [edx*4 + STATE_915C_W2], ebx
    mov dword [edx*4 + STATE_9154_W2], ebx
.branch_86bb:
    movsx eax, si
    mov edx, eax
    movsx eax, word [nosplit eax*2 + STATE_AF08_W2]
    mov ebx, 8
    sub ebx, eax
    mov eax, ebx
    call FUNCTION_2529D
    mov ebx, 8
    sub ebx, eax
    lea eax, [ebx + ebx]
    add eax, dword [edx*4 + STATE_9164_W2]
    mov dword [edx*4 + STATE_7874_W2], eax
    mov word [STATE_1511_W2], 1
.branch_86f7:
    movsx eax, si
    mov word [STATE_1511_W2], 0
    inc byte [eax + STATE_B1A6_W2]
    jmp short .branch_8738
.branch_870b:
    mov byte [eax + STATE_B1A6_W2], 0
    mov word [nosplit eax*2 + STATE_AF08_W2], 0
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], 0x64
    jge short .branch_8730
    inc dword [eax + STATE_7874_W2]
    jmp short .branch_8738
.branch_8730:
    jle short .branch_8738
    dec dword [eax + STATE_7874_W2]
.branch_8738:
    movsx edx, si
    lea eax, [edx + edx]
    cmp word [eax + STATE_AEF4_W2], 0
    je near .branch_87f3
    mov word [eax + STATE_AF04_W2], 0
    shl edx, 2
    cmp word [eax + STATE_AED8_W2], 0x64
    jge short .branch_87b7
    mov ebx, dword [STATE_AF10_W2]
    sub ebx, dword [edx + STATE_913C_W2]
    add ebx, ebx
    mov dword [edx + STATE_9154_W2], ebx
    movsx ebx, word [eax + STATE_AEFC_W2]
    movsx ebx, word [nosplit ebx*2 + STATE_1487_W2]
    cmp ebx, dword [edx + STATE_9154_W2]
    jg short .branch_87f3
    mov bx, word [eax + STATE_AED8_W2]
    mov word [eax + STATE_AEFC_W2], bx
    mov word [eax + STATE_AED8_W2], 0x3e7
    mov eax, dword [STATE_AF10_W2]
    mov dword [edx + STATE_913C_W2], eax
    mov dword [edx + STATE_9144_W2], eax
    jmp short .branch_87f3
.branch_87b7:
    movsx ebx, word [eax + STATE_AEFC_W2]
    movsx ecx, word [nosplit ebx*2 + STATE_1487_W2]
    mov ebx, dword [STATE_AF10_W2]
    sub ebx, dword [edx + STATE_913C_W2]
    add ebx, ebx
    sub ecx, ebx
    mov dword [edx + STATE_9154_W2], ecx
    test ecx, ecx
    jg short .branch_87f3
    mov word [eax + STATE_AEF4_W2], 0
    mov dword [edx + STATE_9154_W2], 0
.branch_87f3:
    movsx eax, si
    lea edx, [eax + eax]
    cmp word [edx + STATE_AE8C_W2], 0
    je short .branch_882d
    mov ebx, dword [STATE_AF10_W2]
    sub ebx, dword [eax*4 + STATE_90CC_W2]
    cmp ebx, 0x20
    jle short .branch_882d
    mov eax, dword [STATE_AF38_W2]
    call FUNCTION_38
    call FUNCTION_14EDE
    mov word [edx + STATE_AE8C_W2], 0
.branch_882d:
    movsx eax, si
    mov dx, word [nosplit eax*2 + STATE_B16E_W2]
    xor dl, dl
    and dh, 0x10
    test dx, dx
    jle short .branch_888c
    cmp byte [eax + STATE_B18E_W2], 0
    jne short .branch_8892
    cmp byte [eax + STATE_B18C_W2], 3
    jne short .branch_886b
    mov byte [eax + STATE_B18C_W2], 2
    cmp si, word [STATE_333A_W2]
    jne short .branch_8880
    call FUNCTION_1D3AB
    jmp short .branch_8880
.branch_886b:
    mov byte [eax + STATE_B18C_W2], 3
    cmp si, word [STATE_333A_W2]
    jne short .branch_8880
    call .branch_ab90
.branch_8880:
    movsx eax, si
    mov byte [eax + STATE_B18E_W2], 1
    jmp short .branch_8892
.branch_888c:
    mov byte [eax + STATE_B18E_W2], dl
.branch_8892:
    add esp, 0x28
    jmp near .branch_952c
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x30
    mov edi, eax
    mov ebx, edx
    test edx, edx
    jge short .branch_88ae
    xor ebx, edx
    jmp short .branch_88bb
.branch_88ae:
    cmp edx, strict dword 0x100
    jle short .branch_88bb
    mov ebx, 0x100
.branch_88bb:
    movsx edx, word [STATE_EECCE_W4]
.branch_88c2:
    cmp edx, -1
    je near .branch_89a3
    mov ecx, dword [edx*4 + STATE_704C_W2]
    sub ecx, dword [edx*4 + STATE_6DE4_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_6DE4_W2]
    mov dword [esp + edx*4 + 0x20], ecx
    mov ecx, dword [edx*4 + STATE_7054_W2]
    sub ecx, dword [edx*4 + STATE_6DEC_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_6DEC_W2]
    mov dword [esp + edx*4 + 8], ecx
    mov ecx, dword [edx*4 + STATE_705C_W2]
    sub ecx, dword [edx*4 + STATE_6DF4_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_6DF4_W2]
    mov dword [esp + edx*4], ecx
    mov ecx, dword [edx*4 + STATE_7874_W2]
    sub ecx, dword [edx*4 + STATE_7044_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_7044_W2]
    mov dword [esp + edx*4 + 0x18], ecx
    movsx esi, word [nosplit edx*2 + STATE_AE10_W2]
    movsx ecx, word [nosplit edx*2 + STATE_ADFC_W2]
    add esi, strict dword 0x400
    sub esi, ecx
    and esi, strict dword 0x7ff
    sub esi, strict dword 0x400
    imul esi, ebx
    sar esi, 8
    add ecx, esi
    mov word [nosplit esp + edx*2 + 0x28], cx
    mov ecx, dword [edx*4 + STATE_706C_W2]
    sub ecx, dword [edx*4 + STATE_6DFC_W2]
    imul ecx, ebx
    sar ecx, 8
    add ecx, dword [edx*4 + STATE_6DFC_W2]
    mov dword [esp + edx*4 + 0x10], ecx
    movsx edx, word [nosplit edx*2 + STATE_84DD0_W4]
    jmp near .branch_88c2
.branch_89a3:
    movsx ebx, di
    mov eax, ebx
    shl eax, 2
    lea edx, [ebx + ebx]
    cmp byte [ebx + STATE_B18C_W2], 3
    jne near .branch_8ccd
    mov bx, word [esp + edx + 0x28]
    mov word [STATE_B1A2_W2], bx
    mov bx, word [STATE_147A_W2]
    add word [esp + edx + 0x28], bx
    cmp word [STATE_147D_W2], 0
    je short .branch_8a0f
    mov edx, dword [esp + eax + 0x18]
    mov dword [STATE_AEF8_W2], edx
    mov edx, dword [esp + eax]
    mov dword [STATE_AEE8_W2], edx
    mov dword [esp + eax + 0x18], 0
    movsx edx, word [esp + 0x2c]
    shl edx, 5
    mov edx, dword [edx + STATE_C5518_W4]
    add edx, strict dword 0x400
    mov dword [esp + eax], edx
.branch_8a0f:
    movsx ebp, di
    lea esi, [byte ebp + ebp + 0]
    mov ax, word [esi + STATE_AE34_W2]
    mov dword [esp + 0x2c], eax
    lea eax, [esp + 0x2c]
    push eax
    push dword [esp + ebp*4 + 0x1c]
    movsx ecx, word [esp + esi + 0x30]
    mov ebx, dword [esp + ebp*4 + 8]
    mov edx, dword [esp + ebp*4 + 0x10]
    mov eax, dword [esp + ebp*4 + 0x28]
    call FUNCTION_10107
    cmp word [esi + STATE_AEEC_W2], 0
    jle short .branch_8a66
    movsx edx, word [esp + esi + 0x28]
    mov eax, ebp
    call .branch_26d2
    mov ax, word [STATE_B1A2_W2]
    mov word [esp + esi + 0x28], ax
    call FUNCTION_176BA
.branch_8a66:
    cmp word [STATE_147D_W2], 0
    je short .branch_8a86
    movsx eax, di
    mov edx, dword [STATE_AEF8_W2]
    mov dword [esp + eax*4 + 0x18], edx
    mov edx, dword [STATE_AEE8_W2]
    mov dword [esp + eax*4], edx
.branch_8a86:
    movsx eax, word [STATE_333A_W2]
    cmp word [nosplit eax*2 + STATE_AEEC_W2], 0
    jg near .branch_8c60
    movsx eax, di
    shl eax, 2
    cmp dword [eax + STATE_7874_W2], strict dword 0x12c
    jge short .branch_8ab5
    add dword [eax + STATE_7874_W2], 4
.branch_8ab5:
    movsx edx, di
    movsx eax, word [nosplit edx*2 + STATE_AE34_W2]
    shl eax, 5
    mov ebx, dword [eax + STATE_C5524_W4]
    sub ebx, strict dword 0x400
    mov eax, edx
    shl eax, 2
    cmp ebx, dword [eax + STATE_705C_W2]
    jle short .branch_8ae6
    add dword [eax + STATE_705C_W2], strict dword 0x100
.branch_8ae6:
    movsx eax, di
    cmp dword [eax*4 + STATE_7874_W2], strict dword 0xc8
    jl short .branch_8b2b
    cmp word [STATE_15EA_W2], 1
    je short .branch_8b2b
    mov eax, dword [STATE_AF10_W2]
    mov dword [STATE_AEB0_W2], eax
    mov word [STATE_15EA_W2], 1
    mov dword [STATE_AE94_W2], 0
    mov eax, 0x5b
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_8b2b:
    cmp dword [STATE_AE94_W2], strict dword 0x180
    jge near .branch_8bc0
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [STATE_AEB0_W2]
    mov dword [STATE_AE94_W2], eax
    mov ecx, dword [STATE_AE94_W2]
    shl ecx, 4
    cmp dword [STATE_AE94_W2], strict dword 0x80
    jge short .branch_8b7a
    push strict dword 0x262
    mov ebx, dword [STATE_AE94_W2]
    shl ebx, 9
    mov eax, 0xa00000
    mov edx, 0x640000
    jmp short .branch_8bbb
.branch_8b7a:
    cmp dword [STATE_AE94_W2], strict dword 0x100
    jge short .branch_8b9e
    push strict dword 0x262
    mov eax, 0xa00000
    mov edx, 0x640000
    mov ebx, 0x10000
    xor ecx, ecx
    jmp short .branch_8bbb
.branch_8b9e:
    push strict dword 0x262
    mov ebx, 0x180
    sub ebx, dword [STATE_AE94_W2]
    shl ebx, 9
    mov eax, 0xa00000
    mov edx, 0x640000
.branch_8bbb:
    call FUNCTION_21218
.branch_8bc0:
    cmp byte [STATE_9D411_W4], 0
    jbe near .branch_8cee
    mov word [STATE_AEEC_W2], 0xa0
    mov word [STATE_AEF0_W2], 0xa0
    mov word [STATE_14BB_W2], 0x64
    mov word [STATE_14BD_W2], 0
    mov word [STATE_14BF_W2], 0
    mov word [STATE_14C1_W2], 0
    mov word [STATE_14C3_W2], 0
    mov word [STATE_14C5_W2], 0
    mov word [STATE_14C7_W2], 1
    mov word [STATE_14C9_W2], 0
    mov word [STATE_14CB_W2], 0
    mov word [STATE_14CD_W2], 0
    mov word [STATE_14CF_W2], 0
    mov word [STATE_14D1_W2], 0
    mov word [STATE_151D_W2], 9
    mov byte [STATE_9D411_W4], 0
    jmp near .branch_8cee
.branch_8c60:
    cmp word [STATE_147F_W2], 0
    je short .branch_8c89
    push 2
    mov eax, 3
    xor edx, edx
    mov ebx, 0x258
    xor ecx, ecx
    call FUNCTION_1889D
    movsx eax, di
    call .branch_af1d
    jmp short .branch_8cee
.branch_8c89:
    cmp word [STATE_147A_W2], 0
    jne short .branch_8cee
    movsx edx, di
    mov eax, edx
    call .branch_af1d
    cmp word [STATE_147D_W2], 0
    jne short .branch_8cee
    movsx eax, word [nosplit edx*2 + STATE_AE34_W2]
    shl eax, 5
    cmp dword [eax + STATE_C552C_W4], 4
    je short .branch_8cee
    cmp dword [eax + STATE_C552C_W4], 5
    je short .branch_8cee
    mov eax, edx
    call .branch_afba
    jmp short .branch_8cee
.branch_8ccd:
    cmp byte [ebx + STATE_B18C_W2], 2
    jne short .branch_8cee
    push 0
    mov ecx, dword [esp + eax + 0x14]
    movsx ebx, word [esp + edx + 0x2c]
    mov edx, dword [esp + eax + 0xc]
    mov eax, dword [esp + eax + 0x24]
    call FUNCTION_1D7FF
.branch_8cee:
    cmp dword [STATE_AF10_W2], strict dword 0x640
    jge short .branch_8d21
    push 1
    movsx eax, word [STATE_1525_W2]
    push eax
    movsx ecx, word [STATE_1523_W2]
    movsx ebx, word [STATE_1521_W2]
    mov eax, 0xffffffe2
    mov edx, 0xb4
    call .branch_8d7e
.branch_8d21:
    mov ax, word [STATE_1531_W2]
    cmp ax, strict word 4
    jb short .branch_8d3f
    jbe short .branch_8d4c
    cmp ax, strict word 6
    jb short .branch_8d71
    jbe short .branch_8d4c
    cmp ax, strict word 8
    je short .branch_8d53
    jmp short .branch_8d71
.branch_8d3f:
    cmp ax, strict word 1
    jne short .branch_8d71
    call .branch_8e66
    jmp short .branch_8d71
.branch_8d4c:
    call .branch_93f4
    jmp short .branch_8d71
.branch_8d53:
    cmp word [STATE_1533_W2], 2
    je short .branch_8d67
    cmp word [STATE_1533_W2], 3
    jne short .branch_8d6c
.branch_8d67:
    call .branch_93f4
.branch_8d6c:
    call .branch_91bc
.branch_8d71:
    call FUNCTION_15D6F
    add esp, 0x30
    jmp near FUNCTION_112E
.branch_8d7e:
    push esi
    push edi
    push ebp
    sub esp, 4
    mov edi, eax
    mov esi, edx
    mov ebp, ebx
    mov dword [esp], ecx
    push 2
    add eax, 0x58
    mov ebx, 0x264
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    lea eax, [edi + 0x86]
    mov edx, esi
    mov ebx, 0x265
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    lea eax, [edi + 0x9d]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    lea eax, [edi + 0xcb]
    mov edx, esi
    mov ebx, 0x266
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    lea eax, [edi + 0xe2]
    mov edx, esi
    mov ebx, 0x264
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    lea eax, [edi + 0x110]
    mov edx, esi
    mov ebx, 0x267
    xor ecx, ecx
    call FUNCTION_1889D
    cmp dword [esp + 0x18], 0
    je near FUNCTION_2449
    push 2
    lea ebx, [ebp + 0x267]
    lea eax, [edi + 0x6f]
    mov edx, esi
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    mov ebx, dword [esp + 4]
    add ebx, strict dword 0x267
    lea eax, [edi + 0xb4]
    mov edx, esi
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    mov ebx, dword [esp + 0x18]
    add ebx, strict dword 0x267
    lea eax, [edi + 0xf9]
    mov edx, esi
    xor ecx, ecx
    call FUNCTION_1889D
    jmp near FUNCTION_2449
.branch_8e66:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x14
    mov ecx, 5
    mov edi, esp
    mov esi, CODE_10_W2
    rep movsd
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 4]
    mov ebx, 0x285
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 4]
    mov ebx, 0x286
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 8]
    mov ebx, 0x287
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 8]
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 0xc]
    mov ebx, 0x289
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 0xc]
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 0x10]
    mov ebx, 0x28b
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 0x10]
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0x7e
    mov edx, dword [esp + 0x14]
    mov ebx, 0x28c
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0xc8
    mov edx, dword [esp + 0x14]
    mov ebx, 0x28d
    xor ecx, ecx
    call FUNCTION_1889D
    push 1
    movsx eax, word [STATE_1525_W2]
    push eax
    movsx ecx, word [STATE_1523_W2]
    movsx ebx, word [STATE_1521_W2]
    mov eax, 0xffffffec
    mov edx, 0xb4
    call .branch_8d7e
    push 3
    movsx ebx, word [STATE_1537_W2]
    add ebx, strict dword 0x272
    movsx eax, word [STATE_1533_W2]
    mov edx, dword [esp + eax*4 + 4]
    mov eax, 0x45
    xor ecx, ecx
    call FUNCTION_1889D
    mov eax, 1
    sub ax, word [STATE_1537_W2]
    mov word [STATE_1537_W2], ax
    add esp, 0x14
    jmp near .branch_952d
    nop
; Symbolic code-pointer dispatch table
    dd CODE_B55C_W2
    dd CODE_B58C_W2
    dd CODE_B576_W2
    dd CODE_B581_W2
    dd CODE_B58C_W2
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jge short .branch_9005
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [STATE_ADF0_W2]
    cmp eax, strict dword 0xff
    jle short .branch_9000
    mov eax, 0xff
.branch_9000:
    mov byte [STATE_B31E_W2], al
.branch_9005:
    cmp byte [STATE_9D458_W4], 0
    ja short .branch_9029
    cmp byte [STATE_9D4D8_W4], 0
    ja short .branch_9029
    cmp byte [STATE_9D45D_W4], 0
    ja short .branch_9029
    cmp byte [STATE_9D4DD_W4], 0
    jbe short .branch_9070
.branch_9029:
    dec word [STATE_1533_W2]
    cmp word [STATE_1533_W2], 0
    jge short .branch_9043
    mov word [STATE_1533_W2], 4
.branch_9043:
    mov eax, 0x28
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D458_W4], 0
    mov byte [STATE_9D4D8_W4], 0
    mov byte [STATE_9D45D_W4], 0
    mov byte [STATE_9D4DD_W4], 0
.branch_9070:
    cmp byte [STATE_9D460_W4], 0
    ja short .branch_9094
    cmp byte [STATE_9D4E0_W4], 0
    ja short .branch_9094
    cmp byte [STATE_9D45B_W4], 0
    ja short .branch_9094
    cmp byte [STATE_9D4DB_W4], 0
    jbe short .branch_90db
.branch_9094:
    inc word [STATE_1533_W2]
    cmp word [STATE_1533_W2], 4
    jle short .branch_90ae
    mov word [STATE_1533_W2], 0
.branch_90ae:
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D460_W4], 0
    mov byte [STATE_9D4E0_W4], 0
    mov byte [STATE_9D45B_W4], 0
    mov byte [STATE_9D4DB_W4], 0
.branch_90db:
    cmp byte [STATE_9D42C_W4], 0
    ja short .branch_90f1
    cmp byte [STATE_9D4AC_W4], 0
    jbe near .branch_916c
.branch_90f1:
    cmp word [STATE_1533_W2], 4
    ja short .branch_9143
    movzx eax, word [STATE_1533_W2]
    jmp dword cs:[eax*4 + CODE_B41C_W2]
.branch_910a:
    call .branch_9e2a
    mov eax, dword [STATE_AEB8_W2]
    mov dword [STATE_AF10_W2], eax
    mov word [STATE_1531_W2], 0
    jmp short .branch_9143
.branch_9124:
    mov word [STATE_1531_W2], 4
    jmp short .branch_9143
.branch_912f:
    mov word [STATE_1531_W2], 6
    jmp short .branch_9143
.branch_913a:
    mov word [STATE_1531_W2], 8
.branch_9143:
    mov eax, dword [STATE_AF10_W2]
    mov dword [STATE_AEA8_W2], eax
    mov eax, 0x29
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D42C_W4], 0
    mov byte [STATE_9D4AC_W4], 0
.branch_916c:
    cmp byte [STATE_9D411_W4], 0
    jbe short .branch_91a0
    mov eax, dword [STATE_AEB8_W2]
    mov dword [STATE_AF10_W2], eax
    mov word [STATE_1531_W2], 0
    mov byte [STATE_9D411_W4], 0
    mov eax, 0x2d
.branch_9194:
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
.branch_91a0:
    movsx eax, cx
    mov byte [eax + STATE_B1BB_W2], 0
    mov byte [eax + STATE_B1B5_W2], 0
    mov byte [eax + STATE_B1AF_W2], 0
    pop edx
    pop ecx
    pop ebx
    ret
.branch_91bc:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x18
    lea edi, [esp + 0xc]
    mov esi, CODE_24_W2
    movsd
    movsd
    movsw
    mov edi, esp
    mov esi, CODE_2E_W2
    movsd
    movsd
    movsw
    push 3
    mov eax, 0x30
    mov edx, 0x64
    mov ebx, 0x28e
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    movsx eax, word [STATE_1533_W2]
    movsx ebx, word [nosplit esp + eax*2 + 0x10]
    mov eax, 0x7a
    mov edx, 0x64
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    movsx eax, word [STATE_1533_W2]
    movsx ebx, word [nosplit esp + eax*2 + 4]
    mov eax, 0xc4
    mov edx, 0x64
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0x10e
    mov edx, 0x64
    mov ebx, 0x28f
    xor ecx, ecx
    call FUNCTION_1889D
    add esp, 0x18
    jmp near .branch_952d
; Symbolic code-pointer dispatch table
    dd CODE_B709_W2
    dd CODE_B7A1_W2
    dd CODE_B7CC_W2
    dd CODE_B800_W2
    dd CODE_B82F_W2
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jge short .branch_928d
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [STATE_ADF0_W2]
    cmp eax, strict dword 0xff
    jle short .branch_9288
    mov eax, 0xff
.branch_9288:
    mov byte [STATE_B31E_W2], al
.branch_928d:
    cmp byte [STATE_9D425_W4], 0
    jbe near .branch_92db
    cmp word [STATE_1533_W2], 4
    ja near .branch_92db
    movzx eax, word [STATE_1533_W2]
    jmp dword cs:[eax*4 + CODE_B6A4_W2]
.branch_92b7:
    mov word [STATE_1531_W2], 0
    mov eax, dword [STATE_AEB8_W2]
    mov dword [STATE_AF10_W2], eax
    mov eax, 0x25
    xor edx, edx
    mov ebx, 0xa
.branch_92d6:
    call FUNCTION_53A
.branch_92db:
    cmp byte [STATE_9D411_W4], 0
    ja short .branch_9303
    cmp byte [STATE_9D441_W4], 0
    ja short .branch_9303
    cmp byte [STATE_9D4AC_W4], 0
    ja short .branch_9303
    cmp byte [STATE_9D42C_W4], 0
    jbe near .branch_91a0
.branch_9303:
    mov eax, dword [STATE_AEB8_W2]
    mov dword [STATE_AF10_W2], eax
    mov word [STATE_1531_W2], 0
    mov byte [STATE_9D411_W4], 0
    mov eax, 0x2e
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D411_W4], 0
    mov byte [STATE_9D441_W4], 0
    mov byte [STATE_9D4AC_W4], 0
    mov byte [STATE_9D42C_W4], 0
    jmp near .branch_91a0
.branch_934f:
    mov word [STATE_1531_W2], 9
    mov eax, 0x27
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    xor eax, eax
    mov edx, 1
.branch_9370:
    call .branch_9992
    jmp near .branch_92db
.branch_937a:
    mov word [STATE_1531_W2], 0
    mov eax, 0x2a
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    movsx eax, word [STATE_1535_W2]
    call .branch_96e6
    mov word [STATE_151D_W2], 6
    jmp near .branch_92db
.branch_93ae:
    mov word [STATE_1531_W2], 0
    mov eax, dword [STATE_AEB8_W2]
    mov dword [STATE_AF10_W2], eax
    mov eax, 0x2b
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    movsx eax, word [STATE_1535_W2]
    xor edx, edx
    jmp short .branch_9370
.branch_93dd:
    mov word [STATE_1531_W2], 9
    mov eax, 0x5b
    xor edx, edx
    xor ebx, ebx
    jmp near .branch_92d6
.branch_93f4:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov edx, 0x28b
    mov ax, word [STATE_1533_W2]
    cmp ax, strict word 2
    jb short .branch_941d
    jbe short .branch_9418
    cmp ax, strict word 3
    jne short .branch_941d
    jmp short .branch_941d
.branch_9418:
    mov edx, 0x289
.branch_941d:
    push 3
    movsx ebx, dx
    mov eax, 0x7a
    mov edx, 0x32
    xor ecx, ecx
    call FUNCTION_1889D
    push 3
    mov eax, 0xc4
    mov edx, 0x32
    mov ebx, 0x288
    xor ecx, ecx
    call FUNCTION_1889D
    xor esi, esi
.branch_944d:
    push 2
    lea ebx, [esi + 0x268]
    imul edi, esi, 0x14
    add edi, 0xb
    mov eax, 0x3a
    mov edx, edi
    xor ecx, ecx
    call FUNCTION_1889D
    imul ecx, esi, 0x27
    movzx edx, byte [ecx + STATE_B1D5_W2]
    mov ebx, edx
    movzx bx, byte [edx + ebx*4 + STATE_153B_W2]
    movsx edx, bx
    mov ebp, 0x64
    mov eax, edx
    sar edx, 0x1f
    idiv ebp
    mov ebp, eax
    mov dword [esp + 8], 0x64
    mov eax, ebx
    cwd
    idiv word [esp + 8]
    movsx ebx, dx
    mov dword [esp + 4], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp + 4]
    mov dword [esp], eax
    mov dword [esp + 4], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp + 4]
    mov ebx, edx
    movzx edx, byte [ecx + STATE_B1BE_W2]
    push edx
    push dword [esp + 4]
    xor eax, eax
    mov edx, edi
    mov ecx, ebp
    call .branch_8d7e
    inc esi
    cmp esi, 9
    jl near .branch_944d
    push 2
    movsx ebx, word [STATE_1537_W2]
    add ebx, strict dword 0x272
    movsx edx, word [STATE_1535_W2]
    imul edx, edx, 0x14
    add edx, 2
    mov eax, 9
    xor ecx, ecx
    call FUNCTION_1889D
    mov eax, 1
    sub ax, word [STATE_1537_W2]
    mov word [STATE_1537_W2], ax
.branch_9529:
    add esp, 0xc
.branch_952c:
    pop ebp
.branch_952d:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp ax, strict word 2
    jge short .branch_955a
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [STATE_ADF0_W2]
    cmp eax, strict dword 0xff
    jle short .branch_9555
    mov eax, 0xff
.branch_9555:
    mov byte [STATE_B31E_W2], al
.branch_955a:
    cmp byte [STATE_9D458_W4], 0
    ja short .branch_957e
    cmp byte [STATE_9D4D8_W4], 0
    ja short .branch_957e
    cmp byte [STATE_9D45D_W4], 0
    ja short .branch_957e
    cmp byte [STATE_9D4DD_W4], 0
    jbe short .branch_95c5
.branch_957e:
    dec word [STATE_1535_W2]
    cmp word [STATE_1535_W2], 0
    jge short .branch_9598
    mov word [STATE_1535_W2], 8
.branch_9598:
    mov eax, 0x28
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D458_W4], 0
    mov byte [STATE_9D4D8_W4], 0
    mov byte [STATE_9D45D_W4], 0
    mov byte [STATE_9D4DD_W4], 0
.branch_95c5:
    cmp byte [STATE_9D460_W4], 0
    ja short .branch_95e9
    cmp byte [STATE_9D4E0_W4], 0
    ja short .branch_95e9
    cmp byte [STATE_9D45B_W4], 0
    ja short .branch_95e9
    cmp byte [STATE_9D4DB_W4], 0
    jbe short .branch_9630
.branch_95e9:
    inc word [STATE_1535_W2]
    cmp word [STATE_1535_W2], 8
    jle short .branch_9603
    mov word [STATE_1535_W2], 0
.branch_9603:
    mov eax, 0x26
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D460_W4], 0
    mov byte [STATE_9D4E0_W4], 0
    mov byte [STATE_9D45B_W4], 0
    mov byte [STATE_9D4DB_W4], 0
.branch_9630:
    cmp byte [STATE_9D42C_W4], 0
    ja short .branch_9642
    cmp byte [STATE_9D4AC_W4], 0
    jbe short .branch_9690
.branch_9642:
    cmp word [STATE_1533_W2], 2
    jne short .branch_9668
    movsx eax, word [STATE_1535_W2]
    imul eax, eax, 0x27
    cmp byte [eax + STATE_B1BE_W2], 0
    je short .branch_9671
    mov word [STATE_1539_W2], 1
.branch_9668:
    mov word [STATE_1531_W2], 8
.branch_9671:
    mov eax, 0x29
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    mov byte [STATE_9D42C_W4], 0
    mov byte [STATE_9D4AC_W4], 0
.branch_9690:
    cmp byte [STATE_9D411_W4], 0
    jbe near .branch_91a0
    mov eax, dword [STATE_AEB8_W2]
    mov dword [STATE_AF10_W2], eax
    mov word [STATE_1531_W2], 0
    mov byte [STATE_9D411_W4], 0
    mov eax, 0x2f
    jmp near .branch_9194
    nop
; Symbolic code-pointer dispatch table
    dd CODE_BD43_W2
    dd CODE_BD4F_W2
    dd CODE_BD5B_W2
    dd CODE_BD67_W2
    dd CODE_BD73_W2
    dd CODE_BD7F_W2
    dd CODE_BD8B_W2
    dd CODE_BD97_W2
    dd CODE_BDA3_W2
.branch_96e6:
    push ebx
    push ecx
    push edx
    push esi
    sub esp, 4
    mov esi, eax
    movsx ebx, ax
    imul ebx, ebx, 0x27
    cmp byte [ebx + STATE_B1BE_W2], 0
    je near .branch_98dc
    movzx ax, byte [ebx + STATE_B1D5_W2]
    mov word [STATE_151F_W2], ax
    movzx edx, byte [ebx + STATE_B1D5_W2]
    mov eax, edx
    movzx ecx, byte [edx + eax*4 + STATE_153B_W2]
    mov dword [esp], 0x64
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1523_W2], ax
    mov dword [esp], 0x64
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp]
    mov ecx, edx
    mov dword [esp], 0xa
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1525_W2], ax
    mov dword [esp], 0xa
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1521_W2], dx
    movzx ax, byte [ebx + STATE_B1D0_W2]
    mov word [STATE_1483_W2], ax
    movzx ax, byte [ebx + STATE_B1D4_W2]
    mov word [STATE_1485_W2], ax
    cmp word [STATE_1483_W2], 0x18
    jne short .branch_97c8
    movzx ax, byte [ebx + STATE_B1D1_W2]
    mov word [STATE_B194_W2], ax
    movzx ax, byte [ebx + STATE_B1D2_W2]
    mov word [STATE_B198_W2], ax
    movzx ax, byte [ebx + STATE_B1D3_W2]
    mov word [STATE_B196_W2], ax
.branch_97c8:
    movsx eax, si
    imul eax, eax, 0x27
    movzx dx, byte [eax + STATE_B1C2_W2]
    mov word [STATE_AEEC_W2], dx
    movzx dx, byte [eax + STATE_B1C3_W2]
    mov word [STATE_AEF0_W2], dx
    movzx dx, byte [eax + STATE_B1C4_W2]
    mov word [STATE_14BB_W2], dx
    movzx dx, byte [eax + STATE_B1C5_W2]
    mov word [STATE_14BD_W2], dx
    movzx dx, byte [eax + STATE_B1C6_W2]
    mov word [STATE_14BF_W2], dx
    movzx dx, byte [eax + STATE_B1C7_W2]
    mov word [STATE_14C1_W2], dx
    movzx dx, byte [eax + STATE_B1C8_W2]
    mov word [STATE_14C3_W2], dx
    movzx dx, byte [eax + STATE_B1C9_W2]
    mov word [STATE_14C5_W2], dx
    cmp byte [eax + STATE_B1CA_W2], 2
    seta al
    movzx ax, al
    mov word [STATE_14C7_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_B1CB_W2], 4
    seta al
    movzx ax, al
    mov word [STATE_14C9_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_B1CC_W2], 8
    seta al
    movzx ax, al
    mov word [STATE_14CB_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_B1CD_W2], 0x10
    seta al
    movzx ax, al
    mov word [STATE_14CD_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_B1CE_W2], 0x20
    seta al
    movzx ax, al
    mov word [STATE_14CF_W2], ax
    movsx eax, si
    imul eax, eax, 0x27
    cmp byte [eax + STATE_B1CF_W2], 0x40
    seta al
    movzx ax, al
    mov word [STATE_14D1_W2], ax
.branch_98dc:
    cmp si, 8
    ja near .branch_9965
    movzx eax, si
    jmp dword cs:[eax*4 + CODE_BB14_W2]
.branch_98f1:
    mov eax, STATE_6D94_W2
    mov edx, STATE_31D_W2
    jmp short .branch_995b
.branch_98fd:
    mov eax, STATE_6D94_W2
    mov edx, STATE_32A_W2
    jmp short .branch_995b
.branch_9909:
    mov eax, STATE_6D94_W2
    mov edx, STATE_337_W2
    jmp short .branch_995b
.branch_9915:
    mov eax, STATE_6D94_W2
    mov edx, STATE_344_W2
    jmp short .branch_995b
.branch_9921:
    mov eax, STATE_6D94_W2
    mov edx, STATE_351_W2
    jmp short .branch_995b
.branch_992d:
    mov eax, STATE_6D94_W2
    mov edx, STATE_35E_W2
    jmp short .branch_995b
.branch_9939:
    mov eax, STATE_6D94_W2
    mov edx, STATE_36B_W2
    jmp short .branch_995b
.branch_9945:
    mov eax, STATE_6D94_W2
    mov edx, STATE_378_W2
    jmp short .branch_995b
.branch_9951:
    mov eax, STATE_6D94_W2
    mov edx, STATE_385_W2
.branch_995b:
    mov ebx, 0xc
    call FUNCTION_252EC
.branch_9965:
    add esp, 4
.branch_9968:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_C1EA_W2
    dd CODE_C1F3_W2
    dd CODE_C1FC_W2
    dd CODE_C205_W2
    dd CODE_C20E_W2
    dd CODE_C217_W2
    dd CODE_C220_W2
    dd CODE_C229_W2
    dd CODE_C232_W2
.branch_9992:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov edi, eax
    mov dword [esp + 0x10], edx
    call FUNCTION_2524E
    mov edx, eax
    mov ebx, eax
    cmp word [esp + 0x10], 0
    jne near .branch_9c43
    mov ecx, 0xfa
    sar edx, 0x1f
    idiv ecx
    inc edx
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1BE_W2], dl
    mov dl, byte [STATE_151F_W2]
    mov byte [eax + STATE_B1D5_W2], dl
    mov dl, byte [STATE_1483_W2]
    mov byte [eax + STATE_B1D0_W2], dl
    mov dl, byte [STATE_1485_W2]
    mov byte [eax + STATE_B1D4_W2], dl
    cmp word [STATE_1483_W2], 0x18
    je short .branch_9a56
    call FUNCTION_2524E
    mov word [STATE_B196_W2], ax
    movzx esi, ax
    mov ecx, 9
    mov eax, esi
    mov edx, esi
    sar edx, 0x1f
    idiv ecx
    add edx, 7
    mov word [STATE_B194_W2], dx
    mov edx, esi
    sar edx, 3
    mov ecx, 4
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    add edx, 7
    mov word [STATE_B198_W2], dx
    mov edx, esi
    sar edx, 5
    mov ecx, 5
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    add edx, 6
    mov word [STATE_B196_W2], dx
.branch_9a56:
    movsx eax, di
    imul eax, eax, 0x27
    mov dl, byte [STATE_B194_W2]
    mov byte [eax + STATE_B1D1_W2], dl
    mov dl, byte [STATE_B198_W2]
    mov byte [eax + STATE_B1D2_W2], dl
    mov dl, byte [STATE_B196_W2]
    mov byte [eax + STATE_B1D3_W2], dl
    mov dl, byte [STATE_AEEC_W2]
    mov byte [eax + STATE_B1C2_W2], dl
    mov dl, byte [STATE_AEF0_W2]
    mov byte [eax + STATE_B1C3_W2], dl
    mov dl, byte [STATE_14BB_W2]
    mov byte [eax + STATE_B1C4_W2], dl
    mov dl, byte [STATE_14BD_W2]
    mov byte [eax + STATE_B1C5_W2], dl
    mov dl, byte [STATE_14BF_W2]
    mov byte [eax + STATE_B1C6_W2], dl
    mov dl, byte [STATE_14C1_W2]
    mov byte [eax + STATE_B1C7_W2], dl
    mov dl, byte [STATE_14C3_W2]
    mov byte [eax + STATE_B1C8_W2], dl
    mov dl, byte [STATE_14C5_W2]
    mov byte [eax + STATE_B1C9_W2], dl
    cmp word [STATE_14C7_W2], 0
    je short .branch_9afd
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 3]
    jmp short .branch_9b0d
.branch_9afd:
    mov ecx, 3
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9b0d:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1CA_W2], cl
    sar ebx, 3
    cmp word [STATE_14C9_W2], 0
    je short .branch_9b39
    mov ecx, 0x4a
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 5]
    jmp short .branch_9b49
.branch_9b39:
    mov ecx, 5
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9b49:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1CB_W2], cl
    sar ebx, 3
    cmp word [STATE_14CB_W2], 0
    je short .branch_9b75
    mov ecx, 0x6e
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    add edx, 9
    jmp short .branch_9b83
.branch_9b75:
    mov ecx, 9
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
.branch_9b83:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1CC_W2], dl
    sar ebx, 3
    cmp word [STATE_14CD_W2], 0
    je short .branch_9baf
    mov ecx, 0x64
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 0x11]
    jmp short .branch_9bbf
.branch_9baf:
    mov ecx, 0x11
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9bbf:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1CD_W2], cl
    sar ebx, 3
    cmp word [STATE_14CF_W2], 0
    je short .branch_9beb
    mov ecx, 0x5a
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 0x21]
    jmp short .branch_9bfb
.branch_9beb:
    mov ecx, 0x21
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9bfb:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1CE_W2], cl
    sar ebx, 3
    cmp word [STATE_14D1_W2], 0
    je short .branch_9c27
    mov ecx, 0x37
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    lea ecx, [edx + 0x41]
    jmp short .branch_9c37
.branch_9c27:
    mov ecx, 0x41
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv ecx
    mov ecx, edx
.branch_9c37:
    movsx eax, di
    imul eax, eax, 0x27
    mov byte [eax + STATE_B1CF_W2], cl
.branch_9c43:
    mov eax, STATE_396_W2
    mov edx, STATE_392_W2
    call FUNCTION_24F32
    mov esi, eax
    mov ebp, eax
    test eax, eax
    je near .branch_9d7b
    mov eax, STATE_AE50_W2
    mov edx, 0x17
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B1BE_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B1E5_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B20C_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B233_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B25A_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B281_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B2A8_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B2CF_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov eax, STATE_B2F6_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_25312
    mov cl, byte [STATE_1442_W2]
    add cl, 4
    mov al, byte [STATE_1440_W2]
    shl al, cl
    mov byte [STATE_152D_W2], al
    cmp word [esp + 0x10], 0
    je short .branch_9d5e
    mov byte [STATE_152F_W2], 2
.branch_9d5e:
    mov eax, STATE_152B_W2
    mov edx, 6
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_25312
    mov eax, ebp
    call FUNCTION_25114
.branch_9d7b:
    cmp word [esp + 0x10], 0
    jne near .branch_9e22
    cmp di, 8
    ja short .branch_9df1
    movzx eax, di
    jmp dword cs:[eax*4 + CODE_BDC0_W2]
.branch_9d98:
    mov eax, esp
    mov edx, STATE_31D_W2
    jmp short .branch_9de7
.branch_9da1:
    mov eax, esp
    mov edx, STATE_32A_W2
    jmp short .branch_9de7
.branch_9daa:
    mov eax, esp
    mov edx, STATE_337_W2
    jmp short .branch_9de7
.branch_9db3:
    mov eax, esp
    mov edx, STATE_344_W2
    jmp short .branch_9de7
.branch_9dbc:
    mov eax, esp
    mov edx, STATE_351_W2
    jmp short .branch_9de7
.branch_9dc5:
    mov eax, esp
    mov edx, STATE_35E_W2
    jmp short .branch_9de7
.branch_9dce:
    mov eax, esp
    mov edx, STATE_36B_W2
    jmp short .branch_9de7
.branch_9dd7:
    mov eax, esp
    mov edx, STATE_378_W2
    jmp short .branch_9de7
.branch_9de0:
    mov eax, esp
    mov edx, STATE_385_W2
.branch_9de7:
    mov ebx, 0xc
    call FUNCTION_252EC
.branch_9df1:
    mov byte [esp + 0xc], 0
    push strict dword STATE_AE34_W2
    push strict dword STATE_AE10_W2
    lea eax, [esp + 8]
    mov edx, STATE_704C_W2
    mov ebx, STATE_7054_W2
    mov ecx, STATE_705C_W2
    call FUNCTION_14A75
    cmp eax, -1
    jne short .branch_9e22
    mov eax, 2
.branch_9e22:
    add esp, 0x14
    jmp near FUNCTION_112E
.branch_9e2a:
    push ebx
    push ecx
    push edx
    mov ecx, 0x79
    mov eax, 0x13
    int 0x10
    jmp short .branch_9e60
.branch_9e3b:
    mov byte [STATE_9D411_W4], 0
    mov byte [STATE_9D449_W4], 0
    mov byte [STATE_9D42C_W4], 0
    mov byte [STATE_9D4AC_W4], 0
    inc ecx
    cmp ecx, strict dword 0x86
    jge short .branch_9e9e
.branch_9e60:
    mov eax, ecx
    call FUNCTION_188
    mov eax, 0x37
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
.branch_9e78:
    cmp byte [STATE_9D411_W4], 0
    jne short .branch_9e3b
    cmp byte [STATE_9D449_W4], 0
    jne short .branch_9e3b
    cmp byte [STATE_9D42C_W4], 0
    jne short .branch_9e3b
    cmp byte [STATE_9D4AC_W4], 0
    je short .branch_9e78
    jmp short .branch_9e3b
.branch_9e9e:
    call FUNCTION_14EDE
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push edx
    mov al, byte [STATE_B31E_W2]
    mov byte [STATE_B31D_W2], al
    mov ax, word [STATE_EECCE_W4]
.branch_9eb9:
    movsx edx, ax
    cmp edx, -1
    je short .branch_9f21
    mov ebx, dword [edx*4 + STATE_704C_W2]
    mov dword [edx*4 + STATE_6DE4_W2], ebx
    mov ebx, dword [edx*4 + STATE_7054_W2]
    mov dword [edx*4 + STATE_6DEC_W2], ebx
    mov ebx, dword [edx*4 + STATE_705C_W2]
    mov dword [edx*4 + STATE_6DF4_W2], ebx
    mov ebx, dword [edx*4 + STATE_7874_W2]
    mov dword [edx*4 + STATE_7044_W2], ebx
    mov bx, word [nosplit edx*2 + STATE_AE10_W2]
    mov word [nosplit edx*2 + STATE_ADFC_W2], bx
    mov ebx, dword [edx*4 + STATE_706C_W2]
    mov dword [edx*4 + STATE_6DFC_W2], ebx
    mov ax, word [nosplit edx*2 + STATE_84DD0_W4]
    jmp short .branch_9eb9
.branch_9f21:
    movzx eax, byte [STATE_B31E_W2]
    add dword [STATE_ADF0_W2], eax
    mov ax, word [STATE_EECCE_W4]
.branch_9f34:
    movsx edx, ax
    cmp edx, -1
    je short .branch_9f54
    mov eax, edx
    call .branch_6bda
    mov eax, edx
    call .branch_138c
    mov ax, word [nosplit edx*2 + STATE_84DD0_W4]
    jmp short .branch_9f34
.branch_9f54:
    movzx eax, byte [STATE_B31E_W2]
    call FUNCTION_104B2
    call .branch_31ac
    call .branch_4409
    mov byte [STATE_B31E_W2], 0
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov edi, eax
    cmp byte [STATE_9D412_W4], 0
    jbe short .branch_9f9d
    cwde
    mov dword [eax*4 + STATE_AE04_W2], 1
    mov byte [STATE_9D412_W4], 0
    jmp short .branch_9fe5
.branch_9f9d:
    cmp byte [STATE_9D413_W4], 0
    jbe short .branch_9fbb
    cwde
    mov dword [eax*4 + STATE_AE04_W2], 2
    mov byte [STATE_9D413_W4], 0
    jmp short .branch_9fe5
.branch_9fbb:
    cmp byte [STATE_9D414_W4], 0
    jbe short .branch_9fd9
    cwde
    mov dword [eax*4 + STATE_AE04_W2], 3
    mov byte [STATE_9D414_W4], 0
    jmp short .branch_9fe5
.branch_9fd9:
    cwde
    mov dword [eax*4 + STATE_AE04_W2], 0
.branch_9fe5:
    movsx ecx, di
    mov al, byte [STATE_EDC20_W4]
    mov byte [ecx + STATE_B1BB_W2], al
    mov al, byte [STATE_EDC1C_W4]
    mov byte [ecx + STATE_B1B5_W2], al
    mov al, byte [STATE_EDC18_W4]
    mov byte [ecx + STATE_B1AF_W2], al
    mov ax, word [STATE_EECD6_W4]
    cmp ax, strict word 1
    jb short .branch_a026
    jbe short .branch_a038
    cmp ax, strict word 2
    je near .branch_a0ab
    jmp near .branch_a1e8
.branch_a026:
    test ax, ax
    jne near .branch_a1e8
    mov dword [esp + 4], eax
    jmp near .branch_a1e8
.branch_a038:
    lea eax, [esp + 8]
    mov edx, esp
    lea ebx, [esp + 4]
    call FUNCTION_1CD19
    movsx ecx, byte [ecx + STATE_B1AF_W2]
    movsx eax, word [esp + 8]
    shl eax, 3
    add ecx, eax
    cmp ecx, -0x80
    jge short .branch_a064
    mov ecx, 0xffffff80
    jmp short .branch_a06e
.branch_a064:
    cmp ecx, 0x7f
    jle short .branch_a06e
    mov ecx, 0x7f
.branch_a06e:
    movsx eax, di
    mov byte [eax + STATE_B1AF_W2], cl
    movsx ecx, byte [eax + STATE_B1BB_W2]
    movsx eax, word [esp]
    shl eax, 3
    sub ecx, eax
    cmp ecx, -0x80
    jge short .branch_a093
    mov ecx, 0xffffff80
    jmp short .branch_a09d
.branch_a093:
    cmp ecx, 0x7f
    jle short .branch_a09d
    mov ecx, 0x7f
.branch_a09d:
    movsx eax, di
    mov byte [eax + STATE_B1BB_W2], cl
    jmp near .branch_a1e8
.branch_a0ab:
    mov eax, 0xb
    mov edx, STATE_B33C_W2
    call FUNCTION_22643
    cmp dword [STATE_B340_W2], 0
    jne short .branch_a0cf
    mov eax, STATE_B33C_W2
    mov edx, STATE_B320_W2
    jmp short .branch_a0d9
.branch_a0cf:
    mov eax, STATE_B320_W2
    mov edx, STATE_B33C_W2
.branch_a0d9:
    mov ebx, 0x1c
    call FUNCTION_2546C
    mov ax, word [STATE_B344_W2]
    mov dword [esp + 4], eax
    movsx eax, word [STATE_B34C_W2]
    call FUNCTION_252A4
    cmp eax, strict dword 0x1000
    jle near .branch_a1ad
    xor ecx, ecx
    movsx edx, word [STATE_B34E_W2]
    mov eax, edx
    call FUNCTION_252A4
    mov esi, eax
    movsx ebx, word [STATE_B34A_W2]
    mov eax, ebx
    call FUNCTION_252A4
    mov ebp, eax
    mov eax, edx
    call FUNCTION_252A4
    cmp ebp, eax
    jle short .branch_a13f
    mov ecx, 1
    mov eax, ebx
    call FUNCTION_252A4
    mov esi, eax
.branch_a13f:
    movsx eax, word [STATE_B346_W2]
    call FUNCTION_252A4
    cmp eax, esi
    jg short .branch_a19a
    cmp ecx, 1
    jb short .branch_a160
    jbe short .branch_a181
    cmp ecx, 2
    je short .branch_a19a
    jmp near .branch_a1e8
.branch_a160:
    test ecx, ecx
    jne near .branch_a1e8
    movsx eax, word [STATE_B34E_W2]
    sar eax, 6
    neg eax
    mov dl, al
    movsx eax, di
    mov byte [eax + STATE_B1AF_W2], dl
    jmp short .branch_a1e8
.branch_a181:
    movsx eax, word [STATE_B34A_W2]
    sar eax, 4
    neg eax
    mov dl, al
    movsx eax, di
    mov byte [eax + STATE_B1BB_W2], dl
    jmp short .branch_a1e8
.branch_a19a:
    movsx eax, word [STATE_B346_W2]
    sar eax, 4
    neg eax
    mov dl, al
    movsx eax, di
    jmp short .branch_a1e2
.branch_a1ad:
    movsx eax, word [STATE_B34E_W2]
    sar eax, 6
    neg eax
    mov dl, al
    movsx eax, di
    mov byte [eax + STATE_B1AF_W2], dl
    movsx edx, word [STATE_B34A_W2]
    sar edx, 4
    neg edx
    mov byte [eax + STATE_B1BB_W2], dl
    movsx edx, word [STATE_B346_W2]
    sar edx, 4
    neg edx
.branch_a1e2:
    mov byte [eax + STATE_B1B5_W2], dl
.branch_a1e8:
    movsx eax, di
    mov dx, word [eax*4 + STATE_AE04_W2]
    shl edx, 0xe
    mov word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D42E_W4]
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D43C_W4]
    add edx, edx
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D45E_W4]
    shl edx, 2
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D45A_W4]
    shl edx, 3
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D41D_W4]
    shl edx, 4
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D41C_W4]
    shl edx, 5
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx bx, byte [STATE_9D43A_W4]
    movzx dx, byte [STATE_9D446_W4]
    or edx, ebx
    shl edx, 8
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    movzx dx, byte [STATE_9D448_W4]
    shl edx, 9
    add word [nosplit eax*2 + STATE_B16E_W2], dx
    mov edx, dword [esp + 4]
    xor dh, dh
    and dl, 6
    movsx ebx, dx
    mov dx, word [STATE_333C_W2]
    xor dh, dh
    and dl, 6
    movsx edx, dx
    lea eax, [nosplit eax*2 + STATE_B16E_W2]
    cmp ebx, edx
    setg dl
    movzx dx, dl
    mov ebx, edx
    cmp byte [STATE_9D449_W4], 1
    sete dl
    movzx dx, dl
    or edx, ebx
    shl edx, 0xa
    add word [eax], dx
    movsx eax, di
    mov edx, dword [esp + 4]
    xor dh, dh
    and dl, 1
    movsx ebx, dx
    mov dx, word [STATE_333C_W2]
    xor dh, dh
    and dl, 1
    movsx edx, dx
    lea eax, [nosplit eax*2 + STATE_B16E_W2]
    cmp ebx, edx
    setg dl
    movzx bx, dl
    cmp byte [STATE_9D42D_W4], 1
    sete dl
    movzx dx, dl
    or edx, ebx
    shl edx, 0xb
    add word [eax], dx
    mov eax, dword [esp + 4]
    mov word [STATE_333C_W2], ax
    cmp di, 2
    jge short .branch_a367
    mov ecx, dword [STATE_AF10_W2]
    sub ecx, dword [STATE_ADF0_W2]
    cmp ecx, strict dword 0xff
    jle short .branch_a34c
    mov ecx, 0xff
.branch_a34c:
    mov ebx, 3
    mov eax, ecx
    mov edx, ecx
    sar edx, 0x1f
    idiv ebx
    mov byte [STATE_B31E_W2], al
    movzx eax, al
    mov dword [STATE_AF24_W2], eax
.branch_a367:
    cmp byte [STATE_9D44F_W4], 0
    jbe short .branch_a389
    mov byte [STATE_9D44F_W4], 0
    mov word [STATE_147A_W2], 0
    mov word [STATE_147D_W2], 0
.branch_a389:
    cmp byte [STATE_9D450_W4], 0
    jbe short .branch_a3ab
    mov byte [STATE_9D450_W4], 0
    mov word [STATE_147A_W2], 0x400
    mov word [STATE_147D_W2], 0
.branch_a3ab:
    cmp byte [STATE_9D451_W4], 0
    jbe short .branch_a3cd
    mov byte [STATE_9D451_W4], 0
    mov word [STATE_147A_W2], 0x600
    mov word [STATE_147D_W2], 0
.branch_a3cd:
    cmp byte [STATE_9D452_W4], 0
    jbe short .branch_a3ef
    mov byte [STATE_9D452_W4], 0
    mov word [STATE_147A_W2], 0x200
    mov word [STATE_147D_W2], 0
.branch_a3ef:
    cmp byte [STATE_9D453_W4], 0
    jbe short .branch_a411
    mov byte [STATE_9D453_W4], 0
    mov word [STATE_147A_W2], 0
    mov word [STATE_147D_W2], 1
.branch_a411:
    cmp byte [STATE_9D4E3_W4], 0
    jbe near .branch_a4a6
    movsx ecx, di
    mov eax, ecx
    mov edx, 0xfffffffd
    call FUNCTION_2051
    mov eax, ecx
    mov edx, 0xfffffffd
    call FUNCTION_21FC
    mov eax, ecx
    mov edx, 1
    mov ebx, 0xfffffffd
    call FUNCTION_2188
    mov eax, ecx
    mov edx, 2
    mov ebx, 0xfffffffd
    call FUNCTION_2188
    mov eax, ecx
    mov edx, 3
    mov ebx, 0xfffffffd
    call FUNCTION_2188
    mov eax, ecx
    mov edx, 4
    mov ebx, 0xfffffffd
    call FUNCTION_2188
    mov eax, ecx
    mov edx, 5
    mov ebx, 0xfffffffd
    call FUNCTION_2188
    mov eax, ecx
    mov edx, 6
    mov ebx, 0xfffffffd
    call FUNCTION_2188
    mov byte [STATE_9D4E3_W4], 0
.branch_a4a6:
    cmp word [STATE_15EA_W2], 5
    jge near .branch_a5d7
    cmp byte [STATE_9D455_W4], 0
    jbe near .branch_a5d7
    cmp byte [STATE_9D455_W4], 0
    jbe short .branch_a4eb
    cmp byte [STATE_9D435_W4], 0
    jbe short .branch_a4eb
    mov word [STATE_15EA_W2], 1
    mov eax, dword [STATE_AF10_W2]
    mov dword [STATE_AEB0_W2], eax
    jmp near .branch_a5d7
.branch_a4eb:
    cmp byte [STATE_9D426_W4], 0
    jbe short .branch_a50c
    cmp word [STATE_15EA_W2], 1
    jne short .branch_a50c
    mov word [STATE_15EA_W2], 2
    jmp near .branch_a5d7
.branch_a50c:
    cmp byte [STATE_9D428_W4], 0
    jbe near .branch_a5bc
    cmp word [STATE_15EA_W2], 2
    jne near .branch_a5bc
    mov word [STATE_15EA_W2], 5
    movsx eax, di
    mov word [nosplit eax*2 + STATE_AEEC_W2], 0xa0
    mov word [nosplit eax*2 + STATE_AEF0_W2], 0xa0
    mov word [STATE_14BB_W2], 0xa0
    mov word [STATE_14BD_W2], 0xa0
    mov word [STATE_14BF_W2], 0xa0
    mov word [STATE_14C1_W2], 0xa0
    mov word [STATE_14C3_W2], 0xa0
    mov word [STATE_14C5_W2], 0xa0
    mov word [STATE_14C7_W2], 1
    mov word [STATE_14C9_W2], 1
    mov word [STATE_14CB_W2], 1
    mov word [STATE_14CD_W2], 1
    mov word [STATE_14CF_W2], 1
    mov word [STATE_14D1_W2], 1
    mov byte [STATE_EECF9_W4], 0xf
    jmp short .branch_a5d7
.branch_a5bc:
    mov eax, dword [STATE_AF10_W2]
    sub eax, dword [STATE_AEB0_W2]
    cmp eax, strict dword 0x258
    jle short .branch_a5d7
    mov word [STATE_15EA_W2], 0
.branch_a5d7:
    cmp word [STATE_15F0_W2], 3
    jge near .branch_a78f
    cmp byte [STATE_9D4D7_W4], 0
    jbe near .branch_a78f
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a61d
    cmp byte [STATE_9D45F_W4], 0
    jbe short .branch_a61d
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 1
    jmp near .branch_a714
.branch_a61d:
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a648
    cmp byte [STATE_9D460_W4], 0
    jbe short .branch_a648
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 2
    jmp near .branch_a714
.branch_a648:
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a673
    cmp byte [STATE_9D461_W4], 0
    jbe short .branch_a673
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 3
    jmp near .branch_a714
.branch_a673:
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a69e
    cmp byte [STATE_9D45B_W4], 0
    jbe short .branch_a69e
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 4
    jmp near .branch_a714
.branch_a69e:
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a6c6
    cmp byte [STATE_9D45C_W4], 0
    jbe short .branch_a6c6
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 5
    jmp short .branch_a714
.branch_a6c6:
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a6ee
    cmp byte [STATE_9D45D_W4], 0
    jbe short .branch_a6ee
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 6
    jmp short .branch_a714
.branch_a6ee:
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a723
    cmp byte [STATE_9D457_W4], 0
    jbe short .branch_a723
    mov dx, word [STATE_15F0_W2]
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_15F2_W2], 7
.branch_a714:
    inc edx
    mov word [STATE_15F0_W2], dx
    mov byte [STATE_9D4D7_W4], 0
.branch_a723:
    cmp word [STATE_15F0_W2], 3
    jl short .branch_a78f
    xor ebx, ebx
    mov ecx, 1
    movsx eax, word [STATE_15F4_W2]
    imul eax, eax, 0x64
    movsx edx, word [STATE_15F6_W2]
    imul edx, edx, 0xa
    add eax, edx
    movsx esi, word [STATE_15F2_W2]
    add esi, eax
    jmp short .branch_a75f
.branch_a755:
    inc ecx
    test ebx, ebx
    jne short .branch_a786
    cmp ecx, 0x23
    jge short .branch_a786
.branch_a75f:
    mov edx, ecx
    mov eax, ecx
    movzx eax, byte [edx + eax*4 + STATE_153B_W2]
    cmp esi, eax
    jne short .branch_a755
    mov ebx, 1
    mov word [STATE_15F8_W2], cx
    mov word [STATE_151D_W2], 7
    jmp short .branch_a755
.branch_a786:
    mov word [STATE_15F0_W2], 0
.branch_a78f:
    cmp byte [STATE_9D439_W4], 0
    jbe short .branch_a7c1
    cmp byte [STATE_9D4AD_W4], 0
    jbe short .branch_a7c1
    cmp byte [STATE_9D4C8_W4], 0
    jbe short .branch_a7c1
    cmp byte [STATE_9D42E_W4], 0
    jbe short .branch_a7c1
    mov word [STATE_151D_W2], 1
    jmp near .branch_a81d
.branch_a7c1:
    cmp byte [STATE_9D439_W4], 0
    jbe short .branch_a7f0
    cmp byte [STATE_9D4AD_W4], 0
    jbe short .branch_a7f0
    cmp byte [STATE_9D4C8_W4], 0
    jbe short .branch_a7f0
    cmp byte [STATE_9D440_W4], 0
    jbe short .branch_a7f0
    mov word [STATE_151D_W2], 2
    jmp short .branch_a81d
.branch_a7f0:
    cmp byte [STATE_9D439_W4], 0
    jbe short .branch_a81d
    cmp byte [STATE_9D4AD_W4], 0
    jbe short .branch_a81d
    cmp byte [STATE_9D4C8_W4], 0
    jbe short .branch_a81d
    cmp byte [STATE_9D43E_W4], 0
    jbe short .branch_a81d
    mov word [STATE_151D_W2], 3
.branch_a81d:
    cmp byte [STATE_9D44A_W4], 0
    jbe short .branch_a861
    cmp byte [STATE_9D4D7_W4], 0
    jbe short .branch_a861
    cmp byte [STATE_9D423_W4], 0
    jbe short .branch_a861
    cmp byte [STATE_9D426_W4], 0
    jbe short .branch_a861
    cmp byte [STATE_9D441_W4], 0
    jbe short .branch_a861
    movsx eax, di
    cmp word [nosplit eax*2 + STATE_AEF0_W2], 0
    jle short .branch_a861
    mov word [STATE_15EC_W2], 1
.branch_a861:
    cmp byte [STATE_9D4AC_W4], 0
    jbe short .branch_a87c
    movsx eax, di
    add byte [nosplit eax*2 + STATE_B16F_W2], 0x10
    mov byte [STATE_9D4AC_W4], 0
.branch_a87c:
    cmp byte [STATE_9D42A_W4], 0
    jbe short .branch_a8b9
    dec word [STATE_1442_W2]
    cmp word [STATE_1442_W2], 0
    jge short .branch_a89f
    mov word [STATE_1442_W2], 0
.branch_a89f:
    movsx eax, word [STATE_1442_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    call FUNCTION_23E24
    mov byte [STATE_9D42A_W4], 0
.branch_a8b9:
    cmp byte [STATE_9D42B_W4], 0
    jbe short .branch_a8f6
    inc word [STATE_1442_W2]
    cmp word [STATE_1442_W2], 9
    jle short .branch_a8dc
    mov word [STATE_1442_W2], 9
.branch_a8dc:
    movsx eax, word [STATE_1442_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    call FUNCTION_23E24
    mov byte [STATE_9D42B_W4], 0
.branch_a8f6:
    cmp byte [STATE_9D443_W4], 0
    jbe short .branch_a933
    dec word [STATE_1440_W2]
    cmp word [STATE_1440_W2], 0
    jge short .branch_a919
    mov word [STATE_1440_W2], 0
.branch_a919:
    movsx eax, word [STATE_1440_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    call FUNCTION_2457C
    mov byte [STATE_9D443_W4], 0
.branch_a933:
    cmp byte [STATE_9D444_W4], 0
    jbe short .branch_a970
    inc word [STATE_1440_W2]
    cmp word [STATE_1440_W2], 9
    jle short .branch_a956
    mov word [STATE_1440_W2], 9
.branch_a956:
    movsx eax, word [STATE_1440_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    call FUNCTION_2457C
    mov byte [STATE_9D444_W4], 0
.branch_a970:
    cmp byte [STATE_9D41E_W4], 0
    jbe short .branch_a98b
    mov eax, 1
    sub ax, word [STATE_1481_W2]
    mov word [STATE_1481_W2], ax
.branch_a98b:
    cmp byte [STATE_9D411_W4], 0
    jbe short .branch_a9bc
    mov eax, dword [STATE_AF10_W2]
    mov dword [STATE_AEB8_W2], eax
    mov word [STATE_1531_W2], 1
    mov word [STATE_1533_W2], 1
    mov byte [STATE_9D411_W4], 0
    jmp near .branch_9529
.branch_a9bc:
    cmp byte [STATE_9D44C_W4], 0
    jbe short .branch_a9e3
    mov word [STATE_1531_W2], 8
    mov word [STATE_1533_W2], 1
    mov byte [STATE_9D44C_W4], 0
    jmp near .branch_9529
.branch_a9e3:
    cmp byte [STATE_9D44D_W4], 0
    jbe short .branch_aa0a
    mov word [STATE_1531_W2], 4
    mov word [STATE_1533_W2], 2
    mov byte [STATE_9D44D_W4], 0
    jmp near .branch_9529
.branch_aa0a:
    cmp byte [STATE_9D44E_W4], 0
    jbe short .branch_aa31
    mov word [STATE_1531_W2], 6
    mov word [STATE_1533_W2], 3
    mov byte [STATE_9D44E_W4], 0
    jmp near .branch_9529
.branch_aa31:
    cmp byte [STATE_9D454_W4], 0
    jbe near .branch_9529
    mov word [STATE_1531_W2], 8
    mov word [STATE_1533_W2], 4
    mov byte [STATE_9D454_W4], 0
    jmp near .branch_9529
.branch_aa5c:
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    movsx eax, word [STATE_333A_W2]
    mov edx, dword [eax*4 + STATE_704C_W2]
    sub edx, ebx
    imul edx, edx
    mov eax, dword [eax*4 + STATE_7054_W2]
    sub eax, ecx
    imul eax, eax
    add edx, eax
    cmp edx, strict dword 0x200000
    jge short .branch_aa93
    mov eax, 0xff
    pop ecx
    pop ebx
    ret
.branch_aa93:
    sar edx, 0x15
    lea ebx, [edx + 4]
    mov eax, 0x3ff
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    mov si, word [STATE_EECCE_W4]
.branch_aab3:
    movsx ecx, si
    cmp ecx, -1
    je near .branch_9968
    mov ebx, ecx
    movsx eax, word [nosplit ecx*2 + STATE_AE34_W2]
    xor edx, edx
    call FUNCTION_1A566
    mov word [nosplit ecx*2 + STATE_AE2C_W2], ax
    movsx ecx, ax
    mov eax, ecx
    shl eax, 2
    add eax, ecx
    mov ecx, dword [ebx*4 + STATE_704C_W2]
    mov dword [eax*8 + STATE_9D510_W4], ecx
    mov ecx, dword [ebx*4 + STATE_7054_W2]
    mov dword [eax*8 + STATE_9D514_W4], ecx
    mov edx, dword [ebx*4 + STATE_705C_W2]
    add edx, strict dword 0x2000
    mov dword [eax*8 + STATE_9D518_W4], edx
    mov byte [eax*8 + STATE_9D51C_W4], 1
    mov word [eax*8 + STATE_9D520_W4], 0xf9
    mov byte [eax*8 + STATE_9D51D_W4], 0
    mov byte [eax*8 + STATE_9D51E_W4], 0x40
    mov byte [eax*8 + STATE_9D51F_W4], 0x40
    mov dx, word [nosplit ebx*2 + STATE_AE10_W2]
    mov word [eax*8 + STATE_9D522_W4], dx
    mov word [eax*8 + STATE_9D524_W4], 0
    mov word [eax*8 + STATE_9D526_W4], 0
    mov word [eax*8 + STATE_9D528_W4], 0
    add esi, strict dword 0x1000
    mov word [eax*8 + STATE_9D52A_W4], si
    mov dword [eax*8 + STATE_9D530_W4], 0
    mov si, word [nosplit ebx*2 + STATE_84DD0_W4]
    jmp near .branch_aab3
.branch_ab90:
    push ebx
    push ecx
    push edx
    push esi
    call FUNCTION_14EDE
    movsx eax, word [STATE_333A_W2]
    add eax, eax
    cmp word [eax + STATE_AE00_W2], strict word 0x140
    jle short .branch_abbd
    xor ebx, ebx
    xor edx, edx
    mov esi, 0x13f
    mov ecx, 0xc7
    jmp short .branch_abf9
.branch_abbd:
    movsx edx, word [eax + STATE_AE00_W2]
    mov ebx, edx
    sar ebx, 1
    mov eax, 0xa0
    sub eax, ebx
    mov ebx, eax
    lea esi, [eax + edx - 1]
    imul edx, edx, 0xc8
    mov ecx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov edx, eax
    sar edx, 1
    mov ecx, 0x64
    sub ecx, edx
    mov edx, ecx
    add eax, ecx
    lea ecx, [eax - 1]
.branch_abf9:
    mov eax, ebx
    mov ebx, esi
    call FUNCTION_20915
    movsx eax, word [STATE_333A_W2]
    cmp word [nosplit eax*2 + STATE_AE00_W2], strict word 0x140
    jge short .branch_ac33
    push strict dword 0xc7
    push strict dword 0x13f
    push 0
    push 0
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_18C81
.branch_ac33:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_ac38:
    push ebx
    push ecx
    push esi
    sub esp, 4
    mov ecx, eax
    mov ebx, edx
    cmp word [STATE_143C_W2], 0
    je near .branch_aced
    movsx edx, word [STATE_333A_W2]
    movsx eax, word [nosplit edx*2 + STATE_AE10_W2]
    mov dword [esp], eax
    mov eax, ebx
    shl ebx, 2
    add ebx, eax
    mov eax, edx
    mov esi, dword [ebx*8 + STATE_9D514_W4]
    sub esi, dword [edx*4 + STATE_7054_W2]
    mov edx, dword [ebx*8 + STATE_9D510_W4]
    sub edx, dword [eax*4 + STATE_704C_W2]
    mov eax, edx
    mov edx, esi
    call FUNCTION_16FE3
    lea esi, [eax + 0x800]
    sub esi, dword [esp]
    and esi, strict dword 0x7ff
    movsx eax, word [STATE_333A_W2]
    mov edx, dword [eax*4 + STATE_704C_W2]
    sub edx, dword [ebx*8 + STATE_9D510_W4]
    imul edx, edx
    mov eax, dword [eax*4 + STATE_7054_W2]
    sub eax, dword [ebx*8 + STATE_9D514_W4]
    imul eax, eax
    add edx, eax
    cmp edx, strict dword 0xc80000
    jle short .branch_acda
    sar edx, 0x13
    add edx, 0x64
    jmp short .branch_acdd
.branch_acda:
    sar edx, 0x11
.branch_acdd:
    mov ebx, edx
    sar ebx, 1
    mov edx, esi
    sar edx, 6
    mov eax, ecx
    call FUNCTION_53A
.branch_aced:
    add esp, 4
    pop esi
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
; Symbolic code-pointer dispatch table
    dd CODE_D2E7_W2
    dd CODE_D2E7_W2
    dd CODE_D2E7_W2
    dd CODE_D2F0_W2
    dd CODE_D2F9_W2
    dd CODE_D302_W2
    dd CODE_D30B_W2
    dd CODE_D314_W2
    dd CODE_D33C_W2
    dd CODE_D33C_W2
    dd CODE_D33C_W2
    dd CODE_D345_W2
    dd CODE_D34E_W2
    dd CODE_D357_W2
    push ebx
    push ecx
    push edx
    push esi
    sub esp, 0x54
    mov word [esp + 0x3c], 0
    mov word [esp + 0x40], 0
    mov word [esp + 0x50], 5
    mov word [esp + 0x4c], 3
    mov word [esp + 0x44], 0
    mov word [esp + 0x48], 0
    mov eax, STATE_3A3_W2
    mov edx, STATE_3A0_W2
    call FUNCTION_24F32
    mov esi, eax
    test eax, eax
    jne short .branch_adaf
    call FUNCTION_19FCC
    call FUNCTION_15C5E
    call FUNCTION_21EB5
    cmp dword [STATE_1474_W2], 0
    je short .branch_ad91
    call FUNCTION_22A89
.branch_ad91:
    mov eax, 3
    int 0x10
    push strict dword STATE_3AA_W2
    call FUNCTION_2384E
    add esp, 4
    mov eax, 1
    jmp near FUNCTION_23873
.branch_adaf:
    mov eax, esp
    mov edx, 1
    mov ebx, 0x3a
    mov ecx, esi
    call FUNCTION_236F2
    lea eax, [esp + 0x50]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_236F2
    mov al, byte [esp + 0x50]
    mov byte [STATE_EEC77_W4], al
    lea eax, [esp + 0x4c]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_236F2
    mov al, byte [esp + 0x4c]
    mov byte [STATE_EEC72_W4], al
    lea eax, [esp + 0x3c]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_236F2
    mov al, byte [esp + 0x3c]
    mov byte [STATE_EEC75_W4], al
    lea eax, [esp + 0x48]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_236F2
    mov al, byte [esp + 0x48]
    mov byte [STATE_EEC73_W4], al
    lea eax, [esp + 0x44]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_236F2
    mov al, byte [esp + 0x44]
    mov byte [STATE_EEC74_W4], al
    lea eax, [esp + 0x40]
    mov edx, 2
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_236F2
    mov al, byte [esp + 0x40]
    mov byte [STATE_EEC76_W4], al
    mov eax, esi
    call FUNCTION_25114
    cmp byte [STATE_EEC73_W4], 7
    ja short .branch_aecb
    movzx esi, byte [STATE_EEC73_W4]
    jmp dword cs:[esi*4 + CODE_D148_W2]
.branch_ae95:
    mov byte [STATE_EEC73_W4], 0
    jmp short .branch_aed2
.branch_ae9e:
    mov byte [STATE_EEC73_W4], 1
    jmp short .branch_aed2
.branch_aea7:
    mov byte [STATE_EEC73_W4], 2
    jmp short .branch_aed2
.branch_aeb0:
    mov byte [STATE_EEC73_W4], 3
    jmp short .branch_aed2
.branch_aeb9:
    mov byte [STATE_EEC73_W4], 4
    jmp short .branch_aed2
.branch_aec2:
    mov byte [STATE_EEC73_W4], 5
    jmp short .branch_aed2
.branch_aecb:
    mov byte [STATE_EEC73_W4], 8
.branch_aed2:
    cmp byte [STATE_EEC74_W4], 5
    ja short .branch_af0e
    movzx esi, byte [STATE_EEC74_W4]
    jmp dword cs:[esi*4 + CODE_D168_W2]
.branch_aeea:
    mov byte [STATE_EEC74_W4], 0
    jmp short .branch_af15
.branch_aef3:
    mov byte [STATE_EEC74_W4], 1
    jmp short .branch_af15
.branch_aefc:
    mov byte [STATE_EEC74_W4], 5
    jmp short .branch_af15
.branch_af05:
    mov byte [STATE_EEC74_W4], 6
    jmp short .branch_af15
.branch_af0e:
    mov byte [STATE_EEC74_W4], 8
.branch_af15:
    add esp, 0x54
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_af1d:
    push ebx
    push ecx
    push edx
    push esi
    movsx esi, ax
    add esi, esi
    cmp word [esi + STATE_AEFC_W2], 6
    jg short .branch_af6e
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x280
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    movsx eax, word [esi + STATE_AEEC_W2]
    neg eax
    xor edx, edx
    mov ebx, 0x282
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    movsx esi, word [esi + STATE_AEFC_W2]
    movsx eax, word [nosplit esi*2 + STATE_14B9_W2]
    jmp short .branch_afa2
.branch_af6e:
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x281
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    movsx eax, word [esi + STATE_AEEC_W2]
    neg eax
    xor edx, edx
    mov ebx, 0x282
    xor ecx, ecx
    call FUNCTION_1889D
    push 2
    movsx eax, word [esi + STATE_AEF0_W2]
.branch_afa2:
    add eax, strict dword 0xa0
    xor edx, edx
    mov ebx, 0x282
    xor ecx, ecx
    call FUNCTION_1889D
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_afba:
    push ebx
    push ecx
    push edx
    push esi
    mov esi, eax
    cmp word [STATE_1481_W2], 0
    je short .branch_afe2
    push 3
    mov eax, 0xa0
    mov edx, 0x64
    mov ebx, 0x15e
    xor ecx, ecx
    call FUNCTION_1889D
.branch_afe2:
    cmp byte [STATE_152E_W2], 0
    je near .branch_c8cd
    movsx eax, si
    movsx eax, word [nosplit eax*2 + STATE_AEFC_W2]
    mov ax, word [nosplit eax*2 + STATE_14DB_W2]
    cmp ax, strict word 0x460
    jb near .branch_b0a2
    jbe near .branch_bd25
    cmp ax, strict word 0x492
    jb short .branch_b068
    jbe near .branch_bf54
    cmp ax, strict word 0x4b5
    jb short .branch_b049
    jbe near .branch_c3da
    cmp ax, strict word 0x4c0
    jb near .branch_cdfe
    jbe near .branch_c535
    cmp ax, strict word 0x4dc
    je near .branch_c693
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b049:
    cmp ax, strict word 0x49f
    jb near .branch_cdfe
    jbe near .branch_c0d2
    cmp ax, strict word 0x4aa
    je near .branch_c25b
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b068:
    cmp ax, strict word 0x474
    jb short .branch_b093
    jbe near .branch_bb26
    cmp ax, strict word 0x47e
    jb near .branch_cdfe
    jbe near .branch_ba11
    cmp ax, strict word 0x488
    je near .branch_b8fc
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b093:
    cmp ax, strict word 0x46a
    je near .branch_bc3d
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b0a2:
    cmp ax, strict word 0x42e
    jb short .branch_b0e4
    jbe near .branch_b73f
    cmp ax, strict word 0x442
    jb short .branch_b0d5
    jbe short .branch_b11e
    cmp ax, strict word 0x44c
    jb near .branch_cdfe
    jbe near .branch_b25d
    cmp ax, strict word 0x456
    je near .branch_be3f
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b0d5:
    cmp ax, strict word 0x438
    je near .branch_b812
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b0e4:
    cmp ax, strict word 0x410
    jb short .branch_b10f
    jbe near .branch_b487
    cmp ax, strict word 0x41a
    jb near .branch_cdfe
    jbe near .branch_b548
    cmp ax, strict word 0x424
    je near .branch_b64e
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b10f:
    cmp ax, strict word 0x406
    je near .branch_b377
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b11e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b22f
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_b151
    push 2
    xor ecx, ecx
    mov ebx, 0x448
    mov edx, 0x9e
    jmp near .branch_bb7a
.branch_b151:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_b172
    push 2
    xor ecx, ecx
    mov ebx, 0x447
    mov edx, 0x81
    jmp near .branch_bb7a
.branch_b172:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b193
    push 2
    xor ecx, ecx
    mov ebx, 0x446
    mov edx, 0x5f
    jmp near .branch_bb7a
.branch_b193:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b1b9
    push 2
    xor ecx, ecx
    mov ebx, 0x445
    mov edx, 0x4d
.branch_b1af:
    mov eax, 0x31
    jmp near .branch_cdf9
.branch_b1b9:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b1df
    push 2
    xor ecx, ecx
    mov ebx, 0x444
    mov edx, 0x50
    mov eax, 0x9b
    jmp near .branch_cdf9
.branch_b1df:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b205
    push 2
    xor ecx, ecx
    mov ebx, 0x443
    mov edx, 0x1c
    mov eax, 0xd4
    jmp near .branch_cdf9
.branch_b205:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x442
    mov edx, 0x3c
.branch_b225:
    mov eax, 0x86
    jmp near .branch_cdf9
.branch_b22f:
    push 2
    xor ecx, ecx
    mov ebx, 0x442
    movsx eax, si
    mov edx, 0x3c
.branch_b240:
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x86
.branch_b24f:
    add esi, dword [eax*4 + STATE_915C_W2]
    mov eax, esi
    jmp near .branch_cdf9
.branch_b25d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b352
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_b295
    push 2
    xor ecx, ecx
    mov ebx, 0x451
    mov edx, 0x84
    mov eax, 0x9e
    jmp near .branch_cdf9
.branch_b295:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b2bb
    push 2
    xor ecx, ecx
    mov ebx, 0x450
    mov edx, 0xa5
    mov eax, 0xf7
    jmp near .branch_cdf9
.branch_b2bb:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b2e1
    push 2
    xor ecx, ecx
    mov ebx, 0x44f
    mov edx, 0x88
    mov eax, 0x7b
    jmp near .branch_cdf9
.branch_b2e1:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b307
    push 2
    xor ecx, ecx
    mov ebx, 0x44e
    mov edx, 0x81
    mov eax, 0x53
    jmp near .branch_cdf9
.branch_b307:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b328
    push 2
    xor ecx, ecx
    mov ebx, 0x44d
    mov edx, 0x7c
    jmp near .branch_bb7a
.branch_b328:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x44c
    mov edx, 0x2f
    mov eax, 0x29
    jmp near .branch_cdf9
.branch_b352:
    push 2
    xor ecx, ecx
    mov ebx, 0x44c
    movsx eax, si
    mov edx, 0x2f
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x29
    jmp near .branch_b24f
.branch_b377:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b462
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_b3aa
    push 2
    xor ecx, ecx
    mov ebx, 0x40b
    mov edx, 0x80
    jmp near .branch_bb7a
.branch_b3aa:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b3cb
    push 2
    xor ecx, ecx
    mov ebx, 0x40a
    mov edx, 0x55
    jmp near .branch_bb7a
.branch_b3cb:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b3ec
    push 2
    xor ecx, ecx
    mov ebx, 0x409
    mov edx, 0x3c
    jmp near .branch_b1af
.branch_b3ec:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b412
    push 2
    xor ecx, ecx
    mov ebx, 0x408
    mov edx, 0x41
.branch_b408:
    mov eax, 0x98
    jmp near .branch_cdf9
.branch_b412:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b438
    push 2
    xor ecx, ecx
    mov ebx, 0x407
.branch_b429:
    mov edx, 0x25
    mov eax, 0xfc
    jmp near .branch_cdf9
.branch_b438:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x406
    mov edx, 0x6b
    mov eax, 0xbe
    jmp near .branch_cdf9
.branch_b462:
    push 2
    xor ecx, ecx
    mov ebx, 0x406
    movsx eax, si
    mov edx, 0x6b
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0xbe
    jmp near .branch_b24f
.branch_b487:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b523
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b4bf
    push 2
    xor ecx, ecx
    mov ebx, 0x413
.branch_b4b0:
    mov edx, 0x41
.branch_b4b5:
    mov eax, 0x2e
    jmp near .branch_cdf9
.branch_b4bf:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b4e5
    push 2
    xor ecx, ecx
    mov ebx, 0x412
    mov edx, 0x36
    mov eax, 0x17
    jmp near .branch_cdf9
.branch_b4e5:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b506
    push 2
    xor ecx, ecx
    mov ebx, 0x411
    mov edx, 0x31
    jmp near .branch_bb7a
.branch_b506:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x410
    jmp short .branch_b4b0
.branch_b523:
    push 2
    xor ecx, ecx
    mov ebx, 0x410
    movsx eax, si
    mov edx, 0x41
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x2e
    jmp near .branch_b24f
.branch_b548:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b629
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_b57b
    push 2
    xor ecx, ecx
    mov ebx, 0x41f
    mov edx, 0x8c
    jmp near .branch_bb7a
.branch_b57b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b59c
    push 2
    xor ecx, ecx
    mov ebx, 0x41e
    mov edx, 0x60
    jmp near .branch_bb7a
.branch_b59c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b5c2
    push 2
    xor ecx, ecx
    mov ebx, 0x41d
    mov edx, 0x48
    mov eax, 0x3c
    jmp near .branch_cdf9
.branch_b5c2:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b5e3
    push 2
    xor ecx, ecx
    mov ebx, 0x41c
    mov edx, 0x4b
    jmp near .branch_b408
.branch_b5e3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b5ff
    push 2
    xor ecx, ecx
    mov ebx, 0x41b
    jmp near .branch_b429
.branch_b5ff:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x41a
    mov edx, 0x6c
    mov eax, 0xa7
    jmp near .branch_cdf9
.branch_b629:
    push 2
    xor ecx, ecx
    mov ebx, 0x41a
    movsx eax, si
    mov edx, 0x6c
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0xa7
    jmp near .branch_b24f
.branch_b64e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b718
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b686
    push 2
    xor ecx, ecx
    mov ebx, 0x428
    mov edx, 0x84
    mov eax, 0xf0
    jmp near .branch_cdf9
.branch_b686:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b6ac
    push 2
    xor ecx, ecx
    mov ebx, 0x427
    mov edx, 0x6f
    mov eax, 0xa8
    jmp near .branch_cdf9
.branch_b6ac:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b6d2
    push 2
    xor ecx, ecx
    mov ebx, 0x426
    mov edx, 0x66
    mov eax, 0x67
    jmp near .branch_cdf9
.branch_b6d2:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b6f3
    push 2
    xor ecx, ecx
    mov ebx, 0x425
    mov edx, 0x6c
    jmp near .branch_bb7a
.branch_b6f3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x424
.branch_b70e:
    mov edx, 0x85
    jmp near .branch_bb7a
.branch_b718:
    push 2
    xor ecx, ecx
    mov ebx, 0x424
    movsx eax, si
    mov edx, 0x85
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov eax, dword [eax*4 + STATE_915C_W2]
    jmp near .branch_cdf9
.branch_b73f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b7ed
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b777
    push 2
    xor ecx, ecx
    mov ebx, 0x431
    mov edx, 0x70
    mov eax, 0x8f
    jmp near .branch_cdf9
.branch_b777:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b79d
    push 2
    xor ecx, ecx
    mov ebx, 0x430
    mov edx, 0x76
    mov eax, 0x95
    jmp near .branch_cdf9
.branch_b79d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b7c3
    push 2
    xor ecx, ecx
    mov ebx, 0x42f
    mov edx, 0x87
    mov eax, 0xc0
    jmp near .branch_cdf9
.branch_b7c3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x42e
    mov edx, 0x84
    mov eax, 0xca
    jmp near .branch_cdf9
.branch_b7ed:
    push 2
    xor ecx, ecx
    mov ebx, 0x42e
    movsx eax, si
    mov edx, 0x84
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0xca
    jmp near .branch_b24f
.branch_b812:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b8d7
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b840
    push 2
    xor ecx, ecx
    mov ebx, 0x43c
    jmp near .branch_b70e
.branch_b840:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b861
    push 2
    xor ecx, ecx
    mov ebx, 0x43b
    mov edx, 0x6d
    jmp near .branch_bb7a
.branch_b861:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b887
    push 2
    xor ecx, ecx
    mov ebx, 0x43a
    mov edx, 0x6c
    mov eax, 0x22
    jmp near .branch_cdf9
.branch_b887:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b8ad
    push 2
    xor ecx, ecx
    mov ebx, 0x439
    mov edx, 0x69
.branch_b8a3:
    mov eax, 0x4e
    jmp near .branch_cdf9
.branch_b8ad:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x438
    mov edx, 0x30
    mov eax, 0xad
    jmp near .branch_cdf9
.branch_b8d7:
    push 2
    xor ecx, ecx
    mov ebx, 0x438
    movsx eax, si
    mov edx, 0x30
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0xad
    jmp near .branch_b24f
.branch_b8fc:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_b9ec
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_b934
    push 2
    xor ecx, ecx
    mov ebx, 0x48d
    mov edx, 0x9b
    mov eax, 0xf3
    jmp near .branch_cdf9
.branch_b934:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_b955
    push 2
    xor ecx, ecx
    mov ebx, 0x48c
    mov edx, 0xb4
    jmp near .branch_bb7a
.branch_b955:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_b97b
    push 2
    xor ecx, ecx
    mov ebx, 0x48b
    mov edx, 0x96
    mov eax, 0x1c
    jmp near .branch_cdf9
.branch_b97b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_b99c
    push 2
    xor ecx, ecx
    mov ebx, 0x48a
    mov edx, 0x7d
    jmp near .branch_b4b5
.branch_b99c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_b9c2
    push 2
    xor ecx, ecx
    mov ebx, 0x489
    mov edx, 0x65
    mov eax, 0x6d
    jmp near .branch_cdf9
.branch_b9c2:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x488
    mov edx, 0x63
    mov eax, 0x92
    jmp near .branch_cdf9
.branch_b9ec:
    push 2
    xor ecx, ecx
    mov ebx, 0x488
    movsx eax, si
    mov edx, 0x63
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x92
    jmp near .branch_b24f
.branch_ba11:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_bb01
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_ba44
    push 2
    xor ecx, ecx
    mov ebx, 0x483
    mov edx, 0x97
    jmp near .branch_bb7a
.branch_ba44:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_ba6a
    push 2
    xor ecx, ecx
    mov ebx, 0x482
    mov edx, 0xb1
    mov eax, 0x10f
    jmp near .branch_cdf9
.branch_ba6a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_ba90
    push 2
    xor ecx, ecx
    mov ebx, 0x481
    mov edx, 0x96
    mov eax, 0xd7
    jmp near .branch_cdf9
.branch_ba90:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_bab6
    push 2
    xor ecx, ecx
    mov ebx, 0x480
    mov edx, 0x7d
    mov eax, 0x9d
    jmp near .branch_cdf9
.branch_bab6:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_bad7
    push 2
    xor ecx, ecx
    mov ebx, 0x47f
    mov edx, 0x6a
    jmp near .branch_b8a3
.branch_bad7:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x47e
    mov edx, 0x53
    mov eax, 6
    jmp near .branch_cdf9
.branch_bb01:
    push 2
    xor ecx, ecx
    mov ebx, 0x47e
    movsx eax, si
    mov edx, 0x53
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 6
    jmp near .branch_b24f
.branch_bb26:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_bc18
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_bb5e
    push 2
    xor ecx, ecx
    mov ebx, 0x479
    mov edx, 0x7a
    mov eax, 0x107
    jmp near .branch_cdf9
.branch_bb5e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_bb81
    push 2
    xor ecx, ecx
    mov ebx, 0x478
.branch_bb75:
    mov edx, 0xb3
.branch_bb7a:
    xor eax, eax
    jmp near .branch_cdf9
.branch_bb81:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_bba7
    push 2
    xor ecx, ecx
    mov ebx, 0x477
.branch_bb98:
    mov edx, 0xa1
    mov eax, 4
    jmp near .branch_cdf9
.branch_bba7:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_bbcd
    push 2
    xor ecx, ecx
    mov ebx, 0x476
.branch_bbbe:
    mov edx, 0x8b
    mov eax, 0x32
    jmp near .branch_cdf9
.branch_bbcd:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_bbee
    push 2
    xor ecx, ecx
    mov ebx, 0x475
    mov edx, 0x60
    jmp near .branch_b8a3
.branch_bbee:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x474
    mov edx, 0x39
    mov eax, 0x93
    jmp near .branch_cdf9
.branch_bc18:
    push 2
    xor ecx, ecx
    mov ebx, 0x474
    movsx eax, si
    mov edx, 0x39
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x93
    jmp near .branch_b24f
.branch_bc3d:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_bd0f
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_bc75
    push 2
    xor ecx, ecx
    mov ebx, 0x46f
    mov edx, 0x73
    mov eax, 0xc2
    jmp near .branch_cdf9
.branch_bc75:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_bc91
    push 2
    xor ecx, ecx
    mov ebx, 0x46e
    jmp near .branch_bb75
.branch_bc91:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_bcad
    push 2
    xor ecx, ecx
    mov ebx, 0x46d
    jmp near .branch_bb98
.branch_bcad:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_bcc9
    push 2
    xor ecx, ecx
    mov ebx, 0x46c
    jmp near .branch_bbbe
.branch_bcc9:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_bcea
    push 2
    xor ecx, ecx
    mov ebx, 0x46b
    mov edx, 0x68
    jmp near .branch_b8a3
.branch_bcea:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x46a
    mov edx, 0x44
    jmp near .branch_b225
.branch_bd0f:
    push 2
    xor ecx, ecx
    mov ebx, 0x46a
    movsx eax, si
    mov edx, 0x44
    jmp near .branch_b240
.branch_bd25:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_be1a
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_bd58
    push 2
    xor ecx, ecx
    mov ebx, 0x465
    mov edx, 0x68
    jmp near .branch_bb7a
.branch_bd58:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_bd7e
    push 2
    xor ecx, ecx
    mov ebx, 0x464
    mov edx, 0xb3
    mov eax, 0x111
    jmp near .branch_cdf9
.branch_bd7e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_bda4
    push 2
    xor ecx, ecx
    mov ebx, 0x463
    mov edx, 0xa1
    mov eax, 0xcd
    jmp near .branch_cdf9
.branch_bda4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_bdca
    push 2
    xor ecx, ecx
    mov ebx, 0x462
    mov edx, 0x8b
    mov eax, 0x85
    jmp near .branch_cdf9
.branch_bdca:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_bdf0
    push 2
    xor ecx, ecx
    mov ebx, 0x461
    mov edx, 0x69
    mov eax, 0x18
    jmp near .branch_cdf9
.branch_bdf0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x460
    mov edx, 0x22
    mov eax, 0xc
    jmp near .branch_cdf9
.branch_be1a:
    push 2
    xor ecx, ecx
    mov ebx, 0x460
    movsx eax, si
    mov edx, 0x22
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0xc
    jmp near .branch_b24f
.branch_be3f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_bf2f
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_be77
    push 2
    xor ecx, ecx
    mov ebx, 0x45b
    mov edx, 0x77
    mov eax, 0xb6
    jmp near .branch_cdf9
.branch_be77:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_be98
    push 2
    xor ecx, ecx
    mov ebx, 0x45a
    mov edx, 0xb0
    jmp near .branch_bb7a
.branch_be98:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_bebe
    push 2
    xor ecx, ecx
    mov ebx, 0x459
    mov edx, 0x91
    mov eax, 0x23
    jmp near .branch_cdf9
.branch_bebe:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_bee4
    push 2
    xor ecx, ecx
    mov ebx, 0x458
    mov edx, 0x78
    mov eax, 0x38
    jmp near .branch_cdf9
.branch_bee4:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_bf05
    push 2
    xor ecx, ecx
    mov ebx, 0x457
    mov edx, 0x59
    jmp near .branch_b8a3
.branch_bf05:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0
    jne near .branch_cdfe
    push 2
    xor ecx, ecx
    mov ebx, 0x456
    mov edx, 0x40
    mov eax, 0x58
    jmp near .branch_cdf9
.branch_bf2f:
    push 2
    xor ecx, ecx
    mov ebx, 0x456
    movsx eax, si
    mov edx, 0x40
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x58
    jmp near .branch_b24f
.branch_bf54:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_c0ad
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_bf9b
    push 2
    xor ecx, ecx
    mov ebx, 0x49a
    mov edx, 0x5e
    mov eax, 0x65
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x32
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_bf9b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_bfd0
    push 2
    xor ecx, ecx
    mov ebx, 0x499
    mov edx, 0x62
    mov eax, 0x68
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x2b
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_bfd0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c005
    push 2
    xor ecx, ecx
    mov ebx, 0x498
    mov edx, 0x7b
    mov eax, 0x8a
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x19
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c005:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c03a
    push 2
    xor ecx, ecx
    mov ebx, 0x497
    mov edx, 0x84
    mov eax, 0xb1
.branch_c026:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x14
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c03a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c060
    push 2
    xor ecx, ecx
    mov ebx, 0x496
    mov edx, 0x84
    mov eax, 0xf1
    jmp near .branch_c1b5
.branch_c060:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_c086
    push 2
    xor ecx, ecx
    mov ebx, 0x495
    mov edx, 0x87
    mov eax, 0x8b
    jmp near .branch_c62d
.branch_c086:
    push 2
    xor ecx, ecx
    mov ebx, 0x492
    mov edx, 0x7b
    mov eax, 0x74
.branch_c099:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xec
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c0ad:
    push 2
    xor ecx, ecx
    mov ebx, 0x492
    movsx eax, si
    mov edx, 0x7b
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x74
    jmp near .branch_b24f
.branch_c0d2:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_c207
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_c119
    push 2
    xor ecx, ecx
    mov ebx, 0x4a7
    mov edx, 0x5d
    mov eax, 0x2c
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x20
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c119:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_c13f
    push 2
    xor ecx, ecx
    mov ebx, 0x4a6
    mov edx, 0x60
    mov eax, 0x2d
    jmp near .branch_c565
.branch_c13f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c165
    push 2
    xor ecx, ecx
    mov ebx, 0x4a5
    mov edx, 0x6f
    mov eax, 7
    jmp near .branch_c026
.branch_c165:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c197
    push 2
    xor ecx, ecx
    mov ebx, 0x4a4
    mov edx, 0x7f
    xor eax, eax
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x28
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c197:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c1c9
    push 2
    xor ecx, ecx
    mov ebx, 0x4a3
    mov edx, 0x91
.branch_c1b3:
    xor eax, eax
.branch_c1b5:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xdc
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c1c9:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_c1ef
    push 2
    xor ecx, ecx
    mov ebx, 0x4a2
    mov edx, 0x87
    mov eax, 0x1d
    jmp near .branch_c62d
.branch_c1ef:
    push 2
    xor ecx, ecx
    mov ebx, 0x49f
    mov edx, 0x74
    mov eax, 0x19
    jmp near .branch_c099
.branch_c207:
    push 2
    xor ecx, ecx
    movsx eax, word [STATE_1513_W2]
    sub eax, 2
    call FUNCTION_2529D
    lea ebx, [eax + 0x49f]
    movsx eax, si
    mov edx, 0x74
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x19
.branch_c237:
    add esi, dword [eax*4 + STATE_915C_W2]
    mov eax, esi
    call FUNCTION_1889D
    mov ax, word [STATE_1513_W2]
    inc eax
    xor ah, ah
    and al, 3
    mov word [STATE_1513_W2], ax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c25b:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_c3a5
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_c2a2
    push 2
    xor ecx, ecx
    mov ebx, 0x4b2
    mov edx, 0x5e
    mov eax, 0x65
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x23
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c2a2:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_c2c8
    push 2
    xor ecx, ecx
    mov ebx, 0x4b1
    mov edx, 0x62
    mov eax, 0x68
    jmp near .branch_c40d
.branch_c2c8:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c2fd
    push 2
    xor ecx, ecx
    mov ebx, 0x4b0
    mov edx, 0x74
    mov eax, 0x86
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xa
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c2fd:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c323
    push 2
    xor ecx, ecx
    mov ebx, 0x4af
    mov edx, 0x7f
    mov eax, 0xb3
    jmp near .branch_c026
.branch_c323:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c349
    push 2
    xor ecx, ecx
    mov ebx, 0x4ae
.branch_c33a:
    mov edx, 0x91
    mov eax, 0xf1
    jmp near .branch_c5fb
.branch_c349:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_c37e
    push 2
    xor ecx, ecx
    mov ebx, 0x4ad
    mov edx, 0x87
    mov eax, 0x8b
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c37e:
    push 2
    xor ecx, ecx
    mov ebx, 0x4aa
    mov edx, 0x76
    mov eax, 0x6f
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe2
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c3a5:
    push 2
    xor ecx, ecx
    movsx eax, word [STATE_1513_W2]
    sub eax, 2
    call FUNCTION_2529D
    lea ebx, [eax + 0x4aa]
    movsx eax, si
    mov edx, 0x76
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x6f
    jmp near .branch_c237
.branch_c3da:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_c500
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_c421
    push 2
    xor ecx, ecx
    mov ebx, 0x4bd
    mov edx, 0x5e
.branch_c408:
    mov eax, 0x65
.branch_c40d:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x18
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c421:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_c43f
    push 2
    xor ecx, ecx
    mov ebx, 0x4bc
    mov edx, 0x64
    jmp short .branch_c408
.branch_c43f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c462
    push 2
    xor ecx, ecx
    mov ebx, 0x4bb
    mov edx, 0x72
    mov eax, 0x80
    jmp short .branch_c40d
.branch_c462:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c497
    push 2
    xor ecx, ecx
    mov ebx, 0x4ba
    mov edx, 0x7d
    mov eax, 0x9a
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x1c
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c497:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c4b3
    push 2
    xor ecx, ecx
    mov ebx, 0x4b9
    jmp near .branch_c33a
.branch_c4b3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_c4d9
    push 2
    xor ecx, ecx
    mov ebx, 0x4b8
    mov edx, 0x87
    mov eax, 0xa0
    jmp near .branch_c62d
.branch_c4d9:
    push 2
    xor ecx, ecx
    mov ebx, 0x4b5
    mov edx, 0x75
    mov eax, 0x65
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xd6
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c500:
    push 2
    xor ecx, ecx
    movsx eax, word [STATE_1513_W2]
    sub eax, 2
    call FUNCTION_2529D
    lea ebx, [eax + 0x4b5]
    movsx eax, si
    mov edx, 0x75
    add edx, dword [eax*4 + STATE_9154_W2]
    movsx eax, si
    mov esi, 0x65
    jmp near .branch_c237
.branch_c535:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdfe
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 7
    jne short .branch_c579
    push 2
    xor ecx, ecx
    mov ebx, 0x4c7
    mov edx, 0x61
.branch_c563:
    xor eax, eax
.branch_c565:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x40
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c579:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_c5ab
    push 2
    xor ecx, ecx
    mov ebx, 0x4c6
    mov edx, 0x6c
    xor eax, eax
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x1e
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c5ab:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_c5dd
    push 2
    xor ecx, ecx
    mov ebx, 0x4c5
.branch_c5c2:
    mov edx, 0x80
    xor eax, eax
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe4
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c5dd:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c60f
    push 2
    xor ecx, ecx
    mov ebx, 0x4c4
    mov edx, 0x82
.branch_c5f9:
    xor eax, eax
.branch_c5fb:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xf4
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c60f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c641
    push 2
    xor ecx, ecx
    mov ebx, 0x4c3
    mov edx, 0x92
.branch_c62b:
    xor eax, eax
.branch_c62d:
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe8
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c641:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c65f
    push 2
    xor ecx, ecx
    mov ebx, 0x4c2
    mov edx, 0x81
    jmp short .branch_c62b
.branch_c65f:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_c680
    push 2
    xor ecx, ecx
    mov ebx, 0x4c1
    mov edx, 0x84
    jmp near .branch_c5f9
.branch_c680:
    push 2
    xor ecx, ecx
    mov ebx, 0x4c0
    mov edx, 0x84
    jmp near .branch_c1b3
.branch_c693:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdfe
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0xe
    jne short .branch_c6c6
    push 2
    xor ecx, ecx
    mov ebx, 0x4ea
    mov edx, 0x59
    jmp near .branch_c563
.branch_c6c6:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0xd
    jne short .branch_c6e7
    push 2
    xor ecx, ecx
    mov ebx, 0x4e9
    mov edx, 0x60
    jmp near .branch_c563
.branch_c6e7:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0xc
    jne short .branch_c708
    push 2
    xor ecx, ecx
    mov ebx, 0x4e8
    mov edx, 0x6f
    jmp near .branch_c563
.branch_c708:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0xb
    jne short .branch_c729
    push 2
    xor ecx, ecx
    mov ebx, 0x4e7
    mov edx, 0x7a
    jmp near .branch_c563
.branch_c729:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 0xa
    jne short .branch_c747
    push 2
    xor ecx, ecx
    mov ebx, 0x4e6
    mov edx, 0x86
    jmp short .branch_c781
.branch_c747:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 9
    jne short .branch_c765
    push 2
    xor ecx, ecx
    mov ebx, 0x4e5
    mov edx, 0x8e
    jmp short .branch_c781
.branch_c765:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 8
    jne short .branch_c797
    push 2
    xor ecx, ecx
    mov ebx, 0x4e4
.branch_c77c:
    mov edx, 0x8b
.branch_c781:
    xor eax, eax
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c797:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 7
    jne short .branch_c7b5
    push 2
    xor ecx, ecx
    mov ebx, 0x4e3
    mov edx, 0x87
    jmp short .branch_c781
.branch_c7b5:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_c7ce
    push 2
    xor ecx, ecx
    mov ebx, 0x4e2
    jmp short .branch_c77c
.branch_c7ce:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_c800
    push 2
    xor ecx, ecx
    mov ebx, 0x4e1
    mov edx, 0x8e
    xor eax, eax
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xf5
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c800:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c835
    push 2
    xor ecx, ecx
    mov ebx, 0x4e0
    mov edx, 0x8e
    mov eax, 0x2c
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xee
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c835:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c86a
    push 2
    xor ecx, ecx
    mov ebx, 0x4df
    mov edx, 0x87
    mov eax, 0x52
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xf6
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c86a:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c89c
    push 2
    xor ecx, ecx
    mov ebx, 0x4de
    mov edx, 0x7c
    xor eax, eax
    call FUNCTION_1889D
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xd0
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c89c:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_c8bf
    push 2
    xor ecx, ecx
    mov ebx, 0x4dd
    mov edx, 0x80
    xor eax, eax
    jmp near .branch_c099
.branch_c8bf:
    push 2
    xor ecx, ecx
    mov ebx, 0x4dc
    jmp near .branch_c5c2
.branch_c8cd:
    movsx edx, si
    lea eax, [edx + edx]
    cmp word [eax + STATE_AF04_W2], 0
    je near .branch_cdba
    movsx ebx, word [eax + STATE_AEFC_W2]
    mov bx, word [nosplit ebx*2 + STATE_14DB_W2]
    cmp bx, strict word 0x4aa
    jb short .branch_c92a
    jbe near .branch_caba
    cmp bx, strict word 0x4c0
    jb short .branch_c91a
    jbe near .branch_cc16
    cmp bx, strict word 0x4dc
    je near .branch_ccc1
    jmp near .branch_cdba
.branch_c91a:
    cmp bx, strict word 0x4b5
    je near .branch_cb7e
    jmp near .branch_cdba
.branch_c92a:
    cmp bx, strict word 0x492
    jb near .branch_cdba
    jbe short .branch_c947
    cmp bx, strict word 0x49f
    je near .branch_ca16
    jmp near .branch_cdba
.branch_c947:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdba
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_c976
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x32
    jmp near .branch_cdba
.branch_c976:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_c993
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x2b
    jmp near .branch_cdba
.branch_c993:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_c9b0
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x19
    jmp near .branch_cdba
.branch_c9b0:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_c9cd
.branch_c9be:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x14
    jmp near .branch_cdba
.branch_c9cd:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_c9ea
.branch_c9db:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xdc
    jmp near .branch_cdba
.branch_c9ea:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_ca07
.branch_c9f8:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe8
    jmp near .branch_cdba
.branch_ca07:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xec
    jmp near .branch_cdba
.branch_ca16:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdba
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_ca45
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x20
    jmp near .branch_cdba
.branch_ca45:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_ca62
.branch_ca53:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x40
    jmp near .branch_cdba
.branch_ca62:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    je near .branch_c9be
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_ca91
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x28
    jmp near .branch_cdba
.branch_ca91:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    je near .branch_c9db
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    je near .branch_c9f8
    jmp near .branch_ca07
.branch_caba:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdba
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_cae9
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x23
    jmp near .branch_cdba
.branch_cae9:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_cb06
.branch_caf7:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x18
    jmp near .branch_cdba
.branch_cb06:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    jne short .branch_cb23
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xa
    jmp near .branch_cdba
.branch_cb23:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    je near .branch_c9be
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    jne short .branch_cb52
.branch_cb43:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xf4
    jmp near .branch_cdba
.branch_cb52:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    jne short .branch_cb6f
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe0
    jmp near .branch_cdba
.branch_cb6f:
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe2
    jmp near .branch_cdba
.branch_cb7e:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdba
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    je near .branch_caf7
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    je near .branch_caf7
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    je near .branch_caf7
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    jne short .branch_cbe3
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x1c
    jmp near .branch_cdba
.branch_cbe3:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    je near .branch_cb43
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    je near .branch_c9f8
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xd6
    jmp near .branch_cdba
.branch_cc16:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AF04_W2], 0
    je near .branch_cdba
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 7
    je near .branch_ca53
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 6
    jne short .branch_cc57
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0x1e
    jmp near .branch_cdba
.branch_cc57:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 5
    jne short .branch_cc74
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0xe4
    jmp near .branch_cdba
.branch_cc74:
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 4
    je near .branch_cb43
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 3
    je near .branch_c9f8
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 2
    je near .branch_c9f8
    movsx eax, si
    cmp word [nosplit eax*2 + STATE_AEDC_W2], 1
    je near .branch_cb43
    jmp near .branch_c9db
.branch_ccc1:
    cmp word [eax + STATE_AF04_W2], 0
    je near .branch_cdba
    cmp word [eax + STATE_AEDC_W2], 0xe
    je near .branch_ca53
    cmp word [eax + STATE_AEDC_W2], 0xd
    je near .branch_ca53
    cmp word [eax + STATE_AEDC_W2], 0xc
    je near .branch_ca53
    cmp word [eax + STATE_AEDC_W2], 0xb
    je near .branch_ca53
    cmp word [eax + STATE_AEDC_W2], 0xa
    jne short .branch_cd20
    movsx eax, si
    mov byte [eax + STATE_B1A0_W2], 0
    jmp near .branch_cdba
.branch_cd20:
    cmp word [eax + STATE_AEDC_W2], 9
    jne short .branch_cd36
.branch_cd2a:
    mov byte [edx + STATE_B1A0_W2], 0
    jmp near .branch_cdba
.branch_cd36:
    cmp word [eax + STATE_AEDC_W2], 8
    je short .branch_cd2a
    cmp word [eax + STATE_AEDC_W2], 7
    je short .branch_cd2a
    cmp word [eax + STATE_AEDC_W2], 6
    je short .branch_cd2a
    cmp word [eax + STATE_AEDC_W2], 5
    jne short .branch_cd67
    mov byte [edx + STATE_B1A0_W2], 0xf5
    jmp short .branch_cdba
.branch_cd67:
    cmp word [eax + STATE_AEDC_W2], 4
    jne short .branch_cd7a
    mov byte [edx + STATE_B1A0_W2], 0xee
    jmp short .branch_cdba
.branch_cd7a:
    cmp word [eax + STATE_AEDC_W2], 3
    jne short .branch_cd8d
    mov byte [edx + STATE_B1A0_W2], 0xf6
    jmp short .branch_cdba
.branch_cd8d:
    cmp word [eax + STATE_AEDC_W2], 2
    jne short .branch_cda0
    mov byte [edx + STATE_B1A0_W2], 0xd0
    jmp short .branch_cdba
.branch_cda0:
    cmp word [eax + STATE_AEDC_W2], 1
    jne short .branch_cdb3
    mov byte [edx + STATE_B1A0_W2], 0xec
    jmp short .branch_cdba
.branch_cdb3:
    mov byte [edx + STATE_B1A0_W2], 0xe4
.branch_cdba:
    movsx eax, si
    add eax, eax
    cmp word [eax + STATE_AEFC_W2], 0x11
    jl short .branch_cdde
    push 2
    mov eax, 0x9b
    mov edx, 6
    mov ebx, 0x294
    xor ecx, ecx
    jmp short .branch_cdf9
.branch_cdde:
    push 2
    movsx ebx, word [eax + STATE_AEFC_W2]
    add ebx, strict dword 0x294
    mov eax, 0x9b
    mov edx, 6
    xor ecx, ecx
.branch_cdf9:
    call FUNCTION_1889D
.branch_cdfe:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_ce03:
    push ecx
    mov ecx, eax
    cmp word [STATE_143E_W2], 0
    je short .branch_ce5b
    cmp ax, word [STATE_1529_W2]
    je short .branch_ce5b
    call FUNCTION_24950
    test eax, eax
    jne short .branch_ce5b
    call FUNCTION_245CC
    movsx eax, word [STATE_1440_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    call FUNCTION_2457C
    movsx eax, cx
    shl eax, 2
    cmp dword [eax + STATE_916C_W2], 0
    je short .branch_ce54
    mov eax, dword [eax + STATE_916C_W2]
    call FUNCTION_24600
.branch_ce54:
    mov word [STATE_1529_W2], cx
.branch_ce5b:
    pop ecx
    ret
.branch_ce5d:
    cmp word [STATE_143E_W2], 0
    je short .branch_ce70
    mov word [STATE_1529_W2], 0xffff
.branch_ce70:
    ret
%elif EDITION == 3
%endif
