#include "stream.h"
extern int *lot7p_errno_address(void);
extern void lot7p_allocate_stream_buffer(struct stream *);
extern void *lot7p_copy_bytes(void *, const void *, unsigned long);
extern unsigned long lot7p_write_handle(int, const void *, unsigned long);
extern int lot7p_flush_stream(struct stream *);
extern int lot7p_write_text_byte(int, struct stream *);
/* Empty identities place the cursor/count and conservatively invalidate
   registers; no instructions are supplied by these declarations. */
const unsigned char *block_cursor_only(const void *);
#pragma aux block_cursor_only = parm [edi] value [edi] modify exact [esi]
unsigned long block_total_esi(unsigned long);
#pragma aux block_total_esi = parm [esi] value [esi] modify exact [ebx]
unsigned long block_saved_size(unsigned long);
#pragma aux block_saved_size = parm [edx] value [edx] modify exact [esi]
unsigned long lot7p_write_stream_items(const void *source, unsigned long size,
                                      unsigned long count, struct stream *stream)
{
    const unsigned char *cursor = block_cursor_only(source);
    unsigned long total;
    unsigned long remaining, done, saved_flags, chunk;
    /* The saved-size write precedes the ESI count assignment in the original. */
    volatile unsigned long item_size = size;
    int restore_buffering;
    size = block_saved_size(size);
    total = block_total_esi(count);
    if (!(((unsigned char *)&stream->flags)[0] & 2)) {
        *lot7p_errno_address() = 4;
        ((unsigned char *)&stream->flags)[0] |= 0x20;
        return 0;
    }
    total *= size;
    if (!total)
        return total;
    if (!stream->buffer)
        lot7p_allocate_stream_buffer(stream);
    saved_flags = stream->flags & 0x30UL;
    done = 0;
    ((unsigned char *)&stream->flags)[0] &= 0xcf;
    if (((unsigned char *)&stream->flags)[0] & 0x40) {
        remaining = total;
        do {
            if (!stream->count && remaining >= stream->capacity) {
                chunk = remaining & 0xfffffe00UL;
                if (!chunk)
                    chunk = remaining;
                if (lot7p_write_handle(stream->handle, cursor, chunk) != chunk) {
                    *lot7p_errno_address() = 12;
                    ((unsigned char *)&stream->flags)[0] |= 0x20;
                } else if (chunk == 0xffffffffUL)
                    ((unsigned char *)&stream->flags)[0] |= 0x20;
            } else {
                chunk = stream->capacity - stream->count;
                if (chunk > remaining)
                    chunk = remaining;
                lot7p_copy_bytes(stream->cursor, cursor, chunk);
                stream->cursor += chunk;
                stream->count += chunk;
                ((unsigned char *)&stream->flags)[1] |= 0x10;
                if (stream->count == stream->capacity ||
                    (((unsigned char *)&stream->flags)[1] & 4))
                    lot7p_flush_stream(stream);
            }
            done += chunk;
            cursor += chunk;
            remaining -= chunk;
        } while (remaining && !(((unsigned char *)&stream->flags)[0] & 0x20));
    } else {
        restore_buffering = 0;
        if (((unsigned char *)&stream->flags)[1] & 4) {
            ((unsigned char *)&stream->flags)[1] &= 0xfb;
            restore_buffering = 1;
            ((unsigned char *)&stream->flags)[1] |= 1;
        }
        do {
            lot7p_write_text_byte(*cursor, stream);
            ++cursor;
            if (((unsigned char *)&stream->flags)[0] & 0x30)
                break;
            ++done;
        } while (total != done);
        if (restore_buffering) {
            ((unsigned char *)&stream->flags)[1] &= 0xfe;
            ((unsigned char *)&stream->flags)[1] |= 4;
            lot7p_flush_stream(stream);
        }
    }
    if (((unsigned char *)&stream->flags)[0] & 0x20)
        done = 0;
    stream->flags |= saved_flags;
    return done / item_size;
}
