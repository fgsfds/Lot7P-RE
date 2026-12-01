/* Empty identities constrain the incoming byte and the widened table index. */
unsigned char lot7p_space_index_byte(unsigned char);
#pragma aux lot7p_space_index_byte = parm [dl] value [dl] modify exact []
unsigned lot7p_space_index_word(unsigned);
#pragma aux lot7p_space_index_word = parm [edx] value [edx] modify exact []

/* Empty register identity; supplies no machine instructions. */
unsigned lot7p_decimal_accumulator(unsigned);
#pragma aux lot7p_decimal_accumulator = parm [ebx] value [ebx] modify exact []
extern const unsigned char lot7p_character_class[257];
typedef char lot7p_integer_word[(sizeof(int) == 4 && sizeof(unsigned) == 4 &&
    (int)0x80000000U == (-2147483647 - 1)) ? 1 : -1];
int lot7p_ascii_to_integer(const unsigned char *text)
{
    unsigned char sign;
    unsigned value;
    while (lot7p_character_class[lot7p_space_index_word(lot7p_space_index_byte((unsigned char)(*text + 1)))] & 2)
        ++text;
    sign = *text;
    if (sign == '+' || sign == '-')
        ++text;
    value = lot7p_decimal_accumulator(0);
    while (lot7p_character_class[(unsigned char)(*text + 1)] & 0x20) {
        value = value * 10 + *text++;
        value -= '0';
    }
    if (sign == '-')
        value = 0U - value;
    return (int)value;
}
