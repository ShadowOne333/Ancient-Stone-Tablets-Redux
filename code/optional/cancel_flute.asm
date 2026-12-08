; Cancel flute transport (all weeks)
;
; Original patch: Con
; Original files: ast_cancel_flute/ast_cancel_flute_w1-4.ips
;
; The bird summoned with the flute can be cancelled.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_cancel_flute

org $06F2C0
    ; (free space)
    lda.l $7F5006
    cmp.b #$01
    beq CancelFlute_06F2CC
    jsl.l $82E0A5
CancelFlute_06F2CC:
    lda.b #$00
    sta.l $7F5006
    rtl

org $06F2E0
    ; (free space)
CancelFlute_06F2E0:
    lda.b $F2
    ora.b $F0
    and.b #$C0
    bne CancelFlute_06F2EC
    jml.l $8A80DE
CancelFlute_06F2EC:
    inc.w $0200
    lda.b $F0
    cmp.b #$80
    beq CancelFlute_06F2F6
    rtl
CancelFlute_06F2F6:
    lda.b #$01
    sta.l $7F5006
    rtl

org $06F3A0
    db $00

org $06F3A1
    db $3C,$3C,$42,$32,$CD,$3C,$C3,$32,$CD,$32,$CD,$3C,$42,$00,$3C,$3C
    db $3C,$7E,$46,$FF,$DF,$FF,$DB,$FF,$CD,$FF,$FF,$7E,$46,$3C,$3C

org $06F3D0
    db $00

org $06F3D1
    ; (free space)
CancelFlute_06F3D1:
    sta.b $0B
    ldx.b #$10
    lda.b $1A
    and.b #$10
    beq CancelFlute_06F3DC
    rtl
CancelFlute_06F3DC:
    lda.b $11
    cmp.b #$0A
    beq CancelFlute_06F3E3
    rtl
CancelFlute_06F3E3:
    lda.b #$7E
    sta.b $0D
    lda.b #$38
    sta.b $0C
    stz.b $0B
    clc
    lda.b $0E
    adc.b #$04
    sta.b $0E
    clc
    lda.b $0F
    adc.b #$04
    sta.b $0F
    rtl

org $0A8023
    ; replaces:
    ;   lda.b #$10
    ;   sta.b $C8
    jsl.l $86F400

org $0A80D0
    ; replaces:
    ;   lda.b $F2
    ;   ora.b $F0
    ;   and.b #$C0
    jml CancelFlute_06F2E0|$800000
    nop #2

if !week == 1 || !week == 2
    org $06F400
        ; (free space)
    CancelFlute_W12_06F400:
        lda.b #$10
        sta.b $C8
    CancelFlute_W12_06F404:
        lda.w $4212
        and.b #$80
        bne CancelFlute_W12_06F404
    CancelFlute_W12_06F40B:
        lda.w $4212
        and.b #$80
        beq CancelFlute_W12_06F40B
        rep #$30
        lda.w #$F3A0
        sta.w $4302
        lda.w #$47E0
        sta.w $2116
        sep #$30
        lda.b #$80
        sta.w $2115
        lda.b #$18
        sta.w $4301
        lda.b #$86
        sta.w $4304
        lda.b #$20
        sta.w $4305
        lda.b #$01
        sta.w $4300
        sta.w $420B
        rtl

    org $0A813C
        nop #2                        ; was beq $8160

    org $0A8159
        ; replaces:
        ;   sta.b $0B
        ;   ldx.b #$10
        jsl CancelFlute_06F3D1|$800000

    org $0A8233
        ; replaces:
        ;   lda.b $E0
        ;   brl $CB5A
        cpy.w #$86F2

endif

if !week == 3 || !week == 4
    org $06F400
        ; (free space)
    CancelFlute_W34_06F400:
        lda.b #$10
        sta.b $C8
    CancelFlute_W34_06F404:
        lda.w $4212
        and.b #$80
        bne CancelFlute_W34_06F404
    CancelFlute_W34_06F40B:
        lda.w $4212
        and.b #$80
        beq CancelFlute_W34_06F40B
        rep #$30
        lda.w #$F3A0
        sta.w $4302
        lda.w #$47E0
        sta.w $2116
        sep #$30
        lda.b #$80
        sta.w $2115
        lda.b #$18
        sta.w $4301
        lda.b #$86
        sta.w $4304
        lda.b #$20
        sta.w $4305
        lda.b #$01
        sta.w $4300
        sta.w $420B
        rtl

    org $06F43F
        ; was EF
        db $FF

    org $0A813A
        nop #2                        ; was beq $815E

    org $0A8157
        ; replaces:
        ;   sta.b $0B
        ;   ldx.b #$10
        jsl CancelFlute_06F3D1|$800000

    org $0A8231
        ; replaces:
        ;   lda.b $E0
        ;   brl $CB58
        cpy.w #$86F2

endif

endif
