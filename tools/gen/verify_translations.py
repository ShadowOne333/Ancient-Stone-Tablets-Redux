#!/usr/bin/env python3
"""Check that each translation's source gives the same week ROMs as its authors' IPS files.

    python3 tools/gen/verify_translations.py            (from the main folder, after `make`)

For every translation and week ROM: the clean week ROM (rom/, header removed) with the
translation's IPS files from release/ applied is the expected ROM; the clean week ROM with
the translation's asar files assembled, its pictures/ IPS file applied and its text (the .txt
files, converted by textconv, placed by text.asm) assembled must be the same file, byte for
byte. Prints the MD5 of both and whether the internal checksum in the ROM header (LoROM,
$00:FFDC-FFDF) matches the ROM's data, for it and for the clean ROM (the Official Version's
week ROMs have $F601 there, which never matches, and the translations keep it). Needs asar and build/tools/textconv (made by `make`).
"""
import hashlib, os, subprocess, sys, tempfile

T = 'code/text/translations'
TR = {  # name: (folder, asar files, {tag: [release IPS files]})
    'japanese': ('japanese', ['japanese.asm'],
                 {'w%d' % w: ['release/japa_w%d.ips' % w] for w in range(1, 5)}),
    'japanese-darkshade': ('japanese', ['japanese.asm', 'title_darkshade.asm'],
                           {'w%d' % w: ['release/japa_w%d.ips' % w,
                                        'release/title_darkshade/JP_bszelda_ast%d.ips' % w] for w in range(1, 5)}),
    'spanish': ('spanish', ['spanish.asm'],
                {'w%d' % w: ['release/BS_Zelda_AST_S%d.ips' % w] for w in range(1, 5)}),
    'french': ('french', ['french.asm'],
               dict([('w%d' % w, ['release/original/Semaine_%d.ips' % w]) for w in range(1, 5)] +
                    [('mq%d' % w, ['release/master_quest/Semaine_%d_MQ.ips' % w]) for w in range(1, 5)])),
}


def rom(tag):
    p = 'rom/bszelda_%s%s.smc' % ('mq' if tag.startswith('mq') else 'ast', tag[-1])
    d = open(p, 'rb').read()
    return bytearray(d[512:] if len(d) % 1024 == 512 else d)


def apply_ips(data, path, header):
    b = open(path, 'rb').read()
    assert b[:5] == b'PATCH', path
    i = 5
    while b[i:i + 3] != b'EOF':
        off = int.from_bytes(b[i:i + 3], 'big') - header; n = int.from_bytes(b[i + 3:i + 5], 'big'); i += 5
        if n == 0:
            d = bytes([b[i + 2]]) * int.from_bytes(b[i:i + 2], 'big'); i += 3
        else:
            d = b[i:i + n]; i += n
        for k, v in enumerate(d):
            if 0 <= off + k:
                if off + k >= len(data):
                    data.extend(bytes(off + k + 1 - len(data)))
                data[off + k] = v


def checksum_ok(d):
    s = sum(d) & 0xFFFF
    c = d[0x7FDE] | d[0x7FDF] << 8
    x = d[0x7FDC] | d[0x7FDD] << 8
    return s == c and (c ^ x) == 0xFFFF


def main():
    tc = os.path.join('build', 'tools', 'textconv.exe' if os.name == 'nt' else 'textconv')
    if not os.path.exists(tc):
        tc = 'tools/win32/textconv.exe'
    bad = 0
    with tempfile.TemporaryDirectory() as tmp:
        for name, (folder, asms, targets) in TR.items():
            d = os.path.join(T, folder)
            gen = os.path.join(tmp, folder)
            os.makedirs(gen, exist_ok=True)
            for f, label in (('dialogue', 'Dialogue'), ('descriptions', 'Descriptions')):
                subprocess.run([tc, os.path.join(d, f + '.tbl'), os.path.join(d, f + '.txt'),
                                os.path.join(gen, f + '.asm'), label], check=True)
            main_asm = os.path.join(tmp, 'text_%s.asm' % folder)
            open(main_asm, 'w').write('asar 1.91\nlorom\n!week ?= 1\n!mq ?= 0\nincsrc "%s"\n'
                                      % os.path.abspath(os.path.join(d, 'text.asm')).replace('\\', '/'))
            for tag, ipss in targets.items():
                week, mq = tag[-1], '1' if tag.startswith('mq') else '0'
                exp = rom(tag)
                for p in ipss:
                    apply_ips(exp, os.path.join(d, p), 512)
                out = os.path.join(tmp, 'got.sfc')
                open(out, 'wb').write(rom(tag))
                for a in asms:
                    subprocess.run(['asar', '--no-title-check', '--fix-checksum=off', '-Dweek=' + week,
                                    '-Dmq=' + mq, os.path.join(d, a), out], check=True, capture_output=True)
                got = bytearray(open(out, 'rb').read())
                pics = [os.path.join(d, 'pictures', t + '.ips') for t in (tag, 'w' + week)]
                pics = [p for p in pics if os.path.exists(p)]
                if pics:
                    apply_ips(got, pics[0], 0)
                open(out, 'wb').write(got)
                subprocess.run(['asar', '--no-title-check', '--fix-checksum=off', '-I' + gen, '-Dweek=' + week,
                                '-Dmq=' + mq, main_asm, out], check=True, capture_output=True)
                got = open(out, 'rb').read()
                m1, m2 = hashlib.md5(exp).hexdigest(), hashlib.md5(got).hexdigest()
                same = bytes(exp) == got
                bad += not same
                print('%-19s %-4s IPS %s  source %s  %s  header checksum: %s (clean ROM: %s)' % (
                    name, tag, m1, m2, 'same' if same else 'DIFFERENT (%d bytes)' % sum(
                        1 for a, b in zip(exp, got) if a != b),
                    'valid' if checksum_ok(got) else 'not valid', 'valid' if checksum_ok(rom(tag)) else 'not valid'))
    print('all the same' if not bad else '%d DIFFERENT' % bad)
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
