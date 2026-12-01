bits 32

; Complete scanner conversion routines following the whitespace reader.
scan_conversion_helpers:
.branch_a31 equ 1820
.branch_a58 equ 1859
.branch_315:
    push ebx
    push ecx
    push esi
    push es
    mov ebx, eax
    test byte [eax + 0x10], 1
    je short .branch_341
    test byte [eax + 0x10], 4
    je short .branch_331
    add dword [edx], 8
    mov eax, dword [edx]
    les ecx, [eax - 8]
    jmp short .branch_341
.branch_331:
    test byte [eax + 0x10], 8
    add dword [edx], 4
    mov eax, dword [edx]
    mov edx, ds
    mov es, edx
    mov ecx, dword [eax - 4]
.branch_341:
    mov edx, dword [ebx + 0xc]
    xor esi, esi
    cmp edx, -1
    jne short .branch_350
    mov edx, 1
.branch_350:
    test edx, edx
    jle short .branch_37b
    mov eax, ebx
    call dword [ebx]
    test byte [ebx + 0x10], 2
    jne short .branch_37b
    dec edx
    inc esi
    test byte [ebx + 0x10], 1
    je short .branch_350
    test byte [ebx + 0x10], 0x20
    je short .branch_375
    db 0x66, 0x26, 0x89, 0x1 ; mov word es:[ecx], ax (original prefix order)
    add ecx, 2
    jmp short .branch_350
.branch_375:
    mov byte es:[ecx], al
    inc ecx
    jmp short .branch_350
.branch_37b:
    mov eax, esi
    pop es
    pop esi
    pop ecx
    pop ebx
    ret
.branch_382:
    push ebx
    push ecx
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 4
    mov ebx, eax
    test byte [eax + 0x10], 0x20
    je short .branch_39b
    mov byte [ebp - 4], 2
    jmp short .branch_3a3
.branch_39b:
    test byte [eax + 0x10], 0x10
    mov byte [ebp - 4], 1
.branch_3a3:
    test byte [ebx + 0x10], 1
    je short .branch_3c9
    test byte [ebx + 0x10], 4
    je short .branch_3b9
    add dword [edx], 8
    mov edx, dword [edx]
    les ecx, [edx - 8]
    jmp short .branch_3c9
.branch_3b9:
    test byte [ebx + 0x10], 8
    add dword [edx], 4
    mov ecx, ds
    mov edx, dword [edx]
    mov es, ecx
    mov ecx, dword [edx - 4]
.branch_3c9:
    xor esi, esi
.branch_3cb:
    mov eax, ebx
    call dword [ebx]
    mov edx, eax
    inc al
    movzx edi, al
    test byte [edi + CHARACTER_CLASS_TABLE], 2
    je short .branch_3e2
    inc esi
    jmp short .branch_3cb
.branch_3e2:
    test byte [ebx + 0x10], 2
    je short .branch_3ec
    xor esi, esi
    jmp short .branch_436
.branch_3ec:
    mov edi, dword [ebx + 0xc]
    dec dword [ebx + 0xc]
    test edi, edi
    je short .branch_42f
.branch_3f6:
    inc esi
    test byte [ebx + 0x10], 1
    je short .branch_413
    cmp byte [ebp - 4], 1
    jne short .branch_408
    mov byte es:[ecx], dl
    jmp short .branch_40c
.branch_408:
    db 0x66, 0x26, 0x89, 0x11 ; mov word es:[ecx], dx (original prefix order)
.branch_40c:
    xor edx, edx
    mov dl, byte [ebp - 4]
    add ecx, edx
.branch_413:
    mov eax, ebx
    call .branch_a58
    mov edx, eax
    cmp eax, -1
    je short .branch_436
    inc al
    movzx edi, al
    test byte [edi + CHARACTER_CLASS_TABLE], 2
    je short .branch_3f6
.branch_42f:
    mov eax, edx
    mov edx, ebx
    call dword [ebx + 4]
.branch_436:
    test byte [ebx + 0x10], 1
    je short .branch_44e
    cmp byte [ebp - 4], 1
    jne short .branch_448
    mov byte es:[ecx], 0
    jmp short .branch_44e
.branch_448:
    db 0x66, 0x26, 0xc7, 0x1, 0x0, 0x0 ; mov word es:[ecx], 0 (original prefix order)
.branch_44e:
    mov eax, esi
.branch_450:
    mov esp, ebp
    pop ebp
    pop es
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_459:
    push ecx
    push es
    test byte [eax + 0x10], 1
    je short .branch_494
    test byte [eax + 0x10], 4
    je short .branch_471
    add dword [edx], 8
    mov edx, dword [edx]
    les edx, [edx - 8]
    jmp short .branch_481
.branch_471:
    test byte [eax + 0x10], 8
    add dword [edx], 4
    mov ecx, ds
    mov edx, dword [edx]
    mov es, ecx
    mov edx, dword [edx - 4]
.branch_481:
    test byte [eax + 0x10], 0x10
    je short .branch_48d
    db 0x66, 0x26, 0x89, 0x1a ; mov word es:[edx], bx (original prefix order)
    jmp short .branch_494
.branch_48d:
    test byte [eax + 0x10], 0x20
    mov dword es:[edx], ebx
.branch_494:
    pop es
    pop ecx
    ret
.branch_497:
    push ebx
    push ecx
    push esi
    push edi
    mov ebx, eax
    mov esi, edx
    mov ecx, 0x20
    mov edi, edx
    xor al, al
    push es
    push ds
    pop es
    push edi
    mov ah, al
    shr ecx, 1
    db 0xf2, 0x66, 0xab ; repne stosw  (original prefix order)
    adc ecx, ecx
    repne stosb
    pop edi
    pop es
    xor eax, eax
    mov al, byte [ebx]
    inc ebx
    test eax, eax
    je short .branch_4e1
.branch_4c2:
    mov edx, eax
    and eax, 7
    sar edx, 3
    mov al, byte [eax + STATE_15A4]
    or byte [esi + edx], al
    xor eax, eax
    mov al, byte [ebx]
    test eax, eax
    je short .branch_4e1
    inc ebx
    cmp eax, 0x5d
    jne short .branch_4c2
.branch_4e1:
    mov eax, ebx
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_4e8:
    push ecx
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 0x2c
    mov ecx, eax
    mov edi, edx
    mov eax, dword [ebx]
    cmp byte [eax], 0x5e
    sete al
    movzx eax, al
    mov dword [ebp - 8], eax
    test eax, eax
    je short .branch_50a
    inc dword [ebx]
.branch_50a:
    lea edx, [ebp - 0x2c]
    mov eax, dword [ebx]
    call .branch_497
    mov dword [ebx], eax
    test byte [ecx + 0x10], 1
    je short .branch_53c
    test byte [ecx + 0x10], 4
    je short .branch_52c
    add dword [edi], 8
    mov eax, dword [edi]
    les esi, [eax - 8]
    jmp short .branch_53c
.branch_52c:
    test byte [ecx + 0x10], 8
    add dword [edi], 4
    mov edx, ds
    mov eax, dword [edi]
    mov es, edx
    mov esi, dword [eax - 4]
.branch_53c:
    mov eax, dword [ecx + 0xc]
    mov dword [ebp - 0xc], 0
    mov dword [ebp - 4], eax
.branch_549:
    cmp dword [ebp - 4], 0
    jbe short .branch_595
    mov eax, ecx
    call dword [ecx]
    mov edx, eax
    test byte [ecx + 0x10], 2
    jne short .branch_595
    mov ebx, eax
    and edx, 7
    sar ebx, 3
    movzx edx, byte [edx + STATE_15A4]
    movzx ebx, byte [ebp + ebx - 0x2c]
    test ebx, edx
    sete dl
    movzx edx, dl
    cmp edx, dword [ebp - 8]
    je short .branch_583
    mov edx, ecx
    call dword [ecx + 4]
    jmp short .branch_595
.branch_583:
    dec dword [ebp - 4]
    inc dword [ebp - 0xc]
    test byte [ecx + 0x10], 1
    je short .branch_549
    mov byte es:[esi], al
    inc esi
    jmp short .branch_549
.branch_595:
    test byte [ecx + 0x10], 1
    je short .branch_59f
    mov byte es:[esi], 0
.branch_59f:
    mov eax, dword [ebp - 0xc]
    mov esp, ebp
    pop ebp
    pop es
    pop edi
    pop esi
    pop ecx
    ret
.branch_5aa:
    push ebx
    push ecx
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 0x70
    mov ecx, eax
    mov dword [ebp - 0x18], edx
    xor eax, eax
    lea esi, [ebp - 0x70]
    mov dword [ebp - 8], eax
    mov dword [ebp - 0xc], eax
.branch_5c5:
    mov eax, ecx
    call dword [ecx]
    mov edx, eax
    mov ebx, eax
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 2
    je short .branch_5e0
    inc dword [ebp - 0xc]
    jmp short .branch_5c5
.branch_5e0:
    test byte [ecx + 0x10], 2
    jne near .branch_7ba
    mov eax, dword [ecx + 0xc]
    dec dword [ecx + 0xc]
    test eax, eax
    je near .branch_7b3
    cmp edx, 0x2b
    je short .branch_602
    cmp edx, 0x2d
    jne short .branch_61a
.branch_602:
    inc dword [ebp - 0xc]
    mov eax, ecx
    mov byte [esi], bl
    call .branch_a58
    inc esi
    mov ebx, eax
    cmp eax, -1
    je near .branch_7ba
.branch_61a:
    mov al, bl
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    jne short .branch_633
    cmp ebx, 0x2e
    jne near .branch_7b3
.branch_633:
    mov al, bl
    inc al
    mov dword [ebp - 0x10], 0
    movzx eax, al
    xor edi, edi
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    je short .branch_68d
    mov edi, 1
.branch_651:
    mov byte [esi], bl
    inc esi
    test byte [ecx + 0x10], 0x10
    je short .branch_66a
    imul ax, word [ebp - 0xe], 0xa
    add ax, bx
    sub ax, 0x30
    mov word [ebp - 0xe], ax
.branch_66a:
    mov eax, ecx
    inc dword [ebp - 8]
    call .branch_a58
    mov ebx, eax
    cmp eax, -1
    je near .branch_7ba
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    jne short .branch_651
.branch_68d:
    cmp ebx, 0x2e
    jne near .branch_72c
    mov eax, ecx
    mov byte [esi], bl
    call .branch_a58
    inc esi
    mov ebx, eax
    cmp eax, -1
    je near .branch_7ba
    test edi, edi
    jne short .branch_6c1
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    je near .branch_7b3
.branch_6c1:
    inc dword [ebp - 8]
.branch_6c4:
    mov al, bl
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    je short .branch_6e8
    inc dword [ebp - 8]
    mov eax, ecx
    mov byte [esi], bl
    call .branch_a58
    inc esi
    mov ebx, eax
    cmp eax, -1
    jne short .branch_6c4
.branch_6e8:
    test byte [ecx + 0x10], 0x10
    je short .branch_723
    mov dword [ebp - 4], 0
    mov dword [ebp - 0x14], esi
.branch_6f8:
    dec dword [ebp - 0x14]
    mov eax, dword [ebp - 0x14]
    cmp byte [eax], 0x2e
    je short .branch_71b
    mov al, byte [eax]
    sub al, 0x30
    mov edi, 0xa
    mov byte [ebp - 2], al
    xor edx, edx
    mov eax, dword [ebp - 4]
    div edi
    mov dword [ebp - 4], eax
    jmp short .branch_6f8
.branch_71b:
    mov ax, word [ebp - 4]
    mov word [ebp - 0x10], ax
.branch_723:
    cmp ebx, -1
    je near .branch_7ba
.branch_72c:
    test byte [ecx + 0x10], 0x10
    jne near .branch_7b3
    cmp ebx, 0x65
    je short .branch_744
    cmp ebx, 0x45
    jne near .branch_7b3
.branch_744:
    inc dword [ebp - 8]
    mov eax, ecx
    mov byte [esi], bl
    call .branch_a58
    inc esi
    mov edx, eax
    mov ebx, eax
    cmp eax, -1
    je short .branch_7ba
    cmp eax, 0x2b
    je short .branch_764
    cmp eax, 0x2d
    jne short .branch_778
.branch_764:
    inc dword [ebp - 8]
    mov eax, ecx
    mov byte [esi], bl
    call .branch_a58
    inc esi
    mov ebx, eax
    cmp eax, -1
    je short .branch_7ba
.branch_778:
    mov al, bl
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    jne short .branch_791
    mov dword [ebp - 8], 0
    jmp short .branch_7b3
.branch_791:
    inc dword [ebp - 8]
    mov eax, ecx
    mov byte [esi], bl
    call .branch_a58
    inc esi
    mov ebx, eax
    cmp eax, -1
    je short .branch_7ba
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 0x20
    jne short .branch_791
.branch_7b3:
    mov eax, ebx
    mov edx, ecx
    call dword [ecx + 4]
.branch_7ba:
    cmp dword [ebp - 8], 0
    jle short .branch_7ee
    mov eax, dword [ebp - 0xc]
    add dword [ebp - 8], eax
    test byte [ecx + 0x10], 1
    je short .branch_7f6
    mov byte [esi], 0
    test byte [ecx + 0x10], 0x10
    je short .branch_7e0
    cmp byte [ebp - 0x70], 0x2d
    jne short .branch_7f6
    neg dword [ebp - 0x10]
    jmp short .branch_7f6
.branch_7e0:
    lea eax, [ebp - 0x70]
    lea edx, [ebp - 0x20]
    call dword [STATE_32C0]
    jmp short .branch_7f6
.branch_7ee:
    xor eax, eax
    mov dword [ebp - 0x20], eax
    mov dword [ebp - 0x1c], eax
.branch_7f6:
    test byte [ecx + 0x10], 1
    je short .branch_856
    test byte [ecx + 0x10], 4
    je short .branch_80f
    mov eax, dword [ebp - 0x18]
    add dword [eax], 8
    mov eax, dword [eax]
    les ebx, [eax - 8]
    jmp short .branch_822
.branch_80f:
    test byte [ecx + 0x10], 8
    mov eax, dword [ebp - 0x18]
    add dword [eax], 4
    mov edx, ds
    mov eax, dword [eax]
    mov es, edx
    mov ebx, dword [eax - 4]
.branch_822:
    test byte [ecx + 0x10], 0x10
    je short .branch_82d
    mov eax, dword [ebp - 0x10]
    jmp short .branch_853
.branch_82d:
    test byte [ecx + 0x10], 0x20
    jne short .branch_839
    test byte [ecx + 0x10], 0x40
    je short .branch_848
.branch_839:
    mov eax, dword [ebp - 0x20]
    mov dword es:[ebx], eax
    mov eax, dword [ebp - 0x1c]
    mov dword es:[ebx + 4], eax
    jmp short .branch_856
.branch_848:
    mov eax, dword [ebp - 0x20]
    mov edx, dword [ebp - 0x1c]
    call FUNCTION_3782C
.branch_853:
    mov dword es:[ebx], eax
.branch_856:
    mov eax, dword [ebp - 8]
    jmp near .branch_450
.branch_85e:
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 0x14
    mov esi, eax
    mov dword [ebp - 0x14], edx
    mov dword [ebp - 0x10], ecx
    xor eax, eax
    xor edi, edi
    mov dword [ebp - 4], eax
    mov dword [ebp - 8], eax
.branch_879:
    mov eax, esi
    call dword [esi]
    mov ecx, eax
    mov edx, eax
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 2
    je short .branch_894
    inc dword [ebp - 8]
    jmp short .branch_879
.branch_894:
    test byte [esi + 0x10], 2
    jne near .branch_9d2
    mov eax, dword [esi + 0xc]
    dec dword [esi + 0xc]
    test eax, eax
    je near .branch_9cb
    mov dword [ebp - 0xc], 0x2b
    cmp dword [ebp - 0x10], 0
    je short .branch_8db
    cmp ecx, 0x2b
    je short .branch_8c3
    cmp ecx, 0x2d
    jne short .branch_8db
.branch_8c3:
    inc dword [ebp - 8]
    mov eax, esi
    mov dword [ebp - 0xc], edx
    call .branch_a58
    mov edx, eax
    cmp eax, -1
    je near .branch_9d2
.branch_8db:
    test ebx, ebx
    jne short .branch_936
    cmp edx, 0x30
    jne short .branch_92f
    mov eax, esi
    mov edi, 1
    call .branch_a58
    mov ebx, eax
    mov edx, eax
    cmp eax, -1
    je near .branch_9d2
    cmp eax, 0x78
    je short .branch_907
    cmp eax, 0x58
    jne short .branch_928
.branch_907:
    inc dword [ebp - 8]
    mov eax, esi
    xor edi, edi
    call .branch_a58
    inc dword [ebp - 8]
    mov edx, eax
    cmp eax, -1
    je near .branch_9d2
    mov ebx, 0x10
    jmp short .branch_979
.branch_928:
    mov ebx, 8
    jmp short .branch_979
.branch_92f:
    mov ebx, 0xa
    jmp short .branch_979
.branch_936:
    cmp ebx, 0x10
    jne short .branch_979
    cmp edx, 0x30
    jne short .branch_979
    mov eax, esi
    mov edi, 1
    call .branch_a58
    mov ecx, eax
    mov edx, eax
    cmp eax, -1
    je near .branch_9d2
    cmp eax, 0x78
    je short .branch_963
    cmp eax, 0x58
    jne short .branch_979
.branch_963:
    inc dword [ebp - 8]
    mov eax, esi
    xor edi, edi
    call .branch_a58
    inc dword [ebp - 8]
.branch_972:
    mov edx, eax
    cmp eax, -1
    je short .branch_9d2
.branch_979:
    mov eax, edx
    call .branch_a31
    cmp eax, ebx
    jge short .branch_999
    mov edx, dword [ebp - 4]
    imul edx, ebx
    inc edi
    add edx, eax
    mov eax, esi
    mov dword [ebp - 4], edx
    call .branch_a58
    jmp short .branch_972
.branch_999:
    cmp edx, 0x3a
    jne short .branch_9cb
    test byte [esi + 0x10], 0x80
    je short .branch_9cb
.branch_9a4:
    mov eax, esi
    inc edi
    call .branch_a58
    mov ecx, eax
    mov edx, eax
    cmp eax, -1
    je short .branch_9d2
    call .branch_a31
    cmp eax, ebx
    jge short .branch_9cb
    mov edx, dword [ebp - 4]
    imul edx, ebx
    add edx, eax
    mov dword [ebp - 4], edx
    jmp short .branch_9a4
.branch_9cb:
    mov eax, edx
    mov edx, esi
    call dword [esi + 4]
.branch_9d2:
    cmp dword [ebp - 0xc], 0x2d
    jne short .branch_9db
    neg dword [ebp - 4]
.branch_9db:
    test edi, edi
    jle short .branch_9e2
    add edi, dword [ebp - 8]
.branch_9e2:
    test byte [esi + 0x10], 1
    je short .branch_a28
    test byte [esi + 0x10], 4
    je short .branch_9fb
    mov eax, dword [ebp - 0x14]
    add dword [eax], 8
    mov eax, dword [eax]
    les eax, [eax - 8]
    jmp short .branch_a0e
.branch_9fb:
    test byte [esi + 0x10], 8
    mov eax, dword [ebp - 0x14]
    add dword [eax], 4
    mov edx, ds
    mov eax, dword [eax]
    mov es, edx
    mov eax, dword [eax - 4]
.branch_a0e:
    test byte [esi + 0x10], 0x10
    je short .branch_a1e
    mov dx, word [ebp - 4]
    db 0x66, 0x26, 0x89, 0x10 ; mov word es:[eax], dx (original prefix order)
    jmp short .branch_a28
.branch_a1e:
    test byte [esi + 0x10], 0x20
    mov edx, dword [ebp - 4]
    mov dword es:[eax], edx
.branch_a28:
    mov eax, edi
    mov esp, ebp
    pop ebp
    pop es
    pop edi
    pop esi
    ret
