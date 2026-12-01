void *lot7p_tick_task(void *);
#pragma aux lot7p_tick_task = parm [edx] value [edx] modify exact []
unsigned long lot7p_tick_step(unsigned long);
#pragma aux lot7p_tick_step = parm [eax] value [eax] modify exact []
unsigned long lot7p_tick_current(unsigned long);
#pragma aux lot7p_tick_current = parm [ebx] value [ebx] modify exact []
unsigned long lot7p_tick_counter(unsigned long);
#pragma aux lot7p_tick_counter = parm [ecx] value [ecx] modify exact []
unsigned long lot7p_tick_previous(unsigned long);
#pragma aux lot7p_tick_previous = parm [edi] value [edi] modify exact []
unsigned long lot7p_tick_remaining(unsigned long);
#pragma aux lot7p_tick_remaining = parm [esi] value [esi] modify exact []
/* IRQ callback: capture each shared value once in the observed read order. */
typedef char lot7p_tick_widths[(sizeof(unsigned long)==4 && sizeof(void *)==4 && sizeof(int)==4) ? 1 : -1];
extern volatile unsigned long lot7p_fade_step,lot7p_fade_accumulator;
extern volatile unsigned long lot7p_fade_ticks,lot7p_fade_last;
extern volatile int lot7p_fade_target;
extern void *volatile lot7p_music_fade_task;
extern int lot7p_backend_set_music_control(int);
#pragma aux lot7p_backend_set_music_control parm [eax] value [eax] modify exact [eax]
extern int lot7p_remove_task(void *);
#pragma aux lot7p_remove_task parm [eax] value [eax] modify exact [eax]
void lot7p_music_fade_tick(void *task_argument)
{
    void *task=lot7p_tick_task(task_argument);
    unsigned long step=lot7p_tick_step(lot7p_fade_step);
    unsigned long current=lot7p_tick_current(lot7p_fade_accumulator);
    unsigned long ticks;
    current=lot7p_tick_current(current+step);
    ticks=lot7p_tick_counter(lot7p_fade_ticks);
    lot7p_fade_accumulator=current;
    if (ticks==0) {
        lot7p_backend_set_music_control(lot7p_fade_target);
        lot7p_remove_task(task);
        lot7p_music_fade_task=0;
    } else {
        unsigned long previous=lot7p_tick_previous(lot7p_fade_last);
        unsigned long value=current>>7;
        unsigned long remaining=lot7p_tick_remaining(ticks-1);
        lot7p_fade_ticks=remaining;
        if (value!=previous) {
            lot7p_fade_last=value;
            lot7p_backend_set_music_control(value);
        }
    }
}
/* Unplaced layout companion provides the compiler's end-alignment context. */
int lot7p_fade_tick_code_end(void)
{
    return 0;
}
