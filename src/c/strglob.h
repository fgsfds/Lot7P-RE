#ifndef LOT7P_STRGLOB_H
#define LOT7P_STRGLOB_H
#include "stream.h"

#pragma pack(1)
struct lot7p_stream_word { unsigned long value; };
struct lot7p_stream_link {
    struct lot7p_stream_link *next;
    struct stream *stream;
};
struct lot7p_stream_root { struct lot7p_stream_link *head; };
#pragma pack()
struct lot7p_word_alignment { unsigned char prefix; struct lot7p_stream_word value; };
struct lot7p_link_alignment { unsigned char prefix; struct lot7p_stream_link value; };
struct lot7p_root_alignment { unsigned char prefix; struct lot7p_stream_root value; };
typedef char lot7p_stream_global_layout[(sizeof(struct lot7p_stream_word)==4 &&
    sizeof(struct lot7p_stream_link)==8 && sizeof(struct lot7p_stream_root)==4 &&
    sizeof(struct lot7p_word_alignment)==5 && sizeof(struct lot7p_link_alignment)==9 &&
    sizeof(struct lot7p_root_alignment)==5) ? 1 : -1];
extern struct lot7p_stream_word lot7p_default_stream_translation;
extern struct lot7p_stream_root lot7p_stream_list;
unsigned long lot7p_parse_stream_mode(const unsigned char *);
int lot7p_flush_streams_with_flags(unsigned long);
int lot7p_close_stream_internal(struct stream *);
#endif
