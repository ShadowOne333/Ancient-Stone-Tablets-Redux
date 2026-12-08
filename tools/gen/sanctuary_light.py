#!/usr/bin/env python3
"""code/optional/sanctuary_door/light.bin: the Sanctuary exit door's own tiles as ALttP Redux
shows this door in the Sanctuary (pixel for pixel, from a screenshot of it), 7 BG tiles (4bpp,
as in VRAM), in this order:
    $C4, $C5, $E8, $F8  the glow in the doorway (palette 5: 9 dark grey, 10-13 red to light
                        pink, 14-15 the doorway's brown sides)
    $D0                 the mat's border squares (palette 2)
    $88, $89            the step below the doorway (palette 2; the door shows them upside
                        down, so they are written here as seen and flipped when packed)
    python3 tools/gen/sanctuary_light.py
"""
TILES = {
    0xC4: '''9999999A
             EEEEEE9A
             FFFFFE9A
             FFFFFE9A
             FFFFFE9A
             EEEEEE9A
             9999999A
             9999999B''',
    0xC5: '''AAAAAAAA
             AAAAAAAA
             AAAAAAAA
             AAAAAAAA
             AAAAAAAA
             AAABBBBB
             ABBBBBBB
             BBBBBBBB''',
    0xE8: '''BBBBBBBB
             BBBBBBBB
             BBBBCCCC
             BBCCCCCC
             BCCCCCCC
             CCCCCCCC
             CCCCCCCC
             CCCCDDDD''',
    0xF8: '''CCDDDDDD
             CDDDDDDD
             DDDDDDDD
             DDDDDDDD
             DDDDDDDD
             DDDDDDDD
             DDDDDDDD
             DDDDDDDD''',
    0xD0: '''77777772
             76666662
             76666662
             76666662
             76666662
             76666662
             76666662
             22222222''',
    0x88: '''11111111
             14444424
             14444525
             12222212
             11111111
             44444444
             55555555
             55555555''',
    0x89: '''11111111
             44442444
             44452544
             22221222
             11111111
             44444444
             55555555
             55555555''',
}
VFLIP = (0x88, 0x89)

out = bytearray()
for t in (0xC4, 0xC5, 0xE8, 0xF8, 0xD0, 0x88, 0x89):
    rows = [r.strip() for r in TILES[t].split('\n')]
    assert len(rows) == 8 and all(len(r) == 8 for r in rows), hex(t)
    if t in VFLIP:
        rows = rows[::-1]
    tile = bytearray(32)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            c = int(ch, 16)
            for i in range(4):
                if (c >> i) & 1:
                    tile[(16 if i >= 2 else 0) + y * 2 + (i & 1)] |= 0x80 >> x
    out += tile
open('code/optional/sanctuary_door/light.bin', 'wb').write(out)
