/* Shared native eleven-slot callback record; C only stores these addresses. */
#ifndef LOT7P_MUSICCFG_H
#define LOT7P_MUSICCFG_H
typedef void (*lot7p_music_callback_address)(void);
struct lot7p_music_configuration {lot7p_music_callback_address slots[11];};
typedef char configuration_model[(sizeof(lot7p_music_callback_address)==4 && sizeof(struct lot7p_music_configuration)==44) ? 1 : -1];
#endif
