; Stronger bosses (all weeks)
;
; Original patch: Con ("Master Quest boss patches")
; Original files: ast_str_boss/w1-4_str_boss.ips
;
; "this patch makes the bosses need twice as much hits than normal."
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_stronger_bosses

if !week == 1
    org $059E10
        lda.b #$60                     ; was lda.b #$30

    org $0DB0DA
        ; was 06
        db $0C

    org $0DB124
        ; was 20
        db $40

endif

if !week == 2
    org $0DB15D
        ; was 10 04
        db $20,$08

    org $0DB163
        ; was 30
        db $60

    org $208805
        ; replaces:
        ;   tay
        ;   lda.l $7E010E
        ;   cmp.b #$06
        ;   beq $880F
        ;   rtl
        ;   lda.b $A0
        ;   cmp.b #$12
        ;   beq $8816
        ;   rtl
        ;   lda.l $7E0E50
        ;   cmp.b #$30
        ;   beq $881F
        ;   rtl
        ;   lda.b #$15
        ;   sta.w $012C
        ;   rtl
        ;   brk #$00
        lsr a
        tay
        lda.l $7E010E
        cmp.b #$06
        beq StrongerBosses_W2_208810
        rtl
    StrongerBosses_W2_208810:
        lda.b $A0
        cmp.b #$12
        beq StrongerBosses_W2_208817
        rtl
    StrongerBosses_W2_208817:
        lda.l $7E0E50
        cmp.b #$60
        beq StrongerBosses_W2_208820
        rtl
    StrongerBosses_W2_208820:
        lda.b #$15
        sta.w $012C
        rtl

endif

if !week == 3
    org $0DB125
        ; was 10
        db $20

    org $0DB159
        ; was 30
        db $60

endif

if !week == 4
    org $06DF61
        jsl StrongerBosses_W4_06F260|$800000 ; was lda.l $8DB84F,x

    org $06F260
        ; (free space)
    StrongerBosses_W4_06F260:
        lda.l $0000A0
        cmp.b #$2A
        beq StrongerBosses_W4_06F26D
        lda.l $8DB84F,x
        rtl
    StrongerBosses_W4_06F26D:
        cpx.b #$23
        beq StrongerBosses_W4_06F27A
        cpx.b #$4A
        beq StrongerBosses_W4_06F281
        lda.l $8DB84F,x
        rtl
    StrongerBosses_W4_06F27A:
        ldx.b #$0B
        lda.l $8DB84F,x
        rtl
    StrongerBosses_W4_06F281:
        lda.b #$09
        rtl

    org $0DB173
        ; was 40 18
        db $80,$36

    org $0DB19C
        ; was 28 08 08
        db $50,$10,$10

    org $1D8F57
        cmp.b #$04                     ; was cmp.b #$02

    org $1D8FD0
        cmp.b #$04                     ; was cmp.b #$02

endif

endif
