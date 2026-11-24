/* Second backend copy of the IRQ vector and interrupt-controller masks. */
struct lot7p_audio_irq_table_block {
    unsigned long vectors[8];
    unsigned long masks[8];
};
typedef char lot7p_audio_irq_widths[
    (sizeof(unsigned long) == 4 && sizeof(struct lot7p_audio_irq_table_block) == 64) ? 1 : -1];
const struct lot7p_audio_irq_table_block lot7p_audio_irq_tables = {
    {0, 0, 0x0a, 0x0b, 0, 0x0d, 0, 0x0f},
    {0, 0, 0xfb, 0xf7, 0, 0xdf, 0, 0x7f}
};
