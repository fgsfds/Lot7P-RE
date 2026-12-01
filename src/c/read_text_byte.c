#include "stream.h"
extern int lot7p_read_unbuffered_byte(struct stream *stream);
/* Empty register identity; EAX is conservatively unavailable afterward. */
int text_first_byte(int);
#pragma aux text_first_byte = parm [ebx] value [ebx] modify exact [eax]
int lot7p_read_text_byte(struct stream *stream)
{
    int first, value;
    unsigned char byte;
    --stream->count;
    if ((long)stream->count < 0)
        first = text_first_byte(lot7p_read_unbuffered_byte(stream));
    else {
        byte = *stream->cursor++;
        first = text_first_byte(byte);
    }
    value = first;
    if (first == 13) {
        --stream->count;
        if ((long)stream->count < 0)
            value = lot7p_read_unbuffered_byte(stream);
        else {
            byte = *stream->cursor++;
            value = byte;
        }
    }
    if (value == 26) {
        value = -1;
        ((unsigned char *)&stream->flags)[0] |= 0x10;
    }
    return value;
}
