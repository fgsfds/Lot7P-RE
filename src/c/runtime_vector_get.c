typedef void __far *lot7p_far_pointer;
typedef char vector_model[(sizeof(lot7p_far_pointer)==6 && sizeof(unsigned long)==4) ? 1 : -1];
extern lot7p_far_pointer lot7p_get_interrupt_vector(unsigned long);
#pragma aux lot7p_get_interrupt_vector parm [eax] modify exact [eax edx]
lot7p_far_pointer lot7p_runtime_vector_get(unsigned long);
#pragma aux lot7p_runtime_vector_get parm [eax] modify exact [eax edx]
lot7p_far_pointer lot7p_runtime_vector_get(unsigned long vector)
{
    return lot7p_get_interrupt_vector(vector);
}
