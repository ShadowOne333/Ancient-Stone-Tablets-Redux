#!/usr/bin/env python3
"""Dump the game's text from week ROMs into the readable text files that tools/textconv
turns back into asar source (see code/text/README.md).

    textdump.py dialogue     TABLE OUT.txt TITLE  w1=ROM w2=ROM ... [mq1=ROM ...]
    textdump.py descriptions TABLE OUT.txt TITLE  w1=ROM ...

The ROMs are week ROMs with or without a copier header (for a translation: already patched
with it). Every message is read from each ROM the way the game reads it; where the ROMs
differ, the file gets the message once per text, tagged with the ROMs that have it
(see "Variants" in code/text/README.md). The first ROM given decides the untagged text. A tag
like opt_x+w4 (the ROM with an optional patch) is only written where its text differs from
that of the ROM it is based on (w4).
"""
import sys

B = 0x8000


def load_rom(path):
    d = open(path, 'rb').read()
    return d[512:] if len(d) % 1024 == 512 else d


def lorom(bank, addr):
    return (bank & 0x7F) * B + (addr & 0x7FFF)


def word(r, bank, addr):
    o = lorom(bank, addr)
    return r[o] | r[o + 1] << 8


# ------------------------------------------------------------------------------------------
# Table files: lines HEX=text. The first text for a byte sequence is the one the dump writes;
# later lines for the same bytes are aliases accepted by textconv. /XX = the end byte.
# ------------------------------------------------------------------------------------------
class Table:
    def __init__(self, path):
        self.dec = {}          # bytes -> text
        self.end = None
        self.maxlen = 1
        for ln in open(path, encoding='utf-8'):
            ln = ln.rstrip('\n').rstrip('\r')
            if not ln or ln[0] in '#;':
                continue
            if ln[0] == '/':
                self.end = int(ln[1:3], 16)
                continue
            h, _, t = ln.partition('=')
            b = bytes.fromhex(h)
            if b not in self.dec:
                self.dec[b] = t
                self.maxlen = max(self.maxlen, len(b))

    def decode(self, data, cmdlen):
        """data: bytes of one message without its end byte. cmdlen(data, i) -> length of the
        control code at i (or None for a glyph). Returns the text."""
        out = []
        i = 0
        while i < len(data):
            n = cmdlen(data, i)
            hit = None
            for k in range(min(self.maxlen, len(data) - i), 0, -1):
                t = self.dec.get(bytes(data[i:i + k]))
                if t is not None:
                    hit = (k, t)
                    break
            if n and hit and hit[1].startswith('{') and hit[0] <= n:
                k, t = hit
                params = data[i + k:i + n]
                if params:
                    t = t[:-1] + ' ' + ' '.join('%02X' % p for p in params) + '}'
                out.append(t)
                i += n
            elif hit and (not n or hit[0] == n):
                out.append(hit[1])
                i += hit[0]
            elif n:
                out.append(''.join('{$%02X}' % p for p in data[i:i + n]))
                i += n
            else:
                out.append('{$%02X}' % data[i])
                i += 1
        return out


# ------------------------------------------------------------------------------------------
# Dialogue: the message table is built at boot by scanning the text bank (1C:C098); each
# message ends with $FB. Control code lengths come from the ROM's own tables.
# ------------------------------------------------------------------------------------------
def dialogue_messages(r):
    bank = r[lorom(0x1C, 0xC0A6)] & 0x7F
    lens = {c: r[lorom(0x1C, 0xBF7E + c)] for c in range(0xF5, 0x100)}

    def cmdlen(d, i):
        c = d[i]
        if c < 0xF6 or c == 0xFF:
            return None
        n = lens[c]
        if c == 0xFE and i + 1 < len(d) and r[lorom(0x1C, 0xC016 + d[i + 1] + 1)] & 0x80:
            n += 1
        return n

    op = r[lorom(0x1C, 0xC0F1)]
    if op == 0xC9:                       # cmp #end: scan until this address
        end, count = word(r, 0x1C, 0xC0F2), None
    elif op == 0x5C:                     # jml to a check of the n-th table entry (French)
        tgt = r[lorom(0x1C, 0xC0F2)] | r[lorom(0x1C, 0xC0F3)] << 8 | r[lorom(0x1C, 0xC0F4)] << 16
        o = lorom(tgt >> 16, tgt)
        while r[o] == 0xEA:
            o += 1
        assert r[o] == 0xAF, 'unknown message table end check'
        count, end = (r[o + 1] | r[o + 2] << 8) - 0x71C0, None
        count //= 2
    else:
        raise SystemExit('unknown message scanner at 1C:C0F1')
    o = lorom(bank, 0x8000)
    msgs, cur, i = [], o, o
    while True:
        if end is not None and i >= lorom(bank, end):
            assert i == lorom(bank, end)
            break
        if count is not None and len(msgs) == count:
            break
        c = r[i]
        n = cmdlen(r, i) or 1
        i += n
        if c == 0xFB:
            msgs.append(bytes(r[cur:i - 1]))
            cur = i
    return msgs, cmdlen


BREAK_BEFORE = ('{scroll}', '{line1}', '{line2}', '{line3}')


def format_dialogue(parts):
    lines = ['']
    for p in parts:
        if p in BREAK_BEFORE and lines[-1] != '':
            lines.append('')
        lines[-1] += p
    return lines


# ------------------------------------------------------------------------------------------
# Item descriptions (the menu's R button screen): 33 pointers at 0D:E02E into bank $23,
# each text ends with $FF, $F0 starts a new line.
# ------------------------------------------------------------------------------------------
DESC_TABLE, DESC_COUNT, DESC_BANK = (0x0D, 0xE02E), 33, 0x23


def desc_messages(r, three_lines):
    """English, Spanish, French: in bank $23, ended by $FF. Japanese (a table without an end
    byte): the original Japanese texts in bank $0D, three lines each ended by $FF."""
    msgs = []
    for i in range(DESC_COUNT):
        p = word(r, DESC_TABLE[0], DESC_TABLE[1] + 2 * i)
        if three_lines:
            o = e = lorom(0x0D, p)
            for _ in range(3):
                e = r.index(b'\xFF', e) + 1
        else:
            o = lorom(DESC_BANK, p)
            e = r.index(b'\xFF', o)
        msgs.append(bytes(r[o:e]))
    return msgs, lambda d, i: None


def format_desc(parts):
    lines = ['']
    for p in parts:
        lines[-1] += p
        if p == '{nl}':
            lines.append('')
    if lines[-1] == '' and len(lines) > 1:
        lines.pop()
    return lines


# ------------------------------------------------------------------------------------------
def protect(lines):
    """Spaces at the end of a line would be lost to editors that trim lines: write them as {sp}
    ({sp N} for N of them)."""
    out = []
    for ln in lines:
        n = len(ln) - len(ln.rstrip(' '))
        if n:
            ln = ln[:len(ln) - n] + ('{sp}' if n == 1 else '{sp %d}' % n)
        out.append(ln)
    return out


HELP = {
    'dialogue': """\
# Each message starts with [number] (hexadecimal, as the game's message number) and ends
# where the next one starts; the end code is added when it is converted. Line breaks in this
# file are only for reading: the box's lines are started by {line1} {line2} {line3} (or
# {scroll}, which scrolls the box up a line). {waitkey} waits for a button press.
# Characters and {codes}: see the table file next to this one and code/text/README.md; {$XX} is
# any byte, {sp} a space at the end of a line ({sp 3}: three).
# [number w4 mq4] is that message's text in those week ROMs only (w = main edition, mq =
# Master Quest); every other ROM uses the untagged [number]. A tag like opt_hurricane+w4 is
# the text with that optional patch in week 4 (code/optional).
""",
    'descriptions': """\
# The item descriptions of the menu's R button screen, in the order of the pointer table at
# 0D:E02E. {nl} starts a new line; line breaks in this file are only for reading.
# Characters: see the table file next to this one and code/text/README.md; {$XX} is any byte,
# {sp} a space at the end of a line ({sp 3}: three).
# [number w4 mq4]: that text in those week ROMs only (as in the dialogue file).
""",
}


def main():
    kind, table, out, title = sys.argv[1:5]
    roms = [a.split('=', 1) for a in sys.argv[5:]]
    t = Table(table)
    per = {}
    for tag, path in roms:
        r = load_rom(path)
        if kind == 'dialogue':
            msgs, cmdlen = dialogue_messages(r)
        else:
            msgs, cmdlen = desc_messages(r, t.end is None)
        fmt = format_dialogue if kind == 'dialogue' else format_desc
        per[tag] = [protect(fmt(t.decode(m, cmdlen))) for m in msgs]
    tags = [tag for tag, _ in roms]
    n = len(per[tags[0]])
    for tag in tags:
        assert len(per[tag]) == n, 'message count differs in %s' % tag
    width = 3 if n > 0xFF else 2
    with open(out, 'w', encoding='utf-8', newline='\n') as f:
        f.write('# BS Zelda: Ancient Stone Tablets - %s %s\n' % (
            'dialogue' if kind == 'dialogue' else 'item descriptions', title))
        f.write(HELP[kind])
        def base_of(tag):
            return next((p for p in tag.split('+') if p[:1] == 'w' or p[:2] == 'mq'), None)
        for i in range(n):
            texts = {}
            for tag in tags:
                b = base_of(tag)
                if '+' in tag and b in per and per[b][i] == per[tag][i]:
                    continue        # an optional patch that leaves this message as it is
                texts.setdefault(tuple(per[tag][i]), []).append(tag)
            first = True
            for lines, tg in texts.items():
                hdr = '%0*X' % (width, i)
                if not first:
                    hdr += ' ' + ' '.join(tg)
                f.write('\n[%s]\n' % hdr)
                for ln in lines:
                    f.write(ln + '\n')
                first = False


if __name__ == '__main__':
    main()
