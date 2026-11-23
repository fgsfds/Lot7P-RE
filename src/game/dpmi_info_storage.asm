bits 32

; Zero-filled code-object storage surrounding the DPMI memory-information buffer.
; Align the information buffer to a code-object offset divisible by sixteen;
; the following fifty zero bytes include its reserved tail. Padding varies by executable.
dpmi_info_storage:
    times ((16 - (CODE_BASE & 15)) & 15) db 0
.information_and_tail:
    times 50 db 0
