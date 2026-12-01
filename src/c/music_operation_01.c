/* Preserve the complete EAX tail-delegation ABI and compiler alignment. */
extern int lot7p_backend_music_operation_01(void);
#pragma aux lot7p_backend_music_operation_01 value [eax] modify exact [eax]
int lot7p_music_operation_01(void)
{
    return lot7p_backend_music_operation_01();
}
int lot7p_music_tail_code_end(void) { return 0; }
