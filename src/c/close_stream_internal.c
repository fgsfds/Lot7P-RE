#include "strglob.h"
extern int lot7p_flush_stream(struct stream *);
extern unsigned long lot7p_tell_stream(struct stream *);
extern unsigned long lot7p_seek_handle(int, unsigned long, int);
extern int lot7p_close_handle(int);
extern void lot7p_release_memory(void *);
extern void lot7p_make_temp_name(char *, unsigned int);
extern int lot7p_remove_file(const char *);
int lot7p_close_stream_internal(struct stream *stream)
{
    char temporary[16];
    struct lot7p_stream_link *link = lot7p_stream_list.head;
    unsigned long position;
    int result;
find_stream:
    if (link)
        goto compare_slot;
invalid_stream:
    return -1;
compare_slot:
    if (link->stream != stream) {
        link = link->next;
        goto find_stream;
    }
    if (!stream->flags)
        goto invalid_stream;
    result = 0;
    if (((unsigned char *)&stream->flags)[1] & 0x10)
        result = lot7p_flush_stream(stream);
    position = lot7p_tell_stream(stream);
    if (position != 0xffffffffUL)
        lot7p_seek_handle(stream->handle, position, 0);
    result |= lot7p_close_handle(stream->handle);
    if (((unsigned char *)&stream->flags)[0] & 8) {
        lot7p_release_memory(stream->buffer);
        stream->buffer = 0;
    }
    if (((unsigned char *)&stream->flags)[1] & 8) {
        lot7p_make_temp_name(temporary, stream->temporary_id);
        lot7p_remove_file(temporary);
    }
    return result;
}
