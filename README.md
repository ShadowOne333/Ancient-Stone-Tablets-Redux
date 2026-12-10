# BS Zelda: Ancient Stone Tablets Redux – Single ROM (SA-1)

BS The Legend of Zelda: Ancient Stone Tablets Redux is a personal project that aims to combine all four weeks of BS Zelda no Densetsu: Kodai no Sekiban in one 8 MiB SA-1 ROM, as well as adding some Quality of Life improvements seen in [A Link to the Past Redux](https://github.com/ShadowOne333/A-Link-to-the-Past-Redux) into it's BS Satellaview-exclusive pseudo-sequel, Ancient Stone Tablets.
The project is built with [Asar](https://github.com/RPGHacker/asar) 1.91 or 2.00 from the original week ROMs. The full ROM is not included: It's compiled from your own four week ROMs when you build.

-------------------

## Index

* [**Building**](#building)

* [**What the build does**](#what-the-build-does)

* [**Source layout**](#source-layout)

* [**Text and translations**](#text-and-translations)

* [**Redux Features**](#redux-features)

* [**Master Quest**](#master-quest)

* [**Optional Patches**](#optional-patches)

* [**AI Disclaimer**](#ai-disclaimer)

* [**Credits**](#credits)

* [**Project Licence**](#license)

-------------------

## Building

You need asar 1.91 or 2.00 (`asar` on the PATH, an `asar`/`asar.exe` next to the Makefile or in `bin/`, or `make ASAR=path/to/asar.exe`), GNU make, and the usual shell tools: `dd`, `cat`, `cp`, `wc`, `find`. On Windows, MSYS2 or Git for Windows' shell provides them. The small helper tools come prebuilt for Windows in `tools/win32`. On other systems they are compiled automatically with `cc`.

1. Put the four week ROMs in `rom/` as `bszelda_ast1.smc` … `bszelda_ast4.smc`. Headered
   (`.smc`) and headerless files both work. To use other names, pass the paths, e.g. `make ROM_W1=rom/week1.sfc ROM_W2=…`. Paths cannot contain spaces.

| Filename | MD5 Checksum |
|---|---|
| `bszelda_ast1.smc` | 839f62fa190e54488498963d2ef79168 |
| `bszelda_ast2.smc` | 99ad9cb2d693283fdcc230fc007b04e4 |
| `bszelda_ast3.smc` | 49e0ae8a0d73075a0a4333760eaa6136 |
| `bszelda_ast4.smc` | 74cc3c3e31261ee1f0e699f6e8cec3ed |
2. `make` builds `out/BS Zelda AST - Single ROM (SA-1).sfc`.
3. `make optional` builds every optional patch as an IPS in `out/Optional patches/` and
   checks that no two of them change the same bytes, except alternatives of one group.
4. `make mq` builds the Master Quest edition from the four MQ week ROMs (`rom/bszelda_mq1.smc` …
   `bszelda_mq4.smc`, or `ROM_MQ1`…`ROM_MQ4`): `out/BS Zelda AST MQ - Single ROM (SA-1).sfc`.
   `make mq-optional` builds its optional patches in `out/Optional patches (MQ)/`.

| Filename | MD5 Checksum |
|---|---|
| `bszelda_mq1.smc` | 463e8f3f84f72f4408c3c355c30cdf49 |
| `bszelda_mq2.smc` | d3dd4f957aad5fe7e307bd55e82c1ac0 |
| `bszelda_mq3.smc` | 5a7e4f9ddec58a3a526f8b1c539f48df |
| `bszelda_mq4.smc` | 100419ecdc41393f05ea19aff2a932c3 |
5. `TR=<translation>` builds any of the above in another language, e.g. `make TR=french`,
   `make mq TR=french`, `make optional TR=spanish` (see [Text and translations](#text-and-translations)).
6. `make clean` removes `build/`.

The files that contain math start with `asar 1.91`. Asar 2.00 accepts that line; asar 1.91
needs it, because without it 1.91 reads `1+2*3` left to right (as 9).

-------------------

## What the build does

```
rom/*.smc ──dd──► build/extracted/week1-4.sfc          the 2 MiB game part of each week ROM
          └─dd──► build/extracted/picture_<name>.bin    the 42 full-screen pictures (64 KiB each)

pictures ──asar code/pictures/picture_code.asm──► picture code adjusted to run from WRAM
         ──tools/picpack──► compressed into free banks + build/<config>/pictures.asm

code/text/*.txt ──tools/textconv──► build/text/dialogue.asm, descriptions.asm   the text as asar source

week<n>.sfc ──asar -Dweek=<n> code/main.asm──► each week image patched (with the text)
             ──cat──► 8 MiB ROM ──asar code/finalize.asm──► checksum
```

Each week is assembled separately onto its own 2 MiB image with the `lorom` mapper. The SA-1 then maps one week image at a time, so every address in the source is the address the game itself uses. `!week` (1–4) selects what differs between the weeks.

**Why the pictures are compressed.** The original ROMs keep the intro, week-ending and ending pictures uncompressed in their upper 2 MiB. Uncompressed they take about 1264 KiB, but only about 1152 KiB of the merged ROM is free. That is the only step that needs a tool besides asar: `tools/picpack.c`, a small LZ compressor and bank packer. The format it writes is described in `tools/picpack.c` and `code/pictures/kernel.asm`.

**Naming of extracted data.**
- `build/extracted/week<n>.sfc` is the first 2 MiB of week n's ROM.
- `build/extracted/picture_<name>.bin` is one picture: two LoROM banks, graphics in the first
  $E000 bytes, then the tile map, palette and display code at $E100–$FFFF.
- The picture names are `Intro01`–`Intro22`, `Ending1`–`Ending8` and
  `Week<n>End1`–`Week<n>End4`. They are listed in `code/pictures/list.asm`, with the week ROM
  and banks each one comes from.

-------------------

## Source layout

| File | What it does |
|---|---|
| `code/main.asm` | Entry point, one pass per week |
| `code/defines.asm` | RAM, BW-RAM and register names |
| `code/header.asm` | SA-1 header: 8 MiB ROM, 128 KiB save RAM |
| `code/boot.asm` | Reset: chooses the week from the save and maps its image |
| `code/bwram/week<n>.asm` | Save RAM moved from $70:xxxx to SA-1 BW-RAM $40:xxxx |
| `code/timeless/` | Timeless patch (Conn & JamesBond007), clock visible and hidden |
| `code/week_end.asm` | Weeks 1–3: when a week may end; start of the next week |
| `code/week4.asm` | Week 4 ends about 10 s after Ganon is defeated |
| `code/timed_events.asm` | Key timed events available from the start of the week |
| `code/weather.asm` | Weather waits while someone follows Link (or Zelda walks with him) |
| `code/erase.asm` | Erasing the save in weeks 2–4 restarts into week 1 |
| `code/restart.asm` | Console restart into the chosen week (week end, erase) |
| `code/pictures/` | Picture loader (kernel), picture code changes, hooks |
| `code/optional/` | The optional patches, one file each (the English dub: `msu_dub.asm` by hand, `msu_dub_game.asm` converted from its IPS files) |
| `code/mq/` | Master Quest edition: save RAM redirection and its optional patches |
| `code/optional/<patch>/` | Graphics and other large data of each optional patch (`code/mq/optional/mq_<patch>/` for the MQ ones); `new_gfx/` also has the list of code addresses per week |
| `code/text/` | The English text as readable text files: all messages (`dialogue.txt`), the item descriptions (`descriptions.txt`), the fonts' tables and where the text goes (`text.asm`). The format is in `code/text/README.md`. |
| `code/text/translations/` | Fan translations of the week ROMs, one folder per language: the text (as in `code/text/`), the rest as asar source, and the authors' release files (`code/text/translations/README.md`) |
| `CHANGES.md` | What differs from the original game, and version history |
| `tools/` | `picpack.c` (picture compression into free banks, or parts of banks: `3D:9100-FF00`), `mkips.c` (IPS make/apply/check), `textconv.c` (text files to asar source), `msudub.c` (English dub MSU-1 files) |
| `tools/gen/` | Python scripts (not needed to build): New GFX's `find_sites.py`, `hud_tiles.py`, `menu_glyphs.py`, `select_glyph.py`, `sanctuary_light.py`, `lz2.py` (the game's graphics compression); `textdump.py` (the text files, read from week ROMs); `ips2asm.py` and `w65816.py` (the translations' asar source, made from their IPS files); `verify_translations.py` (checks that the translations' source gives the same week ROMs as their IPS files) |

-------------------

## Text and translations

The text (all messages and the item descriptions) is built from readable text files:
`code/text/` for English, `code/text/translations/<language>/` for a translation. Edit them and
build to change the text; messages can get longer or shorter. The format is in
`code/text/README.md`. The messages of the optional patches with text (Item fix, Hurricane
spin, 1/4 magic meter) are there too, tagged with the patch (e.g. `[0BE ... opt_itemfix_official+w3]`),
and are used when that patch is on.

`code/text/translations/` holds fan translations of the week ROMs. `TR=` builds the single ROM
in that language: the translation's asar source is assembled onto the week ROMs first, then
they are merged as usual with its text, so the same four (or MQ) week ROMs are used.

| `TR=` | Language | Outputs |
|---|---|---|
| `japanese` | Japanese text restored (kanji) | `make TR=japanese` |
| `japanese-darkshade` | Japanese, with Darkshade's Japanese title screen | `make TR=japanese-darkshade` |
| `spanish` | Spanish (Dervour Traducciones) | `make TR=spanish` |
| `french` | French (Blyn and team), main and Master Quest | `make TR=french`, `make mq TR=french` |

The outputs are named after the language, e.g. `out/BS Zelda AST - Single ROM (SA-1) (French).sfc`
and `out/Optional patches (French)/`. The patches that would overwrite a translation's text or
code (New GFX, the English dub, the patches with English messages, and for French a few more)
are left out of its folder, and are off in its ROMs even when `code/main.asm` turns them on;
`code/text/translations/README.md` lists them, and why the German translation and Conn's
Japanese title screen are kept but not built. `python3 tools/gen/verify_translations.py`
checks that each translation's source gives exactly the week ROMs its authors' IPS files give.

-------------------

## Redux Features

Some of the Redux features from [A Link to the Past Redux](https://github.com/ShadowOne333/A-Link-to-the-Past-Redux) have been ported over to Ancient Stone Tablets Redux, to keep both games consistent with each other.

These have been added as optional patches in the `main.asm` file, so you can toggle each one on or off depending on user preference.

-------------------

## Master Quest

The MQ week ROMs already contain the following optional patches baked-in:
* Timeless (hidden clock)
* Link-Malon
* Stronger Bosses
* Maple
* Green Aginah
* Item fix
* Pot smashing (sword level 2+)
* 1/4 magic
* Hurricane
* Cancel flute
* Grab items
* Lamp burns enemies

`make mq` assembles the same merge code onto them with `-Dmq=1`. The differences are:
- Timeless isn't applied again; only its clock routine is written, because the week-end check hooks into it.
- `code/mq/bwram/` holds the save RAM redirection for the MQ ROMs, which have a few more save RAM accesses.
- The header title is `BS ZELDA AST MQ 4IN1`.

The patches the MQ ROMs already contain are not offered again. Its optional patches are Original timed events, Alternate title screen, Remove sublines, MSU-1 SPC replacement, Mascot - Impa / Saria / Terra / Terra 2, Redux Link, New GFX, Sanctuary exit door and Move blocks indefinitely. The mascot patches also put back everything of Malon's that the new mascot does not change. Their sources are in `code/mq/optional/`.

-------------------

## Optional patches

Each optional patch is a define (`-Dopt_<name>=1`) inside `main.asm` and ships as an IPS made against the main ROM. They can be combined in any order, except that you should use only one patch from each group: pot smashing, mascot, MSU-1 (SPC replacement or English dub), clock (Timeless - hidden clock or New GFX). Redux Link goes on top of a mascot patch, applied after it. The English dub and Item fix share one week 4 message (see below).

| IPS | define | Original patch |
|---|---|---|
| Original timed events | `opt_original_events` | – |
| Timeless - hidden clock | `opt_hidden_clock` | Con (Conn) & JamesBond007 |
| Item fix | `opt_itemfix_official` | Con, Duke Serkol |
| Pot smashing - all swords / sword level 2+ | `opt_pots_all`, `opt_pots_l2` | Con |
| Mascot - Impa / Malon / Saria | `opt_mascot_impa`, `_malon`, `_saria` | Con/Tre |
| Mascot - Terra / Terra 2 | `opt_mascot_terra`, `_terra2` | ast_link_terra(2).ips, author not listed |
| 1-4 magic meter (weeks 2–4) | `opt_quarter_magic` | Con |
| Hurricane spin (week 4) | `opt_hurricane` | Con |
| Grab items with sword | `opt_grab_items` | Con |
| Cancel flute transport | `opt_cancel_flute` | Con |
| Stronger bosses | `opt_stronger_bosses` | Con |
| Maple as Witch assistant | `opt_maple` | Con |
| Green Aginah | `opt_green_aginah` | Con |
| Lamp burns enemies | `opt_lamp_burns` | Con |
| Alternate title screen | `opt_alt_title` | DarkShade (Title Screen Upgrade patch) |
| Redux Link | `opt_redux_link` | ShadowOne333 (ALttP Redux colours) |
| Remove sublines | `opt_remove_sublines` | switches off Con's Sublines patch, as his English dub MSU-1 patch does |
| MSU-1 SPC replacement | `opt_msu_spc` | Con |
| MSU-1 English dub (main ROM only) | `opt_msu_dub` | Con; voice acting by Kira, Daniel, Onay, Erock, Smash, Collin; SFX Wolff (FirebrandX) |
| New GFX | `opt_new_gfx` | ALttP Redux (ShadowOne333): New GFX (24 Items Menu by Euclid and Conn), L/R item switch by rainponcho |
| Sanctuary exit door (week 4) | `opt_sanctuary_door` | ALttP Redux (ShadowOne333) |
| Move blocks indefinitely | `opt_move_blocks` | Conn (in ALttP Redux) |
| Remove low health beep | `opt_remove_low_health_beep` | ALttP Redux (ShadowOne333) |

**New GFX.** Gives individual slots to every item, including one per each bottle. Some more additional features have been added to this when compared to Redux to accommodate some of the new Ancient Stone Tablets quirks:
* Item menu with 3 rows of 6 items, the four bottles as items of their own (no bottle submenu), TIME and SCORE in a box of their own and a smaller DO box
* New GFX keeps the original design of AST's inventory menu, to avoid issues with the Today's Goals and Description submenus (originally opened with the R button), but keeps the individual item slots for all items, including bottles
* During play, the L and R buttons change the Y item; Select opens the item descriptions, and Today's Goals in the item menu (R and L did); the descriptions' button picture and text show Select in place of R (Start and Select centred in the selection ring)
* The HUD is laid out like Redux's: hearts top left with Redux's magic meter under them (green; blue with the 1/2 upgrade (similar to Redux's 1/2); purple with 1/4), rupees, the clock, the Y item's box top right, and bombs, arrows and keys under the rupees
* Master Quest ROM has no clock, on the HUD or in the menu.
* A normal build with both `opt_hidden_clock` and `opt_new_gfx` has no clock on the HUD but keeps the time in the menu's TIME / SCORE box (as IPS files the two are alternatives, because they change the same bytes).
* The menu code is at other addresses in weeks 1–2, weeks 3–4 and the Master Quest ROMs: `code/optional/new_gfx/sites.asm` lists them, made by `tools/gen/find_sites.py`. Its data: `hud_tiles.lz2` (the HUD tile sheet with Redux's magic bar and item box frame, `tools/gen/hud_tiles.py`), `menu_glyphs.bin` (the TIME / SCORE glyphs with a black background, `tools/gen/menu_glyphs.py`) and `select_glyph.bin` (the descriptions' Select button name, `tools/gen/select_glyph.py`).

**Sanctuary exit door.** Adds the unused Sanctuary exit door (door $0A) as Redux does. AST draws other graphics with the tiles of that door's red mat and daylight, so the mat uses the Sanctuary carpet, and the doorway's glow, the mat's border and the step (as Redux shows them, `sanctuary_door/light.bin` made by `tools/gen/sanctuary_light.py`) are put into VRAM over the door's own tiles, which the Sanctuary shows only in this door, by DMA once each time the game loads the room's graphics.

**Original timed events.** The main ROM from this project makes certain key events available at all times, instead of them appearing only on specific timeframes. This was made in case people want to play with the timer and the sublines hidden.
This patch reverts that, and makes ALL events timed as they were in the original.

**Item Fix.** Add back several items that went unused from the original AST ROMs:
- Keep the Shovel after "purchasing" it in Week 4 (W4 now sells it instead of renting it)
- Magic Cape can be obtained in Week 4 in a cave at Death Mountain. This cave can only be accessed from the tree stump of the Lumberjack brothers, talk to them first: [Location image](https://web.archive.org/web/20260921193247im_/https://bszelda.zeldalegends.net/sekibanpics/ast_mq.png)
- Book of Mudora can be found both in Week 3 and Week 4 in a bombable cave just south of Link's House (needed to enter Dungeon 8). In case the Book is missed in Week 3, it can be obtained in Week 4 at the same place: [Location Image](https://web.archive.org/web/20260921193247im_/https://bszelda.zeldalegends.net/sekibanwalkthrough/BS_Zelda_AST_Piece_of_Heart_22.png)
- Mighty Boomerang can be found in Week 4 inside a chest in Level 7 B2 (Graveyard): [Location Image](https://cdn.wikimg.net/en/zeldawiki/images/1/1b/AST_Level_7_Exterior.png)

**1/4 Magic Meter.** Activate the unused second Magic Meter upgrade by rescuing the Priest in Week 3 at Lake Hylia and bringing him back to Hyrule Castle.

**Pot smashing.** The Sword can now break pots. There's two variants to this: *pots_all** makes ALL sword levels break pots (Even the starting sword), while *pots_l2* is the original optional patch, where only the Level 2 Sword and above can break pots. **NOTE:** There are some parts of the game that require you to dash into pots to be able to make it across a gap. For this instances, try hitting the corner of the pot while dashing if you have this hack enabled, otherwise, try bombing Link across the gap.

**Mascot patches.** Each graphics block is one file taken whole from a ROM with the patch applied: in-game sprites (boy 0x80000–0x87000, girl 0xC0000–0xC7000), file select (0x121160–0x121260) and game over (0x131160–0x131260), boy first. The boy is Link in every mascot patch, so `code/optional/mascot_link/boy.chr` serves all of them. Palettes and code stay as asm.

**Redux Link.** Change Link’s hair and hat to closely match his original artwork (similar to ALttP Redux's default) when using any of the mascot patches. This specifically modifies Link's colours and sprites from the original Mascot optional (yellow hair) patch to match that of ALttP Redux (blonde hair): his in-game sprites, file select and game over sprites, his palettes in game and his colours on the file select.
It goes on top of one Mascot patch (main ROM: apply one of them first; the MQ ROMs have Malon already), and works with any of them, because it leaves the girl and the file select code to the mascot patch.

**Hurricane Spin.** Perform the Hurricane Spin technique once you obtain the Master Sword by pressing and holding down the B button during a spin attack. But keep an eye on your magic meter!

**Grab items with sword.** Grab any dropped item with the sword instead of having to walk up to it.

**Cancel flute transport.** On the flute warp select map, after calling the bird, it will transport you with Y, X and A but you can cancel with B (and return to the place from which you called the bird) 

**Stronger bosses.** Make all end bosses harder by increasing their increased life enegy.

**Maple as Witch assistant.** Transform the witch's assistant into Maple, as seen in ALttP GBA version.

**Green Aginah.** Transform Aginah into his real green clothes as seen in ALttP. Gives Aginah also the green robe in cutscreens.

**Lamp burns enemies.**  Burn enemies with the Lamp (same attack class as the Firerod).

**Alternate title screen.** Clean up the title screen and show a tablet so the game's title screen looks more unique in comparison to ALttP. This one is not as animated, the Master Sword won't appear.

**Remove sublines.** Removes the subtitles of the broadcast's spoken lines. The week endings stay: the slides with the ending story, then the next week. (v1.4 left the week on its last screen; v1.5 went on to the next week but skipped the slides.)

**Remove low health beep.** Removes beep that plays when the Mascot's health is low.

**MSU-1 SPC replacement.** It plays the game's music from MSU-1 PCM files; without them the game plays exactly as before. Music number n is track n in every week, so one week's PCM set serves all four weeks.

The simplest setup is to name your patched ROM `bszelda_ast1.sfc`. Then put the week 1 set (`bszelda_ast1.msu` and `bszelda_ast1-1.pcm` … `-34.pcm`) next to it. Any other ROM name works if the `.msu` and `.pcm` files are renamed to match it.

It was checked in snes9x: the single ROM asks for the same tracks at the same moments as the original week 1 patch. It has not been tested on an FXPak/SD2SNES, which would have to run SA-1 and MSU-1 together.

**MSU-1 English dub.** The broadcast with voice acting: every week starts with a video, and
the title, name select and the whole broadcast play from MSU-1 audio. The subtitles are off,
and so are the ending slides (the voice acting tells that part). It needs the MSU-1 files from Con's patch (his readme links them; there are two sets, "original spc" and "full orchestrated"). Without an MSU-1 the normal picture intro plays, but the rest of the game stays silent, so use it only with the files.

- The broadcast audio starts at :06 and plays to its end, then stops; it does not loop. With Timeless the clock can hold at :55 for longer than the audio lasts.
- At the end of weeks 1–3 the game screen stays (dimmed) until the audio has finished, then the next week starts with its own video. Any button skips the wait.
- The single ROM uses one set of files for all four weeks. Put Con's files for the four weeks in one folder (`bszelda_ast1.msu` … `bszelda_ast4.msu`, `bszelda_ast1-1.pcm` … `bszelda_ast4-5.pcm`; for week 4's bad end pick `-5.pcm` or `-5a.pcm` renamed, as his readme says), patch the ROM, and run:

	msudub <folder> "<patched ROM>.sfc"

  (on Windows `Tools\msudub.exe` from the ROM release, or `tools\win32\msudub.exe` in the source; elsewhere `make msudub` builds `build/tools/msudub`).
  It writes `<ROM>.msu` next to the ROM, the four videos after a table of their offsets, and copies the audio as `<ROM>-<n>.pcm`: week 1 tracks 1–4, week 2 11–14, week 3 21–24, week 4 31–35. `msudub --move` renames the PCM files instead of copying them (no extra disk space; they are then gone from the folder).
- In week 4 the dub's credits reuse three item messages. Item fix changes one of them (the boomerang). If you use both, apply the dub first and Item fix after it: the boomerang message is then right and one credits page shows it instead of a voice actor.
- Con's patch put the video player over the first intro picture; it is in bank $3F here. His week 2 change to the boss music request is left out (the music is already kept silent by his music hook), so Stronger bosses still works with it.
- Checked in snes9x with test files: videos and tracks of all four weeks, week switching, the week 4 ending. Not tested with the real files or on hardware.

The third-party patches were converted from their IPS files: code is listed as instructions,
with the code it replaces in comments, and data as `db` lines or files in a folder named
after the patch, next to its `.asm`. Credits are as
listed on the BS Zelda homepage (bszelda.zeldalegends.net, Ancient Stone Tablets files page);
the Terra mascot patches are not listed there.

To build the ROM with patches already applied, pass the defines to every asar pass, e.g.
`make clean` then
`make ASARFLAGS="--no-title-check -Dopt_grab_items=1 -Dopt_lamp_burns=1"`. This gives exactly
the ROM you get by applying those IPS files to the main ROM, apart from the header checksum.

-------------------

## AI Disclaimer

> Ancient Stone Tablets 4in1 was developed with the assistance of AI tools, specifically, Claude. Claude helped with debugging the original ROMs' assembly code, ASM code optimization, writing data tables and troubleshooting tool output. I wrote, reviewed and analyzed the final code and data, drawing on my own experience from previous romhacking projects, and I made the design decisions, tested the ROM, and approved all changes that appear in this project.
>
> AI-generated output can contain errors or misunderstood data, so changes were checked manually and tested in-game to 100% completion.
>
> This project is a fan-made modification and is not affiliated with, endorsed by, or sponsored by Nintendo. Playing it requires a legally obtained copy of the original ROM, which is not included here.

-------------------

## Credits

* **Original BS Zelda Ancient Stone Tablets patched ROMs creators and contributors:**
Roto, Dreamer_Nom, Euclid, Duke Serkol, Con, Vehiek, SmashManiac, Litude, Mottzilla, DaMarsMan, Real Hotdog, eddzzz, d4s, MadHatter, RedScorpion, blyn, Dervour Traducciones, DarkShade, JamesBond007, MoN, Beerad, Okibi. 
* **ShadowOne333**:
[A Link to the Past Redux](https://github.com/ShadowOne333/A-Link-to-the-Past-Redux) project, from which several improvements and modifications were used as a base for AST Redux.

-------------------

## License

Ancient Stone Tablets Redux is a project licensed under the terms of the GPLv3, which means that you are given legal permission to copy, distribute and/or modify this project, as long as:

1. The source for the available modified project is shared and also available to the public without exception.
2. The modified project subjects itself different naming convention, to differentiate it from the main and licensed Ancient Stone Tablets Redux project.

You can find a copy of the license in the LICENSE file.
