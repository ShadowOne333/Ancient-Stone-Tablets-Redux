/*
 * textconv - turn a text file of the game's messages into asar source (see code/text/README.md).
 *
 *   textconv TABLE.tbl TEXT.txt OUT.asm LABEL
 *
 * TABLE: lines "HEX=text" (the bytes the text stands for; several texts may give the same
 * bytes, a text may stand for only one byte sequence), "/XX" = the byte ending every message
 * (without it, nothing is added),
 * and comment lines starting with # or ;. A text is either characters or a {name} code.
 *
 * TEXT: messages, each starting with a line [ID] or [ID tag tag ...] (ID hexadecimal, in
 * order from 0; tags: wN = week N of the main edition, mqN = week N of Master Quest, any
 * other word = an asar define that is true, a+b = both). Line breaks inside a message are
 * ignored. {name} and {name XX YY} = the code's bytes followed by the bytes XX YY, {$XX} =
 * the byte XX, {sp} = the table's text " ", {sp N} = N of them (decimal). Lines starting
 * with # are comments.
 *
 * A tagged text follows the untagged text of its ID.
 *
 * OUT: LABEL: then LABEL_<ID>: db ... for every message (asar if/elseif/else where a message
 * has tagged texts), LABEL_End:, !LABEL_Count and macro LABEL_Pointers() (dw of all IDs).
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXENT 4096

typedef struct { char *text; unsigned char bytes[8]; int n; } Entry;
static Entry ent[MAXENT];
static int nent, endbyte = -1;
static const char *tblname, *txtname;

static void die(const char *file, int line, const char *msg, const char *arg)
{
    if (line) fprintf(stderr, "%s:%d: %s%s%s\n", file, line, msg, arg ? " " : "", arg ? arg : "");
    else fprintf(stderr, "%s: %s%s%s\n", file, msg, arg ? " " : "", arg ? arg : "");
    exit(1);
}

static char *readfile(const char *name)
{
    FILE *f = fopen(name, "rb");
    long n;
    char *b;
    if (!f) die(name, 0, "cannot open", NULL);
    fseek(f, 0, SEEK_END); n = ftell(f); fseek(f, 0, SEEK_SET);
    b = malloc(n + 1);
    if (fread(b, 1, n, f) != (size_t)n) die(name, 0, "cannot read", NULL);
    b[n] = 0;
    fclose(f);
    if ((unsigned char)b[0] == 0xEF && (unsigned char)b[1] == 0xBB && (unsigned char)b[2] == 0xBF)
        memmove(b, b + 3, n - 2);                      /* UTF-8 byte order mark */
    return b;
}

static int hexval(int c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

/* splits a buffer into lines in place (drops \r); returns the line count */
static int lines_of(char *buf, char ***out)
{
    int n = 0, cap = 1024;
    char **l = malloc(cap * sizeof *l), *p = buf;
    while (*p) {
        char *e = strchr(p, '\n');
        if (n == cap) l = realloc(l, (cap *= 2) * sizeof *l);
        l[n++] = p;
        if (!e) break;
        *e = 0;
        if (e > p && e[-1] == '\r') e[-1] = 0;
        p = e + 1;
    }
    *out = l;
    return n;
}

static void load_table(const char *name)
{
    char **l;
    int n = lines_of(readfile(name), &l), i, j;
    for (i = 0; i < n; i++) {
        char *s = l[i], *eq;
        int k = 0;
        if (!*s || *s == '#' || *s == ';') continue;
        if (*s == '/') {
            if (hexval(s[1]) < 0 || hexval(s[2]) < 0) die(name, i + 1, "bad end byte", NULL);
            endbyte = hexval(s[1]) * 16 + hexval(s[2]);
            continue;
        }
        eq = strchr(s, '=');
        if (!eq || eq == s || !eq[1]) die(name, i + 1, "expected HEX=text", NULL);
        if (nent == MAXENT) die(name, i + 1, "too many entries", NULL);
        for (j = 0; s + j < eq; j += 2) {
            if (hexval(s[j]) < 0 || hexval(s[j + 1]) < 0 || k == 8) die(name, i + 1, "bad hex", NULL);
            ent[nent].bytes[k++] = hexval(s[j]) * 16 + hexval(s[j + 1]);
        }
        ent[nent].n = k;
        ent[nent].text = eq + 1;
        for (j = 0; j < nent; j++)
            if (!strcmp(ent[j].text, eq + 1) && (ent[j].n != k || memcmp(ent[j].bytes, ent[nent].bytes, k)))
                die(name, i + 1, "text stands for two byte sequences:", eq + 1);
        nent++;
    }
}

static Entry *find_text(const char *t, size_t len)
{
    int j;
    for (j = 0; j < nent; j++)
        if (strlen(ent[j].text) == len && !memcmp(ent[j].text, t, len)) return &ent[j];
    return NULL;
}

/* ---------------------------------------------------------------------------------------- */

typedef struct { char *id; char **tags; int ntags; unsigned char *b; int n, cap; int line; } Msg;

static void put(Msg *m, int c)
{
    if (m->n == m->cap) m->b = realloc(m->b, m->cap = m->cap ? m->cap * 2 : 256);
    m->b[m->n++] = c;
}

static void encode(Msg *m, const char *s, int line)
{
    while (*s) {
        if (*s == '{') {
            const char *e = strchr(s, '}'), *sp;
            Entry *x;
            if (!e) die(txtname, line, "missing } after", s);
            if (s[1] == '$') {
                if (e - s != 4 || hexval(s[2]) < 0 || hexval(s[3]) < 0) die(txtname, line, "bad {$XX}:", s);
                put(m, hexval(s[2]) * 16 + hexval(s[3]));
            } else if (!memcmp(s, "{sp}", 4) || !memcmp(s, "{sp ", 4)) {
                int count = 1;
                if (s[3] == ' ') {
                    char *q;
                    count = (int)strtol(s + 4, &q, 10);
                    if (q != e || count < 1) die(txtname, line, "bad {sp N}:", s);
                }
                if (!(x = find_text(" ", 1))) die(txtname, line, "the table has no space for {sp}", NULL);
                while (count--)
                    for (int k = 0; k < x->n; k++) put(m, x->bytes[k]);
            } else {
                char name[64];
                size_t nl;
                sp = memchr(s, ' ', e - s);
                nl = (sp ? sp : e) - s;
                if (nl + 2 > sizeof name) die(txtname, line, "unknown code", s);
                memcpy(name, s, nl); name[nl] = '}'; name[nl + 1] = 0;
                if (!(x = find_text(name, nl + 1))) {
                    char msg[80];
                    snprintf(msg, sizeof msg, "%.*s", (int)(e - s + 1), s);
                    die(txtname, line, "unknown code", msg);
                }
                for (int k = 0; k < x->n; k++) put(m, x->bytes[k]);
                for (const char *p = sp; p && p < e; ) {
                    while (*p == ' ') p++;
                    if (p >= e) break;
                    if (hexval(p[0]) < 0 || hexval(p[1]) < 0) die(txtname, line, "bad parameter in", s);
                    put(m, hexval(p[0]) * 16 + hexval(p[1]));
                    p += 2;
                }
            }
            s = e + 1;
        } else {
            Entry *best = NULL;
            size_t bl = 0;
            for (int j = 0; j < nent; j++) {
                size_t l = strlen(ent[j].text);
                if (ent[j].text[0] == '{' || l <= bl) continue;
                if (!strncmp(s, ent[j].text, l)) { best = &ent[j]; bl = l; }
            }
            if (!best) {
                char ch[8] = {0};
                int k = 1;
                while (k < 4 && (s[k] & 0xC0) == 0x80) k++;
                memcpy(ch, s, k);
                die(txtname, line, "character not in the table:", ch);
            }
            for (int k = 0; k < best->n; k++) put(m, best->bytes[k]);
            s += bl;
        }
    }
}

static void cond(FILE *f, const char *tag)
{
    /* one tag: parts joined with + (asar's if takes && but no parentheses) */
    char buf[128], *p, *q;
    int first = 1;
    snprintf(buf, sizeof buf, "%s", tag);
    for (p = buf; p; p = q) {
        q = strchr(p, '+');
        if (q) *q++ = 0;
        if (!first) fputs(" && ", f);
        first = 0;
        if (p[0] == 'w' && p[1] >= '1' && p[1] <= '4' && !p[2])
            fprintf(f, "!week == %c && !mq == 0", p[1]);
        else if (p[0] == 'm' && p[1] == 'q' && p[2] >= '1' && p[2] <= '4' && !p[3])
            fprintf(f, "!week == %c && !mq == 1", p[2]);
        else
            fprintf(f, "!%s != 0", p);
    }
}

static void emit(FILE *f, const char *label, Msg *m)
{
    int i;
    fprintf(f, "%s_%s:\n", label, m->id);
    for (i = 0; i < m->n; i++)
        fprintf(f, "%s$%02X%s", i % 16 ? "," : "    db ", m->b[i], i % 16 == 15 || i == m->n - 1 ? "\n" : "");
}

int main(int argc, char **argv)
{
    char **l, *label;
    int n, i, nm = 0, cap = 1024, nids = 0;
    Msg *ms = calloc(cap, sizeof *ms), *cur = NULL;
    FILE *f;
    if (argc != 5) {
        fprintf(stderr, "usage: textconv TABLE.tbl TEXT.txt OUT.asm LABEL\n");
        return 2;
    }
    tblname = argv[1]; txtname = argv[2]; label = argv[4];
    load_table(tblname);
    n = lines_of(readfile(txtname), &l);
    for (i = 0; i < n; i++) {
        char *s = l[i];
        if (*s == '#') continue;
        if (*s == '[' && strchr(s, ']')) {
            char *e = strchr(s, ']'), *p, *t;
            unsigned id = 0;
            if (e[1]) die(txtname, i + 1, "text after ] of a message number", NULL);
            *e = 0;
            if (nm == cap) ms = realloc(ms, (cap *= 2) * sizeof *ms), memset(ms + nm, 0, (cap - nm) * sizeof *ms);
            cur = &ms[nm++];
            cur->line = i + 1;
            p = s + 1;
            t = strtok(p, " ");
            if (!t) die(txtname, i + 1, "missing message number", NULL);
            for (char *h = t; *h; h++)
                if (hexval(*h) < 0) die(txtname, i + 1, "bad message number", t);
            id = strtoul(t, NULL, 16);
            cur->id = t;
            while ((t = strtok(NULL, " "))) {
                cur->tags = realloc(cur->tags, (cur->ntags + 1) * sizeof *cur->tags);
                cur->tags[cur->ntags++] = t;
            }
            if (cur->ntags == 0) {
                if (id != (unsigned)nids) {
                    char want[16];
                    snprintf(want, sizeof want, "%X", nids);
                    die(txtname, i + 1, "messages must be in order; expected number", want);
                }
                nids++;
            } else if (id + 1 != (unsigned)nids) {
                die(txtname, i + 1, "a tagged text must follow the untagged text of its number", NULL);
            }
            continue;
        }
        if (!cur) {
            if (*s) die(txtname, i + 1, "text before the first [number]", NULL);
            continue;
        }
        encode(cur, s, i + 1);
    }
    if (endbyte >= 0)
        for (i = 0; i < nm; i++) put(&ms[i], endbyte);

    if (!(f = fopen(argv[3], "w"))) die(argv[3], 0, "cannot write", NULL);
    fprintf(f, "; Generated by textconv from %s with %s.\n; Edit the text file, not this one.\n\n", txtname, tblname);
    fprintf(f, "!%s_Count = %d\n\n%s:\n", label, nids, label);
    for (i = 0; i < nm; i++) {
        int j = i + 1, k;
        if (ms[i].ntags) continue;
        if (j == nm || !ms[j].ntags) { emit(f, label, &ms[i]); continue; }
        for (; j < nm && ms[j].ntags; j++)
            for (k = 0; k < ms[j].ntags; k++) {         /* one branch per tag */
                fputs(j == i + 1 && k == 0 ? "if " : "elseif ", f);
                cond(f, ms[j].tags[k]);
                fputc('\n', f);
                emit(f, label, &ms[j]);
            }
        fputs("else\n", f);
        emit(f, label, &ms[i]);
        fputs("endif\n", f);
    }
    fprintf(f, "%s_End:\n\nmacro %s_Pointers()\n", label, label);
    for (i = 0, nids = 0; i < nm; i++) {
        if (ms[i].ntags) continue;
        fprintf(f, "%s%s_%s", nids % 8 ? ", " : nids ? "\n    dw " : "    dw ", label, ms[i].id);
        nids++;
    }
    fprintf(f, "\nendmacro\n");
    fclose(f);
    return 0;
}
