; English dub MSU-1 - changes in the game's own banks (all weeks; generated, see msu_dub.asm)
;
; Converted from Conn's ast_w1-4_msu1.ips. Changes inside the pictures, the vectors, the
; intro hook and the clock routine are in msu_dub.asm. As in code/bwram, the patch's save
; RAM addresses ($70:xxxx) point to BW-RAM ($40:0000-$1FFF). Where Conn wiped code he no
; longer uses with $00, the old (now unreachable) bytes are left as they were.
; MSU-1 track numbers are !Dub_Track+n: week w uses tracks 10*(w-1)+1 and up.

if !opt_msu_dub

; addresses in the game that the code below branches to
Dub_x028548 = $028548
Dub_x2080BC = $2080BC

org $00895F
    lda.b #$FD                     ; was lda.b #$FC

org $008969
    ; replaces:
    ;   sta.b $02
    ;   sei
    jsr Dub_00F9D0

org $00DC41
    nop #4                        ; was jsl.l $A080F0

org $00F77B
    nop #2                        ; was bcs $F783

org $00F8FE
    lda.w #$0E16                   ; was lda.w #$0E10

org $00F9D0
    ; (free space)
Dub_00F9D0:
    sta.b $02
    lda.b #$00
    sta.l $7F503F
    sei
    rts

org $02852E
    bra Dub_x028548                ; was beq $8548

org $029C56
    nop #4                        ; was jsl.l $208690

org $208013
    lda.b #$B0                     ; was lda.b #$1A

org $208019
    lda.b #$04                     ; was lda.b #$0E

org $2080D9
    ; replaces:
    ;   jml.l $808971
    ;   brk #$00
    ;   brk #$00
    ;   brk #$00
    lda.b #$01
    sta.l $7F503F
    jml.l $808971

org $2482EF
    ; replaces:
    ;   lda.b #$0B
    ;   sta.w $2140
    jsr Dub_2484C0
    nop #2

org $248378
    ; replaces:
    ;   lda.b #$0B
    ;   sta.w $2140
    jsr Dub_2484C0
    nop #2

org $2484C0
    ; (free space)
Dub_2484C0:
    lda.w $2002
    cmp.b #$53
    nop #2
    lda.b #$FF
    sta.w $2006
    lda.b #!Dub_Track+3             ; MSU-1 track (was #$03)
    sta.w $2004
    nop #3
    stz.w $2005
Dub_2484D7:
    bit.w $2000
    bvs Dub_2484D7
    lda.b #$03
    sta.w $2007
    lda.b #$F1
    sta.w $2140
    sta.w $0133
    jmp.w $8890

org $2484F0
    ; (free space)
    stz.w $2004
    stz.w $2006
    stz.w $2007
    jml.l $808000

org $248A5B
    lda.b #$05                     ; was lda.b #$06

org $248B3C
    ; replaces:
    ;   lda.b #$00
    ;   sta.w $012C
    jsr.w $8B70
    nop #2

org $248C01
    jsr.w $8BD0                    ; was ldy.w #$0000

org $2882A6
    ; replaces:
    ;   lda.b #$0F
    ;   sta.w $2140
    jsr Dub_288950
    nop #2

org $28867D
    ; replaces:
    ;   jml.l $9CC097
    ;   brk #$00
    ;   brk #$00
    stz.w $2006
    jml.l $9CC097

org $2888F8
    ; replaces:
    ;   cpx.b #$F0
    ;   beq $88FF
    ;   jmp.w $861F
    ;   jmp.w $8639
    ;   brk #$00
    ;   brk #$00
    ;   brk #$00
    lda.w $2000
    and.b #$10
    beq Dub_288902
    jmp.w $861F
Dub_288902:
    ldx.b #$D8
    jmp.w $8639

org $288950
    ; (free space)
Dub_288950:
    lda.w $2002
    cmp.b #$53
    nop #2
    lda.b #$FF
    sta.w $2006
    lda.b #!Dub_Track+2             ; MSU-1 track (was #$02)
    sta.w $2004
    nop #3
    stz.w $2005
Dub_288967:
    bit.w $2000
    bvs Dub_288967
    lda.b #$01
    sta.w $2007
    lda.b #$F1
    sta.w $2140
    sta.w $0133
    rts
    lda.b #$01
    sta.w $012C
    rts

org $388184
    ; replaces:
    ;   cmp.b #$10
    ;   asl.w $03D0
    sep #$20
    rtl

if !week == 1
    org $008A4D
        jsl Dub_W1_00F9E0|$800000      ; was sta.l $400002

    org $00F9E0
        ; (free space)
    Dub_W1_00F9E0:
        sta.l $400002
        sep #$30
        lda.l $7EF420
        cmp.b #$01
        beq Dub_W1_00F9EF
        rtl
    Dub_W1_00F9EF:
        lda.l $7EF421
        sta.l $40036E
        sta.l $40036F
        rtl

    org $02F6A0
        ; replaces:
        ;   sbc.l $22FFFF,x
        ;   bcc $F629
        ;   jsr.w $FF60
        lda.b #$01
        sta.l $7FFFF9
        rts

    org $2080A1
        nop #3                        ; was lda.w #$0005
        nop #3                        ; was jsr.w $8B00

    org $2080AE
        nop #3                        ; was lda.w #$0003
        nop #3                        ; was jsr.w $8B00
        bra Dub_x2080BC
        nop #3                        ; was lda.w #$0002
        nop #3                        ; was jsr.w $8B00

    org $208637
        ; replaces:
        ;   ora.w #$B022
        tsb.b $22

    org $20863C
        ; replaces:
        ;   lda.b #$1A
        rtl

    org $208819
        nop #2                        ; was lda.b #$15
        nop #3                        ; was sta.w $012C

    org $208830
        ; replaces:
        ;   lda.l $7EF3CE
        rts

    org $208879
        ; replaces:
        ;   sei
        ;   stz.w $4200
        ;   stz.w $420C
        lda.b #$00
        sta.l $7EF3CE
        rtl

endif

if !week == 1 || !week == 2 || !week == 3
    org $008174
        ; replaces:
        ;   sta.w $2140
        ;   sta.w $0133
        jsl.l $A48BC0
        nop #2

    org $0285C4
        ; was $0000,$0000,$0300
        dw $0E10,$030C,$08E8

    org $029C18
        nop                            ; was sei
        nop #3                        ; was stz.w $4200
        nop #3                        ; was stz.w $420C
        nop #3                        ; was inc.w $0136
        nop #2                        ; was lda.b #$FF
        nop #3                        ; was sta.w $2140
        nop #4                        ; was jsl.l $A080D0
        nop #2                        ; was lda.b #$81
        nop #3                        ; was sta.w $4200

    org $1CCB04
        jsr Dub_W123_1CD2B0            ; was ldx.w #$0000

    org $1CCC22
        ; replaces:
        ;   jml.l $A68000
        ;   nop
        ;   nop
        inc.w $1E81
        stz.w $1E83

    org $1CD2B0
        ; (free space)
    Dub_W123_1CD2B0:
        sep #$30
        nop #26
        lda.b #$F1
        sta.w $2140
        sta.w $0133
        rep #$30
        ldx.w #$0000
        rts

    org $248890
        ; (free space)
    Dub_W123_248890:
        lda.l $4004FF
        cmp.b #$00
        beq Dub_W123_24889D
        cmp.b #$85
        beq Dub_W123_24889D
        rts
    Dub_W123_24889D:
        lda.b #$05
        sta.l $7FFFFF
        sta.l $4004FF
        rts

    org $248AC0
        ; (free space)
    Dub_W123_248AC0:
        lda.l $7F503F
        cmp.b #$01
        bne Dub_W123_248ACB
        jmp.w $8BB8
    Dub_W123_248ACB:
        lda.b #$01
        sta.l $7F503F
        jmp.w $8BA0

endif

if !week == 1 || !week == 3
    org $248B70
        ; (free space)
    Dub_W13_248B70:
        lda.w $2002
        cmp.b #$53
        nop #2
        lda.b #$FF
        sta.w $2006
        lda.b #!Dub_Track+4             ; MSU-1 track (was #$04)
        sta.w $2004
        nop #3
        stz.w $2005
    Dub_W13_248B87:
        bit.w $2000
        bvs Dub_W13_248B87
        stz.w $2007
        nop #2
        lda.b #$F1
        sta.w $2140
        sta.w $0133
        rts

    org $248B9A
        dw $03A9,$2C8D,$6001

    org $248BA0
        ; (free space)
    Dub_W13_248BA0:
        sei
        stz.w $4200
        stz.w $420C
        inc.w $0136
        lda.b #$FF
        sta.w $2140
        jsl.l $A080D0
        lda.b #$81
        sta.w $4200
    Dub_W13_248BB8:
        lda.b #$13
        jmp Dub_W13_248BC9

    org $248BBD
        db $00,$00,$00

    org $248BC0
        ; (free space)
    Dub_W13_248BC0:
        cmp.b #$13
        bne Dub_W13_248BC7
        jmp.w $8AC0
    Dub_W13_248BC7:
        lda.b #$F1
    Dub_W13_248BC9:
        sta.w $2140
        sta.w $0133
        rtl
    Dub_W13_248BD0:
        sep #$30
        lda.b #$05
        sta.l $7EF4FF
        sta.l $7FFFFF
        lda.b #$80
        sta.l $7FFFFA
        lda.b #$01
        sta.l $7FFFFB
        lda.b #$00
        sta.l $7EF3C8
        sta.l $7EF3CE
        rep #$30
        ldy.w #$0000
        rts

endif

if !week == 2
    org $02F6A0
        ; replaces:
        ;   sbc.l $22FFFF,x
        ;   bcc $F629
        ;   jsr.w $FF60
        lda.b #$02
        sta.l $7FFFF9
        rts

    org $208095
        nop #3                        ; was lda.w #$0005
        nop #3                        ; was jsr.w $8B10

    org $2080A2
        nop #3                        ; was lda.w #$0003
        nop #3                        ; was jsr.w $8B10

    org $2080AC
        nop #3                        ; was jsr.w $8030

    org $20885A
        ; replaces:
        ;   stz.w $4200
        ;   stz.w $420C
        ;   stz.w $0136
        lda.b #$08
        sta.l $7EF3CE
        rtl

    org $20889A
        ; replaces:
        ;   stz.w $4200
        ;   stz.w $420C
        ;   stz.w $0136
        lda.b #$00
        sta.l $7EF3CE
        rtl

    org $248B70
        ; (free space)
    Dub_W2_248B70:
        lda.w $2002
        cmp.b #$53
        nop #2
        lda.b #$FF
        sta.w $2006
        lda.b #!Dub_Track+4             ; MSU-1 track (was #$04)
        sta.w $2004
        nop #3
        stz.w $2005
    Dub_W2_248B87:
        bit.w $2000
        bvs Dub_W2_248B87
        stz.w $2007
        nop #2
        lda.b #$F1
        sta.w $2140
        sta.w $0133
        rts

    org $248B9A
        dw $03A9,$2C8D,$6001

    org $248BA0
        ; (free space)
    Dub_W2_248BA0:
        sei
        stz.w $4200
        stz.w $420C
        inc.w $0136
        lda.b #$FF
        sta.w $2140
        jsl.l $A080D0
        lda.b #$81
        sta.w $4200
    Dub_W2_248BB8:
        lda.b #$13
        jmp Dub_W2_248BC9

    org $248BBD
        db $00,$00,$00

    org $248BC0
        ; (free space)
    Dub_W2_248BC0:
        cmp.b #$13
        bne Dub_W2_248BC7
        jmp.w $8AC0
    Dub_W2_248BC7:
        lda.b #$F1
    Dub_W2_248BC9:
        sta.w $2140
        sta.w $0133
        rtl
    Dub_W2_248BD0:
        sep #$30
        lda.b #$05
        sta.l $7EF4FF
        sta.l $7FFFFF
        lda.b #$80
        sta.l $7FFFFA
        lda.b #$01
        sta.l $7FFFFB
        lda.b #$00
        sta.l $7EF3C8
        rep #$30
        ldy.w #$0000
        rts

endif

if !week == 3
    org $02F6A0
        ; replaces:
        ;   jsl.l $208790
        ;   rts
        lda.b #$03
        sta.l $7FFFF9
        rts

    org $20808A
        nop #3                        ; was jsr.w $8030

    org $208921
        nop #2                        ; was lda.b #$15
        nop #3                        ; was sta.w $012C

    org $20893A
        ; replaces:
        ;   stz.w $4200
        ;   nop
        ;   nop
        ;   nop
        ;   stz.w $0136
        lda.b #$09
        sta.l $7EF3CE
        rts

    org $20897A
        ; replaces:
        ;   stz.w $4200
        ;   stz.w $420C
        ;   stz.w $0136
        lda.b #$00
        sta.l $7EF3CE
        rtl

endif

if !week == 4
    org $008174
        ; replaces:
        ;   sta.w $2140
        ;   sta.w $0133
        jsl Dub_W4_248BB0|$800000
        nop #2

    org $00F83F
        jml Dub_W4_208B20              ; was jml.l $80F8E5

    org $029C18
        ; replaces:
        ;   sei
        ;   stz.w $4200
        ;   stz.w $420C
        ;   inc.w $0136
        ;   lda.b #$FF
        ;   sta.w $2140
        ;   jsl.l $A080D0
        lda.l $7F503F
        cmp.b #$00
        bne Dub_W4_029C24
        jsl Dub_W4_248D30|$800000
    Dub_W4_029C24:
        nop #7

    org $02D86B
        ; replaces:
        ;   sta.b $8A
        ;   sta.w $040A
        jsl Dub_W4_248D60|$800000
        nop

    org $02F6A0
        ; replaces:
        ;   jsl.l $208690
        ;   rts
        lda.b #$04
        sta.l $7FFFF9
        rts

    org $088366
        jsl Dub_W4_2088D0|$800000      ; was jsl.l $8DB9E6

    org $1CCBBE
        jsr Dub_W4_1CD2B0              ; was stz.w $1E8C
        inc.w $1E81                    ; was jsr.w $D220

    org $1CCC94
        ; replaces:
        ;   lda.b #$14
        ;   sta.w $012C
        jsl Dub_W4_208AC0
        nop

    org $1CCCA4
        ; was $013B,$013C,$013D,$013E,$013F,$0140
        dw $0031,$0032,$0033,$0043,$008A,$0089

    org $1CCD39
        ; was 3B 01 3C 01 3D 01 3E 01 3F 01 40 01
        db $31,$00,$32,$00,$33,$00,$43,$00,$8A,$00,$89,$00

    org $1CD262
        ; replaces:
        ;   nop
        ;   nop
        ;   lda.b #$20
        ;   sta.l $7EF36F
        ;   rep #$30
        ;   ldy.w #$0000
        ;   tyx
        ;   lda.l $7EF000,x
        ;   sta.l $400000,x
        ;   lda.l $7EF100,x
        ;   sta.l $400100,x
        ;   lda.l $7EF200,x
        ;   sta.l $400200,x
        ;   lda.l $7EF300,x
        ;   sta.l $400300,x
        ;   lda.l $7EF400,x
        ;   sta.l $400400,x
        ;   iny
        ;   iny
        ;   inx
        ;   inx
        ;   cpx.w #$0100
        ;   bne $D270
        ;   lda.w #$0000
        ;   sta.l $400004
        ;   jml.l $A68000
        ;   sbc.l $EFFFFF,x
        ;   sbc.l $FFFFBF,x
        lda.b #$00
        sta.l $7F5050
        lda.b #$20
        sta.l $7EF36F
        rep #$30
        ldy.w #$0000
        tyx
    Dub_W4_1CD274:
        lda.l $7EF000,x
        sta.l $400000,x
        lda.l $7EF100,x
        sta.l $400100,x
        lda.l $7EF200,x
        sta.l $400200,x
        lda.l $7EF300,x
        sta.l $400300,x
        lda.l $7EF400,x
        sta.l $400400,x
        iny
        iny
        inx
        inx
        cpx.w #$0100
        bne Dub_W4_1CD274
        lda.w #$0000
        sta.l $400004
        jml.l $A68000
    Dub_W4_1CD2B0:
        lda.w $2002
        cmp.w #$9C53
        sty.w $EA1E
        nop #20
        lda.w #$8DF1
        rti
        and.b ($8D,x)
        and.b ($01,s),y
        rts

    org $20864D
        jsl Dub_W4_208B00              ; was jsl.l $2089C0

    org $20867B
        nop #3                        ; was jsr.w $8030

    org $2088D0
        ; (free space)
    Dub_W4_2088D0:
        pha
        lda.l $7FFFFF
        cmp.b #$39
        bne Dub_W4_2088ED
        lda.l $7F5050
        cmp.b #$01
        beq Dub_W4_2088ED
        lda.b #$01
        sta.l $7F5050
        lda.b #$00
        sta.l $7EF35A
    Dub_W4_2088ED:
        pla
        jsl.l $8DB9E6
        rtl

    org $208941
        nop #2                        ; was lda.b #$15
        nop #3                        ; was sta.w $012C

    org $208998
        nop #2                        ; was lda.b #$00
        nop #4                        ; was sta.l $7EF35A

    org $2089C1
        nop #3                        ; was stz.w $4200
        nop #3                        ; was stz.w $420C
        nop #3                        ; was stz.w $0136
        nop #3                        ; was inc.w $0136
        nop #2                        ; was lda.b #$FF
        nop #3                        ; was sta.w $2140
        nop #3                        ; was stz.w $012C
        nop #3                        ; was stz.w $0132
        nop #3                        ; was stz.w $0133
        nop #4                        ; was jsl.l $808971
        nop #2                        ; was lda.b #$81
        nop #3                        ; was sta.w $4200

    org $208AC0
        ; (free space)
    Dub_W4_208AC0:
        lda.w $2002
        cmp.b #$53
        nop #2
        lda.b #$FF
        sta.w $2006
        lda.b #!Dub_Track+5             ; MSU-1 track (was #$05)
        sta.w $2004
        nop #3
        stz.w $2005
    Dub_W4_208AD7:
        bit.w $2000
        bvs Dub_W4_208AD7
        lda.b #$01
        sta.w $2007
        lda.b #$F1
        sta.w $2140
        sta.w $0133
        rtl

    org $208B00
        ; (free space)
    Dub_W4_208B00:
        lda.b #$FF
        sta.l $7EE004
        lda.b #$D0
        sta.l $7EE005
        jsl.l $2089C0
        rtl

    org $208B20
        ; (free space)
    Dub_W4_208B20:
        lda.l $7EE004
        bne Dub_W4_208B2A
        jml.l $80F8E5
    Dub_W4_208B2A:
        lda.l $7EE005
        dec a
        sta.l $7EE005
        and.b #$01
        beq Dub_W4_208B3B
        jml.l $80F8E5
    Dub_W4_208B3B:
        lda.l $7EE004
        dec a
        dec a
        cmp.b #$10
        bcc Dub_W4_208B50
        sta.l $7EE004
        sta.w $2006
        jml.l $80F8E5
    Dub_W4_208B50:
        lda.b #$00
        sta.l $7EE004
        sta.l $7EE005
        sta.w $2006
        sta.w $2005
        jml.l $80F8E5

    org $24886E
        ; (free space)
    Dub_W4_24886E:
        lda.l $7EF340
        cmp.b #$03
        bne Dub_W4_24887A
        lda.b #$01
        bra Dub_W4_248880
    Dub_W4_24887A:
        cmp.b #$04
        bne Dub_W4_248884
        lda.b #$02
    Dub_W4_248880:
        sta.l $7EF340
    Dub_W4_248884:
        lda.b #$00
        sta.l $7EF0B5
        sta.l $7EF2C3
        rts

    org $24888F
        db $00

    org $248890
        ; (free space)
    Dub_W4_248890:
        lda.l $4004FF
        cmp.b #$00
        beq Dub_W4_24889D
        cmp.b #$85
        beq Dub_W4_24889D
        rts
    Dub_W4_24889D:
        lda.b #$05
        sta.l $7FFFFF
        sta.l $4004FF
        rts

    org $2488D0
        ; (free space)
    Dub_W4_2488D0:
        lda.l $7F503F
        cmp.b #$00
        bne Dub_W4_2488DB
        jmp Dub_W4_248ACC
    Dub_W4_2488DB:
        lda.b #$00
        sta.l $7F503F
        jmp Dub_W4_248AB0

    org $248A90
        ; (free space)
    Dub_W4_248A90:
        sei
        stz.w $4200
        stz.w $420C
        inc.w $0136
        lda.b #$FF
        sta.w $2140
        jsl.l $A080D0
        lda.b #$81
        sta.w $4200
    Dub_W4_248AA8:
        lda.b #$13
        jmp Dub_W4_248BC0

    org $248AAD
        db $00,$00,$00

    org $248AB0
        ; (free space)
    Dub_W4_248AB0:
        sei
        stz.w $4200
        stz.w $420C
        stz.w $0136
        lda.b #$FF
        sta.w $2140
        lda.b #$FC
        sta.b $00
        jsl.l $808963
        lda.b #$81
        sta.w $4200
    Dub_W4_248ACC:
        lda.b #$0A
        jmp Dub_W4_248BC0

    org $248AE0
        ; (free space)
    Dub_W4_248AE0:
        lda.l $7F503F
        cmp.b #$01
        bne Dub_W4_248AEB
        jmp Dub_W4_248AA8
    Dub_W4_248AEB:
        lda.b #$01
        sta.l $7F503F
        jmp Dub_W4_248A90

    org $248B70
        ; (free space)
    Dub_W4_248B70:
        lda.w $2002
        cmp.b #$53
        nop #2
        lda.b #$FF
        sta.w $2006
        lda.b #!Dub_Track+4             ; MSU-1 track (was #$04)
        sta.w $2004
        nop #3
        stz.w $2005
    Dub_W4_248B87:
        bit.w $2000
        bvs Dub_W4_248B87
        stz.w $2007
        nop #2
        lda.b #$F1
        sta.w $2140
        sta.w $0133
        rts

    org $248B9A
        db $A9,$03,$8D,$2C,$01,$60,$A9,$02,$8F,$40,$F3,$7E,$A9,$00,$8F,$B5
        db $F0,$7E,$60,$00,$00,$00

    org $248BB0
        ; (free space)
    Dub_W4_248BB0:
        cmp.b #$0A
        bne Dub_W4_248BB7
        jmp Dub_W4_2488D0
    Dub_W4_248BB7:
        cmp.b #$13
        bne Dub_W4_248BBE
        jmp Dub_W4_248AE0
    Dub_W4_248BBE:
        lda.b #$F1
    Dub_W4_248BC0:
        sta.w $2140
        sta.w $0133
        rtl

    org $248BD0
        ; (free space)
    Dub_W4_248BD0:
        sep #$30
        lda.b #$05
        sta.l $7EF4FF
        sta.l $7FFFFF
        lda.b #$80
        sta.l $7FFFFA
        lda.b #$01
        sta.l $7FFFFB
        lda.b #$00
        sta.l $7EF3C8
        sta.l $7EF3CE
        jsr Dub_W4_24886E
        rep #$30
        ldy.w #$0000
        rts

    org $248D30
        ; (free space)
    Dub_W4_248D30:
        jmp Dub_W4_248DC0
    Dub_W4_248D33:
        cmp.b #$1E
        beq Dub_W4_248D40
        cmp.b #$1C
        beq Dub_W4_248D40
        cmp.b #$1B
        beq Dub_W4_248D40
        rtl
    Dub_W4_248D40:
        sei
        stz.w $4200
        stz.w $420C
        inc.w $0136
        lda.b #$FF
        sta.w $2140
        jsl.l $A080D0
        lda.b #$81
        sta.w $4200
        lda.b #$01
        jsl Dub_W4_248DE0|$800000
        rtl

    org $248D5F
        db $00

    org $248D60
        ; (free space)
    Dub_W4_248D60:
        sta.b $8A
        sta.w $040A
        cmp.b #$80
        beq Dub_W4_248D6A
        rtl
    Dub_W4_248D6A:
        lda.l $7EF300
        cmp.b #$40
        bne Dub_W4_248D73
        rtl
    Dub_W4_248D73:
        lda.l $7EF36E
        cmp.b #$58
        bcs Dub_W4_248D7C
        rtl
    Dub_W4_248D7C:
        lda.l $7F503F
        cmp.b #$01
        beq Dub_W4_248D85
        rtl
    Dub_W4_248D85:
        sei
        stz.w $4200
        stz.w $420C
        stz.w $0136
        lda.b #$FF
        sta.w $2140
        lda.b #$FC
        sta.b $00
        jsl.l $808963
        lda.b #$00
        jsl Dub_W4_248DE0|$800000
        lda.b #$81
        sta.w $4200
        lda.b #$F1
        sta.w $2140
        rtl

    org $248DC0
        ; (free space)
    Dub_W4_248DC0:
        lda.w $010E
        cmp.b #$1B
        bne Dub_W4_248DCA
        jmp Dub_W4_248D40
    Dub_W4_248DCA:
        lda.w $010E
        jmp Dub_W4_248D33

    org $248DE0
        ; (free space)
    Dub_W4_248DE0:
        sta.l $7F503F
        rep #$30
        lda.l $7FFFFA
        ldx.w #$0017
    Dub_W4_248DED:
        cmp.w #$0000
        bne Dub_W4_248E02
        lda.l $7FFFFF
        inc a
        sta.l $7FFFFF
        lda.w #$0E17
        sta.l $7FFFFA
    Dub_W4_248E02:
        dec a
        sta.l $7FFFFA
        dex
        bne Dub_W4_248DED
        sep #$30
        rtl

    org $3C90A2
        incbin "msu_dub/week4_3C90A2.bin"            ; 211 bytes

    org $3C9603
        ; was 18 28 2E FF 20 28 2D FF 2D 21 1E FF 12 26 1A 25 25 FF 12 21 22 1E 25 1D 41 F8 08 2D FF 1C 1A 27 FF 1B 25 28 1C 24 FF 1A 2B 2B 28 30 2C FF 1A 27 1D F9 2C 2D 28 27 1E 2C 41
        db $05,$28,$2B,$2D,$2E,$27,$1E,$FF,$13,$1E,$25,$25,$1E,$2B,$59,$FF
        db $FF,$FF,$FF,$F8,$0E,$27,$1A,$32,$FF,$4C,$08,$0E,$0D,$4C,$F9,$11
        db $28,$1D,$2B,$5B,$20,$2E,$1E,$33,$FF,$0F,$5A,$2B,$1E,$33,$FF,$FF
        db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

    org $3CADA7
        incbin "msu_dub/week4_3CADA7.bin"            ; 206 bytes

    org $3E8B2A
        incbin "msu_dub/week4_3E8B2A.bin"            ; 177 bytes

    org $3E8C5A
        ; was $0808,$0808
        dw $0406,$0308

endif

endif
