/* Start or replace the IRQ-driven music fade. Watcom 9.5b, flat 486 ABI.
 * Empty register contracts guide allocation only; they emit no instructions.
 * Traced callers provide duration >= 100, so duration/25 is positive.
 * Unsigned subtraction and shifting preserve the original 32-bit wrap.
 */
void start_accumulator_ready(unsigned long);
#pragma aux start_accumulator_ready = parm [ebx] modify exact [ecx]
typedef void (*lot7p_task_callback)(void *);
typedef char start_widths[(sizeof(long)==4 && sizeof(int)==4 && sizeof(void *)==4 && (long)0x80000000UL==(-2147483647L-1L)) ? 1 : -1];
extern void *volatile lot7p_music_fade_task;
extern volatile unsigned long lot7p_fade_ticks,lot7p_fade_last,lot7p_fade_accumulator,lot7p_fade_step;
extern volatile int lot7p_fade_target,lot7p_music_device,lot7p_music_error;
extern int lot7p_remove_task(void *);
#pragma aux lot7p_remove_task parm [eax] value [eax] modify exact [eax]
extern int lot7p_backend_get_music_control(void);
#pragma aux lot7p_backend_get_music_control value [eax] modify exact [eax]
extern void *lot7p_create_task(lot7p_task_callback,int,int,void *);
#pragma aux lot7p_create_task parm [eax] [edx] [ebx] [ecx] value [eax] modify exact [eax ebx ecx edx]
extern void lot7p_activate_tasks(void);
#pragma aux lot7p_activate_tasks modify exact [eax]
extern void lot7p_music_fade_tick(void *);
void *start_task_check(void *);
#pragma aux start_task_check = parm [ecx] value [ecx] modify exact []
int start_ebx(int);
#pragma aux start_ebx = parm [ebx] value [ebx] modify exact []
int start_eax(int);
#pragma aux start_eax = parm [eax] value [eax] modify exact []
int start_ecx(int);
#pragma aux start_ecx = parm [ecx] value [ecx] modify exact [eax ebx esi edi]
int start_esi(int);
#pragma aux start_esi = parm [esi] value [esi] modify exact []
int start_edx(int);
#pragma aux start_edx = parm [edx] value [edx] modify exact []
void *start_task_snapshot(void *);
#pragma aux start_task_snapshot = parm [ecx] value [ecx] modify exact []
void *start_task_argument(void *);
#pragma aux start_task_argument = parm [eax] value [eax] modify exact []
void *start_null_edi(void *);
#pragma aux start_null_edi = parm [edi] value [edi] modify exact []
void *start_data_ecx(void *);
#pragma aux start_data_ecx = parm [ecx] value [ecx] modify exact []
void start_guard(void);
#pragma aux start_guard = modify exact [eax]
/* Valid traced durations give positive nonzero duration/25. */
int lot7p_start_music_fade(int target_argument,int duration)
{
    int target_original=start_ebx(target_argument);
    void *task=start_task_snapshot(lot7p_music_fade_task);
    int clamped,target,device,current,count,divisor,rate,priority;
    unsigned long difference,accumulator;
    long scaled,step;
    void *data;
    if (task) {
      if (task) {
        void *zero;
        start_guard();
        task=start_task_argument(task);
        zero=start_null_edi(0);
        lot7p_remove_task(task);
        lot7p_music_fade_task=zero;
      }
    }
    if (target_original<0) clamped=0;
    else clamped=target_original;
    if (clamped>255) clamped=255;
    clamped=start_eax(clamped);
    device=lot7p_music_device;
    target=start_ecx(clamped);
    if (device==-1) current=start_ebx(0);
    else current=start_ebx(lot7p_backend_get_music_control());
    divisor=start_esi(25);
    count=duration/divisor;
    difference=(unsigned long)target-(unsigned long)current;
    lot7p_fade_ticks=(unsigned long)count;
    scaled=(long)(difference<<7);
    count=start_esi(count);
    step=scaled/count;
    lot7p_fade_last=(unsigned long)current;
    lot7p_fade_target=target;
    accumulator=(unsigned long)current<<7;
    start_accumulator_ready(accumulator);
    data=start_data_ecx(0);
    lot7p_fade_accumulator=accumulator;
    priority=start_ebx(1);
    rate=start_edx(40);
    lot7p_fade_step=(unsigned long)step;
    task=lot7p_create_task(lot7p_music_fade_tick,rate,priority,data);
    lot7p_music_fade_task=task;
    if (task==0) {
        lot7p_music_error=4;
        return -2;
    }
    lot7p_activate_tasks();
    return 0;
}
