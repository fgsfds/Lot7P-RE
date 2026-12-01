/* The task service stores a 32-bit opaque node pointer in this shared slot. */
typedef char lot7p_fade_pointer_width[(sizeof(void *)==4 && sizeof(int)==4) ? 1 : -1];
extern void *volatile lot7p_music_fade_task;
int lot7p_music_fade_active(void)
{
    return lot7p_music_fade_task!=0;
}
