; Approximate sqrt(abs(EAX)) using SQRT_TABLE. Clobbers ECX.
%macro lookup_sqrt_abs 1
    or eax, eax
    jz short %1
    jns short %%lookup
    neg eax
%%lookup:
    bsr ecx, eax
    cmp ecx, 0xb
    jnl short %%rescale
    mov eax, [eax * 4 + SQRT_TABLE]
    shr eax, byte 0xa
    jmp near %1
%%rescale:
    sub cl, 0x9
    and cl, 0xfe
    shr eax, cl
    mov eax, [eax * 4 + SQRT_TABLE]
    shr cl, 1
    shl eax, cl
    shr eax, byte 0xa
%endmacro
