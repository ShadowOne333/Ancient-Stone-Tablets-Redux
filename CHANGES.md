# BS Zelda: Ancient Stone Tablets – Single ROM: change log

## Timed events changed from the original (reverted by "Original timed events.ips")

Apply "Original timed events.ips" to the main ROM to put every entry below back to its original minute. Nothing else in the ROM changes (since v1.1 the week 4 ending after Ganon stays).

| Week | Event | Original | Now | How |
|---|---|---|---|---|
| 1 | Zelda rescue (Octoroks south of the Eastern Palace) | :43 | :06 | event table bit 9 |
| 1 | Waterfall of Wishing heart piece | :34 | :06 | event table bit 10 |
| 1 | Mole | :44 | :06 | event table bit 13 |
| 1 | Pot-smashing minigame (thief under the Eastern Palace island) | :45 | :06 | clock check 05:82D0 |
| 2 | Mushroom | :13 | :06 | event table bit 10 |
| 2 | Bottle Man (Kakariko carpet) | :28 | :06 | event table bit 14 + sprite clock checks in bank 1F |
| 2 | Bomb-throwing minigame (Lost Woods) | :45 | :06 | clock check in bank 1F |
| 2 | Mole | :47 | :06 | event table bit 13 |
| 3 | Priest in the river | :24 | :06 | clock checks 05:FC5C, 05:FDDF |
| 3 | Archery minigame | :45 | :06 | clock check in bank 1F |
| 3 | Mole | :44 | :06 | event table bit 13 |
| 4 | Mole | :34 | :06 | event table bit 13 |
| 4 | Slot machine minigame | :35 | :06 | clock check in bank 1F |
| 4 | Zelda's telepathic call (Silver Arrows) | :48 | once all 8 tablets are collected | 05:F8E4, 05:F944, 09:A2A5, 20:8038, 20:8662 → helper at 00:F09C |

Unchanged on purpose: Golden Bee (:15, leaves at :20), unlimited bombs/arrows/magic, fairies, rupee drops, shop and Zora sales, Fortune Teller, Bombos/Ether, weather, 20-heart period, invincibility, boomerang sparkles, gold potion.

## Structural changes (always on)

- 4 week ROMs combined into one 8MB SA-1 ROM. Week switching with one save file.
- Timeless patch (clock visible) built in: the clock holds at :55 until the week's requirements are met.
- Weather (weeks 1 and 2) waits while someone follows Link (Zelda after her rescue in week 1, or any other follower) and comes once they have been delivered, if its time has not passed, with the weather the clock says (code/weather.asm). With Zelda's rescue moved to the start of week 1, she could be following Link when the weather changes, which broke the screen.
- Erasing the save in weeks 2–4 restarts into week 1 at the title screen, so a new file starts at the beginning of week 1 (code/erase.asm). Before, the new file started in the week that was running.
- A week ends at :56 only with: both tablets, +4 hearts this week (2 containers and 8 pieces), bomb and arrow capacity at this week's thief level (week 1: 2, week 2: 4, week 3: 6), and:
  - Week 1: sword, Small Shield, 1 bottle
  - Week 2: Tempered Sword, Large Shield, Blue Mail, 1/2 magic, 2 bottles
  - Week 3: L-3 sword, Red Mail, 3 bottles
- Override: hold L + R at :55 (tablets still required) to end the week anyway. (L + R + Select also works.)
- Weeks 1–3 play their original ending pictures, then switch to the next week.
- All full-screen pictures (intro, week endings, week 4 ending) are stored compressed in otherwise empty ROM banks and unpacked into RAM when shown (about 0.25 s per picture). Save RAM is 128K: the save itself plus room to back up RAM during the week 4 ending.

## Optional patches

Separate IPS files for the main ROM (make optional), none of them included by default. Apply any combination, in any order. Within a "pick one" group, use only one patch.

| Patch | Weeks | Notes |
|---|---|---|
| Original timed events | 1–4 | Puts the timed events in the table above back to their original minutes |
| Timeless - hidden clock | 1–4 | Hides the clock (the week rules still apply) |
| Item fix | 3–4 | Keeps items through week 4; shovel can be bought in any week's shop. (The Master Quest ROMs already have their own item fix.) |
| Pot smashing - all swords / sword level 2+ | 1–4 | Pick one |
| Mascot - Impa / Malon / Saria / Terra / Terra 2 | 1–4 | Pick one. Link replaces the boy mascot; the name is the girl mascot's replacement |
| 1-4 magic meter | 2–4 | |
| Hurricane spin | 4 | |
| Grab items with sword | 1–4 | |
| Cancel flute transport | 1–4 | |
| Stronger bosses | 1–4 | Bosses take twice as many hits |
| Maple as Witch assistant | 1–4 | |
| Green Aginah | 1–4 | Also recolours him in the intro and week-ending pictures |
| Lamp burns enemies | 1–4 | |
| Alternate title screen | 1–4 | |
| Remove sublines | 1–4 | Turns off the subtitles of the broadcast's spoken lines |
| MSU-1 SPC replacement | 1–4 | Music from MSU-1 PCM files; see README |
| New GFX | 1–4 | Menu with 18 item slots (four bottles), Redux-style HUD, L/R item switch, Select for descriptions / Today's Goals. Not with "Timeless - hidden clock" as IPS files (pick one); built together from source, the HUD has no clock and the menu keeps the time |
| Sanctuary exit door | 4 | |
| Move blocks indefinitely | 1–4 | |

Checked: no two patches change the same byte except within a "pick one" group; applying one of each group plus all the others, plus "Original timed events", one after another gives exactly the same ROM as building them all in together; the ROM with every compatible patch applied boots and plays in all four weeks. The ROM header checksum is left as in the base ROM.

## Versions

- v1.11: The text is source: all messages and the item descriptions are readable text files (`code/text/` for English, `code/text/translations/<language>/` for each translation), turned into asar source by `tools/textconv` at build time (format: `code/text/README.md`; AST's text has no dictionary compression, one byte per character). Messages can change length; the game's scan of the messages and the descriptions' pointers follow. The Japanese text is written in kana and kanji (its fonts' tables were made from the game's own rendering). The English messages of Item fix, Hurricane spin and 1-4 magic meter are tagged texts in `code/text/dialogue.txt` now, and New GFX's Select description is a readable string. The translations are built from source: their text files and asar source for the rest (their code as instructions, fonts and graphics as data, the French pictures' changes as one IPS file per week ROM), made from the authors' IPS files, which are kept in each `release/` folder; `tools/gen/verify_translations.py` checks that the source gives the same week ROMs as those IPS files (all 20 identical). With `TR=`, the patches that don't fit a translation are off in its ROMs too, whatever `code/main.asm` turns on. The English ROMs are unchanged.
- v1.10: Translations: `code/text/translations/` holds the Japanese (kanji restoration, with Darkshade's and Conn's title screens), Spanish, French (main and Master Quest) and German fan translations, one folder each. `make TR=japanese|japanese-darkshade|spanish|french` builds the single ROM in that language (and `make mq TR=french`, `make optional TR=...`). German and Conn's title screen are kept but not built (see its README). picpack takes part-free banks (`bank:start-end`). The Makefile deletes a target whose recipe failed (an unpatched copy no longer counts as built). The English ROMs are unchanged.
- v1.9.8: Sanctuary exit door: no more flicker in the iris fade-in when entering the Sanctuary. The door's tiles were written into VRAM by the CPU every frame, which made NMI run too long; now they are put in by DMA, once each time the game loads the room's graphics.
- v1.9.7: Sanctuary exit door: the mat's border squares and the step below the doorway now match Redux too.
- v1.9.6: Sanctuary exit door: the doorway's glow now matches Redux (red to pink, no ray pattern). New GFX without a clock (hidden clock, or the Master Quest ROM): bombs, arrows and keys sit right of the rupees on the HUD, one column apart.
- v1.9.5: New GFX built together with the hidden clock: the clock stays hidden in play, but the menu keeps the time in its TIME / SCORE box. Sanctuary exit door: the daylight in the doorway is back (ALttP's light, recoloured to the Sanctuary's greys).
- v1.9.4: Weather after a wait: the weather now matches the clock (e.g. Zelda delivered at :23 in week 1 gives rain, not fog). The waiting event stood for every weather step that came meanwhile but moved the weather only one step. New GFX: on the description screen "Start" and "Select" sit in the middle of the selection ring.
- v1.9.3: Weather fix: the follower check read ALttP's address ($7EF3CC); AST keeps its save data 2 bytes on, so it is $7EF3CE (v1.7/v1.8's check never saw Zelda or any follower). New GFX: the item descriptions' button picture shows Select instead of R, and its text says "SELECT BUTTON:".
- v1.9.2: New GFX layout fixes: the item box opens on the right (the cursor ring no longer cuts its edge), the TIME / SCORE and DO boxes reach column 20, solid corners where boxes meet, menu TIME one column left, Y and A one row lower, HUD rupees one column right.
- v1.9: three new optional patches for both editions, from ALttP Redux: New GFX (redone for AST's menus, following the project's mockup), Sanctuary exit door, Move blocks indefinitely. (Redux's dashing through screen transitions is already AST's.) New GFX can be built in together with the hidden clock (no clock then). Checks of the original code no longer compare 4 bytes at once where the value has the top bit set (another asar version read them differently).
- v1.8: Weather also waits while Zelda walks with Link after her rescue (in AST she is a sprite, not a follower, so v1.7 missed her; fog and rain broke the screen). Erasing the save in weeks 2–4 now restarts into week 1, so the new file starts at the beginning of week 1. The console-restart code is shared (code/restart.asm).
- v1.7: Golden Bee back to the original: it comes at :15 and leaves at :20 (it no longer stays with Link for the rest of the week). Weather waits while someone follows Link (week 1: a weather change while Zelda followed broke the screen).
- v1.6: Remove sublines keeps the week endings (the ending slides, then the next week); it only removes the subtitles. New optional patch for both editions: Redux Link (ShadowOne333), on top of a mascot patch. Its game over sprite is placed at 0x131160 (it was 2 bytes off). The mascot patches' graphics are now one file per block, taken whole from a patched ROM; the IPS files are unchanged. Source reorganised: each patch's data is in a folder next to its `.asm` (bin/ is gone), and the Makefile finds an asar next to it.
- v1.5: new optional patch for the main ROM: MSU-1 English dub (Con's patch with its video player moved to bank $3F, one MSU-1 file set for all four weeks via the new `msudub` tool, and each week's video when the week starts). Fix: with Remove sublines (both editions) the week no longer advanced after :56; it now saves and moves on as usual, without the ending slides.
- v1.4: new optional patches for both editions: Remove sublines, and MSU-1 SPC replacement (Con's patch, with its code moved out of the picture area). Item fix is now only the official-dungeons version; the Master Quest one was dropped, because the MQ ROMs already contain it. The picture kernel now records which picture it shows and calls a hook after unpacking it, so the MSU-1 patch changes the pictures' music calls without touching the compressed pictures.
- v1.3: Master Quest edition (`make mq`, `make mq-optional`), built from the four MQ week ROMs. Same merge, week-end rules and timed events as the main ROM.
- v1.2: fixed a softlock on a new game: the old man's text never appeared and the player could not move (also in v1.0). The intro pictures are unpacked into WRAM bank $7F and overwrote data the game keeps there, the clock among it. Bank $7F is now saved before the intro and restored after it. Also fixed: in week 1, after a reset the saved game did not continue and a new game started instead (one save RAM read in bank $38 still pointed at the old SRAM address). Optional patches: code that was listed as `db` bytes is now instructions, colours are `dw`, repeated NOPs are `nop #n`.
- v1.1: the whole build is asar source (Makefile, code/*.asm), every IPS that goes into the ROM converted to asm. Same ROM as v1.0 except two branch offsets in the boot code (wrong in v1.0, no effect in normal play). "Original timed events" no longer removes the week 4 ending after Ganon. Optional patches otherwise identical to v1.0.
- v1.0: same ROM as v0.8; complete set of optional patches.
- v0.8: week 4 ends about 10 seconds after Ganon is defeated (ending plays, then the game continues); optional patches as separate IPS files.
- v0.7: Golden Bee back at :15 (still never leaves); bomb/arrow check uses the game's own per-week upgrade levels.
- v0.6: fixed marks between words in week 3 text (picture data had overwritten font space); pictures repacked into empty banks only; override is now L + R.
- v0.5: sword/shield/mail/bottle/magic requirements; `original_timed_events.ips` revert patch.
- v0.4: key timed events available from :06.
- v0.3: weeks 1–3 ending pictures restored.
- v0.2: week requires hearts and bomb/arrow upgrades; L+R+Select override.
- v0.1: combined ROM, week switch at :56 with tablets.
