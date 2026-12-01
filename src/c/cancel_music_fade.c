/* One volatile read captures the task handle before IRQ callbacks may clear
   the slot. Empty register contracts preserve the original scheduling. */
typedef char lot7p_cancel_pointer_width[(sizeof(void *)==4 && sizeof(int)==4) ? 1 : -1];
void *lot7p_fade_argument(void *);
#pragma aux lot7p_fade_argument = parm [eax] value [eax] modify exact []
void lot7p_fade_guard(void);
#pragma aux lot7p_fade_guard = modify exact [eax]
void *lot7p_fade_snapshot(void *);
#pragma aux lot7p_fade_snapshot = parm [edx] value [edx] modify exact []
void *lot7p_fade_zero(void *);
#pragma aux lot7p_fade_zero = parm [ebx] value [ebx] modify exact []
/* The task remover preserves EBX/ECX/EDX/ESI/EDI on every return path. */
extern void *volatile lot7p_music_fade_task;
extern int lot7p_remove_task(void *);
#pragma aux lot7p_remove_task parm [eax] value [eax] modify exact [eax]
void lot7p_cancel_music_fade(void)
{
    void *task=lot7p_fade_snapshot(lot7p_music_fade_task);
    if (task) {
        void *zero;
        lot7p_fade_guard();
        task=lot7p_fade_argument(task);
        zero=lot7p_fade_zero(0);
        lot7p_remove_task(task);
        lot7p_music_fade_task=zero;
    }
}
