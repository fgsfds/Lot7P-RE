/* Publish runtime errno 9 (EINVAL) and return the failure sentinel. */
extern int *lot7p_errno_address(void);
#pragma aux lot7p_errno_address parm [] value [eax] modify exact [eax]
int lot7p_invalid_argument_error(void)
{
    *lot7p_errno_address()=9;
    return -1;
}
