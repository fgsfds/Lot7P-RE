/* The heap list and its sentinel provide a live free-block size word.
   Compare flat 32-bit addresses with unsigned wrapping, without forming an
   out-of-bounds C pointer. HEAP_LAST_REGION is the original sentinel-prev slot,
   not the tail of the separate region list. */
struct lot7p_heap_free_block { unsigned long size; };
extern void *lot7p_heap_block_head;
extern struct lot7p_heap_free_block *lot7p_heap_last_free_block;
extern unsigned long lot7p_program_break;
typedef char heap_tail_model[(sizeof(unsigned long)==4 && sizeof(void*)==4) ? 1 : -1];
unsigned long lot7p_heap_tail_size(void)
{
    struct lot7p_heap_free_block *block;
    if (lot7p_heap_block_head) {
        block=lot7p_heap_last_free_block;
        if (block->size+(unsigned long)block+8UL==lot7p_program_break)
            return block->size;
    }
    return 0;
}
