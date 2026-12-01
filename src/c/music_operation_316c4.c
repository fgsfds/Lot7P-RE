/* Write the shared word at byte offset 0x1a without requiring alignment. */
#pragma pack(1)
struct voice_word_1a { unsigned char prefix[26]; volatile unsigned short word_1a; };
#pragma pack()
struct voice_word_alignment { unsigned char prefix; struct voice_word_1a record; };
typedef char voice_model[(sizeof(int)==4 && sizeof(unsigned short)==2 && sizeof(void *)==4 && sizeof(struct voice_word_1a)==28 && sizeof(struct voice_word_alignment)==29) ? 1 : -1];
void lot7p_music_operation_316c4(struct voice_word_1a *record,unsigned short value)
{
    record->word_1a=value;
}
