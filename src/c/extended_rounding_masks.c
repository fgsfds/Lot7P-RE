/* Low-mantissa masks indexed by retained-bit count. */
const unsigned long lot7p_extended_rounding_masks[32] = {
    0x7fffffffUL >> 0,  0x7fffffffUL >> 1,
    0x7fffffffUL >> 2,  0x7fffffffUL >> 3,
    0x7fffffffUL >> 4,  0x7fffffffUL >> 5,
    0x7fffffffUL >> 6,  0x7fffffffUL >> 7,
    0x7fffffffUL >> 8,  0x7fffffffUL >> 9,
    0x7fffffffUL >> 10, 0x7fffffffUL >> 11,
    0x7fffffffUL >> 12, 0x7fffffffUL >> 13,
    0x7fffffffUL >> 14, 0x7fffffffUL >> 15,
    0x7fffffffUL >> 16, 0x7fffffffUL >> 17,
    0x7fffffffUL >> 18, 0x7fffffffUL >> 19,
    0x7fffffffUL >> 20, 0x7fffffffUL >> 21,
    0x7fffffffUL >> 22, 0x7fffffffUL >> 23,
    0x7fffffffUL >> 24, 0x7fffffffUL >> 25,
    0x7fffffffUL >> 26, 0x7fffffffUL >> 27,
    0x7fffffffUL >> 28, 0x7fffffffUL >> 29,
    0x7fffffffUL >> 30, 0x7fffffffUL >> 31
};
