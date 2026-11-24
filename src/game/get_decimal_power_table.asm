bits 32

; Return the address of the high-word-first decimal power table in EDI, retaining the caller return address.
get_decimal_power_table:
    call .capture_table_address
.powers:
    dd 0, 0 ; initial zero record
%assign power 1
%rep 20
    dd (power >> 32)&0xffffffff, power&0xffffffff ; high dword, low dword
%assign power power*10
%endrep
    dd 0xffffffff, 0xffffffff ; upper sentinel
.capture_table_address:
    pop edi
    ret
