#include "stream.h"
extern void lot7p_allocate_stream_buffer(struct stream *stream);
extern int lot7p_flush_streams_with_flags(unsigned long flags);
extern int lot7p_read_console_input(void);
extern unsigned long lot7p_read_stream_handle(int handle, void *buffer, unsigned long count);
unsigned long lot7p_refill_stream(struct stream *stream)
{
    int result;
    unsigned long count;
    if (!stream->buffer)
        lot7p_allocate_stream_buffer(stream);
    if ((((unsigned char *)&stream->flags)[1] & 0x20) &&
        (((unsigned char *)&stream->flags)[1] & 6))
        lot7p_flush_streams_with_flags(0x2000UL);
    ((unsigned char *)&stream->flags)[0] &= 0xfb;
    stream->cursor = stream->buffer;
    if ((stream->flags & 0x2400UL) == 0x2400UL && stream->handle == 0) {
        stream->count = 0;
        result = lot7p_read_console_input();
        if (result != -1) {
            *stream->cursor = (unsigned char)result;
            stream->count = 1;
        }
    } else {
        if (((unsigned char *)&stream->flags)[1] & 4)
            count = 1;
        else
            count = stream->capacity;
        stream->count = lot7p_read_stream_handle(stream->handle, stream->cursor, count);
    }
    if ((long)stream->count <= 0) {
        if (!stream->count)
            ((unsigned char *)&stream->flags)[0] |= 0x10;
        else {
            ((unsigned char *)&stream->flags)[0] |= 0x20;
            stream->count = 0;
        }
    }
    return stream->count;
}
