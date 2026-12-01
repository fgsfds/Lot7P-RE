#ifndef LOT7P_FMTSTATE_H
#define LOT7P_FMTSTATE_H

/* Shared prefix through prefix[0]; assembly owns the larger workspace. */
struct lot7p_output_state {
    void *stream;
    unsigned long width;
    unsigned long precision;
    unsigned char reserved[4];
    unsigned long count;
    unsigned char flags, conversion, padding, prefix[1];
};
typedef char format_widths[(sizeof(unsigned long)==4 && sizeof(int)==4 && sizeof(void*)==4 && sizeof(struct lot7p_output_state)==24 && (long)0xffffffffUL==-1L) ? 1 : -1];

#endif
