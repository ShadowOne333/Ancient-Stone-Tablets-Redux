#!/usr/bin/env python3
"""Find the code sites the New GFX patch changes, in each week ROM of both editions.

The menu code moved between the week ROMs (weeks 1-2 differ from weeks 3-4, and the Master
Quest ROMs differ again in places), so the addresses are looked up by byte pattern and written
to code/optional/new_gfx/sites.asm. Run from the project directory after `make` has extracted
the week ROMs:  python3 tools/gen/find_sites.py
"""
import re, sys

# name: (bank, regex on week-3 bytes; '..' = any byte, offset into the match)
# DRAW_*, ITEM_FRAME and MENU_TO_GOALS also match the description screen's own copy
# (or the bottle menu); the item menu's is the one listed in PICK.
SITES = [
    # menu: items, cursor, selection
    ('DRAW_ITEM_1',  0x0A, r'\xa9..\x85\x00\xaf\x40\xf3\x7e', 0),
    ('DRAW_ITEM_2',  0x0A, r'\xa9..\x85\x00\xaf\x41\xf3\x7e', 0),
    ('DRAW_ITEM_3',  0x0A, r'\xa9..\x85\x00\xaf\x42\xf3\x7e', 0),
    ('DRAW_ITEM_4',  0x0A, r'\xa9..\x85\x00\xaf\x43\xf3\x7e', 0),
    ('DRAW_ITEM_5',  0x0A, r'\xa9..\x85\x00\xaf\x44\xf3\x7e', 0),
    ('DRAW_ITEM_6',  0x0A, r'\xa9..\x85\x00\xaf\x45\xf3\x7e', 0),
    ('DRAW_ITEM_7',  0x0A, r'\xa9..\x85\x00\xaf\x46\xf3\x7e', 0),
    ('DRAW_ITEM_8',  0x0A, r'\xa9..\x85\x00\xaf\x47\xf3\x7e', 0),
    ('DRAW_ITEM_9',  0x0A, r'\xa9..\x85\x00\xaf\x48\xf3\x7e', 0),
    ('DRAW_ITEM_10', 0x0A, r'\xa9..\x85\x00\xaf\x49\xf3\x7e', 0),
    ('DRAW_ITEM_11', 0x0A, r'\xa9..\x85\x00\xaf\x4a\xf3\x7e', 0),
    ('DRAW_ITEM_12', 0x0A, r'\xa9..\x85\x00\xaf\x4b\xf3\x7e', 0),
    ('DRAW_ITEM_13', 0x0A, r'\xa9..\x85\x00\xaf\x4c\xf3\x7e', 0),
    ('DRAW_ITEM_14', 0x0A, r'\xa9..\x85\x00\xaf\x4d\xf3\x7e', 0),
    ('DRAW_BOTTLE',  0x0A, r'\xa9..\x85\x00\xaf\x4e\xf3\x7e\x29\xff\x00\xaa\xd0\x05', 0),
    ('DRAW_ICON',    0x0A, r'\xa5\x02\x0a\x0a\x0a\xa8\xa6\x00\xb1\x04\xf0\x03\x9d\x00\x00', 0),
    ('ITEM_FRAME',   0x0A, r'\xc2\x30\xa9\xfb\x3c\x25\x00\x8d\x42\x11', 0),
    ('CURSOR_POS',   0x0A, r'\xc2\x30\xad\x02\x02\x29\xff\x00\x3a\x0a\xaa\xbc..\xb9\x00\x00\x8d\xb2\x11', 0),
    ('NAME_BOTTLE',  0x0A, r'\xad\x02\x02\x29\xff\x00\xc9\x0f\x00\xd0.\xaf\x4e\xf3\x7e', 0),
    ('HAS_ITEM',     0x0A, r'\xae\x02\x02\xbf\x3f\xf3\x7e\xd0\x02\x18\x60\x38\x60', 0),
    ('SLOT_PREV',    0x0A, r'\xad\x02\x02\x3a\xc9\x01\xb0\x02\xa9\x0f\x8d\x02\x02\x60', 0),
    ('SLOT_NEXT',    0x0A, r'\xad\x02\x02\x1a\xc9\x10\x90\x02\xa9\x01\x8d\x02\x02\x60', 0),
    ('ROW_UP',       0x0A, r'(?:\x20..){6}\x90\xec\x60(?:\x20..){6}\x90\xec\x60', 0),
    ('INIT_SLOT',    0x0A, r'\x20..\xb0\x03\x20..\x20..\xad\x02\x02\xc9\x0f\xd0\x08', 0),
    ('NEXTMODE_BTL', 0x0A, r'\xad\x02\x02\xc9\x0f\xd0\x05\xa9\x0a\x8d\x00\x02\x60\xa5\xf4', 0),
    ('SELECT_BTL',   0x0A, r'\xad\x02\x02\xc9\x0f\xd0\x05\xa9\x07\x8d\x00\x02', 0),
    ('GOALS_BTL',    0x0A, r'\xad\x02\x02\xc9\x0f\xd0\x05\xa9\x0a\x8d\x00\x02\xe2\x20', 0),
    ('CLOSE',        0x0A, r'\xee\x00\x02\x20..\xae\x02\x02\xbf..\x8a\x8d\x03\x03\x60', 0),
    ('HUD_REBUILD',  0x0A, r'\x20..\x6b\xc2\x30\x8b\xa9\x8d\x01', 0),
    ('SET_EQUIPPED', 0x0A, r'\x20..\x6b\xee\x06\x02', 0),
    ('TIME_LABELS',  0x0A, r'\xc2\x20\xa9\x8b\x24\x8d\xd6\x16', 0),
    ('TIME_SHOW',    0x0A, r'\xad\x00\x02\xf0.\xc2\x30\xad\xb2\x02', 0),
    ('TIME_DIGITS',  0x0A, r'\xc2\x30\xa5\x00\x29\xff\x00\x09\x00\x24\x8d\x18\x17', 0),
    ('CLEAR_END',    0x0A, r'\xe2\x20\xa9\x11\x8d\x2f\x01\xa9\x01\x85\x17\xa9\x22\x8d\x16\x01', 0),
    ('INIT_START',   0x0A, r'\x8d\x16\x01\xee\x00\x02\x60\x20..\xa9\x01\x20..\x20..\xa9\x01', 7),
    ('MENU_FRAME',   0x0A, r'\xee\x06\x02\x20..\xad\x00\x02\x22', 0),
    # HUD
    ('HUD_TEMPLATE', 0x0A, r'\xa9\x8d\x01\xa2..\xa0\x80\xc7\x54\x7e\x8a', 0),
    ('HUD_UPDATE',   0x0A, r'\x20..\xe2\x30\x8b\xa9\x7e\x48\xab\xc2\x20\xa9\x7f\x20\x8d\xe8\xc7', 0),
    ('HUD_ITEM',     0x0A, r'\xe2\x30\xaf\x40\xf3\x7e\xf0\x37\xc9\x03', 0),
    ('HEART_REFILL', 0x0A, r'\xe2\x30\xa9\xe8\x85\x00\xa9\xc7\x85\x01\xa9\x7e\x85\x02\xce\x08\x02', 0),
    ('MENU_TO_GOALS',0x0A, r'\xa5\xf6\x89\x30\xf0\x0b\xa9\x11\x8d\x2f\x01\xa9\x0d', 0),
    ('GOALS_BACK',   0x0A, r'\xa5\xf6\x89\x30\xf0\x05\xee\x00\x02', 0),
    ('DESC_DRAWN',   0x0A, r'\x20..\x20..\x20..\xa9\x1a\x85\x17\x60', 9),
    ('DESC_R',       0x0A, r'\xa9\x8a\x24\x8d\xf4\x11', 0),
    ('DESC_EXIT',    0x0A, r'\xa5\xf4\x29\x10\x85\x00\xa5\xf6\x05\x00\x89\x30', 0),
    # gameplay: R (description) and X (map) checks, dungeon and overworld
    ('DESC_OPEN_UW', 0x02, r'\xa5\xf6\x89\x10\xf0\x0f\xaf\xc8\xf3\x7e', 0),
    ('DESC_OPEN_OW', 0x02, r'\xa5\xf6\x89\x10\xf0\x09\xa9\x14', 0),
    ('MAP_CHECK_UW', 0x02, r'\xa5\xf6\x29\x40\xf0\x1c', 0),
    ('MAP_CHECK_OW', 0x02, r'\xa5\xf6\x29\x40\xf0\x17', 0),
]

PICK = {'MENU_TO_GOALS': 0}   # default for several matches: the last one (the item menu's)
MULTI = lambda n: n.startswith('DRAW_') or n in ('ITEM_FRAME', 'MENU_TO_GOALS')

def find(rom, bank, pat):
    lo = bank * 0x8000
    hits = [m.start() for m in re.finditer(pat.encode('latin1'), rom[lo:lo + 0x8000], re.S)]
    return [((bank) << 16) | 0x8000 | h for h in hits]

out = ['; Generated by tools/gen/find_sites.py from the original week ROMs - do not edit.',
       '; Addresses of the code the New GFX patch changes, per edition and week.', '']
ok = True
for ed, d in ((0, 'build/extracted'), (1, 'build/extracted-mq')):
    for w in range(1, 5):
        rom = open(f'{d}/week{w}.sfc', 'rb').read()
        out.append(f'if !mq == {ed} && !week == {w}')
        for name, bank, pat, off in SITES:
            h = find(rom, bank, pat)
            if len(h) == 2 and MULTI(name):
                h = [h[PICK.get(name, -1)]]
            if len(h) != 1:
                print(f'{d} week {w}: {name}: {len(h)} matches', file=sys.stderr); ok = False
                continue
            out.append(f'    !NG_{name} = ${h[0] + off:06X}')
        out.append('endif')
open('code/optional/new_gfx/sites.asm', 'w').write('\n'.join(out) + '\n')
sys.exit(0 if ok else 1)
