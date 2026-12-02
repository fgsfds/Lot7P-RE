/* The output formatter is referenced by address only; it is called by assembly. */
extern void lot7p_format_floating_argument(void);
extern void lot7p_scan_floating_argument(const char *, double *);
extern void (*lot7p_float_output_callback)(void);
extern void (*lot7p_float_input_callback)(const char *, double *);
typedef char callback_pointer_model[(sizeof(void (*)(void))==4) ? 1 : -1];
void lot7p_initialize_runtime_callbacks(void)
{
    lot7p_float_output_callback=lot7p_format_floating_argument;
    lot7p_float_input_callback=lot7p_scan_floating_argument;
}
