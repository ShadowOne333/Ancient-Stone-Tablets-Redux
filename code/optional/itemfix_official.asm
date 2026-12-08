; Item fix, official indoors (weeks 3-4)
;
; Original patch: Con, Duke Serkol
; Original files: itemfix/w3_itemfix_compl.ips, official_w4_itemfix_compl.ips
;
; "These patches prevent losing items, and let you have a full inventory at the end of week 4."
; Includes the shovel (can be bought in every week's shop), magic cape and Book of Mudora fixes.
; For the official dungeon layouts.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_itemfix_official

; addresses in the game that the code below branches to
ItemFix_x1FA0B0 = $1FA0B0

if !week == 3
    org $0ACC71
        jmp ItemFix_W3_0AF000          ; was sta.l $7EC9C2,x
        nop

    org $0AF000
        ; (free space)
    ItemFix_W3_0AF000:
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
        jsl ItemFix_W4_0AF030|$800000
        nop

    org $02D008
        ; replaces:
        ;   sta.b $A0
        ;   sta.w $048E
        jsl ItemFix_W4_0AF070|$800000
        nop

    org $02D99F
        jsl ItemFix_W4_0AF000|$800000  ; was lda.l $7EC14E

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
    ItemFix_W4_07F7A0:
        lda.b $A0
        cmp.b #$64
        bne ItemFix_W4_07F7AA
        ldy.b #$00
        bra ItemFix_W4_07F7BC
    ItemFix_W4_07F7AA:
        cmp.b #$74
        bne ItemFix_W4_07F7B2
        ldy.b #$01
        bra ItemFix_W4_07F7BC
    ItemFix_W4_07F7B2:
        cmp.b #$7D
        bne ItemFix_W4_07F7BA
        ldy.b #$02
        bra ItemFix_W4_07F7BC
    ItemFix_W4_07F7BA:
        ldy.b #$03
    ItemFix_W4_07F7BC:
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
        jsl ItemFix_W4_09F030|$800000  ; was jsl.l $89A057

    org $0984C3
        ; was 02
        db $04

    org $09867A
        ; replaces:
        ;   rep #$20
        ;   lda.l $8AEAE1,x
        ;   jsl.l $8AEB8C
        jsl ItemFix_W4_0AF430|$800000
        nop #2
        jsl ItemFix_W4_09F010|$800000

    org $09A897
        jsl ItemFix_W4_0AF420|$800000  ; was sta.l $7EF3CE

    org $09F010
        ; (free space)
    ItemFix_W4_09F010:
        lda.l $7EF341
        cmp.b #$01
        beq ItemFix_W4_09F01D
        jsl.l $8AEB8C
        rtl
    ItemFix_W4_09F01D:
        lda.b #$00
        sta.l $7E0398
        lda.b #$01
        sta.l $7E1E0C
        jsl.l $8AEB8C
        rtl

    org $09F02E
        db $FF,$FF

    org $09F030
        ; (free space)
    ItemFix_W4_09F030:
        lda.l $7EF341
        cmp.b #$01
        beq ItemFix_W4_09F043
        lda.b #$00
        sta.l $7E1E0C
        jsl.l $89A057
        rtl
    ItemFix_W4_09F043:
        lda.b #$00
        sta.l $7E0398
        lda.b #$01
        sta.l $7E1E0C
        jsl.l $89A057
        rtl

    org $0ACC71
        jmp ItemFix_W4_0AF200          ; was sta.l $7EC9C2,x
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
    ItemFix_W4_0AF000:
        sep #$20
        lda.l $7E008A
        cmp.b #$02
        bne ItemFix_W4_0AF012
        lda.l $7E010E
        cmp.b #$4F
        beq ItemFix_W4_0AF019
    ItemFix_W4_0AF012:
        rep #$20
        lda.l $7EC14E
        rtl
    ItemFix_W4_0AF019:
        lda.b #$02
        sta.l $0004DB
        lda.b #$20
        sta.l $7EF282
        lda.l $7EC14E
        rep #$20
        rtl

    org $0AF030
        ; (free space)
    ItemFix_W4_0AF030:
        sta.b $8A
        sta.w $040A
        cmp.b #$0A
        beq ItemFix_W4_0AF03E
        cmp.b #$00
        beq ItemFix_W4_0AF03E
        rtl
    ItemFix_W4_0AF03E:
        lda.b #$00
        sta.l $0004DB
        lda.l $80040A
        rtl

    org $0AF050
        ; (free space)
    ItemFix_W4_0AF050:
        sta.w $010E
        stz.w $010F
        rtl

    org $0AF070
        ; (free space)
    ItemFix_W4_0AF070:
        sta.b $A0
        sta.w $048E
        sep #$20
        cmp.b #$5E
        beq ItemFix_W4_0AF07E
        rep #$20
        rtl
    ItemFix_W4_0AF07E:
        lda.l $0004DB
        cmp.b #$02
        beq ItemFix_W4_0AF089
        rep #$20
        rtl
    ItemFix_W4_0AF089:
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
    ItemFix_W4_0AF200:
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
    ItemFix_W4_0AF400:
        sep #$30
        lda.l $7EF357
        cmp.b #$01
        beq ItemFix_W4_0AF410
        rep #$20
        jml.l $9BB78F
    ItemFix_W4_0AF410:
        lda.l $7EF37C
        rep #$20
        jml.l $9BB7FB

    org $0AF420
        ; (free space)
    ItemFix_W4_0AF420:
        sta.l $7EF3CE
        sta.l $7EF357
        rtl

    org $0AF430
        ; (free space)
    ItemFix_W4_0AF430:
        lda.l $7EF340
        cmp.b #$03
        bne ItemFix_W4_0AF446
        lda.l $7E008A
        cmp.b #$03
        bne ItemFix_W4_0AF446
        lda.b #$01
        sta.l $7EF357
    ItemFix_W4_0AF446:
        rep #$20
        lda.l $8AEAE1,x
        rtl

    org $0CE9B6
        nop #4                        ; was sta.l $7EF349

    org $1BB450
        ; replaces:
        ;   sta.w $010E
        ;   stz.w $010F
        jsl ItemFix_W4_0AF050|$800000
        nop #2

    org $1BB7F7
        jml ItemFix_W4_0AF400|$800000  ; was lda.l $7EF37C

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
        jsl ItemFix_W4_07F7A0|$800000  ; was lda.l $7EF349
        nop #2                        ; was cmp.b #$01
        bne ItemFix_x1FA0B0            ; was beq $A0B0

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
        jsr ItemFix_W4_209040
        cpx.w #$000E
        bne ItemFix_W4_20900B
        jmp.w $8110
    ItemFix_W4_20900B:
        cpx.w #$000C
        bne ItemFix_W4_209013
        jmp.w $8110
    ItemFix_W4_209013:
        clc
        adc.w #$2000
        jmp.w $8110

    org $209040
        ; (free space)
    ItemFix_W4_209040:
        pha
        lda.b $A0
        cmp.w #$001D
        beq ItemFix_W4_20904A
        pla
        rts
    ItemFix_W4_20904A:
        lda.w #$08E2
        sta.l $7E35E0
        lda.w #$08E1
        sta.l $7E35E2
        pla
        rts

    org $2A8348
        ; was $001B,$040E,$001B,$0411
        dw $007C,$007C,$00A8,$007C

    org $2A8528
        ; was $0000,$0298,$0000,$029A
        dw $0003,$0003,$0079,$00C1

    org $2A85F0
        ; was 1A 00 13 00 1A 00 22
        db $7C,$00,$7C,$00,$0C,$03,$7C

    org $2A8620
        ; was 03 00 03 00 79 00 C1
        db $22,$00,$00,$00,$22,$00,$7C

    org $2A8650
        ; was 59 00 57 00 D7 04 1B
        db $CC,$00,$CA,$00,$0C,$03,$A8

    org $2A8678
        ; was $0109,$00F9,$0000,$0000,$0001,$0087,$0001,$0009,$00FA,$010A,$0000,$0000
        dw $00CA,$00CA,$00A8,$00A8,$0001,$0087,$0001,$0009
        dw $00CA,$00CB,$00A8,$018B

    org $2A86C0
        ; was $0298,$01D8,$029A
        dw $0078,$0079,$0131

    org $2A86F0
        ; was $01D9,$0128,$007C,$007C,$00F9,$00FA,$00A2,$00A2,$00CA,$00CA,$007C,$007C,$00CB,$007C,$007C,$007C,$007C,$00CC,$007C,$007C,$0059,$0059,$01D8,$01D9
        dw $0176,$007C,$007C,$030C,$01FB,$01FE,$02AA,$02AB
        dw $00CA,$00CA,$007C,$007C,$00CB,$007C,$007C,$007C
        dw $007C,$00CC,$007C,$007C,$044E,$01FB,$018B,$02AB

    org $2A8780
        incbin "itemfix_official/week4_2A8780.bin"            ; 64 bytes

    org $2A87F0
        ; was $04D9,$001B,$04E7,$001B,$0022,$040E,$0022,$0411,$00B3,$00B3,$007C,$007C,$0410,$0022,$0413,$0022,$04D0,$0022,$01E6,$0022,$0000,$01DB,$0000,$01DD
        dw $0412,$00F5,$0176,$0412,$007C,$0176,$00F5,$0176
        dw $00B3,$00B3,$007C,$007C,$0001,$0079,$0001,$0009
        dw $0358,$0359,$007C,$007C,$040F,$0410,$007C,$007C

    org $2A8848
        ; was 00 00 A2 03 00 00 A3 03 22 00 11 04 91 02 11 04 9F 03 00 00 A0 03 00 00 E8 02 7C 00 ED 02 7C 00 1A 00 00 00 D6 03 00
        db $22,$00,$00,$00,$7C,$00,$7C,$00,$7C,$00,$7C,$00,$8B,$01,$7C,$00
        db $59,$00,$59,$00,$09,$00,$7B,$00,$E8,$02,$7C,$00,$ED,$02,$7C,$00
        db $59,$00,$59,$00,$7D,$00,$11

    org $2A8918
        ; was 67 01 68 01 6D 01 6E 01 00 00 25 00 00 00 D7 03 17 02 18 02 12 02 12 02 00 00 19 00 00 00 DF 03 E6 01 22 00 95 02 22 00 03 00 03 00 A0 00 00 00 22 00 00 00 DE 03 00
        db $56,$03,$5A,$03,$7C,$00,$7C,$01,$00,$00,$25,$00,$00,$00,$D7,$03
        db $17,$02,$18,$02,$12,$02,$12,$02,$D8,$00,$76,$01,$14,$02,$14,$02
        db $7C,$00,$D8,$00,$13,$02,$14,$02,$2A,$00,$81,$00,$2A,$00,$61,$00
        db $81,$00,$1B,$00,$61,$00,$1B

    org $2A8970
        ; was 00 00 00 00 D6 03 00 00 D7 03 D8 03 00 00 D7 03 00 00 00 00 00 00 DF 03 DD 03 DE 03 DE 03 00
        db $A3,$00,$7C,$00,$2B,$02,$7C,$00,$7C,$00,$A4,$00,$7C,$00,$2C,$02
        db $59,$00,$2E,$04,$5C,$00,$30,$04,$2F,$04,$59,$00,$31,$04,$5C

    org $2A89E8
        incbin "itemfix_official/week4_2A89E8.bin"            ; 64 bytes

    org $2A8A60
        ; was $0081,$001B,$0061,$001B
        dw $0000,$0000,$017F,$0180

    org $2A8AD4
        incbin "itemfix_official/week4_2A8AD4.bin"            ; 299 bytes

    org $2A8C72
        ; was A5 00 00 00 A5
        db $7E,$04,$00,$00,$00

    org $2A8CE8
        ; was 00 00 CC 04 00 00 CC 04 D0 04 00 00 E6 01 00
        db $98,$02,$D8,$01,$9A,$02,$7C,$00,$D9,$01,$28,$01,$7C,$00,$7C

    org $2A8D48
        ; was $001A,$0013,$001A,$040E,$0000,$0368
        dw $0003,$0003,$03B2,$0079,$047F,$0480

    org $2A8D78
        ; was D1 04 D1 04 00 00 00 00 7C 00 1E 02 1E 02 10 01 00 00 77 00 00 00 77
        db $64,$01,$72,$01,$70,$01,$74,$01,$7C,$00,$1E,$02,$1E,$02,$10,$01
        db $5A,$01,$31,$03,$5F,$01,$7C

    org $2A8E40
        ; was $0000,$0000,$0125,$007C,$0000,$0000,$007C,$0128
        dw $0332,$015A,$007C,$015F,$03E4,$0022,$03E4,$0022

    org $2A8E78
        incbin "itemfix_official/week4_2A8E78.bin"            ; 64 bytes

    org $2A8F08
        ; was $011A,$011A,$0059,$0059,$011A,$011A,$0059,$0057,$012E,$00F8,$012F,$00F8,$00F8,$011D,$00F8,$011D,$0022,$0000,$0022,$0000,$00F8,$011D,$0105,$0106,$0410,$0019,$0416,$0019
        dw $02A6,$02F2,$02A6,$007D,$038E,$02A6,$038E,$02A6
        dw $012E,$00F8,$012F,$00F8,$00F8,$011D,$00F8,$011D
        dw $0022,$0000,$0022,$0000,$00F8,$011D,$0105,$0106
        dw $0479,$02A6,$0479,$02A6

    org $2A8F70
        ; was E6 01 00 00 95 02 00 00 03 01 6A 00 03 01 6A
        db $7B,$00,$A6,$02,$7B,$00,$D6,$02,$9C,$02,$00,$00,$E1,$02,$00

    org $2A8FA0
        ; was $0106,$006A,$0059,$005A,$01E1,$01E2,$007C,$007C,$006A,$0000,$006A,$0000
        dw $0001,$0166,$0001,$0065,$01E1,$01E2,$007C,$007C
        dw $016E,$0160,$0161,$01CB

    org $2A9038
        incbin "itemfix_official/week4_2A9038.bin"            ; 64 bytes

    org $2A90D8
        incbin "itemfix_official/week4_2A90D8.bin"            ; 87 bytes

    org $2A91A0
        ; was 58 00 59 00 2A 00 00
        db $E6,$01,$22,$00,$95,$02,$22

    org $2A9200
        incbin "itemfix_official/week4_2A9200.bin"            ; 72 bytes

    org $2A92A0
        ; was 32 03 5A 01 7C 00 5F 01 ED 01 00 00 ED 01 00 00 00 00 87 01 00 00 87 01 D7 04 22 00 D9 04 22 00 E0 04 22 00 A2 00 91
        db $B2,$02,$7D,$00,$B2,$02,$32,$01,$ED,$01,$00,$00,$ED,$01,$00,$00
        db $00,$00,$87,$01,$00,$00,$87,$01,$8E,$01,$91,$01,$FB,$01,$FE,$01
        db $00,$00,$00,$00,$FF,$01,$00

    org $2A9358
        incbin "itemfix_official/week4_2A9358.bin"            ; 64 bytes

    org $2A93D0
        ; was 57 00 11 04 A5 00 11 04 00 00 A5 00 00 00 55 00 AD 00 AF 00 AD 00 33 03 7C 00 7D 00 81 00 4B 01 E8 02 A6 02 ED 02 A6 02 A6 02 F2 02 A6 02 7D
        db $D9,$01,$DB,$04,$7C,$00,$7C,$00,$D9,$04,$22,$00,$E7,$04,$22,$00
        db $AD,$00,$AF,$00,$AD,$00,$33,$03,$13,$04,$22,$00,$16,$04,$22,$00
        db $B2,$02,$4A,$01,$B2,$02,$7D,$00,$00,$00,$32,$04,$00,$00,$00

    org $2A94B8
        ; was $0000,$04D8,$0000,$04D8,$02A6,$02EC,$02A6,$02F0,$02F1,$02A6,$007B,$02A6,$00A5,$0411,$00A5,$0411
        dw $0001,$0000,$0001,$0000,$02A6,$02EC,$02A6,$02F0
        dw $02F1,$02A6,$007B,$02A6,$0011,$0000,$0011,$0000

    org $2A9910
        ; was $038E,$02A6,$038E,$02A6,$007B,$007C,$007B,$00D8,$0479,$02A6,$0479,$02A6
        dw $0433,$0000,$0000,$0000,$007B,$007C,$007B,$00D8
        dw $0000,$0000,$0400,$04A9

    org $2A99B0
        ; was $007B,$02A6,$007B,$02D6
        dw $0000,$0200,$04AA,$0000

    org $2A9AF0
        ; was 13 04 58 00 13 04 2A
        db $B2,$02,$7D,$00,$B2,$02,$7D

    org $2A9C08
        ; was $0000,$0000,$04D5,$04D6,$04D9,$0022,$04E7,$0022
        dw $018B,$018C,$0000,$0000,$02A1,$02A2,$044D,$044E

    org $2A9C42
        incbin "itemfix_official/week4_2A9C42.bin"            ; 261 bytes

    org $2A9D78
        ; was $001F,$007D,$030A,$0132,$001A,$00A1,$001A,$001B
        dw $0000,$0481,$0000,$049E,$0482,$0483,$049F,$04A0

    org $2A9DB8
        incbin "itemfix_official/week4_2A9DB8.bin"            ; 71 bytes

    org $2A9E20
        ; was 00 00 D0 00 00 00 D0 00 A2 00 A2 00 1D 00 1D
        db $12,$04,$12,$04,$12,$04,$00,$00,$62,$01,$20,$00,$1F,$00,$20

    org $2A9E50
        incbin "itemfix_official/week4_2A9E50.bin"            ; 136 bytes

    org $2A9F00
        ; was 02 03 22 00 02 03 22
        db $00,$00,$7D,$00,$00,$00,$00

    org $2A9F28
        ; was $001F,$001F,$030A,$030A,$0302,$01EB,$00F5,$001D
        dw $035E,$0000,$0000,$018E,$0000,$02A0,$0191,$044C

    org $2A9F68
        incbin "itemfix_official/week4_2A9F68.bin"            ; 191 bytes

    org $2AA078
        ; was AD 00 AD 00 52 01 31 03 03 00 03 00 0B 00 79 00 03 00 03 00 79 00 0B 00 AD 00 AD 00 32 03 52 01 1A 00 A1 00 1A 00 25 00 7B 01 7C 00 7D 01 7C
        db $B3,$00,$8B,$01,$B0,$02,$B0,$02,$12,$04,$00,$00,$12,$04,$00,$00
        db $01,$00,$83,$04,$01,$00,$A0,$04,$4D,$04,$4E,$04,$00,$00,$00,$00
        db $1A,$00,$A1,$00,$1A,$00,$25,$00,$65,$01,$19,$00,$6C,$01,$19

    org $2AA0C8
        incbin "itemfix_official/week4_2AA0C8.bin"            ; 79 bytes

    org $2AA138
        incbin "itemfix_official/week4_2AA138.bin"            ; 182 bytes

    org $2AA220
        incbin "itemfix_official/week4_2AA220.bin"            ; 176 bytes

    org $2AA398
        ; was $00AF,$01EB,$00AD,$022A
        dw $0218,$00D8,$007C,$007C

    org $2AA440
        ; was $007C,$0213,$007C,$0216
        dw $0415,$0416,$0059,$0059

    org $2AA4B8
        ; was 77 00 77 00 00 00 77
        db $D8,$00,$D8,$00,$D8,$00,$D8

    org $2AA508
        ; was $0215,$001F,$0218,$001F,$0077,$0077,$0077,$0000,$007C,$015A,$007C,$015F,$029A,$007C,$029B,$0081,$0103,$0022,$0106,$0022,$00AD,$032D,$001F,$032C
        dw $0000,$04AC,$0000,$0000,$005D,$0000,$0012,$0000
        dw $007C,$015A,$007C,$015F,$029A,$007C,$029B,$0081
        dw $0103,$0022,$0106,$0022,$007C,$030C,$0214,$0215

    org $2AA568
        ; was 2E 03 2E 03 A2 00 A2
        db $AD,$04,$00,$00,$00,$00,$00

    org $2AA5A8
        incbin "itemfix_official/week4_2AA5A8.bin"            ; 88 bytes

    org $2AA640
        ; was 2E 03 2F 03 7C 00 7C
        db $7C,$00,$7C,$00,$D8,$00,$D8

    org $2AA668
        ; was 00 00 7C 00 00 00 7C
        db $7C,$00,$76,$01,$D8,$00,$D8

    org $2AA6A0
        ; was 08 00 00 00 11 00 00 00 00 00 09 00 00 00 09 00 11 00 00 00 11 00 00 00 00 00 60 00 00 00 00 00 61 00 61 00 00 00 00 00 64 00 00 00 00 00 00
        db $B5,$00,$B6,$00,$7C,$00,$32,$01,$B3,$00,$B3,$00,$83,$01,$7C,$00
        db $B3,$00,$B3,$00,$7C,$00,$83,$01,$17,$02,$18,$02,$7C,$00,$7C,$00
        db $61,$00,$61,$00,$00,$00,$00,$00,$0C,$03,$A8,$00,$7C,$00,$7C

    org $2AAA28
        ; was 14 02 24 02 17 02 1D 02 7B 00 32 01 80 00 81
        db $D8,$00,$7C,$00,$13,$02,$14,$02,$22,$00,$23,$00,$B5,$00,$B6

    org $2AAAC0
        ; was $0000,$037B,$0000,$037F
        dw $049F,$04A0,$0079,$0079

    org $2AAB18
        incbin "itemfix_official/week4_2AAB18.bin"            ; 128 bytes

    org $2AAC58
        ; was 61 00 C4 02 00 00 00 00 C5 02 61 00 00 00 00 00 7C 00 53
        db $83,$01,$7C,$00,$86,$01,$7C,$00,$86,$01,$7C,$00,$7C,$00,$7C,$00
        db $7C,$00,$86

    org $2AAC98
        ; was $0153,$007C,$007C,$007C,$0089,$008B,$008B,$0027,$0145,$007D,$0145,$0132,$0061,$0061,$0003,$0008
        dw $00B2,$00B3,$0153,$007C,$0089,$008B,$008B,$0027
        dw $0145,$007D,$0145,$0132,$00B3,$00B4,$007C,$0153

    org $2AAD38
        ; was $00D0,$00D1,$0216,$0218,$008C,$008A,$0027,$007D,$0217,$0217,$0145,$0145,$0218,$0145,$0145,$0145,$0061,$0061,$0003,$0003,$0061,$0062,$0003,$008F
        dw $0188,$007C,$0189,$007C,$008C,$008A,$0027,$007D
        dw $0217,$0217,$0145,$0145,$0218,$0145,$0145,$0145
        dw $0153,$014A,$0153,$007D,$0153,$0188,$0153,$0189

    org $2AADB0
        ; was $0001,$0110,$0001,$0111
        dw $0000,$0000,$03A7,$0000

    org $2AAE10
        ; was $0079,$0079,$00B0,$007C
        dw $0188,$0153,$0189,$0153

    org $2AAFF0
        ; was 11 04 01 00 11 04 01
        db $EA,$01,$5C,$00,$61,$00,$62

    org $2AB1B0
        ; was $0411,$0003,$0411,$0079
        dw $007C,$0188,$007C,$0189

    org $2AB270
        ; was $0411,$007C,$0411,$0081
        dw $00B2,$00B3,$0153,$0153

    org $2AB2C0
        ; was $0411,$0061,$0414,$0003
        dw $00B3,$00B4,$0153,$0153

    org $2AB3F2
        ; was $007C,$007B,$007C
        dw $0188,$0153,$0189

    org $2AB4B0
        ; was $0001,$0001,$007C,$007C
        dw $0188,$007C,$0189,$0153

    org $2AB4E8
        ; was $0089,$007B,$0089,$00F6,$0221,$0214,$0217,$0217,$00D1,$007C,$0218,$007C,$0009,$0003,$0009,$007B,$007B,$007C,$007B,$02FC,$0063,$0064,$0011,$0001
        dw $007C,$007C,$0176,$007C,$0000,$0000,$0124,$0124
        dw $00D1,$007C,$0218,$007C,$007C,$0176,$0081,$0081
        dw $007B,$007C,$007B,$02FC,$007C,$007C,$007C,$0176

    org $2AB558
        incbin "itemfix_official/week4_2AB558.bin"            ; 79 bytes

    org $2AB5D0
        ; was 01 00 61 00 03 00 03 00 00 00 81 00 2A 00 61 00 81 00 00 00 61 00 1B 00 7C 00 7D 00 14 02 24 02 7C 00 D0 00 14 02 20 02 16 02 17 02 76 01 7C
        db $7C,$00,$76,$01,$76,$01,$76,$01,$00,$00,$81,$00,$2A,$00,$61,$00
        db $81,$00,$00,$00,$61,$00,$1B,$00,$7C,$00,$7D,$00,$14,$02,$24,$02
        db $7C,$00,$D0,$00,$14,$02,$20,$02,$76,$01,$7C,$00,$81,$00,$81

    org $2AB668
        ; was $0216,$0218,$007C,$007C
        dw $007C,$007C,$00F5,$0176

    org $2AB698
        incbin "itemfix_official/week4_2AB698.bin"            ; 192 bytes

    org $2AB788
        incbin "itemfix_official/week4_2AB788.bin"            ; 64 bytes

    org $2BCB38
        ; was C4
        db $A5

    org $2BE804
        incbin "itemfix_official/week4_2BE804.bin"            ; 74 bytes

    org $2BE874
        incbin "itemfix_official/week4_2BE874.bin"            ; 907 bytes

    org $2BEC76
        dw $04A1,$04AD

    org $2BEE00
        incbin "itemfix_official/week4_2BEE00.bin"            ; 511 bytes

    org $2BF200
        incbin "itemfix_official/week4_2BF200.bin"            ; 511 bytes

    org $2BF440
        dw $03D3,$0000,$042B,$042E,$03E0

    org $2BF5C6
        ; was 3F 01 42
        db $0B,$01,$0D

    org $2BF610
        incbin "itemfix_official/week4_2BF610.bin"            ; 223 bytes

    org $2BF718
        incbin "itemfix_official/week4_2BF718.bin"            ; 230 bytes

    org $2C9548
        ; was 23
        db $42

    org $2CB8D6
        ; was 3F 01 42
        db $0B,$01,$0D

    org $2CB98C
        ; was 44 01 EA 00 EA 00 4C
        db $28,$01,$EA,$00,$EA,$00,$29

    org $2CBCC6
        ; was 3F 01 42
        db $0B,$01,$0D

    org $2CDA46
        ; was 6B 01 70 01 DF 03 DF 03 DF 03 DF 03 DF 03 DF 03 6B 01 70
        db $2E,$01,$2F,$01,$DF,$03,$DF,$03,$DF,$03,$DF,$03,$DF,$03,$DF,$03
        db $2E,$01,$2F

    org $2CDACC
        ; was CF 01 62 00 62 00 D0
        db $30,$01,$62,$00,$62,$00,$31

    org $2CDB46
        ; was 71 01 70 01 DF 03 72 01 CB 04 C6 03 7A 01 DF 03 71 01 70
        db $2E,$01,$2F,$01,$DF,$03,$3D,$01,$CB,$04,$C6,$03,$5E,$01,$DF,$03
        db $2E,$01,$2F

    org $2CF558
        incbin "itemfix_official/week4_2CF558.bin"            ; 91 bytes

    org $2CF7B2
        ; was A5
        db $F0

    org $2DB72E
        ; was $0209,$020A
        dw $0176,$017C

    org $2DBF4A
        ; was 20 02
        db $7D,$01

    org $2DD8C6
        ; was 3F 01 42
        db $0B,$01,$0D

    org $2DDAB6
        ; was $00D8,$00DE
        dw $019D,$019E

    org $2DDB2E
        ; was 21 02
        db $A9,$01

    org $2DEB2E
        ; was $0222,$0254
        dw $01B1,$01C8

    org $2DF774
        ; was 3E 01 D7 05 C5 01 00 06 01 00 01 00 01 00 01 00 01 00 01 00 44 02 32 01 CE 05 BD 03 CF 05 D0 05 3E
        db $C9,$01,$D7,$05,$C5,$01,$00,$06,$01,$00,$01,$00,$01,$00,$01,$00
        db $01,$00,$01,$00,$44,$02,$32,$01,$CE,$05,$BD,$03,$CF,$05,$D0,$05
        db $C9

    org $2E8392
        ; was 7E 02
        db $D6,$01

    org $2E83BC
        ; was 7F 02
        db $E1,$01

    org $2EB776
        ; was 22 03
        db $E2,$01

    org $2EBB44
        ; was 24 03
        db $E7,$01

    org $2EBF42
        ; was 36 03
        db $EE,$01

    org $2EF252
        incbin "itemfix_official/week4_2EF252.bin"            ; 102 bytes

    org $2EF308
        incbin "itemfix_official/week4_2EF308.bin"            ; 116 bytes

    org $2EF3AC
        ; was $00FE,$06E4,$02EA,$02EA,$0399
        dw $027B,$06E4,$02EA,$02EA,$027D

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
