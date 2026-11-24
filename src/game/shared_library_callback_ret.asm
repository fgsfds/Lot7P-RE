bits 32

; The patched editions retain an extra RET after the callback forwarding jump.
shared_library_callback_ret:
%if PATCHED
    ret
%endif
