/* Flat pointer slots; compiler-generated stack checking is required. */
typedef char pointer_model[(sizeof(void*)==4 && sizeof(unsigned long)==4 && sizeof(int)==4) ? 1 : -1];
extern void lot7p_release_memory(void *);
#pragma aux lot7p_release_memory parm [eax] modify exact [eax]
/* Preserve the original saved pointer snapshot in EBX; no instructions. */
void *lot7p_release_snapshot(void *);
#pragma aux lot7p_release_snapshot = parm [ebx] value [ebx] modify exact []
/* EAX is only a conservative clobber at the successful-call boundary. */
void *lot7p_release_ready(void *);
#pragma aux lot7p_release_ready = parm [ebx] value [ebx] modify exact [eax]
int lot7p_release_pointer(void **);
#pragma aux lot7p_release_pointer parm [eax] value [eax] modify exact [eax]
int lot7p_release_pointer(void **slot)
{
    void *allocation=lot7p_release_snapshot(*slot);
    if (!allocation) return -1;
    lot7p_release_memory(lot7p_release_ready(allocation));
    *slot=0;
    return 0;
}
