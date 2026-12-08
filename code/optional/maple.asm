; Maple as the Witch's assistant (all weeks)
;
; Original patch: Con
; Original files: ast_maple/maple_w1-4.ips
;
; Maple replaces the Witch's assistant.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_maple

org $029BFC
    jsl.l $8DF000                  ; was jsl.l $2086B0

org $0DF100
    db $00,$00

org $0DF102
    db $01,$00,$03,$00,$03,$00,$07,$00,$07,$01,$3F,$00,$C0,$3F,$00,$00
    db $01,$00,$03,$00,$03,$00,$07,$00,$06,$00,$3F,$00,$C0,$00,$00,$00
    db $E0,$00,$F0,$00,$F8,$00,$E0,$00,$A0,$C0,$F8,$00,$0C,$F0,$00,$00
    db $E0,$00,$F0,$00,$F8,$00,$E0,$00,$20,$00,$F8,$00,$0C,$00,$9F,$60
    db $BF,$40,$FF,$00,$FF,$10,$FA,$10,$72,$00,$38,$08,$0C,$04,$9F,$00
    db $BF,$00,$FF,$00,$EF,$00,$EF,$00,$7F,$00,$37,$00,$0B,$00,$E3,$1C
    db $F9,$06,$7D,$02,$7F,$08,$5F,$00,$5E,$08,$1C,$10,$38,$20,$E3,$00
    db $F9,$00,$FD,$00,$F7,$00,$FF,$00,$F6,$00,$EC,$00,$D8,$00,$07,$00
    db $0F,$00,$0C,$04,$3E,$00,$23,$00,$27,$10,$3F,$00,$00,$00,$07,$00
    db $0F,$00,$0B,$00,$3F,$00,$3F,$1C,$2F,$08,$3F,$00,$00,$00,$E4,$00
    db $38,$00,$B8,$00,$F0,$00,$F0,$00,$18,$00,$F8,$00,$00,$00,$FC,$00
    db $F8,$00,$F8,$00,$F0,$00,$F0,$00,$F8,$00,$F8

org $0DF1BD
    db $00,$00,$00

if !week == 1
    org $0DF000
        ; (free space)
    Maple_W1_0DF000:
        sep #$30
        lda.l $7EF3C8
        cmp.b #$01
        beq Maple_W1_0DF00F
        jsl.l $2086B0
        rtl
    Maple_W1_0DF00F:
        lda.l $7E010E
        cmp.b #$20
        beq Maple_W1_0DF01C
        jsl.l $2086B0
        rtl
    Maple_W1_0DF01C:
        rep #$30
        lda.w #$5400
        sta.w $2116
        lda.w #$F100
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$0018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        lda.w #$5500
        sta.w $2116
        lda.w #$F140
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$4018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        lda.w #$5600
        sta.w $2116
        lda.w #$F180
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$8018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        sep #$30
        jsl.l $2086B0
        rtl

endif

if !week == 2 || !week == 4
    org $0DF000
        ; (free space)
    Maple_W24_0DF000:
        sep #$30
        lda.l $7EF3C8
        cmp.b #$01
        beq Maple_W24_0DF00F
        jsl.l $2086C0
        rtl
    Maple_W24_0DF00F:
        lda.l $7E010E
        cmp.b #$20
        beq Maple_W24_0DF01C
        jsl.l $2086C0
        rtl
    Maple_W24_0DF01C:
        rep #$30
        lda.w #$5400
        sta.w $2116
        lda.w #$F100
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$0018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        lda.w #$5500
        sta.w $2116
        lda.w #$F140
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$4018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        lda.w #$5600
        sta.w $2116
        lda.w #$F180
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$8018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        sep #$30
        jsl.l $2086C0
        rtl

endif

if !week == 3
    org $0DF000
        ; (free space)
    Maple_W3_0DF000:
        sep #$30
        lda.l $7EF3C8
        cmp.b #$01
        beq Maple_W3_0DF00F
        jsl.l $2087B0
        rtl
    Maple_W3_0DF00F:
        lda.l $7E010E
        cmp.b #$20
        beq Maple_W3_0DF01C
        jsl.l $2087B0
        rtl
    Maple_W3_0DF01C:
        rep #$30
        lda.w #$5400
        sta.w $2116
        lda.w #$F100
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$0018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        lda.w #$5500
        sta.w $2116
        lda.w #$F140
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$4018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        lda.w #$5600
        sta.w $2116
        lda.w #$F180
        sta.w $4302
        lda.w #$008D
        sta.w $4304
        lda.w #$0080
        sta.w $2115
        lda.w #$0001
        sta.w $4300
        lda.w #$8018
        sta.w $4301
        lda.w #$0040
        sta.w $4305
        lda.w #$0001
        sta.w $420B
        sep #$30
        jsl.l $2087B0
        rtl

endif

endif
