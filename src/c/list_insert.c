#pragma pack(1)
struct lot7p_link_word { void *value; };
#pragma pack()
struct lot7p_link_word_alignment { unsigned char prefix; struct lot7p_link_word word; };
typedef char link_word_model[(sizeof(struct lot7p_link_word)==4 && sizeof(struct lot7p_link_word_alignment)==5 && sizeof(void*)==4) ? 1 : -1];
/* Register-only identity retains the stack-supplied field offset in ESI. */
unsigned int lot7p_list_next_offset(unsigned int);
#pragma aux lot7p_list_next_offset = parm [esi] value [esi] modify exact []
struct lot7p_link_word *lot7p_list_previous_field(struct lot7p_link_word *);
#pragma aux lot7p_list_previous_field = parm [esi] value [esi] modify exact []
/* The two link fields and external endpoints are live pointer slots. */
void lot7p_list_insert(void *record,struct lot7p_link_word *last,
    struct lot7p_link_word *first,unsigned int previous_offset,unsigned int next_offset)
{
    struct lot7p_link_word *previous;
    void *old_last;
    ((struct lot7p_link_word *)((unsigned char *)record+next_offset))->value=0;
    previous=lot7p_list_previous_field((struct lot7p_link_word *)((unsigned char *)record+previous_offset));
    old_last=last->value;
    previous->value=old_last;
    if (old_last)
        first=(struct lot7p_link_word *)((unsigned char *)old_last+lot7p_list_next_offset(next_offset));
    first->value=record;
    last->value=record;
}
void lot7p_list_insert_end(void) {}
