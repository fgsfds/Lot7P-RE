#ifndef LOT7P_STREAM_H
#define LOT7P_STREAM_H

/* Character-only representation permits copying an untouched pointer slot. */
struct lot7p_stream_pointer_bytes { unsigned char bytes[4]; };

/* Packed DOS stream fields observed in the runtime readers and writers. */
#pragma pack(1)
struct stream {
    union { unsigned char *cursor; struct lot7p_stream_pointer_bytes cursor_bytes; };
    unsigned long count;
    union { void *buffer; struct lot7p_stream_pointer_bytes buffer_bytes; };
    unsigned long flags;
    int handle;
    unsigned long capacity;
    unsigned char tiny_buffer;
    unsigned char temporary_id;
};
#pragma pack()
struct lot7p_stream_alignment {
    unsigned char prefix;
    struct stream value;
};
typedef char lot7p_stream_layout[(sizeof(void *) == 4 && sizeof(int) == 4 &&
    sizeof(unsigned long) == 4 && sizeof(struct stream) == 26 &&
    sizeof(struct lot7p_stream_alignment) == 27) ? 1 : -1];

#endif