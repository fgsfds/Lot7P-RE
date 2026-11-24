/* The pinned 32-bit compiler preserves bits in unsigned-to-signed conversion. */
typedef char lot7p_signed_word_model[
    (sizeof(long) == 4 && sizeof(unsigned long) == 4 &&
     (long)0x80000000UL == (-2147483647L - 1L)) ? 1 : -1];
/* Valid base 2..36; caller supplies capacity including sign and NUL. */
extern char *lot7p_unsigned_integer_to_string(unsigned long, char *, unsigned int);
/* The qualified unsigned callee preserves ECX. */
#pragma aux lot7p_unsigned_integer_to_string modify [eax ebx edx]
char *lot7p_signed_integer_to_string(unsigned long value, char *destination, unsigned int base)
{
    char *result = destination;
    if (base == 10 && (long)value < 0) {
        value = 0UL - value;
        *destination++ = '-';
    }
    lot7p_unsigned_integer_to_string(value, destination, base);
    return result;
}
