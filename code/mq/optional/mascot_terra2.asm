; Mascot - Terra 2, Master Quest edition (all weeks)
;
; Original files: ast_mascot/terra/ast_link_terra2.ips
;
; Link replaces the boy mascot, and Terra 2 replaces the girl. The Master Quest ROMs already
; have Malon, so this also puts back everything of hers that Terra 2 does not change.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. The graphics blocks are whole files.

if !opt_mascot_terra2

org $188000    ; girl graphics: 0xC0000-0xC7000
    incbin "mq_mascot_terra2/girl.chr"

org $249160    ; file select sprites, boy then girl: 0x121160-0x121260
    incbin "mq_mascot_terra2/file_select.chr"

org $269160    ; game over sprites, boy then girl: 0x131160-0x131260
    incbin "mq_mascot_terra2/game_over.chr"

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

org $248533
    lda.b #$26                     ; was lda.b #$20

org $248539
    lda.b #$1B                     ; was lda.b #$18

org $24853F
    lda.b #$24                     ; was lda.b #$1F

org $248545
    lda.b #$24                     ; was lda.b #$22

org $24864D
    ; was 21
    db $18

org $248F12
    ; was 5C 29
    db $04,$15

org $248F1A
    ; was $463D,$1571
    dw $5374,$3A6E

org $2692A0
    ; was $387C,$4486,$7CBE,$4082,$7CBE,$488A,$7CBE,$3844,$0044,$40FA,$40C2,$40FE,$40C2,$40F6,$40C2,$387C
    dw $3844,$44C2,$7CC2,$40C2,$7CC2,$48C2,$7CC2,$387C
    dw $007C,$00BE,$00BE,$00BE,$00BE,$00BE,$00BE,$0044

endif
