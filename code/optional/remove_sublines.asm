; Remove sublines (all weeks)
;
; Turns off the Sublines patch (by Conn, already part of the week ROMs): the subtitles of
; the original broadcast's spoken lines at the bottom of the screen. The week endings (the
; slides with the ending story, then the next week) stay as they are.
;
; Conn's English dub MSU-1 patch switches the sublines off with these bytes and three more
; (its enable_sublines patch puts them back); they are those of the Japanese original. The
; other three also skip the week endings, which here would leave the week on its last screen,
; so they are left out: $1C:CB51 (jsr.w $D210: save, ending slides, next week), $1C:CC22
; (jml $A68000) and, in week 4, $1C:CBC1 (jsr.w $D220: the ending after Ganon).

if !opt_remove_sublines

; Sublines' drawing routine returns at once
org $388184
    sep #$20                    ; (was the start of its code)
    rtl

if !week != 4
    org $0285C4
        db $10,$0E,$0C,$03,$E8,$08  ; was $00,$00,$00,$00,$00,$03
endif

endif
