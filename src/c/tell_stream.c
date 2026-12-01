/* Logical positions retain unsigned 32-bit wrapping and the all-ones error. */
#include "stream.h"
extern unsigned long lot7p_tell_handle(int handle);
unsigned long lot7p_tell_stream(struct stream *stream)
{
    unsigned long result = lot7p_tell_handle(stream->handle);
    if (result != 0xffffffffUL && stream->count) {
        if (((unsigned char *)&stream->flags)[1] & 0x10)
            return stream->count + result;
        result -= stream->count;
    }
    return result;
}