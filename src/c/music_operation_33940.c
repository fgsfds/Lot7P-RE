#pragma pack(1)
struct music_note_record { unsigned char prefix[6]; volatile unsigned long word_06; unsigned char tail[8]; };
#pragma pack()
struct music_note_alignment { unsigned char prefix; struct music_note_record value; };
typedef char note_field_model[(sizeof(unsigned)==4 && sizeof(void *)==4 && sizeof(unsigned long)==4 && sizeof(struct music_note_record)==18 && sizeof(struct music_note_alignment)==19) ? 1 : -1];
extern struct music_note_record lot7p_music_note_records[32];
unsigned note_eight_eax(unsigned);
#pragma aux note_eight_eax = parm [eax] value [eax] modify exact []
/* The note index belongs to the initialized 32-record array. */
void lot7p_music_operation_33940(unsigned long value,unsigned index)
{
    unsigned eight=note_eight_eax(index*8u);
    unsigned nine=eight+index;
    ((struct music_note_record *)
        ((unsigned char *)&lot7p_music_note_records+nine*2u))->word_06=value;
}
