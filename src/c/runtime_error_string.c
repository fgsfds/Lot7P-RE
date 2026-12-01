/* Runtime error text: sixteen validated pointer slots plus a fallback string. */
extern const char lot7p_unknown_runtime_error[];
extern const char *lot7p_runtime_error_messages[16];
typedef char error_text_model[(sizeof(int)==4 && sizeof(void *)==4) ? 1 : -1];
const char *lot7p_runtime_error_string(int error_number)
{
    if (error_number<0 || error_number>15) return lot7p_unknown_runtime_error;
    return lot7p_runtime_error_messages[error_number];
}
