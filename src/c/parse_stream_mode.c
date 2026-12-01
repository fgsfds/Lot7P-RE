#include "strglob.h"
extern int lot7p_ascii_lowercase(int);
extern int *lot7p_errno_address(void);
unsigned long lot7p_parse_stream_mode(const unsigned char *mode)
{
    unsigned long flags = 0;
    unsigned char first = (unsigned char)lot7p_ascii_lowercase(*mode);
    if (first != 'r' && first != 'w' && first != 'a') {
        *lot7p_errno_address() = 9;
        return 0;
    }
    if (mode[1] == '+') {
        flags |= 3;
        if (mode[2] == 'b')
            flags |= 0x40;
        else if (mode[2] != 't' && lot7p_default_stream_translation.value == 0x200UL)
            flags |= 0x40;
    } else if (mode[1] == 'b') {
        flags |= 0x40;
        if (mode[2] == '+')
            flags |= 3;
    } else if (mode[1] == 't') {
        if (mode[2] == '+')
            flags |= 3;
    } else if (lot7p_default_stream_translation.value == 0x200UL)
        flags |= 0x40;
    if (first == 'w')
        flags |= 2;
    else if (first == 'a')
        flags |= 0x82;
    else
        flags |= 1;
    return flags;
}
