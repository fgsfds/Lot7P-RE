typedef void (*lot7p_exit_callback)(void);
extern int lot7p_exit_callback_count;
extern lot7p_exit_callback lot7p_exit_callbacks[32];
typedef char exit_dispatch_model[(sizeof(int)==4 && sizeof(lot7p_exit_callback)==4) ? 1 : -1];
/* Register-only identities retain the observed EAX target and EBX index. */
lot7p_exit_callback lot7p_exit_target(lot7p_exit_callback);
#pragma aux lot7p_exit_target = parm [eax] value [eax] modify exact []
int lot7p_exit_index(int);
#pragma aux lot7p_exit_index = parm [ebx] value [ebx] modify exact []
/* The original contract supplies count0..32 and callable entries in its prefix. */
void lot7p_run_exit_callbacks(void)
{
    int count=lot7p_exit_index(lot7p_exit_callback_count);
    unsigned long offset=(unsigned long)count*4;
    lot7p_exit_callback callback;
    lot7p_exit_callback_count=32;
    while (offset) {
        offset-=4;
        callback=lot7p_exit_target(*(lot7p_exit_callback *)((unsigned char *)&lot7p_exit_callbacks+offset));
        count=lot7p_exit_index(count-1);
        callback();
    }
}
