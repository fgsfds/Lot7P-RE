/* Both 32-bit absolute-value entries preserve LONG_MIN's bit pattern. */
unsigned long lot7p_absolute(long value)
{
    if (value < 0)
        return 0UL - (unsigned long)value;
    return (unsigned long)value;
}
