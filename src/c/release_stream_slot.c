#include "strglob.h"
extern void lot7p_release_memory(void *);
void lot7p_release_stream_slot(struct stream *stream)
{
    /* Address the packed head/next member directly, without structure punning. */
    struct lot7p_stream_link **slot = &lot7p_stream_list.head;
    struct lot7p_stream_link *link;
next_slot:
    link = *slot;
    if (!link)
        return;
    if (link->stream != stream) {
        slot = &link->next;
        goto next_slot;
    }
    *slot = link->next;
    lot7p_release_memory(link);
}
