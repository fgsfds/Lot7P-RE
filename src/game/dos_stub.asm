bits 16
org 0
; Shared MZ DOS extender stub. Instructions and typed initialized data.
db "MZ"
dw 0xb2,21,6,6,0x86,0xffff,0x28b,0x800,0,0x210,0,0x40,0
times 0x3c-($-$$) db 0
dd 0x28b8
dw mz_0477-image_start,0
dw mz_044a-image_start,0
dw mz_0426-image_start,0
dw mz_03d9-image_start,0
dw mz_0363-image_start,0
dw mz_02d7-image_start,0
times 0x60-($-$$) db 0
image_start:
C0000:
jmp short C0000
C0002:
nop
C0003:
nop
C0004:
nop
C0005:
nop
C0006:
push bx
C0007:
push dx
C0008:
push si
C0009:
xor si, si
C000b:
jmp short C0029
C000d:
mov ax, 0x31
C0010:
mov bx, 0x3c2
C0013:
mov dx, word [si + 0x1c2]
C0017:
call C00a4
C001a:
cmp byte [0x3c2], 0
C001f:
je short C0026
C0021:
mov ax, 0x3c2
C0024:
jmp short C0051
C0026:
add si, 2
C0029:
cmp si, 4
C002c:
jl short C000d
C002e:
xor si, si
C0030:
jmp short C0049
C0032:
mov ax, 0x3c
C0035:
mov bx, 0x3c2
C0038:
mov dx, word [si + 0x1c2]
C003c:
call C00a4
C003f:
cmp byte [0x3c2], 0
C0044:
jne short C0021
C0046:
add si, 2
C0049:
cmp si, 4
C004c:
jl short C0032
C004e:
mov ax, 0x31
C0051:
pop si
C0052:
pop dx
C0053:
pop bx
C0054:
ret
C0055:
push bx
C0056:
push bp
C0057:
mov bp, sp
C0059:
sub sp, strict word 0x88
C005d:
sub bp, strict word 0x80
C0061:
mov bx, dx
C0063:
call C0006
C0066:
mov word [bp + 0x78], ax
C0069:
mov ax, word [bx]
C006b:
mov word [bp + 0x7a], ax
C006e:
lea ax, [bp - 8]
C0071:
call C017d
C0074:
lea dx, [bp + 0x78]
C0077:
mov word [bp + 0x7c], ax
C007a:
mov ax, word [bp + 0x78]
C007d:
mov word [bp + 0x7e], 0
C0082:
call C01ae
C0085:
mov ax, 0x46
C0088:
call C01b8
C008b:
mov ax, word [bp + 0x78]
C008e:
call C01b8
C0091:
call C01cf
C0094:
mov bx, ax
C0096:
mov ax, word [bx]
C0098:
call C01d7
C009b:
call C01b8
C009e:
mov ax, 1
C00a1:
jmp near C01f1
C00a4:
push cx
C00a5:
push si
C00a6:
push di
C00a7:
push bp
C00a8:
mov bp, sp
C00aa:
push ax
C00ab:
mov si, ax
C00ad:
mov di, dx
C00af:
mov word [bp - 2], bx
C00b2:
call C01cf
C00b5:
mov bx, ax
C00b7:
mov cx, word [bx]
C00b9:
mov ax, si
C00bb:
xor dx, dx
C00bd:
call C0480
C00c0:
test ax, ax
C00c2:
jne short C0109
C00c4:
mov bx, word [bp - 2]
C00c7:
cmp byte [si], 0x5c
C00ca:
je short C00ff
C00cc:
cmp byte [si], 0x2e
C00cf:
je short C00ff
C00d1:
cmp byte [si], 0x2f
C00d4:
je short C00ff
C00d6:
cmp byte [si], 0
C00d9:
je short C00e1
C00db:
cmp byte [si + 1], 0x3a
C00df:
je short C00ff
C00e1:
mov ax, word [bp - 2]
C00e4:
mov dx, 0x50
C00e7:
call C04a3
C00ea:
mov ax, word [bp - 2]
C00ed:
call C0525
C00f0:
mov bx, word [bp - 2]
C00f3:
add bx, ax
C00f5:
cmp byte [bx - 1], 0x5c
C00f9:
je short C00ff
C00fb:
mov byte [bx], 0x5c
C00fe:
inc bx
C00ff:
mov ax, bx
C0101:
mov dx, si
C0103:
call C053e
C0106:
jmp near C0176
C0109:
mov ax, di
C010b:
call C0567
C010e:
mov di, ax
C0110:
test ax, ax
C0112:
je short C0170
C0114:
cmp byte [di], 0
C0117:
je short C0170
C0119:
mov bx, word [bp - 2]
C011c:
cmp byte [di], 0
C011f:
je short C012e
C0121:
cmp byte [di], 0x3b
C0124:
je short C012e
C0126:
mov al, byte [di]
C0128:
mov byte [bx], al
C012a:
inc bx
C012b:
inc di
C012c:
jmp short C011c
C012e:
cmp bx, word [bp - 2]
C0131:
je short C0168
C0133:
cmp byte [bx - 1], 0x5c
C0137:
je short C0149
C0139:
cmp byte [bx - 1], 0x2f
C013d:
je short C0149
C013f:
cmp byte [bx - 1], 0x3a
C0143:
je short C0149
C0145:
mov byte [bx], 0x5c
C0148:
inc bx
C0149:
mov byte [bx], 0
C014c:
mov ax, bx
C014e:
mov dx, si
C0150:
call C05c4
C0153:
mov ax, word [bp - 2]
C0156:
xor dx, dx
C0158:
call C0480
C015b:
test ax, ax
C015d:
jne short C0168
C015f:
call C01cf
C0162:
mov bx, ax
C0164:
mov word [bx], cx
C0166:
jmp short C0176
C0168:
cmp byte [di], 0
C016b:
je short C0170
C016d:
inc di
C016e:
jmp short C0114
C0170:
mov bx, word [bp - 2]
C0173:
mov byte [bx], 0
C0176:
mov sp, bp
C0178:
pop bp
C0179:
pop di
C017a:
pop si
C017b:
pop cx
C017c:
ret
C017d:
push bx
C017e:
push cx
C017f:
push dx
C0180:
push si
C0181:
push es
C0182:
mov cx, ax
C0184:
mov es, word [0x1f8]
C0188:
mov si, 0x80
C018b:
mov bx, ax
C018d:
mov al, byte es:[si]
C0190:
xor ah, ah
C0192:
mov si, 0x81
C0195:
jmp short C019f
C0197:
mov dl, byte es:[si]
C019a:
mov byte [bx], dl
C019c:
dec ax
C019d:
inc bx
C019e:
inc si
C019f:
test ax, ax
C01a1:
jne short C0197
C01a3:
mov byte [bx], 0
C01a6:
mov ax, cx
C01a8:
pop es
C01a9:
pop si
C01aa:
pop dx
C01ab:
pop cx
C01ac:
pop bx
C01ad:
ret
C01ae:
push bx
C01af:
mov bx, word [0x220]
C01b3:
call C05f7
C01b6:
pop bx
C01b7:
ret
C01b8:
push dx
C01b9:
mov dx, 0x234
C01bc:
call C06ed
C01bf:
cmp ax, strict word 0xffff
C01c2:
je short C01cd
C01c4:
mov ax, 0xa
C01c7:
mov dx, 0x234
C01ca:
call C0749
C01cd:
pop dx
C01ce:
ret
C01cf:
mov ax, 0x412
C01d2:
ret
C01d3:
mov ax, 0x414
C01d6:
ret
C01d7:
push bx
C01d8:
test ax, ax
C01da:
jl short C01e1
C01dc:
cmp ax, strict word 0xf
C01df:
jle short C01e6
C01e1:
mov ax, 0x187
C01e4:
jmp short C01ee
C01e6:
mov bx, ax
C01e8:
shl bx, 1
C01ea:
mov ax, word [bx + 0x1c8]
C01ee:
pop bx
C01ef:
ret
C01f0:
ret
C01f1:
mov dx, ax
C01f3:
call word [0x1ea]
C01f7:
call word [0x1ec]
C01fb:
call word [0x1e8]
C01ff:
mov ax, dx
C0201:
mov dx, ax
C0203:
call word [0x1ec]
C0207:
call word [0x1ee]
C020b:
mov ax, dx
C020d:
call C0424
C0210:
jmp near C02d5
C0213:
db 'WATCOM C Run-Time system code is provided on an "as is" basis and is (c) Copyright by WATCOM Systems Inc. 1988-1992. All rights reserved.', 13, 10, '*** NULL assignment detected', 13, 10, 0, 'Not enough memory', 13, 10, 0, 'con', 0
C02d5:
sti
C02d6:
mov cx, 0x249
mz_02d7 equ $-2
C02d9:
mov es, cx
C02db:
mov bx, 0x41c
C02de:
add bx, 0xf
C02e1:
and bl, 0xf0
C02e4:
mov word es:[0x1fe], bx
C02e9:
mov word es:[0x1f8], ds
C02ee:
db 0x3,0xdc ; add bx, sp (load-form encoding)
C02f0:
add bx, 0xf
C02f3:
and bl, 0xf0
C02f6:
mov ss, cx
C02f8:
db 0x8b,0xe3 ; mov sp, bx (load-form encoding)
C02fa:
mov word es:[0x200], bx
C02ff:
db 0x8b,0xd3 ; mov dx, bx (load-form encoding)
C0301:
shr dx, 1
C0303:
shr dx, 1
C0305:
shr dx, 1
C0307:
shr dx, 1
C0309:
cmp byte es:[0x1fc], 0
C030f:
jne short C034e
C0311:
mov cx, word [2]
C0315:
mov ax, es
C0317:
db 0x2b,0xc8 ; sub cx, ax (load-form encoding)
C0319:
db 0x3b,0xd1 ; cmp dx, cx (load-form encoding)
C031b:
jb short C0328
C031d:
mov bx, 1
C0320:
mov ax, 0x2bd
C0323:
mov dx, cs
C0325:
jmp near C0443
C0328:
mov ax, es
C032a:
db 0x8b,0xda ; mov bx, dx (load-form encoding)
C032c:
shl bx, 1
C032e:
shl bx, 1
C0330:
shl bx, 1
C0332:
shl bx, 1
C0334:
jne short C0339
C0336:
mov bx, 0xfffe
C0339:
mov word es:[0x1f6], bx
C033e:
db 0x8b,0xda ; mov bx, dx (load-form encoding)
C0340:
db 0x3,0xd8 ; add bx, ax (load-form encoding)
C0342:
mov ax, word es:[0x1f8]
C0346:
mov es, ax
C0348:
db 0x2b,0xd8 ; sub bx, ax (load-form encoding)
C034a:
mov ah, 0x4a
C034c:
int 0x21
C034e:
mov di, ds
C0350:
mov es, di
C0352:
mov di, 0x81
C0355:
mov cl, byte [di - 1]
C0358:
mov ch, 0
C035a:
cld
C035b:
mov al, 0x20
C035d:
repe scasb
C035f:
lea si, [di - 1]
C0362:
mov dx, 0x249
mz_0363 equ $-2
C0365:
mov es, dx
C0367:
mov di, word es:[0x1fe]
C036c:
mov word es:[0x218], di
C0371:
mov word es:[0x21a], es
C0376:
je short C037b
C0378:
inc cx
C0379:
rep movsb
C037b:
db 0x2a,0xc0 ; sub al, al (load-form encoding)
C037d:
stosb
C037e:
mov al, 0
C0380:
stosb
C0381:
dec di
C0382:
mov ah, 0x30
C0384:
int 0x21
C0386:
mov byte es:[0x1fa], al
C038a:
mov byte es:[0x1fb], ah
C038f:
db 0x8b,0xcf ; mov cx, di (load-form encoding)
C0391:
cmp al, 3
C0393:
jb short C03c4
C0395:
mov ds, word [0x2c]
C0399:
db 0x2b,0xf6 ; sub si, si (load-form encoding)
C039b:
db 0x33,0xed ; xor bp, bp (load-form encoding)
C039d:
mov ax, word [si]
C039f:
or ax, 0x2020
C03a2:
cmp ax, strict word 0x6f6e
C03a5:
jne short C03b0
C03a7:
mov ax, word [si + 2]
C03aa:
cmp ax, strict word 0x3738
C03ad:
jne short C03b0
C03af:
inc bp
C03b0:
cmp byte [si], 0
C03b3:
lodsb
C03b4:
jne short C03b0
C03b6:
cmp byte [si], 0
C03b9:
jne short C039d
C03bb:
lodsb
C03bc:
inc si
C03bd:
inc si
C03be:
cmp byte [si], 0
C03c1:
movsb
C03c2:
jne short C03be
C03c4:
db 0x8b,0xf1 ; mov si, cx (load-form encoding)
C03c6:
mov word es:[0x21c], si
C03cb:
mov word es:[0x21e], es
C03d0:
mov ax, word es:[0x1f8]
C03d4:
mov es, ax
C03d6:
db 0x8b,0xdc ; mov bx, sp (load-form encoding)
C03d8:
mov dx, 0x249
mz_03d9 equ $-2
C03db:
mov ds, dx
C03dd:
mov es, dx
C03df:
mov word [0x206], bp
C03e3:
mov word [0x1fe], di
C03e7:
mov cx, 0x41c
C03ea:
mov di, 0x3c2
C03ed:
db 0x2b,0xcf ; sub cx, di (load-form encoding)
C03ef:
mov al, 0
C03f1:
rep stosb
C03f3:
cmp word [0x208], 0
C03f8:
jne short C0412
C03fa:
mov ax, 0x47e
C03fd:
mov word [0x208], ax
C0400:
mov word [0x20a], cs
C0404:
mov word [0x20c], ax
C0407:
mov word [0x20e], cs
C040b:
mov word [0x210], ax
C040e:
mov word [0x212], cs
C0412:
db 0x33,0xed ; xor bp, bp (load-form encoding)
C0414:
mov ax, 0x47d
C0417:
mov word [0x214], ax
C041a:
mov word [0x216], cs
C041e:
call C0855
C0421:
call C07d0
C0424:
push ax
C0425:
mov dx, 0x249
mz_0426 equ $-2
C0428:
mov ds, dx
C042a:
cld
C042b:
lea di, [0]
C042f:
mov es, dx
C0431:
mov cx, 0x10
C0434:
mov ax, 0x101
C0437:
repe scasw
C0439:
pop ax
C043a:
je short C046c
C043c:
db 0x8b,0xd8 ; mov bx, ax (load-form encoding)
C043e:
mov ax, 0x29c
C0441:
mov dx, cs
C0443:
mov sp, 0x49c
C0446:
push bx
C0447:
push ax
C0448:
push dx
C0449:
mov dx, 0
mz_044a equ $-2
C044c:
mov ds, dx
C044e:
mov dx, 0x2d1
C0451:
mov ax, 0x3d01
C0454:
int 0x21
C0456:
db 0x8b,0xd8 ; mov bx, ax (load-form encoding)
C0458:
pop ds
C0459:
pop dx
C045a:
db 0x8b,0xf2 ; mov si, dx (load-form encoding)
C045c:
cld
C045d:
lodsb
C045e:
cmp al, 0
C0460:
jne short C045d
C0462:
db 0x8b,0xce ; mov cx, si (load-form encoding)
C0464:
db 0x2b,0xca ; sub cx, dx (load-form encoding)
C0466:
dec cx
C0467:
mov ah, 0x40
C0469:
int 0x21
C046b:
pop ax
C046c:
push ax
C046d:
call C0870
C0470:
pop ax
C0471:
mov ah, 0x4c
C0473:
int 0x21
C0475:
push ax
C0476:
mov ax, 0x249
mz_0477 equ $-2
C0479:
mov ds, ax
C047b:
pop ax
C047c:
ret
C047d:
retf
C047e:
retf
C047f:
times 1 db 0
C0480:
push bx
C0481:
push cx
C0482:
mov bx, dx
C0484:
mov dx, ax
C0486:
mov ax, 0x4300
C0489:
int 0x21
C048b:
jb short C049b
C048d:
test bl, 2
C0490:
je short C049b
C0492:
test cl, 1
C0495:
je short C049b
C0497:
mov ax, 0x600
C049a:
stc
C049b:
sbb dx, dx
C049d:
call C0a01
C04a0:
pop cx
C04a1:
pop bx
C04a2:
ret
C04a3:
push bx
C04a4:
push cx
C04a5:
push si
C04a6:
push di
C04a7:
push es
C04a8:
push bp
C04a9:
mov bp, sp
C04ab:
sub sp, 0x46
C04ae:
mov bx, ax
C04b0:
mov word [bp - 2], dx
C04b3:
lea si, [bp - 0x43]
C04b6:
xor dl, dl
C04b8:
mov ah, 0x47
C04ba:
int 0x21
C04bc:
sbb dx, dx
C04be:
test dx, dx
C04c0:
jge short C04cf
C04c2:
call C01cf
C04c5:
mov bx, ax
C04c7:
mov word [bx], 1
C04cb:
xor ax, ax
C04cd:
jmp short C051c
C04cf:
mov ah, 0x19
C04d1:
int 0x21
C04d3:
add al, 0x41
C04d5:
mov byte [bp - 0x46], al
C04d8:
mov byte [bp - 0x45], 0x3a
C04dc:
mov byte [bp - 0x44], 0x5c
C04e0:
lea di, [bp - 0x46]
C04e3:
mov ax, ds
C04e5:
mov es, ax
C04e7:
mov cx, 0xffff
C04ea:
xor ax, ax
C04ec:
repne scasb
C04ee:
not cx
C04f0:
dec cx
C04f1:
mov dx, cx
C04f3:
inc dx
C04f4:
test bx, bx
C04f6:
jne short C0511
C04f8:
mov ax, dx
C04fa:
call C0a69
C04fd:
mov bx, ax
C04ff:
test ax, ax
C0501:
jne short C050e
C0503:
call C01cf
C0506:
mov bx, ax
C0508:
mov word [bx], 5
C050c:
jmp short C04cb
C050e:
mov word [bp - 2], dx
C0511:
mov ax, bx
C0513:
lea dx, [bp - 0x46]
C0516:
mov bx, word [bp - 2]
C0519:
call C0ac6
C051c:
mov sp, bp
C051e:
pop bp
C051f:
pop es
C0520:
pop di
C0521:
pop si
C0522:
pop cx
C0523:
pop bx
C0524:
ret
C0525:
push cx
C0526:
push di
C0527:
push es
C0528:
mov di, ax
C052a:
mov ax, ds
C052c:
mov es, ax
C052e:
mov cx, 0xffff
C0531:
xor ax, ax
C0533:
repne scasb
C0535:
not cx
C0537:
dec cx
C0538:
mov ax, cx
C053a:
pop es
C053b:
pop di
C053c:
pop cx
C053d:
ret
C053e:
push si
C053f:
push di
C0540:
push es
C0541:
mov di, ax
C0543:
mov si, dx
C0545:
mov ax, ds
C0547:
mov es, ax
C0549:
push di
C054a:
lodsw
C054b:
test al, al
C054d:
je short C055f
C054f:
stosw
C0550:
test ah, ah
C0552:
je short C0560
C0554:
lodsw
C0555:
test al, al
C0557:
je short C055f
C0559:
stosw
C055a:
test ah, ah
C055c:
jne short C054a
C055e:
db 0xa8 ; TEST opcode overlaps the following instruction entry
C055f:
stosb
C0560:
pop di
C0561:
mov ax, di
C0563:
pop es
C0564:
pop di
C0565:
pop si
C0566:
ret
C0567:
push bx
C0568:
push cx
C0569:
push dx
C056a:
push si
C056b:
push di
C056c:
push es
C056d:
push bp
C056e:
mov bp, sp
C0570:
push ax
C0571:
mov si, word [0x220]
C0575:
test si, si
C0577:
je short C05b8
C0579:
test ax, ax
C057b:
je short C05b8
C057d:
mov di, ax
C057f:
mov ax, ds
C0581:
mov es, ax
C0583:
mov cx, 0xffff
C0586:
xor ax, ax
C0588:
repne scasb
C058a:
not cx
C058c:
dec cx
C058d:
mov di, cx
C058f:
jmp short C05b2
C0591:
mov ax, cx
C0593:
mov dx, word [bp - 2]
C0596:
mov bx, di
C0598:
call C0aef
C059b:
test ax, ax
C059d:
jne short C05af
C059f:
mov bx, cx
C05a1:
add bx, di
C05a3:
cmp byte [bx], 0x3d
C05a6:
jne short C05af
C05a8:
lea ax, [di + 1]
C05ab:
add ax, cx
C05ad:
jmp short C05ba
C05af:
add si, 2
C05b2:
mov cx, word [si]
C05b4:
test cx, cx
C05b6:
jne short C0591
C05b8:
xor ax, ax
C05ba:
mov sp, bp
C05bc:
pop bp
C05bd:
pop es
C05be:
pop di
C05bf:
pop si
C05c0:
pop dx
C05c1:
pop cx
C05c2:
pop bx
C05c3:
ret
C05c4:
push cx
C05c5:
push si
C05c6:
push di
C05c7:
push es
C05c8:
mov di, ax
C05ca:
mov si, dx
C05cc:
push di
C05cd:
mov ax, ds
C05cf:
mov es, ax
C05d1:
mov cx, 0xffff
C05d4:
xor ax, ax
C05d6:
repne scasb
C05d8:
dec di
C05d9:
lodsw
C05da:
test al, al
C05dc:
je short C05ee
C05de:
stosw
C05df:
test ah, ah
C05e1:
je short C05ef
C05e3:
lodsw
C05e4:
test al, al
C05e6:
je short C05ee
C05e8:
stosw
C05e9:
test ah, ah
C05eb:
jne short C05d9
C05ed:
db 0xa8 ; TEST opcode overlaps the following instruction entry
C05ee:
stosb
C05ef:
pop di
C05f0:
mov ax, di
C05f2:
pop es
C05f3:
pop di
C05f4:
pop si
C05f5:
pop cx
C05f6:
ret
C05f7:
push cx
C05f8:
push si
C05f9:
push di
C05fa:
push bp
C05fb:
mov bp, sp
C05fd:
sub sp, strict word 0x9c
C0601:
sub bp, strict word 0x80
C0605:
mov si, ax
C0607:
mov word [bp + 0x78], dx
C060a:
mov cx, bx
C060c:
call C0bfd
C060f:
mov di, ax
C0611:
mov dx, ax
C0613:
cmp ax, strict word 0xffff
C0616:
jne short C0643
C0618:
call C01cf
C061b:
mov bx, ax
C061d:
cmp word [bx], 1
C0620:
jne short C0643
C0622:
cmp byte [si], 0x5c
C0625:
je short C0643
C0627:
cmp byte [si], 0
C062a:
je short C0643
C062c:
cmp byte [si + 1], 0x3a
C0630:
je short C0643
C0632:
mov ax, 0x196
C0635:
call C0567
C0638:
mov bx, ax
C063a:
test ax, ax
C063c:
jne short C0646
C063e:
mov ax, di
C0640:
jmp near C06e2
C0643:
jmp near C06e0
C0646:
mov ax, si
C0648:
call C0525
C064b:
inc ax
C064c:
mov word [bp + 0x7a], ax
C064f:
mov ax, 0x93
C0652:
sub ax, word [bp + 0x7a]
C0655:
mov word [bp + 0x7e], ax
C0658:
cmp byte [bx], 0
C065b:
je short C0643
C065d:
mov ax, bx
C065f:
mov dx, 0x3b
C0662:
call C0ffa
C0665:
mov di, ax
C0667:
test ax, ax
C0669:
jne short C0674
C066b:
mov ax, bx
C066d:
call C0525
C0670:
mov di, bx
C0672:
add di, ax
C0674:
mov ax, di
C0676:
sub ax, bx
C0678:
mov word [bp + 0x7c], ax
C067b:
cmp ax, word [bp + 0x7e]
C067e:
jbe short C0694
C0680:
call C01cf
C0683:
mov bx, ax
C0685:
mov word [bx], 2
C0689:
mov word [0x414], 0xa
C068f:
mov ax, 0xffff
C0692:
jmp short C06e2
C0694:
lea ax, [bp - 0x1c]
C0697:
mov dx, bx
C0699:
mov bx, word [bp + 0x7c]
C069c:
call C1028
C069f:
lea bx, [bp - 0x1c]
C06a2:
add bx, word [bp + 0x7c]
C06a5:
cmp byte [bx - 1], 0x5c
C06a9:
je short C06af
C06ab:
mov byte [bx], 0x5c
C06ae:
inc bx
C06af:
mov ax, bx
C06b1:
mov dx, si
C06b3:
mov bx, word [bp + 0x7a]
C06b6:
call C1028
C06b9:
lea ax, [bp - 0x1c]
C06bc:
mov dx, word [bp + 0x78]
C06bf:
mov bx, cx
C06c1:
call C0bfd
C06c4:
mov dx, ax
C06c6:
cmp ax, strict word 0xffff
C06c9:
jne short C06e0
C06cb:
call C01cf
C06ce:
mov bx, ax
C06d0:
cmp word [bx], 1
C06d3:
jne short C06e0
C06d5:
cmp byte [di], 0x3b
C06d8:
jne short C06e0
C06da:
lea bx, [di + 1]
C06dd:
jmp near C0658
C06e0:
mov ax, dx
C06e2:
add bp, strict word 0x80
C06e6:
mov sp, bp
C06e8:
pop bp
C06e9:
pop di
C06ea:
pop si
C06eb:
pop cx
C06ec:
ret
C06ed:
push bx
C06ee:
push cx
C06ef:
push si
C06f0:
push di
C06f1:
mov si, ax
C06f3:
mov bx, dx
C06f5:
cmp word [bx + 4], 0
C06f9:
jne short C0700
C06fb:
mov ax, bx
C06fd:
call C1047
C0700:
xor di, di
C0702:
test byte [bx + 7], 4
C0706:
je short C0713
C0708:
mov di, 1
C070b:
and byte [bx + 7], 0xfb
C070f:
or byte [bx + 7], 2
C0713:
xor cx, cx
C0715:
mov al, byte [si]
C0717:
xor ah, ah
C0719:
inc si
C071a:
test ax, ax
C071c:
je short C072b
C071e:
mov dx, bx
C0720:
call C0749
C0723:
cmp ax, strict word 0xffff
C0726:
jne short C0715
C0728:
mov cx, 0xffff
C072b:
test di, di
C072d:
je short C0742
C072f:
and byte [bx + 7], 0xfd
C0733:
or byte [bx + 7], 4
C0737:
test cx, cx
C0739:
jne short C0742
C073b:
mov ax, bx
C073d:
call C10ac
C0740:
mov cx, ax
C0742:
mov ax, cx
C0744:
pop di
C0745:
pop si
C0746:
pop cx
C0747:
pop bx
C0748:
ret
C0749:
push bx
C074a:
push cx
C074b:
push si
C074c:
push di
C074d:
mov cx, ax
C074f:
mov bx, dx
C0751:
test byte [bx + 6], 2
C0755:
jne short C0769
C0757:
call C01cf
C075a:
mov si, ax
C075c:
mov word [si], 4
C0760:
or byte [bx + 6], 0x20
C0764:
mov ax, 0xffff
C0767:
jmp short C07cb
C0769:
cmp word [bx + 4], 0
C076d:
jne short C0774
C076f:
mov ax, bx
C0771:
call C1047
C0774:
mov si, 0x400
C0777:
cmp cx, 0xa
C077a:
jne short C07a4
C077c:
mov si, 0x600
C077f:
test byte [bx + 6], 0x40
C0783:
jne short C07a4
C0785:
or byte [bx + 7], 0x10
C0789:
mov di, word [bx]
C078b:
inc word [bx]
C078d:
mov byte [di], 0xd
C0790:
inc word [bx + 2]
C0793:
mov ax, word [bx + 2]
C0796:
cmp ax, word [bx + 0xa]
C0799:
jne short C07a4
C079b:
mov ax, bx
C079d:
call C10ac
C07a0:
test ax, ax
C07a2:
jne short C0764
C07a4:
or byte [bx + 7], 0x10
C07a8:
mov di, word [bx]
C07aa:
inc word [bx]
C07ac:
mov byte [di], cl
C07ae:
inc word [bx + 2]
C07b1:
test word [bx + 6], si
C07b4:
jne short C07be
C07b6:
mov ax, word [bx + 2]
C07b9:
cmp ax, word [bx + 0xa]
C07bc:
jne short C07c7
C07be:
mov ax, bx
C07c0:
call C10ac
C07c3:
test ax, ax
C07c5:
jne short C0764
C07c7:
mov al, cl
C07c9:
xor ah, ah
C07cb:
pop di
C07cc:
pop si
C07cd:
pop cx
C07ce:
pop bx
C07cf:
ret
C07d0:
push dx
C07d1:
call C07e7
C07d4:
mov word [0x36e], 0x2000
C07da:
mov dx, word [0x416]
C07de:
mov ax, word [0x418]
C07e1:
call C0055
C07e4:
jmp near C01f1
C07e7:
push bx
C07e8:
push dx
C07e9:
xor dx, dx
C07eb:
xor bx, bx
C07ed:
mov ax, dx
C07ef:
call C1159
C07f2:
test ax, ax
C07f4:
je short C07fb
C07f6:
or byte [bx + 0x373], 0x20
C07fb:
add bx, 2
C07fe:
inc dx
C07ff:
cmp dx, 5
C0802:
jl short C07ed
C0804:
pop dx
C0805:
pop bx
C0806:
ret
C0807:
times 1 db 0
C0808:
push ds
C0809:
push bx
C080a:
call C0475
C080d:
db 0x8b,0xdf ; mov bx, di (load-form encoding)
C080f:
push si
C0810:
db 0x8a,0xc2 ; mov al, dl (load-form encoding)
C0812:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C0814:
jae short C0829
C0816:
cmp byte [si], 2
C0819:
je short C0824
C081b:
call cx
C081d:
ja short C0824
C081f:
db 0x8b,0xde ; mov bx, si (load-form encoding)
C0821:
mov al, byte [si + 1]
C0824:
add si, 6
C0827:
jmp short C0812
C0829:
pop si
C082a:
db 0x3b,0xdf ; cmp bx, di (load-form encoding)
C082c:
je short C084e
C082e:
mov ax, word [bx + 2]
C0831:
push ds
C0832:
cmp byte [bx], 1
C0835:
jne short C0841
C0837:
or ax, word [bx + 4]
C083a:
je short C083f
C083c:
call far [bx + 2]
C083f:
jmp short C0848
C0841:
db 0xb,0xc0 ; or ax, ax (load-form encoding)
C0843:
je short C0848
C0845:
call word [bx + 2]
C0848:
pop ds
C0849:
mov byte [bx], 2
C084c:
jmp short C080d
C084e:
pop bx
C084f:
pop ds
C0850:
ret
C0851:
cmp byte [si + 1], al
C0854:
ret
C0855:
push di
C0856:
push si
C0857:
push dx
C0858:
push cx
C0859:
mov si, 0x3aa
C085c:
mov di, 0x3c2
C085f:
mov cx, 0x851
C0862:
mov dl, 0xff
C0864:
call C0808
C0867:
pop cx
C0868:
pop dx
C0869:
pop si
C086a:
pop di
C086b:
ret
C086c:
cmp al, byte [si + 1]
C086f:
ret
C0870:
push di
C0871:
push si
C0872:
push dx
C0873:
push cx
C0874:
mov si, 0x3c2
C0877:
mov di, 0x3c2
C087a:
mov cx, 0x86c
C087d:
mov dl, 0
C087f:
call C0808
C0882:
pop cx
C0883:
pop dx
C0884:
pop si
C0885:
pop di
C0886:
ret
C0887:
call C0855
C088a:
retf
C088b:
call C0870
C088e:
retf
C088f:
times 1 db 0
C0890:
ret
C0891:
push bp
C0892:
mov bp, sp
C0894:
push bx
C0895:
push cx
C0896:
push dx
C0897:
push si
C0898:
push di
C0899:
push es
C089a:
push ax
C089b:
push ax
C089c:
mov ax, word [0x218]
C089f:
xor dx, dx
C08a1:
lea bx, [bp - 0x10]
C08a4:
call C0928
C08a7:
inc ax
C08a8:
mov word [bp - 0xe], ax
C08ab:
mov cx, word [bp - 0x10]
C08ae:
sub cx, word [0x218]
C08b2:
inc cx
C08b3:
shl ax, 1
C08b5:
add ax, strict word 2
C08b8:
add ax, cx
C08ba:
call C0a69
C08bd:
mov dx, ax
C08bf:
test ax, ax
C08c1:
je short C0909
C08c3:
add ax, cx
C08c5:
mov word [0x1f2], ax
C08c8:
mov si, word [0x218]
C08cc:
mov di, dx
C08ce:
push di
C08cf:
mov ax, ds
C08d1:
mov es, ax
C08d3:
shr cx, 1
C08d5:
repne movsw
C08d7:
adc cx, cx
C08d9:
repne movsb
C08db:
pop di
C08dc:
mov bx, word [0x1f2]
C08e0:
mov ax, word [0x21c]
C08e3:
mov word [bx], ax
C08e5:
mov cx, word [0x1f2]
C08e9:
add cx, 2
C08ec:
mov ax, dx
C08ee:
mov dx, cx
C08f0:
lea bx, [bp - 0x10]
C08f3:
call C0928
C08f6:
mov bx, word [bp - 0xe]
C08f9:
shl bx, 1
C08fb:
mov ax, word [0x1f2]
C08fe:
add bx, ax
C0900:
mov word [bx], 0
C0904:
mov ax, word [bp - 0xe]
C0907:
jmp short C090e
C0909:
xor ax, ax
C090b:
mov word [0x1f2], ax
C090e:
mov word [0x1f0], ax
C0911:
mov ax, word [bp - 0xe]
C0914:
mov word [0x418], ax
C0917:
mov ax, word [0x1f2]
C091a:
mov word [0x416], ax
C091d:
lea sp, [bp - 0xc]
C0920:
pop es
C0921:
pop di
C0922:
pop si
C0923:
pop dx
C0924:
pop cx
C0925:
pop bx
C0926:
pop bp
C0927:
ret
C0928:
push cx
C0929:
push si
C092a:
push di
C092b:
push bp
C092c:
mov bp, sp
C092e:
sub sp, 8
C0931:
mov si, ax
C0933:
mov word [bp - 8], bx
C0936:
mov word [bp - 4], 0
C093b:
jmp near C09da
C093e:
cmp byte [si], 0
C0941:
je short C097a
C0943:
cmp byte [si], 0x22
C0946:
jne short C097d
C0948:
inc si
C0949:
mov word [bp - 6], si
C094c:
mov bx, si
C094e:
cmp byte [si], 0x22
C0951:
je short C09ad
C0953:
cmp byte [si], 0
C0956:
je short C09ad
C0958:
cmp byte [si], 0x5c
C095b:
jne short C096a
C095d:
cmp byte [si + 1], 0x22
C0961:
je short C0969
C0963:
cmp byte [si + 1], 0x5c
C0967:
jne short C096a
C0969:
inc si
C096a:
lea ax, [si + 1]
C096d:
test dx, dx
C096f:
je short C0976
C0971:
mov cl, byte [si]
C0973:
mov byte [bx], cl
C0975:
inc bx
C0976:
mov si, ax
C0978:
jmp short C094e
C097a:
jmp near C09f2
C097d:
mov word [bp - 6], si
C0980:
mov bx, si
C0982:
cmp byte [si], 0
C0985:
je short C09ad
C0987:
cmp byte [si], 0x20
C098a:
je short C09ad
C098c:
cmp byte [si], 9
C098f:
je short C09ad
C0991:
cmp byte [si], 0x5c
C0994:
jne short C099d
C0996:
cmp byte [si + 1], 0x22
C099a:
jne short C099d
C099c:
inc si
C099d:
lea ax, [si + 1]
C09a0:
test dx, dx
C09a2:
je short C09a9
C09a4:
mov cl, byte [si]
C09a6:
mov byte [bx], cl
C09a8:
inc bx
C09a9:
mov si, ax
C09ab:
jmp short C0982
C09ad:
mov ax, si
C09af:
inc ax
C09b0:
mov word [bp - 2], ax
C09b3:
mov ax, word [bp - 4]
C09b6:
inc ax
C09b7:
test dx, dx
C09b9:
je short C09ea
C09bb:
mov di, word [bp - 4]
C09be:
shl di, 1
C09c0:
add di, dx
C09c2:
mov cx, word [bp - 6]
C09c5:
mov word [di], cx
C09c7:
mov word [bp - 4], ax
C09ca:
cmp byte [si], 0
C09cd:
jne short C09d4
C09cf:
mov byte [bx], 0
C09d2:
jmp short C09f2
C09d4:
mov byte [bx], 0
C09d7:
mov si, word [bp - 2]
C09da:
cmp byte [si], 0x20
C09dd:
je short C09e7
C09df:
cmp byte [si], 9
C09e2:
je short C09e7
C09e4:
jmp near C093e
C09e7:
inc si
C09e8:
jmp short C09da
C09ea:
mov word [bp - 4], ax
C09ed:
cmp byte [si], 0
C09f0:
jne short C09d7
C09f2:
mov bx, word [bp - 8]
C09f5:
mov word [bx], si
C09f7:
mov ax, word [bp - 4]
C09fa:
mov sp, bp
C09fc:
pop bp
C09fd:
pop di
C09fe:
pop si
C09ff:
pop cx
C0a00:
ret
C0a01:
test dx, dx
C0a03:
jne short C0a08
C0a05:
xor ax, ax
C0a07:
ret
C0a08:
test dx, dx
C0a0a:
jne short C0a1c
C0a0c:
ret
C0a0d:
push bx
C0a0e:
call C01cf
C0a11:
mov bx, ax
C0a13:
mov word [bx], 9
C0a17:
mov ax, 0xffff
C0a1a:
pop bx
C0a1b:
ret
C0a1c:
push bx
C0a1d:
push dx
C0a1e:
mov dl, al
C0a20:
mov bl, al
C0a22:
xor bh, bh
C0a24:
mov word [0x414], bx
C0a28:
cmp ax, strict word 0x100
C0a2b:
jae short C0a56
C0a2d:
cmp byte [0x1fa], 3
C0a32:
jb short C0a44
C0a34:
cmp dl, 0x22
C0a37:
jb short C0a3d
C0a39:
mov dl, 0x13
C0a3b:
jmp short C0a44
C0a3d:
cmp dl, 0x20
C0a40:
jb short C0a44
C0a42:
mov dl, 5
C0a44:
cmp dl, 0x13
C0a47:
jbe short C0a4b
C0a49:
mov dl, 0x13
C0a4b:
mov bl, dl
C0a4d:
xor bh, bh
C0a4f:
mov al, byte [bx + 0x340]
C0a53:
cbw
C0a54:
jmp short C0a5a
C0a56:
mov al, ah
C0a58:
xor ah, ah
C0a5a:
mov dx, ax
C0a5c:
call C01cf
C0a5f:
mov bx, ax
C0a61:
mov word [bx], dx
C0a63:
mov ax, 0xffff
C0a66:
pop dx
C0a67:
pop bx
C0a68:
ret
C0a69:
push bx
C0a6a:
push cx
C0a6b:
push dx
C0a6c:
push si
C0a6d:
push bp
C0a6e:
mov bp, sp
C0a70:
sub sp, 2
C0a73:
mov cx, ax
C0a75:
test ax, ax
C0a77:
jne short C0a7d
C0a79:
xor ax, ax
C0a7b:
jmp short C0abe
C0a7d:
mov byte [bp - 2], 0
C0a81:
mov si, ds
C0a83:
mov bx, 0x358
C0a86:
mov ax, cx
C0a88:
mov dx, si
C0a8a:
call C1176
C0a8d:
mov bx, ax
C0a8f:
test ax, ax
C0a91:
jne short C0ab7
C0a93:
cmp byte [bp - 2], 0
C0a97:
jne short C0aa2
C0a99:
mov ax, cx
C0a9b:
call C1344
C0a9e:
test ax, ax
C0aa0:
jne short C0ab1
C0aa2:
mov ax, cx
C0aa4:
call C1478
C0aa7:
test ax, ax
C0aa9:
je short C0ab7
C0aab:
mov byte [bp - 2], 0
C0aaf:
jmp short C0a83
C0ab1:
mov byte [bp - 2], 1
C0ab5:
jmp short C0a83
C0ab7:
mov byte [0x41a], 0
C0abc:
mov ax, bx
C0abe:
mov sp, bp
C0ac0:
pop bp
C0ac1:
pop si
C0ac2:
pop dx
C0ac3:
pop cx
C0ac4:
pop bx
C0ac5:
ret
C0ac6:
push cx
C0ac7:
push si
C0ac8:
push di
C0ac9:
push es
C0aca:
mov si, dx
C0acc:
test bx, bx
C0ace:
je short C0aea
C0ad0:
mov dx, ds
C0ad2:
mov di, ax
C0ad4:
mov es, dx
C0ad6:
mov cx, bx
C0ad8:
push di
C0ad9:
lodsb
C0ada:
stosb
C0adb:
test al, al
C0add:
loopne C0ad9
C0adf:
xor ax, ax
C0ae1:
shr cx, 1
C0ae3:
rep stosw
C0ae5:
adc cx, cx
C0ae7:
rep stosb
C0ae9:
pop ax
C0aea:
pop es
C0aeb:
pop di
C0aec:
pop si
C0aed:
pop cx
C0aee:
ret
C0aef:
push si
C0af0:
push di
C0af1:
mov di, ax
C0af3:
mov si, dx
C0af5:
test bx, bx
C0af7:
jne short C0afd
C0af9:
xor ax, ax
C0afb:
jmp short C0b33
C0afd:
mov al, byte [di]
C0aff:
cmp al, 0x41
C0b01:
jb short C0b09
C0b03:
cmp al, 0x5a
C0b05:
ja short C0b09
C0b07:
add al, 0x20
C0b09:
mov ah, byte [si]
C0b0b:
cmp ah, 0x41
C0b0e:
jb short C0b18
C0b10:
cmp ah, 0x5a
C0b13:
ja short C0b18
C0b15:
add ah, 0x20
C0b18:
cmp al, ah
C0b1a:
je short C0b2a
C0b1c:
mov bl, al
C0b1e:
xor bh, bh
C0b20:
mov al, ah
C0b22:
xor ah, ah
C0b24:
sub bx, ax
C0b26:
mov ax, bx
C0b28:
jmp short C0b33
C0b2a:
test al, al
C0b2c:
je short C0af9
C0b2e:
dec bx
C0b2f:
inc si
C0b30:
inc di
C0b31:
jmp short C0af5
C0b33:
pop di
C0b34:
pop si
C0b35:
ret
C0b36:
push bx
C0b37:
push cx
C0b38:
push dx
C0b39:
push si
C0b3a:
push di
C0b3b:
push es
C0b3c:
push bp
C0b3d:
mov bp, sp
C0b3f:
push ax
C0b40:
cmp word [0x220], 0
C0b45:
jne short C0b74
C0b47:
mov es, word [0x1f8]
C0b4b:
mov bx, 0x2c
C0b4e:
mov ax, word es:[bx]
C0b51:
xor di, di
C0b53:
mov word [bp - 2], ax
C0b56:
xor dx, dx
C0b58:
xor bx, bx
C0b5a:
mov es, ax
C0b5c:
cmp byte es:[bx], 0
C0b60:
je short C0b77
C0b62:
lea si, [bx + 1]
C0b65:
cmp byte es:[bx], 0
C0b69:
je short C0b6f
C0b6b:
mov bx, si
C0b6d:
jmp short C0b62
C0b6f:
mov bx, si
C0b71:
inc dx
C0b72:
jmp short C0b5c
C0b74:
jmp near C0bf3
C0b77:
mov ax, bx
C0b79:
sub ax, di
C0b7b:
call C0a69
C0b7e:
mov bx, ax
C0b80:
mov si, ax
C0b82:
test ax, ax
C0b84:
je short C0bf3
C0b86:
mov ax, dx
C0b88:
shl ax, 1
C0b8a:
add ax, strict word 2
C0b8d:
add ax, dx
C0b8f:
call C0a69
C0b92:
test ax, ax
C0b94:
je short C0bee
C0b96:
mov word [0x220], ax
C0b99:
xor cx, cx
C0b9b:
mov bx, di
C0b9d:
mov es, word [bp - 2]
C0ba0:
xor dx, dx
C0ba2:
mov di, word [0x220]
C0ba6:
add di, dx
C0ba8:
mov word [di], si
C0baa:
mov al, byte es:[bx]
C0bad:
mov byte [si], al
C0baf:
inc si
C0bb0:
inc bx
C0bb1:
test al, al
C0bb3:
jne short C0baa
C0bb5:
add dx, 2
C0bb8:
inc cx
C0bb9:
cmp byte es:[bx], 0
C0bbd:
jne short C0ba2
C0bbf:
mov ax, cx
C0bc1:
shl ax, 1
C0bc3:
mov bx, word [0x220]
C0bc7:
add bx, ax
C0bc9:
mov word [bx], 0
C0bcd:
mov dx, word [0x220]
C0bd1:
add ax, strict word 2
C0bd4:
add dx, ax
C0bd6:
mov word [0x222], dx
C0bda:
mov di, dx
C0bdc:
xor al, al
C0bde:
push di
C0bdf:
push ds
C0be0:
pop es
C0be1:
mov ah, al
C0be3:
shr cx, 1
C0be5:
repne stosw
C0be7:
adc cx, cx
C0be9:
repne stosb
C0beb:
pop di
C0bec:
jmp short C0bf3
C0bee:
mov ax, bx
C0bf0:
call C147b
C0bf3:
mov sp, bp
C0bf5:
pop bp
C0bf6:
pop es
C0bf7:
pop di
C0bf8:
pop si
C0bf9:
pop dx
C0bfa:
pop cx
C0bfb:
pop bx
C0bfc:
ret
C0bfd:
push ax
C0bfe:
mov ax, 0x116
C0c01:
call C1493
C0c04:
pop ax
C0c05:
push cx
C0c06:
push si
C0c07:
push di
C0c08:
push es
C0c09:
push bp
C0c0a:
mov bp, sp
C0c0c:
sub sp, strict word 0xfa
C0c10:
push ax
C0c11:
sub bp, strict word 0x80
C0c15:
mov di, dx
C0c17:
mov word [bp + 0x7e], bx
C0c1a:
lea ax, [bp + 6]
C0c1d:
mov dx, word [bp - 0x7c]
C0c20:
mov bx, 0x4b
C0c23:
call C0ac6
C0c26:
lea ax, [bp + 6]
C0c29:
mov dx, 0x5c
C0c2c:
call C14c7
C0c2f:
mov dx, 0x2e
C0c32:
test ax, ax
C0c34:
jne short C0c39
C0c36:
lea ax, [bp + 6]
C0c39:
call C0ffa
C0c3c:
test ax, ax
C0c3e:
jne short C0c70
C0c40:
lea ax, [bp + 6]
C0c43:
mov dx, 0x19c
C0c46:
call C05c4
C0c49:
xor ax, ax
C0c4b:
push ax
C0c4c:
mov ax, 0x200
C0c4f:
push ax
C0c50:
lea ax, [bp + 6]
C0c53:
push ax
C0c54:
call C14f1
C0c57:
add sp, 6
C0c5a:
mov si, ax
C0c5c:
cmp ax, strict word 0xffff
C0c5f:
jne short C0c93
C0c61:
lea ax, [bp + 6]
C0c64:
mov dx, 0x2e
C0c67:
call C14c7
C0c6a:
mov dx, 0x1a1
C0c6d:
call C053e
C0c70:
xor ax, ax
C0c72:
push ax
C0c73:
mov ax, 0x200
C0c76:
push ax
C0c77:
lea ax, [bp + 6]
C0c7a:
push ax
C0c7b:
call C14f1
C0c7e:
mov dx, ax
C0c80:
add sp, 6
C0c83:
mov si, ax
C0c85:
call C01cf
C0c88:
mov bx, ax
C0c8a:
mov word [bx], 1
C0c8e:
cmp dx, -1
C0c91:
je short C0cb7
C0c93:
mov ax, si
C0c95:
lea dx, [bp + 0x56]
C0c98:
mov bx, 0x1c
C0c9b:
call C16fb
C0c9e:
cmp ax, strict word 0xffff
C0ca1:
jne short C0cba
C0ca3:
mov ax, si
C0ca5:
call C17cb
C0ca8:
call C01cf
C0cab:
mov si, ax
C0cad:
mov word [si], 3
C0cb1:
mov word [0x414], 0xb
C0cb7:
jmp near C0da2
C0cba:
cmp word [bp + 0x56], strict word 0x5a4d
C0cbf:
je short C0cc8
C0cc1:
cmp word [bp + 0x56], strict word 0x4d5a
C0cc6:
jne short C0ccd
C0cc8:
mov ax, 1
C0ccb:
jmp short C0ccf
C0ccd:
xor ax, ax
C0ccf:
mov word [bp + 0x7a], ax
C0cd2:
test ax, ax
C0cd4:
je short C0cf8
C0cd6:
mov cl, 5
C0cd8:
mov dx, word [bp + 0x5a]
C0cdb:
shl dx, cl
C0cdd:
mov ax, word [bp + 0x58]
C0ce0:
add ax, strict word 0xf
C0ce3:
mov cl, 4
C0ce5:
shr ax, cl
C0ce7:
mov cx, ax
C0ce9:
mov ax, dx
C0ceb:
sub ax, strict word 0x20
C0cee:
add ax, cx
C0cf0:
add ax, word [bp + 0x60]
C0cf3:
sub ax, word [bp + 0x5e]
C0cf6:
jmp short C0d18
C0cf8:
mov ax, si
C0cfa:
xor bx, bx
C0cfc:
xor cx, cx
C0cfe:
mov dx, 2
C0d01:
call C17fc
C0d04:
add ax, strict word 0x80
C0d07:
adc dx, 0
C0d0a:
add ax, strict word 0xf
C0d0d:
adc dx, 0
C0d10:
mov bx, 0x10
C0d13:
xor cx, cx
C0d15:
call C182c
C0d18:
mov word [bp + 0x76], ax
C0d1b:
mov ax, si
C0d1d:
call C17cb
C0d20:
lea ax, [bp + 6]
C0d23:
mov word [di], ax
C0d25:
mov ax, 1
C0d28:
push ax
C0d29:
lea ax, [bp + 0x72]
C0d2c:
push ax
C0d2d:
lea ax, [bp + 0x74]
C0d30:
push ax
C0d31:
mov ax, di
C0d33:
mov dx, word [bp + 0x7e]
C0d36:
lea bx, [bp + 0x78]
C0d39:
lea cx, [bp + 0x7c]
C0d3c:
call C191e
C0d3f:
mov si, ax
C0d41:
cmp ax, strict word 0xffff
C0d44:
je short C0da2
C0d46:
mov ax, word [bp - 0x7c]
C0d49:
call C0525
C0d4c:
mov dx, ax
C0d4e:
add dx, 0xf
C0d51:
mov cl, 4
C0d53:
shr dx, cl
C0d55:
mov ax, 0x10
C0d58:
add ax, word [0x39e]
C0d5c:
add ax, dx
C0d5e:
add word [bp + 0x76], ax
C0d61:
lea ax, [bp + 6]
C0d64:
mov dx, di
C0d66:
lea bx, [bp - 0x7a]
C0d69:
xor cx, cx
C0d6b:
call C1a46
C0d6e:
mov ax, word [bp + 0x76]
C0d71:
mov dx, word [bp + 0x74]
C0d74:
mov bx, si
C0d76:
call C0e79
C0d79:
test ax, ax
C0d7b:
je short C0d9c
C0d7d:
push word [bp + 0x6a]
C0d80:
push word [bp + 0x6c]
C0d83:
push word [bp + 0x66]
C0d86:
push word [bp + 0x64]
C0d89:
push word [bp + 0x7a]
C0d8c:
lea ax, [bp - 0x7a]
C0d8f:
push ax
C0d90:
lea ax, [bp + 6]
C0d93:
push ax
C0d94:
push cs
C0d95:
call C1bd7
C0d98:
nop
C0d99:
add sp, 0xe
C0d9c:
mov ax, word [bp + 0x78]
C0d9f:
call C147b
C0da2:
mov ax, 0xffff
C0da5:
add bp, strict word 0x80
C0da9:
mov sp, bp
C0dab:
pop bp
C0dac:
pop es
C0dad:
pop di
C0dae:
pop si
C0daf:
pop cx
C0db0:
ret
C0db1:
mov ax, 0x22
C0db4:
call C1493
C0db7:
push bx
C0db8:
push cx
C0db9:
push dx
C0dba:
push es
C0dbb:
push bp
C0dbc:
mov bp, sp
C0dbe:
sub sp, 0x16
C0dc1:
mov byte [bp - 0x15], 0x52
C0dc5:
mov ax, 0x21
C0dc8:
lea dx, [bp - 0x16]
C0dcb:
lea bx, [bp - 0x16]
C0dce:
lea cx, [bp - 8]
C0dd1:
call C1cdb
C0dd4:
mov bx, word [bp - 0x14]
C0dd7:
dec bx
C0dd8:
dec bx
C0dd9:
xor dx, dx
C0ddb:
mov ax, word [bp - 8]
C0dde:
add bx, dx
C0de0:
adc ax, dx
C0de2:
mov es, ax
C0de4:
mov ax, word es:[bx]
C0de7:
inc ax
C0de8:
mov sp, bp
C0dea:
pop bp
C0deb:
pop es
C0dec:
pop dx
C0ded:
pop cx
C0dee:
pop bx
C0def:
ret
C0df0:
push ax
C0df1:
mov ax, 8
C0df4:
call C1493
C0df7:
pop ax
C0df8:
push bx
C0df9:
push dx
C0dfa:
push es
C0dfb:
mov dx, ax
C0dfd:
mov es, ax
C0dff:
xor bx, bx
C0e01:
dec bx
C0e02:
mov ah, 0x4a
C0e04:
int 0x21
C0e06:
mov es, dx
C0e08:
mov ah, 0x4a
C0e0a:
int 0x21
C0e0c:
sbb bx, bx
C0e0e:
pop es
C0e0f:
pop dx
C0e10:
pop bx
C0e11:
ret
C0e12:
push ax
C0e13:
mov ax, 8
C0e16:
call C1493
C0e19:
pop ax
C0e1a:
push bx
C0e1b:
push cx
C0e1c:
push dx
C0e1d:
mov bx, ax
C0e1f:
mov ah, 0x48
C0e21:
int 0x21
C0e23:
sbb bx, bx
C0e25:
mov cx, ax
C0e27:
mov dx, ax
C0e29:
test bx, bx
C0e2b:
jge short C0e31
C0e2d:
xor ax, ax
C0e2f:
jmp short C0dec
C0e31:
call C0df0
C0e34:
mov ax, dx
C0e36:
jmp short C0dec
C0e38:
push ax
C0e39:
mov ax, 8
C0e3c:
call C1493
C0e3f:
pop ax
C0e40:
push bx
C0e41:
push cx
C0e42:
push es
C0e43:
mov cx, ax
C0e45:
dec cx
C0e46:
xor bx, bx
C0e48:
mov es, cx
C0e4a:
mov cx, word es:[bx + 3]
C0e4e:
mov bx, dx
C0e50:
inc bx
C0e51:
cmp cx, bx
C0e53:
jae short C0e59
C0e55:
xor ax, ax
C0e57:
jmp short C0e6a
C0e59:
sub cx, bx
C0e5b:
mov bx, cx
C0e5d:
mov es, ax
C0e5f:
mov ah, 0x4a
C0e61:
int 0x21
C0e63:
sbb bx, bx
C0e65:
mov ax, dx
C0e67:
call C0e12
C0e6a:
pop es
C0e6b:
pop cx
C0e6c:
pop bx
C0e6d:
ret
C0e6e:
mov ax, 2
C0e71:
call C1493
C0e74:
call word [0x1ec]
C0e78:
ret
C0e79:
push ax
C0e7a:
mov ax, 0x16
C0e7d:
call C1493
C0e80:
pop ax
C0e81:
push cx
C0e82:
push si
C0e83:
push di
C0e84:
push es
C0e85:
push bp
C0e86:
mov bp, sp
C0e88:
push ax
C0e89:
push ax
C0e8a:
push dx
C0e8b:
push bx
C0e8c:
xor si, si
C0e8e:
xor di, di
C0e90:
xor cx, cx
C0e92:
jmp short C0e9d
C0e94:
xor bx, bx
C0e96:
mov es, ax
C0e98:
mov word es:[bx], cx
C0e9b:
mov cx, ax
C0e9d:
mov ax, 1
C0ea0:
call C0e12
C0ea3:
test ax, ax
C0ea5:
jne short C0e94
C0ea7:
cmp byte [0x1fa], 2
C0eac:
jne short C0ec0
C0eae:
test cx, cx
C0eb0:
je short C0f03
C0eb2:
mov ax, cx
C0eb4:
mov dx, 0x281
C0eb7:
call C0e38
C0eba:
mov di, ax
C0ebc:
test ax, ax
C0ebe:
je short C0f03
C0ec0:
mov word [bp - 2], cx
C0ec3:
jmp short C0edf
C0ec5:
mov ax, word [bp - 2]
C0ec8:
mov dx, word [bp - 8]
C0ecb:
call C0e38
C0ece:
mov si, ax
C0ed0:
test ax, ax
C0ed2:
jne short C0ee5
C0ed4:
xor bx, bx
C0ed6:
mov es, word [bp - 2]
C0ed9:
mov ax, word es:[bx]
C0edc:
mov word [bp - 2], ax
C0edf:
cmp word [bp - 2], 0
C0ee3:
jne short C0ec5
C0ee5:
test si, si
C0ee7:
je short C0f03
C0ee9:
mov ax, word [0x1f8]
C0eec:
jmp short C0f07
C0eee:
add ax, word es:[bx + 3]
C0ef2:
cmp byte es:[bx], 0x4d
C0ef6:
je short C0f06
C0ef8:
sub ax, word [0x1f8]
C0efc:
cmp ax, word [bp - 4]
C0eff:
jb short C0f03
C0f01:
jmp short C0f1c
C0f03:
jmp near C0fbb
C0f06:
inc ax
C0f07:
cmp ax, si
C0f09:
jae short C0f1c
C0f0b:
mov dx, ax
C0f0d:
dec dx
C0f0e:
xor bx, bx
C0f10:
mov es, dx
C0f12:
mov dx, word es:[bx + 1]
C0f16:
cmp dx, word [0x1f8]
C0f1a:
je short C0eee
C0f1c:
mov es, word [0x1f8]
C0f20:
xor bx, bx
C0f22:
mov word es:[bx + 0x2c], si
C0f26:
mov cl, 4
C0f28:
mov ax, word [bp - 8]
C0f2b:
shl ax, cl
C0f2d:
push ax
C0f2e:
mov ax, word [bp - 6]
C0f31:
xor dx, dx
C0f33:
mov bx, si
C0f35:
xor cx, cx
C0f37:
call C1d7c
C0f3a:
call C0e6e
C0f3d:
call C0db1
C0f40:
mov dx, ax
C0f42:
dec dx
C0f43:
xor bx, bx
C0f45:
mov es, dx
C0f47:
mov dx, word es:[bx + 1]
C0f4b:
cmp dx, word [0x1f8]
C0f4f:
jne short C0f5b
C0f51:
cmp ax, word [0x1f8]
C0f55:
je short C0f5b
C0f57:
cmp ax, si
C0f59:
jne short C0fb1
C0f5b:
mov dx, ax
C0f5d:
dec dx
C0f5e:
xor bx, bx
C0f60:
mov es, dx
C0f62:
cmp byte es:[bx], 0x4d
C0f66:
je short C0faa
C0f68:
mov ax, word [0x1f8]
C0f6b:
call C0df0
C0f6e:
mov ax, word [0x1f8]
C0f71:
dec ax
C0f72:
xor bx, bx
C0f74:
mov es, ax
C0f76:
mov ax, word [0x1f8]
C0f79:
add ax, word es:[bx + 3]
C0f7d:
mov es, word [0x1f8]
C0f81:
xor bx, bx
C0f83:
mov word es:[bx + 2], ax
C0f87:
mov ax, word [0x1f8]
C0f8a:
dec ax
C0f8b:
xor bx, bx
C0f8d:
mov es, ax
C0f8f:
mov ax, word es:[bx + 3]
C0f93:
cmp ax, word [bp - 4]
C0f96:
jae short C0fa4
C0f98:
mov ax, 0x1a6
C0f9b:
call C01b8
C0f9e:
mov al, 0xff
C0fa0:
mov ah, 0x4c
C0fa2:
int 0x21
C0fa4:
mov ax, 1
C0fa7:
jmp near C0da9
C0faa:
add ax, word es:[bx + 3]
C0fae:
inc ax
C0faf:
jmp short C0f40
C0fb1:
mov es, ax
C0fb3:
mov ah, 0x49
C0fb5:
int 0x21
C0fb7:
sbb dx, dx
C0fb9:
jmp short C0f3d
C0fbb:
test di, di
C0fbd:
je short C0fc7
C0fbf:
mov es, di
C0fc1:
mov ah, 0x49
C0fc3:
int 0x21
C0fc5:
sbb dx, dx
C0fc7:
test si, si
C0fc9:
je short C0fe4
C0fcb:
mov es, si
C0fcd:
mov ah, 0x49
C0fcf:
int 0x21
C0fd1:
sbb dx, dx
C0fd3:
jmp short C0fe4
C0fd5:
xor bx, bx
C0fd7:
mov es, cx
C0fd9:
mov bx, word es:[bx]
C0fdc:
mov ah, 0x49
C0fde:
int 0x21
C0fe0:
sbb dx, dx
C0fe2:
mov cx, bx
C0fe4:
test cx, cx
C0fe6:
jne short C0fd5
C0fe8:
xor ax, ax
C0fea:
jmp near C0da9
C0fed:
mov ax, 2
C0ff0:
call C1493
C0ff3:
mov word [0x3a6], 0xbfd
C0ff9:
ret
C0ffa:
push si
C0ffb:
mov si, ax
C0ffd:
lodsw
C0ffe:
cmp al, dl
C1000:
je short C1022
C1002:
test al, al
C1004:
je short C101f
C1006:
cmp ah, dl
C1008:
je short C1023
C100a:
test ah, ah
C100c:
je short C101f
C100e:
lodsw
C100f:
cmp al, dl
C1011:
je short C1022
C1013:
test al, al
C1015:
je short C101f
C1017:
cmp ah, dl
C1019:
je short C1023
C101b:
test ah, ah
C101d:
jne short C0ffd
C101f:
xor si, si
C1021:
db 0xa9 ; TEST opcode overlaps the following instruction entry
C1022:
dec si
C1023:
dec si
C1024:
mov ax, si
C1026:
pop si
C1027:
ret
C1028:
push cx
C1029:
push si
C102a:
push di
C102b:
push es
C102c:
mov di, ax
C102e:
mov si, dx
C1030:
mov cx, bx
C1032:
push di
C1033:
mov ax, ds
C1035:
mov es, ax
C1037:
shr cx, 1
C1039:
repne movsw
C103b:
adc cx, cx
C103d:
repne movsb
C103f:
pop di
C1040:
mov ax, di
C1042:
pop es
C1043:
pop di
C1044:
pop si
C1045:
pop cx
C1046:
ret
C1047:
push bx
C1048:
mov bx, ax
C104a:
mov word [0x1e8], 0x1da4
C1050:
call C1deb
C1053:
cmp word [bx + 0xa], 0
C1057:
jne short C1078
C1059:
test byte [bx + 7], 2
C105d:
je short C1066
C105f:
mov word [bx + 0xa], 0x86
C1064:
jmp short C1078
C1066:
test byte [bx + 7], 4
C106a:
je short C1073
C106c:
mov word [bx + 0xa], 1
C1071:
jmp short C1078
C1073:
mov word [bx + 0xa], 0x200
C1078:
mov ax, word [bx + 0xa]
C107b:
call C0a69
C107e:
mov word [bx + 4], ax
C1081:
test ax, ax
C1083:
jne short C109c
C1085:
and byte [bx + 7], 0xf8
C1089:
or byte [bx + 7], 4
C108d:
mov ax, bx
C108f:
add ax, strict word 0xc
C1092:
mov word [bx + 4], ax
C1095:
mov word [bx + 0xa], 1
C109a:
jmp short C10a0
C109c:
or byte [bx + 6], 8
C10a0:
mov ax, word [bx + 4]
C10a3:
mov word [bx], ax
C10a5:
mov word [bx + 2], 0
C10aa:
pop bx
C10ab:
ret
C10ac:
push bx
C10ad:
push cx
C10ae:
push dx
C10af:
push si
C10b0:
push di
C10b1:
mov si, ax
C10b3:
test ax, ax
C10b5:
jne short C10bf
C10b7:
call C1e0e
C10ba:
xor ax, ax
C10bc:
jmp near C1153
C10bf:
xor di, di
C10c1:
test byte [si + 6], 2
C10c5:
jne short C10d6
C10c7:
call C01cf
C10ca:
mov si, ax
C10cc:
mov word [si], 4
C10d0:
mov ax, 0xffff
C10d3:
jmp near C1153
C10d6:
test byte [si + 7], 0x10
C10da:
je short C110f
C10dc:
and byte [si + 7], 0xef
C10e0:
test byte [si + 6], 2
C10e4:
je short C1147
C10e6:
cmp word [si + 4], 0
C10ea:
je short C1147
C10ec:
mov bx, word [si + 2]
C10ef:
mov dx, word [si + 4]
C10f2:
mov ax, word [si + 8]
C10f5:
call C1e42
C10f8:
cmp ax, word [si + 2]
C10fb:
je short C1108
C10fd:
call C01cf
C1100:
mov di, ax
C1102:
mov word [di], 0xc
C1106:
jmp short C1140
C1108:
cmp ax, strict word 0xffff
C110b:
jne short C1147
C110d:
jmp short C1140
C110f:
cmp word [si + 4], 0
C1113:
je short C1147
C1115:
and byte [si + 6], 0xef
C1119:
mov ax, word [si + 2]
C111c:
cwd
C111d:
mov bx, dx
C111f:
or bx, ax
C1121:
je short C1136
C1123:
mov cx, dx
C1125:
neg cx
C1127:
mov bx, ax
C1129:
neg bx
C112b:
sbb cx, di
C112d:
mov ax, word [si + 8]
C1130:
mov dx, 1
C1133:
call C17fc
C1136:
cmp dx, -1
C1139:
jne short C1147
C113b:
cmp ax, strict word 0xffff
C113e:
jne short C1147
C1140:
or byte [si + 6], 0x20
C1144:
mov di, 0xffff
C1147:
mov ax, word [si + 4]
C114a:
mov word [si], ax
C114c:
mov word [si + 2], 0
C1151:
mov ax, di
C1153:
pop di
C1154:
pop si
C1155:
pop dx
C1156:
pop cx
C1157:
pop bx
C1158:
ret
C1159:
push bx
C115a:
push cx
C115b:
push dx
C115c:
mov bx, ax
C115e:
mov ax, 0x4400
C1161:
int 0x21
C1163:
sbb cx, cx
C1165:
test dl, 0x80
C1168:
je short C116f
C116a:
mov ax, 1
C116d:
jmp short C1171
C116f:
xor ax, ax
C1171:
pop dx
C1172:
pop cx
C1173:
pop bx
C1174:
ret
C1175:
times 1 db 0
C1176:
push si
C1177:
push di
C1178:
push cx
C1179:
push ds
C117a:
mov ds, dx
C117c:
db 0xb,0xc0 ; or ax, ax (load-form encoding)
C117e:
je short C11c3
C1180:
add ax, strict word 3
C1183:
jb short C11c3
C1185:
and al, 0xfe
C1187:
mov dx, 6
C118a:
db 0x2b,0xc2 ; sub ax, dx (load-form encoding)
C118c:
cmc
C118d:
db 0x1b,0xc9 ; sbb cx, cx (load-form encoding)
C118f:
db 0x23,0xc1 ; and ax, cx (load-form encoding)
C1191:
db 0x3,0xc2 ; add ax, dx (load-form encoding)
C1193:
cmp ax, word [bx + 0xa]
C1196:
ja short C11c3
C1198:
mov si, word [bx + 6]
C119b:
mov di, word [bx + 8]
C119e:
db 0x3b,0xc7 ; cmp ax, di (load-form encoding)
C11a0:
ja short C11a7
C11a2:
mov si, word [bx + 0x14]
C11a5:
db 0x2b,0xff ; sub di, di (load-form encoding)
C11a7:
mov dx, word [si]
C11a9:
db 0x3b,0xc2 ; cmp ax, dx (load-form encoding)
C11ab:
jbe short C11c7
C11ad:
db 0x2b,0xfa ; sub di, dx (load-form encoding)
C11af:
cmc
C11b0:
db 0x1b,0xc9 ; sbb cx, cx (load-form encoding)
C11b2:
db 0x23,0xf9 ; and di, cx (load-form encoding)
C11b4:
db 0x3,0xfa ; add di, dx (load-form encoding)
C11b6:
lea dx, [bx + 0x10]
C11b9:
mov si, word [si + 4]
C11bc:
db 0x3b,0xf2 ; cmp si, dx (load-form encoding)
C11be:
jne short C11a7
C11c0:
mov word [bx + 0xa], di
C11c3:
db 0x2b,0xc0 ; sub ax, ax (load-form encoding)
C11c5:
jmp short C1212
C11c7:
db 0x2b,0xd0 ; sub dx, ax (load-form encoding)
C11c9:
mov word [bx + 8], di
C11cc:
inc word [bx + 0xc]
C11cf:
mov cx, word [si + 4]
C11d2:
cmp dx, 6
C11d5:
jb short C11f5
C11d7:
db 0x8b,0xfe ; mov di, si (load-form encoding)
C11d9:
db 0x3,0xf8 ; add di, ax (load-form encoding)
C11db:
mov word [bx + 6], di
C11de:
mov word [di], dx
C11e0:
mov word [si], ax
C11e2:
mov bx, word [si + 2]
C11e5:
mov word [di + 2], bx
C11e8:
mov word [di + 4], cx
C11eb:
mov word [bx + 4], di
C11ee:
db 0x8b,0xd9 ; mov bx, cx (load-form encoding)
C11f0:
mov word [bx + 2], di
C11f3:
jmp short C120a
C11f5:
dec word [bx + 0xe]
C11f8:
db 0x8b,0xc6 ; mov ax, si (load-form encoding)
C11fa:
db 0x8b,0xf9 ; mov di, cx (load-form encoding)
C11fc:
mov si, word [si + 2]
C11ff:
mov word [si + 4], di
C1202:
mov word [di + 2], si
C1205:
mov word [bx + 6], si
C1208:
db 0x8b,0xf0 ; mov si, ax (load-form encoding)
C120a:
or word [si], 1
C120d:
db 0x8b,0xc6 ; mov ax, si (load-form encoding)
C120f:
add ax, strict word 2
C1212:
pop ds
C1213:
pop cx
C1214:
pop di
C1215:
pop si
C1216:
ret
C1217:
jmp near C131e
C121a:
push si
C121b:
push di
C121c:
push cx
C121d:
push ds
C121e:
mov ds, dx
C1220:
db 0xb,0xc0 ; or ax, ax (load-form encoding)
C1222:
je short C1217
C1224:
db 0x8b,0xf0 ; mov si, ax (load-form encoding)
C1226:
sub si, 2
C1229:
mov ax, word [si]
C122b:
test al, 1
C122d:
je short C1217
C122f:
and al, 0xfe
C1231:
db 0x8b,0xfe ; mov di, si (load-form encoding)
C1233:
db 0x3,0xf8 ; add di, ax (load-form encoding)
C1235:
test word [di], 1
C1239:
jne short C125a
C123b:
cmp di, word [bx + 6]
C123e:
jne short C1243
C1240:
mov word [bx + 6], si
C1243:
add ax, word [di]
C1245:
mov word [si], ax
C1247:
push bx
C1248:
mov bx, word [di + 2]
C124b:
mov di, word [di + 4]
C124e:
mov word [bx + 4], di
C1251:
mov word [di + 2], bx
C1254:
pop bx
C1255:
dec word [bx + 0xe]
C1258:
jmp short C12d6
C125a:
mov word [si], ax
C125c:
mov di, word [bx + 6]
C125f:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C1261:
jae short C1271
C1263:
cmp si, word [di + 2]
C1266:
ja short C12d6
C1268:
mov di, word [bx + 0x14]
C126b:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C126d:
jb short C12d6
C126f:
jmp short C1280
C1271:
mov di, word [di + 4]
C1274:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C1276:
jb short C12d6
C1278:
lea di, [bx + 0x10]
C127b:
cmp si, word [bx + 0x12]
C127e:
ja short C12d6
C1280:
db 0x2b,0xd2 ; sub dx, dx (load-form encoding)
C1282:
mov ax, word [bx + 0xc]
C1285:
mov cx, word [bx + 0xe]
C1288:
inc cx
C1289:
div cx
C128b:
dec cx
C128c:
db 0x3b,0xc1 ; cmp ax, cx (load-form encoding)
C128e:
jae short C12b5
C1290:
mov dx, word [bx + 0xc]
C1293:
db 0x2b,0xd1 ; sub dx, cx (load-form encoding)
C1295:
db 0x3,0xc0 ; add ax, ax (load-form encoding)
C1297:
db 0x3b,0xd1 ; cmp dx, cx (load-form encoding)
C1299:
ja short C129d
C129b:
db 0x2b,0xc0 ; sub ax, ax (load-form encoding)
C129d:
db 0x8b,0xfe ; mov di, si (load-form encoding)
C129f:
add di, word [si]
C12a1:
mov dx, word [di]
C12a3:
test dl, 1
C12a6:
je short C12d6
C12a8:
cmp dx, -1
C12ab:
je short C12b5
C12ad:
and dl, 0xfe
C12b0:
db 0x3,0xfa ; add di, dx (load-form encoding)
C12b2:
dec ax
C12b3:
jne short C12a1
C12b5:
mov di, word [bx + 6]
C12b8:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C12ba:
jae short C12bf
C12bc:
mov di, word [bx + 0x14]
C12bf:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C12c1:
jb short C12d6
C12c3:
mov di, word [di + 4]
C12c6:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C12c8:
jb short C12d6
C12ca:
mov di, word [di + 4]
C12cd:
db 0x3b,0xf7 ; cmp si, di (load-form encoding)
C12cf:
jb short C12d6
C12d1:
mov di, word [di + 4]
C12d4:
jmp short C12bf
C12d6:
mov dx, word [di + 2]
C12d9:
mov cx, word [si]
C12db:
xchg dx, di
C12dd:
db 0x8b,0xc7 ; mov ax, di (load-form encoding)
C12df:
add ax, word [di]
C12e1:
db 0x3b,0xc6 ; cmp ax, si (load-form encoding)
C12e3:
jne short C12f5
C12e5:
add cx, word [di]
C12e7:
mov word [di], cx
C12e9:
cmp si, word [bx + 6]
C12ec:
jne short C12f1
C12ee:
mov word [bx + 6], di
C12f1:
db 0x8b,0xf7 ; mov si, di (load-form encoding)
C12f3:
jmp short C1306
C12f5:
inc word [bx + 0xe]
C12f8:
mov word [si + 4], dx
C12fb:
mov word [si + 2], di
C12fe:
mov word [di + 4], si
C1301:
db 0x8b,0xfa ; mov di, dx (load-form encoding)
C1303:
mov word [di + 2], si
C1306:
dec word [bx + 0xc]
C1309:
cmp si, word [bx + 6]
C130c:
jae short C1316
C130e:
cmp cx, word [bx + 8]
C1311:
jbe short C1316
C1313:
mov word [bx + 8], cx
C1316:
cmp cx, word [bx + 0xa]
C1319:
jbe short C131e
C131b:
mov word [bx + 0xa], cx
C131e:
pop ds
C131f:
pop cx
C1320:
pop di
C1321:
pop si
C1322:
ret
C1323:
push bx
C1324:
cmp word [0x354], 0
C1329:
je short C1340
C132b:
mov bx, word [0x36a]
C132f:
mov ax, word [bx]
C1331:
add ax, bx
C1333:
add ax, strict word 4
C1336:
cmp ax, word [0x1f6]
C133a:
jne short C1340
C133c:
mov ax, word [bx]
C133e:
jmp short C1342
C1340:
xor ax, ax
C1342:
pop bx
C1343:
ret
C1344:
push bx
C1345:
push cx
C1346:
push dx
C1347:
push si
C1348:
push di
C1349:
mov bx, ax
C134b:
cmp word [0x1f6], -2
C1350:
jne short C1357
C1352:
xor ax, ax
C1354:
jmp near C1472
C1357:
inc bx
C1358:
and bl, 0xfe
C135b:
test bx, bx
C135d:
je short C1352
C135f:
call C1323
C1362:
sub bx, ax
C1364:
lea ax, [bx + 0x10]
C1367:
cmp ax, bx
C1369:
jb short C1352
C136b:
mov si, ax
C136d:
cmp ax, word [0x36e]
C1371:
jae short C137a
C1373:
mov si, word [0x36e]
C1377:
and si, 0xfffe
C137a:
add si, word [0x1f6]
C137e:
cmp si, word [0x1f6]
C1382:
jae short C1387
C1384:
mov si, 0xfffe
C1387:
mov ax, si
C1389:
call C1ea5
C138c:
mov bx, ax
C138e:
cmp ax, strict word 0xffff
C1391:
je short C1352
C1393:
mov di, ax
C1395:
cmp ax, strict word 0xfff8
C1398:
ja short C1352
C139a:
cmp si, ax
C139c:
jbe short C1352
C139e:
sub si, ax
C13a0:
lea dx, [si - 4]
C13a3:
cmp dx, si
C13a5:
ja short C1352
C13a7:
mov ax, dx
C13a9:
cmp word [0x354], 0
C13ae:
je short C13cd
C13b0:
mov si, word [0x354]
C13b4:
mov cx, si
C13b6:
add cx, word [si]
C13b8:
lea si, [bx - 4]
C13bb:
cmp si, cx
C13bd:
jne short C13cd
C13bf:
mov bx, word [0x354]
C13c3:
add ax, strict word 4
C13c6:
xor dx, dx
C13c8:
add word [bx], ax
C13ca:
jmp near C1450
C13cd:
cmp ax, strict word 0xc
C13d0:
jb short C1352
C13d2:
mov word [di], ax
C13d4:
mov si, di
C13d6:
mov bx, word [0x354]
C13da:
jmp short C13e3
C13dc:
cmp bx, si
C13de:
jb short C13e7
C13e0:
mov bx, word [bx + 4]
C13e3:
test bx, bx
C13e5:
jne short C13dc
C13e7:
test bx, bx
C13e9:
jne short C1415
C13eb:
mov word [si + 4], 0
C13f0:
mov dx, word [0x356]
C13f4:
mov word [si + 2], dx
C13f7:
test dx, dx
C13f9:
je short C1409
C13fb:
mov bx, dx
C13fd:
mov word [bx + 4], si
C1400:
mov dx, word [0x356]
C1404:
add dx, 6
C1407:
jmp short C140f
C1409:
mov word [0x354], si
C140d:
xor dx, dx
C140f:
mov word [0x356], si
C1413:
jmp short C143b
C1415:
mov di, word [bx + 2]
C1418:
test di, di
C141a:
je short C1424
C141c:
lea dx, [di + 6]
C141f:
mov word [di + 4], si
C1422:
jmp short C142a
C1424:
mov word [0x354], si
C1428:
xor dx, dx
C142a:
mov word [si + 2], di
C142d:
mov word [bx + 2], si
C1430:
mov word [si + 4], bx
C1433:
add bx, word [bx]
C1435:
lea cx, [si + 6]
C1438:
mov word [bx + 2], cx
C143b:
add si, 6
C143e:
sub ax, strict word 6
C1441:
cmp si, word [0x35e]
C1445:
ja short C1450
C1447:
cmp ax, word [0x360]
C144b:
jbe short C1450
C144d:
mov word [0x360], ax
C1450:
mov bx, si
C1452:
add bx, ax
C1454:
mov word [bx], 0xffff
C1458:
or al, 1
C145a:
mov word [bx + 2], dx
C145d:
mov word [si], ax
C145f:
mov word [0x362], 0xffff
C1465:
lea ax, [si + 2]
C1468:
inc word [0x364]
C146c:
call C147b
C146f:
mov ax, 1
C1472:
pop di
C1473:
pop si
C1474:
pop dx
C1475:
pop cx
C1476:
pop bx
C1477:
ret
C1478:
xor ax, ax
C147a:
ret
C147b:
push bx
C147c:
push dx
C147d:
mov bx, 0x358
C1480:
mov dx, ds
C1482:
call C121a
C1485:
mov byte [0x41a], 0
C148a:
pop dx
C148b:
pop bx
C148c:
ret
C148d:
times 1 db 0
C148e:
mov word [0x39a], ss
C1492:
ret
C1493:
db 0x3b,0xc4 ; cmp ax, sp (load-form encoding)
C1495:
jae short C14aa
C1497:
db 0x2b,0xc4 ; sub ax, sp (load-form encoding)
C1499:
neg ax
C149b:
cmp ax, word [0x1fe]
C149f:
ja short C14a9
C14a1:
mov ax, ss
C14a3:
cmp ax, word [0x39a]
C14a7:
je short C14aa
C14a9:
ret
C14aa:
push cs
C14ab:
pop dx
C14ac:
mov ax, 0x14b5
C14af:
mov bx, 1
C14b2:
jmp near C0443
C14b5:
db 'Stack Overflow!', 13, 10, 0
C14c7:
push bx
C14c8:
push cx
C14c9:
push di
C14ca:
push es
C14cb:
mov bl, dl
C14cd:
mov dx, ds
C14cf:
mov di, ax
C14d1:
mov es, dx
C14d3:
mov dl, bl
C14d5:
mov cx, 0xffff
C14d8:
xor al, al
C14da:
repne scasb
C14dc:
not cx
C14de:
dec di
C14df:
mov al, dl
C14e1:
std
C14e2:
repne scasb
C14e4:
cld
C14e5:
jne short C14ea
C14e7:
mov cx, di
C14e9:
inc cx
C14ea:
mov ax, cx
C14ec:
pop es
C14ed:
pop di
C14ee:
pop cx
C14ef:
pop bx
C14f0:
ret
C14f1:
push bx
C14f2:
push bp
C14f3:
mov bp, sp
C14f5:
lea bx, [bp + 0xa]
C14f8:
add bx, 2
C14fb:
mov ax, word [bx - 2]
C14fe:
push ax
C14ff:
xor ax, ax
C1501:
push ax
C1502:
push word [bp + 8]
C1505:
push word [bp + 6]
C1508:
call C1513
C150b:
add sp, 8
C150e:
mov sp, bp
C1510:
pop bp
C1511:
pop bx
C1512:
ret
C1513:
push bx
C1514:
push cx
C1515:
push dx
C1516:
push si
C1517:
push di
C1518:
push bp
C1519:
mov bp, sp
C151b:
push ax
C151c:
push ax
C151d:
mov si, word [bp + 0xe]
C1520:
cmp byte [si], 0x20
C1523:
jne short C1528
C1525:
inc si
C1526:
jmp short C1520
C1528:
mov di, 0xffff
C152b:
mov ax, word [bp + 0x10]
C152e:
xor ah, ah
C1530:
and al, 0x83
C1532:
mov word [bp - 4], ax
C1535:
mov al, byte [bp - 4]
C1538:
or al, byte [bp + 0x12]
C153b:
mov dx, si
C153d:
mov ah, 0x3d
C153f:
int 0x21
C1541:
sbb dx, dx
C1543:
mov bx, ax
C1545:
mov cx, ax
C1547:
test dx, dx
C1549:
jg short C154d
C154b:
jne short C154f
C154d:
mov di, cx
C154f:
test byte [bp + 0x10], 3
C1553:
je short C1591
C1555:
cmp di, -1
C1558:
je short C1591
C155a:
mov ax, di
C155c:
call C1159
C155f:
test ax, ax
C1561:
jne short C1591
C1563:
mov dx, si
C1565:
xor bx, bx
C1567:
mov ax, 0x4300
C156a:
int 0x21
C156c:
jb short C157c
C156e:
test bl, 2
C1571:
je short C157c
C1573:
test cl, 1
C1576:
je short C157c
C1578:
mov ax, 0x600
C157b:
stc
C157c:
sbb dx, dx
C157e:
mov bx, ax
C1580:
mov cx, ax
C1582:
test dx, dx
C1584:
jge short C1593
C1586:
mov bx, di
C1588:
mov ah, 0x3e
C158a:
int 0x21
C158c:
sbb dx, dx
C158e:
mov di, 0xffff
C1591:
jmp short C15db
C1593:
test byte [bp + 0x11], 4
C1597:
je short C15b0
C1599:
mov bx, di
C159b:
mov ah, 0x3e
C159d:
int 0x21
C159f:
sbb dx, dx
C15a1:
call C01cf
C15a4:
mov si, ax
C15a6:
mov word [si], 7
C15aa:
mov ax, 0xffff
C15ad:
jmp near C16a0
C15b0:
test byte [bp + 0x10], 0x40
C15b4:
je short C15db
C15b6:
mov bx, di
C15b8:
lea dx, [bp - 2]
C15bb:
xor cx, cx
C15bd:
mov ah, 0x40
C15bf:
int 0x21
C15c1:
sbb dx, dx
C15c3:
mov bx, ax
C15c5:
mov cx, ax
C15c7:
test dx, dx
C15c9:
jge short C15db
C15cb:
mov bx, di
C15cd:
mov ah, 0x3e
C15cf:
int 0x21
C15d1:
sbb dx, dx
C15d3:
mov ax, cx
C15d5:
call C0a1c
C15d8:
jmp near C16a0
C15db:
cmp di, -1
C15de:
jne short C163b
C15e0:
test byte [bp + 0x10], 0x20
C15e4:
je short C15d3
C15e6:
lea bx, [bp + 0x14]
C15e9:
add bx, 2
C15ec:
mov ax, word [bx - 2]
C15ef:
test ax, ax
C15f1:
jne short C15f6
C15f3:
mov ax, 0x180
C15f6:
xor ax, word [0x3a8]
C15fa:
xor cx, cx
C15fc:
test al, 0x80
C15fe:
jne short C1603
C1600:
mov cx, 1
C1603:
mov dx, si
C1605:
xor ch, ch
C1607:
mov ah, 0x3c
C1609:
int 0x21
C160b:
sbb dx, dx
C160d:
mov bx, ax
C160f:
mov cx, ax
C1611:
test dx, dx
C1613:
jl short C15d5
C1615:
mov ah, 0x3e
C1617:
int 0x21
C1619:
sbb dx, dx
C161b:
mov bx, ax
C161d:
mov cx, ax
C161f:
test dx, dx
C1621:
jl short C15d5
C1623:
mov al, byte [bp - 4]
C1626:
or al, byte [bp + 0x12]
C1629:
mov dx, si
C162b:
mov ah, 0x3d
C162d:
int 0x21
C162f:
sbb dx, dx
C1631:
mov bx, ax
C1633:
mov cx, ax
C1635:
test dx, dx
C1637:
jl short C15d5
C1639:
mov di, cx
C163b:
mov bx, di
C163d:
shl bx, 1
C163f:
mov cx, word [bx + 0x372]
C1643:
and cl, 0x3c
C1646:
mov ax, di
C1648:
call C1159
C164b:
test ax, ax
C164d:
je short C1652
C164f:
or ch, 0x20
C1652:
and byte [bp - 4], 0x7f
C1656:
cmp word [bp - 4], 2
C165a:
jne short C165f
C165c:
or cl, 3
C165f:
cmp word [bp - 4], 0
C1663:
jne short C1668
C1665:
or cl, 1
C1668:
cmp word [bp - 4], 1
C166c:
jne short C1671
C166e:
or cl, 2
C1671:
test byte [bp + 0x10], 0x10
C1675:
je short C167a
C1677:
or cl, 0x80
C167a:
mov ax, cx
C167c:
or al, 0x40
C167e:
test byte [bp + 0x11], 3
C1682:
je short C168c
C1684:
test byte [bp + 0x11], 2
C1688:
je short C1696
C168a:
jmp short C1694
C168c:
cmp word [0x224], strict word 0x200
C1692:
jne short C1696
C1694:
mov cx, ax
C1696:
mov bx, di
C1698:
shl bx, 1
C169a:
mov word [bx + 0x372], cx
C169e:
mov ax, di
C16a0:
mov sp, bp
C16a2:
pop bp
C16a3:
pop di
C16a4:
pop si
C16a5:
pop dx
C16a6:
pop cx
C16a7:
pop bx
C16a8:
ret
C16a9:
push bx
C16aa:
push cx
C16ab:
push dx
C16ac:
push si
C16ad:
push bp
C16ae:
mov bp, sp
C16b0:
push ax
C16b1:
mov si, ax
C16b3:
mov bx, ax
C16b5:
shl bx, 1
C16b7:
or byte [bx + 0x372], 0x40
C16bc:
test byte [bx + 0x373], 0x20
C16c1:
je short C16f4
C16c3:
mov bx, si
C16c5:
mov ax, 0x4400
C16c8:
int 0x21
C16ca:
sbb cx, cx
C16cc:
mov ax, dx
C16ce:
mov word [bp - 2], dx
C16d1:
test cx, cx
C16d3:
jge short C16da
C16d5:
call C0a1c
C16d8:
jmp short C16f6
C16da:
mov dl, byte [bp - 2]
C16dd:
or dl, 0x20
C16e0:
mov bx, si
C16e2:
xor dh, dh
C16e4:
mov ax, 0x4401
C16e7:
int 0x21
C16e9:
sbb cx, cx
C16eb:
mov ax, dx
C16ed:
mov word [bp - 2], dx
C16f0:
test cx, cx
C16f2:
jl short C16d5
C16f4:
xor ax, ax
C16f6:
mov sp, bp
C16f8:
pop bp
C16f9:
jmp short C16a4
C16fb:
push cx
C16fc:
push si
C16fd:
push di
C16fe:
push bp
C16ff:
mov bp, sp
C1701:
sub sp, 6
C1704:
push ax
C1705:
mov di, dx
C1707:
mov ax, bx
C1709:
mov dx, word [bp - 8]
C170c:
cmp dx, word [0x370]
C1710:
ja short C1720
C1712:
mov bx, dx
C1714:
shl bx, 1
C1716:
mov word [bp - 4], bx
C1719:
cmp word [bx + 0x372], 0
C171e:
jne short C172f
C1720:
call C01cf
C1723:
mov bx, ax
C1725:
mov word [bx], 4
C1729:
mov ax, 0xffff
C172c:
jmp near C17c4
C172f:
test byte [bx + 0x372], 1
C1734:
jne short C1741
C1736:
call C01cf
C1739:
mov bx, ax
C173b:
mov word [bx], 6
C173f:
jmp short C1729
C1741:
test byte [bx + 0x372], 0x40
C1746:
je short C1766
C1748:
mov bx, dx
C174a:
mov dx, di
C174c:
mov cx, ax
C174e:
mov ah, 0x3f
C1750:
int 0x21
C1752:
sbb dx, dx
C1754:
mov si, ax
C1756:
mov bx, dx
C1758:
mov dx, ax
C175a:
mov word [bp - 2], ax
C175d:
test bx, bx
C175f:
jge short C17c1
C1761:
call C0a1c
C1764:
jmp short C17c4
C1766:
mov word [bp - 2], 0
C176b:
mov word [bp - 6], ax
C176e:
mov bx, word [bp - 8]
C1771:
mov dx, di
C1773:
mov cx, word [bp - 6]
C1776:
mov ah, 0x3f
C1778:
int 0x21
C177a:
sbb dx, dx
C177c:
mov si, ax
C177e:
mov bx, dx
C1780:
mov dx, ax
C1782:
test bx, bx
C1784:
jl short C1761
C1786:
test dx, dx
C1788:
je short C17c1
C178a:
xor ax, ax
C178c:
mov bx, di
C178e:
mov si, di
C1790:
add dx, di
C1792:
jmp short C17a5
C1794:
cmp byte [bx], 0x1a
C1797:
je short C17a9
C1799:
cmp byte [bx], 0xd
C179c:
je short C17a4
C179e:
mov cl, byte [bx]
C17a0:
mov byte [si], cl
C17a2:
inc si
C17a3:
inc ax
C17a4:
inc bx
C17a5:
cmp bx, dx
C17a7:
jb short C1794
C17a9:
add word [bp - 2], ax
C17ac:
add di, ax
C17ae:
sub word [bp - 6], ax
C17b1:
mov bx, word [bp - 4]
C17b4:
test byte [bx + 0x373], 0x20
C17b9:
jne short C17c1
C17bb:
cmp word [bp - 6], 0
C17bf:
jne short C176e
C17c1:
mov ax, word [bp - 2]
C17c4:
mov sp, bp
C17c6:
pop bp
C17c7:
pop di
C17c8:
pop si
C17c9:
pop cx
C17ca:
ret
C17cb:
push bx
C17cc:
push cx
C17cd:
push dx
C17ce:
mov cx, ax
C17d0:
mov bx, ax
C17d2:
mov ah, 0x3e
C17d4:
int 0x21
C17d6:
sbb dx, dx
C17d8:
test dx, dx
C17da:
jg short C17de
C17dc:
jne short C17ec
C17de:
mov bx, cx
C17e0:
shl bx, 1
C17e2:
mov word [bx + 0x372], 0
C17e8:
xor ax, ax
C17ea:
jmp short C17f8
C17ec:
call C01cf
C17ef:
mov bx, ax
C17f1:
mov word [bx], 4
C17f5:
mov ax, 0xffff
C17f8:
pop dx
C17f9:
pop cx
C17fa:
pop bx
C17fb:
ret
C17fc:
push si
C17fd:
push bp
C17fe:
mov bp, sp
C1800:
push ax
C1801:
mov si, ax
C1803:
mov ax, bx
C1805:
mov word [bp - 2], dx
C1808:
mov bx, si
C180a:
mov dx, ax
C180c:
mov al, byte [bp - 2]
C180f:
mov ah, 0x42
C1811:
int 0x21
C1813:
rcl dx, 1
C1815:
ror dx, 1
C1817:
mov si, ax
C1819:
test dx, dx
C181b:
jge short C1826
C181d:
call C0a1c
C1820:
mov ax, 0xffff
C1823:
mov dx, 0xffff
C1826:
mov sp, bp
C1828:
pop bp
C1829:
pop si
C182a:
ret
C182b:
times 1 db 0
C182c:
db 0xb,0xd2 ; or dx, dx (load-form encoding)
C182e:
js short C184a
C1830:
db 0xb,0xc9 ; or cx, cx (load-form encoding)
C1832:
js short C1838
C1834:
call C1879
C1837:
ret
C1838:
neg cx
C183a:
neg bx
C183c:
sbb cx, 0
C183f:
call C1879
C1842:
neg dx
C1844:
neg ax
C1846:
sbb dx, 0
C1849:
ret
C184a:
neg dx
C184c:
neg ax
C184e:
sbb dx, 0
C1851:
db 0xb,0xc9 ; or cx, cx (load-form encoding)
C1853:
jns short C1867
C1855:
neg cx
C1857:
neg bx
C1859:
sbb cx, 0
C185c:
call C1879
C185f:
neg cx
C1861:
neg bx
C1863:
sbb cx, 0
C1866:
ret
C1867:
call C1879
C186a:
neg cx
C186c:
neg bx
C186e:
sbb cx, 0
C1871:
neg dx
C1873:
neg ax
C1875:
sbb dx, 0
C1878:
ret
C1879:
db 0xb,0xc9 ; or cx, cx (load-form encoding)
C187b:
jne short C1899
C187d:
dec bx
C187e:
je short C1898
C1880:
inc bx
C1881:
je short C18b3
C1883:
db 0x3b,0xda ; cmp bx, dx (load-form encoding)
C1885:
ja short C1890
C1887:
db 0x8b,0xc8 ; mov cx, ax (load-form encoding)
C1889:
db 0x8b,0xc2 ; mov ax, dx (load-form encoding)
C188b:
db 0x2b,0xd2 ; sub dx, dx (load-form encoding)
C188d:
div bx
C188f:
xchg cx, ax
C1890:
div bx
C1892:
db 0x8b,0xda ; mov bx, dx (load-form encoding)
C1894:
db 0x8b,0xd1 ; mov dx, cx (load-form encoding)
C1896:
db 0x2b,0xc9 ; sub cx, cx (load-form encoding)
C1898:
ret
C1899:
db 0x3b,0xca ; cmp cx, dx (load-form encoding)
C189b:
jb short C18b7
C189d:
jne short C18af
C189f:
db 0x3b,0xd8 ; cmp bx, ax (load-form encoding)
C18a1:
ja short C18af
C18a3:
db 0x2b,0xc3 ; sub ax, bx (load-form encoding)
C18a5:
db 0x8b,0xd8 ; mov bx, ax (load-form encoding)
C18a7:
db 0x2b,0xc9 ; sub cx, cx (load-form encoding)
C18a9:
db 0x2b,0xd2 ; sub dx, dx (load-form encoding)
C18ab:
mov ax, 1
C18ae:
ret
C18af:
db 0x2b,0xc9 ; sub cx, cx (load-form encoding)
C18b1:
db 0x2b,0xdb ; sub bx, bx (load-form encoding)
C18b3:
xchg bx, ax
C18b4:
xchg dx, cx
C18b6:
ret
C18b7:
push bp
C18b8:
push si
C18b9:
push di
C18ba:
db 0x2b,0xf6 ; sub si, si (load-form encoding)
C18bc:
db 0x8b,0xfe ; mov di, si (load-form encoding)
C18be:
db 0x8b,0xee ; mov bp, si (load-form encoding)
C18c0:
db 0x3,0xdb ; add bx, bx (load-form encoding)
C18c2:
db 0x13,0xc9 ; adc cx, cx (load-form encoding)
C18c4:
jb short C18d9
C18c6:
inc bp
C18c7:
db 0x3b,0xca ; cmp cx, dx (load-form encoding)
C18c9:
jb short C18c0
C18cb:
ja short C18d1
C18cd:
db 0x3b,0xd8 ; cmp bx, ax (load-form encoding)
C18cf:
jbe short C18c0
C18d1:
clc
C18d2:
db 0x13,0xf6 ; adc si, si (load-form encoding)
C18d4:
db 0x13,0xff ; adc di, di (load-form encoding)
C18d6:
dec bp
C18d7:
js short C18fb
C18d9:
rcr cx, 1
C18db:
rcr bx, 1
C18dd:
db 0x2b,0xc3 ; sub ax, bx (load-form encoding)
C18df:
db 0x1b,0xd1 ; sbb dx, cx (load-form encoding)
C18e1:
cmc
C18e2:
jb short C18d2
C18e4:
db 0x3,0xf6 ; add si, si (load-form encoding)
C18e6:
db 0x13,0xff ; adc di, di (load-form encoding)
C18e8:
dec bp
C18e9:
js short C18f7
C18eb:
shr cx, 1
C18ed:
rcr bx, 1
C18ef:
db 0x3,0xc3 ; add ax, bx (load-form encoding)
C18f1:
db 0x13,0xd1 ; adc dx, cx (load-form encoding)
C18f3:
jae short C18e4
C18f5:
jmp short C18d2
C18f7:
db 0x3,0xc3 ; add ax, bx (load-form encoding)
C18f9:
db 0x13,0xd1 ; adc dx, cx (load-form encoding)
C18fb:
db 0x8b,0xd8 ; mov bx, ax (load-form encoding)
C18fd:
db 0x8b,0xca ; mov cx, dx (load-form encoding)
C18ff:
db 0x8b,0xc6 ; mov ax, si (load-form encoding)
C1901:
db 0x8b,0xd7 ; mov dx, di (load-form encoding)
C1903:
pop di
C1904:
pop si
C1905:
pop bp
C1906:
ret
C1907:
push bx
C1908:
push si
C1909:
mov bx, ax
C190b:
mov si, dx
C190d:
mov al, byte [si]
C190f:
mov byte [bx], al
C1911:
test al, al
C1913:
je short C1919
C1915:
inc si
C1916:
inc bx
C1917:
jmp short C190d
C1919:
mov ax, bx
C191b:
pop si
C191c:
pop bx
C191d:
ret
C191e:
push si
C191f:
push di
C1920:
push bp
C1921:
mov bp, sp
C1923:
sub sp, 6
C1926:
mov si, ax
C1928:
mov word [bp - 2], bx
C192b:
mov word [bp - 6], cx
C192e:
test dx, dx
C1930:
jne short C1936
C1932:
mov dx, word [0x220]
C1936:
mov word [bp - 4], 0
C193b:
test dx, dx
C193d:
je short C1953
C193f:
mov bx, dx
C1941:
jmp short C194e
C1943:
mov ax, word [bx]
C1945:
call C0525
C1948:
inc ax
C1949:
add word [bp - 4], ax
C194c:
inc bx
C194d:
inc bx
C194e:
cmp word [bx], 0
C1951:
jne short C1943
C1953:
inc word [bp - 4]
C1956:
cmp word [bp + 0xc], 0
C195a:
je short C1967
C195c:
mov ax, word [si]
C195e:
call C0525
C1961:
add ax, strict word 3
C1964:
add word [bp - 4], ax
C1967:
mov di, word [0x36e]
C196b:
mov word [0x36e], 0x10
C1971:
add word [bp - 4], 0xf
C1975:
mov ax, word [bp - 4]
C1978:
call C0a69
C197b:
test ax, ax
C197d:
jne short C19a4
C197f:
mov ax, word [bp - 4]
C1982:
call C0a69
C1985:
mov bx, ax
C1987:
test ax, ax
C1989:
jne short C19a6
C198b:
call C01cf
C198e:
mov bx, ax
C1990:
mov word [bx], 5
C1994:
mov word [0x414], 8
C199a:
mov word [0x36e], di
C199e:
mov ax, 0xffff
C19a1:
jmp near C1a3e
C19a4:
mov bx, ax
C19a6:
mov word [0x36e], di
C19aa:
mov di, word [bp - 2]
C19ad:
mov word [di], bx
C19af:
add bx, 0xf
C19b2:
and bl, 0xf0
C19b5:
mov ax, ds
C19b7:
mov cl, 4
C19b9:
mov di, bx
C19bb:
shr di, cl
C19bd:
mov cx, di
C19bf:
add cx, ax
C19c1:
mov di, word [bp + 8]
C19c4:
mov word [di], cx
C19c6:
mov di, word [bp - 6]
C19c9:
mov word [di], bx
C19cb:
test dx, dx
C19cd:
je short C19e4
C19cf:
mov di, dx
C19d1:
jmp short C19df
C19d3:
mov dx, word [di]
C19d5:
mov ax, bx
C19d7:
call C1907
C19da:
mov bx, ax
C19dc:
inc bx
C19dd:
inc di
C19de:
inc di
C19df:
cmp word [di], 0
C19e2:
jne short C19d3
C19e4:
mov byte [bx], 0
C19e7:
inc bx
C19e8:
cmp word [bp + 0xc], 0
C19ec:
je short C19f6
C19ee:
mov dx, word [si]
C19f0:
lea ax, [bx + 2]
C19f3:
call C053e
C19f6:
xor dx, dx
C19f8:
cmp word [si], 0
C19fb:
je short C1a11
C19fd:
jmp short C1a09
C19ff:
test dx, dx
C1a01:
je short C1a04
C1a03:
inc dx
C1a04:
call C0525
C1a07:
add dx, ax
C1a09:
inc si
C1a0a:
inc si
C1a0b:
mov ax, word [si]
C1a0d:
test ax, ax
C1a0f:
jne short C19ff
C1a11:
cmp dx, 0x7e
C1a14:
jbe short C1a30
C1a16:
call C01cf
C1a19:
mov bx, ax
C1a1b:
mov word [bx], 2
C1a1f:
mov word [0x414], 0xa
C1a25:
mov bx, word [bp - 2]
C1a28:
mov ax, word [bx]
C1a2a:
call C147b
C1a2d:
jmp near C199e
C1a30:
mov bx, word [bp + 0xa]
C1a33:
mov word [bx], 0x90
C1a37:
mov cl, 4
C1a39:
mov ax, word [bp - 4]
C1a3c:
shr ax, cl
C1a3e:
mov sp, bp
C1a40:
pop bp
C1a41:
pop di
C1a42:
pop si
C1a43:
ret 6
C1a46:
push si
C1a47:
push di
C1a48:
push bp
C1a49:
mov bp, sp
C1a4b:
push ax
C1a4c:
mov si, dx
C1a4e:
mov word [bp - 2], bx
C1a51:
test cx, cx
C1a53:
jne short C1a56
C1a55:
inc bx
C1a56:
cmp word [si], 0
C1a59:
je short C1a7c
C1a5b:
inc si
C1a5c:
inc si
C1a5d:
cmp word [si], 0
C1a60:
je short C1a7c
C1a62:
mov dx, word [si]
C1a64:
mov ax, bx
C1a66:
call C1907
C1a69:
mov di, ax
C1a6b:
mov bx, ax
C1a6d:
inc si
C1a6e:
inc si
C1a6f:
cmp word [si], 0
C1a72:
je short C1a7c
C1a74:
mov byte [di], 0x20
C1a77:
lea bx, [di + 1]
C1a7a:
jmp short C1a62
C1a7c:
test cx, cx
C1a7e:
je short C1a85
C1a80:
mov byte [bx], 0
C1a83:
jmp short C1a94
C1a85:
mov byte [bx], 0xd
C1a88:
mov dl, bl
C1a8a:
sub dl, byte [bp - 2]
C1a8d:
dec dl
C1a8f:
mov bx, word [bp - 2]
C1a92:
mov byte [bx], dl
C1a94:
mov sp, bp
C1a96:
pop bp
C1a97:
pop di
C1a98:
pop si
C1a99:
ret
C1a9a:
push cs
C1a9b:
pop ds
C1a9c:
int 0x21
C1a9e:
jae short C1b17
C1aa0:
cmp al, 1
C1aa2:
jne short C1aaa
C1aa4:
mov dx, 0x32
C1aa7:
nop
C1aa8:
jmp short C1ac2
C1aaa:
cmp al, 0xb
C1aac:
jne short C1ab4
C1aae:
mov dx, 0x32
C1ab1:
nop
C1ab2:
jmp short C1ac2
C1ab4:
cmp al, 0xa
C1ab6:
jne short C1abe
C1ab8:
mov dx, 0x47
C1abb:
nop
C1abc:
jmp short C1ac2
C1abe:
mov dx, 0x61
C1ac1:
nop
C1ac2:
mov ah, 9
C1ac4:
int 0x21
C1ac6:
mov al, 0xff
C1ac8:
mov ah, 0x4c
C1aca:
int 0x21
C1acc:
db 'Bad format on exec', 13, 10, '$Bad environment on exec', 13, 10, '$Not enough memory on exec', 13, 10, '$'
C1b17:
mov si, 0x90
C1b1a:
nop
C1b1b:
lodsw
C1b1c:
db 0x8b,0xd0 ; mov dx, ax (load-form encoding)
C1b1e:
lodsw
C1b1f:
mov ss, dx
C1b21:
db 0x8b,0xe0 ; mov sp, ax (load-form encoding)
C1b23:
lodsw
C1b24:
push ax
C1b25:
lodsw
C1b26:
push ax
C1b27:
push es
C1b28:
pop ds
C1b29:
retf
C1b2a:
times 8 db 0
C1b32:
push cs
C1b33:
pop ds
C1b34:
int 0x21
C1b36:
jae short C1baf
C1b38:
cmp al, 1
C1b3a:
jne short C1b42
C1b3c:
mov dx, 0x32
C1b3f:
nop
C1b40:
jmp short C1b5a
C1b42:
cmp al, 0xb
C1b44:
jne short C1b4c
C1b46:
mov dx, 0x32
C1b49:
nop
C1b4a:
jmp short C1b5a
C1b4c:
cmp al, 0xa
C1b4e:
jne short C1b56
C1b50:
mov dx, 0x47
C1b53:
nop
C1b54:
jmp short C1b5a
C1b56:
mov dx, 0x61
C1b59:
nop
C1b5a:
mov ah, 9
C1b5c:
int 0x21
C1b5e:
mov al, 0xff
C1b60:
mov ah, 0x4c
C1b62:
int 0x21
C1b64:
db 'Bad format on exec', 13, 10, '$Bad environment on exec', 13, 10, '$Not enough memory on exec', 13, 10, '$'
C1baf:
mov bx, cs
C1bb1:
mov ax, es
C1bb3:
db 0x2b,0xd8 ; sub bx, ax (load-form encoding)
C1bb5:
cmp bx, strict word 0x1000
C1bb9:
jbe short C1bbe
C1bbb:
mov bx, 0x1000
C1bbe:
mov cl, 4
C1bc0:
shl bx, cl
C1bc2:
dec bx
C1bc3:
dec bx
C1bc4:
mov word es:[bx], 0
C1bc9:
mov ss, ax
C1bcb:
db 0x8b,0xe3 ; mov sp, bx (load-form encoding)
C1bcd:
push es
C1bce:
mov ax, 0x100
C1bd1:
push ax
C1bd2:
push es
C1bd3:
pop ds
C1bd4:
db 0x8b,0xc5 ; mov ax, bp (load-form encoding)
C1bd6:
retf
C1bd7:
db 0x8b,0xec ; mov bp, sp (load-form encoding)
C1bd9:
mov ax, ss
C1bdb:
mov ds, ax
C1bdd:
mov ax, word [0x1f8]
C1be0:
mov es, ax
C1be2:
db 0x32,0xc0 ; xor al, al (load-form encoding)
C1be4:
mov di, 0x5c
C1be7:
mov cx, 0x24
C1bea:
rep stosb
C1bec:
mov si, word [bp + 6]
C1bef:
mov cl, byte [si]
C1bf1:
inc cx
C1bf2:
inc cx
C1bf3:
cmp cx, strict word 0x80
C1bf7:
jbe short C1bfc
C1bf9:
mov cx, 0x80
C1bfc:
rep movsb
C1bfe:
push ds
C1bff:
mov ax, es
C1c01:
mov ds, ax
C1c03:
mov dx, 0x80
C1c06:
mov ah, 0x1a
C1c08:
int 0x21
C1c0a:
mov di, 0x5c
C1c0d:
mov si, 0x81
C1c10:
mov al, 1
C1c12:
mov ah, 0x29
C1c14:
int 0x21
C1c16:
cmp al, 0xff
C1c18:
je short C1c1c
C1c1a:
db 0x32,0xc0 ; xor al, al (load-form encoding)
C1c1c:
db 0x8a,0xd8 ; mov bl, al (load-form encoding)
C1c1e:
mov di, 0x6c
C1c21:
mov al, 1
C1c23:
mov ah, 0x29
C1c25:
int 0x21
C1c27:
cmp al, 0xff
C1c29:
je short C1c2d
C1c2b:
db 0x32,0xc0 ; xor al, al (load-form encoding)
C1c2d:
db 0x8a,0xf8 ; mov bh, al (load-form encoding)
C1c2f:
pop ds
C1c30:
mov ax, ds
C1c32:
mov es, ax
C1c34:
mov di, word [bp + 4]
C1c37:
db 0x33,0xc9 ; xor cx, cx (load-form encoding)
C1c39:
not cx
C1c3b:
db 0x32,0xc0 ; xor al, al (load-form encoding)
C1c3d:
repne scasb
C1c3f:
not cx
C1c41:
mov word [0x3a4], cx
C1c45:
db 0x8b,0xd1 ; mov dx, cx (load-form encoding)
C1c47:
add dx, 0xf
C1c4a:
mov cl, 4
C1c4c:
shr dx, cl
C1c4e:
mov es, word [0x1f8]
C1c52:
mov ax, word es:[2]
C1c56:
db 0x2b,0xc2 ; sub ax, dx (load-form encoding)
C1c58:
sub ax, strict word 0x13
C1c5b:
mov es, ax
C1c5d:
mov word [0x3a2], ax
C1c60:
db 0x33,0xff ; xor di, di (load-form encoding)
C1c62:
cmp word [bp + 8], 0
C1c66:
je short C1c70
C1c68:
mov si, 0x1a9a
C1c6b:
mov cx, 0x98
C1c6e:
jmp short C1c76
C1c70:
mov si, 0x1b32
C1c73:
mov cx, 0xa5
C1c76:
push ds
C1c77:
mov ax, cs
C1c79:
mov ds, ax
C1c7b:
rep movsb
C1c7d:
pop ds
C1c7e:
mov di, 0x130
C1c81:
mov si, word [bp + 4]
C1c84:
mov cx, word [0x3a4]
C1c88:
rep movsb
C1c8a:
mov cx, word [0x1f8]
C1c8e:
add cx, 0x10
C1c91:
cmp word [bp + 8], 0
C1c95:
je short C1cb7
C1c97:
mov ax, word [bp + 0xa]
C1c9a:
db 0x3,0xc1 ; add ax, cx (load-form encoding)
C1c9c:
mov word es:[0x90], ax
C1ca0:
mov ax, word [bp + 0xc]
C1ca3:
mov word es:[0x92], ax
C1ca7:
mov ax, word [bp + 0xe]
C1caa:
db 0x3,0xc1 ; add ax, cx (load-form encoding)
C1cac:
mov word es:[0x94], ax
C1cb0:
mov ax, word [bp + 0x10]
C1cb3:
mov word es:[0x96], ax
C1cb7:
call far [0x210]
C1cbb:
db 0x8b,0xeb ; mov bp, bx (load-form encoding)
C1cbd:
mov ax, es
C1cbf:
mov dx, 0x130
C1cc2:
mov ss, ax
C1cc4:
db 0x8b,0xe2 ; mov sp, dx (load-form encoding)
C1cc6:
mov es, word [0x1f8]
C1cca:
mov bx, 0x100
C1ccd:
mov word es:[bx], cx
C1cd0:
mov word es:[bx + 2], cx
C1cd4:
mov ax, 0x4b03
C1cd7:
jmp far [0x3a0]
C1cdb:
push si
C1cdc:
push di
C1cdd:
push bp
C1cde:
mov bp, sp
C1ce0:
sub sp, 0x14
C1ce3:
push ax
C1ce4:
mov si, dx
C1ce6:
mov di, cx
C1ce8:
mov ax, word [si]
C1cea:
mov word [bp - 0x14], ax
C1ced:
mov ax, word [si + 2]
C1cf0:
mov word [bp - 0x12], ax
C1cf3:
mov ax, word [si + 4]
C1cf6:
mov word [bp - 0x10], ax
C1cf9:
mov ax, word [si + 6]
C1cfc:
mov word [bp - 0xe], ax
C1cff:
mov ax, word [si + 8]
C1d02:
mov word [bp - 0xa], ax
C1d05:
mov ax, word [si + 0xa]
C1d08:
mov word [bp - 8], ax
C1d0b:
mov ax, word [di + 6]
C1d0e:
mov word [bp - 6], ax
C1d11:
mov ax, word [di]
C1d13:
mov word [bp - 4], ax
C1d16:
mov ax, word [bp - 0x16]
C1d19:
lea dx, [bp - 0x14]
C1d1c:
call C1efb
C1d1f:
mov ax, word [bp - 0x14]
C1d22:
mov word [bx], ax
C1d24:
mov ax, word [bp - 0x12]
C1d27:
mov word [bx + 2], ax
C1d2a:
mov ax, word [bp - 0x10]
C1d2d:
mov word [bx + 4], ax
C1d30:
mov ax, word [bp - 0xe]
C1d33:
mov word [bx + 6], ax
C1d36:
mov ax, word [bp - 0xa]
C1d39:
mov word [bx + 8], ax
C1d3c:
mov ax, word [bp - 8]
C1d3f:
mov word [bx + 0xa], ax
C1d42:
mov ax, word [bp - 2]
C1d45:
xor ah, ah
C1d47:
and al, 1
C1d49:
mov word [bx + 0xc], ax
C1d4c:
mov ax, word [bp - 6]
C1d4f:
mov word [di + 6], ax
C1d52:
mov ax, word [bp - 4]
C1d55:
mov word [di], ax
C1d57:
mov ax, word [bp - 0x14]
C1d5a:
mov sp, bp
C1d5c:
pop bp
C1d5d:
pop di
C1d5e:
pop si
C1d5f:
ret
C1d60:
push cx
C1d61:
push bp
C1d62:
mov bp, sp
C1d64:
sub sp, 8
C1d67:
mov cx, ax
C1d69:
lea ax, [bp - 8]
C1d6c:
call C1f0f
C1d6f:
mov ax, cx
C1d71:
lea cx, [bp - 8]
C1d74:
call C1cdb
C1d77:
mov sp, bp
C1d79:
pop bp
C1d7a:
pop cx
C1d7b:
ret
C1d7c:
push si
C1d7d:
push di
C1d7e:
push es
C1d7f:
push bp
C1d80:
mov bp, sp
C1d82:
mov si, dx
C1d84:
mov es, bx
C1d86:
mov di, cx
C1d88:
mov cx, word [bp + 0xa]
C1d8b:
push ds
C1d8c:
mov ds, ax
C1d8e:
shr cx, 1
C1d90:
repne movsw
C1d92:
adc cx, cx
C1d94:
repne movsb
C1d96:
pop ds
C1d97:
mov sp, bp
C1d99:
pop bp
C1d9a:
pop es
C1d9b:
pop di
C1d9c:
pop si
C1d9d:
ret 2
C1da0:
mov ax, word [0x3a6]
C1da3:
ret
C1da4:
mov ax, 0x226
C1da7:
call C10ac
C1daa:
mov ax, 0x234
C1dad:
call C10ac
C1db0:
mov ax, 0x242
C1db3:
call C10ac
C1db6:
mov ax, 0x250
C1db9:
call C10ac
C1dbc:
mov ax, 0x25e
C1dbf:
call C10ac
C1dc2:
push bx
C1dc3:
push cx
C1dc4:
push dx
C1dc5:
xor cx, cx
C1dc7:
mov bx, 0x26c
C1dca:
mov dx, 5
C1dcd:
jmp short C1ddf
C1dcf:
test byte [bx + 6], 3
C1dd3:
je short C1ddb
C1dd5:
mov ax, bx
C1dd7:
call C1f27
C1dda:
inc cx
C1ddb:
add bx, 0xe
C1dde:
inc dx
C1ddf:
cmp dx, word [0x370]
C1de3:
jb short C1dcf
C1de5:
mov ax, cx
C1de7:
pop dx
C1de8:
pop cx
C1de9:
pop bx
C1dea:
ret
C1deb:
push bx
C1dec:
mov bx, ax
C1dee:
test byte [bx + 7], 0x20
C1df2:
jne short C1e0c
C1df4:
mov ax, word [bx + 8]
C1df7:
call C1159
C1dfa:
test ax, ax
C1dfc:
je short C1e0c
C1dfe:
or byte [bx + 7], 0x20
C1e02:
test byte [bx + 7], 7
C1e06:
jne short C1e0c
C1e08:
or byte [bx + 7], 2
C1e0c:
pop bx
C1e0d:
ret
C1e0e:
mov ax, 0xffff
C1e11:
push bx
C1e12:
push cx
C1e13:
push dx
C1e14:
push si
C1e15:
mov si, ax
C1e17:
xor cx, cx
C1e19:
mov bx, 0x226
C1e1c:
xor dx, dx
C1e1e:
jmp short C1e35
C1e20:
test word [bx + 6], si
C1e23:
je short C1e31
C1e25:
inc cx
C1e26:
test byte [bx + 7], 0x10
C1e2a:
je short C1e31
C1e2c:
mov ax, bx
C1e2e:
call C10ac
C1e31:
add bx, 0xe
C1e34:
inc dx
C1e35:
cmp dx, word [0x370]
C1e39:
jb short C1e20
C1e3b:
mov ax, cx
C1e3d:
pop si
C1e3e:
pop dx
C1e3f:
pop cx
C1e40:
pop bx
C1e41:
ret
C1e42:
push cx
C1e43:
push si
C1e44:
push di
C1e45:
push bp
C1e46:
mov bp, sp
C1e48:
push ax
C1e49:
mov si, ax
C1e4b:
mov word [bp - 2], dx
C1e4e:
mov di, bx
C1e50:
mov bx, ax
C1e52:
shl bx, 1
C1e54:
test byte [bx + 0x372], 0x80
C1e59:
je short C1e76
C1e5b:
mov bx, si
C1e5d:
xor dx, dx
C1e5f:
xor cx, cx
C1e61:
mov al, 2
C1e63:
mov ah, 0x42
C1e65:
int 0x21
C1e67:
rcl dx, 1
C1e69:
ror dx, 1
C1e6b:
mov bx, ax
C1e6d:
test dx, dx
C1e6f:
jge short C1e76
C1e71:
call C0a1c
C1e74:
jmp short C1e9a
C1e76:
mov bx, si
C1e78:
mov dx, word [bp - 2]
C1e7b:
mov cx, di
C1e7d:
mov ah, 0x40
C1e7f:
int 0x21
C1e81:
sbb dx, dx
C1e83:
mov bx, ax
C1e85:
mov cx, ax
C1e87:
test dx, dx
C1e89:
jl short C1e71
C1e8b:
cmp ax, di
C1e8d:
je short C1e98
C1e8f:
call C01cf
C1e92:
mov si, ax
C1e94:
mov word [si], 0xc
C1e98:
mov ax, cx
C1e9a:
mov sp, bp
C1e9c:
pop bp
C1e9d:
pop di
C1e9e:
pop si
C1e9f:
pop cx
C1ea0:
ret
C1ea1:
add ax, word [0x1f6]
C1ea5:
push bx
C1ea6:
push cx
C1ea7:
push dx
C1ea8:
push es
C1ea9:
mov dx, ax
C1eab:
cmp ax, word [0x200]
C1eaf:
jae short C1ebf
C1eb1:
call C01cf
C1eb4:
mov bx, ax
C1eb6:
mov word [bx], 5
C1eba:
mov ax, 0xffff
C1ebd:
jmp short C1ef6
C1ebf:
mov bx, ax
C1ec1:
mov cl, 4
C1ec3:
add bx, 0xf
C1ec6:
shr bx, cl
C1ec8:
test bx, bx
C1eca:
jne short C1ecf
C1ecc:
mov bx, 0x1000
C1ecf:
mov ax, ds
C1ed1:
cmp byte [0x1fc], 0
C1ed6:
jne short C1ee3
C1ed8:
mov ax, ss
C1eda:
sub ax, word [0x1f8]
C1ede:
add bx, ax
C1ee0:
mov ax, word [0x1f8]
C1ee3:
mov es, ax
C1ee5:
mov ah, 0x4a
C1ee7:
int 0x21
C1ee9:
db 0x1b,0xc0 ; sbb ax, ax (load-form encoding)
C1eeb:
test ax, ax
C1eed:
jne short C1eb1
C1eef:
mov ax, word [0x1f6]
C1ef2:
mov word [0x1f6], dx
C1ef6:
pop es
C1ef7:
pop dx
C1ef8:
pop cx
C1ef9:
pop bx
C1efa:
ret
C1efb:
push bx
C1efc:
push cx
C1efd:
push si
C1efe:
push di
C1eff:
push es
C1f00:
mov bx, ax
C1f02:
mov ax, dx
C1f04:
mov dx, ds
C1f06:
call C203a
C1f09:
pop es
C1f0a:
pop di
C1f0b:
pop si
C1f0c:
pop cx
C1f0d:
pop bx
C1f0e:
ret
C1f0f:
push bx
C1f10:
mov bx, ax
C1f12:
mov ax, cs
C1f14:
mov word [bx + 2], ax
C1f17:
mov ax, ds
C1f19:
mov word [bx + 6], ax
C1f1c:
mov ax, es
C1f1e:
mov word [bx], ax
C1f20:
mov ax, ss
C1f22:
mov word [bx + 4], ax
C1f25:
pop bx
C1f26:
ret
C1f27:
push bx
C1f28:
push dx
C1f29:
mov dx, ax
C1f2b:
test ax, ax
C1f2d:
je short C1f3b
C1f2f:
call C1fbf
C1f32:
mov bx, ax
C1f34:
mov ax, dx
C1f36:
call C23e1
C1f39:
jmp short C1f3e
C1f3b:
mov bx, 0xffff
C1f3e:
mov ax, bx
C1f40:
pop dx
C1f41:
pop bx
C1f42:
ret
C1f43:
add ax, strict word 0x30
C1f46:
cmp ax, strict word 0x39
C1f49:
jle short C1f4e
C1f4b:
add ax, strict word 0x27
C1f4e:
ret
C1f4f:
push bx
C1f50:
push cx
C1f51:
push si
C1f52:
push di
C1f53:
push bp
C1f54:
mov bp, sp
C1f56:
push ax
C1f57:
mov si, ax
C1f59:
mov word [bp - 2], dx
C1f5c:
call C23eb
C1f5f:
mov dx, ax
C1f61:
mov byte [si], 0x74
C1f64:
mov bx, 4
C1f67:
add bx, si
C1f69:
mov di, si
C1f6b:
jmp short C1f7d
C1f6d:
mov ax, dx
C1f6f:
xor ah, dh
C1f71:
and al, 0xf
C1f73:
call C1f43
C1f76:
mov byte [bx], al
C1f78:
mov cl, 4
C1f7a:
shr dx, cl
C1f7c:
dec bx
C1f7d:
cmp bx, di
C1f7f:
jne short C1f6d
C1f81:
mov byte [si + 5], 0x5f
C1f85:
mov cl, 4
C1f87:
mov ax, word [bp - 2]
C1f8a:
sar ax, cl
C1f8c:
xor ah, ah
C1f8e:
and al, 0xf
C1f90:
call C1f43
C1f93:
mov byte [si + 6], al
C1f96:
mov ax, word [bp - 2]
C1f99:
xor ah, ah
C1f9b:
and al, 0xf
C1f9d:
call C1f43
C1fa0:
mov byte [si + 7], al
C1fa3:
mov byte [si + 8], 0x2e
C1fa7:
mov byte [si + 9], 0x74
C1fab:
mov byte [si + 0xa], 0x6d
C1faf:
mov byte [si + 0xb], 0x70
C1fb3:
mov byte [si + 0xc], 0
C1fb7:
mov sp, bp
C1fb9:
pop bp
C1fba:
pop di
C1fbb:
pop si
C1fbc:
pop cx
C1fbd:
pop bx
C1fbe:
ret
C1fbf:
push bx
C1fc0:
push cx
C1fc1:
push dx
C1fc2:
push si
C1fc3:
push di
C1fc4:
push bp
C1fc5:
mov bp, sp
C1fc7:
sub sp, 0xe
C1fca:
mov si, ax
C1fcc:
cmp word [si + 6], 0
C1fd0:
jne short C1fd7
C1fd2:
mov ax, 0xffff
C1fd5:
jmp short C2031
C1fd7:
xor di, di
C1fd9:
test byte [si + 7], 0x10
C1fdd:
je short C1fe4
C1fdf:
call C10ac
C1fe2:
mov di, ax
C1fe4:
mov ax, si
C1fe6:
call C23ef
C1fe9:
mov bx, ax
C1feb:
cmp dx, -1
C1fee:
jne short C1ff5
C1ff0:
cmp ax, strict word 0xffff
C1ff3:
je short C1fff
C1ff5:
mov ax, word [si + 8]
C1ff8:
mov cx, dx
C1ffa:
xor dx, dx
C1ffc:
call C17fc
C1fff:
mov ax, word [si + 8]
C2002:
call C17cb
C2005:
or di, ax
C2007:
test byte [si + 6], 8
C200b:
je short C2018
C200d:
mov ax, word [si + 4]
C2010:
call C147b
C2013:
mov word [si + 4], 0
C2018:
test byte [si + 7], 8
C201c:
je short C202f
C201e:
mov dl, byte [si + 0xd]
C2021:
xor dh, dh
C2023:
lea ax, [bp - 0xe]
C2026:
call C1f4f
C2029:
lea ax, [bp - 0xe]
C202c:
call C2436
C202f:
mov ax, di
C2031:
mov sp, bp
C2033:
pop bp
C2034:
pop di
C2035:
pop si
C2036:
pop dx
C2037:
pop cx
C2038:
pop bx
C2039:
ret
C203a:
push bp
C203b:
push ds
C203c:
push dx
C203d:
push ax
C203e:
db 0x32,0xff ; xor bh, bh (load-form encoding)
C2040:
db 0x8b,0xcb ; mov cx, bx (load-form encoding)
C2042:
shl bx, 1
C2044:
db 0x3,0xd9 ; add bx, cx (load-form encoding)
C2046:
add bx, strict word 0x209f
C204a:
mov cx, cs
C204c:
mov es, cx
C204e:
call C207d
C2051:
push bx
C2052:
push ds
C2053:
push bp
C2054:
db 0x8b,0xec ; mov bp, sp (load-form encoding)
C2056:
lds bx, [bp + 6]
C2059:
pushf
C205a:
pop word [bx + 0x12]
C205d:
mov word [bx], ax
C205f:
mov word [bx + 4], cx
C2062:
mov word [bx + 6], dx
C2065:
mov word [bx + 0xa], si
C2068:
mov word [bx + 0xc], di
C206b:
pop word [bx + 8]
C206e:
pop word [bx + 0xe]
C2071:
pop word [bx + 2]
C2074:
mov word [bx + 0x10], es
C2077:
add sp, 4
C207a:
pop ds
C207b:
pop bp
C207c:
ret
C207d:
push es
C207e:
push bx
C207f:
mov ds, dx
C2081:
db 0x8b,0xd8 ; mov bx, ax (load-form encoding)
C2083:
push word [bx + 0xe]
C2086:
mov ax, word [bx]
C2088:
mov cx, word [bx + 4]
C208b:
mov dx, word [bx + 6]
C208e:
mov si, word [bx + 0xa]
C2091:
mov di, word [bx + 0xc]
C2094:
mov bp, word [bx + 8]
C2097:
mov es, word [bx + 0x10]
C209a:
mov bx, word [bx + 2]
C209d:
pop ds
C209e:
retf
C209f:
int 0
ret
int 1
ret
int 2
ret
int3
nop
ret
int 4
ret
int 5
ret
int 6
ret
int 7
ret
int 8
ret
int 9
ret
int 10
ret
int 11
ret
int 12
ret
int 13
ret
int 14
ret
int 15
ret
int 16
ret
int 17
ret
int 18
ret
int 19
ret
int 20
ret
int 21
ret
int 22
ret
int 23
ret
int 24
ret
int 25
ret
int 26
ret
int 27
ret
int 28
ret
int 29
ret
int 30
ret
int 31
ret
int 32
ret
int 33
ret
int 34
ret
int 35
ret
int 36
ret
jmp near C239f
jmp near C23a9
int 39
ret
int 40
ret
int 41
ret
int 42
ret
int 43
ret
int 44
ret
int 45
ret
int 46
ret
int 47
ret
int 48
ret
int 49
ret
int 50
ret
int 51
ret
int 52
ret
int 53
ret
int 54
ret
int 55
ret
int 56
ret
int 57
ret
int 58
ret
int 59
ret
int 60
ret
int 61
ret
int 62
ret
int 63
ret
int 64
ret
int 65
ret
int 66
ret
int 67
ret
int 68
ret
int 69
ret
int 70
ret
int 71
ret
int 72
ret
int 73
ret
int 74
ret
int 75
ret
int 76
ret
int 77
ret
int 78
ret
int 79
ret
int 80
ret
int 81
ret
int 82
ret
int 83
ret
int 84
ret
int 85
ret
int 86
ret
int 87
ret
int 88
ret
int 89
ret
int 90
ret
int 91
ret
int 92
ret
int 93
ret
int 94
ret
int 95
ret
int 96
ret
int 97
ret
int 98
ret
int 99
ret
int 100
ret
int 101
ret
int 102
ret
int 103
ret
int 104
ret
int 105
ret
int 106
ret
int 107
ret
int 108
ret
int 109
ret
int 110
ret
int 111
ret
int 112
ret
int 113
ret
int 114
ret
int 115
ret
int 116
ret
int 117
ret
int 118
ret
int 119
ret
int 120
ret
int 121
ret
int 122
ret
int 123
ret
int 124
ret
int 125
ret
int 126
ret
int 127
ret
int 128
ret
int 129
ret
int 130
ret
int 131
ret
int 132
ret
int 133
ret
int 134
ret
int 135
ret
int 136
ret
int 137
ret
int 138
ret
int 139
ret
int 140
ret
int 141
ret
int 142
ret
int 143
ret
int 144
ret
int 145
ret
int 146
ret
int 147
ret
int 148
ret
int 149
ret
int 150
ret
int 151
ret
int 152
ret
int 153
ret
int 154
ret
int 155
ret
int 156
ret
int 157
ret
int 158
ret
int 159
ret
int 160
ret
int 161
ret
int 162
ret
int 163
ret
int 164
ret
int 165
ret
int 166
ret
int 167
ret
int 168
ret
int 169
ret
int 170
ret
int 171
ret
int 172
ret
int 173
ret
int 174
ret
int 175
ret
int 176
ret
int 177
ret
int 178
ret
int 179
ret
int 180
ret
int 181
ret
int 182
ret
int 183
ret
int 184
ret
int 185
ret
int 186
ret
int 187
ret
int 188
ret
int 189
ret
int 190
ret
int 191
ret
int 192
ret
int 193
ret
int 194
ret
int 195
ret
int 196
ret
int 197
ret
int 198
ret
int 199
ret
int 200
ret
int 201
ret
int 202
ret
int 203
ret
int 204
ret
int 205
ret
int 206
ret
int 207
ret
int 208
ret
int 209
ret
int 210
ret
int 211
ret
int 212
ret
int 213
ret
int 214
ret
int 215
ret
int 216
ret
int 217
ret
int 218
ret
int 219
ret
int 220
ret
int 221
ret
int 222
ret
int 223
ret
int 224
ret
int 225
ret
int 226
ret
int 227
ret
int 228
ret
int 229
ret
int 230
ret
int 231
ret
int 232
ret
int 233
ret
int 234
ret
int 235
ret
int 236
ret
int 237
ret
int 238
ret
int 239
ret
int 240
ret
int 241
ret
int 242
ret
int 243
ret
int 244
ret
int 245
ret
int 246
ret
int 247
ret
int 248
ret
int 249
ret
int 250
ret
int 251
ret
int 252
ret
int 253
ret
int 254
ret
int 255
ret
C239f:
int 0x25
C23a1:
jae short C23a6
C23a3:
popf
C23a4:
stc
C23a5:
ret
C23a6:
popf
C23a7:
clc
C23a8:
ret
C23a9:
int 0x26
C23ab:
jae short C23b0
C23ad:
popf
C23ae:
stc
C23af:
ret
C23b0:
popf
C23b1:
clc
C23b2:
ret
C23b3:
push bx
C23b4:
mov bx, 0x226
C23b7:
xor ax, ax
C23b9:
jmp short C23ce
C23bb:
test byte [bx + 6], 3
C23bf:
jne short C23ca
C23c1:
mov word [bx + 6], 3
C23c6:
mov ax, bx
C23c8:
jmp short C23df
C23ca:
inc ax
C23cb:
add bx, 0xe
C23ce:
cmp ax, word [0x370]
C23d2:
jb short C23bb
C23d4:
call C01cf
C23d7:
mov bx, ax
C23d9:
mov word [bx], 0xa
C23dd:
xor ax, ax
C23df:
pop bx
C23e0:
ret
C23e1:
push bx
C23e2:
mov bx, ax
C23e4:
mov word [bx + 6], 0
C23e9:
pop bx
C23ea:
ret
C23eb:
mov ax, word [0x1f8]
C23ee:
ret
C23ef:
push bx
C23f0:
push cx
C23f1:
push si
C23f2:
mov bx, ax
C23f4:
mov ax, word [bx + 8]
C23f7:
call C2439
C23fa:
mov cx, ax
C23fc:
mov si, dx
C23fe:
cmp dx, -1
C2401:
jne short C2410
C2403:
cmp ax, strict word 0xffff
C2406:
jne short C2410
C2408:
mov ax, 0xffff
C240b:
mov dx, 0xffff
C240e:
jmp short C2432
C2410:
cmp word [bx + 2], 0
C2414:
je short C2432
C2416:
test byte [bx + 7], 0x10
C241a:
je short C2426
C241c:
mov ax, word [bx + 2]
C241f:
cwd
C2420:
add ax, cx
C2422:
adc dx, si
C2424:
jmp short C2432
C2426:
mov ax, word [bx + 2]
C2429:
cwd
C242a:
sub cx, ax
C242c:
mov ax, cx
C242e:
sbb si, dx
C2430:
mov dx, si
C2432:
pop si
C2433:
pop cx
C2434:
pop bx
C2435:
ret
C2436:
jmp near C2469
C2439:
push bx
C243a:
push cx
C243b:
mov bx, ax
C243d:
xor dx, dx
C243f:
xor cx, cx
C2441:
mov al, 1
C2443:
mov ah, 0x42
C2445:
int 0x21
C2447:
rcl dx, 1
C2449:
ror dx, 1
C244b:
mov bx, ax
C244d:
test dx, dx
C244f:
jge short C245c
C2451:
call C0a1c
C2454:
mov ax, 0xffff
C2457:
mov dx, 0xffff
C245a:
jmp short C2466
C245c:
xor dh, 0xc0
C245f:
sub ax, strict word 0
C2462:
sbb dx, strict word 0xc000
C2466:
pop cx
C2467:
pop bx
C2468:
ret
C2469:
push bx
C246a:
push dx
C246b:
mov dx, ax
C246d:
mov ah, 0x41
C246f:
int 0x21
C2471:
sbb dx, dx
C2473:
mov bx, ax
C2475:
test dx, dx
C2477:
jge short C247e
C2479:
call C0a1c
C247c:
jmp short C2480
C247e:
xor ax, ax
C2480:
pop dx
C2481:
pop bx
C2482:
ret
C2483:
times 13 db 0
stub_data:
times 32 db 1
dw 0
D0022:
db 'DOS4GPATH', 0
D002c:
db 'PATH', 0
D0031:
db 'dos4gw.exe', 0
D003c:
db 'dos4g.exe', 0
D0046:
db 'Stub exec failed:', 0
D0058:
db 'Error 0', 0
D0060:
db 'No such file or directory', 0
D007a:
db 'Argument list too big', 0
D0090:
db 'Exec format error', 0
D00a2:
db 'Bad file number', 0
D00b2:
db 'Not enough memory', 0
D00c4:
db 'Permission denied', 0
D00d6:
db 'File exists', 0
D00e2:
db 'Cross-device link', 0
D00f4:
db 'Invalid argument', 0
D0105:
db 'File table overflow', 0
D0119:
db 'Too many open files', 0
D012d:
db 'No space left on device', 0
D0145:
db 'Argument too large', 0
D0158:
db 'Result too large', 0
D0169:
db 'Resource deadlock would occur', 0
D0187:
db 'unknown error', 0
D0195:
db 0
D0196:
db 'PATH', 0
D019b:
db 0
D019c:
db '.com', 0
D01a1:
db '.exe', 0
D01a6:
db 'Not enough memory on exec', 13, 10, 0
; Environment-name pointers and errno-string pointers.
dw D0022-stub_data,D002c-stub_data,15
dw D0058-stub_data
dw D0060-stub_data
dw D007a-stub_data
dw D0090-stub_data
dw D00a2-stub_data
dw D00b2-stub_data
dw D00c4-stub_data
dw D00d6-stub_data
dw D00e2-stub_data
dw D00f4-stub_data
dw D0105-stub_data
dw D0119-stub_data
dw D012d-stub_data
dw D0145-stub_data
dw D0158-stub_data
dw D0169-stub_data
; Near exit callbacks.
times 4 dw C01f0-image_start
; Initialized runtime state and standard stream records.
dw 0x0 ; DS:01f0
dw 0x0 ; DS:01f2
dw 0x0 ; DS:01f4
dw 0x0 ; DS:01f6
dw 0x0 ; DS:01f8
dw 0x0 ; DS:01fa
dw 0xc00 ; DS:01fc
dw 0x0 ; DS:01fe
dw 0x0 ; DS:0200
dw 0x0 ; DS:0202
dw 0x0 ; DS:0204
dw 0x0 ; DS:0206
dw 0x0 ; DS:0208
dw 0x0 ; DS:020a
dw 0x0 ; DS:020c
dw 0x0 ; DS:020e
dw 0x0 ; DS:0210
dw 0x0 ; DS:0212
dw 0x0 ; DS:0214
dw 0x0 ; DS:0216
dw 0x0 ; DS:0218
dw 0x0 ; DS:021a
dw 0x0 ; DS:021c
dw 0x0 ; DS:021e
dw 0x0 ; DS:0220
dw 0x0 ; DS:0222
dw 0x100 ; DS:0224
dw 0x0 ; DS:0226
dw 0x0 ; DS:0228
dw 0x0 ; DS:022a
dw 0x1 ; DS:022c
dw 0x0 ; DS:022e
dw 0x0 ; DS:0230
dw 0x0 ; DS:0232
dw 0x0 ; DS:0234
dw 0x0 ; DS:0236
dw 0x0 ; DS:0238
dw 0x2 ; DS:023a
dw 0x1 ; DS:023c
dw 0x0 ; DS:023e
dw 0x0 ; DS:0240
dw 0x0 ; DS:0242
dw 0x0 ; DS:0244
dw 0x0 ; DS:0246
dw 0x2 ; DS:0248
dw 0x2 ; DS:024a
dw 0x0 ; DS:024c
dw 0x0 ; DS:024e
dw 0x0 ; DS:0250
dw 0x0 ; DS:0252
dw 0x0 ; DS:0254
dw 0x3 ; DS:0256
dw 0x3 ; DS:0258
dw 0x0 ; DS:025a
dw 0x0 ; DS:025c
dw 0x0 ; DS:025e
dw 0x0 ; DS:0260
dw 0x0 ; DS:0262
dw 0x2 ; DS:0264
dw 0x4 ; DS:0266
dw 0x0 ; DS:0268
dw 0x0 ; DS:026a
dw 0x0 ; DS:026c
dw 0x0 ; DS:026e
dw 0x0 ; DS:0270
dw 0x0 ; DS:0272
dw 0x0 ; DS:0274
dw 0x0 ; DS:0276
dw 0x0 ; DS:0278
dw 0x0 ; DS:027a
dw 0x0 ; DS:027c
dw 0x0 ; DS:027e
dw 0x0 ; DS:0280
dw 0x0 ; DS:0282
dw 0x0 ; DS:0284
dw 0x0 ; DS:0286
dw 0x0 ; DS:0288
dw 0x0 ; DS:028a
dw 0x0 ; DS:028c
dw 0x0 ; DS:028e
dw 0x0 ; DS:0290
dw 0x0 ; DS:0292
dw 0x0 ; DS:0294
dw 0x0 ; DS:0296
dw 0x0 ; DS:0298
dw 0x0 ; DS:029a
dw 0x0 ; DS:029c
dw 0x0 ; DS:029e
dw 0x0 ; DS:02a0
dw 0x0 ; DS:02a2
dw 0x0 ; DS:02a4
dw 0x0 ; DS:02a6
dw 0x0 ; DS:02a8
dw 0x0 ; DS:02aa
dw 0x0 ; DS:02ac
dw 0x0 ; DS:02ae
dw 0x0 ; DS:02b0
dw 0x0 ; DS:02b2
dw 0x0 ; DS:02b4
dw 0x0 ; DS:02b6
dw 0x0 ; DS:02b8
dw 0x0 ; DS:02ba
dw 0x0 ; DS:02bc
dw 0x0 ; DS:02be
dw 0x0 ; DS:02c0
dw 0x0 ; DS:02c2
dw 0x0 ; DS:02c4
dw 0x0 ; DS:02c6
dw 0x0 ; DS:02c8
dw 0x0 ; DS:02ca
dw 0x0 ; DS:02cc
dw 0x0 ; DS:02ce
dw 0x0 ; DS:02d0
dw 0x0 ; DS:02d2
dw 0x0 ; DS:02d4
dw 0x0 ; DS:02d6
dw 0x0 ; DS:02d8
dw 0x0 ; DS:02da
dw 0x0 ; DS:02dc
dw 0x0 ; DS:02de
dw 0x0 ; DS:02e0
dw 0x0 ; DS:02e2
dw 0x0 ; DS:02e4
dw 0x0 ; DS:02e6
dw 0x0 ; DS:02e8
dw 0x0 ; DS:02ea
dw 0x0 ; DS:02ec
dw 0x0 ; DS:02ee
dw 0x0 ; DS:02f0
dw 0x0 ; DS:02f2
dw 0x0 ; DS:02f4
dw 0x0 ; DS:02f6
dw 0x0 ; DS:02f8
dw 0x0 ; DS:02fa
dw 0x0 ; DS:02fc
dw 0x0 ; DS:02fe
dw 0x0 ; DS:0300
dw 0x0 ; DS:0302
dw 0x0 ; DS:0304
dw 0x0 ; DS:0306
dw 0x0 ; DS:0308
dw 0x0 ; DS:030a
dw 0x0 ; DS:030c
dw 0x0 ; DS:030e
dw 0x0 ; DS:0310
dw 0x0 ; DS:0312
dw 0x0 ; DS:0314
dw 0x0 ; DS:0316
dw 0x0 ; DS:0318
dw 0x0 ; DS:031a
dw 0x0 ; DS:031c
dw 0x0 ; DS:031e
dw 0x0 ; DS:0320
dw 0x0 ; DS:0322
dw 0x0 ; DS:0324
dw 0x0 ; DS:0326
dw 0x0 ; DS:0328
dw 0x0 ; DS:032a
dw 0x0 ; DS:032c
dw 0x0 ; DS:032e
dw 0x0 ; DS:0330
dw 0x0 ; DS:0332
dw 0x0 ; DS:0334
dw 0x0 ; DS:0336
dw 0x0 ; DS:0338
dw 0x0 ; DS:033a
dw 0x0 ; DS:033c
dw 0x61 ; DS:033e
dw 0x900 ; DS:0340
dw 0x101 ; DS:0342
dw 0x60b ; DS:0344
dw 0x504 ; DS:0346
dw 0x505 ; DS:0348
dw 0x302 ; DS:034a
dw 0xffff ; DS:034c
dw 0x8ff ; DS:034e
dw 0x806 ; DS:0350
dw 0xff01 ; DS:0352
dw 0x0 ; DS:0354
dw 0x0 ; DS:0356
dw 0x0 ; DS:0358
dw 0x0 ; DS:035a
dw 0x0 ; DS:035c
dw 0x368 ; DS:035e
dw 0x0 ; DS:0360
dw 0xffff ; DS:0362
dw 0x0 ; DS:0364
dw 0x0 ; DS:0366
dw 0x0 ; DS:0368
dw 0x368 ; DS:036a
dw 0x368 ; DS:036c
dw 0x10 ; DS:036e
dw 0x14 ; DS:0370
dw 0x1 ; DS:0372
dw 0x2 ; DS:0374
dw 0x2 ; DS:0376
dw 0x3 ; DS:0378
dw 0x2 ; DS:037a
dw 0x0 ; DS:037c
dw 0x0 ; DS:037e
dw 0x0 ; DS:0380
dw 0x0 ; DS:0382
dw 0x0 ; DS:0384
dw 0x0 ; DS:0386
dw 0x0 ; DS:0388
dw 0x0 ; DS:038a
dw 0x0 ; DS:038c
dw 0x0 ; DS:038e
dw 0x0 ; DS:0390
dw 0x0 ; DS:0392
dw 0x0 ; DS:0394
dw 0x0 ; DS:0396
dw 0x0 ; DS:0398
dw 0x0 ; DS:039a
dw 0x2 ; DS:039c
dw 0x13 ; DS:039e
dw 0x0 ; DS:03a0
dw 0x0 ; DS:03a2
dw 0x0 ; DS:03a4
dw 0x0 ; DS:03a6
dw 0x0 ; DS:03a8
; Initialization records: state, priority, near code offset, reserved.
db 0,32
dw C0891-image_start,0
db 0,32
dw C0b36-image_start,0
db 0,32
dw C148e-image_start,0
db 0,32
dw C0fed-image_start,0
times 6 db 0
