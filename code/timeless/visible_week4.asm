; Timeless, clock visible - week 4: the rest of the patch (see timeless.asm).

; week 4: what happens when Ganon is defeated
org $208B97
    ; replaces:
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   nop
    ;   cmp.b #$38
    ;   bcc $8BCB
    ;   lda.l $7EF340
    ;   cmp.b #$03
    ;   bne $8BB1
    ;   lda.b #$01
    ;   bra $8BB7
    ;   cmp.b #$04
    ;   bne $8BBB
    ;   lda.b #$02
    ;   sta.l $7EF340
    ;   lda.b #$00
    ;   sta.l $7000B5
    ;   sta.l $7EF2C3
    ;   lda.b #$01
    ;   jsl.l $A08BF3
    ;   plp
    ;   jsl.l $80F930
    ;   rtl
    ;   brk #$00
    lda.l $7EF0B5
    cmp.b #$08
    bne Timeless_W4_8BCD
    lda.l $7FFFFF
    cmp.b #$38
    bcc Timeless_W4_8BCD
    lda.l $7EF340
    cmp.b #$03
    bne Timeless_W4_8BB3
    lda.b #$01
    bra Timeless_W4_8BB9
Timeless_W4_8BB3:
    cmp.b #$04
    bne Timeless_W4_8BBD
    lda.b #$02
Timeless_W4_8BB9:
    sta.l $7EF340
Timeless_W4_8BBD:
    lda.b #$00
    sta.l $4000B5
    sta.l $7EF2C3
    lda.b #$01
    sta.l $7EF3CE
Timeless_W4_8BCD:
    plp
    jsl.l $80F930
    rtl

; status bar tile map (bank $38 copy)
org $3886B8
    ; was 00 CB 80 CB
    dw $9000,$9000

