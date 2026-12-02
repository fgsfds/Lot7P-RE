/* SPDX-License-Identifier: GPL-2.0-or-later
 * Adapted from DMA_VerifyChannel in Apogee's DMA.C (James R. Dose).
 * Copyright (C) 1994-1995 Apogee Software, Ltd.
 * Copyright (C) 1994 James R. Dose. All Rights Reserved.
 * Modified 2026-12-02 for Lot7P symbols, descriptor ABI and volatile error state.
 * https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/dma.c
 * This program is free software under GPL version 2 or any later version.
 * It is distributed WITHOUT ANY WARRANTY; see ../../LICENSES/GPL-2.0.txt.
 */
struct lot7p_dma_channel {
    unsigned long available,word_channel,mask_port,mode_port;
    unsigned long flip_flop_port,page_port,address_port,count_port;
};
extern const struct lot7p_dma_channel lot7p_dma_channels[8];
extern volatile int lot7p_dma_error;
typedef char dma_model[(sizeof(int)==4 && sizeof(unsigned long)==4 && sizeof(struct lot7p_dma_channel)==32) ? 1 : -1];
int lot7p_dma_validate_channel(int channel)
{
    int status=0;
    int error=0;
    if (channel<0 || channel>7) {
        error=1;
        status=-1;
    } else if (lot7p_dma_channels[channel].available==0) {
        error=2;
        status=-1;
    }
    lot7p_dma_error=error;
    return status;
}
int lot7p_dma_validate_end(void) {return 0;}
