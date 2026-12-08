/*
 * mkips - IPS patch tools for the optional patches.
 *
 *   mkips make <base.sfc> <modified.sfc> <out.ips>
 *       Writes an IPS that turns base into modified. The header checksum ($00:FFDC-FFDF,
 *       file offset 0x7FDC) is left out: a patch only touches the bytes it changes.
 *   mkips apply <rom.sfc> <patch.ips>...
 *       Applies IPS patches in place, in order.
 *   mkips check <base.sfc> <group:patch.ips>...
 *       Reports every pair of patches that changes the same bytes to different values
 *       (patches that write the same values there can be applied together). Patches that
 *       share a non-empty group name are alternatives (use one) and are not reported; a
 *       patch can be in several groups, separated by commas ("msu,text4:x.ips").
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECKSUM_OFS 0x7FDC

static void die(const char *m, const char *x) { fprintf(stderr, "mkips: %s %s\n", m, x ? x : ""); exit(1); }

static unsigned char *load(const char *path, long *size)
{
    FILE *f = fopen(path, "rb");
    if (!f) die("cannot open", path);
    fseek(f, 0, SEEK_END); *size = ftell(f); fseek(f, 0, SEEK_SET);
    unsigned char *d = malloc(*size + 1);
    if (fread(d, 1, *size, f) != (size_t)*size) die("cannot read", path);
    fclose(f);
    return d;
}

static void put3(FILE *f, long v) { fputc((v >> 16) & 255, f); fputc((v >> 8) & 255, f); fputc(v & 255, f); }

static int make(const char *a_path, const char *b_path, const char *out_path)
{
    long na, nb;
    unsigned char *a = load(a_path, &na), *b = load(b_path, &nb);
    if (na != nb) die("the files differ in size:", b_path);
    memcpy(b + CHECKSUM_OFS, a + CHECKSUM_OFS, 4);
    FILE *f = fopen(out_path, "wb");
    if (!f) die("cannot write", out_path);
    fwrite("PATCH", 1, 5, f);
    long i = 0;
    while (i < na) {
        if (a[i] == b[i]) { i++; continue; }
        long j = i;   /* a record runs on over single unchanged bytes */
        while (j < na && (a[j] != b[j] || (j + 1 < na && a[j + 1] != b[j + 1])) && j - i < 0xFFFF) j++;
        long st = i;
        if (st == 0x454F46) st--;   /* "EOF" is not a valid offset */
        put3(f, st); fputc(((j - st) >> 8) & 255, f); fputc((j - st) & 255, f);
        fwrite(b + st, 1, j - st, f);
        i = j;
    }
    fwrite("EOF", 1, 3, f);
    fclose(f);
    return 0;
}

typedef struct { long off, len; int rle; unsigned char *data; unsigned char val; } Rec;

static Rec *parse(const char *path, int *n)
{
    long size;
    unsigned char *d = load(path, &size);
    if (size < 8 || memcmp(d, "PATCH", 5)) die("not an IPS file:", path);
    Rec *r = malloc(sizeof(Rec) * (size / 3 + 1));
    long p = 5;
    *n = 0;
    while (p + 3 <= size && memcmp(d + p, "EOF", 3)) {
        Rec *q = &r[(*n)++];
        q->off = (d[p] << 16) | (d[p + 1] << 8) | d[p + 2];
        q->len = (d[p + 3] << 8) | d[p + 4];
        p += 5;
        q->rle = q->len == 0;
        if (q->rle) { q->len = (d[p] << 8) | d[p + 1]; q->val = d[p + 2]; p += 3; }
        else { q->data = d + p; p += q->len; }
    }
    return r;
}

static int apply(int argc, char **argv)
{
    long n;
    unsigned char *rom = load(argv[2], &n);
    for (int k = 3; k < argc; k++) {
        int nr;
        Rec *r = parse(argv[k], &nr);
        for (int i = 0; i < nr; i++) {
            if (r[i].off + r[i].len > n) die("patch writes past the end of the ROM:", argv[k]);
            if (r[i].rle) memset(rom + r[i].off, r[i].val, r[i].len);
            else memcpy(rom + r[i].off, r[i].data, r[i].len);
        }
    }
    FILE *f = fopen(argv[2], "wb");
    if (!f) die("cannot write", argv[2]);
    fwrite(rom, 1, n, f);
    fclose(f);
    return 0;
}

/* do the comma-separated group lists a[0..la) and b[0..lb) have a name in common? */
static int share_group(const char *a, size_t la, const char *b, size_t lb)
{
    for (size_t i = 0; i < la;) {
        size_t j = i;
        while (j < la && a[j] != ',') j++;
        for (size_t k = 0; k < lb;) {
            size_t m = k;
            while (m < lb && b[m] != ',') m++;
            if (j > i && j - i == m - k && !strncmp(a + i, b + k, j - i)) return 1;
            k = m + 1;
        }
        i = j + 1;
    }
    return 0;
}

static int check(int argc, char **argv)
{
    long n;
    unsigned char *base = load(argv[2], &n);
    int np = argc - 3, bad = 0;
    unsigned char **changed = malloc(sizeof(char *) * np);
    unsigned char **value = malloc(sizeof(char *) * np);
    for (int k = 0; k < np; k++) {
        const char *path = strchr(argv[3 + k], ':') + 1;
        int nr;
        Rec *r = parse(path, &nr);
        changed[k] = calloc(n, 1);
        value[k] = calloc(n, 1);
        for (int i = 0; i < nr; i++)
            for (long j = 0; j < r[i].len; j++) {
                unsigned char v = r[i].rle ? r[i].val : r[i].data[j];
                if (base[r[i].off + j] != v) changed[k][r[i].off + j] = 1;
                value[k][r[i].off + j] = v;
            }
    }
    for (int a = 0; a < np; a++)
        for (int b = a + 1; b < np; b++) {
            const char *ga = argv[3 + a], *gb = argv[3 + b];
            size_t la = strchr(ga, ':') - ga, lb = strchr(gb, ':') - gb;
            if (share_group(ga, la, gb, lb)) continue;
            long c = 0;
            for (long j = 0; j < n; j++) c += changed[a][j] & changed[b][j] & (value[a][j] != value[b][j]);
            if (c) { printf("COLLISION: %s x %s: %ld bytes\n", ga + la + 1, gb + lb + 1, c); bad++; }
        }
    printf("%d patches checked, %d collisions\n", np, bad);
    return bad != 0;
}

int main(int argc, char **argv)
{
    if (argc == 5 && !strcmp(argv[1], "make")) return make(argv[2], argv[3], argv[4]);
    if (argc >= 4 && !strcmp(argv[1], "apply")) return apply(argc, argv);
    if (argc >= 4 && !strcmp(argv[1], "check")) return check(argc, argv);
    fprintf(stderr, "usage: mkips make <base> <modified> <out.ips> | apply <rom> <ips>... | check <base> <group:ips>...\n");
    return 2;
}
