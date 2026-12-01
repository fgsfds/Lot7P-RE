extern void lot7p_runtime_platform_36ea4(int);
#pragma aux lot7p_runtime_platform_36ea4 parm [eax] modify exact [eax]
void lot7p_music_operation_34000(int first,int second)
{
    if (first!=second) lot7p_runtime_platform_36ea4(second);
    lot7p_runtime_platform_36ea4(first);
}
int lot7p_voice_pair_code_end(void) { return 0; }
