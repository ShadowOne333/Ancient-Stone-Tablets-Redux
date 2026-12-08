; Pot smashing (all weeks): "all swords" and "sword level 2+"
;
; Original patch: Con
; Original files: potsast/ast_pot_v2.ips
;
; Pots can be smashed with the sword. The original patch needs sword level 2 or higher;
; with !opt_pots_all any sword works (one byte, at the end).
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_pots_l2 || !opt_pots_all

org $01DB91
    ; replaces:
    ;   lda.w $0301
    ;   and.w #$0002
    ;   beq $DB8A
    jml Pots_1DF790|$800000
    nop #4

org $01DBD0
    ; replaces:
    ;   cmp.w #$4040
    ;   bne $DBEA
    jml Pots_1DF7C0|$800000
    nop

org $1DF790
    ; (free space)
Pots_1DF790:
    lda.w $0301
    and.w #$0002
    beq Pots_1DF79C
    jml.l $81DB99
Pots_1DF79C:
    lda.w $0354
    and.w #$0027
    bne Pots_1DF7A8
    jml.l $81DB8A
Pots_1DF7A8:
    lda.l $7EF359
    and.w #$00FF
    cmp.w #$0001
    bne Pots_1DF7B8
    jml.l $81DB8A
Pots_1DF7B8:
    jml.l $81DB99

org $1DF7C0
    ; (free space)
Pots_1DF7C0:
    cmp.w #$4040
    beq Pots_1DF7E9
    cmp.w #$1010
    bne Pots_1DF7E5
    pha
    lda.b $5D
    cmp.w #$1011
    bne Pots_1DF7E4
    lda.b $2F
    and.w #$00FF
    cmp.w #$0002
    bne Pots_1DF7E4
    lda.b $20
    sec
    sbc.w #$0002
    sta.b $20
Pots_1DF7E4:
    pla
Pots_1DF7E5:
    jml.l $81DBEA
Pots_1DF7E9:
    lda.w $0301
    and.w #$0002
    bne Pots_1DF7F5
    jml.l $81DB8A
Pots_1DF7F5:
    jml.l $81DBD5

; "All swords" version: the sword check accepts level 1
if !opt_pots_all
    org $1DF7AF : cmp.w #$0000             ; was cmp.w #$0001 (sword level 1 and up -> any)
endif

endif
