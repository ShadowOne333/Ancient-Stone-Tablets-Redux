; Timed events: the key events of each week are available from the start of the week.
;
; Left out by the "Original timed events" optional patch (!opt_original_events), which
; keeps every event at its original minute. Unlimited bombs, arrows and magic, fairies,
; rupee drops, sales, weather, the Golden Bee and similar events keep their original
; minutes either way.
;
; 1. The event table
;    Bank $0C holds, for each week, one 16-bit mask per minute (:00-:59). When the clock
;    reaches a new minute the game starts every event whose bit is set for that minute.
;    The table for week n is found through a pointer table, indexed by Week_Index2.
;    Every week image has all four tables; all four are changed.
;
;    Week 1: bit 9 Zelda rescue (:43), bit 10 Waterfall of Wishing heart piece (:34),
;            bit 13 mole (:44)
;    Week 2: bit 10 mushroom (:13), bit 13 mole (:47), bit 14 Bottle Man (:28)
;    Week 3: bit 13 mole (:44); the Golden Bee keeps its original :15-:20
;    Week 4: bit 13 mole (:34)

if !week == 1
    !EventTablePointers = $0CD62A
elseif !week == 2
    !EventTablePointers = $0CE4CE
elseif !week == 3
    !EventTablePointers = $0CE7E4
else
    !EventTablePointers = $0CEE65
endif

; set <mask> in the masks of minutes <first>-<last> of week <wk>'s table
macro event_minutes(wk, first, last, mask)
    !table #= $0C0000|read2(!EventTablePointers+((<wk>-1)*2))
    for minute = <first>..<last>+1
        org !table+(!minute*2)
        dw read2(!table+(!minute*2))|<mask>
    endfor
endmacro

    %event_minutes(1, !MINUTE_FIRST, !MINUTE_END, (1<<9)|(1<<10)|(1<<13))
    %event_minutes(2, !MINUTE_FIRST, !MINUTE_END, (1<<10)|(1<<13)|(1<<14))
    %event_minutes(3, !MINUTE_FIRST, !MINUTE_END, (1<<13))
    ;%event_minutes(3, !MINUTE_FIRST, $0E, (1<<13))	; Golden bee permanent
    ;%event_minutes(3, $0F, !MINUTE_END, (1<<10)|(1<<13))	; Golden Bee permanent
    %event_minutes(4, !MINUTE_FIRST, !MINUTE_END, (1<<13))

; 2. Clock checks in the code (LDA Clock_Minute : CMP #minute)
;    The minigame thieves, the Bottle Man and the Priest check the minute themselves.
;    Their code is in every week image (the week decides which one appears).

if !week == 1
    !Minigame1 = $1FCA7F
    !Minigame2 = $1FCBD7
    !SlotGame  = $1FCD7D
    !BottleMan1 = $1FD152
    !BottleMan2 = $1FD2A5
elseif !week == 2
    !Minigame1 = $1FD02D
    !Minigame2 = $1FD185
    !SlotGame  = $1FD32B
    !BottleMan1 = $1FD700
    !BottleMan2 = $1FD853
elseif !week == 3
    !Minigame1 = $1FD771
    !Minigame2 = $1FD8C9
    !SlotGame  = $1FDA6F
    !BottleMan1 = $1FDE44
    !BottleMan2 = $1FDF97
else
    !Minigame1 = $1FD225
    !Minigame2 = $1FD37D
    !SlotGame  = $1FD523
    !BottleMan1 = $1FD8F8
    !BottleMan2 = $1FDA4B
endif

org $0582D4 : cmp.b #!MINUTE_FIRST     ; pot-smashing minigame (week 1), was :45
org !Minigame1 : cmp.b #!MINUTE_FIRST  ; bomb-throwing / archery minigame (weeks 2, 3), was :45
org !Minigame2 : cmp.b #!MINUTE_FIRST  ; bomb-throwing / archery minigame (weeks 2, 3), was :45
org !SlotGame : cmp.b #!MINUTE_FIRST   ; slot machine minigame (week 4), was :35
org !BottleMan1 : cmp.b #!MINUTE_FIRST ; Bottle Man (week 2), was :28
org !BottleMan2 : cmp.b #!MINUTE_FIRST ; Bottle Man (week 2), was :28
org $05FC60 : cmp.b #!MINUTE_FIRST     ; Priest in the river (week 3), was :24
org $05FDE3 : cmp.b #!MINUTE_FIRST     ; Priest in the river (week 3), was :24
; Disabled since this one should still be timed even in Redux
;org $1EDD20 : cmp.b #$FF               ; Golden Bee (week 3) no longer leaves at :20

; 3. Week 4: Zelda's telepathic call about the Silver Arrows comes at :48. It now comes as soon
;    as all eight tablets are collected: these minute reads go through Week4_ClockForZeldaCall.
if !week == 4
    org $00F09C
    Week4_ClockForZeldaCall:        ; A (8-bit) = the minute, or :48 once all tablets are found
        lda.l Save_Tablets
        cmp.b #!TABLETS_W4
        bne .minute
        lda.l Clock_Minute
        cmp.b #$30
        bcs .done
        lda.b #$30
        rtl
    .minute:
        lda.l Clock_Minute
    .done:
        rtl

    org $05F8E4 : jsl Week4_ClockForZeldaCall   ; was lda.l Clock_Minute
    org $05F944 : jsl Week4_ClockForZeldaCall
    org $09A2A5 : jsl Week4_ClockForZeldaCall
    org $208038 : jsl Week4_ClockForZeldaCall
    org $208662 : jsl Week4_ClockForZeldaCall
endif
