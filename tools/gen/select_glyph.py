#!/usr/bin/env python3
"""code/optional/new_gfx/select_glyph.bin: the "Select" button name for the New GFX description
screen (in place of R), in the style of the screen's own "Start" (tall S, small capitals), and
"Start" lowered to the same height, so both sit in the middle of the selection ring.

The word covers 4 x 2 BG3 cells (columns 25-28, rows 7-8 of the screen) and sits in the middle
of the button's selection ring (19 pixels wide, so it wouldn't fit the ring's 2-cell hole like
R did). 12 tiles, 2bpp:
    0-7   the word, palette 1 (colour 2 on colour 3, like the game's tiles there): row 7
          columns 25-28, then row 8 columns 25-28
    8-11  the ring's side cells with the word's ends in them, palette 7 (ring colour 1, word
          colour 2): row 7 column 25, row 7 column 28, row 8 column 25, row 8 column 28 -
          the ring's tile $070 as the game flips it there, unflipped here
    12-15 "Start" (the game's tiles $17C-$17D) 3 pixels lower: row 7 columns 22-23, then row 8

    python3 tools/gen/select_glyph.py build/extracted/week1.sfc
"""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import lz2

S = ['.#.', '#.#', '#..', '.#.', '..#', '#.#', '.#.']      # tall, as in "Start"
E = ['##', '#.', '##', '#.', '##']
L = ['#.', '#.', '#.', '#.', '##']
C = ['.#', '#.', '#.', '#.', '.#']
T = ['###', '.#.', '.#.', '.#.', '.#.']
WORD = [(0, S), (4, E), (7, L), (10, E), (13, C), (16, T)]
X0, BASE = 7, 9            # left edge, bottom row (in the 32 x 16 area of the 4 x 2 cells)

word = [[0] * 32 for _ in range(16)]
for x, letter in WORD:
    for j, row in enumerate(letter):
        for i, c in enumerate(row):
            if c == '#':
                word[BASE - len(letter) + 1 + j][X0 + x + i] = 1

def cell(cx, cy):
    return [[word[cy * 8 + y][cx * 8 + x] for x in range(8)] for y in range(8)]

def pack(px):
    out = bytearray()
    for row in px:
        lo = hi = 0
        for i, v in enumerate(row):
            lo |= (v & 1) << (7 - i)
            hi |= (v >> 1) << (7 - i)
        out += bytes((lo, hi))
    return out

rom = open(sys.argv[1], 'rb').read()
sheet = 0x6A                                # BG3 tiles $000-$07F
bank, hi, lo = rom[0x70073 + sheet], rom[0x70152 + sheet], rom[0x70231 + sheet]
data = lz2.decompress(rom, ((bank & 0x7F) << 15) | ((hi << 8 | lo) & 0x7FFF))[0]
t = data[0x70 * 16:0x71 * 16]
ring = [[((t[y * 2] >> (7 - x)) & 1) | (((t[y * 2 + 1] >> (7 - x)) & 1) << 1) for x in range(8)]
        for y in range(8)]

out = bytearray()
for cy in (0, 1):
    for cx in range(4):
        out += pack([[2 if v else 3 for v in r] for r in cell(cx, cy)])
for cx, cy, hf, vf in ((0, 0, 0, 0), (3, 0, 1, 0), (0, 1, 0, 1), (3, 1, 1, 1)):
    r = [row[::-1] if hf else row[:] for row in ring]
    if vf:
        r = r[::-1]
    w = cell(cx, cy)
    for y in range(8):
        for x in range(8):
            if w[y][x]:
                assert r[y][x] == 3, 'the word touches the ring'
                r[y][x] = 2
    out += pack(r)
sheet = 0x69                                # BG3 tiles $100-$17F
bank, hi, lo = rom[0x70073 + sheet], rom[0x70152 + sheet], rom[0x70231 + sheet]
data = lz2.decompress(rom, ((bank & 0x7F) << 15) | ((hi << 8 | lo) & 0x7FFF))[0]
start = data[0x7C * 16:0x7E * 16]
blank = bytes((0xFF, 0xFF))                 # a row of colour 3
rows = [[start[t * 16 + y * 2:t * 16 + y * 2 + 2] for y in range(8)] for t in (0, 1)]
for t in (0, 1):
    assert rows[t][7] == blank
    out += b''.join([blank] * 3 + rows[t][0:5])
for t in (0, 1):
    out += b''.join(rows[t][5:7] + [blank] * 6)
open('code/optional/new_gfx/select_glyph.bin', 'wb').write(out)
