#ifndef LOT7P_FORMATCB_H
#define LOT7P_FORMATCB_H

struct lot7p_output_buffer;
struct lot7p_output_state;
/* The assembly engine accepts a callback code address in ECX. */
typedef void (*lot7p_format_callback)(void);
extern void lot7p_buffer_emit_byte(struct lot7p_output_buffer *, unsigned char);
extern void lot7p_format_emit_byte(struct lot7p_output_state *, int);
extern int lot7p_format_output(void *, const char *, void *, lot7p_format_callback);

#endif
