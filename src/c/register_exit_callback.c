typedef void (*lot7p_exit_callback)(void);
extern void lot7p_run_exit_callbacks(void);
extern lot7p_exit_callback lot7p_exit_dispatch;
extern int lot7p_exit_callback_count;
extern lot7p_exit_callback lot7p_exit_callbacks[32];
/* Startup zeroes count; registration increments up to32, and dispatch sets32. */
typedef char exit_callback_model[(sizeof(int)==4 && sizeof(lot7p_exit_callback)==4) ? 1 : -1];
int lot7p_register_exit_callback(lot7p_exit_callback callback)
{
    lot7p_exit_dispatch=lot7p_run_exit_callbacks;
    if (lot7p_exit_callback_count<32) {
        lot7p_exit_callbacks[lot7p_exit_callback_count++]=callback;
        return 0;
    }
    return -1;
}
