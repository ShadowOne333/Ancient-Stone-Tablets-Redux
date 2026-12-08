; Timeless patch - the clock routine (the same in both versions of the patch)
;
; The game calls $00:F930 when the clock reaches a new minute, to store it. Originally the
; week ends when the minute reaches :56. The Timeless patch keeps the clock at :55 until
; the week's tablets are found (weeks 1-3) or Ganon is defeated (week 4).
; In weeks 1-3 the tablet test below is replaced by WeekEnd_Check (code/week_end.asm).

if !week != 4
    org $00F930
    Timeless_StoreMinute:           ; A = the new minute
        sep #$30
        sta.l Clock_Minute
        sta.l Save_ClockMinute
        sta.l $4004FF               ; minute in save RAM (was $7024FF)
        cmp.b #!MINUTE_END
        bcc .done
        lda.l Save_Tablets          ; :56 - all of this week's tablets?
        if !week == 1
            cmp.b #!TABLETS_W1
        elseif !week == 2
            cmp.b #!TABLETS_W2
        else
            cmp.b #!TABLETS_W3
        endif
        beq .next_week
        lda.b #!MINUTE_HOLD         ; no: stay at :55
        sta.l Clock_Minute
        sta.l Save_ClockMinute
        sta.l $4004FF
        bra .done
    .next_week:
        lda.b #!MINUTE_FIRST        ; yes: the next week starts at :06
        sta.l $4004FF
    .done:
        sta.l Save_ClockMinute
        if !opt_msu_dub
            jml Dub_StoreMinuteEnd  ; English dub MSU-1: starts the broadcast audio at :06
        else
            rep #$20
            rtl
        endif
else
    org $00F930
    Timeless_StoreMinute:
        sep #$30
        lda.l Clock_Minute
        sta.l Save_ClockMinute
        sta.l $4004FF               ; (was $7024FF)
        cmp.b #!MINUTE_END
        bcc .done
        lda.l Save_GanonState       ; :56 - Ganon defeated?
        cmp.b #$08
        beq .ganon_defeated
        lda.b #!MINUTE_HOLD         ; no: stay at :55
        sta.l Clock_Minute
        sta.l Save_ClockMinute
        sta.l $4004FF
        bra .store
    .ganon_defeated:
        lda.l $40035A               ; shield from the save (was $70235A)
        sta.l Save_Shield
        lda.b #!MINUTE_FIRST
        sta.l $4004FF
    .store:
        sta.l Save_ClockMinute
    .done:
        if !opt_msu_dub
            jml Dub_StoreMinuteEnd  ; English dub MSU-1: starts the broadcast audio at :06
        else
            rep #$20
            rtl
        endif
endif
