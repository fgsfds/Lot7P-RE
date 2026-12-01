#include "stream.h"
extern int *lot7p_errno_address(void);
extern int lot7p_read_unbuffered_byte(struct stream *stream);
int lot7p_read_stream_byte(struct stream *stream)
{
    int value;
    unsigned char byte;
    if (!(((unsigned char *)&stream->flags)[0] & 1)) {
        *lot7p_errno_address() = 4;
        value = -1;
        ((unsigned char *)&stream->flags)[0] |= 0x20;
    } else {
        --stream->count;
        if ((long)stream->count < 0)
            value = lot7p_read_unbuffered_byte(stream);
        else {
            byte = *stream->cursor;
            value = byte;
            ++stream->cursor;
        }
    }
    if (!(((unsigned char *)&stream->flags)[0] & 0x40)) {
        if (value == 13) {
            --stream->count;
            if ((long)stream->count < 0)
                value = lot7p_read_unbuffered_byte(stream);
            else {
                byte = *stream->cursor;
                value = byte;
                ++stream->cursor;
            }
        }
        if (value == 26) {
            value = -1;
            ((unsigned char *)&stream->flags)[0] |= 0x10;
        }
    }
    return value;
}
