typedef char stack_word_model[(sizeof(unsigned)==4) ? 1 : -1];
extern volatile unsigned lot7p_stack_bottom;
unsigned lot7p_current_stack_pointer(void);
#pragma aux lot7p_current_stack_pointer = value [esp] modify exact []
unsigned lot7p_available_stack_bytes(void)
{
    return lot7p_current_stack_pointer()-lot7p_stack_bottom;
}
int lot7p_stack_distance_end(void){return 0;}
