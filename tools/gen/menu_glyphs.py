#!/usr/bin/env python3
"""code/optional/new_gfx/menu_glyphs.bin: the item menu's TIME / SCORE glyphs with a black
background (colour 0 -> colour 3), for the New GFX TIME / SCORE box, and the box corner
(tile $0FB) the same way, for corners where two boxes meet.

Input: the 30 source tiles (2bpp, 16 bytes each) as the game has them in VRAM (BG3 tiles
$090-$099, $108-$10E, $118-$11D, $121-$123, $144-$147, then $0FB; the same in every week and both
editions), e.g. dumped from an emulator:  python3 tools/gen/menu_glyphs.py tiles.bin
"""
import sys
src = open(sys.argv[1], 'rb').read()
out = bytearray()
for t in range(len(src) // 16):
    b = src[t * 16:(t + 1) * 16]
    for y in range(8):
        lo, hi = b[y * 2], b[y * 2 + 1]
        z = ~(lo | hi) & 0xFF
        out += bytes((lo | z, hi | z))
open('code/optional/new_gfx/menu_glyphs.bin', 'wb').write(out)
