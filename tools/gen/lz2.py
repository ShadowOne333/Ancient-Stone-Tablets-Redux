"""ALttP graphics compression (LC_LZ2): decompress, and a simple compressor."""
def decompress(rom, off):
    out = bytearray(); p = off
    while True:
        h = rom[p]; p += 1
        if h == 0xFF:
            return bytes(out), p - off
        cmd = h >> 5
        if cmd == 7:
            cmd = (h >> 2) & 7
            n = ((h & 3) << 8 | rom[p]) + 1; p += 1
        else:
            n = (h & 0x1F) + 1
        if cmd == 0:
            out += rom[p:p + n]; p += n
        elif cmd == 1:
            out += bytes([rom[p]]) * n; p += 1
        elif cmd == 2:
            a, b = rom[p], rom[p + 1]; p += 2
            out += bytes((a if i % 2 == 0 else b) for i in range(n))
        elif cmd == 3:
            v = rom[p]; p += 1
            out += bytes(((v + i) & 0xFF) for i in range(n))
        else:
            src = rom[p] | rom[p + 1] << 8; p += 2
            for i in range(n):
                out.append(out[src + i])

def _hdr(cmd, n):
    n -= 1
    if n < 32:
        return bytes([cmd << 5 | n])
    return bytes([0xE0 | cmd << 2 | n >> 8, n & 0xFF])

def compress(data):
    """Byte fills and copies from earlier output where they save space, else literals."""
    out = bytearray(); lit = bytearray(); i = 0; n = len(data)
    def flush():
        nonlocal lit
        while lit:
            k = min(1024, len(lit)); out.extend(_hdr(0, k) + lit[:k]); lit = lit[k:]
    while i < n:
        # byte fill
        r = 1
        while i + r < n and data[i + r] == data[i] and r < 1024: r += 1
        # copy from earlier output (absolute offset)
        best = 0; bsrc = 0
        if i >= 1:
            for s in range(max(0, i - 0x800), i):
                l = 0
                while i + l < n and l < 1024 and data[s + l] == data[i + l]: l += 1
                if l > best: best, bsrc = l, s
        if r >= 3 and r >= best:
            flush(); out += _hdr(1, r) + bytes([data[i]]); i += r
        elif best >= 4:
            flush(); out += _hdr(4, best) + bytes([bsrc & 0xFF, bsrc >> 8]); i += best
        else:
            lit.append(data[i]); i += 1
    flush(); out.append(0xFF)
    return bytes(out)
