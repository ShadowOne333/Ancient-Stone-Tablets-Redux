; Weeks 1-3: when a week may end, and moving on to the next week.
;
; With the Timeless patch the clock holds at :55 until the week's tablets are found; at :56
; the game plays the week's ending pictures. Here the tablet test in the Timeless clock
; routine is replaced by a full check of the week's goals. After the ending pictures the
; game is saved and the console is reset into the next week.

if !week == 1
    !tablets = !TABLETS_W1
elseif !week == 2
    !tablets = !TABLETS_W2
else
    !tablets = !TABLETS_W3
endif

; In the Timeless clock routine (code/timeless/clock.asm): the week ends when carry is set.
org $00F942
    jsl WeekEnd_Check               ; was: lda.l Save_Tablets : cmp.b #!tablets
    nop #2
    bcs Timeless_StoreMinute_next_week           ; was: beq

; Carry set = the week is complete. Works with any register sizes.
;   - all of this week's tablets, and
;   - L + R held: nothing else, or
;   - 4 more hearts than at the start of the week (week 1: 8 hearts), i.e. both heart
;     containers and all 8 pieces of heart,
;   - bomb and arrow capacity at the level the thief sells up to this week (2, 4, 6),
;   - the week's sword, shield, mail and magic upgrades, and its bottles.
org $3F9600
WeekEnd_Check:
    php
    sep #$30
    phy
    lda.l Save_Tablets
    cmp.b #!tablets
    bne .no
    lda.l Joy1_HeldAXLR
    and.b #$30
    cmp.b #$30                      ; L + R
    beq .yes
    lda.l Save_MaxHealth
    if !week == 1
        cmp.b #8*8
    else
        sec
        sbc.l WeekStart_Hearts
        cmp.b #4*8
    endif
    bcc .no
    lda.l Save_BombLevel
    cmp.b #2*!week
    bcc .no
    lda.l Save_ArrowLevel
    cmp.b #2*!week
    bcc .no
    if !week == 1
        lda.l Save_Sword : cmp.b #1 : bcc .no           ; Fighter's Sword
        lda.l Save_Shield : cmp.b #1 : bcc .no          ; Small Shield
        !bottles = 1
    elseif !week == 2
        lda.l Save_Sword : cmp.b #2 : bcc .no           ; Tempered Sword
        lda.l Save_Shield : cmp.b #2 : bcc .no          ; Large Shield
        lda.l Save_Mail : cmp.b #1 : bcc .no            ; Blue Mail
        lda.l Save_HalfMagic : cmp.b #1 : bcc .no       ; 1/2 magic
        !bottles = 2
    else
        lda.l Save_Sword : cmp.b #3 : bcc .no           ; level 3 sword
        lda.l Save_Mail : cmp.b #2 : bcc .no            ; Red Mail
        !bottles = 3
    endif
    ldy.b #$00                      ; count the bottles
    lda.l Save_Bottles+0
    beq .bottle0
    iny
.bottle0:
    lda.l Save_Bottles+1
    beq .bottle1
    iny
.bottle1:
    lda.l Save_Bottles+2
    beq .bottle2
    iny
.bottle2:
    lda.l Save_Bottles+3
    beq .bottle3
    iny
.bottle3:
    cpy.b #!bottles
    bcc .no
.yes:
    ply
    plp
    sec
    rtl
.no:
    ply
    plp
    clc
    rtl

; After the week's ending pictures (Kernel_Exit_EndWeek): save, then reset into the next week.
org $00F09C
WeekEnd_StartNextWeek:
    sei
    sep #$30
    phk
    plb
    stz.w $4200
    stz.w $420C
    lda.b #!MINUTE_FIRST            ; the next week starts at :06
    sta.l Save_ClockMinute
    jsl Game_SaveToSRAM
    sep #$30
    lda.b #!WEEKSTATE_MAGIC
    sta.l WeekState_Magic
    lda.b #!week                    ; index of the next week
    sta.l WeekState_Week
    lda.b #!SKIP_INTRO              ; boot straight to the title screen
    sta.l WeekState_SkipIntro
    lda.b #$00
    sta.l WeekStart_Week            ; take new start-of-week values on the next boot
    %restart_console()
    assert pc() <= $00F11A
