/* Read-only IRQ, frame-width, and backend capability tables. */
struct lot7p_audio_capability {
    unsigned long word0, word1, format_mask;
    long minimum_rate, maximum_rate;
};
struct lot7p_audio_table_block {
    unsigned long irq_vectors[8];
    unsigned long irq_masks[8];
    unsigned long bytes_per_frame[4];
    struct lot7p_audio_capability capabilities[7];
};
typedef char lot7p_audio_table_widths[
    (sizeof(unsigned long) == 4 && sizeof(struct lot7p_audio_capability) == 20 &&
     sizeof(struct lot7p_audio_table_block) == 220) ? 1 : -1];
const struct lot7p_audio_table_block lot7p_audio_backend_tables = {
    {0, 0, 0x0a, 0x0b, 0, 0x0d, 0, 0x0f},
    {0, 0, 0xfb, 0xf7, 0, 0xdf, 0, 0x7f},
    {1, 2, 2, 4},
    {
        {0, 0, 0, 0, 0},
        {1, 0, 0, 4000, 23000},
        {1, 1, 1, 4000, 44100},
        {1, 0, 0, 4000, 23000},
        {1, 1, 1, 4000, 44100},
        {0, 0, 0, 0, 0},
        {1, 1, 3, 5000, 44100}
    }
};
