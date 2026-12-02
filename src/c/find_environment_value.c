/* Search the runtime's null-terminated environment pointer vector. */
#pragma pack(1)
struct lot7p_environment_slot { unsigned char *text; };
#pragma pack()
extern struct lot7p_environment_slot *lot7p_environment_vector;
extern unsigned long lot7p_environment_string_length(const unsigned char *);
#pragma aux lot7p_environment_string_length parm [eax] value [eax] modify exact [eax]
extern int lot7p_compare_string_prefix_ignore_case(const unsigned char *,const unsigned char *,unsigned long);
#pragma aux lot7p_compare_string_prefix_ignore_case parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
struct lot7p_environment_alignment { unsigned char byte; struct lot7p_environment_slot slot; };
typedef char environment_alignment[(sizeof(struct lot7p_environment_alignment)==5) ? 1 : -1];
typedef char environment_model[(sizeof(void *)==4 && sizeof(unsigned long)==4 && sizeof(struct lot7p_environment_slot)==4) ? 1 : -1];
unsigned char *lot7p_find_environment_value(const unsigned char *name)
{
    struct lot7p_environment_slot *cursor=lot7p_environment_vector;
    unsigned long length;
    unsigned char *entry;
    if (cursor==0 || name==0) return 0;
    length=lot7p_environment_string_length(name);
    goto more_entries;
compare_entry:
    if (lot7p_compare_string_prefix_ignore_case(entry,name,length)==0 && entry[length]=='=')
        return entry+(length+1);
    ++cursor;
more_entries:
    entry=cursor->text;
    if (entry!=0) goto compare_entry;
    return 0;
}
