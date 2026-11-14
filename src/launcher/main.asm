bits 16
org 0x426f

%define stack_limit 0x12fc
%define read_setup_status 0x4116
%define report_summary 0x4045
%define spawn 0x2706
%define print 0x37e8
%define runtime_exit 0x0644
%define stack_overflow 0x276f
%define prologue_path 0x1064
%define prologue_argv0 0x1071
%define prologue_env 0x107e
%define dos4g_quiet 0x1085
%define campaign_path 0x1091
%define campaign_argv0 0x109e
%define campaign_env 0x10ab
%define dos4g_reset 0x10b2

main:
    push bp
    db 0x8b, 0xec       ; mov bp, sp with Borland's opcode direction
    push si
    cmp [stack_limit], sp
    ja short .stack_ok
    call 0:stack_overflow
.stack_ok:
    db 0x33, 0xf6       ; xor si, si
    inc si
    mov si, 3
    push cs
    call read_setup_status

.prologue:
    push ds
    push strict word prologue_env
    push ds
    push strict word prologue_argv0
    push ds
    push strict word prologue_path
    push byte 0
    call 0:spawn
    add sp, byte 14
    db 0x8b, 0xf0       ; mov si, ax
    cmp si, byte 99
    jne short .report_prologue_status
    jmp short .exit

.report_prologue_status:
    push ds
    push strict word dos4g_quiet
    call 0:print
    add sp, byte 4
    push cs
    call read_setup_status
    cmp ax, strict word 9
    jne short .campaign
    jmp short .text_mode

.campaign:
    push ds
    push strict word campaign_env
    push ds
    push strict word campaign_argv0
    push ds
    push strict word campaign_path
    push byte 0
    call 0:spawn
    add sp, byte 14
    db 0x8b, 0xf0       ; mov si, ax
    cmp si, byte 99
    jne short .report_campaign_status
    jmp short .exit

.report_campaign_status:
    push cs
    call read_setup_status
    cmp ax, strict word 2
    jne short .text_mode
    jmp short .prologue

.text_mode:
    mov ax, 3
    int 0x10
    push cs
    call report_summary

.exit:
    push ds
    push strict word dos4g_reset
    call 0:print
    add sp, byte 4
    push byte 0
    call 0:runtime_exit
    add sp, byte 2
    pop si
    pop bp
    retf

    times 6 db 0
