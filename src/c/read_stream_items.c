#include "stream.h"
extern int *lot7p_errno_address(void);
extern void lot7p_allocate_stream_buffer(struct stream *);
extern void *lot7p_copy_bytes(void *, const void *, unsigned long);
extern unsigned long lot7p_read_stream_handle(int, void *, unsigned long);
extern unsigned long lot7p_refill_stream(struct stream *);
extern int lot7p_read_text_byte(struct stream *);
/* Empty identities place the endpoint in EDX and the remaining count in ESI.
   EDI is conservatively unavailable after placing the text endpoint. */
unsigned char *block_end(unsigned char *);
#pragma aux block_end = parm [edx] value [edx] modify exact [edi]
unsigned long block_remaining(unsigned long);
#pragma aux block_remaining = parm [esi] value [esi] modify exact []
unsigned long lot7p_read_stream_items(unsigned char *cursor, unsigned long size,
                                     unsigned long count, struct stream *stream)
{
    unsigned long done, remaining, chunk, result;
    if (!(((unsigned char *)&stream->flags)[0] & 1)) {
        *lot7p_errno_address() = 4;
        ((unsigned char *)&stream->flags)[0] |= 0x20;
        return 0;
    }
    count *= size;
    if (!count)
        return count;
    if (!stream->buffer)
        lot7p_allocate_stream_buffer(stream);
    done = 0;
    if (((unsigned char *)&stream->flags)[0] & 0x40) {
        remaining = block_remaining(count);
        for (;;) {
            if (stream->count) {
                chunk = stream->count;
                if (chunk > remaining)
                    chunk = remaining;
                done += chunk;
                remaining -= chunk;
                lot7p_copy_bytes(cursor, stream->cursor, chunk);
                stream->cursor += chunk;
                cursor += chunk;
                stream->count -= chunk;
            }
            if (!remaining)
                break;
            if (remaining >= stream->capacity ||
                (((unsigned char *)&stream->flags)[1] & 4)) {
                unsigned long request = remaining;
                if (!(((unsigned char *)&stream->flags)[1] & 4) && remaining > 0x200UL)
                    request &= 0xfffffe00UL;
                result = lot7p_read_stream_handle(stream->handle, cursor, request);
                if (result == 0xffffffffUL) {
                    ((unsigned char *)&stream->flags)[0] |= 0x20;
                    break;
                }
                if (!result) {
                    ((unsigned char *)&stream->flags)[0] |= 0x10;
                    break;
                }
                cursor += result;
                done += result;
                remaining -= result;
            } else if (!lot7p_refill_stream(stream))
                break;
        }
    } else {
        unsigned char *out = cursor;
        unsigned char *end = block_end(out + count);
        do {
            *out = (unsigned char)lot7p_read_text_byte(stream);
            if (((unsigned char *)&stream->flags)[0] & 0x30)
                break;
            ++out;
            ++done;
        } while (out != end);
    }
    return done / size;
}
