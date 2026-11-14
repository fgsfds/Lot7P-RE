bits 32

    jmp short startup
    db 'WATCOM C/C++32 Run-Time system. (c) Copyright by WATCOM International Corp. 1988-1993. All rights reserved.'
    times 3 db 0x90
    dw 3, 0, 0
    db 'con', 0

startup:
    sti
    and esp, byte -4
    db 0x8b, 0xdc       ; mov ebx, esp
