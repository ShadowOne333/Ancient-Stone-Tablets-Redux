; Week 4: the week ends after Ganon is defeated.
;
; Once Ganon is defeated the clock jumps to :55 with at most 10 seconds left in the minute,
; so the Timeless routine moves on to :56 and the game plays the ending pictures. After
; the ending the game continues.

; In the clock tick: frames left in the current minute
org $00F8E7
    jsl Week4_FramesLeft            ; was lda.l Clock_FramesLeft

org $3F9600
Week4_FramesLeft:                   ; A (16-bit) = frames left in this minute
    lda.l Save_GanonState
    and.w #$00FF
    cmp.w #$0008                    ; Ganon defeated?
    bne .normal
    sep #$20
    lda.l Clock_Minute
    cmp.b #!MINUTE_END
    bcs .normal8                    ; already past :55
    lda.b #!MINUTE_HOLD
    sta.l Clock_Minute
    rep #$20
    lda.l Clock_FramesLeft
    cmp.w #601                      ; at most 10 seconds
    bcc .done
    lda.w #601
.done:
    rtl
.normal8:
    rep #$20
.normal:
    lda.l Clock_FramesLeft
    rtl
