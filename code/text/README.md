# The text

The game's text is kept here as readable text files, one set per language: this folder
(`code/text/`) for English, `code/text/translations/<language>/` for the translations. The
build turns them into asar source (`tools/textconv`, in `build/text/`), and the language's
`text.asm`, included by `code/main.asm`, puts it where the game reads it.

| File | What it is |
|---|---|
| `dialogue.txt` | All messages: dialogue, signs, menus in boxes, the week 4 credits |
| `descriptions.txt` | The item descriptions of the R button screen (button operation) |
| `dialogue.tbl`, `descriptions.tbl` | The tables of the two fonts: which byte is which character or code |
| `text.asm` | Where the text goes in the ROM, and the size checks |

To change the text, edit the `.txt` files and build as usual (`make`, `make TR=french` …).
Messages can get longer or shorter: the game finds the messages by scanning the text when it
starts, and the descriptions have a pointer table, which is made from the file. The build
stops with an error if a text is too long for its space (see the asserts in `text.asm`) or
uses a character the font does not have.

## Why the text is converted, not assembled directly

Asar 1.91 can map only single ASCII characters to bytes (`'a' = $1A`), so text with é, ñ, …
or Japanese can't be written as asar strings (asar 2.0 can, but it is not released yet). So
the text files are converted by a small tool, like ALttP Redux's text script, into plain
`db` lines that asar assembles. `tools/textconv.c` is built automatically, and
`tools/win32/textconv.exe` is used on Windows.

The text of AST is not compressed: unlike the US ALttP, its message format (the Japanese
game's, with a variable-width font added by the English translation) has no dictionary of
letter groups. One byte is one character, apart from the control codes below and, in
Japanese, the kanji (two bytes: `FD xx`). The tables can still map one text to several bytes
or several characters to one byte, so a compressed format would need only a new table.

## dialogue.txt

```
[011]
Ah, so you've awakened,
{line2}young child from another
{line3}world. You were wrapped in a{waitkey}
{scroll}mysterious light which
```

- `[011]` starts message $011 (hexadecimal, the game's message number, `$1CF0`). The messages
  must all be there, in order: the game numbers them by their place in the text. A message
  ends where the next one starts; the end code is added by the converter.
- Line breaks in the file are ignored; they are only there for reading. The box's lines are
  set by codes: `{line1}` `{line2}` `{line3}` move to that line of the box, `{scroll}` scrolls
  the box up and continues on the last line, `{waitkey}` waits for a button. A box has three
  lines of about 28 characters (the font has variable width).
- `{sp}` is a space at the end of a line of the file, `{sp 6}` six of them (so that editors
  that trim trailing spaces don't lose them). Spaces elsewhere are written as they are.
- `# …` lines are comments.

Control codes (the same in every language; `XX` = a parameter byte in hexadecimal):

| Code | Bytes | What it does |
|---|---|---|
| `{line1}` `{line2}` `{line3}` | F7 F8 F9 | continue on that line of the box |
| `{scroll}` | F6 | scroll the box up a line |
| `{waitkey}` | FA | wait for a button |
| `{speed XX}` | FC XX | text speed (00 = at once) |
| `{choose}` `{choose2}` `{choose3}` | FE 68 / 72 / 71 | let the player choose a line with the ▶ cursor (the three kinds of choice boxes) |
| `{number XX}` | FE 6C XX | a number from the game (prices, the time …) |
| `{position XX}` | FE 6D XX | box position |
| `{sound XX}` | FE 79 XX | play a sound effect |
| `{window XX}` `{color XX}` `{wait XX}` `{speed2 XX}` `{scrollspeed XX}` | FE 6B / 77 / 78 / 7A / 6E XX | `FE` + a command byte of the US ALttP, named after it; not used by the text |
| `{nextpic}` `{item}` `{name}` `{selchange}` `{crash}` `{mark}` `{mark2}` `{clear}` | FE 67 / 69 / 6A / 6F / 70 / 7B / 7C / 7D | the same, without a parameter |
| `{$XX}` | XX | any byte |

Special characters of the font are in the table too: `▶` (the choice cursor), `…`, `↑ ↓ ← →`,
`{hylian1}`–`{hylian3}` (the Hylian letters of the old signs) and `{heart1}`–`{heart7}` (the
pieces of the heart pictures of the heart piece messages).

### Variants

Some messages differ between the week ROMs. Such a message has its usual text under `[number]`
and, after it, the other texts with the ROMs that have them:

```
[0EB]
There's still a long way to go.
…
[0EB w4 mq4]
There's still a long way to go.
{line2}Don't forget to tune in to our
{line3}next broadcast. Heeheehee.
```

`w1`–`w4` are the weeks of the main edition, `mq1`–`mq4` those of Master Quest. A tag with
`+` needs all its parts: `opt_hurricane+w4` is week 4 with the Hurricane spin optional patch
(the optional patches' messages are kept here, not in `code/optional/`). The first tag that
matches the ROM being built wins; otherwise the untagged text is used.

## descriptions.txt

The 33 item descriptions, in the order of their pointer table (`$0D:E02E`). `{nl}` starts a
new line (a description has up to five lines of 28 characters); the menu font has capital
letters only. In Japanese, every description has exactly three lines, each ended by `{nl}`.

## The tables (.tbl)

One entry per line, `HEX=text`: the bytes on the left are written for the text on the right.
`/FB` is the byte that ends every message (none for the Japanese descriptions). A byte can
have several texts: the first one is what the dump writes, the others are accepted too (the
Japanese table accepts `?` for `？`, `(` for `（` …). A text in `{braces}` is a code;
codes written with parameters (`{number 00}`) add the parameter bytes after the table's bytes.

The tables were made from the fonts in the ROMs: the English, Spanish and French dialogue
fonts (bank $3E, with the translations' accented letters), the Japanese dialogue font (kana,
and 254 kanji as `FD xx`), and the menu fonts of the descriptions. Glyphs that no text uses and
that are not characters (button letters, empty tiles) are left out; `{$XX}` reaches them.

## Remaking the text files from ROMs

`tools/gen/textdump.py` reads the text out of week ROMs the way the game does and writes these
files (Python 3; not needed to build). For example, English:

```
python3 tools/gen/textdump.py dialogue code/text/dialogue.tbl code/text/dialogue.txt English \
    w1=rom/bszelda_ast1.smc w2=rom/bszelda_ast2.smc w3=rom/bszelda_ast3.smc w4=rom/bszelda_ast4.smc \
    mq1=rom/bszelda_mq1.smc mq2=rom/bszelda_mq2.smc mq3=rom/bszelda_mq3.smc mq4=rom/bszelda_mq4.smc \
    opt_itemfix_official+w3=build/itemfix_official/week3.sfc opt_itemfix_official+w4=build/itemfix_official/week4.sfc \
    opt_hurricane+w4=build/hurricane/week4.sfc opt_quarter_magic+w3=build/quarter_magic/week3.sfc
python3 tools/gen/textdump.py descriptions code/text/descriptions.tbl code/text/descriptions.txt English w1=… (as above)
```

For a translation, give its tables and the week ROMs patched with the IPS files in its
`release/` folder (they are made for ROMs with a copier header, e.g. `cp rom/bszelda_ast1.smc
w1.smc && build/tools/mkips apply w1.smc code/text/translations/spanish/release/BS_Zelda_AST_S1.ips`).

The files made this way, converted and assembled, give the same ROMs byte for byte: the
English, MQ and translated ROMs and all optional patches are identical to those built before
the text was converted.
