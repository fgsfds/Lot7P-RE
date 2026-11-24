/* Unsigned 32-bit arithmetic deliberately wraps the runtime LCG state. */
extern unsigned long *lot7p_random_state_address(void);
#pragma aux lot7p_random_state_address modify [eax]

unsigned long lot7p_random_next(void)
{
    unsigned long *state = lot7p_random_state_address();
    if (!state)
        return 0;
    *state = *state * 1103515245UL + 12345UL;
    return (*state >> 16) & 32767UL;
}
