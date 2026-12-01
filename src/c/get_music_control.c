extern volatile int lot7p_music_device;
extern int lot7p_backend_get_music_control(void);
#pragma aux lot7p_backend_get_music_control value [eax] modify exact [eax]
int lot7p_get_music_control(void)
{
    if (lot7p_music_device==-1) return 0;
    return lot7p_backend_get_music_control();
}
