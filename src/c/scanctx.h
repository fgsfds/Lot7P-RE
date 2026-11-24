#ifndef LOT7P_SCANCTX_H
#define LOT7P_SCANCTX_H

/* Callback fields observed in the formatted scanner; trailing padding is not used. */
struct lot7p_scan_state;
struct lot7p_scan_state {
    int (*read_byte)(struct lot7p_scan_state *);
    void (*unread_byte)(int, struct lot7p_scan_state *);
    const unsigned char *cursor;
    unsigned long conversion_limit;
    unsigned char flags;
};
typedef char lot7p_scan_state_widths[(sizeof(void *) == 4 &&
    sizeof(int (*)(struct lot7p_scan_state *)) == 4 &&
    sizeof(void (*)(int, struct lot7p_scan_state *)) == 4 &&
    sizeof(unsigned long) == 4) ? 1 : -1];

#endif
