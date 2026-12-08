; Item fix, Master Quest indoors (weeks 3-4)
;
; Original patch: Con, Duke Serkol
; Original files: itemfix/w3_itemfix_compl.ips, mq_w4_itemfix_compl.ips
;
; "These patches prevent losing items, and let you have a full inventory at the end of week 4."
; Includes the shovel (can be bought in every week's shop), magic cape and Book of Mudora fixes.
; For the Master Quest dungeon layouts.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large graphics are in bin/.

if !opt_itemfix_mq

; addresses in the game that the code below branches to
ItemFixMQ_x1FA0B0 = $1FA0B0

if !week == 3
    org $0ACC71
        jmp ItemFixMQ_W3_0AF000        ; was sta.l $7EC9C2,x
        nop

    org $0AF000
        ; (free space)
    ItemFixMQ_W3_0AF000:
        sta.l $7EC9C2,x
        lda.w #$3CA5
        sta.l $7ECF60
        lda.w #$3CA6
        sta.l $7ECF62
        lda.w #$3CD8
        sta.l $7ECFA0
        lda.w #$3CD9
        sta.l $7ECFA2
        rts

    org $1F9683
        ; was 41
        db $1D

endif

if !week == 3 || !week == 4
    org $098541
        ; was 49
        db $57

    org $3CBF7B
        ; was 0C 32 FF 29 1A 2B 2D 27 1E 2B FF 30 1E 27 2D FF 21 2E 27 2D 22 27 20 FF 1F 28 2B F8 26 2E 2C 21 2B 28 28 26 2C FF 1B 2E 2D FF 21 1A 2C 27 4D 2D F9 2B 1E 2D 2E 2B 27 1E 1D FF 32 1E 2D 41 FA F6 08 4D 26 FF 20 1E 2D 2D 22 27 20 FF 30 28 2B 2B 22 1E 1D 41
        db $18,$28,$2E,$FF,$1F,$28,$2E,$27,$1D,$FF,$2D,$21,$1E,$FF,$01,$28
        db $28,$24,$FF,$28,$1F,$F8,$0C,$2E,$1D,$28,$2B,$1A,$3E,$FF,$18,$28
        db $2E,$FF,$1C,$1A,$27,$FF,$2E,$2C,$1E,$FF,$22,$2D,$FF,$2D,$28,$FF
        db $2B,$1E,$1A,$1D,$F9,$2D,$21,$1E,$FF,$1A,$27,$1C,$22,$1E,$27,$2D
        db $FF,$21,$32,$25,$22,$1A,$27,$FA,$F6,$25,$1A,$27,$20,$2E,$1A,$20
        db $1E,$41,$FF,$FF

endif

if !week == 4
    org $008B14
        nop #4                        ; was sta.l $7EF349

    org $02A8D9
        ; replaces:
        ;   sta.b $8A
        ;   sta.w $040A
        jsl ItemFixMQ_W4_0AF030|$800000
        nop

    org $02D008
        ; replaces:
        ;   sta.b $A0
        ;   sta.w $048E
        jsl ItemFixMQ_W4_0AF070|$800000
        nop

    org $02D99F
        jsl ItemFixMQ_W4_0AF000|$800000 ; was lda.l $7EC14E

    org $02E0FB
        ; replaces:
        ;   bcc $E07D
        ;   ldy.b #$EA
        ldy.b #$F0
        txa

    org $0794EB
        ldx.w #$0022                   ; was ldx.w #$0020

    org $07B0A7
        nop #2                        ; was bne $B0AF

    org $07F7A0
        ; (free space)
    ItemFixMQ_W4_07F7A0:
        lda.b $A0
        cmp.b #$64
        bne ItemFixMQ_W4_07F7AA
        ldy.b #$00
        bra ItemFixMQ_W4_07F7BC
    ItemFixMQ_W4_07F7AA:
        cmp.b #$74
        bne ItemFixMQ_W4_07F7B2
        ldy.b #$01
        bra ItemFixMQ_W4_07F7BC
    ItemFixMQ_W4_07F7B2:
        cmp.b #$7D
        bne ItemFixMQ_W4_07F7BA
        ldy.b #$02
        bra ItemFixMQ_W4_07F7BC
    ItemFixMQ_W4_07F7BA:
        ldy.b #$03
    ItemFixMQ_W4_07F7BC:
        lda.l $7EF2D5
        and.w $CA62,y
        rtl

    org $089186
        nop #2                        ; was beq $91A2

    org $089350
        tay                            ; was ldy.b $E4
        inx
        pla                            ; was stz.b $24
        plp

    org $08C170
        ; was B3
        db $33

    org $09830D
        jsl ItemFixMQ_W4_09F030|$800000 ; was jsl.l $89A057

    org $0984C3
        ; was 02
        db $04

    org $09867A
        ; replaces:
        ;   rep #$20
        ;   lda.l $8AEAE1,x
        jsl ItemFixMQ_W4_09F010|$800000
        nop #2

    org $09A897
        jsl ItemFixMQ_W4_0AF420|$800000 ; was sta.l $7EF3CE

    org $09F010
        ; (free space)
    ItemFixMQ_W4_09F010:
        lda.l $7EF341
        cmp.b #$01
        beq ItemFixMQ_W4_09F01D
        jsl ItemFixMQ_W4_0AF430|$800000
        rtl
    ItemFixMQ_W4_09F01D:
        lda.b #$00
        sta.l $7E0398
        lda.b #$01
        sta.l $7E1E0C
        jsl ItemFixMQ_W4_0AF430|$800000
        rtl

    org $09F02E
        db $FF,$FF

    org $09F030
        ; (free space)
    ItemFixMQ_W4_09F030:
        lda.l $7EF341
        cmp.b #$01
        beq ItemFixMQ_W4_09F043
        lda.b #$00
        sta.l $7E1E0C
        jsl.l $89A057
        rtl
    ItemFixMQ_W4_09F043:
        lda.b #$00
        sta.l $7E0398
        lda.b #$01
        sta.l $7E1E0C
        jsl.l $89A057
        rtl

    org $0ACC71
        jmp ItemFixMQ_W4_0AF200        ; was sta.l $7EC9C2,x
        nop

    org $0AD23B
        ; was 02
        db $01

    org $0AE259
        bit.w $3CB9,x                  ; was bit.w $2CB9
        sbc.b $3C,x                    ; was sbc.b $2C,x
        cmp.w #$B83C                   ; was cmp.w #$B82C

    org $0AF000
        ; (free space)
    ItemFixMQ_W4_0AF000:
        sep #$20
        lda.l $7E008A
        cmp.b #$02
        bne ItemFixMQ_W4_0AF012
        lda.l $7E010E
        cmp.b #$4F
        beq ItemFixMQ_W4_0AF019
    ItemFixMQ_W4_0AF012:
        rep #$20
        lda.l $7EC14E
        rtl
    ItemFixMQ_W4_0AF019:
        lda.b #$02
        sta.l $0004DB
        lda.b #$20
        sta.l $7EF282
        lda.l $7EC14E
        rep #$20
        rtl

    org $0AF030
        ; (free space)
    ItemFixMQ_W4_0AF030:
        sta.b $8A
        sta.w $040A
        cmp.b #$0A
        beq ItemFixMQ_W4_0AF03E
        cmp.b #$00
        beq ItemFixMQ_W4_0AF03E
        rtl
    ItemFixMQ_W4_0AF03E:
        lda.b #$00
        sta.l $0004DB
        lda.l $80040A
        rtl

    org $0AF050
        ; (free space)
    ItemFixMQ_W4_0AF050:
        sta.w $010E
        stz.w $010F
        rtl

    org $0AF070
        ; (free space)
    ItemFixMQ_W4_0AF070:
        sta.b $A0
        sta.w $048E
        sep #$20
        cmp.b #$5E
        beq ItemFixMQ_W4_0AF07E
        rep #$20
        rtl
    ItemFixMQ_W4_0AF07E:
        lda.l $0004DB
        cmp.b #$02
        beq ItemFixMQ_W4_0AF089
        rep #$20
        rtl
    ItemFixMQ_W4_0AF089:
        lda.b #$1A
        sta.b $A0
        sta.w $048E
        lda.b #$00
        sta.l $0004DB
        rep #$20
        rtl

    org $0AF09E
        ; (free space)
        sbc.w $85FF,x
        txa
        sta.w $040A
        lda.w #$0000
        sta.l $0004DB
        rtl

    org $0AF200
        ; (free space)
    ItemFixMQ_W4_0AF200:
        sta.l $7EC9C2,x
        lda.w #$2837
        sta.l $7ECCE0
        lda.w #$2838
        sta.l $7ECCE2
        lda.w #$2CC3
        sta.l $7ECD20
        lda.w #$2CD3
        sta.l $7ECD22
        lda.w #$24B4
        sta.l $7ECCC8
        lda.w #$24B5
        sta.l $7ECCCA
        lda.w #$24C4
        sta.l $7ECD08
        lda.w #$24C5
        sta.l $7ECD0A
        lda.w #$3CA5
        sta.l $7ECF60
        lda.w #$3CA6
        sta.l $7ECF62
        lda.w #$3CD8
        sta.l $7ECFA0
        lda.w #$3CD9
        sta.l $7ECFA2
        lda.w #$20D0
        sta.l $7ECC20
        lda.w #$20D1
        sta.l $7ECC22
        lda.w #$20E0
        sta.l $7ECC60
        lda.w #$20E1
        sta.l $7ECC62
        rts

    org $0AF400
        ; (free space)
    ItemFixMQ_W4_0AF400:
        sep #$30
        lda.l $7EF357
        cmp.b #$01
        beq ItemFixMQ_W4_0AF410
        rep #$20
        jml.l $9BB78F
    ItemFixMQ_W4_0AF410:
        lda.l $7EF37C
        rep #$20
        jml.l $9BB7FB

    org $0AF420
        ; (free space)
    ItemFixMQ_W4_0AF420:
        sta.l $7EF3CE
        sta.l $7EF357
        rtl

    org $0AF430
        ; (free space)
    ItemFixMQ_W4_0AF430:
        lda.l $7EF340
        cmp.b #$03
        bne ItemFixMQ_W4_0AF446
        lda.l $7E008A
        cmp.b #$03
        bne ItemFixMQ_W4_0AF446
        lda.b #$01
        sta.l $7EF357
    ItemFixMQ_W4_0AF446:
        rep #$20
        lda.l $8AEAE1,x
        rtl

    org $0CE9B6
        nop #4                        ; was sta.l $7EF349

    org $1BB450
        ; replaces:
        ;   sta.w $010E
        ;   stz.w $010F
        jsl ItemFixMQ_W4_0AF050|$800000
        nop #2

    org $1BB7F7
        jml ItemFixMQ_W4_0AF400|$800000 ; was lda.l $7EF37C

    org $1EDEB8
        lda.l $7EF357                  ; was lda.l $7EF3CE

    org $1F8388
        ; was FF FF 1C
        db $62,$00,$FF

    org $1F840F
        ; was 81 12
        db $84,$36

    org $1F9248
        ; was 41
        db $1D

    org $1F928D
        ; was 40
        db $19

    org $1F929A
        jsr.w $0C00                    ; was jsr.w $4100

    org $1F943B
        ; was 09
        db $0D

    org $1F96F4
        ora.w $0000,x

    org $1FA05D
        jsl ItemFixMQ_W4_07F7A0|$800000 ; was lda.l $7EF349
        nop #2                        ; was cmp.b #$01
        bne ItemFixMQ_x1FA0B0          ; was beq $A0B0

    org $1FA28A
        nop #2                        ; was beq $A2C9

    org $209000
        ; replaces:
        ;   cpx.w #$000E
        ;   bne $9008
        ;   jmp.w $8110
        ;   cpx.w #$000C
        ;   bne $9010
        ;   jmp.w $8110
        ;   clc
        ;   adc.b #$00
        ;   jsr.w $104C
        ;   sta.b ($00,x)
        ;   brk #$00
        jsr ItemFixMQ_W4_209040
        cpx.w #$000E
        bne ItemFixMQ_W4_20900B
        jmp.w $8110
    ItemFixMQ_W4_20900B:
        cpx.w #$000C
        bne ItemFixMQ_W4_209013
        jmp.w $8110
    ItemFixMQ_W4_209013:
        clc
        adc.w #$2000
        jmp.w $8110

    org $209040
        ; (free space)
    ItemFixMQ_W4_209040:
        pha
        lda.b $A0
        cmp.w #$001D
        beq ItemFixMQ_W4_20904A
        pla
        rts
    ItemFixMQ_W4_20904A:
        lda.w #$08E2
        sta.l $7E35E0
        lda.w #$08E1
        sta.l $7E35E2
        pla
        rts

    org $2A8380
        ; was 09 00 7B 00 89 00 F6
        db $14,$04,$15,$04,$59,$00,$57

    org $2A84D0
        ; was B5 00 B6 00 7C 00 7D 00 B0 00 B1 00 7B 00 7C 00 05 01 05 01 59 00 57
        db $03,$00,$03,$00,$BE,$00,$79,$00,$03,$00,$03,$00,$79,$00,$C1,$00
        db $CA,$00,$CA,$00,$A8,$00,$A8

    org $2A8528
        ; was 00 00 98 02 00 00 9A
        db $19,$04,$12,$04,$11,$04,$12

    org $2A8620
        ; was $0003,$0003,$0079
        dw $007C,$007C,$030C

    org $2A8648
        incbin "itemfix_mq/week4_2A8648.bin"            ; 87 bytes

    org $2A8780
        ; was $01D9,$04DB,$007C,$007C,$0307,$0307,$007C,$007C,$000B,$000B,$0013,$00A2
        dw $005D,$0000,$0012,$0000,$0307,$0307,$007C,$007C
        dw $0411,$0412,$0411,$0412

    org $2A87F8
        ; was 22 00 0E 04 22
        db $C2,$00,$00,$00,$C2

    org $2A8858
        ; was 9F 03 00 00 A0 03 00 00 E8 02 7C 00 ED 02 7C 00 1A 00 00 00 D6 03 00
        db $11,$00,$00,$00,$11,$00,$00,$00,$E8,$02,$7C,$00,$ED,$02,$7C,$00
        db $22,$00,$22,$00,$22,$00,$22

    org $2A88B0
        ; was 22 03 23 03 7B 00 7C
        db $14,$04,$15,$04,$59,$00,$59

    org $2A88E8
        ; was 24 03 7D 00 7C 00 7D
        db $15,$04,$16,$04,$59,$00,$59

    org $2A8920
        ; was 00 00 25 00 00 00 D7
        db $09,$01,$F9,$00,$00,$00,$00

    org $2A8978
        ; was D7 03 D8 03 00 00 D7 03 00 00 00 00 00 00 DF 03 DD 03 DE 03 DE 03 00 00 25 00 E3 03 25 00 E3
        db $FA,$00,$0A,$01,$00,$00,$00,$00,$00,$00,$00,$00,$25,$01,$D8,$01
        db $00,$00,$00,$00,$D9,$01,$28,$01,$05,$01,$05,$01,$59,$00,$57

    org $2A89E8
        ; was $0109,$007C,$0000,$0000
        dw $0167,$0168,$016D,$016E

    org $2A8A38
        ; was 25 00 E3 03 25 00 43 03 DA 03 F5 00 E0 03 E0
        db $03,$00,$03,$00,$0B,$00,$25,$04,$03,$00,$03,$00,$26,$04,$0B

    org $2A8AC8
        incbin "itemfix_mq/week4_2A8AC8.bin"            ; 103 bytes

    org $2A8BB8
        incbin "itemfix_mq/week4_2A8BB8.bin"            ; 80 bytes

    org $2A8CE8
        ; was $0000,$04CC,$0000,$04CC,$04D0,$0000,$01E6,$0000
        dw $0392,$02A6,$02AB,$040B,$0292,$00F8,$0105,$012E

    org $2A8D48
        ; was 1A 00 13 00 1A 00 0E
        db $19,$01,$05,$01,$03,$01,$58

    org $2A8D88
        ; was $0000,$0077,$0000,$0077,$01CA,$01CB,$01CD,$01CE,$0057,$0411,$0022,$0411
        dw $0176,$00F8,$0105,$0105,$01CA,$01CB,$01CD,$01CE
        dw $0176,$00FE,$0105,$0105

    org $2A8E40
        ; was $0000,$0000,$0125,$007C,$0000,$0000,$007C,$0128
        dw $00FE,$00FE,$0105,$012E,$02A6,$0392,$02AB,$040B

    org $2A8F78
        ; was $0103,$006A,$0103,$006A
        dw $007B,$007C,$0107,$0108

    org $2A8FBA
        ; was $032C,$001F,$032C
        dw $007D,$0108,$01F9

    org $2A9168
        ; was $0022,$029A,$0022,$0368
        dw $00A2,$00A2,$040E,$040F

    org $2A91D8
        ; was $008A,$0003,$00F7,$0079
        dw $00A2,$00A2,$040F,$0410

    org $2A92A2
        ; was 5A 01 7C 00 5F
        db $8F,$00,$0A,$00,$0B

    org $2A9310
        ; was $02A6,$02A6,$03FE,$03FF,$0407,$0408,$02C3,$0081
        dw $0012,$0000,$0367,$0000,$00A2,$0291,$040E,$040F

    org $2A9388
        ; was $00AD,$00AD,$00F5,$00AD
        dw $0411,$0412,$0417,$0412

    org $2A98A0
        ; was 9F 02 03 00 A2 02 7A 00 06 04 A6 02 ED 04 A6
        db $76,$01,$7C,$00,$7C,$00,$0C,$03,$7C,$00,$7C,$00,$8B,$01,$7C

    org $2A9D08
        ; was $0061,$00AF,$0001,$00AF,$0152,$0331,$015A,$0331,$007C,$0216,$007C,$007C,$0332,$0152,$0332,$015A
        dw $0001,$0000,$0001,$0002,$0000,$0000,$0008,$0000
        dw $0293,$0000,$01E6,$0000,$00CC,$00CA,$030C,$00A8

    org $2AA100
        ; was $00AD,$00F5,$022F,$022F,$00F5,$00AD,$022F,$022F,$00AD,$00AD,$00AD,$002A
        dw $00CA,$00CA,$00A8,$02A8,$00F5,$00AD,$022F,$022F
        dw $00CA,$00CB,$00A8,$018B

    org $2AA368
        ; was AF 00 2A 00 AF 00 2A
        db $E6,$01,$00,$00,$E6,$01,$00

    org $2AB570
        ; was 76 01 7C 00 76 01 7C
        db $EA,$01,$00,$00,$00,$00,$00

    org $2AB668
        ; was $0216,$0218,$007C,$007C
        dw $0000,$0000,$0000,$036D

    org $2AB6E0
        ; was 01 00 79 00 01 00 7C
        db $00,$00,$69,$03,$00,$00,$00

    org $2AB708
        ; was 0E 04 0F 04 17 04 12 04 0F 04 10 04 12 04 18
        db $81,$00,$81,$00,$00,$00,$00,$00,$93,$02,$0B,$00,$E6,$01,$00

    org $2ABB28
        ; was $02B4,$007C,$04C5,$007C,$007C,$04C3,$007C,$04C3,$04C4,$04C4,$04C4,$04C4,$04C5,$007C,$04C5,$007C
        dw $000B,$0000,$0000,$036D,$0000,$0369,$0000,$0019
        dw $04C4,$04C4,$04C4,$04C4,$0000,$0019,$0000,$0129

    org $2ABF80
        incbin "itemfix_mq/week4_2ABF80.bin"            ; 192 bytes

    org $2AC288
        ; was $00E1,$03F3,$03F7,$03F3,$0059,$0059,$0125,$04D6,$03F2,$03F8,$03F2,$03F8
        dw $00F5,$0176,$0176,$007C,$0059,$0059,$0125,$04D6
        dw $007C,$007C,$007C,$0176

    org $2AC2F8
        incbin "itemfix_mq/week4_2AC2F8.bin"            ; 184 bytes

    org $2AC3E8
        incbin "itemfix_mq/week4_2AC3E8.bin"            ; 78 bytes

    org $2AC470
        ; was $0003,$029C,$0078,$0079
        dw $00B2,$00B3,$0153,$0153

    org $2AC500
        incbin "itemfix_mq/week4_2AC500.bin"            ; 832 bytes

    org $2BCB36
        ; was 95 01 C4
        db $9A,$00,$9B

    org $2BE804
        incbin "itemfix_mq/week4_2BE804.bin"            ; 74 bytes

    org $2BE874
        incbin "itemfix_mq/week4_2BE874.bin"            ; 907 bytes

    org $2BEC76
        dw $08A1,$08A2

    org $2BEE00
        incbin "itemfix_mq/week4_2BEE00.bin"            ; 511 bytes

    org $2BF200
        incbin "itemfix_mq/week4_2BF200.bin"            ; 511 bytes

    org $2BF440
        dw $08D7,$0000,$08E4,$08E6,$08DB

    org $2BF5C6
        ; was 3F 01 42
        db $5D,$01,$5E

    org $2BF610
        incbin "itemfix_mq/week4_2BF610.bin"            ; 223 bytes

    org $2BF718
        incbin "itemfix_mq/week4_2BF718.bin"            ; 230 bytes

    org $2BFBB6
        ; was $00D2,$00D3
        dw $0130,$0131

    org $2BFD64
        ; was 9C 00
        db $32,$01

    org $2BFFA6
        ; was $00D2,$00D3
        dw $0130,$0131

    org $2C9548
        ; was 23
        db $3D

    org $2C9A24
        ; was $006A,$005A,$005A,$007E
        dw $0147,$005A,$005A,$0148

    org $2C9B4C
        ; was 18 00
        db $59,$01

    org $2CB8D6
        ; was 3F 01 42
        db $5D,$01,$5E

    org $2CBCC6
        ; was 3F 01 42
        db $5D,$01,$5E

    org $2CE236
        ; was 5A
        db $9A

    org $2CF578
        ; was EF 01 00 00 00 00 00 00 00 00 00 00 00 00 00 00 BB 01 35 08 3C 02 85 03 87 04 BE 01 BF 01 BF 01 F4
        db $D2,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        db $BB,$01,$35,$08,$3C,$02,$85,$03,$87,$04,$BE,$01,$BF,$01,$BF,$01
        db $D3

    org $2DD8C2
        ; was C7 01 D4 00 3F 01 42
        db $61,$01,$D4,$00,$5D,$01,$5E

    org $2DF6A6
        ; was $0099,$05B2,$05B3,$05B4,$0015,$0015,$05B3,$05B4,$05B5,$00C9,$00CD
        dw $0165,$05B2,$05B3,$05B4,$0015,$0015,$05B3,$05B4
        dw $05B5,$0177,$017A

    org $2E8392
        ; was 7E 02
        db $7C,$01

    org $2E83BC
        ; was 7F 02
        db $7D,$01

    org $2E9FA6
        ; was $058A,$0859
        dw $0906,$0907

    org $2EBB44
        ; was $0324,$062F
        dw $017E,$017F

    org $2EBF42
        ; was 36 03
        db $80,$01

    org $2ED378
        ; was 4F 04
        db $9D,$01

    org $2EF2D2
        ; was $0925,$0926
        dw $019E,$01A9

    org $2EF370
        ; was $02C6,$02C6,$0934,$094A,$00E4
        dw $01B1,$0139,$01B3,$0239,$01C8

    org $2EF768
        ; was 4F 04
        db $9D,$01

    org $2EFF68
        ; was 4F 04
        db $C9,$01

    org $3C8E77
        ; was 2E 2C 1E
        db $1B,$2E,$32

    org $3C8E81
        ; was FF 35 34 FF 26 22 27 2E 2D 1E 2C 41
        db $1E,$2F,$1E,$2B,$41,$FF,$FF,$FF,$FF,$FF,$FF,$FF

    org $3C8EAD
        ; replaces:
        ;   sbc.l $271E25,x
        ;   ora.w $22FF,x
        sbc.l $251E2C,x
        and.b $FF

    org $3C913B
        ; was 18 28 2E FF 1F 28 2E 27 1D FF 1A FF 1B 28 28 26 1E 2B 1A 27 20 3E
        db $13,$21,$1E,$FF,$0C,$22,$20,$21,$2D,$32,$FF,$01,$28,$28,$26,$1E
        db $2B,$1A,$27,$20,$3E,$FF

    org $3C9159
        ; replaces:
        ;   bit.w $2E2D
        ;   and.b [$FF]
        bit.b $22
        and.b $25

    org $3CEC87
        ; was 03 28 FF 32 28 2E FF 2D 21 22 27 24 FF 2D 21 22 2C FF 2D 2B 1E 1E FF 1C 1A 27 FF 1B 1E F8 1C 2E 2D FF 1D 28 30 27 3F F9 08 2D FF 2C 2E 2B 1E FF 1D 28 1E 2C 27 4D 2D FF 2C 1E 1E 26 FF 25 22 24 1E FF 22 2D 41 FB 03 28 FF 32 28 2E FF 2D 21 22 27 24 FF 2D 21 22 2C FF 2D 2B 1E 1E FF 1C 1A 27 FF 1B 1E F8 1C 2E 2D FF 1D 28 30 27 3F F9 08 2D FF 2C 2E 2B 1E FF 1D 28 1E 2C 27 4D 2D FF 2C 1E 1E 26 FF 25 22 24 1E FF 22 2D 41 FA F6 01 32 FF 2D 21 1E FF 30 1A 32 42 FF 32 28 2E FF 2C 1E 1E 26 FF 29 2B 1E 2D 2D 32 F6 2C 2D 2B 28 27 20 41 FA F6 18 28 2E FF 26 22 20 21 2D FF 1B 1E FF 1A 1B 25 1E FF 2D 28 FF 29 2E 25 25 FF 28 2E 2D
        db $12,$2D,$2B,$1A,$27,$20,$1E,$41,$FF,$16,$21,$1E,$27,$1E,$2F,$1E
        db $2B,$FF,$08,$FF,$25,$1E,$1A,$2F,$1E,$FF,$2D,$21,$1E,$F8,$21,$28
        db $2E,$2C,$1E,$FF,$22,$2D,$FF,$2C,$2D,$1A,$2B,$2D,$2C,$FF,$2B,$1A
        db $22,$27,$22,$27,$20,$41,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        db $FF,$FF,$FF,$FF,$FB,$12,$2D,$2B,$1A,$27,$20,$1E,$41,$FF,$16,$21
        db $1E,$27,$1E,$2F,$1E,$2B,$FF,$08,$FF,$25,$1E,$1A,$2F,$1E,$FF,$2D
        db $21,$1E,$F8,$21,$28,$2E,$2C,$1E,$FF,$22,$2D,$FF,$2C,$2D,$1A,$2B
        db $2D,$2C,$FF,$2B,$1A,$22,$27,$22,$27,$20,$41,$FF,$FF,$FF,$FF,$FF
        db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F9,$01,$32,$FF,$2D,$21
        db $1E,$FF,$30,$1A,$32,$42,$FF,$32,$28,$2E,$FF,$2C,$1E,$1E,$26,$FF
        db $29,$2B,$1E,$2D,$2D,$32,$FA,$F6,$2C,$2D,$2B,$28,$27,$20,$41,$FF
        db $F6,$18,$28,$2E,$FF,$26,$22,$20,$21,$2D,$FF,$1B,$1E,$FF,$1A,$1B
        db $25,$1E,$FF,$2D,$28,$FF,$29,$2E,$25,$25,$FF,$28,$2E,$2D,$FF

    org $3CEDA7
        ; was 0E 2E 2D 2C 22 1D 1E FF 1D 2E 2B 22 27 20
        db $13,$2B,$1E,$1E,$1C,$2E,$2D,$2D,$22,$27,$20,$FF,$22,$27

    org $3CF748
        ; was 16 1E FF 2C 21 28 2E 25 1D FF 1C 28 26 1E FF 1B 1A 1C 24 FF 21 1E 2B 1E F6 1A 1F 2D 1E 2B FF 2D 21 1A 2D 41
        db $18,$28,$2E,$FF,$1A,$25,$2C,$28,$FF,$27,$1E,$1E,$1D,$FF,$2D,$21
        db $1E,$FF,$01,$28,$28,$24,$FF,$28,$1F,$F6,$0C,$2E,$1D,$28,$2B,$1A
        db $41,$FF,$FF,$FF

endif

endif
