#include "stream.h"
extern int *lot7p_errno_address(void);
extern unsigned long lot7p_raw_write_handle(int, void *, unsigned long);
extern unsigned long lot7p_seek_handle(int, unsigned long, int);
/* Empty register contracts emit no instructions. The post-store clobber makes
   ESI conservatively unavailable until the following result assignment. */
unsigned long write_failure_result(unsigned long);
#pragma aux write_failure_result = parm [esi] value [esi] modify exact []
void defer_flush_result(volatile int *);
#pragma aux defer_flush_result = parm [eax] modify exact [esi]
int lot7p_flush_stream(struct stream *stream)
{
    int result = 0;
    unsigned long position;
    if (!(((unsigned char *)&stream->flags)[0] & 2)) {
        *lot7p_errno_address() = 4;
        return -1;
    }
    if (!(((unsigned char *)&stream->flags)[1] & 0x10)) goto discard_input;
    ((unsigned char *)&stream->flags)[1] &= 0xef;
    if (!(((unsigned char *)&stream->flags)[0] & 2)) goto reset_buffer;
    if (!stream->buffer) goto reset_buffer;
    position = lot7p_raw_write_handle(stream->handle, stream->buffer, stream->count);
    if (position != stream->count) {
        volatile int *error = lot7p_errno_address();
        *error = 12;
        defer_flush_result(error);
        result = -1;
        goto mark_error;
    }
    if (position != 0xffffffffUL) goto reset_buffer;
    result = (int)write_failure_result(position);
    goto mark_error;
discard_input:
    if (!stream->buffer) goto reset_buffer;
    ((unsigned char *)&stream->flags)[0] &= 0xef;
    position = stream->count;
    if (position)
        position = lot7p_seek_handle(stream->handle, 0UL-position, 1);
    if (position != 0xffffffffUL) goto reset_buffer;
    result = (int)position;
mark_error:
    ((unsigned char *)&stream->flags)[0] |= 0x20;
reset_buffer:
    stream->cursor = stream->buffer;
    stream->count = 0;
    return result;
}
