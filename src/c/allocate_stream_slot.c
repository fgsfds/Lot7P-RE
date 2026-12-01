#include "strglob.h"
extern struct stream lot7p_standard_streams[20];
extern const unsigned char lot7p_standard_streams_end[];
extern void *lot7p_allocate_memory(unsigned long);
extern int *lot7p_errno_address(void);
struct lot7p_dynamic_stream { struct lot7p_stream_link link; struct stream stream; };
typedef char lot7p_dynamic_stream_size[sizeof(struct lot7p_dynamic_stream) == 34 ? 1 : -1];
struct stream *lot7p_allocate_stream_slot(struct stream *unused)
{
    struct stream *stream = lot7p_standard_streams;
    struct lot7p_stream_link *link;
    struct lot7p_dynamic_stream *extra;
    goto more_streams;
visit_stream:
    if (!(((unsigned char *)&stream->flags)[0] & 3)) {
        link = lot7p_allocate_memory(sizeof(*link));
        if (!link) {
            *lot7p_errno_address() = 5;
            stream = 0;
        } else {
            link->stream = stream;
            link->next = lot7p_stream_list.head;
            lot7p_stream_list.head = link;
            stream->flags = 3;
        }
return_stream:
        return stream;
    }
    ++stream;
more_streams:
    /* The independently qualified limit is one past the twenty-slot array.
       Compare flat addresses without ordering pointers to separate externs. */
    if ((unsigned long)stream < (unsigned long)lot7p_standard_streams_end)
        goto visit_stream;
    extra = lot7p_allocate_memory(sizeof(*extra));
    if (extra) {
        stream = &extra->stream;
        stream->flags = 0x4003;
        extra->link.stream = stream;
        extra->link.next = lot7p_stream_list.head;
        lot7p_stream_list.head = &extra->link;
        goto return_stream;
    }
    *lot7p_errno_address() = 5;
    return 0;
}
