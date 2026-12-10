#!/usr/bin/env python3
"""Turn a translation's IPS files into asar source: every change the IPS files make to the
week ROMs, apart from the text (which the translation's folder holds as text files).

    ips2asm.py OUT.asm DATADIR TEXTDIR TITLE [--cdl TAG=FILE.npy ...] TAG=IPS[+IPS...] ...

TAG: w1..w4 (main edition), mq1..mq4 (Master Quest); the IPS files of that week ROM, made
for ROMs with a copier header, applied in order. TEXTDIR: the translation's folder
(text.asm, the tables and the .txt files): the bytes its text writes are left out (build
needs textconv and asar on the PATH or in build/tools; - for none). --cdl: the code/data log
of a translated week ROM (numpy uint8 array, one byte per ROM byte: bit 0 = executed as an
opcode, bit 3 = 8-bit A, bit 2 = 8-bit X/Y, as logged by the emulator), used to write the
code that the game was seen running in that ROM as instructions; everything else is written
as data: db for short runs, fill for runs of one value, incbin of a file in DATADIR for the
rest. Branches go to labels B_<address>, defined at the top.

The output is assembled onto a week ROM (4 MiB, no header) with -Dweek=N (and -Dmq=1).
"""
import os, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from w65816 import T, length, fmt

ROM = 0x400000
PICTURES = (  # name:week:first bank (Makefile PICTURES)
    'Intro01:1:40 Intro02:1:42 Intro03:1:44 Intro04:1:46 Intro05:1:48 Intro06:1:4A '
    'Intro07:1:4C Intro08:1:4E Intro09:1:50 Intro10:1:52 Intro11:1:54 Intro12:1:56 '
    'Intro13:1:58 Intro14:1:5A Intro15:1:5C Intro16:1:5E Intro17:1:60 Intro18:1:62 '
    'Intro19:1:64 Intro20:1:66 Intro21:1:68 Intro22:1:6A '
    'Ending1:4:6C Ending2:4:6E Ending3:4:70 Ending4:4:72 Ending5:4:74 Ending6:4:76 '
    'Ending7:4:78 Ending8:4:7A '
    'Week1End1:1:6C Week1End2:1:6E Week1End3:1:74 Week1End4:1:76 '
    'Week2End1:2:6C Week2End2:2:6E Week2End3:2:74 Week2End4:2:76 '
    'Week3End1:3:6C Week3End2:3:6E Week3End3:3:74 Week3End4:3:76').split()


def snes(o):
    b = o >> 15
    return (b | (0x80 if b >= 0x7E else 0)) << 16 | 0x8000 | (o & 0x7FFF)


def ips(path):
    b = open(path, 'rb').read()
    assert b[:5] == b'PATCH', path
    i, out = 5, []
    while b[i:i + 3] != b'EOF':
        off = int.from_bytes(b[i:i + 3], 'big'); n = int.from_bytes(b[i + 3:i + 5], 'big'); i += 5
        if n == 0:
            out.append((off, bytes([b[i + 2]]) * int.from_bytes(b[i:i + 2], 'big'))); i += 3
        else:
            out.append((off, b[i:i + n])); i += n
    return out


def tool(name):
    here = os.path.join(os.path.dirname(__file__), '..', '..', 'build', 'tools', name)
    return here if os.path.exists(here) else name


def text_mask(textdir, week, mq, tmp):
    """the ROM bytes the translation's text writes (assembled onto two blank ROMs)"""
    gen = os.path.join(tmp, 'text')
    os.makedirs(gen, exist_ok=True)
    for f, label in (('dialogue', 'Dialogue'), ('descriptions', 'Descriptions')):
        subprocess.run([tool('textconv'), os.path.join(textdir, f + '.tbl'), os.path.join(textdir, f + '.txt'),
                        os.path.join(gen, f + '.asm'), label], check=True)
    main = os.path.join(tmp, 'main.asm')
    open(main, 'w').write('asar 1.91\nlorom\n!week ?= 1\n!mq ?= 0\nincsrc "%s"\n'
                          % os.path.abspath(os.path.join(textdir, 'text.asm')).replace('\\', '/'))
    got = []
    for v in (0, 0xFF):
        rom = os.path.join(tmp, 'blank.sfc')
        open(rom, 'wb').write(bytes([v]) * 0x200000)
        subprocess.run(['asar', '--no-title-check', '--fix-checksum=off', '-I' + gen, '-Dweek=%d' % week,
                        '-Dmq=%d' % mq, main, rom], check=True, capture_output=True)
        got.append((open(rom, 'rb').read(), v))
    return {i for (d, v) in got for i in range(len(d)) if d[i] != v}


def runs_of(changes):
    """changes: {offset: byte} -> [(offset, bytes)] of contiguous runs, each within a bank"""
    out = []
    for o in sorted(changes):
        if out and out[-1][0] + len(out[-1][1]) == o and o & 0x7FFF:
            out[-1][1].append(changes[o])
        else:
            out.append((o, bytearray([changes[o]])))
    return [(o, bytes(b)) for o, b in out]


def what(o, n):
    """a comment for the known places"""
    b = o >> 15
    for p in PICTURES:
        name, wk, bank = p.split(':')
        if int(bank, 16) <= b < int(bank, 16) + 2:
            return 'picture %s (week %s ROM)' % (name, wk)
    if 0x1F0000 <= o < 0x1F0C00:
        return 'dialogue font: glyphs %02X-%02X' % ((o - 0x1F0000) // 32, (o + n - 1 - 0x1F0000) // 32)
    if 0x1F0C00 <= o < 0x1F0D00:
        return 'dialogue font: widths of glyphs %02X-%02X' % (o - 0x1F0C00, o + n - 1 - 0x1F0C00)
    return None


def lines_for(o, data, cdl, datadir, fname, targets):
    """asar lines writing data at ROM offset o"""
    out = []
    if len(data) >= 8 and data.count(data[0]) == len(data):
        return ['    fillbyte $%02X : fill %d' % (data[0], len(data))]
    code = cdl is not None and any(cdl[o + i] & 1 for i in range(len(data)))
    if not code and len(data) >= 128:
        os.makedirs(datadir, exist_ok=True)
        open(os.path.join(datadir, fname), 'wb').write(data)
        return ['    incbin "%s/%s"' % (os.path.basename(datadir), fname)]
    i, pend = 0, []

    def flush():
        for k in range(0, len(pend), 16):
            out.append('    db ' + ','.join('$%02X' % v for v in pend[k:k + 16]))
        pend.clear()
    while i < len(data):
        f = cdl[o + i] if cdl is not None else 0
        if f & 1:
            m, x = bool(f & 8), bool(f & 4)
            n = length(data[i], m, x)
            if i + n <= len(data):
                flush()
                a = snes(o + i)

                def label(t, a=a):
                    t |= a & 0xFF0000
                    targets.add(t)
                    return 'B_%06X' % t
                out.append('    ' + fmt(data[i], data[i:i + n], a & 0xFFFF, m, x, label))
                i += n
                continue
        pend.append(data[i])
        i += 1
    flush()
    return out


def write_ips(path, changes):
    """an IPS file (no header offset) of {offset: byte}"""
    out = bytearray(b'PATCH')
    for o, d in runs_of(changes):
        for k in range(0, len(d), 0xFFFF):
            part = d[k:k + 0xFFFF]
            out += (o + k).to_bytes(3, 'big') + len(part).to_bytes(2, 'big') + part
    out += b'EOF'
    open(path, 'wb').write(out)


def pictures(final, targets, picdir):
    """The changes in the pictures' banks ($40-$7F, the upper 2 MiB of a week ROM, where the
    full-screen pictures are): one IPS file per week ROM, <tag>.ips (offsets in a ROM without
    header). A Master Quest ROM whose changes there are those of the main edition's ROM of the
    same week gets no file of its own (the build then uses w<n>.ips)."""
    os.makedirs(picdir, exist_ok=True)
    got = {}
    for tag, _ in targets:
        got[tag] = {o: v for o, v in final[tag].items() if o >= 0x200000}
    for tag, _ in targets:
        if not got[tag]:
            continue
        if tag.startswith('mq') and got.get('w' + tag[-1]) == got[tag]:
            continue
        write_ips(os.path.join(picdir, tag + '.ips'), got[tag])


def main():
    a = sys.argv[1:]
    out, datadir, textdir, title = a[:4]
    a = a[4:]
    cdls = {}
    targets = []
    picdir = None
    while a:
        if a[0] == '--pictures':
            picdir = a[1]
            a = a[2:]
            continue
        if a[0] == '--cdl':
            import numpy as np
            tag, path = a[1].split('=', 1)
            cdls[tag] = np.load(path)
            a = a[2:]
            continue
        tag, files = a[0].split('=', 1)
        targets.append((tag, files.split('+')))
        a = a[1:]
    final = {}                      # tag -> {offset: byte}
    with tempfile.TemporaryDirectory() as tmp:
        for tag, files in targets:
            week, mq = int(tag[-1]), int(tag.startswith('mq'))
            changes = {}
            for f in files:
                for off, d in ips(f):
                    for k, v in enumerate(d):
                        if 512 <= off + k < 512 + ROM:
                            changes[off + k - 512] = v
            if textdir != '-':
                for o in text_mask(textdir, week, mq, tmp):
                    changes.pop(o, None)
            final[tag] = changes
    # The runs of changed bytes of each ROM; a run that several ROMs have is written once.
    blocks = {}                     # (offset, bytes) -> [tags]
    for tag, _ in targets:
        for o, d in runs_of(final[tag]):
            if o >= 0x200000 and picdir:
                continue            # the pictures' banks: see pictures()
            blocks.setdefault((o, d), []).append(tag)
    if picdir:
        pictures(final, targets, picdir)
    alltags = [t for t, _ in targets]
    num = lambda t: int(t[-1]) + (4 if t.startswith('mq') else 0)
    body, branch = [], set()
    # runs that go to the same ROMs and lie close together in a bank: one org, skip between
    groups = []
    for (o, d), tags in sorted(blocks.items(), key=lambda kv: (sorted(kv[1]), kv[0][0])):
        g = groups[-1] if groups else None
        if g and g[0] == sorted(tags) and g[1][-1][0] >> 15 == o >> 15 \
                and 0 <= o - (g[1][-1][0] + len(g[1][-1][1])) <= 32:
            g[1].append((o, d))
        else:
            groups.append((sorted(tags), [(o, d)]))
    groups.sort(key=lambda g: g[1][0][0])
    for tags, runs in groups:
        cond = None if tags == sorted(alltags) else tags
        suffix = '' if cond is None else '_' + '_'.join(cond)
        logs = [cdls[t] for t in tags if t in cdls]       # only logs of ROMs that have these bytes
        cdl = None
        for c in logs:
            cdl = c if cdl is None else (cdl | c)
        o, end = runs[0][0], runs[-1][0] + len(runs[-1][1])
        n = sum(len(d) for _, d in runs)
        c = what(o, end - o)
        body.append('')
        if cond:
            body.append('if ' + ' || '.join('!target == %d' % num(t) for t in cond) + '   ; ' + ' '.join(cond))
        body.append('org $%06X   ; %02X:%04X-%04X, %d byte%s%s%s' % (
            snes(o), o >> 15, snes(o) & 0xFFFF, snes(end - 1) & 0xFFFF, n, '' if n == 1 else 's',
            ' in %d places' % len(runs) if len(runs) > 1 else '', ': ' + c if c else ''))
        at = o
        for ro, d in runs:
            if ro > at:
                body.append('    skip %d' % (ro - at))
            body += lines_for(ro, d, cdl, datadir, '%06X%s.bin' % (snes(ro), suffix), branch)
            at = ro + len(d)
        if cond:
            body.append('endif')
    with open(out, 'w', newline='\n') as f:
        f.write('; %s\n' % title)
        f.write('; Generated by tools/gen/ips2asm.py from the IPS files in release/, without the text\n'
                '; (the .txt files). Code the game was seen running is written as instructions, the rest as data;\n'
                '; the larger data is in %s/. Assembled onto each week ROM (no header) before the merge,\n'
                '; with -Dweek=1..4 (and -Dmq=1 for Master Quest).\n' % os.path.basename(datadir))
        if picdir:
            f.write('; The changes in the upper 2 MiB of the week ROMs (the full-screen pictures) are in\n'
                    '; %s/, one IPS file per week ROM, applied after this file.\n' % os.path.basename(picdir))
        f.write('\n')
        f.write('asar 1.91\nlorom\n\n!week ?= 1\n!mq ?= 0\n!target #= !week+!mq*4\n')
        if branch:
            f.write('\n; branch targets\n')
            for t in sorted(branch):
                f.write('B_%06X = $%06X\n' % (t, t))
        f.write('\n'.join(body) + '\n')


if __name__ == '__main__':
    main()
