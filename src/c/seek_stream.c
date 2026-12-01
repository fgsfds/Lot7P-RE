#include "stream.h"
extern int lot7p_flush_stream(struct stream *);
extern int *lot7p_errno_address(void);
extern unsigned long lot7p_seek_handle(int, unsigned long, int);
extern void lot7p_allocate_stream_buffer(struct stream *);
extern unsigned long lot7p_refill_stream(struct stream *);
extern unsigned long lot7p_tell_stream(struct stream *);
extern unsigned long lot7p_tell_handle(int);
/* Empty EDI identity retains the original position-copy contract. */
unsigned long seek_position(unsigned long);
#pragma aux seek_position = parm [edi] value [edi] modify exact []
/* Offset and flat-pointer updates use wrapped 32-bit words; comparisons use
   the pinned Watcom signed view rather than overflowing signed arithmetic. */
typedef char lot7p_seek_signed_view[((long)0xffffffffUL == -1L &&
    (long)0x80000000UL < 0L) ? 1 : -1];
int lot7p_seek_stream(struct stream *stream, unsigned long offset, int origin)
{
    unsigned long old_position, position, result;
    if (((unsigned char *)&stream->flags)[0] & 2) {
        if (!origin && (long)offset < 0) {
            if (((unsigned char *)&stream->flags)[1] & 0x10)
                lot7p_flush_stream(stream);
invalid_seek:
            *lot7p_errno_address() = 9;
            return -1;
        }
        if (((unsigned char *)&stream->flags)[1] & 0x10)
            lot7p_flush_stream(stream);
        else {
            if (origin == 1)
                offset -= stream->count;
            /* A newly allocated append stream can carry untouched buffer bits. */
            stream->cursor_bytes = stream->buffer_bytes;
            stream->count = 0;
        }
        ((unsigned char *)&stream->flags)[0] &= 0xef;
        result = lot7p_seek_handle(stream->handle, offset, origin);
        if (result != 0xffffffffUL)
            goto success;
        return (int)result;
    }
    if (!stream->buffer)
        lot7p_allocate_stream_buffer(stream);
    if (!stream->count && !(((unsigned char *)&stream->flags)[1] & 0x20))
        lot7p_refill_stream(stream);
    if (((unsigned char *)&stream->flags)[0] & 4)
        goto seek_needed;
    if (origin == 1 && (long)offset > 0 && (long)offset < (long)stream->count) {
        stream->cursor = (unsigned char *)((unsigned long)stream->cursor + offset);
        stream->count -= offset;
        return 0;
    }
    old_position = position = seek_position(lot7p_tell_stream(stream));
    if (position == 0xffffffffUL)
        goto invalid_seek;
    switch (origin) {
    case 1:
        offset += position;
        origin = 0;
        /* Fall through: the current-relative offset is now absolute. */
    case 0:
        if ((long)offset >= 0)
            goto reuse_buffer;
        goto invalid_seek;
    case 2:
        result = lot7p_seek_handle(stream->handle, offset, origin);
        if (result == 0xffffffffUL)
            return (int)result;
        offset = lot7p_tell_handle(stream->handle);
        break;
    default:
        goto invalid_seek;
    }
reuse_buffer:
    position = offset;
    ((unsigned char *)&stream->flags)[0] &= 0xef;
    position -= old_position;
    if ((long)position >= (long)stream->count)
        goto seek_needed;
    if ((long)position < (long)((unsigned long)stream->buffer - (unsigned long)stream->cursor))
        goto seek_needed;
    if (origin == 2)
        lot7p_seek_handle(stream->handle, old_position + stream->count, 0);
    stream->cursor = (unsigned char *)((unsigned long)stream->cursor + position);
    stream->count -= position;
    return 0;
seek_needed:
    stream->cursor = stream->buffer;
    stream->count = 0;
    if (origin != 2 || (((unsigned char *)&stream->flags)[0] & 4)) {
        ((unsigned char *)&stream->flags)[0] &= 0xfb;
        result = lot7p_seek_handle(stream->handle, offset, origin);
        if (result == 0xffffffffUL)
            return (int)result;
    }
success:
    return 0;
}
