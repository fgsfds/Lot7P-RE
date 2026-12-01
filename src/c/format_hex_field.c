/* Reconstructed in-place hexadecimal field: width 4 requires a value <=0xffff;
   width 8 permits any 32-bit value. Buffer storage must cover width+1 bytes.
   Indices stay in -1..7; only nonnegative values are used as subscripts. */
typedef char hex_field_widths[(sizeof(int)==4 && sizeof(unsigned long)==4 && sizeof(char*)==4) ? 1 : -1];
extern char *lot7p_signed_integer_to_string(unsigned long,char *,unsigned);
/* Conservative ESI clobber recovers the original parameter homes. */
#pragma aux lot7p_signed_integer_to_string parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx esi]
unsigned _inline_strlen(const char *);
void lot7p_format_hex_field(unsigned long value,char *buffer,int width)
{
    int length,index;
    lot7p_signed_integer_to_string(value,buffer,16);
    length=_inline_strlen(buffer);
    index=width-1;
    goto check_digits;
copy_digit:
    buffer[index--]=buffer[--length];
check_digits:
    if (length!=0)
        goto copy_digit;
    while (index>=0)
        buffer[index--]='0';
    buffer[width]=0;
}
