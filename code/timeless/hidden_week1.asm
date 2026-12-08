; Timeless, clock hidden - week 1: the rest of the patch (see timeless.asm).

; minute change: no chime (sound effect 0 instead of 6)
org $008AB2
    lda.b #$00                    ; was lda.b #$06

; status bar drawing (clock digits / magic meter position)
org $0AD644
    lda.w #$207F                  ; was lda.w #$648B
    sta.w $16CA
    lda.w #$207F                  ; was lda.w #$2521
    sta.w $16CC
    lda.w #$207F                  ; was lda.w #$2522
    sta.w $16CE
    lda.w #$207F                  ; was lda.w #$248B

; status bar drawing (clock digits / magic meter position)
org $0AD744
    nop #3                        ; was sta.w $170A
    lda.w $E76D,y
    nop #3                        ; was sta.w $174A

; status bar drawing (clock digits / magic meter position)
org $0AD758
    nop #3                        ; was sta.w $170C
    lda.w $E76D,y
    nop #3                        ; was sta.w $174C

; status bar drawing (clock digits / magic meter position)
org $0AD76C
    nop #3                        ; was sta.w $1710
    lda.w $E76D,y
    nop #3                        ; was sta.w $1750

; status bar drawing (clock digits / magic meter position)
org $0AD780
    nop #3                        ; was sta.w $1712
    lda.w $E76D,y
    nop #3                        ; was sta.w $1752

; status bar drawing (clock digits / magic meter position)
org $0AD791
    nop #3                        ; was sta.w $170E

; status bar drawing (clock digits / magic meter position)
org $0AD79C
    nop #3                        ; was sta.w $170E
    nop #3                        ; was sta.w $174E

; status bar drawing (clock digits / magic meter position)
org $0AE865
    sta.l $7EC78C                 ; was sta.l $7EC884
    lda.w #$28F7
    sta.l $7EC78E                 ; was sta.l $7EC886

; status bar drawing (clock digits / magic meter position)
org $0AE882
    sta.l $7EC7D2                 ; was sta.l $7EC8CA
    lda.w $ECEB,x
    sta.l $7EC7D0                 ; was sta.l $7EC8C8
    lda.w $ECED,x
    sta.l $7EC7CE                 ; was sta.l $7EC8C6
    lda.w $ECEF,x
    sta.l $7EC7CC                 ; was sta.l $7EC8C4

; status bar drawing (clock digits / magic meter position)
org $0AE9A5
    nop #4                        ; was sta.l $7EC7CA
    lda.w $E76D,y
    nop #4                        ; was sta.l $7EC80A

; status bar drawing (clock digits / magic meter position)
org $0AE9BB
    nop #4                        ; was sta.l $7EC7CC
    lda.w $E76D,y
    nop #4                        ; was sta.l $7EC80C

; status bar drawing (clock digits / magic meter position)
org $0AE9D1
    nop #4                        ; was sta.l $7EC7D0
    lda.w $E76D,y
    nop #4                        ; was sta.l $7EC810

; status bar drawing (clock digits / magic meter position)
org $0AE9E7
    nop #4                        ; was sta.l $7EC7D2
    lda.w $E76D,y
    nop #4                        ; was sta.l $7EC812

; status bar drawing (clock digits / magic meter position)
org $0AE9FA
    nop #4                        ; was sta.l $7EC7CE

; status bar drawing (clock digits / magic meter position)
org $0AEA06
    nop #4                        ; was sta.l $7EC7CE
    nop #4                        ; was sta.l $7EC80E

; status bar tile map
org $0AED7A
    ; was 3C 8B 68 21 25 22 25 8B 28 7F 20 7F 20 88
    dw $503C,$5628,$56A8,$56A8,$56A8,$50A8,$8868

; status bar tile map
org $0AEDBA
    ; was 3C 7F 20 7F 20 7F 20 7F 20 7F 20 7F 20 7F
    dw $543C,$F528,$F53C,$F53C,$F53C,$543C,$7F60

; status bar tile map
org $0AEDFA
    ; was 3C 7F 20 7F 20 7F 20 7F 20 7F 20 7F 20 A7
    dw $503C,$56A8,$5628,$5628,$5628,$5028,$A7E8

; status bar tile map
org $0AEE72
    ; was 20 50 28 56 A8 56 A8 56 A8 56 A8 50 68 7F
    dw $7F20,$7F20,$7F20,$7F20,$7F20,$7F20,$7F20

; status bar tile map
org $0AEEB2
    ; was 20 54 28 5E 30 5E 30 4C 30 FE 30 54 60 7F
    dw $7F20,$7F20,$7F20,$7F20,$7F20,$7F20,$7F20

; status bar tile map
org $0AEEF2
    ; was 20 50 A8 56 28 56 28 56 28 56 28 50 E8 40
    dw $7F20,$7F20,$7F20,$7F20,$7F20,$7F20,$4020

; status bar tile map (bank $38 copy)
org $3886B6
    ; was 00 90 00 C5 80 C5 00 C6
    dw $C500,$9000,$9000,$9000

