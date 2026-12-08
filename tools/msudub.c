/* msudub - prepares Conn's English dub MSU-1 files for the single ROM.
 *
 *   msudub [--move] <folder> <rom>
 *
 * <folder> holds Conn's files for the four weeks: bszelda_ast1.msu ... bszelda_ast4.msu
 * (the videos) and bszelda_ast<w>-<n>.pcm (the audio). <rom> is the patched ROM file
 * (or its name without .sfc); the files are written next to it:
 *
 *   <rom>.msu        the four videos, after a table of their offsets (four 32-bit
 *                    little-endian values, week 1 first)
 *   <rom>-<t>.pcm    week w's track n as track t = 10*(w-1)+n (week 1: 1-4,
 *                    week 2: 11-14, week 3: 21-24, week 4: 31-35)
 *
 * The PCM files are copied, or with --move renamed (faster, and no extra disk space;
 * the original files are then gone from <folder>).
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void die(const char *m, const char *x) { fprintf(stderr, "msudub: %s %s\n", m, x ? x : ""); exit(1); }

static long long copy_into(FILE *out, const char *path)
{
    FILE *f = fopen(path, "rb");
    if (!f) die("cannot open", path);
    static char buf[1 << 16];
    long long total = 0;
    size_t n;
    while ((n = fread(buf, 1, sizeof buf, f)) > 0) {
        if (fwrite(buf, 1, n, out) != n) die("cannot write the .msu file", 0);
        total += (long long)n;
    }
    fclose(f);
    return total;
}

static void copy_file(const char *from, const char *to)
{
    FILE *out = fopen(to, "wb");
    if (!out) die("cannot write", to);
    copy_into(out, from);
    if (fclose(out)) die("cannot write", to);
}

int main(int argc, char **argv)
{
    int move = 0, a = 1;
    if (argc > 1 && !strcmp(argv[1], "--move")) { move = 1; a++; }
    if (argc - a != 2) {
        fprintf(stderr, "usage: msudub [--move] <folder with Conn's files> <patched rom>\n");
        return 1;
    }
    const char *dir = argv[a];
    char base[4096], path[4200], dst[4200];
    snprintf(base, sizeof base, "%s", argv[a + 1]);
    size_t bl = strlen(base);
    if (bl > 4 && (!strcmp(base + bl - 4, ".sfc") || !strcmp(base + bl - 4, ".smc"))) base[bl - 4] = 0;

    /* videos */
    snprintf(dst, sizeof dst, "%s.msu", base);
    FILE *out = fopen(dst, "wb");
    if (!out) die("cannot write", dst);
    unsigned char table[16] = {0};
    fwrite(table, 1, 16, out);
    long long ofs = 16;
    for (int w = 1; w <= 4; w++) {
        for (int k = 0; k < 4; k++) table[(w - 1) * 4 + k] = (unsigned char)(ofs >> (8 * k));
        snprintf(path, sizeof path, "%s/bszelda_ast%d.msu", dir, w);
        ofs += copy_into(out, path);
        printf("week %d video: %s\n", w, path);
    }
    fseek(out, 0, SEEK_SET);
    fwrite(table, 1, 16, out);
    if (fclose(out)) die("cannot write", dst);
    printf("-> %s\n", dst);

    /* audio */
    for (int w = 1; w <= 4; w++)
        for (int n = 1; n <= (w == 4 ? 5 : 4); n++) {
            snprintf(path, sizeof path, "%s/bszelda_ast%d-%d.pcm", dir, w, n);
            snprintf(dst, sizeof dst, "%s-%d.pcm", base, 10 * (w - 1) + n);
            FILE *f = fopen(path, "rb");
            if (!f) die("cannot open", path);
            fclose(f);
            if (move) {
                remove(dst);
                if (rename(path, dst)) die("cannot rename", path);
            } else
                copy_file(path, dst);
            printf("%s -> %s\n", path, dst);
        }
    return 0;
}
