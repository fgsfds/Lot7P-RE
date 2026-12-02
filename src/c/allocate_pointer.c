/* Flat pointer slots; compiler-generated stack checking is required. */
typedef char pointer_model[(sizeof(void*)==4 && sizeof(unsigned long)==4 && sizeof(int)==4) ? 1 : -1];
extern void *lot7p_allocate_memory(unsigned long);
#pragma aux lot7p_allocate_memory parm [eax] value [eax] modify exact [eax]
int lot7p_allocate_pointer(void **,unsigned long);
#pragma aux lot7p_allocate_pointer parm [eax] [edx] value [eax] modify exact [eax]
int lot7p_allocate_pointer(void **slot,unsigned long bytes)
{
    void *allocation=lot7p_allocate_memory(bytes);
    if (!allocation) return -1;
    *slot=allocation;
    return 0;
}
