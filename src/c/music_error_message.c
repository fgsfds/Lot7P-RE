/* Music runtime error text, preserving the signed -1 and 0..17 cases. */
extern const char lot7p_music_error_ok[];
extern const char lot7p_music_error_voices_unavailable[];
extern const char lot7p_music_error_base_port[];
extern const char lot7p_music_error_irq[];
extern const char lot7p_music_error_dma[];
extern const char lot7p_music_error_os_loaded[];
extern const char lot7p_music_error_os_not_loaded[];
extern const char lot7p_music_error_card_memory[];
extern const char lot7p_music_error_dma_busy[];
extern const char lot7p_music_error_interrupt_handlers[];
extern const char lot7p_music_error_dma_response[];
extern const char lot7p_music_error_card_not_found[];
extern const char lot7p_music_error_card_in_use[];
extern const char lot7p_music_error_multiplex_interrupts[];
extern const char lot7p_music_error_timer[];
extern const char lot7p_music_error_patch_format[];
extern const char lot7p_music_error_patch_version[];
extern const char lot7p_music_error_dos[];
extern const char lot7p_music_error_file_not_found[];
extern const char lot7p_music_error_unknown[];
typedef char music_error_model[(sizeof(int)==4 && sizeof(void *)==4) ? 1 : -1];
const char *lot7p_music_error_message(int error)
{
    const char *text;
    switch (error) {
    case 0: text=lot7p_music_error_ok; break;
    case -1: text=lot7p_music_error_voices_unavailable; break;
    case 1: text=lot7p_music_error_base_port; break;
    case 2: text=lot7p_music_error_irq; break;
    case 3: text=lot7p_music_error_dma; break;
    case 4: text=lot7p_music_error_os_loaded; break;
    case 5: text=lot7p_music_error_os_not_loaded; break;
    case 6: text=lot7p_music_error_card_memory; break;
    case 7: text=lot7p_music_error_dma_busy; break;
    case 8: text=lot7p_music_error_interrupt_handlers; break;
    case 9: text=lot7p_music_error_dma_response; break;
    case 10: text=lot7p_music_error_card_not_found; break;
    case 11: text=lot7p_music_error_card_in_use; break;
    case 12: text=lot7p_music_error_multiplex_interrupts; break;
    case 13: text=lot7p_music_error_timer; break;
    case 14: text=lot7p_music_error_patch_format; break;
    case 15: text=lot7p_music_error_patch_version; break;
    case 16: text=lot7p_music_error_dos; break;
    case 17: text=lot7p_music_error_file_not_found; break;
    default: text=lot7p_music_error_unknown; break;
    }
    return text;
}
int lot7p_music_error_end(void) {return 0;}
