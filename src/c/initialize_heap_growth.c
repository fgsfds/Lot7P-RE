typedef char heap_word_model[(sizeof(unsigned long)==4) ? 1 : -1];
extern unsigned long lot7p_heap_grow_size;
void lot7p_initialize_heap_growth(void)
{
    lot7p_heap_grow_size=0x8000UL;
}
