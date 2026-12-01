/* Preserve the upper address component and halve the low 18 bits. */
typedef char address_word_model[(sizeof(unsigned long)==4 && sizeof(long)==4) ? 1 : -1];
/* This identity fixes register allocation without emitting instructions. */
long address_lower_eax(long);
#pragma aux address_lower_eax = parm [eax] value [eax] modify exact []
unsigned long lot7p_voice_support_35a80(unsigned long value)
{
    long lower=address_lower_eax((long)(value & 0x3ffffUL));
    unsigned long upper=value & 0xfffc0000UL;
    return (unsigned long)(lower >> 1) | upper;
}
/* The unplaced companion supplies the original one-byte function alignment. */
int lot7p_voice_address_half_end(void) { return 0; }
