bits 32

; Five dword span-state fields and one byte rotation state, initialized to zero.
renderer_span_state:
.saved_esi: dd 0
.saved_ebx: dd 0
.saved_edi: dd 0
.step_esi: dd 0
.step_edx: dd 0
.rotation_state: db 0
