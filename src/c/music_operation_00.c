/* Preserve the complete EAX tail-delegation ABI and compiler alignment. */
extern int lot7p_backend_music_operation_00(int);
#pragma aux lot7p_backend_music_operation_00 parm [eax] value [eax] modify exact [eax]
int lot7p_music_operation_00(int value)
{
    return lot7p_backend_music_operation_00(value);
}
int lot7p_music_tail_code_end(void) { return 0; }
