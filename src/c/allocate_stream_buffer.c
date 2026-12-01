/* Preserve runtime buffer policy and byte-width stream flag updates. */
#include "stream.h"
extern void lot7p_initialize_stream_mode(struct stream *);
extern void *lot7p_allocate_memory(unsigned long);
void lot7p_allocate_stream_buffer(struct stream *stream)
{
    lot7p_initialize_stream_mode(stream);
    if (!stream->capacity) {
        if (((unsigned char *)&stream->flags)[1] & 2)
            stream->capacity = 0x86;
        else if (((unsigned char *)&stream->flags)[1] & 4)
            stream->capacity = 1;
        else
            stream->capacity = 0x1000;
    }
    stream->buffer = lot7p_allocate_memory(stream->capacity);
    if (!stream->buffer) {
        ((unsigned char *)&stream->flags)[1] &= 0xf8;
        ((unsigned char *)&stream->flags)[1] |= 4;
        stream->buffer = &stream->tiny_buffer;
        stream->capacity = 1;
    } else {
        ((unsigned char *)&stream->flags)[0] |= 8;
    }
    stream->cursor = stream->buffer;
    stream->count = 0;
}