; Boot: choose the week and map its 2 MiB image into the SA-1 ROM windows.
;
; The 8 MiB ROM holds the four week ROMs one after the other. Every week image starts with
; this same code (the reset vector points here in all four), and the SA-1 maps one week's
; image at a time, so to the game it looks like the original 2 MiB week ROM.

org $00FFFC
    dw Boot                         ; reset vector (emulation mode)

org $00F11A
Boot:
    sei
    clc
    xce
    sep #$30
    lda.b #$80
    sta.w SA1_BWRAM_WRITE           ; allow writes to BW-RAM (the save RAM)
    stz.w SA1_BWRAM_BANK

    ; X = the latest week the saved tablets allow (the first save slot): week 1 with none,
    ; week 2 with week 1's two tablets, and so on.
    ldx.b #$00
    lda.l Save1_Tablets
    and.b #!TABLETS_W1
    cmp.b #!TABLETS_W1
    bne .tablets_counted
    inx
    lda.l Save1_Tablets
    and.b #!TABLETS_W2
    cmp.b #!TABLETS_W2
    bne .tablets_counted
    inx
    lda.l Save1_Tablets
    and.b #!TABLETS_W3
    cmp.b #!TABLETS_W3
    bne .tablets_counted
    inx
.tablets_counted:

    ; Boot the week recorded when the last week ended, but never past what the tablets allow.
    ; Nothing recorded yet: week 1.
    lda.l WeekState_Magic
    cmp.b #!WEEKSTATE_MAGIC
    bne .first_week
    txa
    cmp.l WeekState_Week
    bcc .have_week
    lda.l WeekState_Week
    bra .have_week
.first_week:
    lda.b #$00
.have_week:
    pha

    ; First boot of this week: remember the save's capacity levels and hearts, so the
    ; week-end check can tell what was gained during the week (code/week_end.asm).
    ora.b #$C0
    cmp.l WeekStart_Week
    beq .snapshot_done
    sta.l WeekStart_Week
    lda.l Save1_BombLevel
    sta.l WeekStart_Bombs
    lda.l Save1_ArrowLevel
    sta.l WeekStart_Arrows
    lda.l Save1_MaxHealth
    sta.l WeekStart_Hearts
.snapshot_done:
    pla

    ; Map week n: blocks 2n and 2n+1
    asl a
    ora.b #!MMC_SELECT
    sta.w SA1_MMC_C
    sta.w SA1_MMC_E
    inc a
    sta.w SA1_MMC_D
    sta.w SA1_MMC_F
    jml Game_Reset                  ; the game's own reset code, now in the right week
    assert pc() <= $00F1A0
