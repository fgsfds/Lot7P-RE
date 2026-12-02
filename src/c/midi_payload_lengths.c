typedef char midi_payload_word[(sizeof(unsigned long)==4) ? 1 : -1];
/* Data-byte count indexed by the high status nibble; system status uses zero. */
const unsigned long lot7p_midi_payload_lengths[16] = {
    0,0,0,0,0,0,0,0,2,2,2,2,1,1,2,0
};
