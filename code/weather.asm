; Weather waits while someone follows Link
;
; Weeks 1 and 2 have a weather event (week 1 :21-:30, week 2 :10-:17) that changes the
; overworld's weather through a mode of its own. With the Timeless changes Zelda can be
; following Link at that time (originally she comes at :43), and the change then breaks the
; screen. Now, while anyone follows Link, the event waits; once they have been taken where
; they are going, it goes ahead if its time has not passed, with the weather the clock says
; (events that came while it waited are taken into account).
;
; The follower is the save byte ALttP keeps at $7EF3CC; AST moved its save data 2 bytes on,
; so here it is $7EF3CE (Zelda = 1; the game itself reads it there over 100 times).
; (v1.7 and v1.8 tested $7EF3CC and sprite $76, which is why the fix did not work.)
;
; The routine is in bank $0C of every week image (more than once in some; each copy is
; hooked). Its first instructions call Weather_WaitForFollower instead. The byte $11 before
; each copy is the "rts" its own tests branch to.

Save_Follower = $7EF3CE                 ; AST moved the save data 2 bytes on: ALttP's $7EF3CC

if !week == 1
    !weather1 = $0CD84C
    !weather2 = $0CF087
elseif !week == 2
    !weather1 = $0CE6F0
    !weather2 = $0CF087
elseif !week == 3
    !weather1 = $0CEA06
    !weather2 = $0CEA06
else
    !weather1 = $0CF087
    !weather2 = $0CF087
endif

macro weather_hook(addr)
    assert read1(<addr>-$11) == $60, "weather routine moved"
    assert read2(<addr>) == $0064 && read2(<addr>+2) == $10A5, "weather routine moved"
    org <addr>
        jsl Weather_WaitForFollower     ; was: stz.b $00 : lda.b $10
endmacro

%weather_hook(!weather1)
if !weather2 != !weather1
    %weather_hook(!weather2)
endif

org $3F9A00
Weather_WaitForFollower:                ; A, X and Y 16-bit; X = the event's slot
    lda.l Save_Follower
    and.w #$00FF
    bne .wait
    ; The weather has 4 steps (week 1: fog :21, rain :23, fog :30, clear :33; week 2: :10,
    ; :12, :17, :20), one event each, and each event moves the weather state ($04DB) one
    ; step (up in the weather's time, down after it). An event that waited stands for every
    ; step that came meanwhile, so set the state to the step before the right one here:
    ; the routine's one step then gives the weather the clock says (fog-not-rain otherwise).
    lda.w $02B2                         ; week x 2
    cmp.w #$0004
    bcs .go                             ; (weeks 3-4: no weather)
    phx                                 ; (the event's slot)
    tax
    lda.l $7FFFFF                       ; minute
    and.w #$00FF
    cmp.l .rain,x                       ; (long: the data bank is the routine's)
    bcc .before                         ; before the rain: 0 (-> fog)
    cmp.l .fog,x
    bcc .one                            ; rain's time: 1 (-> rain)
    cmp.l .clear,x
    bcs .one                            ; after: 1 (-> clear)
    lda.w #$0002                        ; fog's time again: 2 (-> fog)
    bra .set
.before:
    lda.w #$0000
    bra .set
.one:
    lda.w #$0001
.set:
    sta.w $04DB
    plx
.go:
    stz.b $00                           ; nobody follows: the weather routine as it was
    lda.b $10
    rtl
.wait:
    lda 1,s                             ; return to the "rts" $11 bytes before the routine
    sec                                 ; (the jsl stacked the address of its last byte,
    sbc.w #$0015                        ; routine+3): the event stays pending and is
    sta 1,s                             ; tried again next frame
    rtl
.rain:  dw $17, $0C                     ; weeks 1, 2 (the game's own table, bank $0C)
.fog:   dw $1E, $11
.clear: dw $21, $14
assert pc() <= $3F9B00
