bits 32

; Open shared stream.
; Allocate a stream slot and delegate opening when allocation succeeds.
open_shared_stream:
    push ecx
    push esi
    mov esi, eax
    xor eax, eax
    call ALLOCATE_STREAM_SLOT
    mov ecx, eax
    test eax, eax
    je short .return
    mov eax, esi
    call OPEN_STREAM_HANDLE
.return:
    pop esi
    pop ecx
    ret
