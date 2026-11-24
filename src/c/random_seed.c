/* The assembly getter modifies only EAX and returns the live 32-bit state. */
extern unsigned long *lot7p_random_state_address(void);
#pragma aux lot7p_random_state_address modify [eax]

void lot7p_random_seed(unsigned long seed)
{
    unsigned long *state = lot7p_random_state_address();
    if (state)
        *state = seed;
}
