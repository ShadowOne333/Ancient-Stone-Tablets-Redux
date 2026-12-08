; Mascot - Impa (all weeks)
;
; Original patch: Con/Tre
; Original files: ast_mascot/ast_link_impa.ips
;
; Link replaces the boy mascot (the Satellaview player character), and Impa replaces the girl.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. The graphics blocks are whole files.

if !opt_mascot_impa

org $108000    ; boy (Link) graphics: 0x80000-0x87000
    incbin "mascot_link/boy.chr"

org $188000    ; girl graphics: 0xC0000-0xC7000
    incbin "mascot_impa/girl.chr"

org $249160    ; file select sprites, boy then girl: 0x121160-0x121260
    incbin "mascot_impa/file_select.chr"

org $269160    ; game over sprites, boy then girl: 0x131160-0x131260
    incbin "mascot_impa/game_over.chr"

org $248521
    ; replaces:
    ;   lda.b #$19
    ;   sta.l $7F0420
    ;   lda.b #$22
    ;   sta.l $7F0422
    ;   lda.b #$29
    ;   sta.l $7F0424
    ;   lda.b #$1C
    jsr MascotImpa_248640
    lda.b #$21
    sta.l $7F0424
    lda.b #$1E
    sta.l $7F0426
    nop #3
    lda.b #$1D

org $248539
    lda.b #$20                     ; was lda.b #$1D

org $24853F
    lda.b #$23                     ; was lda.b #$24

org $248545
    lda.b #$18                     ; was lda.b #$1F

org $248640
    ; (free space)
MascotImpa_248640:
    lda.b #$1F
    sta.l $7F0420
    lda.b #$1D
    sta.l $7F0422
    rts

org $2487FC
    ; was 00 89
    db $F0,$88

org $2488F0
    ; (free space)
    sta.l $7F0426
    nop #12

org $248F12
    ; was $69C9,$3B68,$0A4A,$12EF
    dw $6EB5,$3B68,$3647,$237A

org $269283
    ; was 00 59 00 B5 00 AD 00 BA 00 84 00 F8 00 1F 00 31 10 67 26 CF 4A DB 52 F6 44 FC
    db $10,$59,$26,$B5,$4A,$AD,$52,$BA,$44,$84,$78,$F8,$00,$1F,$00,$21
    db $10,$41,$26,$85,$4A,$89,$52,$B2,$44,$84

endif
