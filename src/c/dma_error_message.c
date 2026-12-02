/* SPDX-License-Identifier: GPL-2.0-or-later
 * Adapted from Apogee DMA_ErrorString, James R. Dose, February 4, 1994.
 * Copyright (C) 1994-1995 Apogee Software, Ltd.
 * Copyright (C) 1994 James R. Dose. All Rights Reserved.
 * Modified 2026-12-02 for external Lot7P error state and messages.
 * This program is free software under GPL version 2 or any later version.
 * Distributed WITHOUT ANY WARRANTY; see ../../LICENSES/GPL-2.0.txt.
 */
extern volatile int lot7p_dma_error;
extern const char lot7p_dma_ok_message[];
extern const char lot7p_dma_invalid_channel_message[];
extern const char lot7p_dma_reserved_channel_message[];
extern const char lot7p_dma_unknown_error_message[];
typedef char dma_error_model[(sizeof(int)==4 && sizeof(void *)==4) ? 1 : -1];
const char *lot7p_dma_error_message(int error)
{
    const char *text;
    switch (error) {
    case -1: text=lot7p_dma_error_message(lot7p_dma_error); break;
    case 0: text=lot7p_dma_ok_message; break;
    case 1: text=lot7p_dma_invalid_channel_message; break;
    case 2: text=lot7p_dma_reserved_channel_message; break;
    default: text=lot7p_dma_unknown_error_message; break;
    }
    return text;
}
int lot7p_dma_error_end(void) {return 0;}
