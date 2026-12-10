# Translations

Fan translations of the four week ROMs, one folder per language. The build can make the
single ROM in one of these languages, from source like the English one: the translation's
asar source is assembled onto the week ROMs, then they are merged as usual with the
translation's text.

```
make TR=french              out/BS Zelda AST - Single ROM (SA-1) (French).sfc
make mq TR=french           out/BS Zelda AST MQ - Single ROM (SA-1) (French).sfc
make optional TR=french     out/Optional patches (French)/
make mq-optional TR=french  out/Optional patches (MQ, French)/
```

| `TR=` | Folder | Language | Editions |
|---|---|---|---|
| `japanese` | `japanese/` | Japanese text restored (kanji) | main |
| `japanese-darkshade` | `japanese/` | the same, with Darkshade's Japanese title screen | main |
| `spanish` | `spanish/` | Spanish (v1.03, Dervour Traducciones) | main |
| `french` | `french/` | French (Blyn and team) | main and Master Quest |

## What a translation's folder holds

| File | What it is |
|---|---|
| `dialogue.txt`, `descriptions.txt`, `*.tbl`, `text.asm` | The translation's text as readable text files: all messages, the item descriptions, the tables of its fonts and where the text goes. See `code/text/README.md`. |
| `<language>.asm` | Everything else the translation changes, as asar source: its code (written as instructions), and its data: fonts, graphics, tile maps and tables (as `db`, or `incbin` of the files in `data/`). Assembled onto each week ROM with `-Dweek=<n>` (`-Dmq=1` for Master Quest); `if !target == …` marks what only some week ROMs get (1–4: weeks of the main edition, 5–8: Master Quest). |
| `data/` | The larger data of `<language>.asm`, one file per place, named after its address (and the week ROMs that get it, e.g. `_w1`) |
| `pictures/` (French) | The translation's changes in the upper 2 MiB of each week ROM, where the full-screen pictures are (graphics only): one IPS file per week ROM, `w<n>.ips` / `mq<n>.ips` (Master Quest weeks 1, 2 and 4 change the same bytes as the main edition and use `w<n>.ips`). Applied after `french.asm`. Kept as IPS because the changes are scattered pixels of the pictures, which would otherwise be tens of thousands of tiny `db` blocks. |
| `japanese/title_darkshade.asm`, `japanese/data_title_darkshade/` | Darkshade's title screen, assembled after `japanese.asm` (`TR=japanese-darkshade`) |
| `release/` | The translation as its authors released it: the IPS files and readmes. Not used by the build; the source above was made from them. |

The week ROMs are the same as for the English build (see the main README).

### Checking the source against the IPS files

`python3 tools/gen/verify_translations.py` (from the main folder, after a `make`) takes each
clean week ROM, applies the authors' IPS files from `release/` to one copy, and assembles the
translation's source (its asar files, `pictures/`, and its text converted from the `.txt`
files) onto another, then compares the two whole 4 MiB ROMs. All 20 week ROMs (Japanese,
Japanese with Darkshade's title, Spanish, French main and Master Quest) are identical, byte for
byte (same MD5). The internal checksum in the ROM header is the one the clean week ROMs
already have ($F601, which never matches their data in the Official Version) in both: the
translations' IPS files don't update it, and the single ROM's build sets its own anyway.

### How the source was made

`tools/gen/ips2asm.py` turned each translation's IPS files into `<language>.asm`, `data/` and
`pictures/`, leaving out the bytes of the text (which `tools/gen/textdump.py` had written into
the `.txt` files). Where the code was seen running in an emulator, the changed bytes are written as
instructions with the processor state the game ran them with (`.b`/`.w`); bytes that were
never seen running are data. Branches go to labels `B_<address>`, defined at the top. This was
a one-time conversion: the source is what the build uses and what can be edited.

## Building a translation

`TR=` makes `build/<translation>/`: the week ROMs with the translation's source assembled
(`build/<translation>/rom/`), then the usual steps with the translation's text.
The pictures of the French translation are translated too and take more room, so they also
use bank $22 in weeks 2-4 and bank $3D between the translation's own data (Makefile:
`TR_BANKS_french`).

Each translated build was checked in an emulator: all four weeks start from a save, the text,
menus and the HUD are in the language, and none of the translation's bytes are overwritten by
the merge (apart from the ROM header).

## Optional patches with a translation

`make optional TR=...` leaves out the patches that would change the translation's bytes:

- all translations: New GFX (its menu labels and texts are English), MSU-1 English dub, and the
  patches with English messages (Item fix, Hurricane spin, 1-4 magic meter: their texts are
  in the English `code/text/dialogue.txt`);
- Japanese with Darkshade's title screen: also Alternate title screen;
- French: also the mascots and Redux Link (the French file select code is where they patch),
  Timeless - hidden clock (the item menu's time label), Cancel flute transport (the flute map)
  and Alternate title screen. Master Quest: Alternate title screen and the mascots.

These patches are also off in the translated ROMs themselves, even when `code/main.asm` turns
them on by default (the Makefile passes `-Dopt_<patch>=0` for them with `TR=`).

The IPS files in those folders are made against the translated single ROM, not the English one.

## Not built (files kept for reference)

- `german/` (German v2.00, RedScorpion / Snesfreaks.com): its patches are made for the original
  Japanese week ROMs ("B) Original Roms" in its readme), not the English Official Version the
  merge is built from. On the Official Version they put back parts of older code (the week
  ending, the save routine, the clock), and weeks 2-4 did not find the save in testing.
  Supporting it needs the Japanese original ROMs and the merge adapted to that code.
- `japanese/release/title_conn/` (Conn's Japanese title screen): it writes its own title code
  over code that the current Official Version keeps at $28:86A0 in every week; weeks 2-4 then
  did not find the save in testing. Darkshade's title screen works and is offered instead.
