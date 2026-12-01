/* Independent reconstruction of the complete clamping wrapper. */
extern volatile int lot7p_music_device;
extern int lot7p_backend_set_music_control(int);
#pragma aux lot7p_backend_set_music_control parm [eax] value [eax] modify exact [eax]
int lot7p_set_music_control(int value)
{
    if (value<0) value=0;
    if (value>=255) value=255;
    if (lot7p_music_device!=-1) return lot7p_backend_set_music_control(value);
    return value;
}
