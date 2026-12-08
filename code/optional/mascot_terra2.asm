; Mascot - Terra 2 (all weeks)
;
; Original files: ast_mascot/terra/ast_link_terra2.ips
;
; Link replaces the boy mascot (the Satellaview player character), and Terra 2 replaces the girl.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. The graphics blocks are whole files.

if !opt_mascot_terra2

org $108000    ; boy (Link) graphics: 0x80000-0x87000
    incbin "mascot_link/boy.chr"

org $188000    ; girl graphics: 0xC0000-0xC7000
    incbin "mascot_terra2/girl.chr"

org $249160    ; file select sprites, boy then girl: 0x121160-0x121260
    incbin "mascot_terra2/file_select.chr"

org $269160    ; game over sprites, boy then girl: 0x131160-0x131260
    incbin "mascot_terra2/game_over.chr"

org $1BE334
    ; was B5 6E
    db $04,$15

org $1BE33A
    ; was $295C,$463D
    dw $3A6E,$5374

org $1BE352
    ; was B5 6E
    db $04,$15

org $1BE357
    ; replaces:
    ;   ror.b $5C,x
    ;   and.b #$3D
    ;   lsr.b $5C
    ror.b $6E,x
    dec a
    stz.b $53,x

org $1BE370
    ; was B5 6E
    db $04,$15

org $1BE375
    eor.b $6E                      ; was eor.b $5C
    dec a                          ; was and.w $463D,y
    stz.b $53,x

org $248521
    ; replaces:
    ;   lda.b #$19
    ;   sta.l $7F0420
    ;   lda.b #$22
    ;   sta.l $7F0422
    ;   lda.b #$29
    ;   sta.l $7F0424
    ;   lda.b #$1C
    jsr MascotTerra2_248640
    lda.b #$21
    sta.l $7F0424
    lda.b #$1E
    sta.l $7F0426
    nop #3
    lda.b #$26

org $248539
    lda.b #$1B                     ; was lda.b #$1D

org $248545
    lda.b #$24                     ; was lda.b #$1F

org $248640
    ; (free space)
MascotTerra2_248640:
    lda.b #$1F
    sta.l $7F0420
    lda.b #$1D
    sta.l $7F0422
    lda.b #$18
    sta.l $7F04E8
    rts

org $2487FC
    ; was 00 89
    db $F0,$88

org $2488F0
    ; (free space)
    sta.l $7F0426
    sta.l $7F04E8
    nop #8

org $248F10
    ; was $599D,$69C9,$3B68,$0A4A,$12EF,$463D,$1571
    dw $463D,$1504,$3B68,$3647,$237A,$5374,$3A6E

org $2492C3
    ; was 04 17 00 1F 08 37 02 57 04 34 00 08 00 FF 00 77 08 10 07 17 00 3D 00 7B 00 3C 00 08 00 C2 00 E4 20 30 10 1C 00 00 00 00 00 00 00 00 00 60
    db $0C,$17,$07,$1F,$08,$37,$02,$57,$04,$34,$00,$08,$00,$FF,$00,$7F
    db $08,$17,$07,$17,$00,$3D,$00,$7B,$00,$3C,$00,$08,$00,$C2,$80,$E4
    db $20,$30,$10,$1C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$E0

org $269283
    ; was 00 59 00 B5 00 AD 00 BA 00 84 00 F8 00 1F 00 31 10 67 26 CF 4A DB 52 F6 44 FC 78 F8 00 7C 38 86 44 BE 7C 82 40 BE 7C 8A 48 BE 7C 44 38 44 00 FA 40 C2 40 FE 40 C2 40 F6 40 C2 40 7C 38
    db $10,$59,$26,$B5,$4A,$AD,$52,$BA,$44,$84,$78,$F8,$00,$1F,$00,$21
    db $10,$41,$26,$85,$4A,$89,$52,$B2,$44,$84,$78,$F8,$00,$44,$38,$C2
    db $44,$C2,$7C,$C2,$40,$C2,$7C,$C2,$48,$C2,$7C,$7C,$38,$7C,$00,$BE
    db $00,$BE,$00,$BE,$00,$BE,$00,$BE,$00,$BE,$00,$44,$00

endif
