/* Watcom 386 uses 32-bit two's-complement long conversions. */
unsigned long lot7p_hex_digit(long value)
{
    unsigned long digit = (unsigned long)value + 0x30UL;
    if ((long)digit > 0x39L)
        digit += 0x27UL;
    return digit;
}
