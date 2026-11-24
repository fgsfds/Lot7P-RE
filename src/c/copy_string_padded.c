char *lot7p_copy_string_padded(char *destination, const char *source, unsigned long count)
{
    char *result = destination;
    goto more_bytes;
copy_byte:
    if (*source == 0)
        goto pad_zeroes;
    --count;
    *destination++ = *source++;
more_bytes:
    if (count)
        goto copy_byte;
pad_zeroes:
    while (count) {
        --count;
        *destination++ = 0;
    }
    return result;
}
