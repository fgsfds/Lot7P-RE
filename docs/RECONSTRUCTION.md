# Executable layout

The target files come from archive revision
`38a920c6e8a4fdf8748a23a95ad40c6cd6764698`. The November patch's internal
version number remains unidentified. [Pinned archive](https://github.com/fgsfds/dos-build-exe-archive/tree/38a920c6e8a4fdf8748a23a95ad40c6cd6764698/binaries/lot7p)

| Release | Program | File bytes | LE page data offset | Entry offset in code object |
| --- | --- | ---: | --- | --- |
| Retail 1.00 | `LAART000.DAT` | 373,307 | `0x1aa00` | `0x255e8` |
| Retail 1.00 | `LTART000.DAT` | 325,067 | `0x16e00` | `0x1d8c0` |
| 1994-11-04 patch | `LAART000.DAT` | 381,163 | `0x1a800` | `0x25494` |
| 1994-11-04 patch | `LTART000.DAT` | 333,255 | `0x16c00` | `0x1d88c` |

All four game executables share a DOS extender stub ending at file offset
`0x28b8`. Their LE headers describe 4 KiB pages, a code object at logical
`0x10000`, and a data object at logical `0x50000`. The startup code
contains a Watcom runtime banner with a 1993 copyright. The source-only LE builder
assembles headers, tables, typed fixup declarations, and alignment without
reference files. The verifier compares that fragment and checks the zero-filled
gap after the code object. NASM independently assembles the
616-byte entry and exit sequence and 130 bytes of callback dispatch for
each build. Verification checks 31 LE relocations in those spans. The shared
code copies the DOS command tail, scans for the `no87` environment setting,
clears the BSS, runs the initialization callbacks, and calls the main wrapper.
The exit path runs finalization callbacks in reverse priority order.

The callback tables contain 16 six-byte records in the same order across all
four game programs. The final record's high pointer byte is supplied by
the LE loader's zero-filled page tail, so only 95 bytes are stored. The
reconstruction emits those bytes, verifies all 16 pointer relocations,
and matches the stack-selector callback and two runtime jump thunks.
The patched campaign and prologue shift 15 corresponding callback
targets by `-0x130` and `-0x20`, respectively. The stack-selector callback
has a different displacement in each patch.

The shared main wrapper prepares the arguments, calls the game entry
point, and passes its return value to the runtime exit routine. The
retail wrapper has an extra trailing `RET` byte. Its length is 75 bytes
in retail and 74 bytes in the patch. An additional 105 bytes after the
startup and exit code cover far-context restoration and interrupt-vector
handling. Together these additions account for seven relocations per
game executable.

One assembly source reproduces the opening block of all four game main
routines, including resource and map archive initialization, configuration
byte conversion, and initial sound and map filenames. Each build
supplies its own addresses. Conditional assembly preserves the patched
campaign's extra voice-count calculation and the patched prologue's
register ordering.

The shared command-line parser walks the argument vector in reverse. It
copies filename overrides into DOS-length buffers and appends a default
extension when the argument has none. The campaign checks distinct
`AFILE=` and `MFILE=` prefixes. Both checks in the prologue use `AFILE=`.
The parser also matches the build-specific `PSW=` handling and early
return. Verification checks every relocation in this block.

All four game programs use the same six string routines called by resource
initialization and command-line parsing. The data objects also share a
4,008-byte block of resource filenames, engine and sound-driver messages,
Watcom diagnostics, and character classification data. Its base address
varies by build. The reconstructed data preserves the original nonzero
padding between some driver strings.

All four builds read a 23-byte header, nine 39-byte records, and six
configuration bytes from `SETUP.dat`. The retail code splits the third
configuration byte into two four-bit values. The patched builds instead
initialize two words before attempting to open the file. Verification
checks the initial reads and their relocations, up to the campaign's
next configuration branch or the prologue's next initialization call.

Shared assembly continues through the startup calls following the setup
reads. The campaign applies its defaults and initializes two 320-pixel
view widths. The prologue enters its next state after initializing the
display and loading the sound path. The patched campaign omits the
explicit BIOS mode-setting call that appears in the other three builds.

A separate 2,044-byte sound-driver data block matches across all four
builds. It includes operator offsets, frequency numbers, and
`ULTRAMID.INI` defaults.

The four data objects also share engine profiling labels, palette and
note tables, a 16-bit serial interrupt handler, and music channel
defaults. These two regions account for 1,476 verified bytes per
executable. Neither region contains LE fixups.

## Game archives

LSPGDX's Java archive parser and the factory that calls it identify
little-endian offset tables in `LVART000.DAT` and `LMART000.DAT`.
[LSPGDX project](https://gitlab.com/m210/LSPGDX)
[Archive parser](https://github.com/atsb/NuBuildGDX/blob/main/src/ru/m210projects/LSP/Types/LSPGroup.java)
[Factory](https://github.com/atsb/NuBuildGDX/blob/main/src/ru/m210projects/LSP/Factory/LSPFactory.java)

The original resource archive has 135 offsets, including an end-of-file
sentinel. Its entries include VOC and MIDI data. The original map
archive has 36 offsets, including its end-of-file sentinel. The DOS
startup reads the first 34 map offsets. Direct inspection of each
release's archive confirms 35 version-4 maps with 32-byte sector and
wall records and 40-byte sprite records.

One assembly routine matches the DOS map loader in all four game
executables. It seeks to the selected map, reads the header and
geometry, and links the sprites. The verifier checks all 490 code bytes
and 28 associated LE fixups per executable.

## Prologue sector tags

LSPGDX's sector handler provides names for gameplay checks in the prologue.
The original `LTART000.DAT` reads the low tag from offset `0x1c` of each
32-byte sector record. The first map in both releases contains one sector
for each of tags 77, 78, 81, and 82. In both executables, tag 77 clears a
wall status byte and sets two train state flags. Tag 78 writes `0x11` to
a wall status byte and clears both flags and three other state values.
Tags 81 and 82 increment separate word counters. This dispatch starts at
code-object offset `0x2fc8` in retail and `0x2fb6` in the November patch.
[LSPGDX sector handler](https://gitlab.com/m210/LSPGDX/-/blob/b77dd5ef07713e6dd6e83cb49eccb234dcb88fc1/core/src/ru/m210projects/LSP/Sectors.java)

One assembly source matches the prologue's player-sector dispatch and
adjacent shade update in both releases. Tag 1 activates matching sectors
and sprites by high tag and clears the trigger's tags. Tag 2 activates
matching targets when the player enters the sector and preserves the
tags. The shade update applies a triangular cycle to the listed sectors
and their walls. Tag 10 cycles the player through that same sector list,
places them at the average of the destination wall vertices, and sets
their facing using a wall midpoint. A per-player flag prevents another
warp while the player stays in a tag 10 sector. The same update pans
wall and floor textures, reverses moving sectors at their bounds, and
carries players with those sectors as their floors bob. Swinging doors
rotate three vertices around a hinge. When an edge intersects a player
in the door's sector, the update restores the previous angle and
reverses direction. Rotating sectors update twelve wall vertices around
a pivot and back off the angle in one-unit steps if a wall intersects a
player. The train update moves track vertices, attached sectors, sprites,
and riders. It also adjusts speed toward the next stop and operates the
doors at timed stops. The verifier checks 5,048 code bytes and 376 LE
relocation sites per release.

The sector update jumps to a shared register-restore sequence. The
code immediately after that jump contains a 48-entry player update
dispatch table with one LE relocation per entry. The nearby prologue
sequence switches to VGA mode 13h and displays resources 121 through
133, advancing when one of four keyboard input flags is set. The same
assembly reproduces these spans in both releases, including the patch's
two-byte alignment instruction before the dispatch table.

The prologue player update converts forward and strafe input to
world-space movement using the sine table, passes it through collision
handling, and updates heading and view pitch. The pitch moves toward
100 when neither look input is held. Vertical movement accounts for
sector heights and player input, with an optional 64-by-64 height tile.
The smoothed path updates vertical velocity and clamps the result to
the floor and ceiling. The view-size inputs adjust map zoom in map
mode and resize the local 3D viewport otherwise. Shrinking the 3D view
redraws the exposed border. The player update then synchronizes sprite
position and angle and plays `ouch.wav` if the sector index is invalid
or the vertical clearance is below 2,048 Build Z units. The use action
searches for nearby tagged geometry in the direction the player faces.
Wall tag 7 changes water tiles and repeats `water.wav` on a timer.
Wall tag 101 updates control tiles and dispatches commands based on
their tile numbers. Wall tag 102 uses two dispatch tables for tiles
810 through 819. Selecting an entry can change the wall tile, select an
associated resource, and play a sound. Wall tag 103 uses tiles 820
through 829 to select resources. Wall tag 2 operates sectors with the
same high tag, excludes sectors with low tag 1, and updates the wall
overlay. The player update ends by toggling the map view on a fresh
key press, applying movement bob to the view pitch, and rate-limiting
a train sound. The verifier checks the full 5,959-byte player update
through its jump to the shared epilogue, plus 21 bytes of sound
filenames and padding and 449 LE relocation sites per release.

Each simulation tick saves player position, angle, pitch, and map zoom
before updating players and sector effects. The view interpolates
those values with a fraction clamped to 0ï¿½256 and takes the shortest
arc for angles. It then draws the 3D or map view, handles the timed
overlay and interface state, and presents the frame. The nearby sound
helper scales volume by squared distance from the local player. These
routines match 1,058 code bytes and 78 LE relocation sites in each
prologue.

Two prologue interface routines draw the control frame and stacked menu
tiles. The menu alternates the selection marker between two frames.
The input handler wraps the selection across four entries, dispatches
the confirmed action, and clears movement input while the menu is
active. The confirmation panel draws two columns of option tiles and
dispatches the selected action. The resource menu draws nine entries
from the setup records. Its keyboard handler wraps the selection,
checks the selected setup record on confirmation, and restores the
saved clock on cancel. The interface code, shared register restore,
dispatch tables, and tile data match 2,187 bytes and 137 LE relocations
per release.

Prologue initialization creates one sprite per connected player and
copies its position and heading from player state. The viewport
initializer centers the view and draws a border when the configured
width is below 320 pixels. The random placement helper averages a
sector's wall vertices and checks that the resulting point lies inside
the sector. The sprite sound helper calculates direction and attenuation
relative to the local player. These routines match 789 code bytes and
46 LE relocation sites per release.

The prologue input routine seeds the movement axes from shared state.
The mouse path scales the reported deltas and clamps the results to
signed bytes. The controller path copies a 28-byte sample and selects
which axes to apply. The routine then combines device buttons and
keyboard state, handles the two resource selectors, and cycles the view
mode. The complete input routine matches 1,159 code bytes and 98 LE
relocation sites in each release.

The timed prologue intro starts an audio resource, sets up the display,
and leaves its first scene on Escape, Enter, or clock value 3,600.
The accompanying audio helpers select or stop a resource when audio is
enabled. The first scene advances scrolling and title effects from
the game clock, uses the sine table for caption movement, and presents
each frame after drawing the fade. The second scene starts a new audio
resource and ends at clock value 7,168 in retail or 7,680 in the November
patch. The patch omits the retail keyboard check at scan code `0x58`
from both scenes. The full timed intro and its audio helpers match
1,780 bytes and 67 LE relocation sites in retail and 1,738 bytes and
63 sites in the patch.

The shared timer interrupt adjusts the VESA display start using two
eight-entry dispatch tables. It also updates the game clock and
profiling counters, accumulates the timer period, and dispatches a
registered callback when due. The handler and tables match 626 bytes
and 54 LE relocation sites in each of the four binaries.

The keyboard tick uses the configured direction keys and switches the
left and right keys between turning and strafing when the modifier is
held. It clamps each axis to signed-byte limits and decays it toward
zero. The routine matches 507 bytes and 50 LE relocation sites in each
of the four binaries.

The campaign and prologue use the same music interrupt code with
edition-specific addresses. The interrupt checks the next event time
and decodes the channel. For note-release events, it releases matching
active voices.
It also computes level changes for channels below 11, selects the
oldest eligible voice on the channel, and queues OPL register writes
for level and frequency. Channels 11 through 15 use the OPL rhythm
register to retrigger drums. The interrupt advances and wraps the event
index, rounds the next event time, and flushes the register queue to the
OPL ports. The handler and adjacent dispatch table match 2,109 bytes and
223 distinct LE relocation sites in each of the four binaries.

Timer installation saves the previous IRQ 0 vector, installs the game
handler, and sets the interval from the requested rate. The keyboard
interrupt acknowledges the controller and updates the key-state table
from make and break scan codes, including extended prefixes. Together
the two routines match 410 bytes and 28 LE relocation sites in each of
the four binaries.

Both programs use the same music loader. It reads 11 OPL parameters
from each 33-byte instrument record in `insts.dat`, then reads the KSM channel tables and
packed events. The playback routines assign melodic voices, program
percussion instruments in rhythm mode, and silence the voices when
playback stops. These routines match 2,408 bytes and 66 LE relocation
sites in each of the four binaries.

## Launcher

Both editions use the same 23,272-byte MZ launcher. Its 1 KiB header
contains 32 relocations. NASM reproduces the header, main routine,
`SETUP.dat` status reader, DOS EXEC wrapper, and launch strings.

The main routine starts `LTART000.DAT`, then `LAART000.DAT`. It checks
the spawn result for 99 after either program. For the other branches it
uses a byte read from `SETUP.dat`. A value of 9 after the prologue skips
the campaign, and 2 after the campaign returns to the prologue. The status
reader supplies 9 when the file cannot be opened. DOS EXEC obtains the
child's exit status through INT 21h functions 4Bh and 4Dh.

The launcher contains a 1991 Borland C++ runtime banner. Its reconstructed
startup scans the DOS environment, resizes the memory block, clears BSS,
and dispatches initializers in priority order. The exit routines run
registered callbacks and finalizers and restore saved interrupt vectors.
The verifier compares the startup, exit routines, and initial data against
both releases byte for byte.

The reconstructed process helpers build a length-prefixed DOS command
tail and a paragraph-aligned environment block. The DOS filesystem
wrappers match attribute queries and updates, directory searches that
preserve the caller's disk transfer area, and drive selection.

The matching launcher runtime also covers 32-bit shifts and multiplication,
segmented pointer arithmetic, DOS error translation, integer formatting,
temporary filename generation, and file-handle reads and seeks.

The executable search routines construct uppercase paths, resolve relative
directories through DOS, and walk semicolon-delimited search lists. They
also match the original `.COM` and `.EXE` fallback order and wrappers for
environment and explicit directory lists.

The launcher stream initializer prepares the five built-in stream entries
and configures stdin and stdout buffering based on the DOS device check.
The initialized data also reproduces the DOS-to-C error table, formatter
character classes, and three startup callback records through the end of
the file.

The launcher formatter matches its conversion dispatch table, argument
parsing, sign and field padding, and buffered output callback. The
floating-point case matches through its call to the conversion helper.

The launcher console routines reproduce BIOS mode detection, text
attributes, control-character handling, and video-memory moves with
optional retrace synchronization. The adjacent floating-point diagnostic
stubs and zero-filled span also match both originals.

The summary screen matches all 2,000 CP437 characters and their color
attributes, along with the routine that copies the screen to DOS text
memory. The far string helpers and DOS stream writes also match, including
CRLF expansion in text mode and the close and flush routines.

The launcher also reproduces the stdio mode parser, stream allocation,
buffered reads, flushing and closing, and the DOS handle EOF check. The
spawn entry point and its common worker match. They resolve the child
path, assemble the command tail and environment, call the selected DOS
execution routine, and release the temporary buffers.

Reconstructed stream helpers also match seek and tell adjustments for
buffered bytes, character reads and refills, and DOS text-mode reads that
filter carriage returns and treat Ctrl-Z as EOF. The environment lookup
and far-memory copy used by the path and process helpers match as well.

The launcher also matches DOS file opening, creation and truncation,
stream buffer configuration, and environment table updates. Its path
splitter separates drive, directory, filename, and extension and
reports wildcard and component flags.

The launcher also matches the stdout formatter callback, console
keyboard I/O, and text rectangle copy and move. The formatter callback
uses the stream's buffering and binary or text mode to choose how to
write each chunk.

The final launcher spans cover the DOS overlay loader, the paragraph-based
heap allocator, and the BIOS text transfer and scrolling routines. The
standalone build assembles every span in file order and checks the pinned
launcher hash. Verification compares the full output with both archived
copies.

A preliminary comparison against the local Watcom 10.5 DOS runtime
found five candidate code sections in each target with matching bytes
outside their relocation fields. The compiler version remains unconfirmed.

Shared assembly also reproduces the sector and status sprite-list
routines. Each list initializes a free chain of 4,096 sprite slots.
Insertion takes the first free slot, removal returns it to the chain,
and a list change removes and reinserts the slot. The verifier checks
1,183 code bytes and 72 LE fixups per executable.

The neighboring-sector search scans the walls of the current sector
for an adjacent sector with the nearest floor or ceiling Z coordinate
in the specified direction. The verifier checks 195 code bytes and
eight LE fixups per executable.

The animation table stores a pointer, goal, and speed for each entry.
The update routine steps the pointed-to value toward its goal and
replaces each completed entry with the last active entry. Lookup,
registration, and per-tick advancement match 335 code bytes and 28 LE
fixups per executable.

The line-of-sight routine follows a segment through adjoining sectors.
A wall intersection blocks sight if the wall has no neighboring sector
or the intersection lies outside either sector's ceiling and floor.
The intersection helper tests the segments in XY and interpolates the
hit coordinates. Together the routines match 943 code bytes and 17 LE
fixups per executable.

The wall-vertex update follows paired walls across sector boundaries
and updates every wall record that represents the moved vertex. Its
reverse traversal uses a helper that finds the preceding wall in a
loop. The routines and their shared return sequence match 241 code
bytes and 11 LE fixups per executable.

The divide-error handler restores the runtime data selector, switches
to text mode, and fills the display with slash and digit pairs before
entering the exit path. The handler and selector helper match 77 code
bytes and two LE fixups per executable.

The sprite position setter updates coordinates and reassigns the sector.
The sprite movement wrapper scales the horizontal displacement, offsets
the clipping origin by the scaled tile height, and tests the vertical
move against the ceiling and floor. These two routines match 372 code
bytes and 16 LE fixups in each game executable.

The collision-movement routine traces a fixed-point displacement against
clip lines, projects the remainder onto blocking lines for up to three
slide attempts, and returns the first collision object. It uses the
point-in-sector test to resolve the final position, searching queued
sectors before scanning the map. The two routines match 1,065 code bytes
and 26 LE fixups per executable.

The clip-line tracer finds the nearest blocking line by Manhattan
distance from the start and backs the interpolated point off the
line. A separate helper nudges a point to the permitted side by
alternating X and Y steps. Together they match 938 code bytes and
27 LE fixups per executable.

The clip-line builder queues reachable sectors, collects blocking
walls, and offsets their edges and endpoints by the requested
clearance. It also adds blocking sprites that overlap the movement
height. The shared routine matches 2,274 code bytes and 136 LE
fixups per executable.

Sector reassignment tests the current sector, its neighbors, and then
the full map. The adjacent routines rotate a point around a pivot using
the fixed-point sine table, read DOS mouse motion and button state, and
invoke BIOS print screen. The planar VGA line routine clips endpoints
to the screen and uses separate vertical, horizontal, and diagonal
drawing paths. These routines match 1,883 code bytes and 18 LE fixups
per executable.

The room renderer initializes the view and per-column clip bounds,
collects geometry from the view sector, and orders wall groups
front to back before drawing walls and planes. It can also mark
visible walls for the automap. The shared routine matches 939 bytes
and 94 LE fixups in each game executable.

The visibility pass visits queued sectors, projects sprites that clear
the near plane, and groups adjacent wall scans. The ordering routines
reject disjoint screen ranges and use cross products to order the
overlapping groups. The shared routines match 1,481 bytes and 94 LE
fixups in each game executable.

The wall-group renderer interpolates per-column depth and texture
coordinates, projects ceiling and floor bounds, and resolves the surface
under a screen-space pick point. It dispatches flat or parallax drawing
based on the sector flags. The routine matches 3,664 bytes and 290 LE
fixups in each game executable.

The wall drawing pass handles solid walls and upper and lower portal
surfaces. It queues masked walls, saves clip bounds for occlusion, and
scans an unvisited adjoining sector only when the portal still has an
open column. The shared routine matches 3,258 bytes and 322 LE fixups
in each game executable.

Wall span projection transforms endpoints into camera space, culls
back-facing walls, and clips the span to the screen edges. It queues
an unvisited adjoining sector when the camera is close to the portal
line. The shared routine matches 1,028 bytes and 64 LE fixups in each
game executable.

The flat ceiling and floor routines resolve animated tiles, load their
textures, and optionally align the texture axes to the sector's first
wall. They turn the per-column clip bounds into horizontal spans.
Together they match 2,148 bytes and 178 LE fixups in each game
executable.

The planar display setup uses BIOS modes 10h and 12h. The mode 12h
path programs the VGA line compare and display start for the split
layout. The map grid renderer projects fixed-point coordinates,
groups vertical pixels by VGA byte, and calls the line routine for
horizontal lines. Mode setup, screen clearing, and grid drawing match
1,289 code bytes and 20 LE fixups per executable.

The planar automap renderer draws walls and sprite markers, projects
the viewing direction, and uses wall and sector visibility bitsets.
It calls the planar clear, map grid, and line routines reconstructed
above. The renderer matches 3,112 code bytes and 52 LE fixups per
executable.

Planar text drawing selects a narrow or wide eight-row font and writes
glyph masks in VGA write mode 2. Byte-aligned glyphs use one framebuffer
byte per row. Unaligned rows split across two bytes. The status-message
wrapper pads text to 56 characters. Together the routines match 807
code bytes and two LE fixups per executable.

The sprite projection helper computes a screen anchor from projected X,
depth, and the sprite's height and tile dimensions. A separate text
routine draws glyph pixels through either the VGA sequencer or the
linear framebuffer. The adjacent random-state routine computes
`(21 * seed + 1) & 0xffff`. These routines match 535 code bytes and
17 LE fixups per executable.

The IPX initializer checks for the DOS driver, partitions a DOS memory
buffer, builds a real-mode timer stub, and installs a protected-mode
timer handler. It then opens the IPX socket and posts a receive
descriptor. The routine matches 968 code bytes and 96 relocation
sites per executable.

Serial setup reads the selected COM port address from the BIOS data
area, programs the baud divisor and UART framing, probes FIFO support,
and enables the serial IRQ. IPX shutdown closes the socket and restores
the saved timer vector. Together the routines match 579 code bytes and
35 LE relocation sites per executable.

Serial shutdown drains pending UART output, masks the serial IRQ,
and restores the saved real-mode and protected-mode interrupt vectors.
The shutdown routine, port read, and vector restoration helper match
401 code bytes and 23 LE relocation sites per executable.

The IPX send routine fills a two-fragment descriptor for a broadcast
or addressed packet and submits it to the DOS driver. The serial
sender escapes reserved bytes before adding them to the 4 KiB output
ring. These routines match 758 code bytes and 66 LE relocation sites
per executable.

The IPX receive handler copies the payload and a length prefix into
the receive ring. The serial interrupt handler services the UART's
transmit and receive queues and updates the receive timestamp when it
sees the packet delimiter. The two handlers share their interrupt
return sequence and match 604 code bytes and 47 LE relocation sites
per executable.

IPX node registration assigns a free slot, rebuilds the active
node list, and queries the DOS driver for address information.
Removal clears the slot and unlinks it from that list. The two
routines match 723 code bytes and 55 LE relocation sites per
executable.

The DOS memory allocator requests conventional memory through DPMI.
The real-mode interrupt wrapper fills the register block, converts
buffer pointers to DOS segment offsets, and invokes DPMI function
0300h. The allocator, wrapper, and runtime byte-fill helper match
297 code bytes and 14 LE relocation sites per executable.

The game packet sender selects the serial or IPX framing path. Serial
frames carry a table-driven 16-bit checksum and a delimiter. IPX
frames carry the local node and sequence number in a two-byte prefix.
The sender and checksum routine match 480 code bytes and 25 LE
relocation sites per executable.

The game packet receiver drains the selected transport's receive ring.
It decodes escaped serial bytes, checks the serial checksum and
sequence, and processes the sender and sequence prefix on IPX packets.
The routine matches 1,032 code bytes and 63 LE relocation sites per
executable.

The checksum initializer builds a 256-entry table with polynomial
0x1021. Serial vector setup saves both interrupt vectors before
installing the real-mode and protected-mode handlers. Together the
routines match 342 code bytes and 10 LE relocation sites per
executable.

The serial buffer initializer allocates conventional memory for two
4 KiB rings and copies the 384-byte real-mode handler template into
the same block. The initializer and the runtime byte-copy routine
match 214 code bytes and 17 LE relocation sites per executable.

Multiplayer control messages announce joins and departures, and the
IPX join path returns the current peer list to the joining node.
The handler and broadcast wrappers match 373 code bytes and 16 LE
relocation sites per executable.

The vertical collision query starts with the current sector's ceiling
and floor. It visits nearby sectors through passable walls and tightens
those bounds using the vertical extents of blocking sprites. The shared
routine matches 1,225 code bytes and 51 LE relocation sites per
executable.

Viewport setup computes the horizontal scale and viewing-angle table,
then initializes per-column clipping limits. The map tile cache pass
loads uncached textures referenced by sectors, walls, and active sprites.
These routines match 608 code bytes and 32 LE relocation sites per
executable.

Wall row projection converts a wall height into per-column screen
coordinates. It clips spans at the top or bottom of the view and
interpolates the visible rows in fixed point. The routine matches
1,890 code bytes and 69 LE relocation sites per executable.

The projected sprite renderer resolves animated tiles, clips the
projected span to the viewport and per-column limits, and passes each
visible column to the texture drawing routine. It matches 1,403 code
bytes and 22 LE relocation sites per executable.

The sprite texture-column routine ends the code object in all four
executables. It patches six immediate operands before drawing a column
and skips pixels whose palette index is 255. The original instruction
bytes and all ten relocation sites match across the four builds.

Tile animation uses the tile flags and the animation tick to select
an oscillating, forward, or backward frame offset. The tile loader
opens the numbered archive as needed, allocates cache space, and
reads the tile from its recorded file offset. The two helpers match
424 code bytes and 23 LE relocation sites per executable.

The tile cache allocator evicts overlapping allocations in FIFO order.
Permanent tile allocation reserves space from the end of the buffer
and resets cached entries. Reset and both allocation routines match
685 code bytes and 61 LE relocation sites per executable.

ART initialization reads the headers of numbered archives and records
each tile's dimensions, animation flags, source archive, byte length,
and file offset. It also allocates the cache and packs the base-2
logarithms of tile dimensions. The routine matches 743 code bytes and
50 LE relocation sites per executable.

The profiling report prints each engine category's share of work and
elapsed time, followed by the overall frame rate. The report and
its format strings match 574 bytes and 16 LE relocation sites per
executable.

The timing reset clears profiling counters, frame and animation ticks,
and shared serial timestamps. The segment-box test rejects endpoints
outside the same boundary, then checks crossings of the diagonals.
Together the routines match 365 code bytes and six LE relocation sites
per executable.

Screen capture reads pixels from the current VGA or linear framebuffer,
writes a PCX header, and encodes runs of up to 63 pixels. The routine
uses the filename template `capturxx.pcx`. The capture routine, planar
pixel reader, and filename match 1,278 bytes and 55 LE relocation sites
per executable.

The vector angle helper uses axis and diagonal shortcuts and a signed
lookup for other vectors. One square-root helper rescales a table lookup.
The other uses integer Newton iteration. These three routines match 352
code bytes and four LE relocation sites per executable.

The tile-copy routine copies a rectangle between cached tiles in
column-major order. It loads either tile on a cache miss, rejects tiles
with nonpositive dimensions, wraps source coordinates, and clips writes
to the destination bounds. Source pixels with palette index 255 leave
the destination unchanged. The shared assembly matches 318 code bytes
and eight LE relocation sites per executable across both releases.

The tile-atlas text renderer uses an 8-by-8 glyph atlas from a cached tile.
It selects the VGA write plane in planar mode and programs bank registers
in the supported banked modes, restoring the display bank afterward.
Palette index 255 leaves the framebuffer unchanged when the background
argument is also 255; otherwise it writes the supplied background color.
The shared routine matches 610 code bytes and 17 LE relocation sites per
executable across both releases.

The decimal-number wrapper builds a signed text buffer, removes leading
zeroes, and calls the tile-atlas text renderer. The reconstruction preserves
the original signed divisions and zero/sign handling. It matches 471 code
bytes with no LE relocation sites in each executable.

The masked drawing pass Shell-sorts the projected sprite lists by depth.
It interleaves sprites with masked walls using sprite/wall ordering tests
and overlapping screen ranges, compacts the remaining sprite lists, and
drains both lists. The shared routine matches 847 code bytes and 75 LE
relocation sites in each executable across both releases.

The masked-wall renderer limits the opening to the adjoining sectors'
shared ceiling and floor bounds. It projects every other texture column,
interpolates the columns between them, and handles horizontal flipping.
It resolves animated overlay tiles, palette and panning, then intersects
the opening with saved wall clipping. The routine updates a screen-space
pick result and selects masked or translucent column drawing. The shared
assembly matches 1,708 code bytes and 139 LE relocation sites per
executable across both releases.

The camera-facing world-sprite renderer resolves animated tiles and
scales the sprite using its repeat dimensions and projected depth.
It applies tile offsets and flip flags, selects palette and shade,
clips against sector heights and saved wall occlusion, and updates
the screen-space pick result. Planar VGA and linear framebuffer paths
select ordinary or translucent texture-column drawing. Successfully
drawn sprites can also be marked in the visibility bitset. The shared
routine matches 2,024 code bytes and 89 LE relocation sites per
executable across both releases.

The screen-tile renderer selects a palette and clamped shade, loads the
tile when needed, and optionally centers it using the tile's offsets.
Its flags select viewport-relative coordinate scaling and either view
clipping or full-screen bounds. It supports planar VGA and linear
framebuffer destinations and ordinary or translucent texture columns.
The shared routine matches 996 code bytes and 38 LE relocation sites
per executable across both releases.

The clipped-tile blitter intersects the tile rectangle with the screen
and a caller-supplied inclusive clipping rectangle. It clamps shade,
loads the tile on a cache miss, and prepares four source and palette
pointers for batch drawing. The planar path draws four columns on each
VGA plane; the linear and banked path draws four adjacent columns.
Both paths finish any remaining columns, and the banked modes restore
the display bank. The full routine, including its out-of-line banked
path, matches 1,209 code bytes and 22 LE relocation sites per executable
across both releases.

The height-mapped floor column renderer transforms a column ray using
the view position and sine/cosine values. It traverses a 64-by-64 height
tile paired with a color tile referenced by the sector, projects sampled
heights, and fills exposed vertical pixel runs through the palette's
shade table. It supports planar VGA and linear framebuffer destinations
and stores the remaining lower clip bound after drawing. The shared
routine matches 2,024 code bytes and 61 LE relocation sites per executable
across both releases.

The solid-wall column drawer intersects textured columns with the current
clip bounds, selects palette and distance-based shade, and handles texture
wrapping. It supports planar VGA and linear framebuffer destinations,
batches compatible columns in groups of four, and draws remaining columns
individually. The shared routine matches 2,801 code bytes and 101 LE
relocation sites per executable across both releases.

Restoration totals count the union of successfully compared file ranges.
Shared helper tails and strings checked by multiple routines contribute
once. This corrects 102 bytes of duplicate counts per game executable in
the earlier arithmetic totals. At that checkpoint, LE loader checks remained separate because
their fixup records still came from the originals. The source-only loader
checkpoint below removes that build dependency.

The masked texture-column drawer shares the solid-wall drawer's texture
wrapping, clip intersection, and palette/shade setup, while preserving
pixels whose texture index is 255. It draws compatible columns in batches
of four and finishes the remaining columns individually in planar VGA or
linear framebuffer modes. All exits share the solid-wall epilogue, which
counts once in restoration coverage. The masked drawer adds 2,615 code
bytes and 86 LE relocation sites per executable across both releases.

The translucent span pass selects VGA write planes when needed, skips
closed columns, and dispatches its column helper across the screen span.
The helper clips against the projected wall opening and current clip
bounds, computes palette shade and wrapped texture coordinates, and
selects the planar or linear destination. The configuration byte selects
translucent drawing or its masked fallback. Together the routines match
804 code bytes and 44 LE relocation sites per executable across both
releases. Their shared return helpers count once in restoration coverage.

Engine initialization resets viewport and picking defaults, clears palette
pointers and tile-cache entries, and initializes visibility and input state.
It saves and installs interrupt vectors, programs the timer, and dispatches
mode-specific display setup through two code-pointer tables. The adjacent
mode handlers update framebuffer, bank, and display state. The shared block,
including its tables and alignment instruction, matches 1,386 code bytes
and 124 LE relocation sites per executable across both releases. Build
metadata preserves the original relocation-record widths and the differing
runtime call targets and configuration addresses.

Engine shutdown stops the active video and controller paths, restores the
saved timer, keyboard, and divide-error vectors, resets the PIT divisor,
closes the resource handle, and frees palette/framebuffer allocations.
Frame presentation dispatches through a five-entry mode table, copies or
switches framebuffer pages, and updates the display start for 200-, 350-,
and 480-line modes. The higher-resolution paths synchronize to vertical
retrace. Together shutdown and presentation match 935 code bytes and 62
LE relocation sites per executable across both releases.

The standalone map-file loader reads the version-4 header and geometry,
clears the sprite and wall visibility bitsets, and rebuilds sprite sector
and status lists as it reads the 40-byte sprite records. Its paired saver
writes the map header, 32-byte sectors and walls, then active sprites in
status-list order. The routines preserve the originals' file-open and
version-error paths. Together they match 836 code bytes and 26 LE
relocation sites per executable across both releases.

Palette loading reads RGB and shade data and expands the optional
triangular translucency data into a symmetric table with an identity
diagonal. If allocation fails, it can reserve space from the tile cache.
Display setup programs BIOS mode 13h and the selected VGA plane or bank
registers, clears framebuffer memory, and uploads RGB palette entries.
The neighboring horizontal plane-span helper projects texture coordinates,
applies axis swap and flip flags, clamps shade, and selects planar or
linear span drawing. Palette loading, display setup, and plane spans match
1,987 code bytes and 91 LE relocation sites per executable across both
releases.

Hit scanning traces a segment through queued sectors, tests wall intersections
and sector plane crossings, and checks sprites using tile dimensions and
repeat values. It retains the closest hit and its coordinates. The nearby-tag
query follows the viewing direction, checks sector, wall, and sprite low/high
tag pairs, and returns the nearest tagged candidates. The two shared routines
match 3,167 code bytes and 68 LE relocation sites per executable across both
releases. The intersection helper is checked by `verify_visibility`. The hit-scan
return lands on the final six bytes of the 2,408-byte `music_playback` span,
checked by `verify_music_playback` in all four builds. Those shared bytes count
once in restoration coverage.

Palette remapping builds an indexed shade table from the base table and a
color-remapping vector, allocating or reserving tile-cache memory as needed.
The VESA helper obtains mode information through DPMI, derives the bank shift,
and selects the BIOS mode. Copy-display setup programs VGA timing registers;
its framebuffer helper switches banks and packs even and odd pixels into VGA
planes. The timing helper measures retrace intervals with the PIT and VGA
status port. These five routines match 1,040 code bytes and 27 LE relocation
sites per executable across both releases.

The real-mode driver helpers obtain interrupt vectors through DPMI 0200h
and recognize the `SpaceWare (R)` signature after the vector's three-byte
jump. They allocate a 256-byte conventional-memory packet with DPMI 0100h,
copy packet bytes in either direction, and write its two-byte sentinel.
The call wrapper invokes the configured interrupt through DPMI 0300h,
returns the low word of the real-mode EAX, and optionally retrieves 28
packet bytes. The function-24h query copies selected returned register
fields through optional pointers. The eight routines match 1,128 code
bytes and nine LE relocation sites per executable across both releases.
This adds 1,128 unique restored bytes to each game image; the complete
standalone game-image assembly stage remains incomplete and C conversion
has not started.

Driver initialization scans all interrupt vectors for the SpaceWare signature,
allocates its packet, and invokes function zero; paired wrappers invoke
functions 20h and 1Fh. The mouse-extension initialization resets interrupt 33h,
allocates a conventional-memory packet, and probes function 53C1h. It saves the
first returned packet byte and frees the allocation on an unsuccessful probe.
The callback entry restores DS, forwards register fields and an optional
packet pointer to a near callback, and returns far. Packet wrappers retain
the original ten- and fourteen-byte MOVS copies and direction-flag dependence.
Other helpers encode the fields for function 5330h, query function 53C2h,
simulate interrupt 33h, and allocate/free DOS memory through DPMI. These fifteen
routines match 1,820 code bytes and 89 LE relocation sites per executable
across both releases, adding 1,820 unique bytes to each game's coverage.
The allocation code retains the original packed-selector dword loads,
arithmetic shifts, and partially defined selector return registers. This
checkpoint does not complete standalone game images or start C conversion.

FLI playback reads the AF11h file header and F1FAh frame headers, dispatches
chunks through a six-entry relocated table, decodes byte runs and line deltas,
and uploads VGA palette triples. The patched player adds input-status checks
and early exits; its decoder routines omit the retail stack probes. The delta
decoder preserves partial-register writes and jumps to the frame reader's
five-pop/RET tail. Pointer-slot allocation/release, DPMI block and DOS-selector
helpers, and byte-port I/O are also reconstructed. The code-object storage
aligns the memory-information buffer to sixteen and emits its zero-filled
reserved bytes; the amount of leading padding differs in all four images.

The sixteen routines plus storage match 1,481 / 1,480 bytes in retail campaign
and prologue, and 1,462 / 1,458 bytes in their patched counterparts, with twelve
LE relocation sites per executable. The eight-byte port-input helper already
belongs to the serial-shutdown comparison range. Counting that overlap once,
this checkpoint adds 1,473 / 1,472 / 1,454 / 1,450 unique bytes respectively.
The helper verifier now accepts explicit per-edition offsets, lengths, fields,
and assembly defines; it still compares complete spans and complete LE sites,
objects, targets, and record widths. No source-only whole-game SHA is proven
by these checks, and C conversion remains unstarted.

Palette-effect setup programs red and blue VGA ramps, allocates shade tables
14 and 15, and maps base-palette intensities into those ramps. The audio
backend allocates a DOS DMA buffer and four sample-cache slots, issues DSP
reset and playback commands, installs interrupt 0Fh, and configures DMA
channel one. Sample loading skips a 44-byte file header and reads at most
32 KiB. Channel setup retains the original prefix-name comparisons and cache
replacement flow, and constructs signed volume tables. The mixer consumes
four fixed-point sample positions, sums their table entries, and clamps each
unsigned output byte. The interrupt handler splits transfers at 64-KiB
boundaries and alternates two 256-byte output buffers before acknowledging
the DSP and master PIC.

These nine routines match 2,059 code bytes and 99 LE relocation sites per
executable across both releases. Two explicit shared tails add another 24
checked bytes: the sixteen-byte PIC/register/IRETD tail and the eight-byte
channel-setup return. Both tails were already covered by other restored
routines, so their bytes count once and the unique increase remains 2,059
per image. The original reset-response overwrite, segment/direction-flag
assumptions, and shutdown behavior are retained. These span checks do not
prove source-only whole-game SHA matches; C conversion remains unstarted.

The remaining engine table initializer builds 2,048 integer square-root
entries, loads the original table/setup file blocks, and initializes the
view table once. The heap wrappers retain selector extraction, allocation
retries, expansion paths, and activity-byte writes. Buffered seek preserves
pending output and reuses input-buffer ranges where possible. Item reading
retains binary and text paths, short-read accounting, and the original
32-bit size multiplication. Text input consumes the byte following CR and
recognizes control-Z. Formatting and exit helpers preserve argument-list
indirection and callback ordering. The pattern-fill helpers retain byte
probes, rotating patterns, alignment stores, and their interior entry.

The FX/music front ends now express twenty complete dispatch tables with
156 entries, including targets outside their own source spans. Device
selection, configuration records, error-message selection, and per-device
register/stack/error behavior are retained. Numbered operation names and
byte-valued music-control names intentionally leave unresolved backend
semantics open. The source includes explicit callable-entry aliases after
the tables and preserves alignment instructions and reserved zero bytes.
Together these 39 source blocks reproduce 4,676 unique bytes and 287 LE
relocation sites in each game executable. Current/parent verification
confirms the increase with comparison ranges counted once. Standalone
whole-game assembly remains incomplete and C conversion has not started.

The music configuration helpers now bind their explicit code-object callback
records, including device probes, optional callbacks, and zero entries. Music
fades use seven-bit fixed-point accumulation and scheduled tasks, retaining
the original signed duration divisions. The timer task queue allocates
32-byte nodes, maintains priority order, saves the next node before callbacks,
and supports removal during callback execution. Critical sections in PIT programming, frequency
changes, and queue operations retain their EFLAGS/CLI/POPFD sequences; the
remove-task success path then changes arithmetic flags with XOR. Vector
installation/shutdown and BIOS tick chaining retain their original ordering.
The interrupt handler restores its register/selector frame and returns through
IRETD. Task callbacks must preserve EBX, which holds the prefetched next node.

Stream helpers retain mode parsing, sharing/access/translation flags, append
seeking, and stream-slot cleanup/linking. DOS date/time wrappers, the explicit
base-36 digit string, and unsigned/signed integer conversion are reconstructed.
The prologues include two extra buffer-formatting helpers totaling 65 bytes;
their source emits no bytes in campaign builds. A following alignment byte is
present only in the campaigns. All edition offsets and lengths are explicit.
These 34 source blocks add 2,556 unique bytes and 104 LE relocation sites per
campaign build, or 2,620 unique bytes and 105 sites per prologue build. The
prologue-only callback binding accounts for the extra relocation. Comparison
ranges remain counted once. Standalone whole-game assembly is incomplete,
and C conversion has not started.

The four LE loader fragments now assemble independently from a common header/
object/page/name/fixup encoder and four explicit declaration files. The files
specify page-relative signed source offsets, target objects and offsets, and
the original two- or four-byte target-record widths. Record order, cross-page
entries, page offsets, module names, and final 512-byte alignment are retained.
The fragments contain 11,815 / 9,906 / 11,801 / 9,906 fixup records in retail
campaign/prologue and patched campaign/prologue respectively. Their exact
sizes are 98,632 / 83,272 / 98,120 / 82,760 bytes. All four pinned fragment
SHA-256 checks and complete comparisons with separately identified references
pass. An isolated test copies only the builder and loader assembly files into
a fresh tree and rebuilds all variants without the archive, parser, or verifier.

Those loader bytes now qualify for independently restored source coverage and
are counted once. The source-coverage totals therefore rise to 54.01%, 62.60%,
52.83%, and 60.90%; code/data-only coverage remains 27.59%, 36.99%, 27.09%,
and 36.06%. No new payload instruction bytes are claimed in this checkpoint.
The fragments begin at file offset 28B8h and exclude the DOS extender stub and
both object payloads. They are not complete game executables, and these
fragment hashes are distinct from the pinned whole-game hashes. Source-only
whole-game assembly and the subsequent C conversion remain incomplete.

The shared 10,424-byte MZ DOS extender stub is now reconstructed as 16-bit
assembly and typed initialized data. Its six relocation entries, Watcom
runtime banner, EXEC helper blocks, environment/error strings, stream state,
and initialization records are preserved. String helpers retain overlapping
TEST/STOSB and TEST/DEC instruction entries. The 256 three-byte interrupt
slots preserve INT3/NOP/RET and the special INT 25h/26h wrapper jumps.
The standalone builder pins the complete stub SHA-256, and all four original
prefixes match. Combining this stub with the source-only LE loader produces
all four container prefixes without original files. The isolated test now
copies only their builders and assembly inputs and builds those prefixes.
These add 10,424 unique source bytes per game image; object-payload coverage
is unchanged. Complete game-image SHA matches and C conversion remain unproven.

The runtime suffix now includes stream closing and slot release, temporary-file
name construction, the linear congruential random-number state and seed helpers,
two absolute-value entries, and item-oriented buffered writing. The write helper
retains direct binary writes, buffered chunks, text-byte translation, stream
status restoration, and conversion of byte counts to completed items. Campaigns
also contain the bounded NUL-padding string copy and a second 65-byte buffer
formatter pair. These emit no bytes in prologue builds. Prologue write, absolute,
and random routines occur in a different order, recorded by explicit offsets.
The patched editions add a 27-byte cached-or-DOS console-input helper at different
positions; its two data fixups retain their original target-record widths.

The new comparison ranges add 829 / 726 / 856 / 753 unique bytes in retail
campaign/prologue and patched campaign/prologue respectively. All code bytes and
LE source sites, target objects, target values, and record widths match. Source
coverage is now 57.02%, 66.04%, 55.79%, and 64.25%. Payload-only contributions
are 27.81%, 37.21%, 27.31%, and 36.29% of the original file sizes. Complete
standalone game images and their whole-file SHA-256 matches remain incomplete;
C conversion has not started.

The following file-handle block is now restored across all four editions:
shared DOS open/create and access/translation flags, raw device mode, reads,
closes, writes, file length, and seek. Read and write helpers preserve DOS carry
packing, error paths, CRLF/control-Z translation, append seeking, dynamic
stack buffering, and short-write results. The block also includes interrupt
vector retrieval, software interrupt wrappers with default or explicit segment
registers, word port output, substring search, and three zero alignment bytes.
Substring search retains the overlapping TEST/DEC and TEST/MOV instruction
entries used by its single-byte and scanning paths.

These thirteen blocks add 1,747 unique bytes per edition and four LE fixup
sites each, preserving source positions, objects, targets, and record widths.
Source coverage rises to 57.49%, 66.57%, 56.25%, and 64.78%; payload-only
contributions are 28.28%, 37.75%, 27.77%, and 36.81% of original file sizes.
The launcher remains complete. Standalone whole-game builds and their full
SHA-256 matches are still incomplete, so C conversion remains unstarted.

The next runtime block now restores stack probing and overflow reporting,
segment-register capture, logical stream position, calibrated delay dispatch,
selector-based allocation/release, region growth, and DPMI/DOS allocation fallback.
The allocator preserves free-list splitting and unlinking, adjacent coalescing,
its interior release entry five bytes after the shared early-return jump, and
original instruction widths. Stream helpers cover flushing, errno and DOS-error
addresses, buffer allocation with embedded one-byte fallback, translated byte
input, refilling, raw handle reads/positions, and formatted stream output.

A further 23-byte input-status helper and one alignment byte exist only in patched
editions. It checks the cached console byte before DOS function 0Bh and preserves
CBW/CWDE sign extension. Explicit edition offsets also keep the two six-byte
error-address helpers distinct despite their otherwise identical instruction
shape. These 25 source blocks add 2,109 unique bytes and 36 LE fixup sites in
each retail executable, or 2,133 bytes and 37 sites in each patched executable.
All bytes and LE source sites, objects, targets, and record widths match.
Source coverage is 58.05%, 67.22%, 56.81%, and 65.42%; payload-only contributions
are 28.84%, 38.40%, 28.33%, and 37.45% of original file sizes. Complete standalone
game images and their pinned whole-file SHA-256 matches remain incomplete;
C conversion remains gated on that assembly-stage result.

The DOS runtime tail now includes two-pass command-line argument construction,
quoted/backslash-aware token splitting, terminal detection and lazy standard
handle flags, DOS-to-errno translation, and stack availability. Both register-
record software-interrupt wrappers preserve segment handling, input/output
register layouts, carry results, and their dispatch through 256 three-byte
INT/RET slots. Slot 3 retains INT3/NOP/RET. The table is emitted by assembly
iteration and contains no original-file dependency.

Delay calibration and millisecond delay, page-aligned extender allocation,
program-break resizing with its shared outer epilogue, raw append-aware writes,
masked/all-stream flushing, and echoed console input are also restored. The
argument-copy loop retains its original F2-prefixed MOVSD/MOVSB instructions.
These 25 blocks add 2,284 unique bytes and 37 LE fixup sites per edition; every
code byte and fixup site/object/target/record width matches. Coverage is now
58.67%, 67.92%, 57.41%, and 66.10%. Payload-only contributions are
29.45%, 39.10%, 28.93%, 38.14% of original file sizes. Standalone
whole-game images and their pinned SHA-256 matches remain incomplete, and
C conversion has not started.

The DMA/audio-support block is now reconstructed through retail campaign code
offset 30E00h. Its eight 32-byte DMA records explicitly declare availability,
byte/word channel mode, and mask/mode/flip-flop/page/address/count ports. The
helpers retain channel validation, transfer programming, address readback,
remaining count, and relocated error-message dispatch. The adjacent utilities
cover environment lookup, ASCII uppercase, string-scanner callbacks, formatted
string scanning, and slash/dash command-line option lookup.

Pitch-table construction and signed-cent pitch scaling retain x87 operations,
fixed-point conversion, and octave shifts. Voice support preserves 221-byte
record strides, callbacks, nested critical-section calls, direct port I/O,
16-bit PUSHF/POPF encodings, shared returns, and stack argument cleanup. Helpers
whose full contracts remain unclassified keep address-based names. The floating
integer helper restores the original x87 control word after truncating ST0.
All instruction encodings, padding, code pointers, and data references are
explicit assembly source; the typed DMA table has no reference-file input.

These 51 source blocks add 7,520 unique bytes and 136 LE relocation sites per
edition. Complete byte comparisons and relocation source/object/target/width
checks pass in all four images. Source coverage is 60.68%, 70.24%, 59.38%, and
68.36%; payload-only contributions are
31.47%, 41.41%, 30.90%, 40.40% of original file sizes. Complete
standalone game images and pinned whole-file SHA-256 matches remain incomplete;
C conversion has not started.

The math/music block now restores the x87 power routine, unsigned-AX repeated-
squaring helper, and two-double stack wrapper. Integer-exponent fast paths,
negative-base handling, floating status transfers, runtime error branches,
WAIT instructions, x87 stack operations, and RET 10h cleanup retain their exact
encodings. Music runtime error strings use an explicit nineteen-entry relocated
code table, followed by device-name lookup and bounded stream line input.

Patch-file routines recognize the GF1PATCH110 signature and version text, retain
header/sample parsing, and preserve file-close and error paths. The adjacent
music operations retain channel records, critical-section nesting, callbacks,
shared epilogues, and their four-entry relocated dispatch table. Unclassified
operations and helper contracts retain address-based names.

These 23 source blocks add 5,132 unique bytes and 118 LE relocation sites per
edition. The preceding sixteen bytes were already restored and are not counted
again. All new code bytes and fixup source sites, objects, targets, and record
widths match in the full verifier. Source coverage is 62.06%, 71.82%, 60.73%, and
69.90%; payload-only contributions are
32.84%, 42.99%, 32.25%, 41.94% of original file sizes. Complete
standalone game images and their pinned whole-file SHA-256 matches remain
incomplete; C conversion has not started.

Thirteen further music-engine routines now cover retail campaign offsets
3221Ch through 33810h, with explicit layouts for all four editions. The source
retains 33-byte channel and 18-byte note record accesses, voice selection and
register port I/O, callback binding, nested critical-section calls, 16-bit
PUSHF/POPF, and all shared returns and alignment instructions. Operations whose
complete contracts are still unclassified retain their original-address names.

The block adds 5,620 unique bytes and 187 LE relocation sites per edition.
The full verifier matches every byte and relocation source/object/target/record
width. Source coverage is now 63.56%, 73.54%, 62.20%, and 71.58%; payload-only
contributions are
34.35%, 44.72%, 33.72%, 43.62% of original file sizes. Complete standalone
game images and their pinned whole-file SHA-256 matches remain incomplete;
C conversion has not started.

The remaining music-driver block now extends through retail campaign offset
355DCh. It preserves channel/voice record operations, callback state, interrupt
flags, port writes, shared returns, and explicit zero alignment. Adjacent runtime
helpers restore signed decimal parsing, standard-stream initialization and close
entries, DOS file deletion, fatal memory reporting, and base-36 integer output.
The digit alphabet is declared as a 37-byte string. The prologues place the
fatal/conversion group before the stream helpers; edition offsets preserve that
ordering without duplicating comparison ranges.

The formatted-input engine and its conversion, pushback, scanset and assignment
helpers now match, along with bounded/unbounded ASCII case-insensitive compares.
Six decoded instructions explicitly retain original operand/segment or repeat/
operand prefix ordering that NASM otherwise reverses. Those instruction forms
contain no LE operands, and their complete bytes match all four editions.

These 35 source blocks add 7,628 unique bytes and 237 LE relocation sites per
edition. Every byte and LE source/object/target/record-width check passes.
Source coverage is now 65.60%, 75.89%, 64.20%, and 73.87%; payload-only
contributions are
36.39%, 47.07%, 35.73%, 45.91% of original file sizes. Complete standalone
game builds and their pinned whole-file SHA-256 matches remain incomplete;
C conversion has not started.

Voice-support routines now extend through retail campaign offset 366EEh. They
preserve callback-slot wrappers, port rebasing, voice register writes, word-port
reads, critical nesting, pending-flag service, and memory-record allocation and
release paths. The I/O polling helper retains LOOPNE and its incoming-flags
contract. The critical-state initialization, enter/try-enter/leave, and empty
callback entries are explicit bounded routines. Alignment bytes between those
helpers are declared as zeros rather than decoded across routine boundaries.
Operations with unclassified contracts retain their original-address names.

These 44 source blocks add 4,370 unique bytes and 193 LE relocation sites per
edition. All bytes and LE source/object/target/record-width tuples match in the
full verifier. Source coverage is 66.78%, 77.24%, 65.35%, and 75.18%; payload-only
contributions are
37.56%, 48.41%, 36.87%, 47.22% of original file sizes. Complete standalone
game builds and their pinned whole-file SHA-256 matches remain incomplete;
C conversion has not started.

The runtime/library block now extends through retail campaign offset 37AD5h.
It restores floating-format callback setup, x87 detection and initialization,
context save/restore, extender-specific interrupt/exception handling, exponential
calculation and power-error dispatch. The two exponential comparison limits are
explicit IEEE binary64 bit patterns. File open/read/close/seek wrappers, vector
helpers, PIC acknowledgement, word-scanning string comparison, port routines,
floating-format/input callbacks, and bit-level double-to-float conversion retain
their original instructions and contracts.

The two adjacent interrupt entries retain register/segment saves and IRETD.
Their trailing zero region and the leading alignment before the port helper are
separate data declarations, preserving actual callable boundaries. Shared stack
entries, WAIT/control-word operations, machine-control instructions, saved
vectors, and failure paths remain explicit assembly. Unclassified helper
contracts retain address-based names.

These 62 source blocks add 5,095 unique bytes and 149 LE relocation sites per
edition. Every byte and LE source/object/target/record-width tuple matches in
the full verifier. Source coverage is 68.14%, 78.80%, 66.69%, and 76.71%;
payload-only contributions are
38.93%, 49.98%, 38.21%, 48.75% of original file sizes. Complete standalone
game images and their pinned whole-file SHA-256 matches remain incomplete;
C conversion has not started.


The x87 emulator reconstruction now extends through retail campaign offset
389D1h. Its 80-bit zero constant, eight stack-transition records, eight tag-mask
records, and condition-code lookup bytes are explicit typed declarations.
The four leading dispatch tables contain 24, 24, 64, and 64 code pointers;
every pointer is symbolic and its LE record is checked independently.

Both exception entries, the prefix and ModR/M dispatcher, effective-address
handlers, emulated stack/tag updates, and memory-operation handlers retain their
segment overrides, shared continuations, register saves, and IRETD contracts.
Eight segment-register loads explicitly request their original operand-size
prefixes. The next inline register-operation dispatch table remains outside
this checkpoint.

These four source blocks add 3,836 unique bytes and 213 LE relocation sites
per edition. The integrated verifier matches every byte and LE source, object,
target, and record width in all four editions. Coverage-union tests pass.
Source coverage is 69.17%, 79.98%, 67.69%, and 77.86%; payload-only contributions
are 39.95%, 51.16%, 39.22%, and 49.90% of original file sizes. Complete source-only
game images and their pinned whole-file SHA-256 matches remain incomplete;
C conversion has not started.


The x87 register-operation tables, handlers, and arithmetic/math helpers now
extend the contiguous restored runtime through retail campaign offset 3AC7Ch.
Nine inline subdispatch tables have eight symbolic code pointers apiece.
The register handlers preserve emulated stack/TOP/tag updates, condition codes,
shared continuations, segment overrides, and original register-width operations.

The arithmetic core retains extended-precision add/subtract, multiply/divide,
normalization, integer/binary32 conversion, and alternate stack/register entries.
The remaining math helpers preserve their rounding modes, argument reduction,
classification, and shared Horner evaluators. Thirty-two mantissa masks are
computed declarations. Thirty-eight extended-precision constants are explicit
64-bit integer significands plus 16-bit sign/biased-exponent fields, matching
the ten-byte loads and coefficient strides in their consumers. The coefficient
sets and four fractional powers of two retain their exact bit patterns; decimal
comments are approximations only. Nine word-sized coefficient-start indexes and
all alignment instructions/bytes are declared separately from instruction code.
Address-based helper names remain where the precise public contract is uncertain.

These 21 source blocks add 8,875 unique bytes and 187 LE relocation sites per
edition. All four integrated builds match every byte and LE source, object,
target, and record width. Coverage-union tests pass. Source coverage is
71.55%, 82.71%, 70.02%, 80.53%; payload-only contributions are
42.33%, 53.89%, 41.54%, 52.57% of original file sizes. The full standalone game builds and
pinned whole-file SHA-256 matches remain incomplete; C conversion has not started.


The late runtime and renderer source now reaches retail campaign offset 3C594h,
joining the already restored final drawer. This closes the remaining tail of
the code object. The new source retains the x87 generation probe, math-error
callback/default-result handling, DOS read/write/open/close wrappers, exponent
formatting, decimal conversion, binary64 classification, and digit arithmetic.

The decimal power table is a typed high-dword/low-dword record sequence: zero,
10^0 through 10^19, and an all-ones upper sentinel. Its CALL/POP address getter
remains explicit. Four three-byte zero alignment regions are data declarations;
the overlapping TEST-AL/STOSB entry in digit copying is preserved as a shared
instruction stream. The renderer state is five dwords plus one rotation byte.

Renderer setup, span loops, and column write variants preserve writable
instruction fields, original 88888888h placeholders, shift operands, lookup
bases, framebuffer strides, and NOP alignment. These patch locations remain
code-object symbols with exact LE relocation evidence, including references
into instruction operands. No production build path reads the original files.
The current verifier still uses those files as comparison oracles.

These 28 blocks add 6,424 unique bytes and 211 LE relocation sites per edition.
Every byte and LE source/object/target/record-width tuple matches in all four
integrated verifier runs; coverage-union tests pass. Source coverage is
73.27%, 84.69%, 71.71%, 82.46%; payload-only contributions are
44.05%, 55.87%, 43.23%, 54.49% of original file sizes. Full standalone game images and
pinned whole-file SHA-256 matches remain incomplete; C conversion has not started.


The shared audio/library gap from retail campaign 267D0h through 2E6E7h is
restored. The source preserves the backend query/operation dispatchers, IRQ/PIC
mask handling, hardware port I/O, interrupt entries, audio-format/rate selection,
buffer arithmetic, MIDI parsing, and adjacent shared runtime/stdio helpers.
Uncertain helper contracts retain retail-address names.

The initial data contains two eight-dword IRQ tables, four bytes-per-frame
entries, and seven 20-byte backend capability records. Consumers establish the
20-byte stride, format-mask field, and minimum/maximum rate fields. The second
IRQ table pair and sixteen MIDI high-status-nibble payload lengths are typed
dword declarations. Twelve dispatch tables contain 92 symbolic code pointers.
All code/data boundaries and zero alignment spans remain explicit source.

The prologue executables order several small runtime helpers differently.
Their static per-edition placements are checked independently; the two tiny
callback helpers are anchored to their preceding routine, avoiding ambiguous
matches to similar instruction shapes. Patched editions retain an additional
RET after the callback forwarding jump. Leading zero alignment is 0, 8, 12,
and 4 bytes for retail campaign/prologue and patched campaign/prologue.

The 50 blocks add 32,535, 32,543, 32,548, and 32,540 unique bytes respectively,
with 1,559 LE relocation sites per edition. Every byte and LE source, object,
target, and record width matches in the full verifier. Coverage-union tests pass.
Source coverage is 81.98%, 94.70%, 80.25%, 92.22%; payload-only contributions are
52.77%, 65.88%, 51.77%, 64.26% of original file sizes. Full standalone game images and
pinned whole-file SHA-256 matches remain incomplete; C conversion has not started.


The remaining early code is now explicit edition-selected assembly: palette and
video-port operations, picture/resource loading, interface callbacks, input/UI
controls, and the additional prologue control paths. Inline switch tables are
symbolic code pointers; zero alignment and shared entries remain explicit.
The code-object origin contains the trap loop and thirteen NOPs. An 80-space
NUL-terminated text scratch buffer is present in both retail images and patched
prologue, and omitted in patched campaign. Five campaign row dwords and ten
tile-number words complement the already restored prologue interface tables.
The final one-to-three zero bytes before each LE runtime entry are declared.

These seven blocks add 7,512, 10,667, 7,396, 10,669 unique bytes in retail campaign/prologue
and patched campaign/prologue order, with 375, 660, 380, 666 LE sites respectively.
All current-source bytes and LE source/object/target/record-width tuples match
in the full verifier; coverage-union tests pass. No unknown code-object gaps
remain in either prologue executable. The campaign-specific large game-logic
region and initialized-data gaps remain unfinished.
Source coverage is 83.99%, 97.98%, 82.19%, 95.42%; payload-only contributions are
54.78%, 69.16%, 53.71%, 67.46% of original file sizes. Complete standalone game images
and their pinned whole-file SHA-256 matches remain incomplete; C has not started.


The remaining campaign game-logic region is now edition-selected assembly:
retail 24D4h through F420h and patched 2452h through F2C3h. All instructions,
state operands, direct-call continuations, branches, and zero alignment match.
Nine switch tables contain 110 symbolic code pointers per campaign build.
The adjacent descending case-value array is 29 explicit words; its REPNE SCASW
consumer retains its original count of 30 and the exact adjacency to the first
word of the following 30-entry pointer table. That layout is preserved without
substituting a different lookup algorithm.

The new block adds 53,068 retail and 52,849 patched campaign bytes, with 3,463
and 3,450 LE sites respectively. It emits no prologue bytes. Every current-source
byte and LE source/object/target/record-width tuple matches in the full verifier;
coverage-union tests pass. All four code objects now have complete verified
source coverage, including their alignment/data declarations. Initialized data
still has six uncovered regions per executable; this is not yet a standalone
whole-game build or a complete output-SHA result.
Source coverage is 98.21%, 97.98%, 96.05%, 95.42%; payload-only contributions are
69.00%, 69.16%, 67.57%, 67.46% of original file sizes. Complete standalone game images
and their pinned whole-file SHA-256 matches remain incomplete; C has not started.


The initialized-data reconstruction is complete. Messages and filenames are
literal strings with explicit control bytes. Runtime declarations include
binary64 limits, eight word-exponent/binary64 scaling records, heap sentinels,
exit callbacks, twenty packed 26-byte stream records, DOS error translations,
handle flags, and backend initial state. The OPL bank contains 174 eleven-byte
two-operator patches and a 128-entry percussion map. Voice/music data includes
hardware ports, callback slots, the 617400/voice-count rate table, packed saved
interrupt records, volume/pitch lookups, and the software-FPU context.

Game data retains word-indexed tables, thirty-five five-byte records, edition
state defaults, and patched VGA character/attribute cells. The patched numeric
table is 1,872 explicit dword constants below one million, identical in both
patched executables. Its purpose remains unconfirmed; no direct LE reference
into that array was found. Its dword layout and placement between the adjacent
game-state fields are preserved. The VGA drawing loop consumes 80 columns by
eight rows; the source also preserves the remaining 82 cells in the stored asset.

Previously Python-emitted fixed literals, callback records, and code-page
alignment now have explicit assembly declarations. The callback table emits
six-byte records; the stored file omits the last high pointer byte supplied by
the loader's zero-filled page tail. Its LE record retains the full pointer width.

`tools/build_game.py` now assembles all complete images from tracked assembly
and `tools/game_build_manifest.json`. The manifest contains assembly invocations,
source placements, and slices, rather than captured original bytes. Conflicting
fragments, uncovered bytes, wrong sizes, and wrong complete hashes are rejected.
`record_game_build_manifest.py` records only successful source-provenance
comparisons and fails if any compared payload lacks assembly attribution.
The recorder replay reproduces the committed manifest exactly.

Fresh complete outputs match all four pinned game SHA-256 values and the shared
launcher SHA-256. The isolated integration test copies only source, manifest,
and builder modules, excluding all originals, the parser, and the verifier;
all five fresh output hashes match there as well. All six tests pass. Assembly
restoration and standalone whole-image completion are now 100%.

The first production C replacement is `runtime_zero_result`: defined C returning
zero through Watcom's EAX result convention. Watcom 10.5 with `-3r -mf -s -os`
emits exactly `31 C0 C3`, preserving the original register and flag effects.
The four code-object offsets are 0x3BAC2, 0x33DA2, 0x3B992, and 0x33D82
(retail LA/LT, patched LA/LT). Every complete three-byte span matches and
has no LE fixups. Its forwarding callback keeps the accepted assembly jump.
This establishes the compiler/ABI contract for this leaf, not a general claim
about the original compiler or other routines.

The production builder optionally substitutes the extracted C object code for
that assembly manifest entry. All four complete game SHA-256 values and the
shared launcher hash remain exact. C attribution is now 506 bytes per game,
2,024 bytes across all five complete images: 0.140941% of combined file sizes.
This includes 192 instruction bytes and 1,832 readonly data bytes across the four
games. No inline assembly is present in the C source. Remaining fragments retain
their accepted assembly sources. The isolated
complete-build tests exercise both the assembly baseline and C mode without
originals, the LE parser, or the reference verifier. The object binder currently
supports complete relocation-free leaves and the qualified external tail jump;
further C replacements need qualified binding for their actual records and LE tuples.

The two 32-bit absolute-value entries now also use defined C. A signed `long`
argument arrives in EAX; negative values are converted to unsigned and subtracted
from unsigned zero. This preserves `LONG_MIN` as the original `0x80000000`
machine result without signed overflow. The compiler emits exactly
`85 C0 7D 02 F7 D8 C3`: test, conditional branch, negation, return.
The common C body is compiled separately for the historical integer and long
entries and placed at their distinct original addresses. The campaign code calls
both entries through EAX and consumes the original result bits. All eight complete
seven-byte spans match their pinned references and have no intersecting LE fixups.
Qualification now uses the existing unified helper-layout catalog, covering both
the final runtime helpers and these earlier suffix helpers. That checkpoint passed
13 tests, including isolated assembly and mixed C/assembly whole-image builds.

The hexadecimal-digit helper and ASCII uppercase helper now also compile to
their full original twelve and fourteen bytes. Hexadecimal conversion performs
unsigned modular addition, then uses the pinned 32-bit target's signed conversion
for the comparison. Each game's three direct callers mask EAX to a nibble;
no LE pointer targets the helper. ASCII uppercase subtracts only for values
between `a` and `z`, preserving all other input values without signed overflow.
The emitted instructions preserve the original register, flag, and stack effects.

The first C data replacement is the 32-entry unsigned mantissa-mask array.
Each initializer shifts `0x7fffffffUL` by an index from zero through 31. Watcom
places the 128-byte readonly array in `_TEXT`/`CODE`, using the leading-underscore
public `_lot7p_extended_rounding_masks`. The existing strict object gate accepts
it without adding support for separate data segments or relocations. The rounding
routine retains its two CS-relative dword mask reads and both code-object LE
references at the original offsets and widths in every game.

Both 37-byte base-36 digit alphabets now compile from a C character-array
initializer, including their final NUL. They retain distinct historical placements
for the earlier and later unsigned integer-formatting routines. Both consumers
read single characters through their original CS-relative table relocations.

The DMA channel table now compiles from eight typed C records. Its eight dword
fields are availability, byte/word channel selection, and the mask, mode,
flip-flop, page, address, and count ports. A compile-time size check fixes each
record at 32 bytes. The four DMA consumers read these fields at the original
offsets and never modify the descriptor array. All 28 incoming reader relocations
for the new tables retain object one, their original target addresses, and
four-byte record widths across the four games.

`tools/probe_c.py` now runs a single candidate with the pinned tools and current
flags without changing the production registry. It preserves object and byte
comparisons in fresh scratch. An intentional alphabet mismatch is rejected at
zero-based byte 34, and even a matching probe reports `production_qualified=false`.

The runtime zero-result forwarding entry now compiles from a normal C return of
the external helper's result. Watcom emits `E9` and a zero dword operand, with one
`FIXUPP32` record `A4 01 16 02 01`. This is a self-relative location-nine dword at
byte one, using empty FLAT group two and external target one. All four manifests
give the callee a caller-relative offset of 650, producing displacement 645 and
the original bytes `E9 85 02 00 00`. No LE loader relocation is needed.

The OMF parser is now a separate module. Its first opt-in binding qualified this
five-byte tail-jump shape, one immediately following fixup, its declared symbol
and site, and a zero addend. It validates module/declaration headers, rejects
duplicate empty declarations and malformed records, and preserves the default
no-fixup extraction path. Qualification also resolves the named helper's actual
address in each edition. The production builder binds against static source
definitions without importing the reference parser. The probe command accepts
explicit `--rel32` declarations for this same qualified form.

At the forwarding checkpoint, all 40 C span/LE qualifications and all 27 tests passed. Fresh isolated
and production builds retain all five complete pinned hashes. The production CLI
now writes `C-ATTRIBUTION.JSON` only after complete-image acceptance. It records
the actual build mode, C instructions, C data, and complete-file denominators;
overlaps count once and conflicting code/data labels fail. The restoration skill
now covers typed data conversion and this split attribution.

The random-seed entry now compiles from a defined C guarded dword store through
the runtime state getter. The getter changes only EAX; its Watcom `modify [eax]`
contract states that observed ABI without handwritten instructions. A pointer-return
C experiment introduced extra EBX saves/copies. The void seed routine instead
reproduces the full 16-byte span, preserving EDX and the incidental EAX result.
The unchanged assembly getter still returns the live writable runtime state.

Watcom emits one `FIXUPP32` record `A4 04 16 02 01` for the seed call operand
at byte four. The binder now accepts this exact zero-addend leaf in addition to
the earlier tail jump, retaining the same strict FLAT external form. The helper
is 42 bytes before the seed entry in every edition; displacement -50 reproduces
the original call. Reference qualification resolves the named helper separately
in all four programs and rejects any intersecting LE fixup. Arbitrary calls,
wrong sites, nonzero addends, changed opcodes, and additional fixups stay rejected.

At the seed checkpoint, all 44 complete C span/LE qualifications and all 28
tests passed. Fresh isolated assembly/C and production builds retain every pinned
whole-image SHA-256. Production attribution is now 64 instruction bytes plus
458 data bytes per game: 256 instruction and 1,832 data bytes across all five
files, totaling 2,088 C-generated bytes (0.145397% of complete file sizes).

The runtime random-next routine now compiles from unsigned 32-bit C. It advances
the state by `state * 1103515245UL + 12345UL` with defined unsigned wraparound,
stores the new state, and returns bits 16 through 30. Its null-getter path returns
zero. The complete 36-byte result preserves EDX and exactly matches the original
in all four programs; no handwritten instructions or embedded code arrays are
used in the C implementation.

The generator adds one observed OMF self-relative call at byte two, with record
`A4 02 16 02 01`. The helper entry is six bytes before the routine, so the bound
call displacement is -12. The exact template joins the two previously qualified
relative leaf shapes; arbitrary call templates remain rejected. The opt-in
PUBDEF32 parser now also rejects nonzero or malformed type indices, closing the
metadata validation gap found during the seed review. Default no-fixup extraction
retains its existing behavior.

After the generator integration and public-type validation, all 48 C span/LE
qualifications and all 30 tests pass. Fresh isolated assembly/C and production
builds match all five complete SHA-256 values. The accepted C contribution is
100 instruction bytes plus 458 data bytes per game, totaling 400 instruction
and 1,832 data bytes across the outputs: 2,232 bytes, or 0.155425% of their
complete file sizes. The assembly baseline remains fully matching.

At the first string checkpoint, the unbounded ASCII case-insensitive comparison
compiled to the complete 55-byte original under Watcom 9.5b with `-4r -mf -s -ot -or`. Unsigned bytes
fold only A-Z, pointer increments follow equal nonzero bytes, and the signed
result is the zero-extended left byte minus the zero-extended right byte. The
source checks the left byte for NUL after equality; the compiler emits the same
right-byte test as the original. This equivalent C liveness change selects the
required BL/BH allocation. Empty integer ABI identities constrain EAX/EDX at
the subtraction without any handwritten instructions. Instruction reordering
places both XORs before the byte moves, completing the raw compiler-byte match.

That checkpoint introduced a separate pinned compiler profile. Earlier C
replacements keep the Watcom 10.5 flags and W32RUN runtime. The initial string leaf
selected Watcom 9.5b and its DOS/4GW runtime. Qualification verifies every
complete leaf and all loader tuples; neither compiler profile can silently fall
back to assembly. The builder stages only the pinned compiler/runtime pair for
each profile and records actual profile names in attribution. The probe CLI
selects a profile explicitly without changing the production registry.

The bounded comparison remained unresolved at that checkpoint and is qualified below.

All 52 C span/LE qualifications and all 39 tests pass at this checkpoint. Fresh
isolated assembly/C and production builds reproduce all five complete hashes.
Each game now uses 155 C instruction bytes plus 458 C data bytes. Across the
five outputs this is 620 instruction bytes and 1,832 data bytes, totaling
2,452 C-generated bytes (0.170744% of their complete sizes). Both compiler
profiles are present in the accepted attribution report; the launcher remains
assembly.

Both complete case-insensitive string comparisons now compile under the pinned
Watcom 9.01 frontend and its separate `386WCGL.EXE` code generator. The profile
uses `-4r -ms -fpc -s -or`, retaining the default balanced size/time bias. The
bounded routine preserves the original zero-count guard, shared zero-result
block, one common epilogue, and loop backedge. Reversing the independent source
updates lets this scheduler emit the original DEC/INC/INC order. The unbounded
routine uses the same profile and still reproduces its entire original 55 bytes.

Analysis of the archived Watcom runtime library found both target byte sequences
in its C object modules. Its small-model/software-FPU metadata motivated the
profile investigation; the 9.5b balanced candidate still cloned both return
tails, while the earlier frontend/code generator preserved them. No runtime
library object is an input to production. Both replacements compile from tracked
C and are accepted only through complete raw compiler-byte and LE checks.

The current production registry therefore needs Watcom 10.5 and 9.01. The
previous 9.5b profile stays available for research, and its earlier accepted
checkpoint remains in Git history. No unconverted routine is counted as C.

All 56 C span/LE qualifications and all 41 tests pass. Fresh isolated assembly/C
and production builds reproduce every complete pinned SHA-256. Each game now
uses 221 C instruction bytes plus 458 C data bytes. Across all five files that
is 884 instruction bytes and 1,832 data bytes: 2,716 C-generated bytes, or
0.189128% of complete file sizes. Attribution records the two profiles actually
used: Watcom 10.5 and 9.01. Full C conversion remains in progress.

The formatted scanner now uses two compiled C string-input callbacks: a complete
29-byte reader and four-byte pushback routine in all four editions. The reader
zero-extends an unsigned input byte, advances only for non-NUL input, and sets
flag bit 1 and returns -1 at the terminator. Pushback ignores the character
argument and decrements the cursor; caller analysis confirms that reachable
pushback paths follow a consumed non-NUL byte. Both preserve the original
register ABI under the pinned Watcom 9.01 profile.

Their shared `scanctx.h` declares callback pointers, the source cursor at offset
8, conversion limit at 12, and byte flags at 16. The scanner reads/writes the
limit as a dword and its flags as bytes. Its caller reserves 20 stack bytes;
this alone does not establish the C structure size, so no such size assertion
is used. Width assertions and exact generated accesses establish the fields
needed by these callbacks. Only declared headers are snapshotted into each
compiler job, and evidence hashes those actual staged bytes.

At this checkpoint all 64 C span/LE qualifications and 45 tests pass, including
isolated source-only assembly and C builds. Fresh production outputs retain all
five pinned whole-file SHA-256 values. Each game uses 254 C instruction bytes
and 458 C data bytes. Across all five files this is 1,016 instruction bytes
and 1,832 data bytes, totaling 2,848 bytes (0.198320% of complete file sizes).
The launcher remains assembly; full C conversion is still incomplete.

The campaign bounded string copy now compiles to its complete 38-byte original
under Watcom 9.01. Explicit C loop labels preserve the original bottom count
test and entry jump; ordinary while-loop forms produced equal-sized code with
a different branch layout. The routine returns the original destination and
NUL-pads to the requested unsigned count without reading beyond the source
terminator. The caller must supply the usual valid bounded-copy buffers.

Only the campaign editions contain this routine. Their manifest placements are
file offsets 261,697 (retail) and 260,844 (patch). The two zero-size prologue
assembly entries have no placements; neither an absent routine nor an empty
span earns C attribution. Qualification now excludes explicitly absent edition
spans while retaining strict checks for all nonzero spans and relocation fields.

All 66 complete C span/LE qualifications and 48 tests pass at this checkpoint,
including isolated assembly and C builds. Fresh production outputs match all
five pinned full-image SHA-256 values. Campaign C instruction attribution rises
to 292 bytes per game, while prologue instruction attribution remains 254; all
four retain 458 C data bytes. Across the five files this is 1,092 instruction
bytes plus 1,832 data bytes, totaling 2,924 C-generated bytes (0.203612%).

Two audio backend table fragments now compile from typed C declarations under
the pinned Watcom 10.5 profile. The 220-byte fragment contains two arrays of
eight 32-bit IRQ values, four frame-width values, and seven 20-byte capability
records. The separate 64-byte fragment preserves a second backend copy of the
IRQ vectors and masks at its original address. Width/structure-size assertions
and the complete compiler-byte comparisons establish their layout. All values
are table data; neither fragment contains machine instructions or pointer fixups.

Tracing all loader-recorded references finds 15 references per game to the first
table, all in `audio_backend_26954.asm`, and five to the second, all in
`audio_backend_query_27ba0.asm`. Those consumers load dword IRQ values and frame
widths, index capability records with a 20-byte stride, test format-mask bytes,
and read rate limits at record offsets 12 and 16. The capability pointer does
not escape to another routine or get used for a store. The const declarations
retain both independent original copies instead of merging their storage.

All 74 C span/LE qualifications and 48 tests pass at this checkpoint, including
isolated source-only assembly and C builds. Fresh production outputs reproduce
every pinned whole-file SHA-256. C instruction attribution remains 1,092 bytes;
C data attribution rises to 2,968 bytes across all four games. Together this is
4,060 C-generated bytes, or 0.282717% of complete output sizes. Each campaign
uses 292 instruction and 742 data bytes, and each prologue 254 instruction and
742 data bytes. The launcher remains assembly. Full C restoration is incomplete.

The complete 4,008-byte shared initialized-data block now compiles as one
writable C structure under Watcom 10.5. Readable string literals preserve the
resource names, diagnostics, embedded control characters, and nonzero padding.
Named byte arrays preserve the 257 character-classification entries (including
EOF), alignment bytes, and masks. Packed binary64 unions store the exact low
and high words while retaining a double member for subsequent typed consumers.
The size assertions and complete compiler-byte comparisons establish all stored
field positions without depending on host floating-point literal rounding.

The consumer pass covered 45 source fragments: 224 incoming LE references in
the retail campaign and 223 in each other game. Screenshot naming reads a
13-byte template into stack storage before editing it. Classification and mask
lookups read bytes, and numeric consumers read qwords or individual dwords. No
direct stores into this block were found, but diagnostic/device-name getters
return pointers, so the C definition conservatively retains writable storage.
The final zero dword at offset 0xfa4 remains the base of an adjacent math-error
pointer table; that table and all its loader fixups stay at their original
positions.

The OMF extractor now has an explicit initialized `_DATA`/`DATA` mode. Its
no-fixup/no-external and single-public/full-initialization requirements do not
relax the default CODE mode. Reference qualification explicitly supports LE
object 2 through complete static-manifest placements, records data-relative
offsets, and rejects slices, duplicates, crossing fixups, and bytes outside the
file, virtual object, or declared stored-page extent. A review caught the need
for the last of these bounds; negative overlay and zero-page cases cover it.

At this checkpoint all 78 complete span/LE qualifications and 61 tests pass,
including isolated assembly and C complete builds. Fresh production images
match all five pinned whole-file SHA-256 values. C contribution totals 1,092
instruction bytes and 19,000 data bytes: 20,092 bytes, or 1.399102% of the five
complete files. Each campaign uses 292 instruction and 4,750 data bytes, and
each prologue 254 instruction and 4,750 data bytes. The launcher remains
assembly; complete C restoration is still in progress.

The 2,044-byte sound-driver initialized-data block now compiles from a writable
packed C structure. Consumer tracing corrected several apparent assembler
boundaries: states at offsets 0x3c, 0x6c, and 0x8c are dwords, and the first
two participate in signed comparisons. The values at 0x48 are three dwords
(0xfff, 1, 8), despite a low-word reader. The channel-operator lookup begins at
0x94 and contains nine pairs of dword indices, including a leading zero before
the old assembly label. Byte operator offsets, dword frequencies/octave bits,
OPL state/ports, the ULTRAMID filename, MIDI port, and polling timeout retain
their observed widths. Zero-initialized byte areas remain writable storage
without assigning unproven field semantics.

Watcom 10.5 emits a 787-byte object for this complete 2,044-byte declaration.
Seven LIDATA32 records encode flat runs of one zero byte. Explicit bounded DATA
extraction now expands this observed shape, verifies the target segment and
expected size, and checks per-run and cumulative sizes before allocation. The
1 MiB bound prevents compressed declarations from requesting arbitrary memory.
Default CODE and unbounded DATA parsing still reject iterated records; nested
blocks, nonzero/multibyte literals, externals, fixups, BSS, overlaps, and holes
remain unsupported. The completed expanded bytes reproduce the registered
whole-span hash, not merely the compressed record count or size.

Probe diagnostics retain raw LEDATA-only size mismatches independently of
production acceptance. A deliberate three-byte candidate remained failed and
unqualified while reporting its actual size and first differing byte. An
incorrect LIDATA size bound cannot use that diagnostic path to expand data.

All 82 full span/LE qualifications and 70 tests pass at this checkpoint,
including isolated assembly and C complete builds. Fresh production builds
retain every pinned whole-image SHA-256. C instruction attribution stays at
1,092 bytes; C data reaches 27,176 bytes. Their total is 28,268 bytes, or
1.968436% of the five complete files. Each campaign uses 292 instruction and
6,794 data bytes, and each prologue 254 instruction and 6,794 data bytes. The
launcher remains assembly. Full exact C conversion is still incomplete.

Unsigned integer-to-text conversion now compiles as the complete 79-byte
original under Watcom 9.01. Its unsigned divide/remainder loop reverses digits
through a 36-byte local array, then copies the text and terminating NUL to the
caller buffer and returns the original destination. The observed caller paths
use bases 8, 10, and 16 with a 40-byte scratch buffer. The C contract permits
bases 2 through 36 with sufficient capacity; the largest reverse-array index
is 32. ECX remains preserved, as required by both the formatter and signed
wrapper. Explicit C width assertions fix the 32-bit argument/pointer model.

The `_CODE` based-array qualifier generates the original CS override without
an extra segment-selector setup. Source ordering places the temporary NUL store
before counter initialization. The resulting object has one zero-addend
absolute operand at byte 36, with exact FIXUPP32 record `E4 24 56 01`.
The new opt-in absolute binder retains one complete CODE public and rejects
other instruction templates, fixup forms, module layouts, addends, and symbols.
Default no-external extraction and qualified relative binding remain separate.

Reference qualification resolves the late alphabet in `scan_integer_digits.asm`,
37 bytes before this routine in each build. The earlier alphabet has identical
contents but a different address and is explicitly rejected as a substitute.
The four target offsets are 215,454, 183,262, 215,150, and 183,230. Every LE
record must retain source offset 36, target object 1, the edition-specific
target, and four-byte target width. A separate intersection check rejects
writes beginning before the span and conflicting duplicated page entries,
which a dictionary-only relocation comparison could hide.

All 86 complete span/LE qualifications and 82 tests pass at this checkpoint,
including isolated source-only assembly and C builds. Fresh production outputs
match all five pinned whole-file SHA-256 values. C instruction attribution
rises to 1,408 bytes; C data remains 27,176 bytes. Their total is 28,584 bytes,
or 1.990441% of complete file sizes. Each campaign uses 371 instruction and
6,794 data bytes; each prologue uses 333 instruction and 6,794 data bytes.
The launcher remains assembly, and complete C restoration is still in progress.

The signed integer-to-text wrapper now compiles to all 27 original bytes under
Watcom 9.01. It retains the input bits in an unsigned word, uses the pinned
32-bit compiler signed view only for the decimal sign test, and computes the
magnitude with unsigned subtraction. A compile-time assertion pins the minimum
signed value conversion; `0x80000000` therefore needs no signed negation or
signed overflow. The original destination survives in ECX across the unsigned
call, using a register-only callee declaration verified against the accepted
79-byte callee. The wrapper restores its caller's ECX and returns the original
destination. No handwritten instruction appears in the C implementation.

The observed object call uses TARGET-frame FIXUPP32 record `A4 13 56 01` at
operand offset 19. The qualified relative extractor now accepts this exact
module and instruction template, alongside the unchanged older FLAT-frame
forms. The linker binds displacement -102, calling the unsigned routine
79 bytes before entry. All four references resolve that same named callee,
and the wrapper span contains no LE loader fixups. Negative cases cover wrong
frames, modes, sites, targets, addends, extra linker work, operand bounds, and
a loader write starting before the span.

All 90 full span/LE qualifications and 88 tests pass at this checkpoint,
including isolated source-only assembly and C complete builds. Fresh production
outputs reproduce all five pinned whole-file SHA-256 values. C instruction
attribution is 1,516 bytes and C data remains 27,176 bytes, totaling 28,692
C-generated bytes (1.997961% of complete output sizes). Each campaign uses
398 instruction and 6,794 data bytes; each prologue uses 360 instruction and
6,794 data bytes. The launcher remains assembly, and full C restoration is
still in progress.

The string-scanner wrapper now compiles to all 35 original bytes under Watcom
9.01. It places typed read/unread callbacks and the input cursor in its local
state, then forwards the format and argument cursor to the existing assembly
scanner engine. The wrapper and callbacks use the same declared header and
register ABI. The engine consumes the state synchronously. It clears the EOF
bit before callbacks and establishes conversion flags and width before the
conversion helpers use them. This is the current mixed-build ownership contract;
a future C engine must establish valid C flag values before C reads or updates.

Its object has two absolute callback operands at offsets 9 and 22, plus the
relative engine call at offset 27. The new explicit mixed binder accepts only
the complete zero-addend template and observed three-external FIXUPP32 record.
Qualification independently identifies both qualified C callbacks and the
canonical assembly engine path/symbol. Both absolute operands require object 1,
their exact edition-specific targets, four-byte target records, and exactly one
loader write each. Extra writes, including duplicates or writes starting before
the span, fail. The relative call has no loader relocation.

All 94 full span/LE qualifications and 100 tests pass at this checkpoint,
including isolated source-only assembly and C complete builds. Fresh production
outputs reproduce all five pinned whole-file SHA-256 values. Sixteen routine
entries and eight data fragments contribute 1,656 C instruction bytes and
27,176 C data bytes, totaling 28,832 bytes (2.007710% of complete output sizes).
Each campaign uses 433 instruction and 6,794 data bytes; each prologue uses
395 instruction and 6,794 data bytes. The launcher remains assembly and full C
restoration is still incomplete.

The heap expansion callback now uses the existing defined C zero-result function.
Watcom 10.5 emits all three original bytes (`31 c0 c3`) in every edition, with
no intersecting LE writes. Full qualification now checks 98 complete C spans.
All five current-source whole-image hashes pass with all 25 registered C entries.
The existing suite passes 100 tests with three environment-dependent integration
tests skipped in this invocation. The full C-mode production build was run
separately. DOSBox Staging ran windowlessly and exited before each subsequent
compiler job. Gameplay smoke was skipped.

The accepted production build contains 1,668 C instruction bytes and 27,176 C
data bytes, totaling 28,844 bytes (2.008546% of complete output sizes). Campaigns
use 436 instruction bytes and prologues use 398. The launcher remains assembly.
The missing Watcom 9.01 tools were recovered from checksum-pinned preservation
media into ignored `work/toolchain-recovery/binw/`. Both executable identities
match the existing profile without any toolchain configuration changes.

The campaign and prologue buffer-emission callbacks now share one typed C
implementation compiled with Watcom 9.01. Each complete 14-byte placement
matches `push ebx; mov bl,dl; mov edx,[eax]; inc dword [eax]; mov [edx],bl;
inc dword [eax+16]; pop ebx; ret`. The C state models the cursor and unsigned
32-bit count at their observed offsets, retaining twelve uninterpreted bytes
between them. Compile-time assertions pin pointer, word, and complete-state
sizes. Cursor advancement precedes the byte store and count increment.

These layouts use a zero default span and declare present edition sizes
explicitly. C qualification now accepts that default while continuing to check
every present edition's complete span, reference identity, bytes, and LE writes.
The regression covers a valid zero-default layout and rejects a mismatched
present edition. Absent editions retain their relocation-field rejection.

All 102 reference qualifications and five current-source complete C-mode hashes
pass. The production build uses nineteen routine entries and eight data entries,
with 1,724 C instruction bytes and 27,176 C data bytes. The total is 28,900 bytes,
or 2.012445% of complete output sizes. Campaigns use 450 C instruction bytes and
prologues use 412. Accepted C contains no handwritten inline instructions.
Windowless compiler jobs finished before subsequent jobs. Gameplay smoke was
skipped.
The 101-test suite also passes with NASM enabled, including isolated source-only
builds. Its C-mode integration test is skipped in this invocation; the complete
C production build above was run separately.

The empty runtime callback and voice callback now use a shared empty C function.
Watcom 10.5 emits a single RET with no register modifications, matching all eight
original placements without LE relocations. Full qualification checks 110 spans,
and fresh C-mode production builds match all five pinned image hashes. The
101-test suite passes with three environment-dependent integration skips.

Twenty-one routine entries and eight data entries now contribute 1,732 C
instruction bytes plus 27,176 C data bytes, totaling 28,908 bytes (2.013002% of
complete output sizes). Campaigns contain 452 C instruction bytes and prologues
contain 414. Accepted C has no handwritten inline instructions. Windowless
DOSBox compiler jobs terminated before subsequent jobs. Gameplay smoke was skipped.

The stream-format emitter is now a complete 17-byte Watcom 9.01 C replacement.
It forwards the full EDX integer to the existing stream writer and increments
its unsigned 32-bit output count at offset 16. A byte-sized argument introduced
an extra zero-extension and changed the writer's full-width newline comparison.
The accepted C signature preserves the original forwarding contract.

Its single TARGET-frame relative call operand is at offset 8 with FIXUPP32
`A4 08 56 01`. The binder accepts only the observed complete instruction
sequence, zero addend, one declared external, and the observed module with
empty CONST, CONST2, and DATA segments and a three-member DGROUP. Existing
TARGET-frame profiles retain their four-member layout including BSS. Regression
cases reject changed sites, modes, frames, targets, duplicate fixups, instructions,
addends, and an unobserved BSS layout. Reference qualification independently
resolves the original stream writer in all four editions and rejects loader
writes intersecting the wrapper.

All 114 reference spans and all five current-source complete C-mode hashes pass.
The 102-test suite passes with NASM enabled, including isolated source-only
assembly builds; one C integration test is skipped and the full production
C-mode build was run separately. Accepted C contributes 1,800 instruction bytes
and 27,176 data bytes, totaling 28,976 bytes (2.017737% of complete output sizes).
Campaigns use 469 C instruction bytes and prologues use 431. Accepted C has no
handwritten inline instructions. DOSBox Staging runs were windowless and exited
before subsequent jobs. Gameplay smoke was skipped.

The earlier unsigned and signed integer-formatting routines now reuse the
existing qualified C implementations. Their complete 79-byte and 27-byte
instruction templates match the later routines. The earlier unsigned entry binds
its CS alphabet operand at offset 36 to `integer_digits`, 37 bytes before its
entry. The signed wrapper binds its offset-19 call to the earlier unsigned entry,
79 bytes before the wrapper. Qualification independently resolves these targets
in every edition and checks the unsigned entry's exact LE site, target object,
target offset, and four-byte record width. The alphabet was already C-generated
and contributes no newly restored data bytes.

All 122 reference qualifications and five fresh complete C-mode image hashes
pass. The 102-test suite passes with three environment-dependent integration
skips. Removing a redundant alphabet registration after validation leaves the
effective replacement dictionary identical, verified directly. The production
build now uses twenty-four routine entries and eight data entries, contributing
2,224 C instruction bytes and 27,176 C data bytes, totaling 29,400 bytes
(2.047263% of complete output sizes). Campaigns use 575 C instruction bytes and
prologues use 537. Accepted C has no handwritten inline instructions. DOSBox
Staging jobs ran windowlessly and exited before subsequent jobs. Gameplay smoke
was skipped.

The stack-variadic string scanner wrapper now compiles to its complete original
34-byte routine under Watcom 9.01. It forms the argument cursor immediately
past the last named stack argument and forwards the cursor's address to the
existing C scanner-context wrapper. This uses the pinned compiler's stack
variadic ABI, with the pointer-to-cursor indirection preserved. The source
contains no handwritten instructions.

The new narrowly qualified TARGET-frame call operand is at offset 24 with
FIXUPP32 `A4 18 56 01`. The complete instruction template, zero addend, single
external, CODE public, and four-member DGROUP including empty BSS are required.
Reference qualification independently resolves the scanner-context wrapper in
all four editions. Regression checks reject changed code and addends and retain
the existing fixup, module-shape, and target guards.

All 126 reference spans and all five current-source complete C-mode hashes pass.
The 103-test suite passes with NASM enabled and one C integration skip; complete
C production acceptance ran separately. Twenty-five routine entries and eight
data entries now contribute 2,360 C instruction bytes and 27,176 C data bytes,
totaling 29,536 bytes (2.056733% of complete output sizes). Campaigns contain
609 C instruction bytes and prologues contain 571. Accepted C has no handwritten
inline instructions. Windowless DOSBox compiler jobs exited before subsequent
jobs. Gameplay smoke was skipped.

Campaign and prologue stack-variadic buffer formatters now share one C
implementation. Each complete 51-byte placement binds the qualified buffer-byte
callback, forwards the pointer-to-cursor variadic state to the assembly format
engine, and writes a terminating NUL at the engine's returned length. The
callback declaration uses the same state type and byte argument ABI as its
qualified C implementation.

The narrowly accepted mixed form has an absolute callback operand at offset 23
and a relative engine call at offset 33, with exact FIXUPP32 payload
`E4 17 56 01 A4 21 56 02`. Only this complete zero-addend template and the existing
scanner mixed template are accepted. External order, symbols, CODE/public/group
layout, operand bounds, and extra linker work retain their guards. Each edition's
callback LE declaration and engine destination are independently resolved.
Absent campaign/prologue variants contribute no spans or attribution. Regression
cases reject every single-byte fixup mutation and changed code or addends.

All 130 reference qualifications and five current-source complete C-mode hashes
pass. The 104-test NASM-enabled suite passes with one C integration skip;
complete production C-mode acceptance ran separately. Twenty-seven routine
entries and eight data entries contribute 2,564 C instruction bytes plus 27,176
C data bytes, totaling 29,740 bytes (2.070938% of complete output sizes).
Campaigns contain 660 C instruction bytes and prologues contain 622. Accepted C
has no handwritten inline instructions. DOSBox Staging jobs ran windowlessly and
exited before subsequent jobs. Gameplay smoke was skipped.

The complete 115-byte stream formatter is now defined C. It preserves saved
status bits, allocation, temporary buffering mode, formatter callback binding,
conditional flushing, error reporting, and byte-width flag updates. Initializing
the temporary buffering state after allocation reproduces the original scheduling.
The mixed profile requires complete code and exact TARGET-frame fixups at 31
(allocation), 57 (absolute callback), 64 (format engine), and 85 (flush), with
payload `A4 1F 56 01 E4 39 56 02 A4 40 56 03 A4 55 56 04`.
Every target and the callback LE declaration are resolved independently in each
edition. Regression cases reject every fixup-byte mutation and changed code or
operand addends. The five-byte file-removal forwarding entry also now compiles
to the original tail transfer to the independently identified DOS deletion routine.

The formatter family shares `formatcb.h`. It gives the assembly engine one
consistent callback-address type while preserving the buffer callback's byte
argument and the stream callback's full integer argument. Function-pointer casts
pass those code addresses to the assembly engine; no C call uses the address type.
A future C engine must recover the appropriate callback signature before invoking
it. Declared headers are captured and staged by the existing qualified compiler
runner. The stream byte-emitter binder accepts the two observed empty-data module
layouts, with and without an empty BSS segment, retaining exact instruction and
fixup guards. The shared-header sources were fully recompiled and requalified.

All 138 reference qualifications and five final current-source C-mode image
hashes pass. The 105-test suite passes; the NASM-enabled integration invocation
also passed with one C integration skip. Complete C production acceptance ran
separately. Twenty-nine routine entries and eight data entries contribute 3,044
C instruction bytes and 27,176 C data bytes, totaling 30,220 bytes (2.104363% of
complete output sizes). Campaigns contain 780 C instruction bytes and prologues
contain 742. Accepted C contains no handwritten inline instructions. Windowless
DOSBox jobs exited before subsequent jobs. Gameplay smoke was skipped.

The standard formatted-output stack wrapper now compiles to all 36 original
bytes. It forwards the variadic cursor's address to the accepted C stream
formatter and binds the initialized stdout record in LE object 2. Its exact
OMF payload is `E4 0C 56 01 A4 1A 56 02`, with absolute storage operand 12 and
relative formatter call operand 26. Only the observed complete instruction
sequence, two externals in order, zero addends, and existing module guards pass.

Stdout qualification derives its address from source offset 142 in the tracked
`runtime_initialized_state.asm` placement for each edition. It checks manifest
identity, the initialized 26-byte record (output flag 2 and handle 1), stored and
virtual object bounds, and all loader writes intersecting the record. It then
checks the edition value, complete wrapper bytes, and the exact object-2 LE
site, target offset, and two-byte target-record width. The source operand is
still a dword. Regression tests cover placement ambiguity, truncation, changed
record bytes, wrong identity or edition values, bounds, intersecting writes,
fixup mutations, changed instructions, and operand addends.

The stream C prefix is explicitly byte-packed, with compile-time size and
alignment assertions, because the stored FILE records are only two-byte
aligned. The final packed sources were recompiled and requalified. All 142
reference spans and all five complete C-mode hashes pass. The final 109-test
suite passes with three environment-dependent integration skips. A prior
NASM-enabled 108-test invocation also passed with one C integration skip;
complete C-mode production acceptance ran separately on the final sources.

Thirty routine entries and eight data entries contribute 3,188 C instruction
bytes plus 27,176 C data bytes, totaling 30,364 bytes (2.114390% of complete output
sizes). Campaigns contain 816 C instruction bytes and prologues contain 778.
Accepted C has no handwritten inline instructions. Windowless DOSBox jobs exited
before subsequent jobs. Gameplay smoke was skipped.

The stream open and close wrappers now compile to their complete 10-byte and
34-byte routines under Watcom 9.01. The open wrapper supplies zero sharing mode
in EBX and preserves the original return value. The close wrapper returns -1 for
NULL, otherwise closes the stream, retains the close result while releasing its
slot, and returns that result. Register preservation and call ordering match
all four original placements.

The explicit call-binding groups are offset 4 for open and offsets 9 and 18 for
close, with exact TARGET-frame payloads `A4 04 56 01` and
`A4 09 56 01 A4 12 56 02`. Their complete zero-addend templates and four-member
DGROUP layouts are required. Qualification independently resolves the shared
opener, internal closer, and slot-release routine in each edition, and rejects
loader writes intersecting the wrappers. Regression cases reject every fixup
byte mutation and changed instructions or addends. Default extraction retains
its rejection of external linker work.

All 150 reference qualifications and five current-source complete C-mode hashes
pass. The 110-test NASM-enabled suite passes with one C integration skip;
complete C production acceptance ran separately. Thirty-two routine entries and
eight data entries contribute 3,364 C instruction bytes and 27,176 C data bytes,
totaling 30,540 bytes (2.126646% of complete output sizes). Campaigns contain
860 C instruction bytes and prologues contain 822. Accepted C has no handwritten
inline instructions. Windowless DOSBox jobs exited before subsequent jobs.
Gameplay smoke was skipped.

The logical stream-position routine now compiles to all 44 original bytes under
Watcom 9.01. It reads the stream handle, preserves the all-ones error result,
adds pending output or subtracts unread input, and preserves the original
register contract. Unsigned arithmetic models the original 32-bit wrapping.
Its single TARGET-frame call operand is at offset 8 with `A4 08 56 01`.
The explicit complete-template profile remains distinct from the 17-byte stream
emitter's offset-eight call form. Each edition's handle-position target is
independently resolved, with no intersecting loader writes accepted.

`stream.h` now holds the observed packed 26-byte stream layout shared by the
position routine and formatter. Fields cover cursor, buffered count, buffer,
flags, handle, capacity, inline byte, and temporary identifier. Compile-time
checks pin pointer/integer widths, total size, and byte alignment. The formatter
was recompiled against the shared definition with exact instruction bytes.

All 154 reference qualifications and five fresh complete C-mode image hashes
pass. The 110-test NASM-enabled suite passes with one C integration skip;
complete C-mode production acceptance ran separately. Thirty-three routine
entries and eight data entries contribute 3,540 C instruction bytes and 27,176
C data bytes, totaling 30,716 bytes (2.138902% of complete output sizes).
Campaigns contain 904 C instruction bytes and prologues contain 866. Accepted C
has no handwritten inline instructions. Windowless DOSBox jobs exited before
subsequent jobs. Gameplay smoke was skipped.

Stream-buffer allocation and terminal-mode initialization now compile to their
complete 107-byte and 37-byte routines under Watcom 9.01. Allocation preserves
an existing capacity, selects the original 134/1/4096-byte defaults when needed,
stores the allocator result, and falls back to the embedded byte on failure.
Its byte-width mode changes, ownership flag, cursor reset, and zero count match
the originals. The initializer retains conditional terminal detection and the
original mode-bit tests and updates.

The complete zero-addend call-binding groups are offsets 4 and 55 for allocation
(`A4 04 56 01 A4 37 56 02`) and offset 13 for mode initialization
(`A4 0D 56 01`). The observed four-member DGROUP and existing module/fixup guards
remain required. Each edition's mode initializer, memory allocator, and terminal
query target are independently resolved. Regression cases reject fixup-byte
mutations and changed code or addends. Both C probes matched on their first
compiled candidate.

All 162 reference qualifications and five fresh complete C-mode image hashes
pass. The 110-test NASM-enabled suite passes with one C integration skip;
complete C-mode production acceptance ran separately. Thirty-five routine entries
and eight data entries contribute 4,116 C instruction bytes and 27,176 C data
bytes, totaling 31,292 bytes (2.179012% of complete output sizes). Campaigns
contain 1,048 C instruction bytes and prologues contain 1,010. Accepted C has no
handwritten inline instructions. Windowless DOSBox jobs exited before subsequent
jobs. Gameplay smoke was skipped.

The text-byte reader and ASCII lowercase helper now compile to their complete
83-byte and 14-byte spans under the pinned Watcom 9.01 profile. The reader
preserves unsigned count decrement with the observed signed count test, consumes
the byte following CR without testing for LF, and turns control-Z into EOF with
a byte-width flag update. An empty EBX register identity conservatively declares
EAX unavailable afterward; it emits no instructions. The compiler generates all
loads, conversions, branches, and register copies. The lowercase helper changes
only signed values in the ASCII uppercase range.

The reader's two relative operands at offsets 14 and 51 reference one external.
The new strict binding form requires identical symbol, definition, and canonical
target source at both sites, the complete zero-addend instruction template,
and exactly `A4 0E 56 01 A4 33 56 01` in FIXUPP32. The four-member DGROUP and
existing empty-segment, contiguous-public, bounds, and module guards remain.
Both calls are independently resolved against the unbuffered-byte helper in
every edition; no intersecting LE writes are accepted. Existing binding groups
retain their distinct-external requirement. Regression cases reject mutation of
every template and fixup byte, divergent repeated declarations, and extra externals.
An independent focused review accepted the C/ABI and OMF changes before the
production gates completed.

All 170 reference qualifications and five fresh complete C-mode image hashes
pass. The 111-test NASM-enabled suite passes with one C integration skip;
complete C-mode production acceptance ran separately. Thirty-seven routine
entries and eight data entries contribute 4,504 C instruction bytes and 27,176
C data bytes, totaling 31,680 bytes (2.206030% of complete output sizes).
Campaigns contain 1,145 C instruction bytes and prologues contain 1,107.
Accepted C has no handwritten inline instructions. Evidence is retained in
ignored `work/text-byte-final-qualification/`, `work/text-byte-final-build/`, and
`work/text-byte-tests.log`. Windowless compiler processes exited between jobs;
gameplay smoke was skipped.

Instruction accounting now bounds the denominator rather than treating all
code-object data as instructions. The retained audit script
`work/text-byte-audit.py` reextracts each registered C object, checks current
source and declared header bytes against qualification evidence, and rejects
inline instruction markers. It assembles all 2,638 used manifest invocations
with fresh NASM listings, checks every placed byte against the newly accepted
images, and verifies all five whole-file hashes. A bounded mnemonic classifier
marks explicit instruction rows, including explicit NOPs used as padding; raw
byte directives, directive-encoded padding, unresolved
listing forms, and game-prefix bytes remain unknown. C placement tags override
assembly tags only after the exact compiled placement comparison. Overlapping
placements count once. Small classifier checks cover explicit instructions,
x87 instructions, data labels beginning with `f`, macro markers, and reservation
gaps. Unknown forms are not silently treated as instructions or data.

The retained `work/text-byte-final-instruction-audit/REPORT.JSON` records 903,824
known assembly instruction bytes, 4,504 C instruction bytes, 27,176 C data bytes,
and 500,560 unclassified bytes across all five outputs. With A known assembly,
C compiled C instructions, and U unknown, the remaining assembly fraction lies
between `A / (A + C)` and `(A + U) / (A + U + C)`: **99.504144–99.680315%**.
There are zero handwritten inline instructions in the accepted C and headers.
This is an instruction-byte interval, not an exact instruction count, line count,
or claim that all unknown bytes are executable. It replaces the earlier
code-object-size proxy for the user-facing remaining-assembly report.

At 2026-12-01T12:58:25+01:00, the updated time extrapolation is roughly
25–153 continuous days. The faster observed interval runs from 1,668 C
instruction bytes at commit `6698ad4` (2026-12-01 11:06:55 +01:00) to the
currently qualified 4,504 bytes, about 0.424 bytes/second. The earlier accepted
interval grew from 1,516 bytes at `8f2be69` (2026-11-24 17:51:18 +05:00) to
1,656 at `35806f2` (18:13:14 +05:00), about 0.106 bytes/second. Dividing the
remaining instruction-byte bounds by those rates gives the range. This updates
the earlier 21–100-day code-object proxy and includes the launcher and unknown
instruction/data classification. It is an extrapolation, with unresolved
compiler cases and future routine complexity still capable of changing the rate.

An independent measurement review reproduced all five totals and hashes from
the 2,638 listing/binary pairs, checked encoded row widths and continuation rows,
and accepted the stated interval. This metric counts statically emitted
instruction encodings, including explicit NOPs used as padding after returns;
it does not claim to count only reachable instructions or to exclude all padding.
All registered C sources and declared headers were checked byte for byte against
the Git index, normalizing checkout-only line endings before a fresh full
reference qualification and complete C-mode build.

The unbuffered-byte, checked-byte, and refill routines now compile to their
complete 34-, 110-, and 159-byte spans under Watcom 9.01. The unbuffered helper
refills, decrements the count, advances the cursor, and returns the preceding
unsigned byte or EOF. The checked reader preserves access-error errno 4,
byte-width flags, wrapped count/sign tests, binary mode, CR consumption, and
control-Z EOF. Refill preserves allocation, conditional output flush, console
versus handle input, buffer capacity selection, and EOF/error transitions.
All three matched their first C candidates without inline instructions or new
register pragmas. Existing packed stream layout and compatible call signatures
are retained.

The strict binding profiles require the full zero-addend instruction templates
and TARGET-frame call operands at 4 (unbuffered), 10/41/79 (checked), and
12/34/76/120 (refill). The checked reader's external sequence is errno/read/read,
with its last two declarations identical. Refill requires four ordered distinct
externals. Offset four admits only the existing 10-byte opener and the new
34-byte unbuffered template. Qualification independently resolves every call in
all four editions and rejects loader writes intersecting these routines.
Regression fixtures reject every template/fixup byte mutation, extra/reordered
externals, and divergent repeated declarations. An independent bounded review
accepted the C/ABI and OMF patch; fixture tests do not execute DOS stream I/O.

All 182 reference qualifications, five fresh whole-image C-mode hashes, and
112 NASM-enabled tests pass (one C integration skip; full C production acceptance
runs separately). All 48 registered C sources and declared headers match Git's
index and staged compiler evidence byte for byte. Final evidence is retained
under ignored `work/stream-input-qualification/`, `work/stream-input-build/`,
`work/stream-input-tests.log`, and `work/stream-input-instruction-audit/`.
Forty routine entries and eight data entries contribute 5,716 C instruction
bytes plus 27,176 C data bytes, totaling 32,892 bytes (2.290427% of complete
output sizes). Campaigns contain 1,448 C instruction bytes and prologues 1,410.
The refreshed listing audit records 902,612 assembly instruction bytes and
500,560 unclassified bytes, giving **99.370712–99.594290%** remaining emitted
instruction assembly. Explicit NOPs remain included; directive data/padding and
unresolved forms remain unknown. Accepted C has zero handwritten inline
instructions. Compiler jobs run windowlessly and serially; gameplay smoke is skipped.

At 2026-12-01T13:07:32+01:00, the same dated anchors used above give
about 18.7–152.7 continuous days remaining. Growth from 1,668 C instruction bytes at
`6698ad4` (2026-12-01 11:06:55 +01:00) to 5,716 yields about 0.559 bytes/second;
the earlier 1,516-to-1,656-byte interval remains 140 bytes in 1,316 seconds.
This is a progress-rate extrapolation over the full instruction-byte uncertainty
range, not a schedule guarantee.

The 171-byte stream flush routine now qualifies in C. It retains the original
access error, pending-output flush, short-write error, unread-input seek,
byte-width flag changes, buffer reset, and shared return paths. Position
negation uses unsigned 32-bit wrapping. The earlier compiler blocker was an
independent instruction swap: Watcom assigned ESI before the errno=12 store.
The accepted source retains the errno pointer in EAX, performs the volatile
store, then invokes an empty void auxiliary contract declaring ESI unavailable.
That conservative clobber has no ESI input, no fabricated output, and no
runtime instructions. It prevents the compiler from placing the following
result assignment before the store. A separate empty ESI identity preserves
the existing all-ones write-failure result path. The resulting object stores
errno at 0x55 and assigns ESI at 0x5b, exactly as in all four originals.

The auxiliary prototype needs external linkage under Watcom 9.01; a static
prototype was rejected with E1035 before object generation. The repaired
candidate and complete four-reference proof are retained under ignored
`work/flush-clobber-research/`. This adds no compiler flags or handwritten
instructions. An independent C/ABI and verifier review accepted the conservative
clobber and re-bound the raw object against every pinned reference span.

The new strict template permits only operands 15/71/81/137 and external order
errno/write/errno/seek, with identical errno declarations. Its exact FIXUPP32
payload is `A4 0F 56 01 A4 47 56 02 A4 51 56 01 A4 89 56 03`.
The existing contiguous public, empty segment, DGROUP, frame, zero-addend,
operand bounds, and canonical target guards remain. Mutation tests reject every
instruction and fixup byte change, extra/reordered externals, divergent errno
declarations, and aliases between the three distinct helpers. No synthetic
fixture claims to execute DOS stream behavior.

All 186 reference qualifications, five fresh complete C-mode hashes, and
113 NASM-enabled tests pass (one C integration skip, with complete C production
acceptance run separately). All 49 indexed C sources and declared headers match
staged compiler evidence byte for byte. Final evidence is retained under ignored
`work/flush-exact-qualification/`, `work/flush-exact-build/`,
`work/flush-exact-tests.log`, and `work/flush-exact-instruction-audit/`.
Forty-one routine entries and eight data entries contribute 6,400 C instruction
bytes plus 27,176 C data bytes: 33,576 bytes, or 2.338057% of complete file sizes.
Campaigns contain 1,619 C instruction bytes and prologues contain 1,581.
The refreshed listing audit records 901,928 known assembly instruction bytes
and 500,560 unknown instruction/data bytes, giving **99.295409–99.545741%**
remaining emitted instruction assembly across all five images. Explicit NOPs
remain counted, unknown directive bytes remain bounded, and accepted C contains
zero handwritten inline instruction bytes. All Lot7P compiler processes exited
before subsequent jobs; jobs were windowless and gameplay smoke was skipped.

At 2026-12-01T13:16:15+01:00, dated progress-rate extrapolation gives
about 17.1–152.6 continuous days remaining. The accepted 1,668 bytes at `6698ad4`
(2026-12-01 11:06:55 +01:00) versus the current 6,400 gives about 0.610
bytes/second. The earlier `8f2be69` to `35806f2` interval remains 140 bytes in
1,316 seconds. These measured rates and the full instruction-byte uncertainty
range update the previous estimate; future routine complexity can change it.

The complete 265-byte stream item reader now qualifies in C under Watcom 9.01.
It preserves unsigned 32-bit size multiplication, the zero-product return before
division, buffered copying, direct-read rounding to 512-byte boundaries, refill,
EOF/error changes, and the text path's low-byte store before its status test.
Cursor and one-past endpoint arithmetic retain valid destination/buffer bounds
under the existing read-helper contract. The ordinary assembly copy declaration
uses EAX/EDX/EBX arguments and the original destination pointer return in EAX.
Two empty register identities place the remaining count in ESI and text endpoint
in EDX; the endpoint identity conservatively declares EDI unavailable. They
emit no instructions, calls, or fixups. Independent C/ABI review accepted these
contracts and the complete compiler template.

This is the first qualified interleaved OMF leaf. The strict six-call profile
accepts only 175- and 90-byte CODE payloads at offsets 0 and 175, with external
batches of four then two. Call operands are 17/61/112/171/209/231. The first
FIXUPP uses local offsets 17/61/112/171 and indices 1/2/3/4; the second uses
local offsets 34/56 and indices 5/6. Each FIXUPP must immediately follow its
CODE record. Full template, zero-addend, contiguous-public, empty-segment,
DGROUP, operand bounds, and final complete fixup-set checks remain. This pins
relocation-relevant record order, not every harmless declaration position.
Existing qualified profiles retain their single-record requirement; a targeted
fixture reaches and exercises that guard with an otherwise valid split.

The copy helper is tracked outside the generic helper-layout table. Its CODE
address is independently resolved from `COMMUNICATIONS_COPY_OFFSETS` and the
same communications coordinates used by `verify_serial_buffers`, not from the
reader's call operand. All four resolved targets (153025, 120986, 152684, and
120933) contain the complete source-assembled 37-byte helper with SHA-256
`ec802c5948e3fadafa0f5604100444f53e64602c9f993c3b04336813b3f249f7`.
Qualification verifies those bytes, declared/stored CODE bounds, and absence of
any intersecting LE write, including one starting before the helper. It then
requires the canonical relative symbol/definition and matching call target.
An independent verifier review accepted the record and resolver changes.
Mutation tests cover all code/fixup bytes, record boundaries and contexts,
external batches, callee bytes, bounds, overlapping writes, canonical call
identity, and nonzero CODE file offsets. Resolver fixtures use a stubbed LE
parser; they do not claim binary validation or DOS execution.

All 190 fresh reference qualifications, five complete C-mode image hashes, and
123 NASM-enabled tests pass (one C integration skip, with full C production
acceptance run separately). All 50 registered C sources and declared headers
match the index and staged compiler evidence byte for byte. Final evidence is
retained under ignored `work/block-read-final-qualification/`,
`work/block-read-final-build/`, `work/block-read-accepted-tests.log`, and
`work/block-read-final-instruction-audit/`. Forty-two routine entries and eight
data entries contribute 7,460 C instruction bytes plus 27,176 C data bytes,
totaling 34,636 bytes (2.411870% of complete file sizes). Campaigns contain
1,884 C instruction bytes and prologues contain 1,846. The listing audit records
900,868 known assembly instruction bytes and 500,560 unclassified bytes,
bounding remaining emitted instruction assembly at **99.178711–99.470504%**.
Explicit NOPs remain included; accepted C has zero handwritten inline
instruction bytes. Compiler jobs ran windowlessly and serially with each own
process observed exited before the next; gameplay smoke was skipped.
The block writer remains assembly with its focused compiler blocker recorded
in `C-RESTORATION-ATTEMPTS.md`.

At 2026-12-01T13:44:32+01:00, dated progress-rate extrapolation gives
about 17.0–152.5 continuous days remaining. The accepted 1,668 C instruction bytes at
`6698ad4` (2026-12-01 11:06:55 +01:00) versus the current 7,460 yields about
0.612 bytes/second. The earlier `8f2be69` to `35806f2` interval remains
140 bytes in 1,316 seconds. The estimate uses those measured rates and the full
instruction-byte uncertainty range; future compiler cases can change it.

The complete 346-byte stream item writer now qualifies in C. It preserves the
wrapping size/count product and zero-product return before division, access
errors, saved status bits, direct-write rounding, buffered copying and flushing,
short-write errors, text-byte output, temporary buffering mode, and final item
count. The original advances attempted binary chunks before checking the error
flag; the C retains that behavior and returns zero on a new stream error.
All byte-width flag accesses and full-width saved-status restoration match.

The setup-order blocker is resolved by three empty register identities. The
cursor identity returns EDI and conservatively invalidates ESI. A volatile local
saves the original size; the EDX size identity then conservatively invalidates
ESI before the count identity returns its value in ESI and invalidates the old
EBX alias. The compiler emits the original cursor move, size store, and count
move in that order. The declarations contain no instructions, fabricated values,
or real calls. The volatile local retains the original single size store and
final size read. No compiler flag changes or postcompile instruction shuffling
were used. Independent C/ABI review accepted the complete source and contracts.

The writer's strict OMF profile pins CODE payloads of 173, 171, and 2 bytes at
0, 173, and 344. It requires two external batches of three and the complete
zero-addend instruction template. Global call operands are
22/66/138/147/191/221/275/309, with external order
errno/allocate/write/errno/copy/flush/text/flush. Repeated errno and flush
declarations must agree; all six distinct helpers have unique symbols,
definitions, and canonical source paths. FIXUPP payloads are
`A4 16 56 01 A4 42 56 02 A4 8A 56 03 A4 93 56 01` and
`A4 12 56 04 A4 30 56 05 A4 66 56 06 A4 88 56 05`.
The final `5E C3` tail has no relocations; a FIXUPP there is rejected.
Existing public, group, segment, contiguity, addend, and single-record guards
remain. Qualification independently resolves all eight targets in every edition,
including the previously qualified communications-based copy address.
Regression cases mutate every code and fixup byte, record boundaries/order,
external batches, repeated identities, helper aliases, and the unrelocated tail.
Independent object/verifier review accepted the profile. Synthetic OMF tests
exercise parsing and rejection, not DOS behavior.

All 194 fresh reference qualifications, five complete C-mode image hashes, and
127 NASM-enabled tests pass (one C integration skip, with complete C production
acceptance run separately). All 51 registered C sources and declared headers
match the index and staged compiler evidence byte for byte. Final evidence is
retained under ignored `work/item-writer-final-qualification/`,
`work/item-writer-final-build/`, `work/block-writer-tests.log`, and
`work/item-writer-final-instruction-audit/`. The exact research candidate and
full template are in `work/block-write-saved-size-probe/`.
Forty-three routine entries and eight data entries contribute 8,844 C instruction
bytes plus 27,176 C data bytes: 36,020 bytes, or 2.508245% of complete file sizes.
Campaigns contain 2,230 C instruction bytes and prologues contain 2,192.
The refreshed listing audit records 899,484 known assembly instruction bytes and
500,560 unclassified bytes, bounding remaining emitted instruction assembly at
**99.026343–99.372271%** across all five files. Explicit NOPs remain counted and
unknown directive bytes remain bounded; accepted C has zero handwritten inline
instruction bytes. Compiler jobs ran windowlessly and serially with each own
DOSBox process exited before the next. Gameplay smoke was skipped.

At 2026-12-01T13:58:29+01:00, dated progress-rate extrapolation gives
about 14.9–152.3 continuous days remaining. Growth from 1,668 C instruction bytes at
`6698ad4` (2026-12-01 11:06:55 +01:00) to 8,844 yields about 0.697
bytes/second. The earlier `8f2be69` to `35806f2` interval remains 140 bytes in
1,316 seconds. The estimate uses these real dated checkpoints and the complete
instruction-byte uncertainty range; future compiler cases can change the rate.

The complete 385-byte buffered stream seek routine now qualifies in C under
Watcom 9.01. It preserves pending-output flushes, unread-count adjustment,
allocation/refill, the fast current-relative buffer path, absolute/current/end
origins, reusable input-buffer windows, end-seek handle restoration, and shared
errno-9 error paths. Helper failure checks and deliberately ignored helper
returns remain as in the original. File-position and flat-address updates use
unsigned 32-bit words; signed comparisons use the pinned Watcom view. A
compile-time assertion checks the all-ones and minimum signed conversions.
Integer address subtraction avoids overflowing pointer-difference arithmetic.
The existing width checks pin the flat pointer and integer representations.

An empty EDI identity retains the original position-copy contract and emits no
instructions. The explicit origin switch includes current-to-absolute
fallthrough; the positive-position jump reaches the common buffer-reuse
continuation. This reproduces the original short conditional/near error jump
and shared return without handwritten instruction bytes. Independent C/ABI
review accepted the wrapping, conversions, switch, helper contracts and buffer
paths, and independently decoded the complete probe object.

The strict seek profile pins CODE payloads 171/175/39 at offsets 0/171/346,
with external batches of five then two. The eleven global call operands are
38/43/72/108/133/152/195/258/275/321/367. The first record requires external
indices 1/2/1/3/4/5, the second 6/3/7/3, and the third 3 at local offset 21.
Repeated flush and seek calls must use identical declarations; all seven
helpers have distinct canonical source/symbol/definition identities. The final
record's relocation is mandatory. Full zero-addend template, segment/group,
public, contiguity, external-batch and immediate FIXUPP-context guards remain.
Mutation fixtures cover every code/fixup byte, boundaries, record order,
missing/extra final fixups, and repeated-helper aliases. Synthetic tests
exercise the object contracts, not DOS stream execution.

All 198 fresh reference qualifications, five complete C-mode image hashes, and
131 NASM-enabled tests pass (one C integration skip, with complete C production
acceptance run separately). All 52 registered C sources and declared headers
match the index and staged compiler evidence byte for byte. Final evidence is
retained under ignored `work/seek-stream-final-qualification/`,
`work/seek-stream-final-build/`, `work/seek-stream-tests.log`, and
`work/seek-stream-final-instruction-audit/`. The matching raw-word probe is in
`work/seek-stream-word-probe/`. Forty-four routine entries and eight data entries
contribute 10,384 C instruction bytes plus 27,176 C data bytes: 37,560 bytes,
or 2.615482% of complete file sizes. Campaigns contain 2,615 C instruction bytes
and prologues contain 2,577. The refreshed listing audit records 897,944 known
assembly instruction bytes and 500,560 unclassified bytes, bounding remaining
emitted instruction assembly at **98.856801–99.262965%** across all five files.
Explicit NOPs remain included; accepted C contains zero handwritten inline
instruction bytes. Compiler jobs ran windowlessly and serially with each own
DOSBox process exited before the next. Gameplay smoke was skipped.

At 2026-12-01T14:15:34+01:00, dated progress-rate extrapolation gives
about 13.5–152.2 continuous days remaining. Growth from 1,668 C instruction bytes at
`6698ad4` (2026-12-01 11:06:55 +01:00) to 10,384 yields about 0.770
bytes/second. The earlier `8f2be69` to `35806f2` interval remains 140 bytes in
1,316 seconds. These measured rates and the full instruction-byte uncertainty
range update the previous estimate; future compiler cases can change it.

The complete stream-mode parser (181 bytes), masked stream-list flush (47 bytes),
and internal close (155 bytes) now qualify as Watcom 9.01 C leaves. They preserve
mode case/suffix handling, list traversal/counting, close ordering, owned-buffer
release and temporary-file removal. Close uses the existing C remove-file thunk;
the underlying delete implementation remains assembly with no new attribution.
Packed globals and size/nested-alignment assertions permit the unaligned mode
word and pin the list root/link layouts. External declarations earn no C data.

Qualification independently resolves source offsets 637/641 in the initialized
DATA source. It checks pinned reference/manifest identity, stored/virtual bounds,
mode contents, the list-anchor relocation, and the unstored virtual DATA/BSS
head slot. Every intersecting LE write is checked; repeated mode operands retain
record width 2 and list-head operands width 4. Production reads no originals.
Exact OMF profiles pin templates, external identities, FIXUPP and parser CODE
chunks 172/9. Mutation tests cover code/fixup bytes, aliases, DATA/BSS bounds,
manifest identity, duplicate/intersecting writes and registry key uniqueness.
Global-target fixtures stub LE parsing and pinned identities; real all-edition
qualification remains separate. Independent C/ABI and verifier review accepted.

All 210 reference qualifications and five complete C-mode image hashes pass.
The NASM-enabled suite ran 140 tests successfully with one C integration skip;
full C production acceptance ran separately. All 55 registered sources/headers
match staged bytes and compiler snapshots. Evidence is retained in ignored
`work/stream-globals-final-qualification/`, `work/stream-globals-final-build/`,
`work/stream-globals-tests.log`, and
`work/stream-globals-final-instruction-audit/`.
Forty-seven routine entries and eight data entries contribute 11,916 C instruction
bytes plus 27,176 C data bytes: 39,092 bytes, or 2.722163% of complete sizes.
Campaigns contain 2,998 C instruction bytes and prologues 2,960. The fresh listing
audit records 896,412 known assembly instruction bytes and 500,560 unclassified
bytes, bounding remaining assembly at **98.688139 to 99.154227%** of instruction
bytes across all five outputs. Explicit NOPs count; accepted C contains zero
handwritten inline instruction bytes. DOSBox compiler jobs ran windowlessly and
serially, with each own process exited before the next. Gameplay smoke skipped.

At 2026-12-01T14:51:02+01:00, dated progress-rate extrapolation gives
about 13.6 to 152.0 continuous days remaining. Growth from 1,668 C instruction
bytes at `6698ad4` (2026-12-01T11:06:55+01:00) to 11,916 gives 0.762 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These real dated checkpoints and the instruction-byte uncertainty range update
the previous estimate; future compiler cases can change the rate.

The complete 107-byte temporary-name constructor now qualifies as Watcom 9.01 C.
It writes t, four seed hex digits, underscore, two suffix hex digits, .tmp and
NUL into 13 bytes. The internal-close caller supplies 16 bytes. Its seed remains
the canonical assembly getter at shared_library_2dda3; the three hex conversions
call the already accepted C leaf. Their signatures and observed register
preservation agree. An empty EDX identity retains the four-byte offset setup
without handwritten instructions. A width/conversion assertion pins flat
32-bit pointers and the signed arithmetic right shift used for the suffix.
The flat pointer round trip forms destination+4, then stays within the buffer.
Independent C/ABI and strict-object review accepted the frozen candidate.

The exact OMF form has one 107-byte CODE record, two ordered externals and four
relative operands at 9/38/62/75. FIXUPP32 is
`A4 09 56 01 A4 26 56 02 A4 3E 56 02 A4 4B 56 02`. The last three declarations
must share symbol, definition and source; all three identities differ from the
seed call. The complete zero-addend template, external indices, TARGET frame,
segment/group/public and immediate record context remain pinned. Mutation
fixtures exercise every code/fixup byte, missing/extra fixups, call identity
aliases, offsets/kinds and external order. They do not execute DOS behavior.

All 214 fresh full-span reference qualifications and five complete C-mode image
hashes pass. The NASM-enabled suite ran 143 tests successfully with one C
integration skip; full C production acceptance ran separately. All 56 registered
C sources and headers match staged bytes and compiler snapshots. Evidence is in
ignored `work/temp-name-production-probe/`, `work/temp-name-final-qualification/`,
`work/temp-name-final-build/`, `work/temp-name-tests-final.log`, and
`work/temp-name-final-instruction-audit/`.
Forty-eight routine entries and eight data entries contribute 12,344 C instruction
bytes plus 27,176 C data bytes: 39,520 bytes or 2.751966% of complete sizes.
Campaigns use 3,105 C instruction bytes and prologues 3,067. The refreshed audit
finds 895,984 known assembly instruction bytes and 500,560 unclassified bytes,
bounding remaining assembly at **98.641020 to 99.123848%** of instruction bytes
across all five outputs, including explicit NOPs. Accepted C contains zero
handwritten inline instruction bytes. Compiler jobs ran windowlessly and
serially, each own DOSBox process exited before the next; gameplay smoke skipped.

At 2026-12-01T15:00:45+01:00, dated progress-rate extrapolation gives
about 13.6 to 151.9 continuous days remaining. Growth from 1,668 C instruction
bytes at `6698ad4` (2026-12-01T11:06:55+01:00) to 12,344 gives 0.761 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
The actual dated checkpoints and instruction-byte uncertainty range update the
previous estimate; future compiler cases can change the rate.

Stream opening (197 bytes), its shared-open wrapper (27 bytes), and stream-list
unlinking (36 bytes) now qualify as complete Watcom 9.01 C routines. Opening
preserves mode parsing, read/write/append and text/binary flags, permission and
sharing arguments, append seek, failed-open cleanup, and stream-field reset.
The legacy LINK_STREAM_SLOT destination is the already accepted C terminal-mode
initializer, not a new list-link operation. The wrapper preserves the zero EAX
allocation argument and null path. Unlinking traverses actual packed head/next
pointer members, updates the owning slot, then frees the node.

The stack open/create helper saves every GPR except EAX and returns with plain
RET. Its C declaration specifies stack arguments, caller cleanup and exact EAX
clobber. Both call sites retain four dword pushes and ADD ESP,16. No handwritten
instructions were added. Independent review accepted the ABI, helper signatures,
aligned BSS/heap pointer-member addresses, and complete C behavior.
The strict opening profile pins CODE chunks 171/26, external batches five/one,
and call operands 10/22/65/124/154/167/189. The two open/create declarations must
be identical; all six helper identities are distinct. The tail's initializer
call fixup is mandatory. Single-record wrapper and unlink forms retain exact
27/36-byte templates. Unlink's historical STATE_F3520 definition resolves through
the same independently pinned initialized-DATA pointer and virtual DATA/BSS
STREAM_LIST anchor as the other stream routines; its LE record width remains 4.
Mutation fixtures cover every code/fixup byte, split boundaries, external order,
call identities and the historical definition. They do not run DOS behavior.

All 226 fresh reference qualifications and five complete C-mode image hashes
pass. The NASM-enabled suite ran 147 tests successfully with one C integration
skip; complete C production acceptance ran separately. All 59 registered C
sources and declared headers match staged bytes and compiler snapshots. Evidence
is retained under ignored `work/open-handle-probe3/`, `work/open-shared-probe1/`,
`work/release-slot-probe1/`, `work/stream-open-final-qualification/`,
`work/stream-open-final-build/`, `work/stream-open-tests.log`, and
`work/stream-open-final-instruction-audit/`.
Fifty-one routine entries and eight data entries contribute 13,384 C instruction
bytes plus 27,176 C data bytes: 40,560 bytes, or 2.824387% of complete file sizes.
Campaigns contain 3,365 C instruction bytes and prologues 3,327. The refreshed
audit records 894,944 known assembly instruction bytes and 500,560 unclassified
bytes, bounding remaining assembly at **98.526523 to 99.050031%** of instruction
bytes across all five outputs. Explicit NOPs count; accepted C contains zero
handwritten inline instruction bytes. DOSBox compiler jobs ran serially and
windowlessly, each own process exited before the next. Gameplay smoke skipped.

At 2026-12-01T15:12:17+01:00, dated progress-rate extrapolation gives
about 13.0 to 151.8 continuous days remaining. Growth from 1,668 C instruction
bytes at `6698ad4` (2026-12-01T11:06:55+01:00) to 13,384 gives 0.796 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These real dated checkpoints and the instruction-byte uncertainty range update
the previous estimate; future compiler cases can change the rate.

After these C candidates were derived, shared-source triage inspected
[Open Watcom fopen.c](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/clib/streamio/c/fopen.c)
and [freefp.c](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/clib/streamio/c/freefp.c).
The opening code provides structural counterparts for mode parsing, opening and
terminal-mode initialization. Modern __freefp caches closed nodes rather than
immediately freeing them as this Lot7P span does. These are identification
references, not evidence of byte identity; no external source was copied into
these restorations. The original-code notices and license remain with upstream.
[JFDuke3D](https://github.com/jonof/jfduke3d) identifies its
[JFBuild engine source](https://github.com/jonof/jfbuild) as another candidate
reference for later engine work. No Duke-derived replacement or matching engine
routine is claimed by this checkpoint. Future comparisons still require complete
Lot7P span, ABI, relocation and whole-image acceptance.

The complete 140-byte stream-slot allocator now qualifies as Watcom 9.01 C.
It scans twenty packed 26-byte initialized stream records, allocates an eight-byte
list node for an inactive record, or falls back to a combined 34-byte link/stream
allocation. It preserves flags 3/0x4003, both errno-5 failures and list-head
updates. The dummy EAX input remains unused, matching the wrapper's zero argument.
A layout assertion pins the combined allocation size. Address comparison uses
the independently qualified one-past limit, with no pointer ordering across
separate extern declarations. The character view is used only within the valid
stream record; array iteration never dereferences the one-past pointer.

A new reference-only resolver checks the complete stored 520-byte array, the
following 0x61 marker, source placements, physical/virtual DATA bounds, and every
intersecting LE write. It ties the array limit to the independently verified
mode word one byte later. Both bounds keep record width 2; four repeated BSS
list-head operands keep width 4. Extern declarations do not earn C data bytes.
The strict OMF profile pins one 140-byte CODE record, five ordered externals,
complete zero-addend bytes and all ten FIXUPP operands. Allocation/errno calls
repeat at 21/88 and 30/125; list-head operands repeat at 49/56/111/118. The array
bounds occupy 3/76. Tests mutate every code/fixup and array/marker byte, identity
groups, source placements, boundaries, and intersecting relocations. Resolver
fixtures stub LE parsing and pinned identities; actual four-edition qualification
remains separate. Open Watcom's
[allocfp.c](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/clib/streamio/c/allocfp.c)
was inspected after the first candidate as a structural reference. Modern
closed-stream reuse and FILE back-links differ; no upstream code was copied.

Independent integration review found a pre-existing defined-C issue: successful
dynamic append opening calls seek before buffer initialization. The original
machine code copies the untouched buffer dword into cursor. The early C seek
path formerly evaluated it as a pointer. Packed anonymous unions now overlay
cursor/buffer with character-only four-byte structures, and that early path
copies the structure value without reading an indeterminate pointer value.
No initialization was added. The packed 26-byte layout and the complete 385-byte
seek template remain unchanged. The first memcpy experiment was nonexact and
was discarded. Independent re-review accepted the representation-copy fix and
cleared the allocator blocker. All shared-header consumers were freshly compiled.

All 230 reference qualifications and five complete C-mode image hashes pass.
The fresh NASM-enabled suite ran 153 tests successfully with one C integration
skip; complete C production acceptance ran separately. All 60 registered sources
and declared headers match staged bytes and compiler snapshots. Final evidence is
in ignored `work/stream-allocate-production-probe/`,
`work/seek-repr-production-probe/`, `work/stream-allocate-final-qualification/`,
`work/stream-allocate-final-build/`, `work/stream-allocate-tests-final.log`, and
`work/stream-allocate-final-instruction-audit/`. The initial raw allocator probe
used guessed helper displacements and is diagnostic only; production probing
and full qualification use the canonical helper destinations.
Fifty-two routine entries and eight data entries contribute 13,944 C instruction
bytes plus 27,176 C data bytes: 41,120 bytes or 2.863382% of complete sizes.
Campaigns contain 3,505 C instruction bytes and prologues 3,467. The audit records
894,384 known assembly instruction bytes and 500,560 unclassified bytes, bounding
remaining assembly at **98.464872 to 99.010283%** of emitted instruction bytes
across all five outputs, including explicit NOPs. Accepted C contains zero
handwritten inline instruction bytes. Compiler jobs ran serially and windowlessly,
with each own DOSBox process exited before the next. Gameplay smoke was skipped.

At 2026-12-01T15:25:43+01:00, dated progress-rate extrapolation gives
about 13.1 to 151.8 continuous days remaining. Growth from 1,668 C instruction
bytes at `6698ad4` (2026-12-01T11:06:55+01:00) to 13,944 gives 0.791 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These real dated checkpoints and the instruction-byte uncertainty interval update
the previous estimate; future compiler cases can change the rate.

At 2026-12-01T15:43:06+01:00, bounded command-line parser research
recovered the original 386-target LEAVE epilogue but no complete exact C leaf.
The best candidate remains 220 bytes versus 218, with different cursor/vector
allocation and a two-byte entry move. EAX cursor identities, flat memory model,
and explicit time selection did not resolve it. Findings and the next isolated
hypothesis are in [C restoration attempts](C-RESTORATION-ATTEMPTS.md). Canonical
assembly matches all four original parser spans with zero intersecting LE writes;
the research packet records source, object, tools, reference and caller evidence.
[Open Watcom startup source](https://github.com/open-watcom/open-watcom-v2/blob/6b9cb4438959d845a2b4dd4bf19f7908ecd608e9/bld/clib/startup/c/initargv.c)
was used as an identification reference. No third-party implementation was
integrated. The production registry and sources remain at the accepted
`e9a1faf` checkpoint: 13,944 C instruction bytes and 27,176 C data bytes.
No additional C bytes are attributed. Remaining emitted-instruction assembly
stays **98.464872 to 99.010283%**, including the launcher and explicit NOPs;
accepted C still has zero handwritten inline instruction bytes.

Including this elapsed investigation in the cumulative dated rate gives about
14.0 to 151.8 continuous days remaining. The current 13,944 C instruction bytes
remain measured against 1,668 at `6698ad4` (2026-12-01T11:06:55+01:00), now
0.741 bytes/second. The earlier 140 bytes in 1,316 seconds remains the slow
anchor. This updates the previous estimate without attributing research probes
as converted code. Compiler jobs ran serially and windowlessly, and each owned
DOSBox process exited before the next; gameplay smoke was skipped. This is a
documentation-only checkpoint, so no production acceptance run was repeated.

The complete 75-byte handle-flag getter now qualifies as Watcom 9.01 C. It
preserves the unsigned handle-count guard, signed standard-handle comparison,
lazy initialized-bit write, terminal probing, conditional terminal-bit write,
and pointer reloads after the helper call. Direct typed dword operations let
the compiler emit the original byte-width tests/updates and indexed addressing.
Width assertions and independent DATA alignment checks pin its pointer and
integer representation. Independent C/ABI and verifier review accepted the leaf.

Reference qualification independently resolves the mutable count and pointer
from source offsets 28/112 in runtime_file_and_opl_data. It checks the complete
initial count 20/flags table, physical/virtual stored DATA bounds, alignment, the
pointer's value addressing the table at offset 32, and its one exact width-2 LE
relocation. Every intersecting extra or duplicate write fails. The getter's own
four DATA operands at 6/24/55/65 retain width 2 and canonical symbols; the terminal
call at 46 is independently resolved. The strict object form pins one 75-byte
CODE record, three ordered externals, repeated pointer identity, every zero
addend/template byte and TARGET-frame fixup. Mutation fixtures cover every
instruction/fixup byte and initial-table/pointer byte, wrong source/record width,
bounds, alignment, manifest identity, and extra/intersecting relocations.
Target fixtures stub LE parsing and pinned identities, separate from actual
all-edition qualifications. These extern declarations add no C data bytes.

All 234 fresh reference qualifications and five complete C-mode image hashes
pass. The NASM-enabled suite ran 159 tests successfully with one C integration
skip; complete C production acceptance ran separately. All 61 registered sources
and declared headers match staged bytes and compiler snapshots. Evidence is in
ignored `work/handle-flags-get-probe2/`, `work/handle-flags-candidates/GLOBALS.JSON`,
`work/handle-flags-final-qualification/`, `work/handle-flags-final-build/`,
`work/handle-flags-tests.log`, and `work/handle-flags-final-instruction-audit/`.
Fifty-three routine entries and eight data entries contribute 14,244 C instruction
bytes plus 27,176 C data bytes: 41,420 bytes or 2.884273% of complete file sizes.
Campaigns contain 3,580 C instruction bytes and prologues 3,542. The audit records
894,084 known assembly instruction bytes and 500,560 unclassified bytes, bounding
remaining assembly at **98.431844 to 98.988990%** of emitted instruction bytes
across all five outputs. Explicit NOPs count; accepted C contains zero handwritten
inline instruction bytes. Compiler jobs ran serially and windowlessly; each own
DOSBox process exited before the next. Gameplay smoke was skipped.

The parser's recorded follow-up and vector constraints still failed to produce
an exact 218-byte leaf. The 17-byte handle setter also remains assembly after its
bounded variants. Their current evidence and next runtime-member hypotheses are
in [C restoration attempts](C-RESTORATION-ATTEMPTS.md). No parser or setter probe
bytes receive C attribution, and no experimental 386 flags enter production.

At 2026-12-01T15:59:45+01:00, cumulative dated progress gives about
14.5 to 151.7 continuous days remaining. Growth from 1,668 C instruction bytes at
`6698ad4` (2026-12-01T11:06:55+01:00) to 14,244 gives 0.716 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These real checkpoints include elapsed failed research and update the previous
estimate using the full instruction-byte uncertainty range; future cases can
change the rate.

The complete 103-byte DOS-error translator now qualifies as C. It preserves the
zero-extended low-byte DOS-error store, unsigned encoded-error decision, DOS 3+
special mappings, clamped signed-byte lookup and errno update. All 32-bit inputs
are handled without signed overflow. Watcom 9.01 targeting 386 emits the original
MOVZX forms; the established 486-target profile emits longer XOR/MOV sequences.
The explicit `watcom-9.01-386` profile uses `-3r -ms -fpc -s -or` with the same
pinned frontend/code generator. Existing profiles and leaves retain their flags.
Production and probe routing both support the opt-in variant; no arbitrary
production flag overrides were introduced. Independent C/ABI and verifier review
accepted the source, profile isolation and anchor checks.

The version byte is resolved from sound-driver data source offset 2042 and tied
to the actual INT21 version writer at runtime-entry source offsets 150-174. Both
writer relocation sites must target the major/minor bytes with record width 2.
The complete 20-byte errno table at file/OPL source offset 4 is checked and tied
to the independent initialized handle-state anchor. The aligned BSS error slot
is resolved through the canonical six-byte address getter and its unique width-4
LE relocation. Stored CODE/DATA and virtual BSS bounds, full anchor bytes,
canonical symbols, record widths, and all intersecting/duplicate writes are
checked. The caller retains absolute operands at 10/24/70 with widths 4/2/2 and
the errno helper call at 89. Its OMF form pins one 103-byte CODE record, four
ordered externals, exact TARGET-frame fixups and the complete zero-addend
instruction template. Fixtures stub LE parsing and reference identities; they
exercise every table/writer/getter and instruction/fixup byte, relocation widths,
source placements, canonical symbols and BSS limits separately from real
all-edition qualification. Global declarations add no C data attribution.

All 238 fresh reference qualifications pass. The 166-test NASM-enabled suite
passes with one optional C integration skip. Complete C production acceptance
instead ran from a recorded minimal copy of current `src/` and seven required
builder modules, containing no originals, verifier or LE parser. All five
complete hashes and the three-profile attribution report pass. The recorded
copy hashes still match current source. All 62 registered C sources and declared
headers match staged bytes and compiler snapshots. Evidence is retained under
ignored `work/dos-error-production-probe/`, `work/dos-error-candidates/GLOBALS.JSON`,
`work/dos-error-final-qualification/`, `work/dos-error-final-build/`,
`work/dos-error-final-isolated/`, `work/dos-error-final-isolation.json`,
`work/dos-error-tests.log`, and `work/dos-error-final-instruction-audit/`.
Fifty-four routine entries and eight data entries contribute 14,656 C instruction
bytes plus 27,176 C data bytes: 41,832 bytes or 2.912962% of complete sizes.
Campaigns contain 3,683 C instruction bytes and prologues 3,645. The refreshed
audit records 893,672 known assembly instruction bytes and 500,560 unclassified
bytes, bounding remaining assembly at **98.386486 to 98.959747%** of emitted
instruction bytes across all five outputs, including explicit NOPs. Accepted C
contains zero handwritten inline instruction bytes. Compiler jobs ran serially
and windowlessly; each own DOSBox process exited before the next. Gameplay
smoke was skipped. A bounded 386-target setter check retained its earlier
19-byte mismatch, so no setter or parser bytes are newly attributed.

At 2026-12-01T16:20:08+01:00, dated progress-rate extrapolation gives
about 15.0 to 151.7 continuous days remaining. Growth from 1,668 C instruction bytes
at `6698ad4` (2026-12-01T11:06:55+01:00) to 14,656 gives 0.691 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These real checkpoints include elapsed investigation and update the previous
estimate using the full instruction-byte uncertainty interval; future cases can
change the rate.

The scanner module now has two complete C tail helpers: the 39-byte hexadecimal
digit decoder and 30-byte width-limited reader. The 2,609-byte formatted-input
core remains assembly. Default assembly preserves the original 2,678-byte
module; production selects the core-only macro and exactly two disjoint helper
placements. All four editions retain their call displacements and original LE
records. Default full assembly independently matches the references and equals
core plus helpers; the regenerated manifest gives every scanner byte one owner.

The decoder uses signed bounds before subtraction, returns 16 for an invalid
digit, and calls the already qualified lowercase routine. Its 39-byte OMF
shape requires one ordered external and TARGET-frame relative operand at 15
with exact payload `A4 0F 56 01`. The reader preserves unsigned width decrement,
including zero wrapping, the callback ABI, and the EOF flag check after callback.
Existing engine initialization establishes valid flags and width before use.
Independent C/ABI review accepted the complete boundaries and defined C behavior.
Both helpers use the existing explicit Watcom 9.01 386 profile.

Independent verifier review found that a relative target path alias could bypass
the registered C symbol check. Qualification now requires the canonical source
path and a matching registered CODE symbol in LE object 1. A synthetic complete
qualification regression rejects wrong symbols, aliased paths and DATA/object-2
targets. Mutation tests cover every decoder instruction/fixup byte, missing or
duplicate fixups, operand offsets and symbols. Fixtures stub reference identity
and LE parsing; real all-edition qualification runs separately.

All 246 fresh reference qualifications pass. The NASM-enabled suite ran 170
tests successfully with one optional C integration skip. The separate production
build used a recorded minimal copy of current source and seven builder modules,
without originals, verifier or LE parser, and matched all five complete hashes.
All 64 registered source/header snapshots and isolated copy hashes still match
current inputs. Evidence is retained under ignored
`work/scanner-helper-final-qualification/`, `work/scanner-helper-final-build/`,
`work/scanner-helper-final-isolated/`, `work/scanner-helper-final-isolation.json`,
`work/scanner-helper-default-baseline/`, `work/scanner-helper-candidates/`,
`work/scanner-helper-tests-final.log`, and
`work/scanner-helper-final-instruction-audit/`.

Fifty-six routine entries and eight data entries now contribute 14,932 C
instruction bytes and 27,176 C data bytes: 42,108 bytes or 2.932181% of complete
file sizes. The new helpers add 69 instruction bytes per game, 276 across all
four games. Campaigns contain 3,752 C instruction bytes and prologues 3,714.
The fresh audit records 893,396 known assembly instruction bytes and 500,560
unclassified bytes. Remaining assembly is **98.356100 to 98.940157%** of emitted
instruction bytes across all five outputs, including explicit NOPs. Accepted C
contains zero handwritten inline instruction bytes. Compiler jobs ran serially
and windowlessly; each owned DOSBox process exited before the next. Gameplay
smoke was skipped.

Historical Open Watcom `scnf.c` provides identification context for these
`radix_value` and `cgetw` helpers: see the
[initial source revision](https://github.com/open-watcom/open-watcom-v2/blob/6b9cb4438959d845a2b4dd4bf19f7908ecd608e9/bld/clib/streamio/c/scnf.c).
Candidate C was derived from the accepted assembly before that comparison;
no upstream C was copied. Reference similarity does not replace exact-byte
qualification. The remaining scanner core and parser/setter blockers receive
no new C attribution.

At 2026-12-01T16:49:32+01:00, dated progress-rate extrapolation gives about
16.0 to 151.7 continuous days remaining. Growth from 1,668 C instruction bytes
at `6698ad4` (2026-12-01T11:06:55+01:00) to 14,932 gives 0.645 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These actual checkpoints include elapsed investigation and update the previous
15.0 to 151.7 day estimate using the full instruction-byte uncertainty interval;
future cases can change the rate.

The complete 49-byte scanner whitespace reader now qualifies as C. It preserves
the low-byte index `(unsigned char)((unsigned)value + 1)`, unsigned wrapping
count, EOF flag check, callback ABI and pushback of the first non-whitespace
value. The unsigned conversion before addition avoids signed overflow for any
callback result. The formatted-input engine establishes the flags before use.
Watcom 9.01 with the established 386 profile emits the exact complete routine.
No register-only allocation constraints or handwritten instructions are needed.

The original scanner module still assembles to all 2,678 bytes by default.
Production selects a 740-byte prefix, the 49-byte whitespace reader, a separate
1,820-byte conversion-helper span, and the existing 39/30-byte tail helpers.
The conversion source preserves all original instructions with local/external
calls rebased by 789 bytes. All four regenerated manifests give every scanner
byte one owner. Default full assembly equals these five contiguous disjoint
pieces in every edition. The remaining scanner assembly is 2,560 bytes; this
change does not attribute the whole scanner to C.

The only new OMF relocation is TARGET-frame `E4 14 56 01`, an absolute operand
at offset 20 in the exact 49-byte zero-addend template. Qualification requires
the canonical character-table external and `src/game/shared_data.asm` source
offset 3728. All 257 stored table bytes and both table uses in the complete
81-byte decimal-reader anchor must match. Stored DATA/CODE bounds, both reader
relocations and the helper relocation retain object 2 and record width 2.
Intersecting or duplicate writes, altered frames/addends/symbols, path aliases,
partial placements and conflicting declared/effective definitions are rejected.
The external table remains assembly data and adds no C data attribution.

Independent review accepted the C/ABI, source boundaries and corrected binding
checks. Regression fixtures exercise every helper instruction/fixup byte, all
257 table bytes and all 81 anchor bytes, missing/duplicate/intersecting records,
wrong objects/targets/widths, source placement/bounds and contradictory defines.
OMF parsing is real; synthetic reference identities and stubbed LE parsing
localize these fixtures. Actual all-edition reference qualification is separate.

All 250 fresh reference qualifications pass. The NASM-enabled suite ran 174
tests with one optional C integration skip. Separate production acceptance used
a recorded minimal source copy without originals, verifier or LE parser, and
matched all five complete hashes. All 65 C source/header/object snapshots and
isolated source hashes match current inputs. Evidence is retained under ignored
`work/scanner-whitespace-probe2/`, `work/scanner-whitespace-candidates/`,
`work/scanner-whitespace-manifest.json`, `work/scanner-whitespace-manifest.log`,
`work/scanner-whitespace-final-qualification/`,
`work/scanner-whitespace-final-build/`, `work/scanner-whitespace-final-isolated/`,
`work/scanner-whitespace-final-isolation.json`, `work/scanner-whitespace-tests.log`,
and `work/scanner-whitespace-final-instruction-audit/`.

Fifty-seven routine entries and eight data entries contribute 15,128 C instruction
bytes plus 27,176 C data bytes: 42,304 bytes or 2.945830% of complete file sizes.
The new helper adds 49 instruction bytes per game, 196 across four images.
Campaigns contain 3,801 C instruction bytes and prologues 3,763. The fresh audit
records 893,200 known assembly instruction bytes and 500,560 unclassified bytes,
bounding remaining assembly at **98.334522 to 98.926245%** of emitted instruction
bytes across all five outputs, including explicit NOPs. Accepted C contains zero
handwritten inline instruction bytes. Compiler jobs ran serially and windowlessly;
each owned DOSBox process exited before the next. No DOSBox process remained
after acceptance. Gameplay smoke was skipped.

The historical Open Watcom scanner reference identifies this helper as
`scan_white`; its control flow agrees with the accepted assembly. The candidate
was written from that assembly before this identification, with no upstream C
copied. The parser and handle-setter blocker notes remain unchanged.

At 2026-12-01T17:03:25+01:00, dated progress-rate extrapolation gives about
16.4 to 151.6 continuous days remaining. Growth from 1,668 C instruction bytes
at `6698ad4` (2026-12-01T11:06:55+01:00) to 15,128 gives 0.629 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These actual checkpoints include elapsed investigation and update the previous
16.0 to 151.7 day estimate using the full instruction-byte uncertainty interval;
future cases can change the rate.

The complete 81-byte signed decimal parser now qualifies as C. It skips input
whitespace, consumes an optional sign and accumulates digits modulo 2^32.
Unsigned multiplication, addition, subtraction and negation preserve overflow
without signed undefined behavior. The signed return uses the pinned compiler's
bit-preserving unsigned-to-int conversion, guarded by compile-time width and
INT32_MIN assertions. The low-byte classifier index wraps 0xff to zero before
widening, as in the original. The observed audio-configuration caller keeps EDX
live across this call and stores EAX directly; the accepted object preserves
EBX, ECX and EDX.

The established Watcom 9.01 486 profile emits the original XOR/MOV widening.
Late accumulator initialization recovered the complete instruction order but
initially swapped EBX and EDX. Empty DL/EDX identities for the whitespace index
and an empty EBX identity for the accumulator recover exact allocation. These
compiler declarations supply no machine instructions. A bounded independent
allocation trial matched all 81 raw bytes after the initial three probes;
strict object extraction then reproduced the full match.

The exact OMF form contains one external and repeated absolute operands at
12 and 46, with payload `E4 0C 56 01 E4 2E 56 01`. Both declarations must share
symbol, definition and canonical source. Qualification resolves the complete
257-byte shared table once and groups both width-2 DATA sites in the original
field. It checks the pinned original reader's full bytes and both LE tuples
against the independently placed and hashed table; accepting this C reader
does not require inventing a second reader anchor. The existing single-use
whitespace form retains its checks. The table remains assembly data and adds
no C data attribution. Assembly source and the static manifest are unchanged.

Independent C/ABI and verifier review accepted the frozen patch. New regression
fixtures mutate every parser instruction/fixup byte, repeated identities,
missing/reordered/duplicate fixups, operand kinds/offsets, complete lengths,
grouped field sites/widths and conflicting definitions. The complete
qualification-path fixture uses synthetic image/layout, mapping, registry and
manifest metadata with stubbed LE parsing; extraction, binding and byte/record
checks run normally. Actual all-edition qualification is separate.

All 254 fresh reference qualifications pass. The NASM-enabled suite ran 176
tests with one optional C integration skip. Separate production acceptance used
a recorded minimal source copy without originals, verifier or LE parser and
matched all five complete hashes. All 66 C source/header/object snapshots and
isolated source hashes match current inputs. Evidence is retained under ignored
`work/ascii-integer-probe1/` through `work/ascii-integer-probe3/`,
`work/decimal-allocation-research/EVIDENCE.JSON`,
`work/ascii-integer-candidates/CALLERS.JSON`, `work/ascii-integer-production-probe/`,
`work/ascii-integer-final-qualification2/`, `work/ascii-integer-final-build/`,
`work/ascii-integer-final-isolated/`, `work/ascii-integer-final-isolation.json`,
`work/ascii-integer-tests.log`, and `work/ascii-integer-final-instruction-audit/`.
An initial qualification command failed before compilation because of a mistyped
emulator path; the corrected run used a fresh evidence directory.

Fifty-eight routine entries and eight data entries now contribute 15,452 C
instruction bytes plus 27,176 C data bytes: 42,628 bytes or 2.968391% of complete
file sizes. The new parser adds 81 instruction bytes per game, 324 across all
four images. Campaigns contain 3,882 C instruction bytes and prologues 3,844.
The fresh audit records 892,876 known assembly instruction bytes and 500,560
unclassified bytes. Remaining assembly is **98.298852 to 98.903249%** of emitted
instruction bytes across all five outputs, including explicit NOPs. Accepted C
contains zero handwritten inline instruction bytes. Compiler jobs ran serially
and windowlessly; each owned DOSBox process exited before the next. No DOSBox
process remained after acceptance. Gameplay smoke was skipped.

At 2026-12-01T17:15:53+01:00, dated progress-rate extrapolation gives about
16.6 to 151.6 continuous days remaining. Growth from 1,668 C instruction bytes
at `6698ad4` (2026-12-01T11:06:55+01:00) to 15,452 gives 0.623 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These actual checkpoints include elapsed investigation and update the previous
16.4 to 151.6 day estimate using the full instruction-byte uncertainty interval;
future cases can change the rate.

The complete 205-byte scanner format-specifier parser now qualifies as C. It
sets assignment and size/address flags while preserving EOF, defaults width
to ULONG_MAX, handles assignment suppression and decimal width, consumes an
optional N/F modifier and one h/l/w/L modifier, then returns the next format
character. Current characters are unsigned and the table index truncates to a
byte. Width accumulation uses unsigned multiplication/addition/subtraction,
preserving modulo-2^32 behavior without signed overflow. The existing scanctx
layout and Watcom 9.01 486 profile emit the original instructions directly;
no register identities or handwritten instructions are needed.

The first candidate matched the full 205-byte zero-addend template. Its two
absolute OMF operands at 70 and 108 share one canonical character-table external.
The observed CODE records contain 171 and 34 bytes, with exact FIXUPP32 payload
`E4 46 56 01 E4 6C 56 01` attached to the first. Extraction pins both record
boundaries, CODE attribute 0x29, the four zero-length DATA/BSS attributes 0xA9,
and empty overlays. These new-form-only checks close a reviewed acceptance gap
where an unobserved CODE combine value could previously pass. Existing forms
retain their prior contracts. Qualification resolves the existing complete
257-byte table/81-byte decimal-reader anchor and both width-2 DATA records.

The preserved default scanner assembly still emits all 2,678 original bytes.
Production uses a 535-byte entry, the 205-byte specifier parser, 49-byte whitespace
reader, 1,820-byte conversion helpers, and existing 39/30-byte tail helpers.
`SCANNER_ENTRY_ONLY=1` retains the original local parser entry as an equate;
`SCANNER_PREFIX_ONLY=1` preserves calls to the later disjoint helpers. Both
scanner call sites enter the complete parser at offset 535. Independent review
found no interior caller or shared return. All four regenerated manifests give
every scanner byte one owner, and all-edition default assembly equals the six
contiguous pieces. The remaining scanner assembly is 2,355 bytes.

New fixtures mutate all 205 instruction bytes and eight fixup bytes, repeated
binding identities, record splits/order/context/length, nonzero addends, segment
attributes/overlays and complete LE declarations. A full qualification-path
fixture uses synthetic image/layout, mapping, registry and manifest metadata
with stubbed LE parsing and a distinct original decimal-reader anchor. Real
extraction, binding and comparison checks run normally; actual all-edition
qualification remains separate. Independent C/ABI and corrected verifier review
accepted the frozen patch.

All 258 fresh reference qualifications pass. The NASM-enabled suite ran 180
tests with one optional C integration skip. Separate production acceptance used
a recorded minimal source copy without originals, verifier or LE parser and
matched all five complete hashes. All 67 C source/header/object snapshots and
isolated source hashes match current inputs. Evidence is retained under ignored
`work/scanner-specifier-probe1/`, `work/scanner-specifier-production-probe/`,
`work/scanner-specifier-candidates/`, `work/scanner-specifier-manifest.json`,
`work/scanner-specifier-manifest.log`, `work/scanner-specifier-final-qualification/`,
`work/scanner-specifier-final-build/`, `work/scanner-specifier-final-isolated/`,
`work/scanner-specifier-final-isolation.json`, `work/scanner-specifier-tests.log`,
and `work/scanner-specifier-final-instruction-audit/`.

Fifty-nine routine entries and eight data entries now contribute 16,272 C
instruction bytes plus 27,176 C data bytes: 43,448 bytes or 3.025492% of complete
file sizes. The new parser adds 205 instruction bytes per game, 820 across all
four images. Campaigns contain 4,087 C instruction bytes and prologues 4,049.
The fresh audit records 892,056 known assembly instruction bytes and 500,560
unclassified bytes. Remaining assembly is **98.208577 to 98.845047%** of emitted
instruction bytes across all five outputs, including explicit NOPs. Accepted C
contains zero handwritten inline instruction bytes. Compiler jobs ran serially
and windowlessly; each owned DOSBox process exited before the next. No DOSBox
process remained after acceptance. Gameplay smoke was skipped.

At 2026-12-01T17:27:50+01:00, dated progress-rate extrapolation gives about
16.2 to 151.5 continuous days remaining. Growth from 1,668 C instruction bytes
at `6698ad4` (2026-12-01T11:06:55+01:00) to 16,272 gives 0.639 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These actual checkpoints include elapsed investigation and update the previous
16.6 to 151.6 day estimate using the full instruction-byte uncertainty interval;
future cases can change the rate.

The complete 34-byte far-string length helper now qualifies as C. It takes a
six-byte far pointer (offset in EAX, selector in DX) and an unsigned limit in
EBX, returns length in EAX, and preserves ES, ECX and ESI. Its loop reads before testing the bound,
including a zero bound; valid input must provide a readable byte at the limit
index unless a NUL occurs earlier. Unsigned counting stops before overflow.
Watcom 9.01's established 486 profile first emitted the correct 32-byte body
without ES saves. The truthful entry declaration `modify exact [eax ebx edx]`
requests ES preservation and produces the full matching 34 bytes. This pragma
supplies no handwritten instructions; no flags or compiler profiles changed.

The adjacent 33-byte wide-string helper remains assembly and branches twice
into the narrow helper's final four bytes, at offset 30. Both entries save
ECX, ESI and ES in the same order. The accepted C object preserves the shared
`07 5E 59 C3` tail, unwinding either frame and preserving EAX. Independent ABI
review accepted this shared return, and a four-edition NASM fixture verifies
adjacency, saved-frame order and both incoming branch destinations. The static
manifest and accepted assembly source are unchanged; shared tail bytes count
once in the C instruction inventory.

All 262 fresh reference qualifications pass. The NASM-enabled suite ran 181
tests with one optional C integration skip. Separate production acceptance used
a recorded minimal source copy without originals, verifier or LE parser and
matched all five complete hashes. All 68 C source/header/object snapshots and
isolated source hashes match current inputs. Evidence is retained under ignored
`work/far-length-probe1/`, `work/far-length-probe2/`,
`work/far-length-final-qualification/`, `work/far-length-final-build/`,
`work/far-length-final-isolated/`, `work/far-length-final-isolation.json`,
`work/far-length-tests.log`, and `work/far-length-final-instruction-audit/`.

The 109-byte scanner character converter still uses assembly. Bounded probes
kept the selector in EDI and reloaded ES for stores; an explicit entry save
contract added PUSH/POP ES but did not change that allocation. Review also
rejected unsigned-char cursor access to the actual char-pointer cursor object
and generic narrow/wide pointer-slot loads. All four original spans and their
zero intersecting LE writes are recorded in
`work/scanner-character-candidates/REFERENCES.JSON`. Probe source/objects and
preserved assembly are in that directory and
`work/character-segment-research/FINDINGS.md`. No scanner character probe bytes
are registered or attributed to C. Its next source/ABI hypothesis is recorded
in [C restoration attempts](C-RESTORATION-ATTEMPTS.md).

Sixty routine entries and eight data entries now contribute 16,408 C instruction
bytes plus 27,176 C data bytes: 43,584 bytes or 3.034962% of complete file sizes.
The far-string helper adds 34 instruction bytes per game, 136 across all four
images. Campaigns contain 4,121 C instruction bytes and prologues 4,083. The fresh
audit records 891,920 known assembly instruction bytes and 500,560 unclassified
bytes. Remaining assembly is **98.193604 to 98.835394%** of emitted instruction
bytes across all five outputs, including explicit NOPs. Accepted C contains zero
handwritten inline instruction bytes. Compiler jobs ran serially and windowlessly;
each owned DOSBox process exited before the next. No DOSBox process remained
after acceptance. Gameplay smoke was skipped.

At 2026-12-01T17:50:26+01:00, dated progress-rate extrapolation gives about
17.0 to 151.5 continuous days remaining. Growth from 1,668 C instruction bytes
at `6698ad4` (2026-12-01T11:06:55+01:00) to 16,408 gives 0.609 bytes/second.
The earlier `8f2be69` to `35806f2` interval remains 140 bytes in 1,316 seconds.
These actual checkpoints include elapsed failed scanner research and update the
previous 16.2 to 151.5 day estimate using the full instruction-byte uncertainty
interval; future cases can change the rate.

The engine FLI byte-run decoder remains assembly after bounded source/compiler
research. Legal baseline candidates emitted 201 bytes under Watcom 10.5 size
flags, 185 under 9.01, 227 under 9.5b time flags and 212 under experimental 10.0
time flags, against the original patched 190-byte function. Several EBP-identity
variants left objects but reported compiler error E1122; those are diagnostics
from failed compilations and cannot qualify. Source/flags, full objects, first
mismatches and original-reference evidence remain under ignored
`work/fli-byte-run-candidates/`, `work/fli-byte-run-probe1/` through `probe4/`,
`work/fli-frame-research/EVIDENCE.JSON`, and the named 9.5b/10.0 probe folders.
The exact 200-byte retail and 190-byte patched spans, absent intersecting LE
writes, retail stack-check targets and dispatcher line count 200 are verified.
No decoder C fragment is registered or counted. Its next compiler/source
hypothesis is in [C restoration attempts](C-RESTORATION-ATTEMPTS.md).

The missing optional 9.5b research tools are now reproducible with
`tools/recover_watcom95b.py`. Original local media and the existing unpacker and
emulator must pass their pinned hashes before a fresh destination is created.
Only fixed media members are read. Two serial windowless DOSBox phases unpack
and apply the original A/B patches noninteractively. The lexical destination
is checked with lstat before resolve, so existing dangling links are rejected.
Both final tool hashes must match the existing LEGACY_TOOL_HASHES before either
canonical binw output is written; a success receipt follows. The caller retains
the workspace-wide compiler/DOSBox lease. There is no installer or network
access in the tool, and the production profiles and flags are unchanged.

A real-media rerun in `work/toolchain-95b-verified/` reproduced compiler SHA-256
`5e6a7b26b2016eb979ead2d6874100aed9da1ddee1047a7a104824f8afbd19dc` and runtime
`580f164bd05b438262267a7e03984529b56e3096ee158d5d2b0e6f159520d4c3`.
The archive SHA-256 is
`7844d74f6f6f3ce95c7a0c92f7393c5d8fa200ecf26e5069ba7e93051e21672f`.
Independent review accepted the corrected recovery path and separately checked
the real outputs. Nine host-side fixtures use synthetic media and stub process
execution; they cover input pins, existing and dangling output paths, selected
media, noninteractive sequencing, failed unpacking and failed compiler/runtime
publication. The link fixture stubs filesystem metadata, not Windows link
creation. The real-media rerun verifies actual DOS execution separately.
All 190 NASM-enabled tests pass with one optional C integration skip; evidence
is in `work/fli-toolchain-tests.log`, `work/recover95-target-tests.log` and
`work/toolchain-95b-verified.log`. Both DOSBox phase statuses are OK and no
DOSBox process remained. Gameplay smoke was skipped.

This checkpoint adds no C instruction or data bytes. Every current production
source/header/object snapshot and exact source-tree membership still matches
the last accepted C build at `88b39fc`; its five pinned C-mode image hashes
remain the production evidence. The full test suite also repeats the isolated
assembly image build. Current accepted attribution remains 16,408 C instruction
bytes plus 27,176 C data bytes, with 891,920 known assembly instruction bytes and
500,560 unclassified bytes. Remaining assembly is **98.193604 to 98.835394%** of
emitted instruction bytes across all five outputs, including explicit NOPs and
zero handwritten inline instruction bytes in accepted C.

At 2026-12-01T18:27:39+01:00, dated progress-rate extrapolation gives about
18.5 to 151.5 continuous days remaining. Accepted instruction growth from 1,668
bytes at `6698ad4` (2026-12-01T11:06:55+01:00) to 16,408 gives 0.557
bytes/second. The earlier `8f2be69` to `35806f2` interval remains 140 bytes in
1,316 seconds. This updates the previous 17.0 to 151.5 day estimate with elapsed
compiler recovery and unsuccessful engine research; no unaccepted bytes improve
the rate. Future engine cases can change it.


The complete stream line reader is now restored as 96 bytes of C-generated
instructions in each of the four game images. The first pinned Watcom 9.01
486-profile candidate matched its full instruction template. The C signature
explicitly captures incoming ECX because the original tests it when the limit
prevents any read; the entry preserves that register and permits EAX/EDX
outputs. Unsigned decrement followed by the pinned signed view preserves
32-bit wrap without signed overflow. The source saves and restores stream
EOF/error flags, preserves partial-line/error behavior, and uses the accepted
packed stream layout and byte-reader clobber contract. Independent review
accepted these semantics and ABI.

The single OMF TARGET-frame call is at byte 34. Review exposed an altered
code-segment overlay that the initial new path accepted. The final binder
pins code attributes 0x29, four empty auxiliary segments with attributes 0xa9,
and empty overlays, as observed in the actual compiler object. Four synthetic
fixture tests cover every instruction/addend byte, complete length, external
fixup class/site/frame/target/count/symbol, and all segment attributes/overlays.
These are parser rejection fixtures, not emulated behavior tests. Review
accepted the correction. No compiler profile or assembly baseline changed.

The NASM-enabled suite passes 194 tests with one optional C integration skip.
The corrected strict binder re-extracts all 69 saved objects and repeats all
266 reference qualifications, including the four complete line-reader spans,
their exact read_stream_byte call destinations and zero intersecting LE writes.
A fresh minimal source-only C production build without originals, verifier or
LE parser matches all five complete hashes. All 69 C/header/object snapshots,
isolated source hashes and complete src membership match current inputs.
The fresh instruction audit covers all 2,658 used assembly invocations and
compares every placed byte against the accepted complete images.
Evidence is in ignored `work/line-reader-probe1/`,
`work/line-reader-final-qualification/`,
`work/line-reader-strict-requalification.json`,
`work/line-reader-final-build/`, `work/line-reader-final-isolated/`,
`work/line-reader-final-isolation.json`, `work/line-reader-tests.log`, and
`work/line-reader-final-instruction-audit/`. DOSBox was used only for serialized
windowless compiler jobs; no gameplay smoke was run and no compiler emulator
remained live after the gates.

Sixty-one complete routine entries and eight data entries now contribute
16,792 C instruction bytes and 27,176 C data bytes, or 43,968 bytes total
(3.061702% of complete file sizes). Campaigns use 4,217 C instruction bytes
each and prologues 4,179 each. The audit identifies 891,536 remaining assembly
instruction bytes and 500,560 unclassified bytes. Remaining assembly is
**98.151329 to 98.808138%** of instruction bytes, including the launcher and
explicit NOPs; accepted C contains zero handwritten inline instruction bytes.

At 2026-12-01T18:46:06+01:00, the dated-rate extrapolation is approximately
18.8 to 151.5 continuous days remaining, compared with the previous
18.5 to 151.5 days at 2026-12-01T18:27:39+01:00. Growth from 1,668 accepted
instruction bytes at `6698ad4` (2026-12-01T11:06:55+01:00) to
16,792 gives 0.549 bytes/second. The latest 384 bytes since `88b39fc`
(2026-12-01T17:50:53+01:00) give 0.116 bytes/second.
The conservative rate is the slower of that interval and the earlier 140
bytes in 1,316 seconds: 0.106 bytes/second. The low estimate uses known
assembly and the broad rate; the high includes unclassified bytes and the
conservative rate. Elapsed failed FLI research and tool recovery remain in
the timing; unaccepted probes earn no C bytes. This remains an extrapolation,
not a completion guarantee for the unresolved engine/compiler cases.


The complete 153-byte buffered character writer now qualifies as C in all four
game images. The source preserves the full-int newline test, byte truncation,
text CRLF insertion, buffer allocation, cursor/count updates, capacity checks,
flush flags, error ordering and zero-extended successful result. Its shared
failure label sits in the first flush branch so compiler-generated branches
retain the original layout. The entry keeps the canonical lot7p_write_text_byte
symbol; the two existing C callers now declare its compatible struct stream
pointer parameter. All three helper clobber contracts match the assembly.
Independent review accepted the C semantics, pointer accesses and register ABI.

The OMF body has four relative operands at 11, 44, 94 and 138: errno, allocate,
flush and flush. The extractor pins the complete template, three distinct
external identities and the repeated flush, exact fixups, code attributes 0x29,
four empty auxiliary segments with attributes 0xa9 and empty overlays. Review
found that an otherwise ignored WKEXT comment could add a flush-to-errno
fallback while leaving fixups unchanged. The final new path accepts only the
five actual compiler COMENT payloads in their observed order. Five synthetic
parser fixtures mutate every instruction/addend and fixup byte, repeated call
identities, segment attributes/overlays, public/external records, weak/lazy
externals, and missing/duplicate/reordered/changed comments. Review accepted
the correction. These fixtures test record rejection, not emulated gameplay.

The NASM-enabled suite passes 199 tests with one optional C integration skip.
Fresh compilation and all 270 reference qualifications pass under the final
binder, including all four complete writer spans, their four exact destinations
and zero intersecting LE writes. Both changed caller declarations still emit
their previously accepted code. A fresh minimal current-source C build without
originals, verifier or LE parser matches all five complete pinned hashes.
All 70 C/header/object snapshots and isolated source hashes/membership match.
The fresh NASM-listing audit checks every placed byte across all 2,658 used
assembly invocations. Evidence is under ignored
`work/character-writer-probe4/`, `work/character-writer-accepted-qualification/`,
`work/character-writer-accepted-build/`, `work/character-writer-accepted-isolated/`,
`work/character-writer-accepted-isolation.json`, `work/character-writer-tests.log`,
and `work/character-writer-accepted-instruction-audit/`. Earlier failed probes
and the superseded qualification remain separate research evidence. DOSBox was
used only for serialized windowless compiler jobs; no gameplay smoke was run.

Sixty-two complete routine entries and eight data entries now contribute
17,404 C instruction bytes and 27,176 C data bytes: 44,580 bytes, or 3.104318%
of combined complete-file sizes. Campaigns use 4,370 C instruction bytes each;
prologues use 4,332 each. The audit identifies 890,924 remaining assembly
instruction bytes and 500,560 unclassified bytes. Assembly is
**98.083952 to 98.764700%** of instruction bytes, including the launcher,
explicit NOPs and zero handwritten inline instruction bytes in accepted C.

At 2026-12-01T19:01:16+01:00, the dated-rate extrapolation gives approximately
18.7 to 151.4 continuous days remaining, versus 18.8 to 151.5 days at
2026-12-01T18:46:06+01:00. Growth from 1,668 instruction bytes at `6698ad4`
(2026-12-01T11:06:55+01:00) to 17,404 gives 0.553 bytes/second.
The latest 612 accepted bytes since `19cc54b`
(2026-12-01T18:46:24+01:00) give 0.686 bytes/second. The slower
of that interval and the real 140-byte/1,316-second `8f2be69` to `35806f2`
interval is 0.106 bytes/second. The lower estimate uses known assembly
and the broad rate; the upper includes unclassified bytes and the conservative
rate. Failed probes, integration corrections and verification time remain in
the elapsed timing. This is an extrapolation, not a completion guarantee.


The complete output specifier parser now qualifies as 250 C-generated bytes
in each game image. It preserves flag parsing, decimal width/precision wrapping,
negative star widths including INT_MIN, negative precision, and all modifier
cases. Original decimal expression grouping and modifier block order, followed
by an explicit next pointer in the final modifier case, recover the full code.
The shared fmtstate.h prefix keeps stream0, width4, precision8, count16, flags20,
conversion21, padding22 and prefix[0]23. The existing output callback now uses
that same declaration and retains its complete 17-byte code. Assembly owns the
larger formatter workspace. No handwritten instructions or new profile is used.

Independent review required evidence for advancing across variadic slots.
The exact pinned Watcom 9.01 media yielded original 01/H.WPK, SHA-256
c377dc0a0cf7af325c108eadfacbad3172c53d0d6f6b6a98f12f91c02231f839, and STDARG.H, SHA-256
d03e0f40e4f50de0b7aedc452410f68719bef4f09c6bfc900f7543ba36792229. Media SHA-256 is
9fb9ab0a405859ad0ac59fc54b15f673155472a09e198101dd341c4bd9489630.
Its non-huge va_list is one char-pointer slot; va_arg advances by rounded type
size and reads the preceding typed slot. For four-byte int, the candidate is
equivalent to that vendor operation for valid promoted-int star arguments.
Review checked all recovered hashes and accepted this implementation contract.
The original header remains ignored; no vendor header is redistributed. Recovery
recipe, batch, logs and provenance are in work/recover-901-stdarg.py and
work/901-stdarg-research/. The owned extraction emulator exited before compilation.

The single relative flags call is at 16 in a 171/79 split OMF body. The binder
pins the entire template, split positions, external/fixup context, attributes,
empty overlays and observed comments. Moving the fixup into the second record
is rejected. The adjacent frame-less 70-byte flag parser jumps into parser
byte 249, a shared RET which returns to the parser's own call site. The parser's
normal epilogue then pops ESI/ECX and returns to its caller. A four-edition NASM
fixture verifies adjacency, call250, branch-1 and both frame/tail byte patterns.
Independent ABI and verifier review accepted these contracts.

All 274 fresh reference qualifications pass, including four complete parser
spans, exact flag destinations and zero intersecting LE writes. The NASM-enabled
suite passes 203 tests with one optional C integration skip. A separate fresh
minimal current-source C build without originals, verifier or LE parser matches
all five complete pinned hashes. All 71 C/header/object snapshots and isolated
source membership/hashes match. The fresh listing audit checks every placed
byte across all 2,658 used assembly invocations. Evidence is under ignored
work/output-specifier-probe3/, work/output-specifier-accepted-qualification/,
work/output-specifier-accepted-build/, work/output-specifier-accepted-isolated/,
work/output-specifier-accepted-isolation.json, work/output-specifier-tests.log,
and work/output-specifier-accepted-instruction-audit/. DOSBox was used only for
serialized windowless tool jobs; no gameplay smoke was run.

Sixty-three routine entries and eight data entries now contribute 18,404 C
instruction bytes and 27,176 C data bytes, or 45,580 bytes total (3.173953%
of complete file sizes). Campaigns use 4,620 C instruction bytes each and
prologues 4,582. The audit identifies 889,924 assembly instruction bytes and
500,560 unclassified bytes. Remaining assembly is **97.973860 to
98.693722%** of instruction bytes, including the launcher and explicit
NOPs. Accepted C contains zero handwritten inline instruction bytes.

At 2026-12-01T19:16:29+01:00, dated-rate extrapolation gives approximately
18.1 to 151.3 continuous days remaining, versus 18.7 to 151.4 days at
2026-12-01T19:01:16+01:00. Growth from 1,668 bytes at `6698ad4`
(2026-12-01T11:06:55+01:00) to 18,404 gives 0.570 bytes/second.
The latest 1,000 bytes since `e67bc09` (2026-12-01T19:01:48+01:00) give
1.135 bytes/second. The slower of that interval and the real
140-byte/1,316-second `8f2be69` to `35806f2` interval is 0.106 bytes/second.
The lower estimate uses known assembly and the broad rate; the upper includes
unclassified bytes and the conservative rate. Failed probes, header recovery
and full verification remain in elapsed timing. This remains an extrapolation.


The complete 24-byte formatter uppercase helper now qualifies as C. It loops
over writable NUL-terminated text, zero-extends each byte into the existing
long-argument ASCII converter, stores the low result byte, and advances to the
terminator. The callee modifies only EAX; the helper preserves EDX. Both the
uppercase-X and uppercase-P paths overwrite EAX before use, so its void C
interface preserves the actual caller contract. The first clean compiler
candidate matches all 24 bytes; no handwritten instructions were supplied.

The new relative-call form at 13 remains separate from the earlier mixed mode
helper at the same site. It pins one external, exact TARGET-frame fixup and
zero addend, full code, attributes/empty overlays, ordered comments, and the
actual four-segment module with DGROUP(2,3,4). Real qualification rejected the
initial five-segment fixture assumption. The final path requires exactly the
three empty auxiliary segments and rejects a fifth BSS segment, whether inside
or outside DGROUP. Six synthetic parser fixtures cover code/fixup bytes,
complete length, declaration and binding changes, segment attributes/overlays,
extra BSS, unobserved comments and weak/lazy directives. Independent review
accepted the corrected source, caller contract and object form.

All 278 fresh reference qualifications pass, including four complete uppercase
spans, exact converter destinations and zero intersecting LE writes. The final
NASM-enabled suite passes 209 tests with one optional C integration skip.
A separate fresh minimal current-source C build without originals, verifier or
LE parser matches all five complete pinned hashes. All 72 C/header/object
snapshots and isolated source membership/hashes match. The fresh listing audit
checks every placed byte across all 2,658 used assembly invocations. Evidence
is under ignored work/format-uppercase-probe2/,
work/format-uppercase-final-qualification/, work/format-uppercase-final-build/,
work/format-uppercase-final-isolated/, work/format-uppercase-final-isolation.json,
work/format-uppercase-final-tests.log and
work/format-uppercase-final-instruction-audit/.

The separate 102-byte hexadecimal padding helper still uses assembly. Four
bounded probes emitted 94, 99, 98 and 104 bytes. A conservative converter ESI
clobber recovers its exact first 38 bytes, including PUSH parameter homes and
the original ES-preserving strlen intrinsic, but the loop's allocation differs.
Probe addresses use integer endpoints to avoid a C pointer before the buffer
when the field is exactly full. No hexadecimal candidate is registered or
counted as C. Its current blocker and next backedge-lifetime hypothesis are
recorded in C-RESTORATION-ATTEMPTS.md. DOSBox was used only for serialized
windowless tool jobs; no gameplay smoke was run.

Sixty-four routine entries and eight data entries contribute 18,500 C instruction
bytes and 27,176 C data bytes: 45,676 bytes total, or 3.180638% of combined
complete-file sizes. Campaigns use 4,644 C instruction bytes each, prologues
4,606 each. The audit identifies 889,828 assembly instruction bytes and 500,560
unclassified bytes. Remaining assembly is **97.963291 to
98.686908%** of instruction bytes, including the launcher and explicit
NOPs. Accepted C contains zero handwritten inline instruction bytes.

At 2026-12-01T19:34:44+01:00, dated-rate extrapolation gives approximately
18.6 to 179.4 continuous days remaining, versus 18.1 to 151.3 days at
2026-12-01T19:16:29+01:00. Growth from 1,668 bytes at `6698ad4`
(2026-12-01T11:06:55+01:00) to 18,500 gives 0.552 bytes/second.
The latest 96 bytes since `467ef24` (2026-12-01T19:16:54+01:00) give
0.090 bytes/second. The conservative rate is the slower of that interval
and the real 140-byte/1,316-second `8f2be69` to `35806f2` interval:
0.090 bytes/second. The lower estimate uses known assembly and the broad
rate; the upper includes unclassified bytes and the conservative rate. The
unsuccessful hexadecimal work, metadata correction and complete verification
remain in elapsed timing; no unaccepted bytes improve the estimate.


The complete 102-byte hexadecimal pointer-field formatter now qualifies as C.
Source uses integer subscripts with counters bounded by the actual selector
and offset callers. Width 4 receives a masked 16-bit selector; width 8 receives
an arbitrary 32-bit offset. Zero produces one digit and the maxima produce
4 or 8, so all copy/padding subscripts are valid and the final NUL fits. The
remaining -1 index is tested only as an integer, avoiding a pointer before the
buffer. Both actual callers overwrite EAX before use, matching the void entry.
The signed conversion API accepts the same unsigned bit-pattern type and, for
base 16, forwards it unchanged to the accepted unsigned converter without a sign.

A separate pinned watcom-9.01-loops profile adds only -ol to the regular 486
runtime flags. Existing profiles are unchanged and the same two tool hashes
are verified before staging. Profile tests cover isolated flag choice, changed
frontend/code-generator rejection and missing-profile preflight. The probe CLI
and isolated C integration test recognize the new profile. The owned compiler
jobs run serially with dummy SDL drivers and no window; no gameplay smoke ran.
The compiler's strlen intrinsic emits the original ES save/restore. A sound
conservative ESI clobber at conversion retains the PUSH parameter homes.
Loop optimization, a nonzero digit guard and explicit C block order then emit
the entire matching routine without handwritten instructions or register identities.
Independent review accepted the bounds, signature, clobber and profile contracts.

Research recovered the pinned 9.01 media's CLIB3R.DOS into CLIB3R.LIB (SHA-256
ecd2de252a68b2504fe89f97085dc6bce6f6a2cf62435ebdb9b6d325762b58a0). Its catalogued __prtf member
is 2,451 bytes, SHA-256
2e705212e1ff2dbd2d0f5eb0c02dd839d860b1ee18458cdc56b1f7ecb1717948.
This identifies the runtime family, not an exact match for Lot7P's whole formatter
module. Recovery, library index and member evidence remain ignored under
work/901-runtime-source-research/, work/recover-901-runtime-source.py and
work/901-runtime-library-index.py. The later primary
[Open Watcom fmt4hex implementation](https://github.com/open-watcom/open-watcom-v2/blob/b97dd4e41d5565caf7a114202961235caa070836/bld/clib/streamio/c/prtf.c)
corroborated the integer-index algorithm. Its separate-buffer implementation
is a reference; this in-place C body was reconstructed against Lot7P's bytes.
No recovered library object or vendor source is a production dependency.

Full qualification caught and rejected an initially incorrect direct-unsigned
call declaration. All four original destinations instead select the signed
wrapper; the final C declaration and binding use that exact entry. The strict
relative form at 17 pins the complete zero-addend template, five segments,
attributes/empty overlays, one external and fixup, and ordered compiler comments.
Five object fixtures and a profile test add six regression cases. The final
NASM-enabled suite passes 215 tests with one optional C integration skip.

All 282 fresh reference qualifications pass, including the four complete
hexadecimal spans, exact signed converter destinations and zero intersecting LE
writes. A fresh minimal current-source C build without originals, verifier or
LE parser matches all five complete pinned hashes. All 73 C/header/object
snapshots and isolated source membership/hashes match. The enhanced listing
audit also checks each selected flag tuple, tool identity evidence and every
staged compiler binary, then every placed byte across 2,658 assembly invocations.
Evidence is under ignored work/hex-padding-signed-probe/,
work/hex-field-accepted-qualification/, work/hex-field-accepted-build/,
work/hex-field-accepted-isolated/, work/hex-field-accepted-isolation.json,
work/hex-field-accepted-tests.log and work/hex-field-accepted-instruction-audit/.
The old unresolved hexadecimal blocker is removed; failed probes remain separate.

Sixty-five routine entries and eight data entries contribute 18,908 C instruction
bytes and 27,176 C data bytes: 46,084 bytes total (3.209049% of complete file
sizes). Campaigns use 4,746 C instruction bytes each; prologues use 4,708.
The audit identifies 889,420 assembly instruction bytes and 500,560 unclassified
bytes. Remaining assembly is **97.918373 to 98.657949%** of instruction bytes,
including the launcher and explicit NOPs. Accepted C has zero handwritten inline
instruction bytes, including this intrinsic-generated routine.

At 2026-12-01T20:04:52+01:00, dated-rate extrapolation gives approximately
19.3 to 151.2 continuous days remaining, versus 18.6 to 179.4 days at
2026-12-01T19:34:44+01:00. Growth from 1,668 bytes at `6698ad4`
(2026-12-01T11:06:55+01:00) to 18,908 gives 0.534 bytes/second.
The latest 408 bytes since `d64527e` (2026-12-01T19:35:09+01:00) give
0.229 bytes/second. The conservative rate is the slower of that interval
and the real 140-byte/1,316-second `8f2be69` to `35806f2` interval:
0.106 bytes/second. Known assembly and the broad rate give the lower estimate;
unclassified bytes plus the conservative rate give the upper estimate. Research,
failed probes, target correction and complete verification remain in elapsed
work. This is an extrapolation, not a completion guarantee.


The complete 205-byte signed 16.16 formatter now qualifies as C under the
regular Watcom 9.01 486 profile. Unsigned magnitude arithmetic handles INT_MIN;
a four-byte union and character representation reads preserve the original
little-endian word/digit operations. The fractional multiply is at most 655350.
The sole caller supplies 40 scratch bytes, sufficient for all input values at
precision 0 through 32 (default four), including sign, point, carry and NUL.
The original capacity precondition remains explicit. Rounding skips the point,
respects the sign boundary and inserts a leading digit for all-nine carry.
Empty register contracts reproduce scheduling without handwritten instructions.
Independent review accepted the C/ABI and strict object binding.

All 286 fresh reference qualifications pass, including four complete 205-byte
spans, signed converter targets at relative operand 55 and zero intersecting LE
writes. The two observed code records are exactly 172 and 33 bytes. Five new
object-fixture tests reject template, fixup, split, segment and comment mutations.
The NASM-enabled suite passes 220 tests with one optional C integration skip;
a separate fresh minimal current-source C build without originals, verifier or
LE parser matches all five pinned whole-image hashes. All 74 C/header/object
snapshots and isolated source membership/hashes match. The fresh listing audit
checks compiler flags, identities and staged tools, then every placed byte.
Evidence: work/fixed-point-final-qualification/, work/fixed-point-final-build/,
work/fixed-point-final-isolated/, work/fixed-point-final-isolation.json,
work/fixed-point-final-tests.log and work/fixed-point-final-instruction-audit/.

Sixty-six routines and eight data entries contribute 19,728 C instruction bytes
and 27,176 C data bytes: 46,904 total (3.266150% of complete file sizes).
Campaigns use 4,951 C instruction bytes each; prologues use 4,913. The audit
identifies 888,600 assembly instruction bytes and 500,560 unclassified bytes.
Remaining assembly is **97.828097 to 98.599747%** of instruction bytes,
including launcher and explicit NOPs. Accepted C has zero handwritten inline
instruction bytes.

At 2026-12-01T20:26:53+01:00, dated-rate extrapolation gives approximately
19.1 to 151.1 continuous days remaining, versus 19.3 to 151.2 days at
2026-12-01T20:04:52+01:00. Growth from 1,668 bytes at 6698ad4
(2026-12-01T11:06:55+01:00) to 19,728 gives 0.538 bytes/second.
The latest 820 bytes since 5a04f3b (2026-12-01T20:05:54+01:00) give
0.651 bytes/second. The conservative rate is the slower of that interval
and the real 140-byte/1,316-second 8f2be69 to 35806f2 interval:
0.106 bytes/second. Known assembly and the broad rate give the lower estimate;
unclassified bytes plus the conservative rate give the upper estimate. Research,
failed probes and complete verification remain in elapsed work. This is an
extrapolation, not a completion guarantee.


A bounded runtime/audio research checkpoint leaves accepted C coverage unchanged:
19,728 instruction bytes, 27,176 data bytes, and remaining assembly including
inline at 97.828097 to 98.599747 percent. All sixteen complete canonical spans
for list removal, packet checksum, exponent formatting and the fade predicate
were reassembled against the four pinned references. Unlink/exponent have zero
intersecting LE writes; checksum/fade each have one exact recorded LE tuple per
edition. Evidence is in work/runtime-next-evidence/REFERENCES.JSON. Clean compiler
objects that do not match remain diagnostics and do not earn C attribution.

Duke 3D's preserved Apogee LL_RemoveNode is now a concrete semantic reference:
[LL_MAN.C, pinned revision](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/ll_man.c).
Its full notice, source and provenance are retained only in ignored scratch.
The nested offset operations match the list behavior, while tested 9.01 and
9.5b outputs differ from Lot7P. The 9.5b trial recovers an ESP frame, so the
next audio investigation is original compiler/options, not assumed ABI reuse.
The current GCC port makefile is not evidence for the historical DOS compiler.
Four concise unresolved notes record the candidates and falsified hypotheses.

Independent review of the exponent caller establishes three requested digits,
remaining capacity 39 minus prior mantissa length, nonpositive capacity with
no writes, and a conservative finite decimal exponent magnitude at most 330.
Infinity/NaN bypass the path. The separately sequenced volatile capacity copy
recovers the original 162-byte layout and prologue; digit-count register choice
still differs. A subsequent ECX identity did not resolve it. The original driver
owns termination and its valid scratch-capacity precondition remains required.

At 2026-12-01T20:48:01+01:00, extrapolation is 19.9 to 151.1 continuous days,
versus 19.1 to 151.1 at 2026-12-01T20:26:53+01:00. Accepted C did not grow in this
research interval. The broad rate is 0.518 bytes/second from 1,668 at
6698ad4 (2026-12-01T11:06:55+01:00); the recent rate includes the last accepted
820 bytes and all elapsed work since 5a04f3b (2026-12-01T20:05:54+01:00):
0.324 bytes/second. The conservative rate remains the slower of that and
140/1,316 seconds: 0.106 bytes/second. The estimates use 888,600 known ASM
bytes and, for the upper bound, another 500,560 unclassified bytes. They include
failed probes and research time and remain extrapolations rather than deadlines.


The complete 162-byte decimal exponent formatter now qualifies as C under the
existing Watcom 9.01 386 runtime profile. Its sole caller requests three digits
and supplies capacity 39 minus prior mantissa length. Infinity/NaN bypass the
scientific path. The binary exponent field, decimal-power adjustment and scale
subtraction bound the finite decimal exponent magnitude conservatively to 330.
Negation and signed divisions are defined. Capacity below four returns four
with no write; otherwise sign plus three digits are written. The driver owns
NUL termination and valid mantissa/scratch capacity. Default and smaller explicit
width branches also preserve their original behavior.

A distinct volatile capacity copy recovers the original stack slots. Empty
same-width register identities emit no instructions. Testing sign from the
original signed argument while keeping magnitude in EDI removes extra moves.
The integrated namespaced source and width assertion re-probe exactly, with
unchanged object hash. Independent review accepts semantics, caller bounds,
ABI and all 162 bytes.

Preserved Watcom 9.01 MATH3R.WPK was recovered from the already pinned media:
member SHA-256 d0a9b019809b34ded8228363c738333b28c37f4420c4749c9a03fe09d9a3fd1e.
MATH3R.LIB SHA-256: e3cae45c2201ec1f094460dfe4917bb209e37bbec4f1472380711fa57b2268a3.
The 1,269-byte FTOS module SHA-256: 7e65d4bfb2a005cf1fb1d0f3e733ecd32800c8410638cbf9a00b17e5e5c9fc24.
Its exponent algorithm corresponds, but its bytes differ; neither recovered
objects nor copied vendor source enter production. Evidence and provenance:
work/901-math-runtime-research/, work/recover-901-math-runtime.py and
work/901-math-library-index.py. The library confirms the routine family without
establishing an exact compiler match.

All 290 fresh reference qualifications pass, including four complete exponent
spans and zero intersecting LE writes. All 75 C/header/object snapshots and
isolated source membership/hashes match. A fresh minimal current-source C build
without originals, verifier or LE parser matches all five pinned executable
hashes. The NASM-enabled suite runs 220 tests with one optional C-mode skip;
the separate C production build supplies that mode's acceptance. The fresh
audit checks source/header/object, flags, tool identities and staged tool bytes,
then all placed NASM bytes. Evidence: work/exponent-final-qualification/,
work/exponent-final-build/, work/exponent-final-isolated/,
work/exponent-final-isolation.json, work/exponent-final-tests.log and
work/exponent-final-instruction-audit/. The unresolved exponent blocker is
removed; other candidates remain unaccepted.

Sixty-seven routines and eight data entries contribute 20,376 C instruction bytes
and 27,176 C data bytes: 47,552 total (3.311273% of complete file sizes).
Campaigns use 5,113 C instruction bytes each; prologues use 5,075. The audit
identifies 887,952 assembly instruction bytes and 500,560 unclassified bytes.
Remaining assembly is **97.756757 to 98.553753%** of instruction bytes,
including launcher and explicit NOPs. Accepted C has zero handwritten inline
instruction bytes. This routine contributes 648 bytes across editions.

At 2026-12-01T21:03:26+01:00, dated-rate extrapolation gives approximately
19.7 to 151.1 continuous days, versus 19.9 to 151.1 at
2026-12-01T20:48:01+01:00. Growth from 1,668 bytes at 6698ad4
(2026-12-01T11:06:55+01:00) to 20,376 gives 0.523 bytes/second.
The latest 648 bytes since 20f4f81 (2026-12-01T20:27:14+01:00) give
0.298 bytes/second, including the research-only checkpoint. The conservative
rate is the slower of that and the real 140-byte/1,316-second 8f2be69 to 35806f2
interval: 0.106 bytes/second. Known assembly and broad rate give the lower
estimate; unclassified bytes plus conservative rate give the upper estimate.
Failed probes, research and complete verification remain in elapsed work.
This is an extrapolation, not a completion guarantee.


The complete 16-byte music fade predicate now qualifies as C with the existing
pinned Watcom 9.5b time profile and DOS/4GW. This is that profile's first
production replacement, so full C builds/qualification require --wcc386-95b.
No profile flags changed. The C source compares a four-byte opaque task pointer
against null; the producer stores the full CREATE_TASK result and the cancel
and tick paths clear the dword. There are no handwritten instructions.

The absolute operand at two has one original DATA object-2 relocation with a
16-bit target record and a four-byte source write. The new extractor pins all
27 observed OMF records, including FLAT group ordinal 2 and external ordinal 1,
all five segment attributes and every opcode. Only source-time bytes may vary.
An independent complete cancel-writer check identifies offsets 7244, 7144,
15612 and 15844, pins its call and both read/write LE tuples, and checks pointer
alignment, extent and initial zero state. Eight mutation tests cover records,
opcodes, binding, frame, duplicates, boundary intersections and anchor metadata.
Independent review accepts the C/ABI and verifier, including changing the
external frame from FLAT to DGROUP as a rejected counterexample.

All 294 fresh reference qualifications and 76 source/header/object snapshots
pass. The minimal source-only C build without originals/verifier/LE parser
matches all five pinned complete hashes. The NASM-enabled suite runs 228 tests
with one optional C integration skip; the separate fresh C production build
provides that acceptance. The instruction audit verifies all profile flags,
tool hashes/staged bytes, compiled inputs/objects and placed source bytes.
Evidence: work/fade-final-qualification/, work/fade-final-build/,
work/fade-final-isolated/, work/fade-final-isolation.json,
work/fade-final-tests.log and work/fade-final-instruction-audit/.
The fade blocker is removed. Combined-mantissa probes demonstrate automatic
shared-return emission but do not match; their bounded findings remain separate.

Sixty-eight routines and eight data entries contribute 20,440 C instruction
bytes and 27,176 C data bytes: 47,616 total (3.315730% of complete file sizes).
Campaigns use 5,129 instruction bytes each; prologues use 5,091. Remaining known
assembly is 887,888 bytes with 500,560 bytes unclassified as code/data/padding.
The remaining assembly interval, including launcher and explicit NOPs, is
**97.749712 to 98.549210%** of instruction bytes.
Accepted C contains zero handwritten inline instruction bytes.

At 2026-12-01T21:18:37+01:00, dated-rate extrapolation gives 20.1 to 224.5
continuous days, versus 19.7 to 151.1 at 2026-12-01T21:03:26+01:00. The broad
rate from 1,668 bytes at 6698ad4 (2026-12-01T11:06:55+01:00) to 20,440 is
0.511 bytes/second. The latest 64 bytes since e895219
(2026-12-01T21:03:43+01:00) give 0.072 bytes/second, including mantissa
research, verifier work and full checks. The conservative rate is the slower
of that and 140/1,316 seconds: 0.072 bytes/second. Known ASM plus broad rate
give the lower estimate; unknown bytes plus conservative rate give the upper.
This is a dated extrapolation, not a completion guarantee.


The complete 30-byte music fade cancellation now qualifies as C under the
existing pinned 9.5b time profile. Independent IRQ review required one explicit
volatile snapshot. Both C translation units now declare the shared pointer
with matching volatile qualification; predicate requalification retains all
16 bytes. Cancellation tests and passes the saved handle, clears the live slot
after removal, and relies only on independently checked preserved registers.
The assembly remover compares handles rather than dereferencing the saved one.
Empty same-width register contracts and a true-branch EAX clobber preserve
the original load, branch, argument and null-value preparation order. They emit
no handwritten instructions. The final production source re-probes exactly.

The new mixed form pins the complete 27-record module, all five segments and
external ordering. Absolute operands 4/23 use external ordinal 1; relative
operand 17 uses ordinal 2. An independent complete tick callback identifies
the pointer, checking all 104 bytes, nine DATA LE records and three calls.
Target offsets are derived from the existing mapping/field rules, with initial
pointer zero state, alignment, extent and partly overlapping writes checked.
The cancellation's task-removal destination is independently resolved by name.
Eight new mutation tests cover fixed record bytes, missing/duplicate/reordered
records, repeated identities, every tick byte, calls, DATA targets/widths and
boundary intersections. Independent review accepts the final C/ABI and verifier.

All 298 reference qualifications and 77 C/header/object snapshots pass. A fresh
minimal current-source C build without originals, verifier or LE parser matches
all five pinned complete hashes. The NASM-enabled suite runs 236 tests with one
optional C integration skip; the separate C-mode whole-image build supplies
that acceptance. The fresh audit verifies selected flags, tool identities and
staged tool bytes, source/header/object snapshots and all placed source bytes.
Evidence: work/cancel-final-qualification/, work/cancel-final-build/,
work/cancel-final-isolated/, work/cancel-final-isolation.json,
work/cancel-final-tests.log and work/cancel-final-instruction-audit/.
The 101-byte tick C diagnostic is separate and remains unqualified.

Sixty-nine routines and eight data entries contribute 20,560 C instruction bytes
and 27,176 C data bytes, or 47,736 total (3.324086% of complete file sizes).
Campaigns use 5,159 instruction bytes each; prologues use 5,121. Known remaining
ASM is 887,768 bytes, with 500,560 bytes unclassified as code/data/padding.
Remaining assembly, including launcher and explicit NOPs, is
**97.736500 to 98.540693%** of instruction bytes.
Accepted C has zero handwritten inline instruction bytes.

At 2026-12-01T21:38:25+01:00, extrapolation is 20.6 to 154.9 continuous days,
versus 20.1 to 224.5 at 2026-12-01T21:18:37+01:00. The broad rate from 1,668
bytes at 6698ad4 (2026-12-01T11:06:55+01:00) to 20,560 is 0.499 bytes/second.
The latest 120 bytes since 9dee20e (2026-12-01T21:19:08+01:00) give
0.104 bytes/second, including IRQ-source correction and all checks.
The conservative rate is the slower of that and 140/1,316 seconds:
0.104 bytes/second. Known ASM with broad rate gives the lower estimate;
unclassified bytes with conservative rate give the upper. Research, failed
probes and complete verification remain in elapsed work. This is an estimate,
not a completion guarantee.


The complete 104-byte IRQ fade tick callback now qualifies as C, including its
three original compiler alignment bytes. A separate pinned watcom-9.5b-386
profile changes only CPU selection to -3r and shares the verified 9.5b tools.
The regular profile stays unchanged. Volatile field accesses and local snapshots
follow the original order; unsigned 32-bit add/decrement and logical shift
preserve wrapping. The shifted value is at most 0x1ffffff and fits the setter's
32-bit int. Independent review traced setter/remover preservation of the live
registers and accepted the final source and ABI.

The full compiler object contains 107 code bytes. The callback occupies 0..103;
a clearly named zero-returning alignment companion at 104 contains 31 C0 C3.
An empty companion had aliased an existing return, so it did not supply the
alignment context. The final companion is never placed or counted. The strict
extractor checks all 27 records, complete CODE, two exact public offsets, eight
externals and twelve FLAT-frame fixups before returning the complete callback.
No relocation into the companion, altered companion body or extra linker work
is accepted. Independent review confirmed the raw module and challenged a
setter-to-remover external-ordinal mutation, which is rejected.

Every state target is resolved through the complete 200-byte producer: all
eleven DATA/CODE LE tuples, four calls, original target widths and full normalized
opcode hash are checked. Altering both a fade-step operand and its LE tuple
still fails the fixed DATA-base-plus-delta rule. The task pointer also agrees
with the independent complete cancel writer. Eleven new module/producer/backend mutation
tests and a profile-isolation test cover the accepted forms.

Full qualification first rejected an incorrect public-wrapper setter binding.
The corrected backend symbol is tied to the entire public wrapper and its LE
record, its tail branch, and the fixed interior entry at container+0x488.
Three regression tests reject wrapper targets and changed branch/entry metadata.
The corrected source re-probes exactly and independent review confirms all four
backend targets and the EAX status-return contract.

All 302 fresh reference qualifications and 78 C/header/object snapshots pass.
A fresh minimal current-source C build without originals, verifier or LE parser
matches all five pinned complete hashes. The NASM-enabled suite runs 248 tests
with one optional C integration skip; the separate C-mode production build
provides that acceptance. The fresh audit checks all six profile flag tuples,
tool identities and staged bytes, compiled inputs/objects and placed source bytes.
Evidence: work/tick-accepted-qualification/, work/tick-accepted-build/,
work/tick-accepted-isolated/, work/tick-accepted-isolation.json,
work/tick-accepted-tests.log and work/tick-accepted-instruction-audit/.
The old tick alignment blocker is removed; the mantissa remains unresolved.

Seventy routine entries and eight data entries contribute 20,976 C instruction
bytes and 27,176 C data bytes: 48,152 total (3.353054% of complete file sizes).
Campaigns use 5,263 instruction bytes each; prologues use 5,225. Known remaining
ASM is 887,352 bytes, with 500,560 bytes unclassified as code/data/padding.
Remaining assembly including launcher and explicit NOPs is
**97.690702 to 98.511166%** of instruction bytes.
Accepted C has zero handwritten inline instruction bytes. Only the callback's
416 placed bytes across editions add attribution; its companion adds none.

At 2026-12-01T22:06:19+01:00, dated-rate extrapolation is 21.0 to 151.0
continuous days, versus 20.6 to 154.9 at 2026-12-01T21:38:25+01:00. The broad
rate from 1,668 bytes at 6698ad4 (2026-12-01T11:06:55+01:00) to 20,976 is
0.488 bytes/second. The latest 416 bytes since bfcb51f
(2026-12-01T21:38:48+01:00) give 0.252 bytes/second, including register,
CPU/alignment, context and verifier research plus full checks. The conservative
rate is the slower of that and 140/1,316 seconds: 0.106 bytes/second. Known
ASM with broad rate gives the lower estimate; unclassified bytes with conservative
rate give the upper. These include failed work and are estimates, not deadlines.


The complete 200-byte music fade starter now qualifies as C in all four editions.
Regular Watcom 9.5b CPU selection (-4r) naturally allocates the device snapshot
in EBP; the 386 profile spills it and does not match. An attempted explicit EBP
clobber produced compiler error E1122 and was rejected, never counted. The final
source has no EBP contract. An empty EBX contract with an ECX clobber preserves
the accumulator shift before ECX is cleared, without emitting instructions.
Two nested tests of one saved volatile pointer reproduce the adjacent JE pair.
Unsigned subtraction and shifting preserve 32-bit wrapping before the pinned
signed interpretation and division. The traced direct callers use duration
100/500/1000/2000, so the quotient used as divisor is positive. This caller scan
does not claim to exclude arbitrary computed calls. No new guard is introduced.
Independent review accepted the source, getter routes and register contracts.

The complete compiler object is pinned before any code is returned: 30 records,
151+49 CODE bytes, 9+4 external declarations, 10+5 FLAT fixups, and one exact
public at zero. External ordinal, frame, checksum, code, record-order, duplicate,
missing and additional record mutations are rejected. All fifteen external
operands retain their original positions; repeated task-pointer bindings must
identify the same symbol, definition and independent cancel writer.
The five state globals resolve through the entire independent tick callback,
including its exact LE tuples and calls. Their actual pinned locations lie in
BSS; the helper enforces virtual bounds and full anchor bytes. Device and error
fields use complete independent setter/reset wrappers. The getter call selects
backend container+0x4e4 rather than the public wrapper; the reset call is tied to
container+0x558. Independent verifier review challenged the tail pointer ordinal
and redirection of wrapper targets and accepted the frozen patch for all editions.

All 306 fresh reference qualification rows and 79 C/header/object snapshots match.
A fresh isolated current-source production build, without originals, verifier or
LE parser, matches all five complete pinned hashes. The full instruction audit
reassembles all manifest invocations and checks each accepted placement. C now
covers 71 complete routine registrations plus eight data registrations: 21,776
instruction bytes and 27,176 data bytes, 48,952 total (3.408762% of
1,436,064 complete-file bytes). Campaigns contain 5,463 C instruction bytes each;
prologues contain 5,425 each. Remaining known assembly is 886,552 instruction
bytes, with 500,560 unclassified bytes. Remaining assembly including inline is
bounded by 97.602628% to 98.454384%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compilation was windowless and synchronously reaped; gameplay
smoke tests were skipped as requested.

At 2026-12-01T22:35:41+01:00, the whole-goal estimate is 21.1 to 150.9 continuous
work days, compared with the prior 21.0 to 151.0 days at 2026-12-01T22:06:19+01:00.
The faster observed rate is (21,776 - 1,668) instruction bytes divided by elapsed
seconds since commit 6698ad4 at 2026-12-01T11:06:55+01:00: 0.486570 bytes/sec.
This checkpoint adds 800 placed instruction bytes since c21d925 at
2026-12-01T22:07:17+01:00, or 0.469484 bytes/sec. The conservative rate is
the smaller of that rate and the earlier 140-byte/1,316-second checkpoint rate,
0.106383 bytes/sec. Lower/upper estimates divide known assembly / known assembly
plus unclassified bytes by those observed rates. These are extrapolations, not
completion guarantees; hard compiler matches can change the rate substantially.


The corrected NASM-enabled regression suite passes 256 tests with one optional
C integration skip; the separately run isolated C-mode production gate covers
that build. The first suite caught a KeyError because the new music-global
dispatch read row['source'] for unrelated minimal fixtures. Using row.get fixes
that dispatch without weakening canonical starter checks. Acceptance was rerun
from fresh scratch after the correction.

A source comparison with Duke 3D's Apogee audio library corroborates the fade
semantics: MUSIC_FadeVolume divides milliseconds by 25, uses seven fractional
bits and schedules the task at 40 Hz. MUSIC_FadeRoutine, MUSIC_FadeActive and
MUSIC_StopFade also correspond to the recovered family. This is evidence of a
shared library lineage, not proof that the later source is identical: Duke adds
device-specific shortcuts and its field-store ordering differs. The reference
is icculus/duke3d at f5145b2a745853fede7635d1a1704e69578809ea,
[source/audiolib/music.c](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/music.c).
Its Apogee Software 1994-1995 copyright and GPL-2.0-or-later notice are preserved
with the research copy under ignored work/. Production qualification continues
to use Lot7P's pinned original spans and LE records.


Final corrected-input acceptance completed at 2026-12-01T22:41:30+01:00: all five
full hashes, 306 qualifications, 79 source/object snapshots, all 2,658 NASM
invocations and the 256-test suite (one optional C skip) pass. Updated elapsed
rates at this completion are 0.482496 broad and 0.389674 latest bytes/sec;
the conservative rate remains 0.106383. The whole-goal extrapolation at this
completion is 21.3 to 150.9 continuous days.


The complete 32-byte music volume setter and 16-byte getter now qualify as C.
Their first clean probes under regular Watcom 9.5b (-4r -mf -s -ot -or) matched
all normalized instructions. The setter clamps to 0..255 and retains the
observed EAX value when no device is installed, or returns backend EAX after
the tail transfer. The getter returns zero or the backend result. Empty callee
ABI declarations emit no handwritten instructions. Both wrappers read the
volatile device field exactly once. Independent review accepted return values,
register preservation, whole objects and independent target binding.

Each full object has 27 pinned records, five segments, two externals and two
FLAT-frame fixups. The only variable bytes are the four source timestamp bytes.
The strict extractor checks all code and record context, returning the complete
32/16-byte function. Mutation tests reject every other changed record byte,
missing/extra/duplicated records, truncation and checksum corruption. A reviewed
getter fixup mutation from backend ordinal 2 to device ordinal 1 also fails.
Each device target resolves through the opposite complete wrapper; a self-anchor
or wrong canonical symbol fails. Tail targets must agree with complete wrapper
bytes, call declarations and backend container+0x488 or +0x4e4. A public-wrapper
or other-interior target cannot substitute for the backend. Five new regression
tests cover the full objects and binding selection.

All 314 fresh qualification rows and 81 C/header/object snapshots pass. The
fresh isolated current-source C production build without originals, verifier or
LE parser matches all five pinned full hashes. The NASM-enabled suite runs 261
tests with one optional C integration skip, covered separately by that C build.
The full audit reassembles 2,658 manifest invocations and verifies all placements.
Production now contains 73 complete C routine registrations and eight C data
registrations, with 21,968 instruction bytes plus 27,176 data bytes: 49,144 total
(3.422132% of 1,436,064 complete-file bytes). Campaigns have 5,511 C
instruction bytes each; prologues have 5,473 each. Known remaining ASM is 886,360
instruction bytes, with 500,560 bytes still unclassified as code/data/padding.
Remaining assembly including inline and the launcher is bounded by
97.581490% to 98.440756%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compiles ran windowlessly and were synchronously reaped before
the next launch. Gameplay smoke tests were skipped as requested.

At 2026-12-01T22:49:38+01:00, the whole-goal estimate is 21.3 to 150.9 continuous
work days, versus 21.3 to 150.9 at the previous acceptance time
2026-12-01T22:41:30+01:00. The broad measured rate is (21,968 - 1,668) bytes over
elapsed seconds since 6698ad4 at 2026-12-01T11:06:55+01:00, 0.481465 bytes/sec.
The latest 192 placed instruction bytes since 56c6bda at 2026-12-01T22:41:44+01:00
give 0.405063 bytes/sec. The conservative rate is the smaller of that and
140/1,316 seconds, 0.106383 bytes/sec. Dividing known ASM by the broad rate and
known ASM plus unclassified bytes by the conservative rate yields the bounds.
These remain extrapolations; compiler and verification work affect the rate.


The complete 20-byte music reset routine is now restored in C. The initial
regular-9.5b probe hoisted the EDX zero before the service call and aligned its
next public to 32, so it did not qualify. The final clean 9.5b-386 source uses
empty EDX/EAX identities and a conservative backend EAX/EDX clobber contract.
This recovers call-before-clear ordering, EAX zero before the volatile store,
caller EDX preservation and the original two alignment bytes. Independent
review accepted the source and actual backend routes.

A named return-zero companion supplies compiler context at offset 20. The strict
extractor validates all 23 code bytes, 27 records, five segments, two externals,
two FLAT-frame fixups and both exact publics before returning the full 20-byte
reset. The companion's three bytes are unplaced and earn no attribution. Record,
code, external ordinal, public-offset, frame and companion mutations fail; the
reviewed change of the companion public from 20 to 18 is rejected. The shared
error slot resolves through the complete independent fade starter, including
its full normalized template, eleven LE tuples, four calls and cancel-pointer
cross-check. The service call is tied to the complete reset reference wrapper
and fixed backend interior+0x558. Self error anchors, wrong symbols and wrong
relative targets fail. Six new tests cover these boundaries and return modes.

The task creator remains assembly after two clean bounded probes: 106 bytes
under 9.01 small-model flags and 105 under regular 9.5b flat flags versus the
original 107. The current mismatch and next evidence requirement are retained
in C-RESTORATION-ATTEMPTS.md; neither candidate earns C attribution.

All 318 fresh qualification rows and 82 C/header/object snapshots pass. A fresh
isolated source-only C build, without originals, verifier or LE parser, matches
all five pinned complete hashes. The NASM-enabled suite runs 267 tests with one
optional C integration skip, covered by the separate C production build. The
full instruction audit reassembles 2,658 manifest invocations and checks every
placement. Production now has 74 complete C routine registrations and eight C
data registrations, 22,048 instruction bytes plus 27,176 data bytes: 49,224 total
(3.427702% of 1,436,064 complete-file bytes). Campaigns contain 5,531
C instruction bytes each, prologues 5,493 each. Known remaining ASM is 886,288
instruction bytes with 500,552 bytes still unclassified as code/data/padding.
The eight original DB-spelled alignment bytes were previously unclassified;
they are now verified compiler instruction bytes. Thus known ASM falls by 72
and unclassified bytes by eight while C instructions rise by 80.
Remaining assembly including inline and launcher is bounded by
97.572704% to 98.435078%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compilation ran windowlessly, with each owned process reaped
before launching the next. Gameplay smoke tests were skipped as requested.

At 2026-12-01T23:03:44+01:00, whole-goal extrapolation is 21.6 to 166.7 continuous
work days, versus 21.3 to 150.9 at 2026-12-01T22:49:38+01:00. The broad rate is
(22,048 - 1,668) placed instruction bytes divided by elapsed seconds since
6698ad4 at 2026-12-01T11:06:55+01:00, 0.473854 bytes/sec. The latest 80 bytes
since ea4f011 at 2026-12-01T22:49:53+01:00 give 0.096270 bytes/sec, including
task-creation investigation and all acceptance work. The conservative rate is
the smaller of this rate and 140/1,316 seconds, 0.096270 bytes/sec. Known ASM
at the broad rate and known ASM plus unclassified bytes at the conservative
rate give the lower/upper bounds. These are estimates, not deadlines.


Four complete eight-byte music tail entry points are now restored in C. The
first clean Watcom 9.5b-386 probe produced the full eight-byte JMP/alignment
span exactly after external normalization. Production recompilation confirms
all four sources. Operation 01 has no input and returns backend EAX. Operations
00 and 02 retain the incoming full EAX value; operation 03 returns incoming EAX
when disabled or the helper status when enabled. Their C signatures reflect
those observed register contracts. Independent review verified all sixteen
public jumps and the four backend roles in the pinned original images.

Each compiler module contains eleven CODE bytes: one complete eight-byte entry
and a named zero-returning companion at eight. The strict extractor pins all
27 checksummed records, five segments, one external, the FLAT relative fixup,
both public offsets, the full entry and the companion's 31 C0 C3 body. It returns
only the complete entry; none of the four three-byte companions is placed or
counted. Moving a companion, adding a fixup into it, changing ordinals/frames,
extra records, truncation or checksum corruption fails. Canonical per-source
roles also reject swapping a backend symbol between two otherwise similar tails.

Qualification independently validates complete backend spans at container+0x510,
+0x548, +0x518 and +0x52c, with sizes 8, 8, 20 and 28 bytes. All state field
sites, symbols, target objects and width-2 LE records agree with the complete
backend declaration and actual code. DATA offsets are aligned and bounded;
all intersecting writes are checked uniquely. The operation-03 local call is
fixed to container+0x328. Public tails contain no LE records, including writes
that cross a boundary. Duplicate selected field declarations are rejected.
Eight new mutation tests exercise whole objects, every public/backend byte,
canonical role identity, metadata, bounds, widths, missing/duplicate/overlapping
relocations and altered targets. Backend implementations remain assembly.

All 334 fresh qualification rows and 86 C/header/object snapshots pass. The
fresh isolated current-source C build without originals, verifier or LE parser
matches all five pinned full hashes. The NASM-enabled suite runs 275 tests with
one optional C integration skip, covered by that separate C build. The full
audit reassembles 2,658 manifest invocations and verifies every placement.
Production has 78 complete C routine registrations and eight C data registrations:
22,176 instruction bytes and 27,176 data bytes, 49,352 total
(3.436616% of 1,436,064 complete-file bytes). Campaigns have 5,563 C
instruction bytes each and prologues 5,525 each. Known remaining ASM is 886,160
instruction bytes, with 500,552 bytes unclassified as code/data/padding.
Remaining assembly including inline and launcher is bounded by
97.558613% to 98.425993%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compiles were windowless and synchronously reaped before the next
launch. Gameplay smoke tests were skipped as requested.

At 2026-12-01T23:14:41+01:00, whole-goal extrapolation is 21.8 to 150.9 continuous
work days, versus 21.6 to 166.7 at 2026-12-01T23:03:44+01:00. The broad rate is
(22,176 - 1,668) placed instruction bytes divided by elapsed seconds since
6698ad4 at 2026-12-01T11:06:55+01:00, 0.469656 bytes/sec. The latest 128 bytes
since 1e165e5 at 2026-12-01T23:03:57+01:00 give 0.198758 bytes/sec. The
conservative rate is the smaller of that rate and 140/1,316 seconds,
0.106383 bytes/sec. Known ASM at the broad rate gives the lower bound; known
ASM plus unclassified bytes at the conservative rate gives the upper bound.
These are measured-rate estimates, not completion guarantees.


An actual-compiler-help-backed probe establishes explicit forced stack frames
for two more complete C routines. The help distinguishes traceable frames as
needed (-of) from always (-of+). New profile watcom-9.5b-386-frame adds only -of+
to the pinned 386 flat/time flags, sharing the existing 9.5b frontend and DOS/4GW.
All prior profiles keep their flags. Both compiler and runtime remain separately
hash-checked; a missing tool fails before staging. The probe CLI and isolated
whole-image test recognize the seventh profile.

The complete 11-byte word setter at original retail entry 0x316c4 matches with
one volatile unsigned-short store from DX to record+0x1a. Its packed prefix has
byte alignment, 28-byte size and a 29-byte outer alignment-test struct. Model
assertions also require four-byte int/pointers and two-byte short. This avoids
adding an alignment assumption to the original store. Named ENGINE callers and
CODE LE targets were absent in all four images, but computed calls are not
excluded. The entry retains its valid writable-record precondition. The full
relocation-free object uses the existing plain extractor; no extra linker work
or partial code slice is introduced.

A second clean probe matches the complete 12-byte no-argument wrapper at 0x320a8.
It reaches canonical runtime_platform_37378 in every edition and retains the
original EBP prologue/epilogue. Independent review accepted the helper's actual
register preservation and both C sources. The initial proposed object shape
incorrectly reused a five-segment, 27-record sibling. Review rejected it before
acceptance. The corrected strict shape matches the actual 25-record/four-segment
module: DGROUP(2,3,4), FLAT ordinal two, one external, one relative fixup at four,
one public at zero and all twelve instruction bytes. A regression reconstructs
and rejects the earlier five-segment sibling. Record/code/frame/ordinal/public,
missing/extra/duplicate record, checksum and target-identity mutations fail.
Independent review accepted this correction. Five module/target tests plus one
profile-isolation test are new.

All 342 fresh reference qualification rows and 88 C/header/object snapshots pass.
A fresh minimal current-source C build without originals, verifier or LE parser
matches all five complete pinned hashes with seven explicit compiler profiles.
The NASM-enabled suite runs 281 tests with one optional C integration skip,
covered by the separate C production build. The full audit reassembles 2,658
manifest invocations and checks every placement. Production now has 80 complete
C routine registrations and eight C data registrations, 22,268 instruction bytes
and 27,176 data bytes: 49,444 total (3.443022% of 1,436,064 complete-file
bytes). Campaigns have 5,586 C instruction bytes each, prologues 5,548 each.
Known remaining ASM is 886,068 instruction bytes; 500,552 bytes remain unclassified
as code/data/padding. Remaining assembly including inline and launcher is bounded
by 97.548484% to 98.419463%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compilation was windowless and each owned process was reaped
before the next launch. Gameplay smoke tests were skipped as requested.

At 2026-12-01T23:28:58+01:00, whole-goal extrapolation is 22.2 to 150.9 continuous
work days, versus 21.8 to 150.9 at 2026-12-01T23:14:41+01:00. The broad rate is
(22,268 - 1,668) instruction bytes divided by elapsed seconds since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.462682 bytes/sec. The latest 92 placed bytes
since 14a1559 at 2026-12-01T23:14:56+01:00 give 0.109264 bytes/sec, including
profile, packing and corrected-verifier work plus all gates. The conservative
rate is the smaller of that and 140/1,316 seconds, 0.106383 bytes/sec. Known ASM
at the broad rate gives the lower estimate; known ASM plus unclassified bytes
at the conservative rate gives the upper. These are extrapolations, not deadlines.


The complete 32-byte conditional platform caller at original retail entry
0x34000 is now restored in C using the existing forced-frame profile. The first
clean probe matches the full normalized routine. Equal arguments call the helper
once; unequal arguments pass the second value first, then the first. The helper
restores EBX, ECX and EDX. Independent review traced its nested DOS vector path
to runtime_entry.asm's set_interrupt_vector at +0x283; CL changes on one path
are restored by the outer helper. Neither nested path explicitly modifies ESI
or EDI. The serviced DOS vector call uses AX and DS:DX.

The full compiler object has 41 code bytes, 27 checksummed records, five segments,
one external, two FLAT relative fixups and exact publics at zero and 32. The
nine-byte companion is a framed return-zero function and is never placed or
counted. The extractor pins all code, records, ordinals, frames and the companion
before returning the entire 32-byte caller. Both binding declarations must have
the same symbol, definition and source. Mutation tests reject a second external
ordinal or changed declaration, altered public/companion, missing/extra/duplicate
records and checksum corruption. Both call targets must identify the canonical
runtime_platform_36ea4 entry. Five new regression tests cover these boundaries;
independent review accepted the source, ABI and verifier.

All 346 fresh qualification rows and 89 C/header/object snapshots pass. A fresh
minimal current-source C build without originals, verifier or LE parser matches
all five complete pinned hashes with the same seven compiler profiles. The
NASM-enabled suite runs 286 tests with one optional C integration skip, covered
by the separate C production build. The full audit reassembles 2,658 manifest
invocations and checks every placement. Production has 81 complete C routine
registrations and eight C data registrations: 22,396 instruction bytes plus
27,176 data bytes, 49,572 total (3.451935% of 1,436,064 complete-file
bytes). Campaigns have 5,618 C instruction bytes each and prologues 5,580 each.
Known remaining ASM is 885,948 bytes and unclassified bytes total 500,544. The
eight original DB-spelled alignment bytes now have verified compiler attribution:
known ASM falls by 120 and unclassified bytes by eight while C code rises by 128.
Remaining assembly including inline and launcher is bounded by
97.534414% to 98.410378%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compilation was windowless and every owned process was reaped
before the next launch. Gameplay smoke tests were skipped as requested.

At 2026-12-01T23:44:14+01:00, whole-goal extrapolation is 22.5 to 150.8 continuous
work days, versus 22.2 to 150.9 at 2026-12-01T23:28:58+01:00. The broad rate is
(22,396 - 1,668) placed instruction bytes over elapsed seconds since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.456172 bytes/sec. The latest 128 bytes since
60dfce5 at 2026-12-01T23:29:23+01:00 give 0.143659 bytes/sec. The conservative
rate is the smaller of that and 140/1,316 seconds, 0.106383 bytes/sec. Known ASM
at the broad rate gives the lower bound; known ASM plus unclassified bytes at
the conservative rate gives the upper bound. These remain measured-rate estimates.


The complete 23-byte routine historically named music_device_name is now C.
Independent data inspection establishes runtime error-text semantics: its
sixteen strings include Error 0, No such file or directory and the other errno
messages; the fallback is unknown error. C now uses runtime_error_string and
corresponding data-alias names. The original assembly filename/label and build
aliases remain stable. Its comment and the data source's private table/limit
labels are corrected without changing emitted bytes. The signed guard keeps
all table accesses within 0..15 and returns the fallback for every other int.
The clean first probe matches the full normalized routine. The registered C
source's explicit int/pointer width assertion and renamed objects recompile
exactly in production under regular watcom-9.5b.

The strict object extractor pins all 27 records, five segments, two externals,
two absolute FLAT fixups at 10/18, one public and all 23 instruction bytes.
The independent data helper resolves unique, complete unsliced source placements:
4,008 shared bytes must have their existing pinned hash and no LE write can
touch that block. Message offsets 3080..3353 and fallback offset 3383 are fixed.
The complete 64-byte pointer array follows a DWORD limit of 15 at offset 2304
in the 2,372-byte runtime parent. All sixteen pointers select the corresponding
shared strings, and each has one unique object-2, width-2 LE record. Wrong
pointer order, joint pointer/LE mutation, target-object/width changes, overlaps,
sliced/duplicate parents and invalid stored/virtual bounds fail. Independent
review checked all four actual tables and accepted the C model and verifier.
Eight new tests exercise whole objects, canonical data aliases and independent
data anchors; their shared-data fixture assembles tracked source without the
archive. No new data bytes earn C attribution, since the referenced shared block
was already C and the pointer-table parent remains assembly.

The 56-byte note-record loop remains assembly after three clean bounded probes.
They recover record accesses and bottom testing but not the duplicated early
return epilogue. Its current blocker and next evidence requirement are recorded
in C-RESTORATION-ATTEMPTS.md. None of those probes is placed or attributed.

All 350 fresh qualifications and 90 C/header/object snapshots pass. A fresh
isolated current-source C build without originals, verifier or LE parser matches
all five pinned complete hashes with the existing seven profiles. The NASM-enabled
suite runs 294 tests with one optional C integration skip, covered by the separate
C build. The full audit reassembles 2,658 manifest invocations and checks every
placement. Production has 82 complete C routine registrations and eight C data
registrations: 22,488 instruction bytes plus 27,176 data bytes, 49,664 total
(3.458342% of 1,436,064 complete-file bytes). Campaigns have 5,641 C
instruction bytes each and prologues 5,603 each. Known remaining ASM is 885,856
bytes; unclassified bytes remain 500,544. Remaining assembly including inline
and launcher is bounded by 97.524286% to 98.403848%; handwritten C inline
instruction bytes remain zero. DOSBox Staging compiles were windowless and every
owned process was reaped before the next launch. Gameplay smoke tests were skipped.

At 2026-12-02T00:02:01+01:00, whole-goal extrapolation is 22.9 to 181.7 continuous
work days, versus 22.5 to 150.8 at 2026-12-01T23:44:14+01:00. The broad rate is
(22,488 - 1,668) instruction bytes over elapsed seconds since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.447684 bytes/sec. The latest 92 placed bytes
since ca745ff at 2026-12-01T23:44:39+01:00 give 0.088292 bytes/sec, including
failed loop probes, semantic/data investigation and all acceptance work. The
conservative rate is the smaller of that and 140/1,316 seconds,
0.088292 bytes/sec. Known ASM at the broad rate gives the lower estimate; known
ASM plus unclassified bytes at the conservative rate gives the upper estimate.
These are measured-rate estimates, not completion guarantees.


The complete 12-byte runtime interrupt-vector wrapper is now C. Its first clean
forced-frame probe matches all normalized bytes without register shuffling.
The explicit public and external ABI declarations forward full EAX, EBX and ECX
values, permitting EAX/ECX changes. The service consumes the low vector byte,
full EBX offset and low selector word. It saves/restores EDX and DS, and its
extender path can alter CL. Independent review accepted the register model and
verified all four direct destinations. The existing exact 25-record/four-segment
call-module shape now recognizes this additional canonical public. Both publics
remain separately validated against their own canonical callee bindings.

The target resolver validates all 45 bytes of runtime_entry.asm's vector service
at the immutable LE entry+0x283 relation. Both DATA operands must select the
runtime stack-base+34 mode byte, and both LE records must target object two with
width two. Complete CODE and stored/virtual DATA bounds are checked, along with
every intersecting write and duplicate source. A joint change to both encoded
mode operands and their LE targets still fails the independent globals relation;
a different entry fails the fixed target relation. Six new tests cover the full
service, all bytes, malformed/duplicate/intersecting records, object/record widths,
bounds and canonical source/symbol/definition selection. The actual module is
fully pinned; the 45-byte service remains assembly and is not attributed to C.

All 354 fresh qualifications and 91 C/header/object snapshots pass. A fresh
minimal current-source C build without originals, verifier or LE parser matches
all five pinned full hashes with the same seven profiles. The NASM-enabled suite
runs 300 tests with one optional C integration skip, covered by the separate C
build. The full instruction audit reassembles 2,658 manifest invocations and
verifies every placement. Production has 83 complete C routine registrations
and eight C data registrations: 22,536 instruction bytes plus 27,176 data bytes,
49,712 total (3.461684% of 1,436,064 complete-file bytes). Campaigns
have 5,653 C instruction bytes each, prologues 5,615 each. Known remaining ASM is
885,808 instruction bytes, and 500,544 bytes remain unclassified as code/data/
padding. Remaining assembly including inline and launcher is bounded by
97.519002% to 98.400441%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compiles were windowless, with every owned process reaped before
the next launch. Gameplay smoke tests were skipped as requested.

At 2026-12-02T00:19:58+01:00, whole-goal extrapolation is 23.4 to 351.3 continuous
work days, versus 22.9 to 181.7 at 2026-12-02T00:02:01+01:00. The broad rate is
(22,536 - 1,668) placed instruction bytes over elapsed seconds since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.438560 bytes/sec. The latest 48 placed bytes
since 803a72b at 2026-12-02T00:02:27+01:00 give 0.045671 bytes/sec, including
ABI/service investigation, tests and all acceptance work. The conservative rate
is the smaller of that and 140/1,316 seconds, 0.045671 bytes/sec. Known ASM at
the broad rate gives the lower estimate; known ASM plus unclassified bytes at
the conservative rate gives the upper estimate. These are extrapolations.


The complete 28-byte note-record field setter at music_operation_33940 is now C.
Two source variants emitted 21 and 31 bytes; the third matches all bytes with
the existing forced-frame profile. It expresses a packed 18-byte record, volatile
DWORD field at +6, and 32-element array. Compile-time checks pin scalar/pointer
widths, record size and alignment. Pointer arithmetic uses the whole array's
576-byte representation. An empty EAX identity preserves the original LEA of
eight times the index before adding the index. Independent review accepted the
bounded pointer/unaligned field model and confirmed the configured program-change
callback receives MIDI channels 0..15. The value is stored without dereference.

The compiler module has 27 records/five segments and one FLAT external operand
with an actual +6 addend at byte 18. Metadata accepts only integer six at this
observed absolute operand. Strict extraction pins the whole module, clears the
raw six, and binds the physical base+6 field address once. Qualification reports
the symbol base and addend independently. The complete 216-byte initializer is
the separate layout anchor: its eight exact LE tuples, three direct calls,
normalized opcode hash, complete BSS array extent and following fields all pass
in all four pinned originals. Their record bases are 1006396, 1008076, 1016396
and 1016824. Moving only the field base fails the neighbor relationship. Moving
all related operands and metadata together could satisfy relative layout checks
in a re-pinned fixture; the immutable original SHA excludes that case. The
initializer itself stays assembly. Eleven new tests cover complete object
records, every fixed byte, raw addend typing/value, malformed records, canonical
sources/symbols, physical target binding, all initializer bytes, LE intersections,
metadata and stored/virtual/CODE bounds, including joint malformed changes.

The related 56-byte note-record comparison/clear loop remains assembly. The
single help-backed no-optimization experiment emits an 80-byte entry/alignment
plus 34-byte companion and changes saved registers/stack homes at byte four.
Those flags remain experimental. The blocker note records this failed hypothesis;
no C attribution is claimed for it.

All 358 fresh qualifications and 92 C/header/object snapshots pass. The minimal
current-source C build without originals, verifier or LE parser matches all five
pinned full hashes using the same seven profiles. The NASM-enabled suite runs
311 tests with one optional C integration skip, covered by the separate C build.
The full instruction audit reassembles 2,658 invocations and checks every image
placement. Production has 84 complete C routine registrations and eight C data
registrations: 22,648 instruction bytes plus 27,176 data bytes, 49,824 total
(3.469483% of 1,436,064 complete-file bytes). Each campaign has
5,681 C instruction bytes and each prologue has 5,643. Remaining known ASM is
885,696 instruction bytes; 500,544 bytes remain unclassified as code/data/padding.
Remaining assembly including inline and launcher is bounded by
97.506671% to 98.392491%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compiles were windowless and every owned process was reaped
before the next launch. Gameplay smoke tests were skipped as requested.

At 2026-12-02T00:41:40+01:00, whole-goal extrapolation is 23.9 to 180.6 continuous
work days, versus 23.4 to 351.3 at 2026-12-02T00:19:58+01:00. The broad rate is
(22,648 - 1,668) placed instruction bytes over actual elapsed seconds since
6698ad4 at 2026-12-01T11:06:55+01:00, 0.429171 bytes/sec. The latest 112
placed bytes since 1df6f98 at 2026-12-02T00:20:39+01:00 give 0.088818
bytes/sec, including failed-loop investigation, setter probes, review, tests and
acceptance. The conservative rate is the smaller of that and 140/1,316 seconds,
0.088818 bytes/sec. Known ASM at the broad rate gives the lower estimate;
known ASM plus unclassified bytes at the conservative rate gives the upper.
These are uncertain rate extrapolations for the entire remaining goal.


The complete 28-byte voice_support_35a80 address arithmetic leaf is now C. It
preserves upper bits 18..31 while halving the low 18 bits. The first clean probe
used EDX for the masked low component and EAX for the high component. The second
uses a zero-instruction EAX identity on the low component and matches the whole
original entry, including the trailing NOP, with the existing forced-frame
profile. Its masked signed value is always nonnegative and representable; all
32-bit inputs have defined behavior. Independent review accepted the arithmetic,
EDX/EBP preservation and exact object/public boundaries.

The new canonical-public extractor pins every record in the actual 25-record,
five-segment, 37-byte compiler module. There are no external symbols or fixups.
The unplaced compiler companion starts at public offset 28, emits nine bytes and
supplies the original one-byte alignment. Only the complete first 28 bytes are
placed; the original adjacent routine remains separate. Four new tests mutate
every fixed record byte, including companion code and boundary metadata, and
reject missing/duplicated/extra records, externals/fixups, malformed checksums,
other publics and use through the writable-data extractor.

All 362 fresh qualifications and 93 C/header/object snapshots pass. A new minimal
current-source C build without originals, verifier or LE parser matches all five
pinned full hashes with the same seven profiles. The NASM-enabled suite runs 315
tests with one optional C integration skip, covered by the separate C build.
The full 2,658-invocation instruction audit checks every placement and image hash.
Production now has 85 complete C routine registrations and eight data fragments:
22,760 instruction bytes plus 27,176 data bytes, 49,936 total
(3.477282% of 1,436,064 complete-file bytes). Campaigns contain 5,709
C instruction bytes each and prologues 5,671 each. Known remaining ASM is 885,584
instruction bytes; 500,544 bytes remain unclassified as code/data/padding.
Remaining assembly including inline and launcher is bounded by
97.494341% to 98.384542%; handwritten C inline instruction bytes remain zero.
All DOSBox Staging compiler processes were windowless and reaped before the
next launch. Requested gameplay smoke tests were skipped.

At 2026-12-02T00:51:11+01:00, extrapolated whole-goal time is 24.0 to 150.8
continuous work days, versus 23.9 to 180.6 at 2026-12-02T00:41:40+01:00. The broad
rate is (22,760-1,668) placed instruction bytes over actual elapsed seconds since
6698ad4 at 2026-12-01T11:06:55+01:00, 0.426480 bytes/sec. The latest 112
placed bytes since ff5b1ba at 2026-12-02T00:41:55+01:00 give 0.201439
bytes/sec, including triage, both probes, review, tests and complete acceptance.
The conservative rate is the smaller of that and 140/1,316 seconds, 0.106383
bytes/sec. Known ASM at the broad rate gives the lower estimate; known ASM plus
unclassified bytes at the conservative rate gives the upper. These are uncertain
extrapolations for the entire goal, rather than a completion claim.


The complete 80-byte runtime_platform_37530 radix-digit helper is now C. Three
local source probes emitted 74, 82 and 81 bytes. Combining letter ranges merged
the original conversion branches; a digit-return clobber introduced an extra
DH copy; a DL identity retained an extra AH copy and different zero extension.
No such object was accepted. New primary-source evidence then established the
historical single-parameter reassignment structure: Open Watcom strtol.c at
6b9cb4438959d845a2b4dd4bf19f7908ecd608e9 contains radix_value with the same three
letter ranges and invalid result 37. One separately bounded source-guided probe
using that structure matches all 80 bytes after binding the lowercase call.
It uses the existing Watcom 9.01 profile and requires no empty register identity.

The historical Sybase copyright/license notice is retained in src/c/radix_value.c.
LICENSES/README.md records the pinned source, dated adaptations and scope, and
LICENSES/Sybase-Open-Watcom-1.0.txt supplies the full matching license version from
upstream revision b97dd4e41d5565caf7a114202961235caa070836. The old source revision
contains no root license file, so source and license retrieval revisions are
recorded separately. The full licensed research source is also kept in scratch.

Independent review accepted all 256 byte inputs: digits 0..9, case-folded letters
10..35, or sentinel 37. The lowercase declaration matches the separately restored
int function and its EAX-only clobber; the wrapper restores EDX. The known caller
zero-extends a source byte. The exact 23-record/five-segment OMF contract pins
all bytes, public identity, zero entry/type, groups, attributes, external and
TARGET-frame A4195601 call at byte25. Wrong frame, compiler addend, target source,
public, definition, record order or extra work fails. Four new tests mutate
every fixed record byte and reject malformed records and binding declarations.

The voice address packer remains assembly after three clean failed probes. Its
current blocker note records the stack-slot, mask/zero-extension and mode-lifetime
mismatches; no packer attribution is claimed. All 366 fresh qualifications and
94 C/header/object snapshots pass. A minimal fresh source-only C build matches
all five pinned full hashes without originals, verifier or LE parser. The same
seven profiles are used. The NASM-enabled suite runs 319 tests with one optional
C integration skip, covered by the separate C build. The 2,658-invocation listing
audit verifies every placement and complete image. There are now 86 complete C
routine registrations and eight data fragments: 23,080 instruction bytes plus
27,176 data bytes, 50,256 total (3.499565% of 1,436,064 file bytes).
Campaigns have 5,789 C instruction bytes each and prologues 5,751. Remaining known
ASM is 885,264 instruction bytes; 500,544 bytes remain unclassified. Remaining
assembly including inline and launcher is bounded by
97.459112% to 98.361829%; handwritten C inline instruction bytes remain zero.
Windowless DOSBox Staging compiles were serialized and every owned process was
reaped before another launch. Requested gameplay smoke tests were skipped.

At 2026-12-02T01:05:09+01:00, whole-goal extrapolation is 24.1 to 150.8 continuous
work days, versus 24.0 to 150.8 at 2026-12-02T00:51:11+01:00. The broad rate is
(23,080 - 1,668) placed instruction bytes over actual elapsed seconds since
6698ad4 at 2026-12-01T11:06:55+01:00, 0.425737 bytes/sec. The latest 320
placed bytes since 9505387 at 2026-12-02T00:51:12+01:00 give 0.382318
bytes/sec, including failed packer/digit probes, primary-source investigation,
review, license packaging, tests and acceptance. The conservative rate is the
smaller of that and 140/1,316 seconds, 0.106383 bytes/sec. Known ASM at the broad
rate gives the lower estimate; known ASM plus unclassified bytes at the slower
rate gives the upper. These are uncertain whole-goal extrapolations.


The complete 302-byte runtime_platform_373f0 string-to-integer parser is now C.
The first clean source-guided probe matches all normalized bytes under the
existing Watcom 9.01 profile, including its 16-byte frame, pushed original input
pointer, register allocation, shared return and end-pointer update ordering.
The prior radix helper made its main callee available as verified C. The source
adapts historical Open Watcom _stol at 6b9cb4438959d845a2b4dd4bf19f7908ecd608e9,
with its Sybase notice and accompanying license retained and scoped in LICENSES.

Lot7P lacks the newer upstream nearly-overflowing threshold-table check. That
check is deliberately omitted; unsigned multiplication/addition and comparison
with the previous value preserve the original incomplete detection. Negation
also wraps unsigned. Signed-mode saturation, who values, errno 13/14, base 0 and
base 16 prefix handling and optional end-pointer writes match. The whitespace
index is (unsigned char)(*p+1), reproducing AL wrap, including byte 0xff selecting
index 0. Independent review confirmed that the pinned NUL entry stops whitespace
scanning, lookahead only follows a leading 0, all 32-bit arithmetic is defined,
and input/output pointers meet the documented readable-string/valid-slot domain.

The actual module has 25 records and five segments. LEDATA chunks 0/174 contain
174/128 code bytes; PUBDEF appears between them. Three unique externals serve
four operands: the table at 34, errno at 114 and 243, and radix at 170. Strict shape
validation pins every record byte, external ordinal, TARGET frame, split, public
and zero compiler addend. Redirecting the second errno fixup to the radix
external fails. STATE_14A0 resolves through the already independent complete
shared-data/table anchor to 5280/5136/4704/4892 in the four pinned editions. The
single LE tuple is object 2/width 2 at 34; all three relative calls select their
canonical functions. Five new tests mutate all fixed object bytes, contexts and
declarations, and check independent table/field/callee resolution and rejection.

All 370 fresh qualifications and 95 C/header/object snapshots pass. A minimal
current-source C build without originals, verifier or LE parser matches all five
pinned full hashes using the same seven profiles. The NASM-enabled suite runs 324
tests with one optional C integration skip, covered by that separate C build.
The full 2,658-invocation listing audit verifies every placement. There are 87
complete C routine registrations and eight data fragments: 24,288 instruction
bytes plus 27,176 data bytes, 51,464 total (3.583684% of 1,436,064 file
bytes). Campaigns contain 6,091 C instruction bytes each and prologues 6,053 each.
Known remaining ASM is 884,056 instruction bytes, with 500,544 unclassified bytes.
Remaining assembly including inline and launcher is bounded by
97.326123% to 98.276087%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compiles were windowless and serialized, with each owned process
reaped before the next launch. Gameplay smoke tests were skipped as requested.

At 2026-12-02T01:16:38+01:00, whole-goal extrapolation is 23.1 to 150.6 continuous
work days, versus 24.1 to 150.8 at 2026-12-02T01:05:09+01:00. The broad rate is
(24,288-1,668) placed instruction bytes over actual elapsed seconds since 6698ad4
at 2026-12-01T11:06:55+01:00, 0.443677 bytes/sec. The latest 1,208 placed
bytes since 0205ac1 at 2026-12-02T01:05:30+01:00 give 1.808383 bytes/sec,
including source comparison, first probe, ABI/semantics review, all tests and
complete acceptance. The conservative rate is the smaller of that and 140/1,316
seconds, 0.106383 bytes/sec. Known ASM at the broad rate gives the lower
estimate; known ASM plus unclassified bytes at the slower rate gives the upper.
These are uncertain whole-goal extrapolations.


The staged preflight found an extra blank line at the imported parser's EOF.
After removing it, all 370 qualifications, 95 C/header/object snapshots, the
minimal source-only five-image C build and full instruction audit were rerun
in fresh stol-final scratch against the exact final source. All results and
instruction metrics match the previous accepted parser evidence. The unchanged
324-test suite remains passed with one optional C integration skip. Preflight
now explicitly includes new files through intent-to-add or the staged diff.

At 2026-12-02T01:22:32+01:00, the final-source acceptance refresh gives an updated
whole-goal extrapolation of 23.2 to 150.6 continuous work days, compared
with 23.1 to 150.6 at 2026-12-02T01:16:38+01:00. The broad rate is 22,620 placed
instruction bytes since 6698ad4 at 2026-12-01T11:06:55+01:00, 0.440618
bytes/sec. The latest 1,208 placed bytes since 0205ac1 at
2026-12-02T01:05:30+01:00 give 1.181996 bytes/sec, including the full
acceptance refresh. The slower rate is min(latest,140/1316)=0.106383 bytes/sec.
Known ASM gives the lower numerator; known ASM plus unclassified bytes gives
the upper. These remain uncertain estimates for the entire goal.


The complete 18-byte runtime_platform_3751e span is now C. It exposes unsigned
and signed conversion entries at offsets 0 and 10, sharing the call/POP ECX/RET
tail at offset 3. The first clean Watcom 9.01 probe recovers the original backward
JMP automatically from two ordinary C functions. There is no handwritten inline
instruction or padding companion. The compatible parser prototype forwards
EAX/EDX/EBX and selects mode 0/1 in ECX; all four parser argument registers may
change. Each entry saves ECX and the shared exit restores it. Width checks and
the pinned 32-bit signed conversion model preserve the returned EAX bit pattern.
Independent review accepted both ABI contracts and the cast for this compiler.
Historical attribution/license scope now includes integer_wrappers.c.

The canonical-primary-public extractor validates all 23 records, five segments,
two public names/offsets/zero types, the single zero-addend TARGET A4045601 call
and every one of 18 instruction bytes. A signed public moved to the shared tail
or a jump into an operand fails. Other public names and bindings cannot opt into
this module; previous single-public forms are unchanged. Four new tests mutate
every fixed record byte and reject malformed/duplicated/extra records, wrong
publics, call declarations, fixup contexts and boundary/jump changes.

All 374 fresh qualifications and 96 C/header/object snapshots pass. A minimal
source-only C build without originals, verifier or LE parser matches all five
pinned full hashes, using the same seven profiles. The NASM-enabled suite runs
328 tests with one optional C integration skip, covered by the separate C build.
The full 2,658-invocation listing audit checks every image placement. Production
now has 88 code-span and eight data registrations. The new span contains two
public routine entries; shared bytes count once. Across all five outputs this
is 24,360 C instruction bytes plus 27,176 C data bytes, 51,536 total
(3.588698% of 1,436,064 file bytes). Campaigns use 6,109 C instruction
bytes each and prologues 6,071. Known remaining ASM is 883,984 instruction bytes,
with 500,544 bytes unclassified as code/data/padding. Remaining assembly including
inline and launcher is bounded by 97.318197% to 98.270977%; handwritten
C inline instruction bytes remain zero. DOSBox Staging compiler jobs were
windowless and serialized; owned processes were reaped before another launch.
Gameplay smoke tests were skipped as requested.

At 2026-12-02T01:32:17+01:00, whole-goal extrapolation is 23.4 to 150.6 continuous
work days, versus 23.2 to 150.6 at 2026-12-02T01:22:32+01:00. The broad rate is
(24,360-1,668) placed instruction bytes over actual elapsed seconds since 6698ad4
at 2026-12-01T11:06:55+01:00, 0.437040 bytes/sec. The latest 72 placed
bytes since 717c032 at 2026-12-02T01:22:33+01:00 give 0.123288 bytes/sec,
including the probe, multi-public verifier review, preflight, tests and complete
acceptance. The conservative rate is min(latest,140/1316)=0.106383 bytes/sec.
Known ASM supplies the lower numerator and known ASM plus unclassified bytes
the upper. These are uncertain extrapolations for the entire goal.


The complete 61-byte handle_length and 28-byte patch_file_seek wrappers are now C.
Three initial length diagnostics emitted 63 bytes with extra copies around the
restore call or a merged result return. The first patch wrapper diagnostic
matched 28 bytes, but independent review found both candidates used a signed
seek declaration incompatible with three existing C callers' unsigned interface.
Those sources and the first patch acceptance run were not publishable evidence.

The corrected patch source uses unsigned long seek(int,unsigned long,int),
converts displacement to unsigned and interprets returned bits as signed only
for the error test. Width/bit-pattern checks pin that conversion. It again
matches all 28 bytes with the existing forced-frame profile. This concrete new
ABI evidence justified one additional bounded length probe with unsigned
positions, an explicit -1 early exit and a pinned signed result conversion. It
matches all 61 bytes under the existing Watcom 9.01 profile without any register
identities. The temporary length blocker is resolved and removed from attempts.

Independent review accepted the corrected interfaces across all five C callers.
Length returns immediately if the first seek fails. Otherwise it always attempts
the restore, even if the end seek failed, ignores the restore result and returns
the saved end bits. This retains original errno/side-effect ordering. Patch seek
maps a signed-negative result to 16 and all others to 0. The primitive's actual
register contract permits EAX/EBX/EDX changes and preserves ECX/ESI/EDI/EBP.
Both C routines restore all required caller registers; the primitive stays ASM.

Patch seek's full 27-record/five-segment 37-byte module is pinned before extracting
its complete 28-byte entry. The companion at 28 emits nine bytes and is neither
placed nor attributed; it supplies the original one-byte alignment. The only
FLAT call operand is 4. Length's 23-record/five-segment module pins all 61 bytes,
its public and three TARGET calls at 15/36/49 with one repeated canonical external.
Eight new tests cover every fixed record byte, complete binding declarations,
wrong publics, segment/extents, missing/duplicate/extra records, fixups and addends.
The corrected-source gates were run fresh after the original job terminated;
all owned compiler/DOSBox processes were reaped before another was launched.

All 382 fresh qualifications and 98 C/header/object snapshots pass. The minimal
current-source C build matches all five pinned full hashes without originals,
verifier or LE parser and uses the same seven profiles. The NASM-enabled suite
runs 336 tests with one optional C integration skip, covered by the separate C
build. The 2,658-invocation instruction audit verifies every placement and hash.
Production has 90 code-span and eight data registrations. Across all five images
there are 24,716 C instruction bytes and 27,176 data bytes, 51,892 total
(3.613488% of 1,436,064 file bytes). Campaigns use 6,198 C instruction
bytes each and prologues 6,160. Known remaining ASM is 883,628 instruction bytes,
with 500,544 bytes unclassified as code/data/padding. Remaining assembly including
inline and launcher is bounded by 97.279004% to 98.245709%; handwritten
C inline instruction bytes remain zero. Gameplay smoke tests were skipped;
DOSBox Staging compiler jobs were windowless and serialized.

At 2026-12-02T01:53:14+01:00, whole-goal extrapolation is 23.6 to 150.6 continuous
work days, versus 23.4 to 150.6 at 2026-12-02T01:32:17+01:00. The broad rate is
(24,716-1,668) placed instruction bytes over actual elapsed seconds since 6698ad4
at 2026-12-01T11:06:55+01:00, 0.433404 bytes/sec. The latest 356 placed
bytes since cfb0fd3 at 2026-12-02T01:32:18+01:00 give 0.283439 bytes/sec,
including all failed probes, ABI review/correction and the discarded first gate,
then complete final-source acceptance. The conservative rate is the smaller of
that and 140/1316, 0.106383 bytes/sec. Known ASM supplies the lower numerator;
known ASM plus unclassified bytes supplies the upper. These remain uncertain
extrapolations for the entire goal.


The complete patch_file_open (44 bytes) and patch_file_close (28 bytes) wrappers
are now C. Both first probes match every normalized instruction under the
existing forced-frame profile. The unsigned DOS service status is truncated only
for the volatile 16-bit error store/test. Open reads its output handle only when
the DOS success path initialized it; otherwise a signed-short error promotes to
32-bit int before negation, including the safe -32768-to 32768 case. Close maps
a nonzero low word to 16 and otherwise preserves the full EAX result bits.
Scalar/pointer widths and signed-representation conversions are pinned. Review
accepted the actual DOS mapper ABI, handle initialization and all error paths.

Each module has 27 records/five segments and exactly two externals. Full CODE,
public, groups, segments, zero compiler addends and canonical FLAT fixups are
pinned. The independent 36-byte dos_close_open_helpers anchor validates close at 0,
open at 15, both mapper calls, its separate publisher operand and unique LE tuple.
The independent 232-byte validate_patch_file anchor checks all opcodes, ten calls
and all three exact LE tuples. PATCH_FILE_ERROR must agree with that consumer
and the independently initialized note-array base+618, remain aligned/bounded
in BSS and have no intersecting loader writes. The four error targets are
1007014/1008694/1017014/1017442. Moving operands and LE records jointly still
fails the independent base relation. CODE and stored/virtual DATA bounds and
metadata uniqueness are checked. These anchors remain assembly and earn no C
credit. Six new tests cover both full modules, every fixed record byte, every
anchor byte, malformed records, metadata, bounds, LE intersections/widths and
joint error redirection. Independent review checked all four pinned images.

All 390 qualifications and 100 C/header/object snapshots pass. A minimal fresh
source-only C build without originals, verifier or LE parser matches all five
pinned full hashes with the same seven compiler profiles. The NASM-enabled suite
runs 342 tests with one optional C integration skip, covered by that C build.
The full 2,658-invocation listing audit verifies every image placement. There are
92 code-span and eight data registrations: 25,004 instruction bytes plus 27,176
data bytes, 52,180 total (3.633543% of 1,436,064 file bytes). Campaigns
contain 6,270 C instruction bytes each and prologues 6,232. Known remaining ASM is
883,340 instruction bytes; 500,544 bytes remain unclassified as code/data/padding.
Remaining assembly including inline and launcher is bounded by
97.247298% to 98.225267%; handwritten C inline instruction bytes remain zero.
Compiler DOSBox Staging jobs were windowless and serialized, with owned
processes reaped before another launch. Requested gameplay smoke was skipped.

At 2026-12-02T02:08:31+01:00, whole-goal extrapolation is 23.7 to 150.6 continuous
work days, versus 23.6 to 150.6 at 2026-12-02T01:53:14+01:00. The broad rate is
(25,004-1,668) placed instruction bytes over actual elapsed seconds since 6698ad4
at 2026-12-01T11:06:55+01:00, 0.431381 bytes/sec. The latest 288 placed bytes
since da38ecf at 2026-12-02T01:53:14+01:00 give 0.314068 bytes/sec,
including probes, independent service/global tracing, review, verifier tests and
all acceptance work. The slower rate is min(latest,140/1316)=0.106383 bytes/sec.
Known ASM is the lower numerator; known ASM plus unclassified bytes is the upper.
These are uncertain extrapolations for the entire remaining goal.


The complete 232-byte validate_patch_file is now C. Two probes were needed:
the first used a store/negate-memory sequence and a different signature-argument
order. Empty EAX/EBX identities recover the original register negation then one
volatile store and original argument preparation. The second probe matches all
232 bytes, including separate cleanup epilogues and two-byte alignment. Unsigned
negation avoids signed overflow for INT_MIN. The unreachable -1 check is retained.
Every path with a nonnegative open result closes exactly once. No handwritten instructions are used.

Independent review traced the caller's 192-byte buffer at ESP in a 0x110-byte
frame, with filename at ESP+0xc0. Signature comparison is bounded to eight bytes;
the reference version 110/NUL ends the word comparator within four bytes even
if the input field has no NUL. A foreign read error can return stale concrete
stack bits as before; this C caller reads no uninitialized C object. All callee
prototypes, register clobbers and ECX preservation match their actual routines.

The full 29-record/five-segment, 241-byte object is checked, including 145/96-byte
LEDATA chunks, thirteen fixups, publics at 0/232 and all nine companion bytes.
Only the complete original 232 bytes are placed. The full immutable runtime
string block (204 bytes, no LE writes) establishes the prefix entry at +31.
Complete shared-data/error-table anchors fix both full literals at fallback
+17/+29; prior independent BSS/service anchors fix the error slot. Four other
callee entries are unique and bounded. Review checked all forty call targets
and both text operands across the four pinned images. Six new tests cover every
fixed object byte, malformed records/declarations, role resolution, CODE/text
placement, bounds and intersecting LE writes. Their placement fixtures explicitly
stub previously tested anchor helpers; actual-image checks cover those separately.

All 394 fresh qualifications and 101 C/header/object snapshots pass. The minimal
source-only C build matches all five pinned full hashes without originals,
verifier or LE parser and uses the same seven profiles. The NASM-enabled suite
runs 348 tests with one optional C integration skip, covered by the separate C
build. The fresh listing audit verifies every placement. There are
93 code-span and eight data registrations: 25,932 instruction plus 27,176 data
bytes, 53,108 total (3.698164% of 1,436,064 file bytes). Campaigns use
6,502 C instruction bytes each and prologues 6,464. Known remaining ASM is
882,420 instruction bytes; 500,536 bytes remain unclassified as code/data/padding.
Eight former unclassified alignment bytes are now verified C output.
Remaining assembly including inline and launcher is bounded by
97.145160% to 98.159399%; handwritten C inline instruction bytes remain zero.
DOSBox Staging compiler jobs were windowless and serialized, with owned processes
reaped before the next launch. Requested gameplay smoke was skipped.

At 2026-12-02T02:33:17+01:00, whole-goal extrapolation is 23.4 to 150.5 continuous
work days, versus 23.7 to 150.6 at 2026-12-02T02:08:31+01:00. The broad rate is
(25,932-1,668) placed instruction bytes over elapsed seconds since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.436544 bytes/sec. The latest 928 placed bytes
since dc87abf at 2026-12-02T02:08:32+01:00 give 0.624916 bytes/sec, including
both probes, caller/primitive tracing, review, verifier tests and all acceptance.
The slower rate is min(latest,140/1316)=0.106383 bytes/sec. Known ASM gives the
lower numerator; known ASM plus unclassified bytes gives the upper. These remain
uncertain extrapolations for the entire goal.


The complete 92-byte initialize_voice_callbacks is now C in all four images.
One Watcom 9.5b forced-frame probe matched: eleven volatile unsigned callback
words, one volatile unsigned IO state and one volatile unsigned interrupt depth
are cleared in original order. An empty EDX identity emits no instructions;
EDX is restored and EAX unchanged. The sole direct caller is the voice setup
routine music_operation_34050 through FUNCTION_35530, with no arguments or
consumed result. The callbacks are represented as machine words because this
initializer writes their zero bits and never calls them through a C pointer.

The exact full 27-record/five-segment compiler object contains 101 CODE bytes,
publics at 0/92 and thirteen canonical FLAT fixups. The nine-byte companion is
unplaced. Array operands retain addends 0..40 in the raw OMF but physical target
binding adds them only once. Every declaration, addend, public and fixed record
byte is pinned. Complete independent initialized-data blocks of 1336/1324 bytes
anchor the 44-byte callback region at +88 and interrupt depth at +84; their
per-edition hashes and exact unsliced DATA placement, bounds, alignment and no
intersecting LE writes are checked. The independent 216-byte note initializer
anchors the four-byte IO state at base+640 in BSS, with the same bounds and
loader-write checks. Review independently decoded the object and checked all
52 original LE tuples and full data-block hashes. Counterexamples changing an
array addend while compensating the requested target still fail exact records;
moving depth/state to neighboring words fails independent anchors.

Fresh acceptance passes all 398 qualifications, 102 C/header/object snapshots,
and the isolated source-only build's five pinned full SHA-256s with the same
seven compiler profiles and no originals, verifier or LE parser. The NASM-enabled
suite runs 354 tests, with one optional C integration skip covered by the separate
C build. Six new tests cover fixed module bytes/record membership, canonical
declarations, physical target binding, exact LE widths, complete DATA hashes,
manifest placement, bounds and every overlapping four-byte loader write. Their
placement fixtures stub parse/note-base primitives; actual four-edition checks
cover those separately. DOSBox Staging compiler jobs are windowless and serial;
owned processes are reaped before the next launch. Gameplay smoke is skipped.

There are now 94 code-span and eight data registrations. Campaigns use 6,594 C
instruction bytes each and prologues 6,556. Total verified C is 26,300 instruction
plus 27,176 data bytes, 53,476 (3.723789% of 1,436,064 file bytes).
Known ASM is 882,060 instruction bytes and 500,528 bytes remain unclassified;
eight former unclassified alignment bytes are now verified C output. The fresh
listing audit bounds remaining ASM including inline and launcher at
97.104672% to 98.133280%. Handwritten C inline instructions remain zero.

At 2026-12-02T02:50:40+01:00, whole-goal extrapolation is 23.5 to 150.4 continuous
work days, versus 23.4 to 150.5 at 2026-12-02T02:33:17+01:00. The broad rate is
(26,300-1,668) bytes over elapsed time since 6698ad4 at 2026-12-01T11:06:55+01:00,
0.435002 bytes/sec. The latest 368 placed bytes over elapsed time since e76805e
at 2026-12-02T02:33:30+01:00 give 0.357282 bytes/sec, including the unsuccessful
pitch probes, initializer review and all gates. The conservative rate is
min(latest,140/1316)=0.106383 bytes/sec. Known ASM is the lower numerator and
known ASM plus unclassified bytes the upper. Estimates remain uncertain.


Three complete 32-byte callback wrappers are now C: voice_support_356c8,
voice_support_356e8 and voice_support_35708. They select indices 10/9/0 in the
same eleven-word volatile callback region used by initialize_voice_callbacks.
Each passes the callback's full 32 bits to the foreign alternate setter,
preserves EDX and translates any nonzero result to eight. Their declarations
are compatible with the accepted initializer. The setter changes only EAX;
its original save/restore and interrupt handling remain assembly.

The first probe matches the complete 32-byte 356c8 span. Production acceptance
freshly compiles all three C files. Each full 27-record/five-segment object has
41 CODE bytes, exact publics 0/32, two canonical FLAT fixups and a nine-byte
unplaced companion. Exact raw array addends are 40/36/0; physical targets are
bound once. Only the three canonical declaration tuples are accepted. Slots
are anchored by the complete independently pinned initialized-data block from
the prior checkpoint. The complete 40-byte alternate setter must match its
unique complete manifest placement and independently declared routine entry,
with no intersecting loader writes. The primary setter is byte-identical but
40 bytes earlier. Review independently checked all twelve original calls and
slot operands, including the identical-body counterexample; changing either
anchor entry/placement or the call fails qualification or full pinned bytes.

All 410 fresh qualifications and 105 C/header/object snapshots pass. The
isolated current-source C build matches all five full pinned SHA-256s without
originals, verifier or LE parser, using the same seven profiles. The NASM-enabled
suite runs 360 tests with one optional C integration skip, covered by the
separate C build. Six new tests check full fixed object records, membership,
canonical declarations, addend binding, slot/call roles, complete setter bytes,
bounds, exact entry identity and every intersecting four-byte loader write.
Slot-role fixtures stub the previously tested DATA helper and setter target;
actual-image checks cover all twelve placements separately. DOSBox Staging
compiler jobs remain serialized/windowless with owned processes reaped before
the next launch. Requested gameplay smoke remains skipped.

There are 97 code-span and eight data registrations. Campaigns use 6,690 C
instruction bytes each and prologues 6,652. Total verified C is 26,684 instruction
plus 27,176 data bytes, 53,860 (3.750529% of 1,436,064 file bytes).
Known ASM is 881,676 instruction bytes and 500,528 bytes remain unclassified.
The fresh listing audit bounds remaining ASM, including inline and launcher,
at 97.062398% to 98.106024%. Handwritten C inline instructions remain zero.

At 2026-12-02T03:00:33+01:00, whole-goal extrapolation is 23.3 to 150.4 continuous
work days, versus 23.5 to 150.4 at 2026-12-02T02:50:40+01:00. The broad rate is
(26,684-1,668) placed instruction bytes over elapsed time since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.437205 bytes/sec. The latest 384 bytes since
9d420c6 at 2026-12-02T02:50:57+01:00 give 0.666667 bytes/sec, including source,
ABI/entry tracing, review and all gates. Conservative rate is
min(latest,140/1316)=0.106383 bytes/sec. Known ASM is the lower numerator and
known ASM plus unclassified bytes the upper. These remain uncertain estimates.


Four complete voice callback installers are now C: the three 56-byte pair
entries 355dc/35614/3564c and the 68-byte selector 35684. The pairs try indices
1/2, 3/4 and 5/6 of the compatible eleven-word volatile array, retrying only
after the first failure. Only two failures return eight; any success returns
zero. The selector passes all callback bits to indices 7/8 for types 1/2,
returns zero/eight for the selected call and thirteen for any other type.
Its separate return epilogues remain exact.

Three pair probes were needed. Straight short-circuit C had different argument
ordering and branch layout. Explicit result/goto flow and an empty EDX identity
recover the initial move ordering, but the exact EAX-only callee contract lets
the compiler omit the original second EDX load. A conservative EAX/EDX clobber
contract restores that reload and all 56 bytes. This contract is ABI-safe even
though the actual primary setter leaves EDX unchanged. All three primary-setter
declarations use that same contract; alternate-setter declarations retain their
compatible EAX-only contract. The selector's first probe matches all 68 bytes.
No handwritten instructions are present.

Each exact full 27-record/five-segment object has 65 or 77 CODE bytes, two DATA
FLAT fixups with canonical array addends 4/8, 12/16, 20/24 or 28/32, and two
calls to the proper setter. Public boundaries are 0/56 or 0/68, followed by
nine unplaced companion bytes. Complete object bytes, record membership and
canonical declarations are pinned. The accepted independent DATA-block anchor
fixes all slots. Both identical 40-byte setter bodies must match their distinct
primary/alternate named entries and unique unsliced manifest placements, with
no intersecting loader writes. The old three single wrappers still require
the alternate entry. Review independently checked all sixteen original spans,
slot operands and call roles. A wrong second slot addend fails exact OMF;
substituting the identical other setter fails canonical target or pinned bytes.

Fresh acceptance passes all 426 qualifications and 109 C/header/object
snapshots. The isolated source-only C build matches all five pinned full
SHA-256s without originals, verifier or LE parser and uses the same seven
profiles. The NASM-enabled suite runs 366 tests with one optional C integration
skip, covered separately by the C build. Six new tests cover every fixed object
byte, record membership, declarations/addends, physical binding, slot and setter
roles, primary entry identity, complete bytes, bounds and all overlapping
four-byte loader writes. Slot-role fixtures stub accepted anchor helpers; actual
four-edition checks cover their full contexts. Compiler jobs are windowless,
serialized DOSBox Staging processes reaped before the next launch. Gameplay
smoke is skipped as requested.

There are 101 code-span and eight data registrations. Campaigns use 6,926 C
instruction bytes each and prologues 6,888. Total verified C is 27,628 instruction
plus 27,176 data bytes, 54,804 (3.816264% of 1,436,064 file bytes).
Known ASM is 880,732 instruction bytes and 500,528 bytes remain unclassified.
The fresh listing audit bounds remaining ASM including inline and launcher at
96.958475% to 98.039021%. Handwritten C inline instruction bytes remain zero.

At 2026-12-02T03:11:25+01:00, whole-goal extrapolation is 22.7 to 150.3 continuous
work days, versus 23.3 to 150.4 at 2026-12-02T03:00:33+01:00. The broad rate is
(27,628-1,668) placed bytes over elapsed time since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.448592 bytes/sec. The latest 944 bytes since 8993211
at 2026-12-02T03:00:34+01:00 give 1.450077 bytes/sec, including all probes,
ABI review, tests and gates. Conservative rate is min(latest,140/1316),
0.106383 bytes/sec. Known ASM is the lower numerator and known ASM plus
unclassified bytes the upper. These remain uncertain whole-goal estimates.


The complete 92-byte voice_support_35cbc startup callback is now C in all four
images. Its first 386-frame probe emits 88 entry/alignment bytes and uses MOVZX
for byte loads and casts. The same source with -4r -mf -s -ot -or -of+ emits the
original XOR/byte-load and AND sequences and matches all 92 original bytes. A
new explicit watcom-9.5b-frame profile pins those flags to the existing 95b
frontend and DOS4GW hashes; all seven prior profiles keep their exact flags.
The probe's temporary profile override is replaced by this named production
profile before fresh acceptance.

The raw module has 30 records/five SEGDEFs,105 CODE bytes, two EXTDEFs split 7/1,
LEDATA payloads 70/35 and eight exact fixups. Both publics are pinned at 0/96.
Only the complete 92-byte original routine is placed. The four-byte alignment
sequence and nine-byte forced-frame companion are unplaced. The C wrapper
zero-extends each selector, interprets configure results as unsigned bytes in
AL, returns their zero-extended error byte, maps installer failure to 8, and
clears the volatile startup state only on success. Review confirms a poisoned
upper EAX cannot leak into the returned byte error. The installer declaration
matches the accepted C definition, and the 300-byte callback uses its unsigned
EAX input and integer result as declared.

All globals come from independent complete DATA/BSS anchors: the prior full
voice DATA block fixes state at +200 and active byte at +1096 for campaigns or
+1084 for prologues; the full note initializer fixes selectors at base+621/+622.
Bounds, target-record widths and all intersecting loader writes are checked.
Complete 36/40/300/56-byte code hashes and unique unsliced manifest placements
independently fix the two configure entries, callback and installer. The CODE
callback is distinct from DATA operands. Review independently checks raw OMF,
all four image contexts and wrong-entry/byte-poison counterexamples.

Fresh acceptance passes 430 qualifications, 110 C/header/object snapshots and
the isolated source-only build's five full pinned SHA-256s without originals,
verifier or LE parser. All eight compiler profiles are checked. The NASM-enabled
suite runs 373 tests with one optional C integration skip covered by the separate
C build. Seven added tests cover the new profile's tool identities/isolation,
full fixed object records and malformed membership/declarations, exact CODE/DATA
roles, every byte of complete code anchors, unsliced canonical placements,
bounds and intersecting DATA/BSS loader writes. Placement fixtures stub accepted
DATA/note helpers; actual-image checks cover those full contexts separately.
DOSBox Staging compiler jobs are serialized/windowless and reaped before the
next launch. Gameplay smoke remains skipped as requested.

There are 102 code-span and eight data registrations. Campaigns use 7,018 C
instruction bytes each and prologues 6,980. Total verified C is 27,996 instruction
plus 27,176 data bytes, 55,172 (3.841890% of 1,436,064 file bytes).
Known ASM is 880,364 instruction bytes and 500,528 bytes remain unclassified.
The fresh audit bounds remaining ASM including inline and launcher at
96.917962% to 98.012901%. Handwritten C inline instruction bytes remain zero.

At 2026-12-02T03:35:25+01:00, whole-goal extrapolation is 23.0 to 150.2 continuous
work days, versus 22.7 to 150.3 at 2026-12-02T03:11:25+01:00. Broad rate is
(27,996-1,668) placed bytes over elapsed time since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.443905 bytes/sec. The latest 368 bytes since 5a59e1e
at 2026-12-02T03:11:26+01:00 give 0.255733 bytes/sec, including the larger
initializer research, profile investigation, review and all gates. Conservative
rate is min(latest,140/1316)=0.106383 bytes/sec. Known ASM is the lower numerator
and known ASM plus unclassified bytes the upper. These remain uncertain estimates.


The complete 56-byte dma_validate_channel is now C. The pinned Duke 3D Apogee
DMA_VerifyChannel provides the same two-status-variable flow, eight descriptor
records and error values. The first Watcom 9.5b-386 probe matches all 56 original
bytes after binding the two operands. Its signed guard excludes negative and
large positive channels before indexing, including INT_MIN and INT_MAX.
Unavailable channels 2 and 4 return -1/error 2; other valid channels return
zero/error zero. Out-of-range channels return -1/error 1. The volatile error
is written on every path. The existing producer and new consumer declare
compatible 32-byte descriptor structs. EBX and EDX are preserved.

The adaptation is from icculus/duke3d revision
f5145b2a745853fede7635d1a1704e69578809ea, source/audiolib/dma.c and dma.h.
Apogee/James R. Dose copyright and GPL-2.0-or-later notices are retained in the
C source. LICENSES/GPL-2.0.txt reproduces the upstream license verbatim; its
Git blob is 2f3289afb5656e59023a4e13e7fa45bf77a51fe9, matching the pinned remote.
A file-specific whitespace attribute preserves that license's trailing spaces
without weakening checks on source files. The scoped provenance/modification
record is in LICENSES/README.md. Full research copies retain the original notices.

The exact object has 27 records/five SEGDEFs and 59 CODE bytes, canonical publics
at 0/56 and two FLAT fixups. Only the complete original 56 bytes are placed;
the three-byte companion is unplaced. The full 256-byte CODE descriptor table
has its independently qualified e0831cc6... hash, unique unsliced placement and
no intersecting loader writes. The full 2372-byte DATA block hashes independently
fix the error at parent+120, with aligned stored-DATA bounds and no overlapping
loader write. The two original LE tuples are CODE/width4 at +27 and DATA/width2
at +46. Review independently checked all four images, raw object records and
wrong-object/neighboring-zero-slot counterexamples.

All 434 fresh qualifications and 111 C/header/object snapshots pass. The isolated
source-only C build matches all five full pinned SHA-256s using the same eight
profiles, without originals, verifier or LE parser. The NASM-enabled suite runs
379 tests with one optional C integration skip covered by the separate C build.
Six new tests cover fixed object bytes/membership/declarations, CODE/DATA roles,
every byte of both full target anchors, unique unsliced placement, bounds and
all intersecting four-byte loader writes. Synthetic placement fixtures stub
only the pinned-image/parser interface; actual-image checks cover all four
contexts separately. Compiler jobs remain windowless serialized DOSBox Staging
processes reaped before the next launch. Gameplay smoke remains skipped.

There are 103 code-span and eight data registrations. Campaigns use 7,074 C
instruction bytes each and prologues 7,036. Total verified C is 28,220 instruction
plus 27,176 data bytes, 55,396 (3.857488% of 1,436,064 file bytes).
Known ASM is 880,140 instruction bytes and 500,528 bytes remain unclassified.
The fresh audit bounds remaining ASM including inline and launcher at
96.893302% to 97.997002%. Handwritten C inline instruction bytes remain zero.

At 2026-12-02T04:09:00+01:00, whole-goal extrapolation is 23.5 to 150.2 continuous
work days, versus 23.0 to 150.2 at 2026-12-02T03:35:25+01:00. Broad rate is
(28,220-1,668) placed bytes over elapsed time since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.432972 bytes/sec. The latest 224 bytes since 1ff914c
at 2026-12-02T03:35:25+01:00 give 0.111166 bytes/sec, including the intervening
initializer/pitch research, source/licensing investigation, review and all gates.
Conservative rate is min(latest,140/1316)=0.106383 bytes/sec. Known ASM is the
lower numerator and known ASM plus unclassified bytes the upper. These remain
uncertain whole-goal estimates.


The complete 76-byte dma_error_message span is now generated by readable C.
Its recursive switch adapts Apogee DMA_ErrorString from the pinned Duke 3D
source, preserving copyright and GPL-2.0-or-later terms. The volatile cached
error has tracked writes of 0,1,2 from the accepted validator. The int argument
and pointer result use EAX. The compiler emits a 16-byte jump table before the
public at +16; a separate public at +76 starts an unplaced three-byte companion.
All 27 object records, five externals and eleven fixups are closed/pinned.
Six internal fixups select CODE: table targets +30,+49,+55,+61 and both table
dispatch operands. Five external operands select the independently anchored
DATA error slot and four message arrays, retaining two-byte LE target records.
The complete switch table, body and padding match all four pinned images.

Code/data attribution now handles explicit ordered disjoint data_ranges within
a CODE fragment and source offsets of sliced placements, while counting shared
overlap once. Its compiler-generated 16-byte table is C data, not instructions.
This change adds 60 instruction and 16 data bytes per image, or 240 instruction
and 64 data bytes across the four games. New tests mutate every fixed object
byte, membership, publics, internal targets and external declarations; test
wrong physical roles, missing/overflowing bases, malformed data ranges and
overlapping source slices. The target-role fixture explicitly stubs the parent
anchor primitives; their existing anchor tests and fresh real-image gates cover
the complete DATA parents and overlapping loader writes independently. An
independent reviewer decoded the raw object and all four original spans and
accepted the C/ABI, internal addends, CODE/DATA widths and honest attribution.

All 438 fresh qualifications and 112 C/header/object snapshots pass. The isolated
source-only C build matches all five pinned whole-file SHA-256s using eight
profiles, without originals, verifier or LE parser. The NASM-enabled suite runs
386 tests with one optional C integration skip covered by the separate build.
Two older attribution fixtures now declare explicit source offsets. Seven
new DMA switch/attribution tests pass. All compiler jobs were serialized,
windowless DOSBox Staging processes reaped before subsequent launches; gameplay
smoke remains skipped. The listing audit covers all placed assembly sources.

There are 104 code-span and eight data registrations. Campaigns use 7,134 C
instruction bytes each and prologues 7,096; each game uses 6,810 C data bytes.
Total verified C is 28,460 instruction plus 27,240 data bytes, 55,700
(3.878657% of 1,436,064 file bytes). Known ASM is 879,900 instruction
bytes and 500,464 remain unclassified. The fresh audit bounds remaining ASM
including inline and launcher at 96.866881% to
97.979875%. Handwritten C inline instruction bytes remain zero.

At 2026-12-02T04:47:07+01:00, whole-goal extrapolation is 24.2 to 152.2 continuous
work days, versus 23.5 to 150.2 at 2026-12-02T04:09:00+01:00. Broad rate is
(28,460-1,668) bytes over elapsed time since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.421178 instruction bytes/sec. Latest rate is 240 bytes
since af2843d at 2026-12-02T04:09:00+01:00, 0.104941 bytes/sec, including the
intervening failed port-reader/module/CPU/alignment research, documentation
checkpoint, source comparison, implementation, review and gates. The docs-only
b109c4e timestamp is not a new C progress anchor. Conservative rate is
min(latest,140/1316)=0.104941 bytes/sec. Known ASM is the lower numerator;
known ASM plus unclassified bytes the upper. These remain uncertain estimates.


The complete 277-byte music_runtime_error_message span is now generated by C.
The signed switch returns the voice-limit message for -1, success for 0, the
seventeen subsequent messages for 1..17 and the fallback for all other values,
including signed extremes. Unlike the DMA error switch, it has no cached-error
recursion. The int argument and pointer result use EAX. The accepted forced-frame
386 profile emits exactly the full span; its nineteen-entry jump table precedes
the public function at +76. The other public is at +280, following three
unplaced alignment bytes. Its nine-byte companion is also unplaced.

All 36 object records, four external/LEDATA/FIXUPP contexts and forty fixups are
closed/pinned. Twenty fixups select internal CODE addresses: nineteen table
destinations and the table dispatch. Twenty external operands select exact
message arrays within the independently pinned complete 4008-byte shared DATA
parent, preserving its canonical unsliced placement, texts and bounds. All DATA
targets use the original two-byte LE target records. The 76-byte table is C data,
giving 201 instruction and 76 data bytes per image, or 804 instruction and 304
data bytes across all four games. No instruction bytes are hidden in C arrays.

Independent review found a legitimate page continuation rejected by the initial
unique-address guard. Retail LAART000.DAT has forty logical roles encoded by
forty-one physical LE records: the operand at span+143 starts at page48+4095
and continues at page49-1, with identical DATA target 4200 and record width2.
The repaired check constructs each dword's exact canonical adjacent-page
projections, rejects duplicates/mismatches/wrong pages and requires all expected
projections. The switch alone opts into this check; older uniqueness rules are
unchanged. A page50/source-4097 forgery computes the same address but is rejected.
Review accepted the repair after independently checking all four pinned receipts.
The other images each have forty physical records. Logical and physical counts
are recorded separately. The first qualification failed as expected; fresh
acceptance followed the repair after that compiler pipeline was terminal.

All 442 fresh qualifications and 113 C/header/object snapshots pass. The isolated
source-only C build matches all five pinned whole-file SHA-256s using eight
profiles without originals, verifier or LE parser. The NASM-enabled suite runs
397 tests with one optional C integration skip covered by the separate build.
Five new switch tests mutate fixed records/declarations, all text bytes, field
roles, wrong addends, bases and overlapping attribution slices; six new projection
tests cover all four boundary offsets, either missing projection, duplicates,
source/target/operand/width mismatches, noncanonical pages, partial intersections
and invalid declaration extents. The text-role fixture stubs the established
parent-anchor helper; existing full-parent tests and real-image qualification
cover source identity, placement and loader writes independently. Compiler jobs
were serialized, windowless DOSBox Staging processes reaped before subsequent
launches. Gameplay smoke remains skipped.

There are 105 code-span and eight data registrations. Campaigns use 7,335 C
instruction bytes each and prologues 7,297; each game uses 6,886 C data bytes.
Total verified C is 29,264 instruction plus 27,544 data bytes, 56,808
(3.955813% of 1,436,064 file bytes). Known ASM is 879,096 instruction
bytes and 500,160 remain unclassified. The fresh audit bounds remaining ASM
including inline and launcher at 96.778370% to
97.922358%. Handwritten C inline instruction bytes remain zero.

At 2026-12-02T05:04:36+01:00, whole-goal extrapolation is 23.8 to 150.1 continuous
work days, versus 24.2 to 152.2 at 2026-12-02T04:47:07+01:00. Broad rate is
(29,264-1,668) bytes over elapsed time since 6698ad4 at
2026-12-01T11:06:55+01:00, 0.426780 instruction bytes/sec. Latest rate is 804 bytes
since b2b71ea at 2026-12-02T04:47:21+01:00, 0.776812 bytes/sec, including source
investigation, implementation, initial qualification, boundary diagnosis,
repair, independent reviews and all repeated gates. Conservative rate is
min(latest,140/1316)=0.106383 bytes/sec. Known ASM is the lower numerator;
known ASM plus unclassified bytes the upper. These remain uncertain estimates.


The complete six-byte errno_address getter and seventeen-byte
invalid_argument_error are now C, adding 23 instruction bytes per game and
92 across all four games. The getter returns the writable int pointer in EAX.
The caller invokes that exact entry, stores runtime errno 9 (EINVAL in the
recovered Watcom header), and returns -1. Its explicit EAX-only callee contract
matches the getter's saved-register behavior and existing int-pointer users.
The getter uses the established Watcom10.5 profile and the failure helper the
established Watcom9.01 profile. No handwritten instructions occur in either.

The full 26-record getter module pins the absolute operand at +1 and its
DATA/width4 LE tuple. The full 23-record failure module pins the single relative
operand at +1, public, external and original long segment-index encoding.
Neither span excludes padding or a companion. The failure span has no loader
writes. The getter's global is anchored independently through the complete
721-byte startup at the LE entry, its four full hashes and unique unsliced
manifest placement. The zeroing constructor at +494 loads BSS_END and BSS_START
through exact DATA tuples with widths4/2. Errno is BSS_END-39192, aligned and
inside cleared BSS in every layout; no loader write may intersect that word.
Independent review decoded all four images and accepted the C/ABI and anchor.
A neighboring zero word fails even if the declared value and getter fixup agree.

All 450 qualifications and 115 C/header/object snapshots pass. The isolated
source-only build matches all five pinned complete SHA-256s using eight profiles,
without originals, verifier or LE parser. Revalidation after resumption confirms
that every source/tool input and all five outputs still match that evidence.
The suite runs 405 tests with one optional C integration skip covered by the
separate C build. Eight new tests mutate both complete objects/declarations,
every startup byte, placement uniqueness/slices, constructor field roles and
membership, BSS extents and every overlapping four-byte loader write. Synthetic
fixtures explicitly stub the pinned image/parser boundary. The runtime header
confirmed EINVAL=9; a source comment was corrected after the first jobs exited,
then fresh qualification/build/audit/snapshots recorded the exact final source.
Compiler jobs were serialized windowless DOSBox Staging processes and reaped
before subsequent launches. Gameplay smoke remained skipped.

There are 107 code-span and eight data registrations. Campaigns use 7,358 C
instruction bytes each and prologues 7,320; each game uses 6,886 C data bytes.
Total verified C is 29,356 instruction plus 27,544 data bytes, 56,900
(3.962219% of 1,436,064 file bytes). Known ASM is 879,004 instruction
bytes and 500,160 remain unclassified. The audit bounds remaining ASM including
inline and launcher at 96.768242% to 97.915827%.
Handwritten C inline instruction bytes remain zero.

Source acceptance completed at 2026-12-02T05:49:10+01:00. Publication resumed at
2026-12-02T16:37:52+01:00 after the explicit user pause. At the actual acceptance
checkpoint, whole-goal extrapolation is 24.7 to 459.6 continuous work days,
versus 23.8 to 150.1 at 2026-12-02T05:04:36+01:00. Broad rate is
(29,356-1,668) bytes since 6698ad4 at 2026-12-01T11:06:55+01:00, 0.411198 bytes/sec.
Latest rate is 92 bytes since 6eeac99 at 2026-12-02T05:05:01+01:00, 0.034730
bytes/sec, including unsuccessful option/compiler-policy probes, anchor work,
review and repeated source gates. Conservative rate is min(latest,140/1316),
0.034730 bytes/sec. Known ASM is the lower numerator and known ASM plus
unclassified bytes the upper. The small accepted batch widens that upper bound.
The pause after acceptance is excluded rather than charged as restoration work.
The acceptance goal-active clock is 68182 seconds;
later estimates should use goal-active elapsed time to exclude explicit pauses.


The complete 81-byte find_environment_value is now C, adding 324 instruction
bytes across all four games. It caches the environment vector, rejects NULL
vector/name pointers, computes the name length and scans for a case-insensitive
prefix followed by '='. The stable-name/string precondition and zero comparison
prove the checked index is valid; the returned pointer supports empty values.
Packed four-byte pointer slots preserve the target representation, with stride
and alignment asserted. The length helper preserves all general registers except
EAX; the prefix comparator modifies EAX/EBX/EDX and preserves the live entry in
ECX. The saved name remains at EBP-4, cursor in EDI and length in ESI.

The initial Watcom9.01 486 profile emits 81 bytes but changes allocation and the
epilogue. The established 386 profile recovers LEAVE and emits 79. A single-load
condition and integer-associated return recover all original registers and the
81-byte length; only top/bottom block placement remains. One explicitly bounded
CFG-only probe follows that new evidence. Its bottom-tested source matches all
81 original bytes with three bound operands. No new compiler profile is needed.
The final model adds an unused nested-layout assertion; fresh production
compilation validates the exact 23-record object with that final source.

The DATA pointer operand at +11 retains object2/width2. Full per-edition
1336/1324-byte DATA parent hashes and unique unsliced placements identify the
zero-initialized pointer slot at +32. The length call at +24 selects the exact
25-byte helper at +124 inside the fully pinned 204-byte runtime_strings block.
The call at +40 selects the full66-byte already restored prefix comparator,
including its canonical C symbol/size contract. Both CODE blocks and the DATA
slot reject every intersecting loader write. Independent review decoded all
four images and accepted the pointer model, NULL/empty-value cases, ABI and
wrong-neighbor/wrong-interior counterexamples. Full probe sources, objects,
commands and resolved calls remain in work/environment-research/EVIDENCE.JSON.

All 454 qualifications and 116 C/header/object snapshots pass. The isolated
source-only build matches all five pinned whole-file SHA-256s using eight
profiles without originals, verifier or LE parser. The NASM-enabled suite runs
413 tests with one optional C integration skip covered by the separate build.
Eight new tests mutate every fixed module byte, declarations, field/call roles,
complete CODE/DATA anchor bytes, slices/uniqueness, bounds, initial pointer and
all intersecting loader writes. Synthetic anchor tests stub only the pinned
reference/parser boundary; caller-role tests explicitly stub the anchor helper.
Actual-image qualification checks all four contexts separately. Compiler jobs
were serialized windowless DOSBox Staging processes reaped before subsequent
launches. Gameplay smoke remained skipped.

There are 108 code-span and eight data registrations. Campaigns use 7,439 C
instruction bytes each and prologues 7,401; each game uses 6,886 C data bytes.
Total verified C is 29,680 instruction plus 27,544 data bytes, 57,224
(3.984781% of 1,436,064 file bytes). Known ASM is 878,680 instruction
bytes and 500,160 remain unclassified. The audit bounds remaining ASM including
inline and launcher at 96.732573% to 97.892824%.
Handwritten C inline instruction bytes remain zero.

At source acceptance 2026-12-02T17:01:47+01:00, whole-goal extrapolation is
25.1 to 150.0 continuous work days, versus 24.7 to 459.6 at the errno
acceptance on 2026-12-02T05:49:10+01:00. The broad rate is (29,680-1,668) bytes
over goal-active elapsed time since the 847-second clock anchor of6698ad4,
0.405853 bytes/sec. The latest 324 bytes use active elapsed time since the
68,182-second errno acceptance clock, 0.192285 bytes/sec. This includes all
intervening active investigation, publication, review and gates, while excluding
the explicit pause. The acceptance clock is 69867 active seconds.
Conservative rate is min(latest,140/1316)=0.106383 bytes/sec. Known ASM is the
lower numerator; known ASM plus unclassified bytes the upper. These remain
uncertain estimates; the larger accepted batch reduces the short-interval bound.


The complete 68-byte copy_floating_result is now C under the established
Watcom 9.01 386 profile, adding 272 instruction bytes across four games. It
honors alternate form, locates the NUL or exponent, trims general-format
fractional zeroes and the decimal point, then moves the suffix forward through
NUL. Its first direct C probe matches all 68 bytes with no helper calls, loader
relocations, new compiler flags or new OMF binding forms. The shared fmtstate.h
fixes flags/conversion at 0x14/0x15. Four complete original spans plus twenty
complete caller/producer spans match pinned images; the direct caller's call
resolves to this helper in every edition. Evidence is retained in
work/copy-float-result-research/EVIDENCE.JSON.

Independent review accepts the completed in-buffer formatter domain. The
40-byte scratch ends with a forced NUL at 39; leading spaces are skipped.
Finite fixed/exponential mantissas contain a point, so backward trimming stops
at that point even for zero. Special literals and '*' overflow output are
nonempty. Unsupported conversions bypass the helper. Destination never exceeds
suffix and each byte is read before overwriting, including safe forward overlap.
The original converter separately has a huge-precision signed-length overflow
path before this helper, e.g. INT_MAX general precision and zero. No global
capacity guarantee or unrelated converter fix is claimed by this replacement.

All 458 qualifications and 117 C/header/object snapshots pass. The isolated
source-only current build matches all five pinned whole-file hashes, with no
originals, LE parser or verifier. All 413 NASM-enabled tests pass, with one
optional C integration skip covered by that separate fresh build. Compiler
jobs used windowless DOSBox Staging and were reaped before subsequent launches;
gameplay smoke was skipped. The NASM-listing instruction audit remains separate
from whole-file C attribution.

There are 109 code-span and eight data registrations. Campaigns use 7,507 C
instruction bytes each and prologues 7,469; each game has 6,886 C data bytes.
Total C is 29,952 instruction plus 27,544 data bytes, 57,496
(4.003721% of 1,436,064 complete-file bytes). Known ASM is 878,408
instruction bytes and 500,160 remain unclassified. Remaining assembly including
inline and launcher is 96.702629% to 97.873513%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T17:34:33+01:00 gives whole-goal extrapolation of
25.5 to 150.0 continuous work days, versus 25.1 to 150.0 at the
environment lookup's actual acceptance 2026-12-02T17:01:47+01:00. The cumulative
rate (29,952-1,668) over active elapsed time since clock 847 is0.398445
bytes/sec. The latest 272 bytes over active time since clock 69,867 yield
0.138352 bytes/sec; the conservative rate min(latest,140/1316) is
0.106383. Acceptance clock is71833 active seconds. Intervening active
publication, tile-animation probes, review and gates are included; the explicit
user pause remains excluded. Known ASM supplies the lower numerator and known
ASM plus unclassified bytes the upper. These are uncertain linear estimates.

The same batch tested Build animateoffs from primary source commit
f3dce0a10bff90e1ed5cf8ec186b3731237a86da. All four original 144-byte spans and
sixteen DATA relocation roles match, but none of four bounded compiler probes
matches. Watcom 9.5b recovers registers/returns while retaining two longer LEAs
and delayed result initialization; a separately justified 486 retry is bytewise
unchanged. No C credit is assigned. The concise blocker is in
docs/C-RESTORATION-ATTEMPTS.md; full primary source, notices/license, commands,
objects and comparisons stay in work/tile-animation-research/.


The complete 38-byte heap_tail_size is now C under the established Watcom
9.01-386 profile, adding 152 instruction bytes across all four games. A direct
C model produces all 38 bytes after binding its three DATA operands. Reader and
writer tracing clarifies that HEAP_LAST_REGION is the free-list sentinel's
previous link, distinct from the region-list tail; the C global names the last
free block. A second compile changes only the semantic type/global names and
retains identical instructions. The final source additionally documents its
contract and renames the local pointer; fresh production compilation pins the
entire 23-record object from that source, with no added compiler flags.

The model returns zero for an empty region list. Otherwise it reads a live
last-free-block size word, adds its flat address and eight using unsigned32
wrapping, compares the program break, and returns the size only on equality.
An empty free list uses a static zero-sized sentinel. Independent review traces
allocate/release link maintenance, accepts pointer conversion and integer sum
under the pinned 32-bit Watcom representation, and confirms EAX return/EDX
preservation. No potentially out-of-bounds endpoint pointer is formed.

The complete 976-byte engine_data, 864-byte runtime_initialized_state and
2044-byte sound_driver_data parents are independently pinned per edition.
Unique unsliced placements, full hashes, adjacency and stored DATA bounds
select head at engine end-16, last-free link at initialized+24, and break at
sound+1988. All 32 initial cursor/sentinel bytes and exact three DATA loader
records at +0/+24/+28 are checked. Extra/overlapping, missing, duplicate or
wrong sentinel records fail. The adjacent next link at +28 has the same initial
pointer and relocation as the required previous link; selecting it is rejected.
The caller retains DATA operands at +3/+11/+24 with two-byte LE target records.

Eight new tests mutate every fixed OMF record byte, module boundaries,
declarations/publics, each caller role, every byte of all three complete DATA
parents, unique placement/slicing, extents, initial words, adjacency and all
loader writes intersecting the head, break or sentinel prefix. Anchor fixtures
stub only the pinned whole-file/parser/anchor-constant boundary; caller-role
fixtures explicitly stub target resolution. Four actual complete C spans,
twelve DATA operands and sixteen complete heap producer/consumer spans match
the independently pinned images. Raw evidence, two commands, source/object
hashes and complete records remain in work/heap-tail-research/EVIDENCE.JSON.

All 462 qualifications and 118 C/header/object snapshots pass. The fresh
isolated source-only build matches all five pinned hashes without originals,
verifier or LE parser. All 421 NASM-enabled tests pass, with one optional C
integration skip covered by the separate build. Compiler jobs use windowless
DOSBox Staging and are reaped before the next launch; gameplay smoke is skipped.
The listing audit remains separate from complete-file C attribution.

There are 110 code-span and eight data registrations. Campaigns use 7,545 C
instruction bytes each and prologues 7,507; each game has 6,886 C data bytes.
Total C is 30,104 instruction plus 27,544 data bytes, 57,648
(4.014306% of 1,436,064 complete-file bytes). Known ASM is 878,256
instruction bytes and 500,160 remain unclassified. Remaining assembly including
inline and launcher is 96.685895% to 97.862721%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T17:50:49+01:00 gives whole-goal extrapolation of
25.7 to 150.0 continuous work days, versus 25.5 to 150.0 at the
floating-trim acceptance 2026-12-02T17:34:33+01:00. The cumulative rate
(30,104-1,668) over active elapsed time since clock 847 is 0.395153 bytes/sec.
The latest 152 bytes over active time since clock 71,833 yield 0.155738
bytes/sec; conservative min(latest,140/1316) is 0.106383. Acceptance clock is
72809 active seconds. Intervening publication, research, integration,
review and gates are included; the explicit user pause remains excluded.
Known ASM supplies the lower numerator and known ASM plus unclassified bytes
the upper. These are uncertain linear estimates.


The complete 14-byte scan_floating_argument is now C under the established
Watcom 9.5b-386 profile, adding 56 instruction bytes across four games. It passes
NULL as the parser's end-pointer and stores its native ST0 double into the
caller's eight-byte slot. Independent review traces the NUL-terminated scanner
scratch, separate double destination, EBX/ECX/ESI/EDI/EBP preservation and one
x87 result. The wrapper holds the destination in EBX and stores/pops ST0 with
the original FSTP. It contains no handwritten instructions.

The initial Watcom 9.01-386 soft-float probe rejects the x87 return declaration
with E1121. Its partial 17-byte object is invalid and unused. The unchanged
source under the existing 9.5b-386 native profile emits all 14 original bytes.
No new compiler profile is added. All 28 OMF records are pinned after the
existing four-byte source-timestamp normalization. The sole fixup is the call
at +6. Later floating-support EXTDEF declarations have no fixups, addends,
instructions or additional production dependencies.

The call selects parser offset +589 inside the complete 1021-byte
runtime_float_3af65 CODE parent. Unique unsliced placement, full per-edition
hash, exact entry prologue and all four canonical DATA relocation records are
checked independently. Entry+1, parent entry, extra/overlapping writes, missing,
duplicate or altered records fail. Eight new tests cover every fixed OMF byte,
timestamp variance, boundaries, declarations/public, caller/interior roles,
every complete parent byte, placement/extents and every intersecting loader
write. Anchor fixtures stub only whole-file identity/parser/anchor constants;
caller-role fixtures explicitly stub target resolution.

Four complete C wrapper spans and twelve complete parser/callback/scanner
context spans match pinned images. The same batch preserves four full original
voice predicates and their DATA operands, with three failed compiler probes:
the 486 profile matches 22 body bytes but omits original two-byte padding; an
unplaced companion aligns at32 with ten LEA bytes, and the 386 profile changes
AND EAX,255 to MOVZX EAX,AL before aligning at20. Its three-probe budget is
exhausted. No partial voice span or C attribution is accepted. The concise
blocker is in docs/C-RESTORATION-ATTEMPTS.md; raw sources, commands, objects,
compiler logs and original comparisons are recorded in
work/scan-float-research/EVIDENCE.JSON and work/voice-idle-research/.

All 466 qualifications and 119 C/header/object snapshots pass. The fresh
isolated source-only build matches all five pinned hashes without originals,
verifier or LE parser. All 429 NASM-enabled tests pass, with one optional C
integration skip covered by that build. Compiler jobs use windowless DOSBox
Staging and are reaped before subsequent launches; gameplay smoke is skipped.
The listing audit remains separate from complete-file C attribution.

There are 111 code-span and eight data registrations. Campaigns use 7,559 C
instruction bytes each and prologues 7,521; each game has 6,886 C data bytes.
Total C is 30,160 instruction plus 27,544 data bytes, 57,704
(4.018205% of 1,436,064 complete-file bytes). Known ASM is 878,200
instruction bytes and 500,160 remain unclassified. Remaining assembly including
inline and launcher is 96.679731% to 97.858745%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T18:05:45+01:00 gives whole-goal extrapolation of
26.0 to 255.3 continuous work days, versus 25.7 to 150.0 at heap-tail
acceptance 2026-12-02T17:50:49+01:00. The cumulative rate (30,160-1,668) over
active elapsed time since clock 847 is 0.391062 bytes/sec. The latest 56 bytes
over active time since clock 72,809 yield 0.062500 bytes/sec; conservative
min(latest,140/1316) is 0.062500. Acceptance clock is 73705 active seconds.
Intervening publication, both compiler investigations, integration, review and
gates are included; the explicit user pause remains excluded. Known ASM supplies
the lower numerator and known ASM plus unclassified bytes the upper. These
remain uncertain linear estimates; this smaller accepted batch changes the
short-interval rate while the cumulative estimate moves much less.


The complete 71-byte reopen_stream is now C under the established Watcom
9.01-386 profile, adding 284 instruction bytes across four games. Its first
probe matches all 71 bytes after binding the list root and three calls. It
searches the registered list, sets errno 4 for an unknown slot, conditionally
closes a live slot, retains flag 0x4000 and reopens the same slot with sharing 0.
Shared packed stream/global declarations preserve the 26-byte slot and fields.
Independent review traces the close helper's EAX-only physical clobber, live
path/mode/slot registers, retained link, and open/failure slot cleanup.

All 23 OMF records and all four binding roles are pinned. The list operand
at +7 retains DATA object 2/width 4 and uses the existing independent initialized
DATA-to-BSS stream-root resolver. Calls at +16/+48/+64 select the canonical
qualified errno getter, internal close and handle-open C entries. No new
compiler profile or target-resolver rule is needed. Four complete C spans,
four list operands, twelve calls and twenty-four full callee/constructor/data
context spans match pinned images. Raw commands, source/object hashes, complete
records and resolved targets remain in work/reopen-stream-research/EVIDENCE.JSON.

Four new object/role tests mutate every fixed record byte, missing/duplicate/
trailing records, canonical declarations/public, neighboring roots/calls,
relocation role fields and C target symbols. Caller-role fixtures explicitly
stub only the established stream-global resolver; all three CODE roles use
the real canonical helper metadata. Existing stream-global anchor tests remain
in the suite.

The builder now checks nonempty compiler diagnostics for error/fatal messages
and nonzero error totals, in addition to successful batch status, before object
extraction or evidence. Seven regression tests include the captured late E1121
after a zero-error summary, missing/empty logs, fatal/count forms, clean and
warning paths, and a simulated OK status plus partial object. The actual prior
9.01 probe was marked FAILED and already rejected; no observed success-status
compiler failure is claimed. The initial explanation of that status was
corrected. After the first frozen run drained, the guard docstring was corrected
and the full gates repeated from the final tracked inputs. The functional unit
suite was not repeated for that docstring-only change.

Independent voice-alignment policy research reads pinned Open Watcom descendant
dc1725f92cab73f92deec27a8d18c70bd3c96cfc. The published procedure/extension
policies explain the existing 486/386 probes but predict no same-segment +24
boundary with the required AND extension. Historical override/module placement
remains unverified; no further compiler probe or C credit is assigned. The
concise blocker and detailed source links/hashes are retained in the attempts
document and work/voice-alignment-policy/EVIDENCE.md.

All 470 qualifications and 120 C/header/object snapshots pass from the final
inputs. The fresh isolated source-only build matches all five pinned hashes
without originals, verifier or LE parser. All 440 NASM-enabled tests pass, with
one optional C integration skip covered by the separate build. Compiler jobs
use windowless DOSBox Staging and are reaped before subsequent launches;
gameplay smoke is skipped. The listing audit remains separate from complete-file
C attribution.

There are 112 code-span and eight data registrations. Campaigns use 7,630 C
instruction bytes each and prologues 7,592; each game has 6,886 C data bytes.
Total C is 30,444 instruction plus 27,544 data bytes, 57,988
(4.037982% of 1,436,064 complete-file bytes). Known ASM is 877,916
instruction bytes and 500,160 remain unclassified. Remaining assembly including
inline and launcher is 96.648465% to 97.838582%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T18:29:35+01:00 gives whole-goal extrapolation of
26.2 to 149.9 continuous work days, versus 26.0 to 255.3 at floating-input
acceptance 2026-12-02T18:05:45+01:00. The cumulative rate (30,444-1,668) over
active elapsed time since clock 847 is 0.387357 bytes/sec. The latest 284 bytes
over active time since clock 73,705 yield 0.198601 bytes/sec; conservative
min(latest,140/1316) is 0.106383. Acceptance clock is 75135 active seconds.
Intervening publication, diagnostic work, policy investigation, integration,
review, initial gates and repeated final gates are included; the explicit user
pause remains excluded. Known ASM supplies the lower numerator and known ASM
plus unclassified bytes the upper. These remain uncertain linear estimates.


The complete 61-byte initialize_standard_streams is now C under the established
Watcom 9.01-386 profile, adding 244 instruction bytes across four games. Its
first probe reproduces the entire routine after binding the stream array,
allocator, BSS list root and stderr flag byte. Shared packed headers preserve
26-byte stream records and eight-byte list nodes. The allocator's physical
contract modifies EAX alone, preserving the cursor across the call.

Independent review traces BSS clearing and startup callback order. The five
initial flags are 1,2,2,3,2; slot 5 is zero within the 20-record array. Earlier
callbacks do not populate the records/root, and the dispatcher marks completed
callbacks. Valid original startup requires five successful eight-byte node
allocations: the allocator can return zero, and the original unconditionally
stores through its result. This replacement preserves that allocation-success
contract and does not claim new low-memory recovery.

The complete 23-record OMF shape and six binding roles are pinned. The array
operand at +3 retains DATA/width2, the allocator call is at +15, the two BSS root
operands at +24/+34 use width4, and stderr operands at +46/+53 use width2. The
existing independent initialized-array/end-marker and BSS-root resolvers are
reused. The new field rule selects base+2*26+13, byte 1 of stderr's flags dword.
The complete array proof bounds that byte and rejects intersecting loader writes.
Wrong neighboring slots/bytes, altered field roles and a different allocator
entry are rejected. No new compiler profile is added.

Four new tests mutate every fixed module byte and record boundary, declarations,
publics, all six operands and repeated groups, neighboring fields/slots, widths,
loader roles and canonical allocator identity. Caller-role fixtures explicitly
stub only the existing stream-global and standard-array resolvers; CODE target
metadata remains real. Full reference checks separately verify all four contexts.

Four complete C spans, twenty DATA operands, four calls and twenty-four complete
allocator/startup/data context spans match the pinned images. Each callback
table has 95 stored bytes plus one pointer byte supplied by the LE zero-filled
page tail. The evidence validates that stored extent, zero byte and complete
48-byte initializer table separately; it does not claim an unsliced 96-byte
stored placement. Commands, full objects, source hashes, flags and comparisons
remain in work/standard-stream-init-research/EVIDENCE.JSON.

All 474 qualifications and 121 C/header/object snapshots pass. The fresh
isolated source-only build matches all five pinned hashes without originals,
verifier or LE parser. All 444 NASM-enabled tests pass, with one optional C
integration skip covered by that build. All 121 compiler logs contain no errors.
Compiler jobs use windowless DOSBox Staging and are reaped before subsequent
launches; gameplay smoke is skipped. The listing audit remains separate from
complete-file C attribution.

There are 113 code-span and eight data registrations. Campaigns use 7,691 C
instruction bytes each and prologues 7,653; each game has 6,886 C data bytes.
Total C is 30,688 instruction plus 27,544 data bytes, 58,232
(4.054972% of 1,436,064 complete-file bytes). Known ASM is 877,672
instruction bytes and 500,160 remain unclassified. Remaining assembly including
inline and launcher is 96.621604% to 97.821259%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T18:49:32+01:00 gives whole-goal extrapolation of
26.4 to 149.9 continuous work days, versus 26.2 to 149.9 at stream-reopen
acceptance 2026-12-02T18:29:35+01:00. The cumulative rate (30,688-1,668) over
active elapsed time since clock 847 is 0.384447 bytes/sec. The latest 244 bytes
over active time since clock 75,135 yield 0.203843 bytes/sec; conservative
min(latest,140/1316) is 0.106383. Acceptance clock is 76332 active seconds.
Intervening publication, model tracing, integration, review and gates are included;
the explicit user pause remains excluded. Known ASM supplies the lower numerator
and known ASM plus unclassified bytes the upper. These remain uncertain linear
estimates from actual accepted checkpoints.


The complete shared stream-close helper is now C under Watcom 9.01-386,
adding 61 instruction bytes per game, 244 total. Both original entry thunks
remain assembly: first=0 at +0 and first=5 at +4 converge on the genuine
prologue at +9. Acceptance compares all 70 original bytes, retaining exactly
9 ASM bytes and qualifying the complete 61-byte prologue-to-RET function.
No thunk or partial-prefix bytes are credited to C.

The helper caches the next list node before closing the current stream and
increments its count for every active stream selected by the original flags
or unsigned address threshold. The entry arguments are within the 20-record
standard array. Address comparison uses unsigned integers across allocations;
the public close chain preserves EBX/ECX/EDX. Independent review accepted the
boundary, first=0/5 callers, packed layout and cached-next lifetime. The strict
23-record OMF form pins array/root operands at +7/+16 and close call +44.
Full-context DATA fixups at +16/+25 retain target widths 2/4; call +53 selects
the canonical close_stream entry. All loader pointers into the context select
entry +0; direct rel32 byte-pattern scans found no transfers into the context.
Four full 70-byte comparisons and 24 complete callee/data contexts are recorded
in work/close-runtime-streams-research/EVIDENCE.JSON. The initial generic probe
failed its undeclared binder; its emitted object is separately qualified by
the new strict binder, not counted as an accepted generic probe.

Manifest regeneration checks the original 70-byte composition while recording
the standalone 9/61-byte placements. Exact duplicate provenance is deduplicated;
distinct overlapping sources remain distinct. The regenerated manifest matches
all canonical invocations and placements and independently builds all five
assembly-mode hashes without the reference archive, verifier or LE parser.
Scratch gates were corrected for launcher reference layout and a stale count:
2,688 manifest records include 26 unused records; 2,662 are placed and audited.
These corrections changed no production source after the acceptance freeze.

All 478 qualifications and 122 C/header/object snapshots pass. All 457 tests
pass with one optional C integration skip covered by the separate isolated C
build. Its 863 frozen source/build inputs produce all five pinned complete
hashes without originals, verifier or LE parser. Eight compiler profiles are
unchanged. Windowless DOSBox jobs are serialized and reaped before the next
launch; gameplay smoke remains skipped.

There are 114 code-span and eight data registrations. Campaigns use 7,752 C
instruction bytes each; prologues use 7,714. Each game uses 6,886 C data bytes.
Total C is 30,932 instruction plus 27,544 data bytes, 58,476
(4.071963% of 1,436,064 complete-file bytes). Known assembly is
877,428 instruction bytes; 500,160 bytes remain unclassified. Remaining ASM,
including the launcher and inline, is 96.594742% to
97.803936%. Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T19:25:08+01:00 gives a whole-goal extrapolation of
26.9 to 149.9 continuous work days, versus 26.4 to 149.9 at initializer
acceptance 2026-12-02T18:49:32+01:00. Cumulative rate (30,932-1,668) since active
clock 847 is 0.377011 bytes/sec. Latest 244 bytes since active clock 76,332
yield 0.114232 bytes/sec; conservative min(latest,140/1316) is 0.106383.
Current acceptance clock is 78468 active seconds. Publication, research,
review, integration and corrected scratch gates are included; the explicit
user pause remains excluded. Known ASM supplies the lower numerator, with
unclassified bytes added for the upper. These are uncertain linear estimates
from actual accepted checkpoints, not a promised completion date.


The complete 21-byte initialize_runtime_callbacks is now C under the existing
Watcom 9.01-386 profile, adding 84 instruction bytes across four games. Two
function-pointer assignments emit the original direct stores and RET without
register clobbers. The input declaration matches the accepted scanner C. The
output formatter is declared only to take its address and is still assembly;
this source neither calls it through the opaque declaration nor claims C
attribution for its 215-byte body. Function pointers are asserted four bytes.

The closed 23-record OMF form pins four absolute operands at +2/+6/+12/+16.
They select DATA/width2, CODE/width4, DATA/width2, CODE/width4, respectively.
Independent anchors hash the complete 1336/1324-byte initialized DATA parent,
including adjacent callback slots +24/+28, and both complete handlers (215-byte
formatter and 14-byte scanner). Placements must be unique, unsliced and within
stored DATA or CODE. Existing slot loader records are required exactly; all
loader writes intersecting either CODE handler are rejected. Caller metadata
must agree with independently resolved addresses, classes and target widths.

Independent review accepted the source and identified a physical-page gap in
the local caller checks: moving a record to the next page with source-4096
preserved its flattened address. The caller now uses canonical page projection
validation. A regression passes the four normal records and rejects each
independently displaced record, with only synthetic oracle/layout/manifest
plumbing stubbed. Nine new tests also reject fixed-record/declaration changes,
neighboring slots, altered roles, missing/duplicate loader records, intersecting
writes, sliced/duplicate/shifted parents and changed scanner contracts. Review
accepted the correction. Full-reference evidence separately checks four spans,
sixteen canonical LE records and twelve complete DATA/handler contexts in
work/runtime-callback-init-research/EVIDENCE.JSON. The initial generic probe
failed its undeclared binder; the emitted object qualifies only through the
new strict binder and complete production gates.

All 482 qualifications and 123 C/header/object snapshots pass. The 466-test
suite passes with one optional C integration skip covered by the separate
isolated C build. All 864 isolated source/build inputs match the frozen tree;
all five complete output hashes match without originals, verifier or LE parser.
The eight compiler profiles and assembly manifest are unchanged. Compiler jobs
use windowless DOSBox Staging, with exited processes reaped before the next
launch; gameplay smoke is skipped.

There are 115 code-span and eight data registrations. Campaigns use 7,773 C
instruction bytes and prologues 7,735 each; each game uses 6,886 C data bytes.
Total C is 31,016 instruction plus 27,544 data bytes, 58,560
(4.077813% of 1,436,064 complete-file bytes). Known ASM is 877,344
instruction bytes; 500,160 bytes remain unclassified. Remaining ASM, including
inline and launcher, is 96.585495% to 97.797972%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T19:42:38+01:00 gives whole-goal extrapolation of
27.2 to 199.3 continuous work days, versus 26.9 to 149.9 at shared-close
acceptance 2026-12-02T19:25:08+01:00. Cumulative rate (31,016-1,668) since active
clock 847 is 0.373047 bytes/sec. The latest 84 bytes since active clock 78,468
yield 0.080000 bytes/sec; conservative min(latest,140/1316) is 0.080000.
Current acceptance clock is 79518 active seconds. Publication, tracing,
review, integration and gates are included; the explicit user pause remains
excluded. Known ASM supplies the lower numerator; unclassified bytes are added
for the upper. These remain uncertain linear estimates from accepted work.


A bounded engine/audio compiler investigation adds no new C attribution.
packet_checksum remains68 assembly bytes:95b4r natural source gives74, a
low-byte-write/compound source gives67 with changed registers, and9.01 4r
gives68 with a different short-argument prologue and allocation. The complete
56-byte music_operation_33908 also remains assembly:95b4r frame gives42,
386 frame with an identity retains the54-byte body and2-byte padding but
swaps base/index setup, and adding a cursor argument changes saved registers
and moves the next public. Both three-probe budgets are closed pending new
source or compiler-policy evidence. The attempts document records the first
meaningful differences and next hypotheses, without prefix or equal-length
acceptance.

Twelve complete original spans (four checksum bodies, four table initializers
and four note clear routines) and their canonical physical LE records match
the pinned outputs. A model of the table generator bounds all256 dword values
to16 bits, and send/receive callers sign-extend their16-bit checksum lengths.
Full objects, commands, source/tool identities, diagnostics and comparisons
remain in work/packet-checksum-research/EVIDENCE.JSON and
work/music-note-updates-research/EVIDENCE.JSON. Two setter probes were redundant
with the existing accepted music_operation_33940 registration, discovered after
probing; they are preserved as redundant diagnostics and add zero C credit.
Production sources, registrations, manifest and coverage are unchanged from
fc5bd220369e2acafede385bca64d1694d8d1452. Existing acceptance remains482 C
qualifications,466 tests with one optional skip, and five exact image hashes.
Remaining ASM including inline/launcher stays96.585495% to97.797972%.
The last accepted whole-goal estimate is27.2 to199.3 continuous work days at
2026-12-02T19:42:38+01:00. No new C acceptance rate is inferred from this
zero-delta investigation; its elapsed time belongs to the next acceptance
interval. Windowless compiler jobs were serialized and reaped; gameplay
smoke was skipped.


The complete 50-byte exit callback registrar (shared_library_2dc8e) is now C
under the established Watcom 9.01-386 profile, adding 200 instruction bytes
across four games. It always installs the dispatcher, even if registration
fails; on success it stores at the old count and increments it, returning zero.
At capacity it returns -1. The emitted function preserves EDX and contains no
handwritten instructions. The initial probe's undeclared generic binder fails;
its full 50-byte template is separately accepted by the new strict binder.

The signed comparison is safe for C indexing under the traced state contract:
startup clears the count to zero, registration indexes 0..31 and increments to
at most 32, and dispatch sets count to 32 before invoking callbacks, so recursive
registration fails. The full 721-byte startup and its exact physical BSS-zeroing
records prove the count and 32 four-byte slots lie in cleared BSS. The complete
44-byte dispatcher and 864-byte initialized DATA parent independently identify
the CODE entry, count/table and stored dispatcher slot at parent+32. All anchor
placements are unique, unsliced, bounded and fully compared. All seven direct
LE targets into count/table belong to those two routines; reference evidence
also excludes target starts up to three bytes before the count. This direct
target scan does not prove arbitrary computed pointers absent.

The closed 23-record OMF shape pins six absolute operands: stored dispatcher
+3 (DATA/width2), dispatcher CODE address +7 (CODE/width4), count +13/+22/+28
and table +35 (DATA/width4). Repeated count roles are grouped exactly. Physical
page/source projections are canonical, including caller, dispatcher, startup
constructor and stored dispatcher pointer. Reject missing/duplicate/displaced
records, unexpected direct aliases, intersecting BSS writes, neighboring slots,
shifted/sliced anchors, changed roles and constructor bounds. Nine new tests
cover these cases. Synthetic anchor fixtures stub only the established startup
checker; new interval, physical-record and anchor checks remain active. Full
reference evidence uses the real startup checker in every edition.

Independent review accepts the source, state precondition and verifier. The
tracked source adds an invariant comment and pointer/int width assertion to the
probe; fresh acceptance compiles that tracked source. Four complete registrar
spans, 24 caller LE records and twelve full startup/DATA/dispatcher contexts
are recorded in work/exit-callback-register-research/EVIDENCE.JSON.

All 486 qualifications and 124 C/header/object snapshots pass. All 475 tests
pass with one optional C integration skip covered by the separate isolated C
build. Its 865 frozen source/build inputs reproduce all five complete hashes
without originals, verifier or LE parser. Compiler profiles and assembly manifest
are unchanged. Windowless DOSBox compiler jobs are serialized and reaped before
the next launch; gameplay smoke remains skipped.

The separate 95-byte FPU port probe remains assembly after three rejected
variants (101/91/95 CODE bytes). Independent descendant-compiler policy research
identifies the ADD-versus-LEA input/result-register rule; its two LEAs still
use EAX even after register-only base copies. No flag-only retry is justified.
Details and pinned primary-source links are in C-RESTORATION-ATTEMPTS.md and
work/fpu-probe-codegen-policy/EVIDENCE.md. No compiler ran in that independent
policy investigation and no port-probe C bytes are credited.

There are 116 code-span and eight data registrations. Campaigns use 7,823 C
instruction bytes each and prologues 7,785; each game uses 6,886 C data bytes.
Total C is 31,216 instruction plus 27,544 data bytes, 58,760
(4.091740% of 1,436,064 complete-file bytes). Known ASM is 877,144
instruction bytes; 500,160 remain unclassified. Remaining ASM including inline
and launcher is 96.563477% to 97.783773%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T20:14:01+01:00 gives whole-goal extrapolation of
27.7 to 150.1 continuous work days, versus 27.2 to 199.3 at callback
initializer acceptance 2026-12-02T19:42:38+01:00. Cumulative rate (31,216-1,668)
since active clock 847 is 0.366810 bytes/sec. The latest 200 bytes since active
clock 79,518 yield 0.106213 bytes/sec; conservative min(latest,140/1316) is
0.106213. Acceptance clock is 81401 active seconds. Intervening failed
checksum/music-clear/port probes, redundant setter requalification, publication,
policy research, review, integration and gates are included. The explicit user
pause remains excluded. Known ASM supplies the lower numerator, adding
unclassified bytes for the upper. These remain uncertain linear estimates.


The complete 44-byte exit dispatcher (shared_library_2dc62) is now C under
Watcom 9.01-386, adding 176 instruction bytes across four games. It captures
the count, disables further registrations by setting it to 32, and calls the
registered prefix in reverse order. The original contract requires count 0..32
and callable entries in that prefix; it adds no new recovery for invalid or
reentered shutdown state.

The source traverses the byte representation of the whole 32-element array,
using &array rather than a pointer to its first four-byte element. Offsets are
bounded 0..124 after decrement and remain aligned to actual function-pointer
elements; the cast reads the matching object type. The local signed index
decreases only from 1..32, without overflow. Callback declarations agree with
the registrar's void(void) function-pointer type. Register-only identities
retain the EAX target and EBX index and emit no handwritten instructions.
The target is captured before decrementing the index and calling it.

Three initial probes emit 35 bytes (one counter/memory-indirect call),48 bytes
(ECX index copied to EBX), and 44 bytes with DEC scheduled before the target
load. The integrator budgets one additional probe for that observed ordering
mismatch: moving the existing target identity to the capture statement emits
the exact 44-byte sequence. There are no new flags, post-extraction instruction
rewrites, reordered slices or prefix credit. Commands and all four raw objects
remain under work/exit-callback-dispatch-research/.

The strict 23-record OMF module pins count operands +4/+12 and callback-table
operand +32, all DATA/width4. Qualification reuses the independent complete
startup, initialized DATA and registration state anchors. Review accepts the
C traversal and ABI, then identifies a local dispatcher-only evidence gap:
changing the registrar's INC to DEC preserved its old placement/alias checks.
The shared state anchor now compares all 50 bound registrar bytes and its six
canonical physical records as well. Regressions stub synthetic identity and
startup plumbing, mutate each registrar byte, explicitly change INC to DEC,
and displace each of its six records to a wrong page. Full-reference checks
separately use the real startup checker. The reviewer accepts the correction.

Five new tests reject altered module bytes, declarations, equal-size third-
probe ordering, grouped field roles, changed targets, missing/duplicate/wrong-
page records and the registrar mutations. All 14 exit-specific tests pass.
Four complete dispatcher spans, twelve caller LE records and twelve complete
startup/DATA/registrar contexts match in
work/exit-callback-dispatch-research/EVIDENCE.JSON. Its evidence uses the fresh
acceptance compile of the tracked source. The initial generic probe reports
an undeclared binder, not accepted production qualification.

All 490 qualifications and 125 C/header/object snapshots pass. The 480-test suite
passes with one optional C integration skip covered by the separate isolated C
build. Its 866 frozen source/build inputs reproduce all five complete hashes
without originals, verifier or LE parser. Compiler profiles and the assembly
manifest are unchanged. Windowless DOSBox jobs are serialized and reaped before
the next launch; gameplay smoke is skipped. A scratch snapshot count update
temporarily changed an unrelated strlen interior offset from124 to125; it was
corrected to124 before that check ran, without changing production inputs.

There are 117 code-span and eight data registrations. Campaigns use 7,867 C
instruction bytes each; prologues use 7,829. Each game has 6,886 C data bytes.
Total C is 31,392 instruction plus 27,544 data bytes, 58,936
(4.103995% of 1,436,064 complete-file bytes). Known ASM is 876,968
instruction bytes and 500,160 remain unclassified. Remaining assembly including
inline and launcher is 96.544101% to 97.771278%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T20:32:10+01:00 gives whole-goal extrapolation of
27.9 to 149.8 continuous work days, versus 27.7 to 150.1 at registration
acceptance 2026-12-02T20:14:01+01:00. Cumulative rate (31,392-1,668) since active
clock 847 is 0.364073 bytes/sec. Latest 176 bytes since active clock 81,401 yield
0.161616 bytes/sec; conservative min(latest,140/1316) is 0.106383.
Acceptance clock is 82490 active seconds. Publication, all four probes,
review, integration and gates are included; the explicit user pause remains
excluded. Known ASM supplies the lower numerator, adding unclassified bytes
for the upper. These remain uncertain linear estimates from accepted work.


The complete 40-byte generic list insertion helper (shared_library_2dbe0) is
now C under the established Watcom 9.5b-386 profile, adding 160 instruction
bytes across four games. It appends a record through generic previous/next
offsets: clear next, capture old tail, store previous, update old-tail next
or external head, then store the new tail. Eight former unclassified db alignment bytes become verified C instruction
bytes; the remaining 152 come from known ASM. The source uses no restrict and
retains that observed read/write order. Packed four-byte pointer slots have
byte alignment, asserted through their containing layout.

Independent high-effort ABI review checks all seventeen direct calls in six
assembly source files (2/4/3/1/4 plus three task-sort sites). The original fourteen audio calls pass record in EAX, tail slot in
EDX, head slot in EBX, previous offset 4 in ECX and next offset 0 on the stack.
Three task-sort calls additionally swap endpoint roles with previous0/next4
for empty/prepend cases; their append case uses previous4/next0.
Each edition resolves every call to entry+0. The callers use heap or assembly-
defined records with strides 0x8c/0x54/0x1c/0x28 and 32-byte task records, leaving room for both link
fields, and review finds no conflicting C declarations for those slots. The
emitted function preserves ESI and consumes the fifth argument with RET 4.
Task allocation requests 32 bytes and rejects NULL, initialization clears both
endpoints, and removal unlinks before freeing; twelve full lifetime contexts
also match the references.
Register-only identities materialize the previous-field address and retain
the next offset in ESI without handwritten instructions.

The first 9.01 probe uses an EBP frame and different allocation. The 9.5b-386
probe eliminates the frame but reloads into EBX/adds instead of the original
ESI/LEA branch. A next-offset identity fixes that branch while folding the
earlier previous-field address. One integrator-budget extension materializes
that address through an existing register-only identity form; the fourth probe
emits the exact 38-byte body plus two compiler alignment bytes. The closed
25-record OMF form pins 41 CODE bytes and both publics: insertion starts at 0,
the companion starts at 40. Only the full 40-byte original span is returned and
placed; the companion RET is unplaced and earns zero credit. This is the full
compiler-bounded function and its original padding, without instruction
rewriting or arbitrary prefix acceptance.

Five new tests mutate every fixed module byte and record boundary, including
the companion RET and public offset, using recomputed checksums. Only four
source-timestamp bytes may vary; other timestamp record fields remain pinned.
External/fixup records, altered padding and shifted companion boundaries fail.
Reference fixtures reject every loader write intersecting the complete span;
attribution tests credit exactly 40 bytes per game and zero for the companion.
All five tests pass. Review accepts source, ABI, layouts and extraction.

Four complete 40-byte original spans and twenty-four complete caller contexts match.
All 68 direct calls across four games select entry+0; rel32 byte-pattern scans
find no interior transfers and no LE CODE pointers target the helper. No LE
writes intersect its code. Evidence and all four compiler probes remain in
work/list-insert-research/EVIDENCE.JSON. Its accepted object is from the fresh
current-source qualification; the generic initial probes were unqualified.

All 494 qualifications and 126 C/header/object snapshots pass. The 485-test suite
passes with one optional C integration skip covered by the separate isolated C
build. Its 867 frozen source/build inputs reproduce all five complete hashes
without originals, verifier or LE parser. Eight compiler profiles and the
assembly manifest are unchanged. Windowless DOSBox jobs are serialized and
reaped before the next launch; gameplay smoke remains skipped.

There are 118 code-span and eight data registrations. Campaigns use 7,907 C
instruction bytes each; prologues use 7,869. Each game has 6,886 C data bytes.
Total C is 31,552 instruction plus 27,544 data bytes, 59,096
(4.115137% of 1,436,064 complete-file bytes). Known ASM is 876,816
instruction bytes; 500,152 remain unclassified. Remaining assembly including
inline and launcher is 96.526518% to 97.759918%.
Handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T20:55:18+01:00 gives whole-goal extrapolation of
28.2 to 149.8 continuous work days, versus 27.9 to 149.8 at exit dispatch
acceptance 2026-12-02T20:32:10+01:00. Cumulative rate (31,552-1,668) since active
clock 847 is 0.359909 bytes/sec. Latest 160 bytes since active clock 82,490 yield
0.115191 bytes/sec; conservative min(latest,140/1316) is 0.106383.
Acceptance clock is 83879 active seconds. Publication, four probes,
caller tracing, the additional alias/caller investigation after the first gate
completion, extended review, integration and gates are included; the explicit user
pause remains excluded. Known ASM supplies the lower numerator, adding
unclassified bytes for the upper. These remain uncertain linear estimates.


A compiler investigation adds no C attribution. Generic list removal remains
90 assembly bytes. Four complete originals and sixteen complete caller contexts
match, with 36 direct calls to entry+0 and no intersecting loader writes. The
new packed-slot/9.5b-386 baseline compiles cleanly to 98 bytes. Three subsequent
hint variants emit 91/97/89-byte partial objects but fail compilation with E1122
for the EBP pragma after an earlier zero-error summary. Their sizes were first
discussed as raw diagnostics before checking the logs. That interpretation is
corrected: they are rejected compilations, not near-qualified candidates. The
existing production guard rejected each; no rejected object was integrated.

A legal fifth-parameter variant compiles cleanly to 94 bytes. A separate volatile
pointer member/plain snapshot form produces the identical 94 bytes, still lacking
the original EBP allocation and volatile stack reload. Independent research pins
Open Watcom descendant dc1725f92cab73f92deec27a8d18c70bd3c96cfc: correctly tagged
volatile operands cannot be scoreboard-forwarded, and EBP is fixed for pragma
inputs. Those rules cannot establish the older 9.5b loss point. The four-job
cycle and two-job policy follow-up are closed pending new period/source evidence.
All outcomes, batch statuses and actual compiler-guard results are in
work/list-remove-research/EVIDENCE.JSON; pinned policy and clean negative
follow-up are in work/list-remove-volatile-policy/EVIDENCE.md.

A separate dual-register port-pair hypothesis tests the previous ADD/LEA
policy. The pinned 9.5b compiler rejects its __int64 declaration with E1009 and
its width assertion with E1020, producing no object. It earns no code credit
or ABI conclusion. The scratch diagnostic reader was repaired to check for
an object before reading it; the production guard is unchanged. No further
spelling/flags sweep ran. Its rejection is recorded in
work/fpu-port-pair-research/EVIDENCE.JSON.

Production source, registrations, manifest and coverage are unchanged from
1cea282952470369cbcc9bbb438c0f7e2e2450ac. Existing acceptance remains 494 C
qualifications, 485 tests with one optional skip, and five exact image hashes.
Remaining ASM including inline and launcher stays 96.526518% to 97.759918%.
The last accepted whole-goal estimate remains 28.2 to 149.8 continuous work days
at 2026-12-02T20:55:18+01:00. No new C acceptance rate is inferred from these
zero-delta investigations; their elapsed time belongs to the next accepted
interval. Windowless compiler jobs were serialized and reaped; gameplay
smoke was skipped.


The complete 79-byte binary64 exponent-splitting helper is now C in all four
images, adding 316 C instruction bytes. The separate watcom-9.01-386-native
profile uses -3r -ms -fpi -s -or with the same pinned 9.01 frontend and code
generator. Existing software profiles keep -fpc. The first 9.5b-386 probe
emitted 89 bytes without the original EBP frame; the frame profile emitted
82 bytes with EBP first and a different epilogue. The third diagnostic probe
used process-local native 9.01 flags and emitted all 79 matching bytes. Only
then was the distinct production profile introduced; experimental output was
never attributed to the existing software profile.

The helper takes a stack double and pointer, preserves GPRs, returns one x87
ST0 value and removes 12 argument bytes. A size-asserted little-endian binary64
union exposes four 16-bit words. For ordered nonzero input it extracts the
11-bit exponent, subtracts 1022 and replaces the exponent field with 0x3fe.
The masked value is nonnegative during the signed shift, with no overflow.
This private operation does not normalize subnormals like general frexp.
The formatter excludes zero and masked unordered comparisons before calling,
and converts negative values with FCHS. A rel32 E8/E9/long-Jcc byte-pattern
scan finds one entry call per image; no LE CODE pointers into the helper or
intersecting loader writes exist. Four complete 539-byte caller contexts and
all four pinned identities are retained in scratch. Independent high-effort
review accepts the representation, precondition and native return ABI.

Strict extraction pins all 23 checksummed OMF records, the complete CODE span,
zero public offset, two unused support EXTDEFs and no FIXUPP. It performs no
instruction rewriting and no linking of those unreferenced symbols. Five
new tests reject every fixed record-byte mutation, changed boundaries/publics,
added support externals/fixups and every overlapping four-byte LE write; they
also pin the complete 316-byte attribution. The additional profile test checks
flags, both tool identities, missing-tool preflight and unchanged soft profiles.

All 498 qualifications and 127 current-source compiler objects pass. The
491-test suite passes with one optional C integration test skipped; a separate
fresh isolated C build covers all nine actual profiles and matches all four
games plus launcher, with neither originals nor verifier/parser available.
Its 868 build inputs are frozen, and a fresh NASM-listing audit covers all
2,662 placed invocations. No DOSBox gameplay smoke tests were run; compiler
jobs ran windowlessly and synchronously reaped before the next launch.

There are 119 code and eight data replacements. Campaigns use 7,986 C
instruction bytes and prologues 7,948, each with 6,886 C data bytes. Across
all five files there are 31,868 C instruction bytes plus 27,544 C data bytes,
59,412 total (4.137142% of 1,436,064 whole-file bytes).
Known ASM is 876,500 bytes and unclassified bytes remain 500,152. Remaining
ASM including inline and launcher is 96.491730% to
97.737483%; handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T21:42:44+01:00 gives an approximate entire-goal estimate
of 28.8 to 149.8 continuous work days, versus 28.2 to 149.8 at list
insertion acceptance on 2026-12-02T20:55:18+01:00. The cumulative accepted
rate (31,868 - 1,668) since active clock 847 is 0.351666 bytes/sec.
Latest 316 bytes since active clock 83,879 yield 0.111072 bytes/sec;
conservative min(latest, 140/1316) is 0.106383. Acceptance active clock is
86724 seconds. This includes intervening failed removal/port research,
previous publication, present research/review and full gates; the explicit
user pause remains excluded. Known ASM supplies the lower numerator and
known ASM plus unclassified bytes the upper. These are uncertain linear
extrapolations of accepted work, not calendar deadlines.


The complete exponential and power stack wrappers are now C, adding 112 C
instruction bytes across four games: 12 and 16 bytes per image. The initial
native 9.01 exponential probe emitted 15 bytes with an EBP frame. Established
Watcom 9.5b-386 emitted the exact ESP-based load, call and RET 8 sequence.
A third probe with conservative six-GP clobber declarations stayed exact.
The first companion power probe emitted both stack loads, call and RET 16
exactly. No inline instructions or instruction rewriting were introduced.

Exponential loads the stack binary64 value into ST0. Power loads exponent
from stack+12 before base from stack+4, giving base ST0 and exponent ST1.
Both call the existing assembly native routine, leave one result in ST0 and
remove their stack arguments. Declarations conservatively permit EAX, EBX,
ECX, EDX, ESI and EDI clobbers; they make no unproven transitive preservation
claim. EBP is preserved by the native callees. Eight complete reference spans
and their canonical targets match; full 164-byte exponential and 293-byte
power callee contexts are retained. No inbound rel32 E8/E9/long-Jcc byte
patterns or LE CODE pointers were found for these wrappers. This negative
scan does not imply a disassembly proof or alter complete-span attribution.

The strict per-role extractor pins all 28 checksummed OMF records, including
one zero-addend FLAT-frame call at operand 5 or 9 and the complete CODE public
at zero. It permits only the canonical public/external/definition/target
combination and recorded unused support externals. Added linker work, altered
publics, records or bytes fail; only four source-timestamp bytes may vary.
Four new tests challenge all fixed bytes and record boundaries, declarations,
extra externals/fixups, every intersecting four-byte LE write and relative
target identity, and pin the full 112-byte attribution. The synthetic reference
fixture stubs LE parsing/layout and a one-byte target; full canonical callee
evidence comes from the pinned-image comparisons, not that fixture. Independent ABI and
verifier review accepts the frozen sources and exact forms.

All 506 qualifications and 129 current-source compiler objects pass. The
495-test suite passes with the optional C integration test skipped; a separate
fresh isolated C build covers all nine profiles and matches all five complete
hashes. Its 870 source/build inputs exclude originals and verifier/parser.
A fresh NASM-listing audit covers all 2,662 placed invocations. Windowless
compiler jobs ran serially and were reaped; no gameplay smoke tests ran.

There are 121 code and eight data replacements. Campaigns use 8,014 C
instruction bytes and prologues 7,976, each with 6,886 C data bytes. The
five-file totals are 31,980 C instruction bytes plus 27,544 C data bytes,
59,524 total (4.144941% of 1,436,064 whole-file bytes).
Known ASM is 876,388 bytes; unclassified bytes remain 500,152. Remaining
ASM including inline and launcher is 96.479400% to
97.729532%; handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T21:56:58+01:00 gives an approximate entire-goal
estimate of 29.0 to 149.8 continuous work days, versus 28.8 to 149.8
at binary64-split acceptance 2026-12-02T21:42:44+01:00. The cumulative
accepted rate (31,980 - 1,668) since active clock 847 is 0.349494 bytes/sec.
Latest 112 bytes since active clock 86,724 yield 0.131148 bytes/sec;
conservative min(latest,140/1316) is 0.106383. Acceptance active clock
is 87578 seconds. Previous publication, new probes, integration,
review and complete gates are included; the explicit user pause is excluded.
Known ASM supplies the lower numerator, with unclassified bytes added for the
upper. These remain uncertain linear extrapolations, not calendar deadlines.


The complete 70-byte format-flag scanner is now C under the established
Watcom 9.01 profile, adding 280 C instruction bytes across four games. It
is compiled in the same translation unit as the already accepted 250-byte
specifier parser. The first combined probe emits all 320 original bytes
exactly, including the internal call and shared predecessor return.

The scanner clears flags, consumes '-', '#', '+', space and '0', and returns
the first unrecognized format character. Plus sets mask 0x04 then clears 0x02;
space sets 0x02 only when 0x04 is clear. Zero sets padding to '0'. Memory operations
retain the original order, with no restrict or speculative alias promises.
The source retains the existing compatible EAX/EDX flag-scanner declaration,
return in EAX and EAX-only clobber contract, with the shared typed state header.
Independent high-effort review checks the formatter's EAX/EDX/EBX arguments,
existing vararg cursor and arithmetic semantics, aliasing and flag sequencing.

The 629-byte object has 23 exact checksummed records, LEDATA chunks at 0/171,
publics at 0/250 and no externals/fixups. The call operand at 16 targets 250;
the short JNE at 311 lands on the RET at 249, after the predecessor's POPs.
The scanner is its entire compiler-bounded 70-byte procedure despite sharing
that RET. Strict extraction validates the entire module before selecting the
250-byte or 70-byte procedure; there is no synthetic anchor, added instruction,
arbitrary prefix, instruction rewriting or fallback. The previous zero-addend
external-call template is replaced by the compiler-resolved internal call.
Both production registrations use the same source and header. Two fresh
compilations produce identical complete object modules.

Qualification additionally requires each whole 320-byte reference context,
the canonical 250/70-byte layouts and placements, exact edition call/shared-
return declarations, adjacency, RET byte and all intersecting loader writes.
It records both procedure offsets, internal call operand and shared return.
Eight procedure qualifications cover four such full contexts. A rel32 byte-
pattern scan finds only the parent call to scanner entry; no LE CODE pointers
into the scanner exist. Five new tests mutate every module record byte and
boundary, every full-context byte, slices, offsets, duplicate placements,
call declarations and overlapping LE writes, and prove no attribution overlap.
Synthetic context fixtures stub LE parsing and reference identity; actual
canonical bytes/placement evidence comes from pinned-image qualification.

All 510 qualifications and 130 current-source compiler objects pass. The
500-test suite passes with one optional C integration test skipped; the
separate fresh isolated C build covers all nine profiles and matches all
five complete hashes. Its 870 source/build inputs exclude originals and the
verifier/parser. A fresh NASM-listing audit covers 2,662 placed invocations.
Compiler jobs run windowlessly, serially and are reaped before the next;
no DOSBox gameplay smoke tests were run.

There are 122 code and eight data replacements. Campaigns use 8,084 C
instruction bytes and prologues 8,046, each with 6,886 C data bytes. Across
all five files this is 32,260 C instruction bytes plus 27,544 C data bytes,
59,804 total (4.164438% of 1,436,064 whole-file bytes).
Known ASM is 876,108 bytes and unclassified bytes remain 500,152. Remaining
ASM including inline and launcher is 96.448576% to
97.709653%; handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T22:14:30+01:00 gives an approximate whole-goal
estimate of 29.1 to 149.7 continuous work days, versus 29.0 to 149.8
at native-wrapper acceptance 2026-12-02T21:56:58+01:00. Cumulative accepted
rate (32,260 - 1,668) since active clock 847 is 0.348496 bytes/sec. Latest 280
bytes since active clock 87,578 yield 0.266160 bytes/sec; conservative
min(latest,140/1316) is 0.106383. Acceptance active clock is 88630
seconds. Previous publication, new source investigation/probe, integration,
review and complete gates are included; the explicit user pause is excluded.
Known ASM supplies the lower numerator, with unclassified bytes added for
the upper. These are uncertain linear extrapolations, not calendar deadlines.


The complete allocation-pointer (37 bytes) and release-pointer (46 bytes)
helpers are now C, adding 332 instruction bytes across four games. The new
watcom-9.5b-386-stack profile uses -3r -mf -ot -or with the existing pinned
9.5b/DOS4GW pair. It retains automatic stack checking; established profiles
keep -s. The compiler emits PUSH 8/CALL __CHK or PUSH 12/CALL __CHK itself. No
handwritten instructions, fake stack effects or manual prefix are introduced.

The first experimental 9.01 stack-enabled allocation probe emits 37 bytes but
jumps to a shared epilogue at byte 29 instead of original POP EBX/RET. The
9.5b speed profile duplicates that epilogue and matches all 37 bytes. The first
release probe emits 41 bytes without an EBX snapshot. A register-only identity
restores 46 bytes but moves the EAX argument copy before the null guard, first
differing at byte 17. A second EBX identity conservatively clobbers EAX after
the guard, deferring that copy and reproducing all 46 original bytes. The
release three-variant budget is closed. Experimental flag overrides were
process-local and labeled separately; no accepted profile was silently changed.

Allocation takes EAX slot/EDX size, returns -1 without touching the slot on
failure, otherwise stores the allocation and returns 0. Its unsigned-long
allocator declaration matches existing C declarations. Release reads a pointer,
returns -1 on null, otherwise frees it before clearing the slot and returning 0.
Both preserve all GP registers except EAX. The stack probe swaps EAX with its
argument, calls the stack-limit check, restores EAX and consumes its argument.
Full stack-probe/limit and allocator/release contexts, four full audio dispatch
caller spans covering 16 direct calls, and all eight helper spans are retained.
The rel32 E8/E9/long-Jcc byte-pattern scan finds entry-only callers, and no
LE CODE pointers into the helpers. Callers use aligned globals, outside the
allocations being released, within the four virtual DATA extents.

Tracing finds STATE_1F90 at sound_driver_data+0x20. That initialized C data
region was previously modeled as a 28-byte zero array. It is refined into a
four-byte void* audio_records field plus 24 zero bytes, preserving the complete
2044-byte data object and every original byte. This makes the helper's void**
access valid for the declared C object. The other slot is an assembly BSS
pointer global with no C data overlap. Pointer, long and int widths are pinned.
Independent high-effort review checks pointer effective type, lifetime, helper
and implicit-check ABI, transitive clobbers and empty register identities.

Each strict 27-record OMF form pins the complete CODE span, stack-size immediate,
public at 0, __CHK as external 1, allocator/release as external 2 and exactly two
zero-addend FLAT rel32 fixups at 6/16 or 6/31. Binding requires both canonical
symbols/definitions/target sources; extra linker work or altered records fail.
Only four source-timestamp bytes may vary. Four new helper tests mutate fixed
record bytes and boundaries, either declaration, extra externals/fixups and
all overlapping loader writes; synthetic fixtures stub LE parsing/layout and
one-byte callees. Actual target proof comes from pinned reference qualification.
A new profile test pins flags/tool hashes, missing-profile preflight and
unchanged established -s profiles.

All 518 qualifications and 132 current-source compiler objects pass. The
505-test suite passes with one optional C integration test skipped; a separate
fresh isolated C build covers all ten profiles and matches all five complete
hashes. Its 872 source/build inputs exclude originals and verifier/parser.
The refined data object still contributes 2044 bytes per game and no added
C data credit. A fresh NASM audit covers 2,662 placed invocations. Compiler
jobs run windowlessly, serially and are reaped; no gameplay smoke tests run.

There are 124 code and eight data replacements. Campaigns use 8,167 C
instruction bytes and prologues 8,129, each with 6,886 C data bytes. Across
all five files there are 32,592 C instruction bytes plus 27,544 C data bytes,
60,136 total (4.187557% of 1,436,064 whole-file bytes).
Known ASM is 875,776 bytes; unclassified bytes remain 500,152. Remaining ASM
including inline and launcher is 96.412027% to
97.686082%; handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T22:44:07+01:00 gives an approximate entire-goal
estimate of 29.4 to 149.7 continuous work days, versus 29.1 to 149.7
at format-module acceptance 2026-12-02T22:14:30+01:00. The cumulative accepted
rate (32,592 - 1,668) since active clock 847 is 0.345288 bytes/sec. Latest 332
bytes since active clock 88,630 yield 0.186832 bytes/sec; conservative
min(latest,140/1316) is 0.106383. Acceptance active clock is 90407
seconds. Previous publication, five probes, source/data investigation, review,
integration and complete gates are included; the explicit user pause is
excluded. Known ASM supplies the lower numerator, with unclassified bytes
added for the upper. These are uncertain linear extrapolations, not deadlines.


The complete 12-byte interrupt-vector getter wrapper is now C under the
established Watcom 9.5b-386-frame profile, adding 48 C instruction bytes
across four games. A size-asserted six-byte __far pointer models the native
EAX offset and low-DX selector result. The wrapper performs no pointer
construction, arithmetic or dereference. It forwards the full EAX vector
argument, restores EBP and leaves the callee's unspecified upper EDX bits
untouched. The observed caller stores EAX as a dword and DX as a word and
keeps EBX/ECX live, which the native 55-byte getter preserves. The first
probe matches the entire wrapper. Its strict 27-record OMF form pins a
single zero-addend FLAT rel32 at operand 4, canonical native getter target,
public at zero and all CODE bytes. Only source timestamp bytes may vary.

The readonly 64-byte MIDI payload-length table is also C: 16 unsigned-long
dwords indexed by status nibble. The first Watcom 10.5 probe emits all 64
bytes in CODE with one public and no externals/fixups. The parser zero-
extends a status byte or reads running status initialized to zero and only
written from a zero-extended byte. After SAR 4, the index is 0..15. FF meta
handling bypasses the lookup. Four full reader contexts each contain one
width-four LE CODE reference to the table base. The four table placements
add 256 C data bytes; they add no C instruction credit and remove 256 former
unclassified bytes. All eight complete new spans have no intersecting
loader writes. Independent high-effort review checks native far-return ABI,
caller data widths, reader bounds and object binding; the wrapper has four
entry-only rel32 byte-pattern callers and no LE CODE pointers into its body.

Four vector tests challenge every fixed record byte/boundary, canonical
binding identity, extra linker work and all overlapping LE writes, and pin
48-byte instruction attribution. Their synthetic reference fixture stubs
identity/LE/layout and a one-byte callee. A fifth test pins the complete 64-
byte table and 256-byte data-only attribution. Actual full callee/reader
proof comes from the four pinned images, not synthetic fixture extents.

Three preceding real-mode driver wrapper probes remain unaccepted. Their
59/33/40-byte outputs do not reproduce the original 43-byte prologue and
zero-size frame. The closed blocker and next evidence requirement are in
C-RESTORATION-ATTEMPTS.md; no diagnostic profile was introduced to production.

All 526 qualifications and 134 fresh compiler objects pass. The 510-test suite
passes with one optional C integration test skipped; a separate isolated C
build covers all ten profiles and matches all five complete hashes. Its 874
source/build inputs exclude originals and verifier/parser. A fresh NASM
listing audit covers 2,662 placed invocations. Compiler jobs ran windowlessly,
serially and were reaped; no DOSBox gameplay smoke tests were run.

There are 125 code and nine data replacements. Campaigns use 8,179 C
instruction bytes and prologues 8,141, each with 6,950 C data bytes. Across
all five files this is 32,640 C instruction bytes plus 27,800 C data bytes,
60,440 total (4.208726% of 1,436,064 whole-file bytes).
Known ASM is 875,728 bytes and unclassified bytes remain 499,896. Remaining
ASM including inline and launcher is 96.406743% to
97.682253%; handwritten C inline instruction bytes remain zero.

Acceptance at 2026-12-02T23:08:34+01:00 gives an approximate entire-goal
estimate of 29.8 to 486.6 continuous work days, versus 29.4 to 149.7
at stack-pointer acceptance 2026-12-02T22:44:07+01:00. Cumulative accepted
instruction rate (32,640 - 1,668) since active clock 847 is 0.340251 bytes/sec.
Latest 48 instruction bytes since active clock 90,407 yield 0.032720
bytes/sec; conservative min(latest,140/1316) is 0.032720. Acceptance
active clock is 91874 seconds. The upper estimate is sensitive to this
small instruction checkpoint: it includes three failed driver probes, the
new wrapper/table work, review, previous publication and full gates; the
256 new data bytes are not counted as instruction progress. The explicit
user pause is excluded. Known ASM supplies the lower numerator, with
unclassified bytes added for the upper. These remain uncertain linear
extrapolations, not calendar deadlines.


Formatted-output compiler research is closed without new production credit.
The full 485-byte engine has four clean diagnostics of 496/506/506/508 bytes,
after the initial layout assertion failed. Its external register ABI was
already correct: the mismatch is internal callback/argument allocation,
segment preservation and stack locals. Typed callback aux evidence from the
vendor 11.0c guide does not establish equivalent 901 behavior; the annotation
trial did not change the 506-byte output. Any future C engine must first unify
the stream/buffer callback signatures and full state schema. Those proposed
header changes were never integrated.

The complete 215-byte floating argument helper has clean 211/223/242/228/216-
byte diagnostics. Two root jobs fail compiler syntax/assembler checks and
supply no accepted partial object. A separate 217-byte segment-expression
probe has a wrong selector and is explicitly semantically rejected. The
period 9.01 I86.H FP_SEG pragma is zero-instruction; its EAX:DX setup nevertheless
changes the argument cursor lifetime/allocation. Narrow no-clobber metadata
removes unnecessary saves but does not recover original bytes. The two-byte
DS intrinsic, used twice, is explicit mixed ASM; its 216-byte candidate still
differs and was not registered. It would earn only 211 C instruction bytes
per 215-byte span if a future whole-span match qualified, leaving four inline
ASM bytes. No mixed C source or attribution support was added in this cycle.

Pinned references cover four full 485-byte and four full 215-byte spans, with
no intersecting LE writes. Primary documentation, period header hashes,
source/object/diagnostic files and first differences are retained under
work/format-engine-research, work/format-callback-abi-research,
work/float-argument-research and work/float-argument-segment-research.
The concise unresolved notes name the next evidence requirement and close
these source/contract experiments; no flags sweep is carried forward.

All 874 accepted source/build inputs remain byte-identical to the isolated
vector-get checkpoint. Its five pinned complete hashes remain the current
production acceptance evidence; no new source build is claimed for this
documentation checkpoint. Counts remain 125 code/nine data registrations,
32,640 C instruction bytes, 27,800 C data bytes and 60,440 total C bytes.
Known ASM remains 875,728 bytes with 499,896 unclassified bytes. Remaining ASM,
including inline and launcher, stays 96.406743% to 97.682253%; accepted C still
contains zero handwritten inline instruction bytes. No gameplay smoke tests
ran; each compiler process was windowless, serialized and reaped.

The last instruction-acceptance estimate remains 29.8 to 486.6 continuous work
days from actual acceptance 2026-12-02T23:08:34+01:00 and active clock 91,874.
This research adds no accepted instruction delta, so it supplies no new
instruction-completion checkpoint for interpolation. The full goal remains
active and incomplete; the local compiler blockers do not block other work.


The separate formatted-engine mixed-call hypothesis is also closed. Its one
clean Watcom 9.01 job emits 512 bytes against 485, with nine explicit CALL ECX
sites (18 inline instruction bytes if ever accepted). It recovers ES lifetime
across callbacks but keeps callback EDI, adds ECX copies/save and spills format.
Neither this candidate nor any inline attribution tooling was integrated.

A new whole animation-register module diagnostic pins four complete 153-byte
reference contexts and all eleven DATA loader operands with four-byte target
records. The Watcom 10.5 baseline emits 155, with different find registers and
a setter speed spill. One clean 208-byte job has erroneous pragma declarations
that emit external calls, and is not a valid zero-code-identity experiment.
Corrected init/use-site identities emit 168/172 and retain spills. These
compiler experiments are closed; caller invariants and full module/object/LE
qualification would still be necessary for any future production candidate.
No partially matching function, probe object or nominal size earns C credit.

This checkpoint rechecks that all 874 isolated build inputs remain unchanged
and all five previous source-only outputs retain their pinned sizes/hashes.
It does not claim a fresh build. Accepted C instructions/data remain
32,640/27,800 bytes, known ASM 875,728, and unclassified bytes 499,896.
Remaining ASM including inline and launcher remains 96.406743-97.682253%,
with zero accepted handwritten inline C instruction bytes. The last accepted
instruction checkpoint still estimates 29.8-486.6 continuous work days; no new
instruction acceptance exists for a new rate interpolation. Each compiler job
ran windowlessly and exited before the next. Gameplay smoke was skipped.
The full restoration goal remains active and incomplete.


The complete 108-byte music operation-04 dispatch module is now C under the
established Watcom 9.5b-386 profile. Its compiler-generated eight-entry table
adds 128 C data bytes across four games; its complete 76-byte instruction and
alignment span adds 304 C instruction bytes. Public entry is +32. A native stop
alias explicitly consumes and returns EDX state, which is passed with the byte
buffer pointer to the backend. This models any native EDX change without an
unsupported preservation assumption. The initial one-argument nominal match
was rejected after tracing the backend's EDX store. Independent high-effort
ABI review accepts the corrected two-argument flow and compatible globals.

The entire 111-byte compiler CODE module is closed by its strict 27-record OMF
shape: four externals, fourteen fixup roles, public +32 and unplaced companion
+108. The companion's three bytes earn no attribution. Nine internal fixups
bind the eight table entries and CS dispatch operand; five external fixups
bind two native calls and the device/error state. An independent medium-effort
verifier review found a nonexistent manifest hash lookup and flattened-page
weakness; both were corrected before acceptance. Full 2,365-byte backend hashes
and all 94 canonical physical LE records per edition anchor native interiors
+0x558 and +0x5b0. Device/error targets come from independent accepted anchors.
Each public span has twelve exact CODE/width4 and DATA/width2 relocation roles.

Six focused regression tests close every fixed object byte/record/companion,
external identity, table/data role, native call target, full backend hash,
metadata, placement and physical relocation projection. Synthetic fixtures
isolate whole-image identity and existing anchor primitives; actual complete
parent bytes and all records are proven by fresh four-edition qualification.
The single-probe CLI lacks internal-switch normalization and reports a template
SHA mismatch despite exact bound bytes; production compilation/qualification
uses the strict internal binder and independently succeeds.

All 530 reference qualifications and 135 compiler/header/object snapshots pass.
The 516-test suite passes with its one optional C test skipped. A separate fresh
isolated source-only C build uses all ten profiles and matches all five complete
pinned hashes. Its 875 build inputs and 998 frozen source/tool/test inputs match
the acceptance evidence. The listing audit covers 2,662 placed invocations.
No DOSBox gameplay smoke ran; all compiler jobs were windowless, serialized and
reaped before the next launch. The source-only build has no original images,
LE parser or verifier available.

Accepted registrations are 126 code and nine data. Campaigns use 8,255 C
instruction bytes and prologues 8,217; each uses 6,982 C data bytes. Totals are
32,944 C instruction plus 27,928 C data bytes, 60,872 combined
(4.238808% of 1,436,064 complete-file bytes). Known ASM is 875,424
bytes and 499,768 remain unclassified. Remaining assembly including inline and
launcher is 96.373276-97.660453% of instruction bytes.
Accepted C still contains zero handwritten inline instruction bytes.

Approximate full-goal work remaining is 31.2-272.5 continuous work days,
using actual instruction acceptance 2026-12-03T00:35:18+01:00 and goal-active
clock 97,078. The broad rate is (32,944-1,668)/(97,078-847) =
0.325010 bytes/sec. The latest accepted 304 instruction bytes over
5,204 active seconds give
0.058417 bytes/sec; conservative rate is min(latest,140/1316) = 0.058417.
The interval uses known ASM for its lower numerator and adds unclassified bytes
for the upper. Data conversions do not enter instruction pace. Time includes
intervening formatter/animation research, publication, review and acceptance.
These remain uncertain linear estimates, not calendar deadlines. Goal active.


The complete 108-byte music-device selector is now C under the existing
Watcom 9.5b-386 profile. It adds 304 C instruction and 128 C data bytes across
four games. The selector stores the complete signed device value, forwards
the full EDX port argument through EBX and selects three native configuration
helpers. Error/result register-only identities recover the native error path
without handwritten instructions. The first incomplete external-record model
is rejected by Watcom E1044; its partial output receives no credit. A complete
eleven-slot callback-address model has asserted size 44 and function-pointer
width four. C only takes its address; it never invokes a generic slot.

The entire 111-byte compiler CODE module has a strict 27-record form, six
externals, seventeen fixup roles, public +32 and unplaced companion +108.
The complete placed module has a 32-byte compiler switch table and 76
instruction/alignment bytes. Nine internal OMF fixups cover the eight table
entries and CS dispatch; eight external fixups cover five DATA references
and three direct native helper calls. Four complete references retain fourteen
canonical public LE records. Device/error targets use independent accepted
anchors. The full aligned 44-byte BSS record is independently bracketed by
FADE_STEP+4 and FADE_TICKS_REMAINING-44, with stored-DATA/BSS extent checks.
All three full installer contexts, their pinned hashes and canonical physical
LE records are checked in every edition. Their bodies and the 44-byte record
earn no C attribution. Independent medium-effort ABI and verifier reviews
accept the frozen candidate and production checks.

Six new regression tests challenge every fixed object byte/record, all
external roles, helper entry/placement/hash, public CODE/DATA width and target,
record gap/alignment/extent, and physical-only wrong-page relocation aliases.
Synthetic fixtures isolate identity and existing state anchors; real original
semantics, full native bodies and loader records come from fresh qualification.
All 534 qualifications, 136 compiler/header/object snapshots and 522 tests pass
(one optional C test skipped). A separate fresh isolated current-source C build
uses all ten profiles and matches all five complete pinned hashes. Its 876
build inputs and 1,000 frozen source/tool/test inputs match acceptance. The
listing audit covers 2,662 placed invocations. No gameplay smoke ran; DOSBox
compiler processes were windowless, serialized and reaped before new launches.

Accepted registrations are 127 code and nine data. Campaigns use 8,331 C
instruction bytes and prologues 8,293; each uses 7,014 C data bytes. Totals are
33,248 C instruction plus 28,056 C data bytes, 61,304 combined
(4.268891% of 1,436,064 complete-file bytes). Known ASM is 875,120
and unclassified bytes 499,640. Remaining assembly including inline and launcher
is 96.339809-97.638650% of instruction bytes.
Accepted C still contains zero handwritten inline instruction bytes.

Approximate full-goal work remaining is 31.2-149.6 continuous work days,
using actual acceptance 2026-12-03T00:54:23+01:00 and goal-active clock
98,223. Broad instruction pace is (33,248-1,668)/(98,223-847) =
0.324310 bytes/sec. The latest 304 accepted instruction bytes over
1,145 active seconds give 0.265502;
the conservative rate is min(latest,140/1316) = 0.106383. Known ASM supplies
the lower numerator, with unclassified bytes added for the upper. Data credit
does not affect instruction pace. These are uncertain linear estimates rather
than calendar deadlines. The goal remains incomplete. The user requested wrap-up
and pause during the running acceptance build; restoration stops after this
checkpoint until the user resumes it.
