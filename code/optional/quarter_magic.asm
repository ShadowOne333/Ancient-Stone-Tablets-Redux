; 1/4 magic meter (weeks 2-4)
;
; Original patch: Con
; Original files: ast_l3meter/w2_l2meter.ips, W3_l2meter.ips, w4_l2meter.ips
;
; The magic upgrade halves magic use again, to 1/4.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_quarter_magic

if !week == 2
    org $229170
        ; (free space)
    QuarterMagic_W2_229170:
        lda.l $7EF37D
        inc a
        sta.l $7EF37D
        sta.l $40037D
        lda.b #$01
        sta.l $7EF33E
        sta.l $40033E
        rtl

endif

if !week == 2 || !week == 3 || !week == 4
    org $05DF88
        ; was 7D
        db $3E

    org $05E059
        ; replaces:
        ;   lda.b #$01
        ;   sta.l $7EF37D
        jsl.l $A29170
        nop #2

endif

if !week == 3
    org $0281B0
        jsl QuarterMagic_W3_229100|$800000 ; was jsl.l $8EAF6D

    org $05FCF2
        jsl QuarterMagic_W3_229000|$800000 ; was sta.l $7EF3CE

    org $229000
        ; (free space)
    QuarterMagic_W3_229000:
        lda.l $7EF3CE
        cmp.b #$09
        beq QuarterMagic_W3_22900F
        lda.b #$00
        sta.l $7EF3CE
        rtl
    QuarterMagic_W3_22900F:
        lda.b #$00
        sta.l $7EF3CE
        lda.l $7EF37D
        inc a
        sta.l $7EF37D
        sta.l $40037D
        cmp.b #$02
        beq QuarterMagic_W3_229027
        rtl
    QuarterMagic_W3_229027:
        lda.w $4212
        and.b #$80
        bne QuarterMagic_W3_229027
    QuarterMagic_W3_22902E:
        lda.w $4212
        and.b #$80
        beq QuarterMagic_W3_22902E
        lda.b #$70
        sta.w $4302
        lda.b #$90
        sta.w $4303
        lda.b #$A2
        sta.w $4304
        lda.b #$B8
        sta.w $2116
        lda.b #$77
        sta.w $2117
        lda.b #$18
        sta.w $4301
        lda.b #$10
        sta.w $4305
        lda.b #$01
        sta.w $4300
        sta.w $420B
        rtl

    org $229100
        ; (free space)
    QuarterMagic_W3_229100:
        lda.l $7EF37D
        cmp.b #$02
        beq QuarterMagic_W3_22910D
        jsl.l $8EAF6D
        rtl
    QuarterMagic_W3_22910D:
        lda.w $4212
        and.b #$80
        bne QuarterMagic_W3_22910D
    QuarterMagic_W3_229114:
        lda.w $4212
        and.b #$80
        beq QuarterMagic_W3_229114
        lda.b #$70
        sta.w $4302
        lda.b #$90
        sta.w $4303
        lda.b #$A2
        sta.w $4304
        lda.b #$B8
        sta.w $2116
        lda.b #$77
        sta.w $2117
        lda.b #$18
        sta.w $4301
        lda.b #$10
        sta.w $4305
        lda.b #$01
        sta.w $4300
        sta.w $420B
        jsl.l $8EAF6D
        rtl

    org $229170
        ; (free space)
    QuarterMagic_W3_229170:
        lda.l $7EF37D
        inc a
        sta.l $7EF37D
        sta.l $40037D
        lda.b #$01
        sta.l $7EF33E
        sta.l $40033E
        lda.l $7EF37D
        cmp.b #$02
        bne QuarterMagic_W3_229193
        jsl QuarterMagic_W3_229027|$800000
    QuarterMagic_W3_229193:
        rtl

    org $3CD84B
        ; was 0F 25 1E 1A 2C 1E FF 1C 28 27 2D 22 27 2E 1E FF 2D 28 FF 1D 28 FF 32 28 2E 2B F9 1B 1E 2C 2D
        db $00,$2C,$FF,$2B,$1E,$30,$1A,$2B,$1D,$FF,$08,$FF,$22,$27,$1C,$2B
        db $1E,$1A,$2C,$1E,$FF,$32,$28,$2E,$2B,$F9,$26,$1A,$20,$22,$1C

endif

if !week == 3 || !week == 4
    org $229070
        db $40,$40,$B8,$F8,$64,$FC,$C7,$FF,$A6,$FF,$82,$FF,$E6,$FF,$FF,$FF

endif

if !week == 4
    org $0281B0
        jsl QuarterMagic_W4_229000|$800000 ; was jsl.l $8EAF6D

    org $229000
        ; (free space)
    QuarterMagic_W4_229000:
        lda.l $7EF37D
        cmp.b #$02
        beq QuarterMagic_W4_22900D
        jsl.l $8EAF6D
        rtl
    QuarterMagic_W4_22900D:
        lda.w $4212
        and.b #$80
        bne QuarterMagic_W4_22900D
    QuarterMagic_W4_229014:
        lda.w $4212
        and.b #$80
        beq QuarterMagic_W4_229014
        lda.b #$70
        sta.w $4302
        lda.b #$90
        sta.w $4303
        lda.b #$A2
        sta.w $4304
        lda.b #$B8
        sta.w $2116
        lda.b #$77
        sta.w $2117
        lda.b #$18
        sta.w $4301
        lda.b #$10
        sta.w $4305
        lda.b #$01
        sta.w $4300
        sta.w $420B
        jsl.l $8EAF6D
        rtl

    org $229100
        ; (free space)
        lda.l $7EF3CE
        cmp.b #$09
        beq QuarterMagic_W4_22910F
        lda.b #$00
        sta.l $7EF3CE
        rtl
    QuarterMagic_W4_22910F:
        lda.b #$00
        sta.l $7EF3CE
        lda.l $7EF37D
        inc a
        sta.l $7EF37D
        sta.l $40037D
        cmp.b #$02
        beq QuarterMagic_W4_229127
        rtl
    QuarterMagic_W4_229127:
        lda.w $4212
        and.b #$80
        bne QuarterMagic_W4_229127
    QuarterMagic_W4_22912E:
        lda.w $4212
        and.b #$80
        beq QuarterMagic_W4_22912E
        lda.b #$70
        sta.w $4302
        lda.b #$90
        sta.w $4303
        lda.b #$A2
        sta.w $4304
        lda.b #$B8
        sta.w $2116
        lda.b #$77
        sta.w $2117
        lda.b #$18
        sta.w $4301
        lda.b #$10
        sta.w $4305
        lda.b #$01
        sta.w $4300
        sta.w $420B
        rtl

    org $229170
        ; (free space)
    QuarterMagic_W4_229170:
        lda.l $7EF37D
        inc a
        sta.l $7EF37D
        sta.l $40037D
        lda.b #$01
        sta.l $7EF33E
        sta.l $40033E
        lda.l $7EF37D
        cmp.b #$02
        bne QuarterMagic_W4_229193
        jsl QuarterMagic_W4_229127|$800000
    QuarterMagic_W4_229193:
        rtl

endif

endif
