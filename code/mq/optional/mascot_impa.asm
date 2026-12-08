; Mascot - Impa, Master Quest edition (all weeks)
;
; Original patch: Con/Tre
; Original files: ast_mascot/ast_link_impa.ips
;
; Link replaces the boy mascot, and Impa replaces the girl. The Master Quest ROMs already
; have Malon, so this also puts back everything of hers that Impa does not change.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. The graphics blocks are whole files.

if !opt_mascot_impa

org $188000    ; girl graphics: 0xC0000-0xC7000
    incbin "mq_mascot_impa/girl.chr"

org $249160    ; file select sprites, boy then girl: 0x121160-0x121260
    incbin "mq_mascot_impa/file_select.chr"

org $269160    ; game over sprites, boy then girl: 0x131160-0x131260
    incbin "mq_mascot_impa/game_over.chr"

org $248533
    lda.b #$1D                     ; was lda.b #$20

org $248539
    lda.b #$20                     ; was lda.b #$18

org $24853F
    lda.b #$23                     ; was lda.b #$1F

org $248545
    lda.b #$18                     ; was lda.b #$22

org $24864C
    ; was A9
    db $60

org $24864D
    ; was 21 8F E8 04 7F 60
    db $00,$00,$00,$00,$00,$00

org $2488F4
    nop #4                        ; was sta.l $7F04E8

org $248F10
    ; was $463D,$295C
    dw $599D,$6EB5

org $2492C3
    ; was 0C 17 07 1F 08 37 02 57 04 34 00 08 00 FF 00 7F 08 17 07 17 00 3D 00 7B 00 3C 00 08 00 C2 80 E4 20 30 10 1C 00 00 00 00 00 00 00 00 00 E0
    db $04,$17,$00,$1F,$08,$37,$02,$57,$04,$34,$00,$08,$00,$FF,$00,$77
    db $08,$10,$07,$17,$00,$3D,$00,$7B,$00,$3C,$00,$08,$00,$C2,$00,$E4
    db $20,$30,$10,$1C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$60

endif
