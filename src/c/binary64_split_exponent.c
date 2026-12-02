/* Private binary64 bit-field split used by the floating decimal formatter.
 * Target: little-endian IEEE binary64 and 16-bit words.  The formatter
 * excludes unordered inputs before this call; this is not a general frexp.
 * Stack arguments, callee cleanup (12 bytes), native ST0 result, GP preserved.
 */
union lot7p_binary64_words { double number; unsigned short word[4]; };
typedef char binary64_model[(sizeof(union lot7p_binary64_words)==8 && sizeof(double)==8 && sizeof(unsigned short)==2 && sizeof(int)==4 && sizeof(void*)==4) ? 1 : -1];
double lot7p_split_binary64_exponent(double,int *);
#pragma aux lot7p_split_binary64_exponent parm routine [] value [8087] modify exact []
/* Original formatter path excludes unordered inputs before this private helper. */
double lot7p_split_binary64_exponent(double number,int *output)
{
    union lot7p_binary64_words bits;
    int exponent=0;
    bits.number=number;
    if (number!=0.0) {
        exponent=bits.word[3]&0x7ff0;
        bits.word[3]&=0x800f;
        exponent>>=4;
        bits.word[3]|=0x3fe0;
        exponent-=1022;
    }
    *output=exponent;
    return bits.number;
}
