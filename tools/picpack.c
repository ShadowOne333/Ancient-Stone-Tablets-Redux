/*
 * picpack - compresses the full-screen pictures and places them in free ROM banks.
 *
 *   picpack <pictures.bin> <out-dir> <free-banks> <name>...
 *
 * <pictures.bin>  the extracted pictures, 64 KiB each (two LoROM banks: graphics in the
 *                 first 0xE000 bytes, tile map + palette + code at 0xE100-0xFFFF), in the
 *                 same order as the names. The picture code has already been adjusted by
 *                 code/pictures/picture_code.asm.
 * <out-dir>       receives pictures.asm (included by code/main.asm) and one .bin per used bank.
 * <free-banks>    "1=22,27,34;2=27,34;..." : banks of each week image that hold nothing;
 *                 "3D:9100" is a bank free from $9100 on, "3D:9100-FF00" one free from
 *                 $9100 up to (not including) $FF00.
 *
 * Compression format (decoded by Kernel_Decompress in code/pictures/kernel.asm):
 *   00-7E  literal run of (c+1) bytes follows
 *   7F     end of chunk
 *   80-FF  copy (c&7F)+3 bytes from the 16-bit WRAM address that follows (bank $7F)
 * A chunk decodes to consecutive bytes starting at its destination address in bank $7F.
 * No chunk is longer than 6000 bytes, so many chunks fit in the leftover space of a bank.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PIC_SIZE   0x10000
#define GFX_SIZE   0xE000
#define TAIL_OFS   0xE100
#define TAIL_SIZE  0x1F00
#define MAX_CHUNK  6000
#define MAX_CAND   24
#define BANK       0x8000

typedef struct { int dst; unsigned char *data; int len; } Chunk;
typedef struct { int week, bank, pos, end; } Run;     /* free space: pos..end in a bank */
typedef struct { int week, bank, addr, dst; } Placed;

static Chunk chunks[512];
static int nchunks;

static void die(const char *m) { fprintf(stderr, "picpack: %s\n", m); exit(1); }

/* --- compressor ------------------------------------------------------------------ */
static int *head, *prev;          /* hash chains: newest position first */
static int *keys, nkeys;          /* keys in use, to reset head[] cheaply */
static unsigned char out[MAX_CHUNK + 512];
static int outlen;
static unsigned char lit[MAX_CHUNK + 512];
static int litlen;

static int key3(const unsigned char *p) { return p[0] | (p[1] << 8) | (p[2] << 16); }
static void insert(const unsigned char *d, int j)
{
    int k = key3(d + j);
    if (head[k] < 0) keys[nkeys++] = k;
    prev[j] = head[k]; head[k] = j;
}

static void flush_literals(void)
{
    int p = 0;
    while (p < litlen) {
        int k = litlen - p < 127 ? litlen - p : 127;
        out[outlen++] = (unsigned char)(k - 1);
        memcpy(out + outlen, lit + p, k); outlen += k; p += k;
    }
    litlen = 0;
}

static void close_chunk(int dst)
{
    flush_literals();
    out[outlen++] = 0x7F;
    chunks[nchunks].dst = dst;
    chunks[nchunks].len = outlen;
    chunks[nchunks].data = malloc(outlen);
    memcpy(chunks[nchunks].data, out, outlen);
    nchunks++;
    outlen = 0;
}

/* compress data[0..n) that will live at WRAM address base; appends chunks */
static void compress(const unsigned char *d, int n, int base)
{
    int i = 0, start = 0, first = nchunks;
    while (nkeys) head[keys[--nkeys]] = -1;
    outlen = litlen = 0;
    while (i < n) {
        int best = 0, bp = 0;
        if (i + 3 <= n) {
            int m = n - i < 130 ? n - i : 130, c = head[key3(d + i)];
            for (int t = 0; t < MAX_CAND && c >= 0; t++, c = prev[c]) {
                int l = 0;
                while (l < m && d[c + l] == d[i + l]) l++;
                if (l > best) { best = l; bp = c; }
                if (l == m) break;
            }
        }
        if (best >= 4 || (best == 3 && litlen == 0)) {
            flush_literals();
            out[outlen++] = (unsigned char)(0x80 | (best - 3));
            out[outlen++] = (unsigned char)((base + bp) & 0xFF);
            out[outlen++] = (unsigned char)((base + bp) >> 8);
            int stop = i + best < n - 2 ? i + best : n - 2;
            for (int j = i; j < stop; j++) insert(d, j);
            i += best;
        } else {
            if (i + 3 <= n) insert(d, i);
            lit[litlen++] = d[i]; i++;
        }
        if (outlen + litlen + 4 + litlen / 127 >= MAX_CHUNK) { close_chunk(base + start); start = i; }
    }
    close_chunk(base + start);
    /* drop empty chunks (a lone end marker), except the first one */
    int w = first + 1;
    for (int r = first + 1; r < nchunks; r++)
        if (chunks[r].len > 1) chunks[w++] = chunks[r];
    nchunks = w;
}

/* --- main ------------------------------------------------------------------------ */
static Run runs[256];
static int nruns;
static unsigned char banks[4][0x40][BANK];
static int used[4][0x40];
static int first[4][0x40];                     /* offset of the bank's free space */

int main(int argc, char **argv)
{
    if (argc < 5) die("usage: picpack <pictures.bin> <out-dir> <free-banks> <name>...");
    const char *outdir = argv[2];
    int npics = argc - 4;

    FILE *f = fopen(argv[1], "rb");
    if (!f) die("cannot open the pictures file");
    unsigned char *pics = malloc((size_t)npics * PIC_SIZE);
    if (fread(pics, PIC_SIZE, npics, f) != (size_t)npics) die("pictures file is too short");
    fclose(f);

    /* free banks: "1=22,27;2=27" */
    for (char *s = argv[3]; *s; ) {
        int week = (int)strtol(s, &s, 10);
        if (*s++ != '=' || week < 1 || week > 4) die("bad free-bank list");
        for (;;) {
            int bank = (int)strtol(s, &s, 16), start = 0x8000, end = 0x10000;
            if (*s == ':') {            /* bank:start or bank:start-end - free only there */
                s++;
                start = (int)strtol(s, &s, 16);
                if (*s == '-') { s++; end = (int)strtol(s, &s, 16); }
                if (start < 0x8000 || end > 0x10000 || start >= end) die("bad free-bank list");
            }
            runs[nruns].week = week; runs[nruns].bank = bank; runs[nruns].pos = start; runs[nruns].end = end; nruns++;
            first[week - 1][bank & 0x3F] = start - 0x8000;
            if (*s == ',') { s++; continue; }
            if (*s == ';') s++;
            break;
        }
    }

    head = malloc(sizeof(int) << 24);
    for (int k = 0; k < (1 << 24); k++) head[k] = -1;
    keys = malloc(sizeof(int) * GFX_SIZE);
    prev = malloc(sizeof(int) * GFX_SIZE);

    char path[1024];
    snprintf(path, sizeof path, "%s/pictures.asm", outdir);
    FILE *asmf = fopen(path, "w");
    if (!asmf) die("cannot write pictures.asm");
    fprintf(asmf, "; Generated by tools/picpack - do not edit.\n"
                  "; Chunk lists read by the picture loader in code/pictures/kernel.asm. Each entry:\n"
                  ";   SA-1 window value for banks $A0-$BF, ROM bank, source address, destination in $7F\n\n");

    Placed *placed = malloc(sizeof(Placed) * 512 * 2);
    int *count = calloc(npics, sizeof(int));
    int np = 0;
    for (int p = 0; p < npics; p++) {
        unsigned char *pic = pics + (size_t)p * PIC_SIZE;
        nchunks = 0;
        compress(pic + TAIL_OFS, TAIL_SIZE, 0xE100);
        compress(pic, GFX_SIZE, 0x0000);
        for (int c = 0; c < nchunks; c++) {
            /* best fit: the run with the least space that still holds the chunk */
            int best = -1;
            for (int r = 0; r < nruns; r++) {
                int room = runs[r].end - runs[r].pos;
                if (room < chunks[c].len) continue;
                if (best < 0 || room < runs[best].end - runs[best].pos) best = r;
            }
            if (best < 0) { fprintf(stderr, "picpack: no room for picture %s\n", argv[4 + p]); return 1; }
            Run *r = &runs[best];
            memcpy(banks[r->week - 1][r->bank] + (r->pos - 0x8000), chunks[c].data, chunks[c].len);
            placed[np].week = r->week; placed[np].bank = r->bank; placed[np].addr = r->pos; placed[np].dst = chunks[c].dst;
            np++; count[p]++;
            r->pos += chunks[c].len;
            if (r->pos - 0x8000 > used[r->week - 1][r->bank]) used[r->week - 1][r->bank] = r->pos - 0x8000;
            free(chunks[c].data);
        }
    }

    /* the data, one file per bank, written into the week image that owns the bank */
    for (int w = 0; w < 4; w++) {
        int any = 0;
        for (int b = 0; b < 0x40; b++) {
            if (!used[w][b]) continue;
            if (!any) { fprintf(asmf, "if !week == %d\n", w + 1); any = 1; }
            snprintf(path, sizeof path, "%s/pictures_week%d_bank%02X.bin", outdir, w + 1, b);
            FILE *bf = fopen(path, "wb");
            if (!bf) die("cannot write a bank file");
            fwrite(banks[w][b] + first[w][b], 1, used[w][b] - first[w][b], bf);
            fclose(bf);
            fprintf(asmf, "    org $%02X%04X : incbin \"pictures_week%d_bank%02X.bin\"\n", b, 0x8000 + first[w][b], w + 1, b);
        }
        if (any) fprintf(asmf, "endif\n");
    }

    /* chunk lists (in every week image, at Kernel_PictureTables) */
    fprintf(asmf, "\norg Kernel_PictureTables\n");
    int k = 0;
    for (int p = 0; p < npics; p++) {
        fprintf(asmf, "PictureChunks_%s:\n", argv[4 + p]);
        for (int c = 0; c < count[p]; c++, k++) {
            Placed *q = &placed[k];
            fprintf(asmf, "    db $%02X,$%02X : dw $%04X,$%04X\n",
                    0x80 | (2 * (q->week - 1) + 1), 0xA0 | (q->bank & 0x1F), q->addr, q->dst);
        }
        fprintf(asmf, "    db $00\n");
    }
    fprintf(asmf, "PictureChunks_End:\n");
    fclose(asmf);
    return 0;
}
