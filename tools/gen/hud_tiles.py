#!/usr/bin/env python3
"""code/optional/new_gfx/hud_tiles.lz2: AST's HUD / menu tile sheet $6A (BG3 tiles $000-$07F)
with ALttP Redux's New GFX magic bar and item box frame (tiles $4C-$50, $5B-$5F), compressed
the game's way (tools/gen/lz2.py).

    python3 tools/gen/hud_tiles.py build/extracted/week1.sfc <Redux>/code/gfx/Redux.bin

The sheet is the same in all week ROMs of both editions; Redux.bin is the decompressed
graphics of the Redux source (github.com/ShadowOne333/A-Link-to-the-Past-Redux), where these
tiles are in sheet 221.
"""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import lz2
rom = open(sys.argv[1], 'rb').read()
redux = open(sys.argv[2], 'rb').read()
sheet = 0x6A
bank, hi, lo = rom[0x70073 + sheet], rom[0x70152 + sheet], rom[0x70231 + sheet]
data = bytearray(lz2.decompress(rom, ((bank & 0x7F) << 15) | ((hi << 8 | lo) & 0x7FFF))[0])
for t in (0x4C, 0x4D, 0x4E, 0x4F, 0x50, 0x5B, 0x5C, 0x5D, 0x5E, 0x5F):
    data[t * 16:t * 16 + 16] = redux[221 * 0x800 + t * 16:221 * 0x800 + t * 16 + 16]
packed = lz2.compress(bytes(data))
assert lz2.decompress(packed, 0)[0] == bytes(data)
open('code/optional/new_gfx/hud_tiles.lz2', 'wb').write(packed)
