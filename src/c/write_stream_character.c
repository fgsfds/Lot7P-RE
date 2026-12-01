#include "stream.h"
extern int *lot7p_errno_address(void);
extern void lot7p_allocate_stream_buffer(struct stream *);
extern int lot7p_flush_stream(struct stream *);
#pragma aux lot7p_errno_address value [eax] modify exact [eax]
#pragma aux lot7p_allocate_stream_buffer parm [eax] modify exact [eax]
#pragma aux lot7p_flush_stream parm [eax] value [eax] modify exact [eax]
int lot7p_write_text_byte(int value, struct stream *stream)
{
    unsigned long mask;
    int result;
    if (!(((unsigned char *)&stream->flags)[0] & 2)) {
        *lot7p_errno_address() = 4;
        result = -1;
        ((unsigned char *)&stream->flags)[0] |= 0x20;
        goto done;
    }
    if (!stream->buffer)
        lot7p_allocate_stream_buffer(stream);
    mask = 0x400UL;
    if (value == 10) {
        mask = 0x600UL;
        if (!(((unsigned char *)&stream->flags)[0] & 0x40)) {
            ((unsigned char *)&stream->flags)[1] |= 0x10;
            *stream->cursor = 13;
            ++stream->cursor;
            ++stream->count;
            if (stream->count == stream->capacity && lot7p_flush_stream(stream)) {
failed:
                result = -1;
                goto done;
            }
        }
    }
    ((unsigned char *)&stream->flags)[1] |= 0x10;
    *stream->cursor = (unsigned char)value;
    ++stream->cursor;
    ++stream->count;
    if ((stream->flags & mask) || stream->count == stream->capacity)
        if (lot7p_flush_stream(stream))
            goto failed;
    result = (unsigned char)value;
done:
    return result;
}
