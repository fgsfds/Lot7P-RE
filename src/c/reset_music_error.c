/* Stop the music service, clear its volatile saved error and return zero.
 * Empty register contracts preserve the original ordering without instructions.
 * The unplaced companion supplies the compiler's two original alignment bytes.
 */
extern volatile int lot7p_music_error;
extern void lot7p_backend_stop_music(void);
#pragma aux lot7p_backend_stop_music modify exact [eax edx]
int reset_zero_edx(int);
#pragma aux reset_zero_edx = parm [edx] value [edx] modify exact [eax]
int reset_result_eax(int);
#pragma aux reset_result_eax = parm [eax] value [eax] modify exact []
int lot7p_reset_music_error(void)
{
    int zero,result;
    lot7p_backend_stop_music();
    zero=reset_zero_edx(0);
    result=reset_result_eax(0);
    lot7p_music_error=zero;
    return result;
}
int lot7p_music_reset_code_end(void) { return 0; }
