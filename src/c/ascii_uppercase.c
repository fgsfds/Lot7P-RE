/* Preserve every input except ASCII lowercase letters. */
long lot7p_ascii_uppercase(long value)
{
    if (value >= 0x61L && value <= 0x7aL)
        value -= 0x20L;
    return value;
}
