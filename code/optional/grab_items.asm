; Grab items with sword (all weeks)
;
; Original patch: Con
; Original files: ast_grab_items/ast_grab_items.ips
;
; Items lying on the ground can be picked up by touching them with the sword.
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_grab_items

org $06E95B
    ; replaces:
    ;   adc.b #$00
    ;   sta.b $09
    jsl GrabItems_06F320|$800000

org $06F300
    ; (free space)
GrabItems_06F300:
    lda.w $0E20,x
    sec
    sbc.b #$D8
    bcs GrabItems_06F309
    rtl
GrabItems_06F309:
    lda.w $0E20,x
    sec
    sbc.b #$E7
    bcc GrabItems_06F312
    rtl
GrabItems_06F312:
    jmp GrabItems_06F32C

org $06F320
    ; (free space)
GrabItems_06F320:
    adc.b #$00
    sta.b $09
    lda.b $79
    beq GrabItems_06F329
    rtl
GrabItems_06F329:
    jmp GrabItems_06F300
GrabItems_06F32C:
    phy
    ldy.b $3C
    bpl GrabItems_06F333
    ply
    rtl
GrabItems_06F333:
    lda.w $E7DE,y
    beq GrabItems_06F33A
    ply
    rtl
GrabItems_06F33A:
    phx
    lda.b $2F
    asl a
    asl a
    asl a
    clc
    adc.b $3C
    tax
    inx
    ldy.b #$00
    lda.b $45
    clc
    adc.w $E6DA,x
    bpl GrabItems_06F350
    dey
GrabItems_06F350:
    clc
    adc.b $22
    sta.b $00
    tya
    adc.b $23
    sta.b $08
    ldy.b #$00
    lda.b $44
    clc
    adc.w $E75C,x
    bpl GrabItems_06F365
    dey
GrabItems_06F365:
    clc
    adc.b $20
    sta.b $01
    tya
    adc.b $21
    sta.b $09
    lda.w $E71B,x
    sta.b $02
    lda.w $E79D,x
    sta.b $03
    plx
    ply
    rtl

org $06F37C
    db $00,$00,$00,$00

endif
