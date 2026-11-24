bits 32

; Runtime padding 5.
; One campaign zero byte is absent in both prologue builds after their extra formatter code.
runtime_padding_5:
%if !PROLOGUE
    db 0
%endif
