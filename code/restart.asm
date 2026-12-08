; Restarting the console from the game (a week has ended, or the save was erased outside
; week 1): forced blank, the sound program back to its boot ROM, then Boot (code/boot.asm),
; which maps the week WeekState_Week asks for. Interrupts off, A and X 8-bit.

macro restart_console()
    stz.w $4200
    stz.w $420C
    lda.b #$80
    sta.w $2100                     ; forced blank
    lda.b #$FF                      ; ask the sound program to return to the boot ROM
    sta.w $2140
    rep #$10
    ldx.w #$0000
?wait_apu:                          ; wait for $AA/$BB (the SPC700 boot ROM is ready), with a timeout
    lda.w $2140
    cmp.b #$AA
    bne ?not_yet
    lda.w $2141
    cmp.b #$BB
    beq ?ready
?not_yet:
    dex
    bne ?wait_apu
?ready:
    sep #$30
    jml Boot
endmacro
