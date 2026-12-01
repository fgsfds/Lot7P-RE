#include "stream.h"
extern int lot7p_read_stream_byte(struct stream *);
#pragma aux lot7p_read_stream_byte parm [eax] value [eax] modify exact [eax]
typedef char lot7p_line_signed_view[(sizeof(unsigned) == 4 && sizeof(int) == 4 &&
    (int)0xffffffffU == -1 && (int)0x80000000U == (-2147483647 - 1)) ? 1 : -1];
/* The fourth argument captures the original incoming ECX value when no read
   occurs. The original entry preserves ECX and may update EDX. */
char *lot7p_read_stream_line(char *, unsigned, struct stream *, int);
#pragma aux lot7p_read_stream_line parm [eax] [edx] [ebx] [ecx] value [eax] modify exact [eax edx]
char *lot7p_read_stream_line(char *output, unsigned limit, struct stream *stream,
                            int value)
{
    unsigned long saved = stream->flags & 0x30UL;
    char *cursor = output;
    ((unsigned char *)&stream->flags)[0] &= 0xcf;
    while ((int)--limit > 0) {
        value = lot7p_read_stream_byte(stream);
        if (value == -1)
            break;
        *cursor++ = (char)value;
        if ((unsigned char)value == 10)
            break;
    }
    if (value == -1 && (cursor == output ||
            (((unsigned char *)&stream->flags)[0] & 0x20)))
        output = 0;
    else
        *cursor = 0;
    stream->flags |= saved;
    return output;
}
