extern unsigned long lot7p_handle_table_count;
extern unsigned long *lot7p_handle_flags;
extern int lot7p_is_terminal(int);
typedef char lot7p_handle_widths[(sizeof(unsigned long) == 4 && sizeof(void *) == 4 && sizeof(int) == 4) ? 1 : -1];
unsigned long lot7p_get_handle_flags(int handle)
{
    if ((unsigned long)handle >= lot7p_handle_table_count)
        return 0;
    if (handle <= 5) {
        if (!(lot7p_handle_flags[(unsigned long)handle] & 0x4000UL)) {
            lot7p_handle_flags[(unsigned long)handle] |= 0x4000UL;
            if (lot7p_is_terminal(handle))
                lot7p_handle_flags[(unsigned long)handle] |= 0x2000UL;
        }
    }
    return lot7p_handle_flags[(unsigned long)handle];
}
