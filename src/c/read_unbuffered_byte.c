#include "stream.h"
extern unsigned long lot7p_refill_stream(struct stream *stream);
int lot7p_read_unbuffered_byte(struct stream *stream)
{
    unsigned char byte;
    if (!lot7p_refill_stream(stream))
        return -1;
    --stream->count;
    ++stream->cursor;
    byte = stream->cursor[-1];
    return byte;
}
