/* Writable sound-driver defaults, lookup tables and initial hardware state. */
#pragma pack(push, 1)
struct lot7p_sound_driver_data {
    unsigned long initial_words[8];
    /* Runtime allocation output slot, used through void ** by audio setup. */
    void *audio_records;
    unsigned char zero_initialized_24[24];
    long state_3c;
    unsigned char zero_initialized_40[8];
    unsigned long initial_48[3];
    unsigned char zero_initialized_54[24];
    long state_6c;
    unsigned char zero_initialized_70[28];
    unsigned long state_8c;
    unsigned char zero_initialized_90[4];
    unsigned long channel_operator_indices[9][2];
    unsigned char operator_offsets[18];
    unsigned short operator_padding;
    unsigned long frequency_numbers[12];
    unsigned char zero_initialized_120[0x5d0];
    unsigned long octave_bits[8];
    unsigned char zero_initialized_710[0x24];
    unsigned long opl_ports[2];
    unsigned long initial_opl_state[2];
    char ultramid_ini[13];
    unsigned char zero_initialized_751[0x57];
    unsigned long initial_ff;
    unsigned char zero_initialized_7ac[12];
    unsigned long midi_port_and_timeout[2];
    unsigned char zero_initialized_7c0[0x3c];
};
#pragma pack(pop)
typedef char lot7p_sound_driver_widths[
    (sizeof(void *) == 4 && sizeof(unsigned long) == 4 && sizeof(long) == 4 && sizeof(unsigned short) == 2 &&
     sizeof(struct lot7p_sound_driver_data) == 2044) ? 1 : -1];
struct lot7p_sound_driver_data lot7p_sound_driver_defaults = {
    {0, 0xff, 1, 0x100, 1, 16, 0, 0x80808080UL},
    0, {0}, 1, {0}, {0xfff, 1, 8}, {0}, 1, {0}, 0xff, {0},
    {{0, 3}, {1, 4}, {2, 5}, {6, 9}, {7, 10}, {8, 11},
     {12, 15}, {13, 16}, {14, 17}},
    {0, 1, 2, 3, 4, 5, 8, 9, 10, 11, 12, 13, 16, 17, 18, 19, 20, 21},
    0,
    {343, 363, 385, 408, 432, 458, 485, 514, 544, 577, 611, 647},
    {0}, {0, 0x400, 0x800, 0xc00, 0x1000, 0x1400, 0x1800, 0x1c00},
    {0}, {0x388, 0x388}, {0}, "ULTRAMID.INI",
    {0}, 0xff, {0}, {0x330, 500}, {0}
};
