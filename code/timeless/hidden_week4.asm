; Timeless, clock hidden - week 4: the rest of the patch (see timeless.asm).

; minute change: no chime (sound effect 0 instead of 6)
org $008AB2
    lda.b #$00                    ; was lda.b #$06

; status bar drawing (clock digits / magic meter position)
org $0AD642
    lda.w #$207F                  ; was lda.w #$648B
    sta.w $16CA
    lda.w #$207F                  ; was lda.w #$2521
    sta.w $16CC
    lda.w #$207F                  ; was lda.w #$2522
    sta.w $16CE
    lda.w #$207F                  ; was lda.w #$248B

; status bar drawing (clock digits / magic meter position)
org $0AD742
    nop #3                        ; was sta.w $170A
    lda.w $E76B,y
    nop #3                        ; was sta.w $174A

; status bar drawing (clock digits / magic meter position)
org $0AD756
    nop #3                        ; was sta.w $170C
    lda.w $E76B,y
    nop #3                        ; was sta.w $174C

; status bar drawing (clock digits / magic meter position)
org $0AD76A
    nop #3                        ; was sta.w $1710
    lda.w $E76B,y
    nop #3                        ; was sta.w $1750

; status bar drawing (clock digits / magic meter position)
org $0AD77E
    nop #3                        ; was sta.w $1712
    lda.w $E76B,y
    nop #3                        ; was sta.w $1752

; status bar drawing (clock digits / magic meter position)
org $0AD78F
    nop #3                        ; was sta.w $170E

; status bar drawing (clock digits / magic meter position)
org $0AD79A
    nop #3                        ; was sta.w $170E
    nop #3                        ; was sta.w $174E

; status bar drawing (clock digits / magic meter position)
org $0AE863
    sta.l $7EC78C                 ; was sta.l $7EC884
    lda.w #$28F7
    sta.l $7EC78E                 ; was sta.l $7EC886

; status bar drawing (clock digits / magic meter position)
org $0AE880
    sta.l $7EC7D2                 ; was sta.l $7EC8CA
    lda.w $ECE9,x
    sta.l $7EC7D0                 ; was sta.l $7EC8C8
    lda.w $ECEB,x
    sta.l $7EC7CE                 ; was sta.l $7EC8C6
    lda.w $ECED,x
    sta.l $7EC7CC                 ; was sta.l $7EC8C4

; status bar drawing (clock digits / magic meter position)
org $0AE9A3
    nop #4                        ; was sta.l $7EC7CA
    lda.w $E76B,y
    nop #4                        ; was sta.l $7EC80A

; status bar drawing (clock digits / magic meter position)
org $0AE9B9
    nop #4                        ; was sta.l $7EC7CC
    lda.w $E76B,y
    nop #4                        ; was sta.l $7EC80C

; status bar drawing (clock digits / magic meter position)
org $0AE9CF
    nop #4                        ; was sta.l $7EC7D0
    lda.w $E76B,y
    nop #4                        ; was sta.l $7EC810

; status bar drawing (clock digits / magic meter position)
org $0AE9E5
    nop #4                        ; was sta.l $7EC7D2
    lda.w $E76B,y
    nop #4                        ; was sta.l $7EC812

; status bar drawing (clock digits / magic meter position)
org $0AE9F8
    nop #4                        ; was sta.l $7EC7CE

; status bar drawing (clock digits / magic meter position)
org $0AEA04
    nop #4                        ; was sta.l $7EC7CE
    nop #4                        ; was sta.l $7EC80E

; status bar tile map
org $0AED78
    ; was 3C 8B 68 21 25 22 25 8B 28 7F 20 7F 20 88
    dw $503C,$5628,$56A8,$56A8,$56A8,$50A8,$8868

; status bar tile map
org $0AEDB8
    ; was 3C 7F 20 7F 20 7F 20 7F 20 7F 20 7F 20 7F
    dw $543C,$F528,$F53C,$F53C,$F53C,$543C,$7F60

; status bar tile map
org $0AEDF8
    ; was 3C 7F 20 7F 20 7F 20 7F 20 7F 20 7F 20 A7
    dw $503C,$56A8,$5628,$5628,$5628,$5028,$A7E8

; status bar tile map
org $0AEE70
    ; was 20 50 28 56 A8 56 A8 56 A8 56 A8 50 68 7F
    dw $7F20,$7F20,$7F20,$7F20,$7F20,$7F20,$7F20

; status bar tile map
org $0AEEB0
    ; was 20 54 28 5E 30 5E 30 4C 30 FE 30 54 60 7F
    dw $7F20,$7F20,$7F20,$7F20,$7F20,$7F20,$7F20

; status bar tile map
org $0AEEF0
    ; was 20 50 A8 56 28 56 28 56 28 56 28 50 E8 40
    dw $7F20,$7F20,$7F20,$7F20,$7F20,$7F20,$4020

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

