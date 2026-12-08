; Hurricane spin (week 4)
;
; Original patch: Con
; Original files: ast_hurricane/w4_hurricane.ips
;
; Adds the Hurricane Spin sword technique in week 4.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_hurricane

if !week == 4
    org $07A839
        ; replaces:
        ;   stz.b $67
        ;   jsl.l $87E257
        ;   jsr.w $B7BE
        ;   lda.b #$03
        ;   sta.b $5D
        jsr Hurricane_W4_07F7D0
        nop #3
        jsr.w $B7BE
        jsl Hurricane_W4_24F0C0|$800000

    org $07A88A
        ; replaces:
        ;   lda.b #$00
        ;   sta.b $5D
        jsl Hurricane_W4_24F030|$800000

    org $07F7D0
        ; (free space)
    Hurricane_W4_07F7D0:
        lda.l $7F5008
        cmp.b #$01
        bne Hurricane_W4_07F7EA
        lda.b #$90
        sta.b $3C
        lda.b $F0
        and.b #$0F
        sta.b $67
        jsr.w $B646
        jsr.w $D06F
        bra Hurricane_W4_07F7EC
    Hurricane_W4_07F7EA:
        stz.b $67
    Hurricane_W4_07F7EC:
        jsl.l $87E257
        rts

    org $24F030
        ; (free space)
    Hurricane_W4_24F030:
        lda.b $5D
        cmp.b #$03
        beq Hurricane_W4_24F03B
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F03B:
        lda.b #$00
        sta.l $7F5008
        lda.l $7EF359
        cmp.b #$04
        beq Hurricane_W4_24F04E
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F04E:
        lda.b $F0
        and.b #$F0
        cmp.b #$80
        beq Hurricane_W4_24F05B
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F05B:
        lda.w $0341
        cmp.b #$01
        bne Hurricane_W4_24F067
        lda.b #$04
        sta.b $5D
        rtl
    Hurricane_W4_24F067:
        lda.w $037B
        cmp.b #$00
        beq Hurricane_W4_24F073
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F073:
        lda.w $0375
        cmp.b #$13
        beq Hurricane_W4_24F07F
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F07F:
        lda.b $4D
        cmp.b #$00
        beq Hurricane_W4_24F08A
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F08A:
        lda.l $7EF37D
        tax
        lda.l $86E6A3,x
        sta.b $00
        jmp Hurricane_W4_24F0E2

    org $24F098
        db $EA

    org $24F099
        ; (free space)
    Hurricane_W4_24F099:
        sec
        sbc.b $00
        bpl Hurricane_W4_24F0A8
        lda.b #$3C
        sta.w $012E
    Hurricane_W4_24F0A3:
        lda.b #$00
        sta.b $5D
        rtl
    Hurricane_W4_24F0A8:
        sta.l $7EF370
        lda.b #$03
        sta.b $5D
        lda.b #$01
        sta.l $7F5008
        rtl

    org $24F0B7
        db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

    org $24F0C0
        ; (free space)
    Hurricane_W4_24F0C0:
        lda.b $5D
        cmp.b #$00
        bne Hurricane_W4_24F0CB
        lda.b #$03
        sta.b $5D
        rtl
    Hurricane_W4_24F0CB:
        cmp.b #$03
        bne Hurricane_W4_24F0D4
        lda.b #$03
        sta.b $5D
        rtl
    Hurricane_W4_24F0D4:
        cmp.b #$1E
        bne Hurricane_W4_24F0DD
        lda.b #$1E
        sta.b $5D
        rtl
    Hurricane_W4_24F0DD:
        lda.b #$80
        sta.b $3A
        rtl
    Hurricane_W4_24F0E2:
        lda.b $6C
        beq Hurricane_W4_24F0E9
        jmp Hurricane_W4_24F0A3
    Hurricane_W4_24F0E9:
        lda.l $7EF370
        jmp Hurricane_W4_24F099

    org $3CEA06
        ; was 00 25 25 FF 28 1F FF 22 2D 2C FF 29 28 30 1E 2B FF 22 2C F9 1F 25 28 30 22 27 20 FF 2D 21 2B 28 2E 20 21 FF 32 28 2E
        db $07,$28,$25,$1D,$FF,$01,$FF,$30,$21,$22,$25,$1E,$FF,$2C,$29,$22
        db $27,$27,$22,$27,$20,$FF,$1F,$28,$2B,$F9,$2D,$21,$1E,$FF,$21,$2E
        db $2B,$2B,$22,$1C,$1A,$27,$1E

endif

endif
