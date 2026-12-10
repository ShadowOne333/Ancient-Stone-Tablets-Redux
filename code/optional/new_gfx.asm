; New GFX (all weeks, both editions)
;
; Based on ALttP Redux's New GFX (ShadowOne333; 24 Items Menu by Euclid and Conn, L/R item
; switching by rainponcho), redone for AST's own menus:
;
;   - Item menu: 3 rows of 6 items. The four bottles are items of their own (slots 15-18),
;     so the bottle submenu is gone. TIME and SCORE get a box of their own under the items,
;     the DO box keeps only its icons (as in the project's mockup).
;   - HUD laid out like Redux's, with Redux's magic bar (see the HUD section below).
;   - L and R change the Y item during play (next / previous item, bottles one by one).
;   - Select opens what R opened: the item descriptions during play, Today's Goals in the item
;     menu (and goes back from them).
;
; AST keeps the selected bottle in $7EF34E (1-4) and the menu slot in $0202 (1-15, bottle =
; 15). During play $0202 stays 1-15 as the game expects; only while the item menu is open it
; holds 15-18 for the bottles: opening the menu turns 15 into 14 + bottle, closing it turns
; it back.
;
; The menu code is in bank $0A, at other addresses in weeks 1-2 than in weeks 3-4 (and the
; Master Quest ROMs again): new_gfx/sites.asm lists them (tools/gen/find_sites.py). The new
; code is in bank $3E.

if !opt_new_gfx

incsrc "new_gfx/sites.asm"

; No clock on the HUD: the Master Quest ROM, or with "Timeless - hidden clock" built in
; together. No clock in the menu: the Master Quest ROM only (with the hidden clock the time
; stays in the menu's TIME / SCORE box, which would look empty without it)
!NG_NOCLOCK = 0
if !mq || !opt_hidden_clock
    !NG_NOCLOCK = 1
endif
!NG_NOCLOCK_MENU = 0
if !mq
    !NG_NOCLOCK_MENU = 1
endif

!NG_BOTTLE = $7EF34E                ; selected bottle, 1-4 (0: none)
!NG_SLOTS = 18

;===========================================================================================
; Item menu: positions (tilemap buffer $1000, 32 x 32), 3 rows of 6 items
;===========================================================================================
!NG_ROW1 = $11C0+(3*2)              ; row 7, column 3
!NG_ROW2 = $1280+(3*2)              ; row 10
!NG_ROW3 = $1340+(3*2)              ; row 13
!NG_STEP = 6                        ; 3 columns apart

macro ng_item_pos(n, pos)
    assert read1(!NG_DRAW_ITEM_<n>) == $A9, "item <n> drawing moved"
    org !NG_DRAW_ITEM_<n>+1
        dw <pos>
endmacro

%ng_item_pos(1,  !NG_ROW1+0*!NG_STEP)
%ng_item_pos(2,  !NG_ROW1+1*!NG_STEP)
%ng_item_pos(3,  !NG_ROW1+2*!NG_STEP)
%ng_item_pos(4,  !NG_ROW1+3*!NG_STEP)
%ng_item_pos(5,  !NG_ROW1+4*!NG_STEP)
%ng_item_pos(6,  !NG_ROW1+5*!NG_STEP)
%ng_item_pos(7,  !NG_ROW2+0*!NG_STEP)
%ng_item_pos(8,  !NG_ROW2+1*!NG_STEP)
%ng_item_pos(9,  !NG_ROW2+2*!NG_STEP)
%ng_item_pos(10, !NG_ROW2+3*!NG_STEP)
%ng_item_pos(11, !NG_ROW2+4*!NG_STEP)
%ng_item_pos(12, !NG_ROW2+5*!NG_STEP)
%ng_item_pos(13, !NG_ROW3+0*!NG_STEP)
%ng_item_pos(14, !NG_ROW3+1*!NG_STEP)

; the bottle (was one slot showing the selected bottle): all four
!NG_BOTTLE_ICONS #= read2(!NG_DRAW_BOTTLE+$1E)
assert read1(!NG_DRAW_BOTTLE+$1D) == $A9 && read1(!NG_DRAW_BOTTLE+$22) == $20, "bottle drawing moved"
org !NG_DRAW_BOTTLE
    jsl NG_DrawBottles
    jmp.w !NG_DRAW_BOTTLE+$25

; the item box one column wider, open on the right: its inside goes on to column 20, against
; the boxes on the right (their left edges close it); the Y on its left edge, rows 7-8 (not
; in the copy kept for Today's Goals, $7ECxxx, which has its own items)
assert read2(!NG_ITEM_FRAME+$1C) == $1426 && read2(!NG_ITEM_FRAME+$26) == $1166, "item box frame moved"
org !NG_ITEM_FRAME+$1C : dw $1428
org !NG_ITEM_FRAME+$26 : dw $1168
assert read2(!NG_ITEM_FRAME+$42) == $11A6 && read2(!NG_ITEM_FRAME+$45) == $CB26, "item box frame moved"
org !NG_ITEM_FRAME+$42 : dw $11A8
assert read2(!NG_ITEM_FRAME+$76) == $0010, "item box frame moved"
org !NG_ITEM_FRAME+$76 : dw $0012    ; black inside, columns 2-20 (over the right edge)
assert read2(!NG_ITEM_FRAME+$A2) == $1184 && read2(!NG_ITEM_FRAME+$AC) == $11C4, "item box Y moved"
org !NG_ITEM_FRAME+$A2 : dw $11C2
org !NG_ITEM_FRAME+$AC : dw $1202

;===========================================================================================
; Item menu: TIME / SCORE box (rows 17-20) under the items, smaller DO box (rows 21-25)
;===========================================================================================
; The labels were drawn on their own under the DO box (rows 27-29): now the boxes are drawn
; there instead (after the DO box, so they cover its top and its ability text).
assert read2(!NG_TIME_LABELS) == $20C2 && read2(!NG_TIME_LABELS+$4A) == $8BA9 && read2(!NG_TIME_LABELS+$4D) == $4A8F, "time labels moved"
org !NG_TIME_LABELS+2
    jsl NG_DrawBoxes
    jmp.w !NG_TIME_LABELS+$4A       ; the labels' copy for Today's Goals, as before

; the digits: 10 rows up, and only while the item menu itself is shown
assert read1(!NG_TIME_SHOW) == $AD && read2(!NG_TIME_SHOW+1) == $0200 && read1(!NG_TIME_SHOW+3) == $F0, "time digits moved"
org !NG_TIME_SHOW
    jsl NG_TimeShown                ; was lda.w $0200 : beq (no menu)
    nop

macro ng_restore3(off)              ; the 3 bytes the week ROM had at a time digit write
    assert read1(!NG_TIME_DIGITS+<off>) == $8D, "time digit writes moved"
    org !NG_TIME_DIGITS+<off>
        db $8D, read1(!NG_TIME_DIGITS+<off>+1), read1(!NG_TIME_DIGITS+<off>+2)
endmacro
macro ng_move_left(addr, old)    ; the time: also one column to the left
    if read1(<addr>-1) != $EA
        assert read2(<addr>) == <old>, "time digit position moved"
        org <addr>
            dw <old>-(10*$40)-2
    endif
endmacro
macro ng_move(addr, old)
    if read1(<addr>-1) != $EA       ; (the Master Quest ROM's hidden clock removed the time)
        assert read2(<addr>) == <old>, "time digit position moved"
        org <addr>
            dw <old>-(10*$40)
    endif
endmacro
%ng_move(!NG_TIME_DIGITS+$0B, $1718)    ; score
%ng_move(!NG_TIME_DIGITS+$16, $171A)
%ng_move(!NG_TIME_DIGITS+$21, $171C)
%ng_move(!NG_TIME_DIGITS+$2C, $171E)
%ng_move(!NG_TIME_DIGITS+$37, $1720)
%ng_move(!NG_TIME_DIGITS+$42, $1722)
%ng_move(!NG_TIME_DIGITS+$48, $1716)
%ng_move(!NG_TIME_DIGITS+$4E, $1724)
if !NG_NOCLOCK_MENU == 0             ; (Master Quest: no time)
if !opt_hidden_clock
    ; the hidden clock took out the menu's time digit writes: put them back (read1 sees the
    ; week ROM as it was, before any patch), then move them as below
    %ng_restore3($5B) : %ng_restore3($61)        ; (the sta.w the hidden clock made nop #3)
    %ng_restore3($6F) : %ng_restore3($75)
    %ng_restore3($83) : %ng_restore3($89)
    %ng_restore3($97) : %ng_restore3($9D)
    %ng_restore3($A8) : %ng_restore3($B3) : %ng_restore3($B6)
endif
%ng_move_left(!NG_TIME_DIGITS+$5C, $170A)    ; time, two rows
%ng_move_left(!NG_TIME_DIGITS+$62, $174A)
%ng_move_left(!NG_TIME_DIGITS+$70, $170C)
%ng_move_left(!NG_TIME_DIGITS+$76, $174C)
%ng_move_left(!NG_TIME_DIGITS+$84, $1710)
%ng_move_left(!NG_TIME_DIGITS+$8A, $1750)
%ng_move_left(!NG_TIME_DIGITS+$98, $1712)
%ng_move_left(!NG_TIME_DIGITS+$9E, $1752)
%ng_move_left(!NG_TIME_DIGITS+$A9, $170E)    ; colon
%ng_move_left(!NG_TIME_DIGITS+$B4, $170E)
%ng_move_left(!NG_TIME_DIGITS+$B7, $174E)
endif

;-------------------------------------------------------------------------------------------
; Black behind the TIME / SCORE glyphs: the game draws them without a background (they sat
; on the game screen), so the menu uses copies with a black background
; (new_gfx/menu_glyphs.bin). BG3's tiles are all used, so the copies go into the message
; window's tiles ($180-$19D, rewritten by the next message anyway) when the menu opens:
; the menu's first step uploads them through the tilemap upload, with a new destination.
!NG_GLYPHS = $180                   ; first copy
!NG_CORNER = !NG_GLYPHS+30          ; the box corner (tile $0FB), solid
!NG_UPLOAD_GLYPHS = $80             ; $0116 value: upload $1000-$17FF to VRAM $7C00 (tile $180)

assert read2($008E76) == $16AE && read2($008E78) == $BD01 && read2($008E7A) == $9AA1, "tilemap upload moved"
org $008E76
    jsl NG_UploadDest               ; was ldx.w $0116 : lda.w table,x (VRAM address, high)
    nop #2

; the menu's first step (clearing the buffer): upload the glyphs instead of the empty buffer
assert read2(!NG_CLEAR_END+$0B) == $22A9, "menu clear moved"
org !NG_CLEAR_END+$0B
    jsl NG_GlyphsToBuffer           ; was lda.b #$22 : sta.w $0116
    nop
; the second step (drawing the menu) clears the buffer again first, and draws the digits
assert read1(!NG_INIT_START) == $20 && read2(!NG_INIT_START+3) == $01A9, "menu init moved"
org !NG_INIT_START
    jsl NG_InitStart                ; was jsr (select an owned item) : lda.b #$01
    nop

; every menu frame: the digits, then their copies with a black background
assert read2(!NG_MENU_FRAME) == $06EE && read1(!NG_MENU_FRAME+3) == $20, "menu frame moved"
org !NG_MENU_FRAME
    jsl NG_MenuFrame                ; was inc.w $0206 : jsr (draw the time and score)
    nop #2


;===========================================================================================
; Owning an item: slots 1-14 are $7EF340-$7EF34D, 15-18 the bottles $7EF35C-$7EF35F
assert read1(!NG_HAS_ITEM) == $AE && read2(!NG_HAS_ITEM+1) == $0202 && read2(!NG_HAS_ITEM+3) == $3FBF, "has-item check moved"
org !NG_HAS_ITEM
    jsl NG_HasItem
    rts

; previous / next slot: 1-18 instead of 1-15
assert read1(!NG_SLOT_PREV+9) == $0F && read1(!NG_SLOT_NEXT+5) == $10, "slot wrap moved"
org !NG_SLOT_PREV+9 : db !NG_SLOTS
org !NG_SLOT_NEXT+5 : db !NG_SLOTS+1

; up / down: 6 slots instead of 5
org !NG_ROW_UP
    jsl NG_RowUp
    rts
org !NG_ROW_UP+$15
    jsl NG_RowDown
    rts

; opening the menu: the selected bottle becomes its own slot
org !NG_INIT_SLOT
    jsl NG_InitSlot
    nop #4                          ; was jsr has-item : bcs : jsr next item
assert read1(!NG_INIT_SLOT+$0F) == $0F, "init bottle check moved"
org !NG_INIT_SLOT+$0F : db $FF       ; no bottle submenu

; no bottle submenu anywhere else either
assert read1(!NG_NEXTMODE_BTL+4) == $0F && read1(!NG_SELECT_BTL+4) == $0F && read1(!NG_GOALS_BTL+4) == $0F, "bottle submenu checks moved"
org !NG_NEXTMODE_BTL+4 : db $FF
org !NG_SELECT_BTL+4 : db $FF
org !NG_GOALS_BTL+4 : db $FF

; the cursor ring and the selected item's box: positions of all 18 slots
org !NG_CURSOR_POS+8
    jsl NG_CursorPos                ; was dec : asl : tax : ldy.w positions,x
    nop #2
; the selected item's name: slots 15-18 are the bottle
assert read1(!NG_NAME_BOTTLE+9) == $D0, "bottle name check moved"
org !NG_NAME_BOTTLE+9 : db $90       ; bne -> bcc

; closing the menu: the bottle slot back to 15
assert read2(!NG_CLOSE) == $00EE && read1(!NG_CLOSE+3) == $20, "menu close moved"
org !NG_CLOSE
    jsl NG_Close                    ; was inc.w $0200 : jsr (rebuild HUD)
    nop #2

;===========================================================================================
; Select instead of R / L
;===========================================================================================
macro ng_select(addr, old)
    assert read2(<addr>) == <old>&$FFFF && read2(<addr>+2) == <old>>>16, "button check moved"
    org <addr>
        lda.b $F4                   ; new presses: B Y Select Start ...
        bit.b #$20                  ; Select
endmacro
%ng_select(!NG_DESC_OPEN_UW, $1089F6A5)      ; was lda $F6 : bit #$10 (R)
%ng_select(!NG_DESC_OPEN_OW, $1089F6A5)
%ng_select(!NG_MENU_TO_GOALS, $3089F6A5)     ; was lda $F6 : bit #$30 (L, R)
%ng_select(!NG_GOALS_BACK, $3089F6A5)
; leaving the descriptions: Start or Select (was Start, L or R)
assert read2(!NG_DESC_EXIT) == $F4A5 && read2(!NG_DESC_EXIT+2) == $1029 && read2(!NG_DESC_EXIT+6) == $F6A5, "description exit moved"
org !NG_DESC_EXIT+3 : db $30
org !NG_DESC_EXIT+6 : lda.b #$00

; the description screen: "Select" (new_gfx/select_glyph.bin, 16 tiles after the menu's
; glyph copies, uploaded with the screen's tilemap) in place of R in the button picture,
; and "SELECT BUTTON:" in place of "R BUTTON:" in its text; "Start" lowered to match, so both
; sit in the middle of the selection ring
!NG_SELECT_TILE = (!NG_GLYPHS+31)    ; tiles $19F-$1AE
!NG_UPLOAD_SELECT = $81             ; $0116 value (the screen's upload, $17 = $1A, doesn't use it)
assert read2(!NG_DESC_DRAWN) == $1AA9 && read2(!NG_DESC_DRAWN+2) == $1785, "description drawing moved"
assert read2(!NG_DESC_R) == $8AA9 && read2(!NG_DESC_R+2) == $8D24 && read2(!NG_DESC_R+4) == $11F4, "description button picture moved"
org !NG_DESC_DRAWN
    jsl NG_DescDrawn                ; was lda.b #$1A : sta.b $17
assert read2($008EDC) == $63A9 && read2($008EDE) == $178D && read1($008EE0) == $21, "description upload moved"
org $008EDC
    jsl NG_DescUpload               ; was lda.b #$63 : sta.w $2117
    nop
assert read2($0DE030) == $8058 && read2($238058) == $F511 && read2($23805A) == $1401, "R description moved"
org $0DE030
    dw NG_SelectText                ; (bank $23)

;===========================================================================================
; L / R: change the Y item during play (where the game checks X for the map)
;===========================================================================================
assert read2(!NG_MAP_CHECK_UW) == $F6A5 && read2(!NG_MAP_CHECK_UW+2) == $4029 && read2(!NG_MAP_CHECK_OW) == $F6A5 && read2(!NG_MAP_CHECK_OW+2) == $4029, "map button check moved"
org !NG_MAP_CHECK_UW
    jsl NG_ItemSwitch               ; was lda.b $F6 : and.b #$40
org !NG_MAP_CHECK_OW
    jsl NG_ItemSwitch


;===========================================================================================
; HUD, Redux style: hearts top left with the magic bar under them, rupees, then the clock,
; the Y item's box top right; bombs, arrows and keys under the rupees.
;   rows 2-3: hearts (columns 2-11) | rupees (13-17) | TIME (21-25) | item box (27-30, rows 2-5)
;   rows 4-5: magic bar (2-11)      | bombs (13-14), arrows (16-17), keys (19)
; The magic bar is Redux's: green, blue with the 1/2 upgrade, purple with 1/4 (the "1-4
; magic meter" patch and the Master Quest ROM). The Master Quest ROM hides the clock
; ("Timeless - hidden clock", which is why that patch and this one are alternatives).
;===========================================================================================
!NG_HUD = $7EC700                   ; HUD tilemap buffer: 32 x 9
macro ng_hud(row, col)
    !ng_hud_pos #= !NG_HUD+(<row>*$40)+(<col>*2)
endmacro

; Graphics: the magic bar and item box frame tiles from Redux (new_gfx/hud_tiles.lz2, made
; by tools/gen/hud_tiles.py), in the game's HUD tile sheet $6A
!NG_SHEET = $6A
assert read2($0E97D5) == $8073 && read2($0E97DA) == $8152 && read2($0E97DF) == $8231, "graphics sheet pointers moved"
org $0E8073+!NG_SHEET : db NG_HudTiles>>16
org $0E8152+!NG_SHEET : db NG_HudTiles>>8
org $0E8231+!NG_SHEET : db NG_HudTiles

; The HUD's layout (copied to the buffer, rows 2-8)
assert read2(!NG_HUD_TEMPLATE+1) == $018D && read1(!NG_HUD_TEMPLATE+11) == $8A, "HUD layout copy moved"
org !NG_HUD_TEMPLATE+4 : dw NG_HudLayout
org !NG_HUD_TEMPLATE+11 : db NG_HudLayout>>16

; The HUD's contents: new positions (offsets in the game's HUD drawing, and their old values)
macro ng_hudpos(off, old, new)
    if read1(!NG_HUD_UPDATE+<off>-1) != $EA          ; (in the Master Quest ROM the hidden clock
                                                     ; removed the clock already)
        assert read2(!NG_HUD_UPDATE+<off>) == <old>, "HUD position moved"
        org !NG_HUD_UPDATE+<off>
            dw <new>
    endif
endmacro
; hearts, cleared before they are drawn: row 3 columns 20-29 -> row 2 columns 2-11, row 4 -> 3
%ng_hudpos($010, $C7E8, $C784)
%ng_hudpos($013, $C7EA, $C786)
%ng_hudpos($016, $C7EC, $C788)
%ng_hudpos($019, $C7EE, $C78A)
%ng_hudpos($01C, $C7F0, $C78C)
%ng_hudpos($01F, $C7F2, $C78E)
%ng_hudpos($022, $C7F4, $C790)
%ng_hudpos($025, $C7F6, $C792)
%ng_hudpos($028, $C7F8, $C794)
%ng_hudpos($02B, $C7FA, $C796)
%ng_hudpos($02E, $C828, $C7C4)
%ng_hudpos($031, $C82A, $C7C6)
%ng_hudpos($034, $C82C, $C7C8)
%ng_hudpos($037, $C82E, $C7CA)
%ng_hudpos($03A, $C830, $C7CC)
%ng_hudpos($03D, $C832, $C7CE)
%ng_hudpos($040, $C834, $C7D0)
%ng_hudpos($043, $C836, $C7D2)
%ng_hudpos($046, $C838, $C7D4)
%ng_hudpos($049, $C83A, $C7D6)
; hearts: drawn from row 2 column 2 (two places, low byte of the address)
assert read2(!NG_HUD_UPDATE+$5A) == $E8A9 && read2(!NG_HUD_UPDATE+$86) == $E8A9, "heart position moved"
org !NG_HUD_UPDATE+$5B : db $84
org !NG_HUD_UPDATE+$87 : db $84
assert read2(!NG_HEART_REFILL+2) == $E8A9, "heart refill position moved"
org !NG_HEART_REFILL+3 : db $84      ; the heart that fills up
; the magic meter: Redux's bar instead (the "1/2", the fill)
assert read2(!NG_HUD_UPDATE+$C1) == $30C2 && read2(!NG_HUD_UPDATE+$108) == $63AF, "magic meter drawing moved"
org !NG_HUD_UPDATE+$C1
    jsl NG_MagicBar
    jmp.w !NG_HUD_UPDATE+$108
; rupees: row 3 columns 13-17
%ng_hudpos($125, $C7DC, $C7DA)
%ng_hudpos($131, $C7DE, $C7DC)
%ng_hudpos($13D, $C7E0, $C7DE)
%ng_hudpos($149, $C7E2, $C7E0)
%ng_hudpos($155, $C7E4, $C7E2)
if !NG_NOCLOCK
; no clock: bombs, arrows and keys right of the rupees, on the same rows (icons on row 2,
; numbers on row 3), one column apart: bombs columns 19-20, arrows 22-23, keys 25
!NG_BOMB0 = $C7E6
!NG_ARROW0 = $C7EC
!NG_KEYNUM = $C7F2
!NG_KEYICON = $C7B2
!NG_SILVER = $C7AC
else
; bombs row 5 columns 13-14, arrows 16-17, keys 19 (icons on row 4)
!NG_BOMB0 = $C85A
!NG_ARROW0 = $C860
!NG_KEYNUM = $C866
!NG_KEYICON = $C826
!NG_SILVER = $C820
endif
; bombs (both ways: with a number, and the unlimited bombs sign)
%ng_hudpos($176, $C7D6, !NG_BOMB0)
%ng_hudpos($17D, $C7D8, !NG_BOMB0+2)
%ng_hudpos($18B, $C7D6, !NG_BOMB0)
%ng_hudpos($197, $C7D8, !NG_BOMB0+2)
; arrows
%ng_hudpos($1B8, $C856, !NG_ARROW0)
%ng_hudpos($1BF, $C858, !NG_ARROW0+2)
%ng_hudpos($1CD, $C856, !NG_ARROW0)
%ng_hudpos($1D9, $C858, !NG_ARROW0+2)
; keys: the number, and the key itself (cleared without keys)
%ng_hudpos($1FB, $C85C, !NG_KEYNUM)
%ng_hudpos($204, $C81C, !NG_KEYICON)
; the clock: rows 3-4 columns 21-25
if !NG_NOCLOCK == 0
%ng_hudpos($213, $C7CA, $C7EA)
%ng_hudpos($21A, $C80A, $C82A)
%ng_hudpos($229, $C7CC, $C7EC)
%ng_hudpos($230, $C80C, $C82C)
%ng_hudpos($23F, $C7D0, $C7F0)
%ng_hudpos($246, $C810, $C830)
%ng_hudpos($255, $C7D2, $C7F2)
%ng_hudpos($25C, $C812, $C832)
%ng_hudpos($268, $C7CE, $C7EE)
%ng_hudpos($274, $C7CE, $C7EE)
%ng_hudpos($278, $C80E, $C82E)
endif

; the Y item in the box (rows 3-4 columns 28-29), the silver arrows' icon (over the arrows' one)
macro ng_hudlong(addr, old, new)
    assert read2(<addr>) == <old>, "HUD position moved"
    org <addr>
        dw <new>
endmacro
%ng_hudlong(!NG_HUD_ITEM+$0F, $C816, !NG_SILVER)
%ng_hudlong(!NG_HUD_ITEM+$15, $C817, !NG_SILVER+1)
%ng_hudlong(!NG_HUD_ITEM+$1B, $C818, !NG_SILVER+2)
%ng_hudlong(!NG_HUD_ITEM+$21, $C819, !NG_SILVER+3)
%ng_hudlong(!NG_HUD_ITEM+$78, $C7C4, $C7F8)
%ng_hudlong(!NG_HUD_ITEM+$80, $C7C6, $C7FA)
%ng_hudlong(!NG_HUD_ITEM+$88, $C804, $C838)
%ng_hudlong(!NG_HUD_ITEM+$90, $C806, $C83A)

;===========================================================================================
; New code
;===========================================================================================
org $3E9100
NG_SlotPos:
    dw !NG_ROW1+0*!NG_STEP, !NG_ROW1+1*!NG_STEP, !NG_ROW1+2*!NG_STEP
    dw !NG_ROW1+3*!NG_STEP, !NG_ROW1+4*!NG_STEP, !NG_ROW1+5*!NG_STEP
    dw !NG_ROW2+0*!NG_STEP, !NG_ROW2+1*!NG_STEP, !NG_ROW2+2*!NG_STEP
    dw !NG_ROW2+3*!NG_STEP, !NG_ROW2+4*!NG_STEP, !NG_ROW2+5*!NG_STEP
    dw !NG_ROW3+0*!NG_STEP, !NG_ROW3+1*!NG_STEP, !NG_ROW3+2*!NG_STEP
    dw !NG_ROW3+3*!NG_STEP, !NG_ROW3+4*!NG_STEP, !NG_ROW3+5*!NG_STEP

; Carry set if slot X (8-bit) is owned. A, X 8-bit.
NG_Owned:
    cpx.b #$0F
    bcs .bottle
    lda.l $7EF33F,x
    bra .test
.bottle:
    lda.l $7EF34D,x                 ; slot 15 -> $7EF35C
.test:
    beq .no
    sec
    rts
.no:
    clc
    rts

NG_HasItem:                         ; A, X 8-bit; carry: slot $0202 owned
    ldx.w $0202
    jsr NG_Owned
    rtl

NG_PrevSlot:
    lda.w $0202
    dec
    bne +
    lda.b #!NG_SLOTS
+   sta.w $0202
    rts

NG_NextSlot:
    lda.w $0202
    inc
    cmp.b #!NG_SLOTS+1
    bcc +
    lda.b #$01
+   sta.w $0202
    rts

NG_RowUp:
    ldy.b #$06
-   jsr NG_PrevSlot
    dey
    bne -
    ldx.w $0202
    jsr NG_Owned
    bcc NG_RowUp
    rtl

NG_RowDown:
    ldy.b #$06
-   jsr NG_NextSlot
    dey
    bne -
    ldx.w $0202
    jsr NG_Owned
    bcc NG_RowDown
    rtl

; Opening the menu: bottle -> its own slot, then the first owned slot from there.
NG_InitSlot:                        ; A, X 8-bit
    lda.w $0202
    cmp.b #$0F
    bne .check
    lda.l !NG_BOTTLE
    beq .check
    clc
    adc.b #$0E
    sta.w $0202
.check:
    ldx.w $0202
    jsr NG_Owned
    bcs .done
-   jsr NG_NextSlot
    ldx.w $0202
    jsr NG_Owned
    bcc -
.done:
    rtl

; Cursor ring / selected item box. A = slot (16-bit). Returns X = (slot-1)*2 and Y = its
; position, as the code it replaces; a bottle slot also selects that bottle.
NG_CursorPos:
    pha                             ; the top and bottom edges' new columns 19-20 (the
    lda.w $1164                     ; loop drawing them also draws Today's Goals' copy,
    sta.w $1166                     ; which stays as it was)
    sta.w $1168
    lda.w $1424
    sta.w $1426
    sta.w $1428
    ldx.w #$116A                    ; corners where boxes meet: black outside the curve
    jsr NG_SolidCorner              ; (item name box top left and bottom left, tablets box
    ldx.w #$12AA                    ; top left, item box bottom left, TIME / SCORE box top
    jsr NG_SolidCorner              ; right)
    ldx.w #$12EA
    jsr NG_SolidCorner
    ldx.w #$1402
    jsr NG_SolidCorner
    ldx.w #$1468
    jsr NG_SolidCorner
    pla
    cmp.w #$000F
    bcc +
    pha
    sec
    sbc.w #$000E
    sep #$20
    sta.l !NG_BOTTLE
    rep #$20
    pla
+   dec
    asl
    tax
    lda.l NG_SlotPos,x
    tay
    rtl

; The corner at X (a menu buffer address): its solid copy, same palette and flips
NG_SolidCorner:
    lda.w $0000,x
    and.w #$03FF
    cmp.w #$00FB
    bne +
    lda.w $0000,x
    and.w #$FC00
    ora.w #!NG_CORNER
    sta.w $0000,x
+   rts

; Closing the menu (submodes 5 and $12). A, X 8-bit.
NG_Close:
    inc.w $0200
    lda.w $0202
    cmp.b #$0F
    bcc +
    sec
    sbc.b #$0E
    sta.l !NG_BOTTLE
    lda.b #$0F
    sta.w $0202
+   jsl !NG_HUD_REBUILD
    sep #$30
    rtl

; Draw the four bottles (slots 15-18). 16-bit, data bank $0A as in the menu code.
NG_DrawBottles:
    ldx.w #$0000
-   phx
    lda.l NG_SlotPos+(14*2),x
    sta.b $00
    txa
    lsr
    tax
    lda.l $7EF35C,x
    and.w #$00FF
    sta.b $02
    lda.w #!NG_BOTTLE_ICONS
    sta.b $04
    jsr NG_DrawIcon
    plx
    inx
    inx
    cpx.w #$0008
    bcc -
    rtl

; Copy of the menu's icon drawing: icon $02 of table $04 (data bank) at buffer $00.
NG_DrawIcon:
    lda.b $02
    asl
    asl
    asl
    tay
    ldx.b $00
    lda.b ($04),y
    beq +
    sta.w $0000,x
+   iny
    iny
    lda.b ($04),y
    beq +
    sta.w $0002,x
+   iny
    iny
    lda.b ($04),y
    beq +
    sta.w $0040,x
+   iny
    iny
    lda.b ($04),y
    beq +
    sta.w $0042,x
+   rts

;-------------------------------------------------------------------------------------------
; The TIME / SCORE box and the smaller DO box. 16-bit A, data bank $0A (buffer at $1000).
!NG_ROW = $40
!NG_TB = $1000+(17*!NG_ROW)         ; TIME / SCORE box: rows 17-20, columns 1-20
!NG_DB = $1000+(21*!NG_ROW)         ; DO box: rows 21-25, columns 1-20 (was 17-25, 1-19)

NG_DrawBoxes:
    rep #$30
    ; top and bottom edges
    ldx.w #$0000
-   lda.w #$2CF9
    sta.w !NG_TB+(2*2),x
    lda.w #$ACF9
    sta.w !NG_TB+(3*!NG_ROW)+(2*2),x
    lda.w #$24F9                    ; the DO box's top and bottom edges
    sta.w !NG_DB+(2*2),x
    lda.w #$A4F9
    sta.w !NG_DB+(4*!NG_ROW)+(2*2),x
    lda.w #$24F5                    ; inside: black
    sta.w !NG_TB+(1*!NG_ROW)+(2*2),x
    sta.w !NG_TB+(2*!NG_ROW)+(2*2),x
    inx
    inx
    cpx.w #18*2
    bcc -
    ; corners and sides
    lda.w #$2CFB : sta.w !NG_TB+(1*2)
    lda.w #$6CFB : sta.w !NG_TB+(20*2)
    lda.w #$ACFB : sta.w !NG_TB+(3*!NG_ROW)+(1*2)
    lda.w #$ECFB : sta.w !NG_TB+(3*!NG_ROW)+(20*2)
    lda.w #$2CFC : sta.w !NG_TB+(1*!NG_ROW)+(1*2) : sta.w !NG_TB+(2*!NG_ROW)+(1*2)
    lda.w #$6CFC : sta.w !NG_TB+(1*!NG_ROW)+(20*2) : sta.w !NG_TB+(2*!NG_ROW)+(20*2)
    lda.w #$24FB : sta.w !NG_DB+(1*2)
    lda.w #$64FB : sta.w !NG_DB+(20*2)
    lda.w #$A4FB : sta.w !NG_DB+(4*!NG_ROW)+(1*2)
    lda.w #$E4FB : sta.w !NG_DB+(4*!NG_ROW)+(20*2)
    ldx.w #$0000
-   lda.w #$24F5                    ; the old right edge (column 19): inside now
    sta.w !NG_DB+(1*!NG_ROW)+(19*2),x
    lda.w #$24FC                    ; left edge (under the A too) and new right edge
    sta.w !NG_DB+(1*!NG_ROW)+(1*2),x
    lda.w #$64FC
    sta.w !NG_DB+(1*!NG_ROW)+(20*2),x
    txa
    clc
    adc.w #!NG_ROW
    tax
    cpx.w #3*!NG_ROW
    bcc -
    ; labels on the top edges
if !NG_NOCLOCK_MENU == 0            ; (no clock: Master Quest)
    lda.w #$2400|(!NG_GLYPHS+23) : sta.w !NG_TB+(5*2)     ; TIME
    lda.w #$2400|(!NG_GLYPHS+24) : sta.w !NG_TB+(6*2)
endif
    lda.w #$2400|(!NG_GLYPHS+26) : sta.w !NG_TB+(13*2)    ; SCORE
    lda.w #$2400|(!NG_GLYPHS+27) : sta.w !NG_TB+(14*2)
    lda.w #$2400|(!NG_GLYPHS+28) : sta.w !NG_TB+(15*2)
    lda.w #$2400|(!NG_GLYPHS+29) : sta.w !NG_TB+(16*2)
    lda.w #$2482 : sta.w !NG_DB+(3*2)       ; DO
    lda.w #$2483 : sta.w !NG_DB+(4*2)
    ; the A on the DO box's left edge, next to the icons (rows 23-24)
    lda.w #$A4F0 : sta.w !NG_DB+(2*!NG_ROW)+(1*2)
    lda.w #$24F2 : sta.w !NG_DB+(3*!NG_ROW)+(1*2)
    rtl

;-------------------------------------------------------------------------------------------
; Glyphs with a black background
NG_Glyphs:
    incbin "new_gfx/menu_glyphs.bin"
.end:
!NG_GLYPH_BYTES = NG_Glyphs_end-NG_Glyphs

; NMI, tilemap upload: VRAM address (high byte) for $0116. A, X 8-bit.
NG_UploadDest:
    ldx.w $0116
    cpx.b #!NG_UPLOAD_GLYPHS
    beq +
    lda.l $009AA1,x
    rtl
+   lda.b #$7C
    rtl

; Menu step 0 (after clearing the buffer): put the glyphs in the buffer and have them
; uploaded (only for the item menu; the descriptions use this step too).
NG_GlyphsToBuffer:                  ; A 8-bit
    jsl NG_MenuPalette
    lda.w $0200
    bne .normal
    rep #$30
    ldx.w #$0000
-   lda.l NG_Glyphs,x
    sta.l $7E1000,x
    inx
    inx
    cpx.w #!NG_GLYPH_BYTES
    bcc -
    lda.w #$0000                    ; the rest of the window's tiles: empty
-   sta.l $7E1000,x
    inx
    inx
    cpx.w #$0800
    bcc -
    sep #$30
    lda.b #!NG_UPLOAD_GLYPHS
    sta.w $0116
    rtl
.normal:
    lda.b #$22
    sta.w $0116
    rtl

; Menu step 1: clear the buffer (it held the glyphs), find the item to select (as the code
; this replaces), draw the time and score.
NG_InitStart:
    rep #$30
    ldx.w #$07FE
    lda.w #$207F
-   sta.l $7E1000,x
    dex
    dex
    bpl -
    sep #$30
    ; any item at all?
    ldx.b #$12
    lda.l $7EF340
-   ora.l $7EF341,x
    dex
    bpl -
    cmp.b #$00
    bne +
    stz.w $0202
    stz.w $0203
    stz.w $0204
    bra .draw
+   lda.w $0202
    bne +
    lda.b #$01
    sta.w $0202
+   jsl NG_InitSlot
.draw:
    jsr NG_TimeDigits
    sep #$30
    lda.b #$01
    rtl

; Every menu frame (the module's first step): as before, then the black glyphs.
NG_MenuFrame:
    inc.w $0206
    jsr NG_TimeDigits
    sep #$30
    rtl

; The game's time / score drawing (bank $0A, ends with rts), then the copies.
NG_TimeDigits:
    phk
    pea.w .back-1
    pea.w (!NG_SET_EQUIPPED+3-1)&$FFFF   ; an rtl in bank $0A: back here
    jml !NG_TIME_SHOW
.back:
    rep #$30
    lda.w $0200
    and.w #$00FF
    beq .done
    cmp.w #$000D
    bcs .done
    ldx.w #2*2                      ; inside the box: columns 2-19
.cell:
    lda.l $7E1000+(18*$40),x
    jsr NG_GlyphCopy
    sta.l $7E1000+(18*$40),x
    lda.l $7E1000+(19*$40),x
    jsr NG_GlyphCopy
    sta.l $7E1000+(19*$40),x
    inx
    inx
    cpx.w #20*2
    bcc .cell
.done:
    rts

; A = tilemap word; a digit or label tile becomes its copy (A 16-bit)
NG_GlyphCopy:
    cmp.w #$207F                    ; the colon's blink (empty tile): black
    bne +
    lda.w #$24F5
    rts
+   pha
    and.w #$03FF
    cmp.w #$0090 : bcc .no
    cmp.w #$009A : bcc .digit
    cmp.w #$0108 : bcc .no
    cmp.w #$010F : bcc .big1
    cmp.w #$0118 : bcc .no
    cmp.w #$011E : bcc .big2
    cmp.w #$0121 : bcc .no
    cmp.w #$0124 : bcc .colon
.no:
    pla
    rts
.digit: sec : sbc.w #$0090-(!NG_GLYPHS+0) : bra .yes
.big1:  sec : sbc.w #$0108-(!NG_GLYPHS+10) : bra .yes
.big2:  sec : sbc.w #$0118-(!NG_GLYPHS+17) : bra .yes
.colon: sec : sbc.w #$0121-(!NG_GLYPHS+23)
.yes:
    sta.b $0E
    pla
    and.w #$FC00
    ora.b $0E
    rts

;-------------------------------------------------------------------------------------------
; HUD
NG_HudTiles:
    incbin "new_gfx/hud_tiles.lz2"

NG_HudLayout:                       ; rows 2-8 of the HUD ($18E bytes, as the game copies)
if !NG_NOCLOCK
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $3CA8
    dw $207F, $207F, $207F, $2C88, $2C89, $207F, $20A7, $20A9
    dw $207F, $2871, $207F, $7C5C, $7C5B, $3C5B, $3C5C, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $7C5D, $207F, $207F, $3C5D, $207F
    dw $207F, $207F, $2850, $3C4F, $3C4F, $3C4F, $3C4F, $3C4F
    dw $3C4F, $3C4F, $3C4F, $6850, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $7C5D, $207F, $207F, $3C5D, $207F
    dw $207F, $207F, $A850, $BC4F, $BC4F, $BC4F, $BC4F, $BC4F
    dw $BC4F, $BC4F, $BC4F, $E850, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $FC5C, $FC5B, $FC5B, $BC5C, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F
else
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $3CA8
    dw $207F, $207F, $207F, $207F, $207F, $688B, $2521, $2522
    dw $288B, $207F, $207F, $7C5C, $7C5B, $3C5B, $3C5C, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $7C5D, $207F, $207F, $3C5D, $207F
    dw $207F, $207F, $2850, $3C4F, $3C4F, $3C4F, $3C4F, $3C4F
    dw $3C4F, $3C4F, $3C4F, $6850, $207F, $2C88, $2C89, $207F
    dw $20A7, $20A9, $207F, $2871, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $7C5D, $207F, $207F, $3C5D, $207F
    dw $207F, $207F, $A850, $BC4F, $BC4F, $BC4F, $BC4F, $BC4F
    dw $BC4F, $BC4F, $BC4F, $E850, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $FC5C, $FC5B, $FC5B, $BC5C, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F, $207F
    dw $207F, $207F, $207F, $207F, $207F, $207F, $207F
endif

; The magic bar: 8 tiles of 4 steps (16 magic each), Redux's tiles; its colour by upgrade.
!NG_MAGIC = $7EF370                 ; AST's magic (0-128)
!NG_MAGIC_UP = $7EF37D              ; 0, 1 = 1/2, 2 = 1/4
!NG_PURPLE = (198>>3)<<10|(54>>3)<<5|(165>>3)

NG_MagicBar:
    php
    rep #$30
    lda.l !NG_MAGIC
    and.w #$00FF
    clc
    adc.w #$0003
    lsr
    lsr
    sta.b $0E                       ; steps filled, 0-32
    ; colour: palette 7 (green), 3 (blue) or 4 (purple, set here)
    lda.l !NG_MAGIC_UP
    and.w #$00FF
    ldy.w #$3C00
    cmp.w #$0001
    bcc .colour
    ldy.w #$2C00
    cmp.w #$0001
    beq .colour
    ldy.w #$3000
    lda.w #!NG_PURPLE
    cmp.l $7EC522
    beq .colour
    sta.l $7EC522                   ; palette 4: purple, white, black
    lda.w #$7FFF
    sta.l $7EC524
    lda.w #$0000
    sta.l $7EC526
    sep #$20
    inc.b $15                       ; upload the palettes
    rep #$20
.colour:
    sty.b $0C
    ldx.w #$0000                    ; tile 0-7, times 2
.tile:
    txa
    asl                             ; steps before this tile: tile * 4
    sta.b $0A
    lda.b $0E
    sec
    sbc.b $0A                       ; steps in this tile
    bmi .empty
    beq .empty
    cmp.w #$0005
    bcs .full
    phx
    tax
    lda.l NG_BarPartial-1,x
    plx
    bra .put
.empty:
    lda.w #$004F
    bra .put
.full:
    lda.w #$005E
.put:
    and.w #$00FF
    ora.b $0C
    sta.l !NG_HUD+(4*$40)+(3*2),x
    ora.w #$8000                    ; the lower half: flipped
    sta.l !NG_HUD+(5*$40)+(3*2),x
    inx
    inx
    cpx.w #8*2
    bcc .tile
    plp
    rep #$30
    rtl

NG_BarPartial:
    db $5F, $4C, $4D, $4E

; The menu shares the palettes: palette 4 back to grey there (only changed with 1/4 magic)
NG_MenuPalette:
    php
    rep #$20
    lda.l $7EC522
    cmp.w #!NG_PURPLE
    bne +
    lda.w #(6<<10)|(6<<5)|6
    sta.l $7EC522
    lda.w #(14<<10)|(13<<5)|13
    sta.l $7EC524
    sep #$20
    inc.b $15
+   plp
    rtl

; Z clear: draw the time and score (the item menu, not Today's Goals or the descriptions)
NG_TimeShown:
    lda.w $0200
    beq +
    cmp.b #$0D
    bcs .no
    rtl                             ; Z clear (A = 1-12)
.no:
    lda.b #$00
+   rtl

; L / R during play: the next / previous owned item, the bottles one by one.
; Replaces lda.b $F6 : and.b #$40 (the map button check that follows).
NG_ItemSwitch:
    php
    sep #$30
    lda.b $F6
    and.b #$30
    beq .done
    ldx.w $0202
    beq .done                       ; no items
    cpx.b #$0F
    bne +
    lda.l !NG_BOTTLE
    beq +
    clc
    adc.b #$0E
    tax                             ; X = slot 1-18
+   stx.b $00
    ldy.b #!NG_SLOTS
.next:
    lda.b $F6
    and.b #$10                      ; R: next
    beq .prev
    inx
    cpx.b #!NG_SLOTS+1
    bcc .test
    ldx.b #$01
    bra .test
.prev:
    dex                             ; L: previous
    bne .test
    ldx.b #!NG_SLOTS
.test:
    jsr NG_Owned
    bcs .found
    dey
    bne .next
    bra .done
.found:
    cpx.b $00
    beq .done
    txa
    cmp.b #$0F
    bcc +
    sec
    sbc.b #$0E
    sta.l !NG_BOTTLE
    lda.b #$0F
+   sta.w $0202
    lda.b #$20                      ; menu cursor sound
    sta.w $012F
    jsl !NG_SET_EQUIPPED            ; the item Link uses ($0303)
    jsl !NG_HUD_REBUILD
.done:
    plp
    lda.b $F6
    and.b #$40
    rtl

;-------------------------------------------------------------------------------------------
; Description screen: "Select" instead of R

; after the screen's frame is drawn (A 8-bit): the Select tiles over R, and their upload
NG_DescDrawn:
    lda.b #$1A
    sta.b $17
    lda.b #!NG_UPLOAD_SELECT
    sta.w $0116
    php
    rep #$30
    phx
    ldx.w #$0006
-   txa                                 ; rows 7-8, columns 25-28 (R was row 7, column 26)
    lsr
    adc.w #$2400|(!NG_SELECT_TILE)
    sta.l $7E11F2,x
    adc.w #4
    sta.l $7E1232,x
    dex
    dex
    bpl -
    lda.w #$2400|(!NG_SELECT_TILE+12) : sta.l $7E11EC     ; Start, lowered: row 7-8, columns 22-23
    lda.w #$2400|(!NG_SELECT_TILE+13) : sta.l $7E11EE
    lda.w #$2400|(!NG_SELECT_TILE+14) : sta.l $7E122C
    lda.w #$2400|(!NG_SELECT_TILE+15) : sta.l $7E122E
    plx
    plp
    rtl

; NMI, the screen's tilemap upload ($17 = $1A; A 8-bit): the Select tiles first, and with the
; selection ring on Select, the ring's side cells with the word's ends in them
NG_DescUpload:
    lda.w $0116
    cmp.b #!NG_UPLOAD_SELECT
    bne .done
    stz.w $0116
    lda.b #$80
    sta.w $2115
    rep #$20
    lda.w #$7000+((!NG_SELECT_TILE)*8) : sta.w $2116
    lda.w #$1801 : sta.w $4300
    lda.w #NG_SelectGlyph : sta.w $4302
    lda.w #NG_SelectGlyph_end-NG_SelectGlyph : sta.w $4305
    sep #$20
    lda.b #NG_SelectGlyph>>16 : sta.w $4304
    lda.b #$01 : sta.w $420B
    rep #$20
    lda.l $7E11F2
    cmp.w #$3C70                        ; the ring's left side (row 7)
    bne +
    lda.w #$3C00|(!NG_SELECT_TILE+8) : sta.l $7E11F2
    lda.w #$3C00|(!NG_SELECT_TILE+9) : sta.l $7E11F8
    lda.w #$3C00|(!NG_SELECT_TILE+10) : sta.l $7E1232
    lda.w #$3C00|(!NG_SELECT_TILE+11) : sta.l $7E1238
+   sep #$20
.done:
    lda.b #$63
    sta.w $2117
    rtl

NG_SelectGlyph:
    incbin "new_gfx/select_glyph.bin"
.end:

assert pc() <= $3EE000                ; (move_blocks.asm: $3EF000, sanctuary_door.asm: $3EFF00)

; the R description's text, "R" -> "SELECT" (same in all weeks and both editions); the menu
; font's codes of code/text/descriptions.tbl ($F0 starts a new line, $FF ends it, $1C = ')
pushtable
'A' = $00 : 'B' = $01 : 'C' = $02 : 'D' = $03 : 'E' = $04 : 'F' = $05 : 'G' = $06 : 'H' = $07 : 'I' = $08
'J' = $09 : 'K' = $0A : 'L' = $0B : 'M' = $0C : 'N' = $0D : 'O' = $0E : 'P' = $0F : 'Q' = $10 : 'R' = $11
'S' = $12 : 'T' = $13 : 'U' = $14 : 'V' = $15 : 'W' = $16 : 'X' = $17 : 'Y' = $18 : 'Z' = $19
' ' = $F5
'.' = $1A
',' = $1B
':' = $1D
org $23F000
NG_SelectText:
    db "SELECT BUTTON: FROM THE MAIN", $F0
    db "SCREEN, OPENS THE OPERATION", $F0
    db "EXPLANATION SCREEN. FROM THE", $F0
    db "ITEM SELECTION SCREEN, OPENS", $F0
    db "TODAY", $1C, "S GOAL SCREEN. ", $FF     ; $1C: apostrophe
pulltable
assert NG_SelectText>>16 == $23 && pc() <= $23F100

endif
