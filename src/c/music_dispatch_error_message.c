/* Preserve the native -2/-1 saved-error lookup and six message cases. */
extern volatile int lot7p_music_error;
extern const char lot7p_dispatch_error_ok[],lot7p_dispatch_error_driver[];
extern const char lot7p_dispatch_error_device[],lot7p_dispatch_error_file[];
extern const char lot7p_dispatch_error_4[],lot7p_dispatch_error_5[];
extern const char lot7p_dispatch_error_unknown[];
const char *lot7p_music_dispatch_error_message(int error)
{
    const char *text;
    switch (error) {
    case -2: case -1:
        text=lot7p_music_dispatch_error_message(lot7p_music_error);
        break;
    case 0:text=lot7p_dispatch_error_ok;break;
    case 1:text=lot7p_dispatch_error_driver;break;
    case 2:text=lot7p_dispatch_error_device;break;
    case 3:text=lot7p_dispatch_error_file;break;
    case 4:text=lot7p_dispatch_error_4;break;
    case 5:text=lot7p_dispatch_error_5;break;
    default:text=lot7p_dispatch_error_unknown;break;
    }
    return text;
}
int lot7p_dispatch_error_end(void) {return 0;}
