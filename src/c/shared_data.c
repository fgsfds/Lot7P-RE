/* Shared resource names, diagnostics, classification flags and numeric data.
 * Preserve nonzero inter-string padding and exact binary64 encodings.
 */
#pragma pack(push, 1)
union lot7p_stored_binary64 {
    struct { unsigned long low, high; } words;
    double number;
};
struct lot7p_shared_data_block {
    char engine_messages_1[444];
    char audio_messages_1[1472];
    union lot7p_stored_binary64 audio_messages_2[6];
    char audio_messages_3[116];
    union lot7p_stored_binary64 ultrasound_music_data_1[2];
    char ultrasound_music_data_2[320];
    char dma_messages_1[100];
    union lot7p_stored_binary64 ultrasound_driver_data_1[3];
    char ultrasound_driver_data_2[540];
    char dos_errors_1[320];
    char gus_patch_ids_1[28];
    char floating_point_messages_1[300];
    unsigned char character_types_1[129];
    unsigned char character_types_extended_1[128];
    unsigned char runtime_data_tail_1[11];
    union lot7p_stored_binary64 runtime_data_tail_2[1];
    unsigned long runtime_data_tail_3[1];
};
#pragma pack(pop)
typedef char lot7p_shared_data_widths[
    (sizeof(unsigned long) == 4 && sizeof(double) == 8 &&
     sizeof(union lot7p_stored_binary64) == 8 &&
     sizeof(struct lot7p_shared_data_block) == 4008) ? 1 : -1];
struct lot7p_shared_data_block lot7p_shared_data = {
    /* engine_messages_1 */
    "tables.dat" "\000"
    "setup.dat" "\000"
    "palette.dat" "\000"
    "IPX driver not found" "\012" "\000"
    "Socket could not be opened" "\012" "\000"
    "%d - %2d.%1d%1d%% - %s" "\000"
    "(%3d.%1d%1dms) " "\000"
    "\333" "\000"
    "\335" "\000"
    "\012" "\000"
    "%d.%1d%1d frames per second" "\012" "\000"
    "capturxx.pcx" "\000"
    "insts.dat" "\000"
    "I cannot load insts.dat!" "\000"
    ".KSM" "\000"
    ".ksm" "\000"
    "I cannot load %s." "\000"
    "Can't allocate memory for IPX" "\012" "\000"
    "alarm.wav" "\000"
    "Can't allocate conventional memory." "\012" "\000"
    "Vesa not found" "\012" "\000" "\000"
    "SpaceWare (R)" "\000"
    "Cannot allocate real memory data packet!" "\012" "\000"
    "Cannot get real mode data packet" "\012" "\000"
    "Cannot init driver" "\012" "\000" "\000" "\000"
    "rb" "\000" "\000",
    /* audio_messages_1 */
    "Fx ok." "\000" "\000"
    "UltraSound error." "\000" "\000" "\000"
    "Invalid Sound Fx device." "\000" "\000" "\000" "\000"
    "Invalid VOC file." "\000" "\000" "\000"
    "Unknown Fx error code." "\000" "\000"
    "Music ok." "\000" "\000" "\000"
    "Music sound card error." "\000"
    "Invalid Music device." "\000" "\000" "\000"
    "Error playing MIDI file." "\000" "\000" "\000" "\000"
    "TaskMan error." "\000" "\000"
    "Could not detect FM chip." "\000" "\000" "\000"
    "Unknown Music error code." "\000" "\000" "\000"
    "Sound Blaster ok." "\000" "\000" "\000"
    "BLASTER evironment variable not set." "\000" "\000" "\000" "\000"
    "Missing Sound Blaster address in BLASTER evironment variable." "\000" "\000" "\000"
    "Missing Sound Blaster interrupt in BLASTER evironment variable." "\000"
    "Missing Sound Blaster DMA channel in BLASTER evironment variable." "\000"
    " S" "Sound Blaster card type not set." "\000"
    "vir" "Invalid parameter in BLASTER evironment variable." "\000"
    " i" "Sound Blaster card not ready." "\000" "\000" "\000"
    "No sound playing." "\000"
    "st" "Invalid Sound Blaster Irq." "\000"
    "v" "Mixer not available on selected Sound Blaster card." "\000"
    "Unknown Sound Blaster error code." "\000"
    "ev" "BLASTER" "\000"
    "\045" "\170" "\000"
    "\162" "\045" "\144" "\000" "\000"
    "Pro AudioSpectrum ok." "\000" "\000" "\000"
    "MVSOUND.SYS not loaded." "\000"
    "Invalid Pro AudioSpectrum Irq." "\000" "\000"
    "Unsupported Pro AudioSpectrum Irq." "\000" "\000"
    "No sound playing." "\000" "\000" "\000"
    "Could not find Pro AudioSpectrum." "\000" "\000" "\000"
    "Unknown Pro AudioSpectrum error code." "\000" "\000" "\000"
    "Adlib FX ok." "\000" "\000" "\000" "\000"
    "No free voices available to Adlib FX." "\000" "\000" "\000"
    "No voice with matching handle found." "\000" "\000" "\000" "\000"
    "Unknown Adlib FX error code." "\000" "\000" "\000" "\000"
    "Sound Source ok." "\000" "\000" "\000" "\000"
    "Could not detect Sound Source." "\000" "\000"
    "No sound playing." "\000" "\000" "\000"
    "Unknown Sound Source error code." "\000" "\000" "\000" "\000"
    "\163" "\163" "\061" "\000"
    "\163" "\163" "\062" "\000"
    "\163" "\163" "\063" "\000"
    "\163" "\163" "\164" "\000"
    "Multivoc ok." "\000"
    "Selected sound card is not supported by Multivoc." "\000"
    "Multivoc not installed." "\000"
    "No free voices available to Multivoc." "\000"
    "Out of memory in Multivoc." "\000"
    "No voice with matching handle found." "\000"
    "Unknown Multivoc error code." "\000" "\000" "\000",
    {{{0xf01b866eUL, 0x400921f9UL}}, {{0x00000000UL, 0x3fb00000UL}}, {{0x00000000UL, 0x401e0000UL}}, {{0xf01b866eUL, 0x400921f9UL}}, {{0x00000000UL, 0x3fb00000UL}}, {{0x00000000UL, 0x401e0000UL}}}, /* audio_messages_2 */
    /* audio_messages_3 */
    "PC FX ok." "\000" "\000" "\000"
    "No free voices available to PC FX." "\000" "\000"
    "No voice with matching handle found." "\000" "\000" "\000" "\000"
    "Unknown PC FX error code." "\000" "\000" "\000",
    {{{0x55555556UL, 0x3f655555UL}}, {{0x00000000UL, 0x40000000UL}}}, /* ultrasound_music_data_1 */
    /* ultrasound_music_data_2 */
    "NOAL" "\000" "\000" "\000" "\000"
    "Ultrasound music ok." "\000"
    "d);" "Out of memory in GusMidi." "\000"
    "vo" "Out of conventional (640K) memory in GusMidi." "\000"
    " u" "Ultrasound IRQ must be 7 or less." "\000"
    "sy" "ULTRADIR environment variable not set." "\000" "\000"
    "Can't find ULTRASND.INI file." "\000"
    " m" "Unknown Ultrasound error code." "\000"
    "e" "ULTRADIR" "\000"
    "640" "\\midi\\" "\000"
    "r" "r" "\000"
    "in" "%d" "\000"
    "s" "%d, %d, %d, %d, %d, %s" "\012" "\000"
    ".pat" "\000" "\000" "\000" "\000"
    "MPUDELAY" "\000" "\000" "\000" "\000",
    /* dma_messages_1 */
    "DMA channel ok." "\000"
    "DMA channel out of valid range." "\000"
    "Unsupported DMA channel." "\000" "\000" "\000" "\000"
    "Unknown DMA error code." "\000",
    {{{0xb4e81b4eUL, 0x3f6b4e81UL}}, {{0x00000000UL, 0x40000000UL}}, {{0x00000000UL, 0x40f00000UL}}}, /* ultrasound_driver_data_1 */
    /* ultrasound_driver_data_2 */
    "Ok" "\000"
    "," "No more voices available" "\000"
    "mid" "Base port not found" "\000"
    "Invalid IRQ - run setgus" "\000"
    "mid" "Invalid DMA - run setgus" "\000"
    "uct" "OS already loaded" "\000"
    ");" "Can't unload OS.  Not loaded" "\000"
    "(st" "No more memory available on UltraSound card" "\000"
    "DMA channel busy (conflict?)" "\000"
    "fou" "Too many interrupt handlers" "\000"
    "No response from DMA channel" "\000"
    "ctO" "UltraSound card not found" "\000"
    "nl" "Another program is using the UltraSound card" "\000" "\000" "\000" "\000"
    "No more DOS multiplex interrupts" "\000"
    " (c" "Timer value must be 1 or 2" "\000"
    "r" "Invalid or malformed patch" "\000"
    "o" "Old patch, run update program" "\000"
    "rd" "DOS error" "\000" "\000"
    "n" "File not found" "\000"
    "m" "Unknown error" "\000" "\000" "\000",
    /* dos_errors_1 */
    "Error 0" "\000"
    "No such file or directory" "\000"
    "Argument list too big" "\000"
    "Exec format error" "\000"
    "Bad file number" "\000"
    "Not enough memory" "\000"
    "Permission denied" "\000"
    "File exists" "\000"
    "Cross-device link" "\000"
    "Invalid argument" "\000"
    "File table overflow" "\000"
    "Too many open files" "\000"
    "No space left on device" "\000"
    "Argument too large" "\000"
    "Result too large" "\000"
    "Resource deadlock would occur" "\000"
    "unknown error" "\000" "\000" "\000" "\000",
    /* gus_patch_ids_1 */
    "GF1PATCH110" "\000"
    "110" "\000"
    "ULTRASND" "\000" "\000" "\000" "\000",
    /* floating_point_messages_1 */
    "Floating-point support not loaded" "\015" "\012" "\000"
    "RATIONAL DOS/4G" "\000"
    "acos" "\000"
    "asin" "\000"
    "sqrt" "\000"
    "exp" "\000"
    "cosh" "\000"
    "sinh" "\000"
    "pow" "\000"
    "acosh" "\000"
    "log2" "\000"
    "log" "\000"
    "log10" "\000"
    "atanh" "\000"
    "atan2" "\000"
    "ipow" "\000"
    "dpowi" "\000"
    "cos" "\000"
    "sin" "\000"
    "tan" "\000"
    "y0" "\000"
    "y1" "\000"
    "yn" "\000" "\000" "\000"
    "Domain error" "\000"
    "Argument singularity" "\000"
    "Overflow range error" "\000"
    "Underflow range error" "\000"
    "Total loss of significance" "\000"
    "Partial loss of significance" "\000"
    " in " "\000" "\000" "\000"
    "inf" "\000"
    "nan" "\000",
    { /* character_types_1 */
        0x00, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x03, 0x03, 0x03, 0x03, 0x03, 0x01,
        0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
        0x01, 0x0a, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c,
        0x0c, 0x38, 0x38, 0x38, 0x38, 0x38, 0x38, 0x38, 0x38, 0x38, 0x38, 0x0c, 0x0c, 0x0c, 0x0c, 0x0c,
        0x0c, 0x0c, 0x58, 0x58, 0x58, 0x58, 0x58, 0x58, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48,
        0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x48, 0x0c, 0x0c, 0x0c, 0x0c,
        0x0c, 0x0c, 0x98, 0x98, 0x98, 0x98, 0x98, 0x98, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88,
        0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x88, 0x0c, 0x0c, 0x0c, 0x0c,
        0x01
    },
    { /* character_types_extended_1 */
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
    },
    { /* runtime_data_tail_1 */
        0x00, 0x00, 0x00, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80
    },
    {{{0x00000000UL, 0x7ff00000UL}}}, /* runtime_data_tail_2 */
    {0x00000000UL}, /* runtime_data_tail_3 */
};
