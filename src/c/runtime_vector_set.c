/* Forward full register values; the service uses AL, EBX and the low selector word. */
extern void lot7p_runtime_set_interrupt_vector(unsigned,unsigned long,unsigned);
#pragma aux lot7p_runtime_set_interrupt_vector parm [eax] [ebx] [ecx] modify exact [eax ecx]
void lot7p_runtime_vector_set(unsigned vector,unsigned long offset,unsigned selector_bits);
#pragma aux lot7p_runtime_vector_set parm [eax] [ebx] [ecx] modify exact [eax ecx]
void lot7p_runtime_vector_set(unsigned vector,unsigned long offset,unsigned selector_bits)
{
    lot7p_runtime_set_interrupt_vector(vector,offset,selector_bits);
}
