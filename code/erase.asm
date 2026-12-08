; Erasing the save outside week 1
;
; The file select's Erase clears the save but stays in the week that was running, so a new
; file made right away started in that week (week 3: at Link's house). Now erasing the save
; in weeks 2-4 restarts the console into week 1, at the title screen; the new file then
; starts at the beginning of week 1. (A reset did the same before, as Boot chooses the week
; from the save's tablets.)
;
; The erase routine (added by the translation, $24:8A4A) ends with a jump back to the file
; select; that jump now comes here.

if !week != 1
    ; (read4 sees the original week ROM: there the loop still writes $70:0000)
    assert read4($248A6A) == $7000009F && read1($248A75) == $5C, "erase routine moved"
    org $248A75
        jml Erase_RestartInWeek1        ; was jml (the file select)

    org $3F9840
    Erase_RestartInWeek1:
        sei
        sep #$30
        phk
        plb
        lda.b #!WEEKSTATE_MAGIC
        sta.l WeekState_Magic
        lda.b #$00
        sta.l WeekState_Week            ; week 1
        sta.l WeekStart_Week            ; take new start-of-week values on the next boot
        lda.b #!SKIP_INTRO              ; boot straight to the title screen
        sta.l WeekState_SkipIntro
        %restart_console()
        assert pc() <= $3F9FF0
endif
