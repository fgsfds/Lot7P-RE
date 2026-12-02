/* Return the writable runtime errno slot. */
extern int lot7p_errno_value;
typedef char errno_address_model[(sizeof(int)==4 && sizeof(void *)==4) ? 1 : -1];
int *lot7p_errno_address(void)
{
    return &lot7p_errno_value;
}
