; English dub MSU-1 (all weeks; main ROM only, needs an MSU-1)
;
; Original patch: Conn (ast_w1-4_msu1.ips). Thanks in the original readme: mwreichelt
; (template, sd2snes support), Ikari_01, byuu, TheRetromancer, EmuandCo, qwertmode, SePH and
; others; voice actors Kira, Daniel, Onay, Erock, Smash, Collin and Wolff (FirebrandX, SFX);
; PCM files by Conn, Trovsky and Scratcher (based on DJ Emergency's and FirebrandX's work).
;
; The original broadcast with voice acting: each week starts with a video streamed from the
; MSU-1 data file, then the title, name select and the whole broadcast play as MSU-1 audio,
; and the spoken sublines are switched off. The broadcast audio starts at :06 and simply plays
; to its end; with Timeless the clock may hold at :55 for longer, and the audio then stops on
; its own (it does not loop).
;
; Single ROM changes:
;   - One MSU-1 set for the four weeks. Week w's tracks are 10*(w-1)+n (week 1: 1-4, week 2:
;     11-14, week 3: 21-24, week 4: 31-35), and the data file holds the four videos after a
;     table of their offsets (tools/msudub joins the original files; see the README).
;   - Each week's video plays when the week starts, also after the previous week has ended.
;     Without an MSU-1 the normal picture intro plays instead.
;   - The video player was at $C1:F000, over the first intro picture; it is in bank $3F here.
;   - With the sublines off, the original week ends on its results screen (as the Japanese
;     broadcast did). Here weeks 1-3 still go on to the next week as in Remove sublines,
;     after the broadcast audio has played to its end (or a button is pressed). Conn's
;     changes to the ending slides' code are left out, as the slides are not shown.
;   - The clock routine is the Timeless one, plus the audio start at :06 (Conn's version of
;     the routine left out the minute's save copies to make room).
;   - The IRQ handler keeps the registers intact before it tests the video flag.
; The patch's changes in the game's own banks are in msu_dub_game.asm (generated).

MSU_SEEK        = $2000     ; write: data offset (writing $2003 starts the seek)
MSU_DATA        = $2001     ; read: next data byte

Dub_VideoMode   = $7FFFD4   ; 2 while the video plays (its IRQ handler), as in the original
!Dub_Track      = (!week-1)*10

if !opt_msu_dub

assert !mq == 0, "the English dub is for the main ROM only"
assert !opt_msu_spc == 0, "the English dub and the MSU-1 SPC replacement are alternatives"

incsrc "msu_dub_game.asm"

; ---------------------------------------------------------------------------------------------
; Hooks
; ---------------------------------------------------------------------------------------------
org $288138
    jml Dub_Intro               ; was jml Kernel_Intro

org $00FFA5
    jml $A484F0                 ; reset: stop the MSU-1 first (msu_dub_game.asm, $24:84F0)
org $00FFA9
    jml Dub_Irq                 ; was jml $80835D

if !week == 4
    ; Ganon defeated: the dub goes straight on, without the seventh ending picture
    org $268F39
        jml $B28000             ; was jml Kernel_Picture_Ending7
endif

if !week != 4
    ; Week end without the ending slides (as in Remove sublines), then wait for the audio
    org $1CD296
        jml Kernel_EndWeek      ; was jml Kernel_Picture_Week<n>End1
    org WeekEnd_StartNextWeek
        jml Dub_EndWeek         ; was sei : sep #$30 : phk
endif

; ---------------------------------------------------------------------------------------------
org $3FE000

Dub_Intro:
    sep #$30
    lda.l MSU_ID
    cmp.b #$53                  ; "S"
    beq .msu
    jml Kernel_Intro            ; no MSU-1: the picture intro
.msu:
    lda.b #$00
    sta.l WeekState_SkipIntro
    jml Dub_Video|$800000       ; (FastROM mirror; banks $A0-$BF show this block here)

; IRQ: during the video it only flags the frame, otherwise it is the game's handler.
Dub_Irq:
    php
    sep #$20
    pha
    lda.l Dub_VideoMode
    cmp.b #$02
    beq .video
    pla
    plp
    jml $80835D
.video:
    lda.b #$01
    sta.l $000012               ; frame flag
    lda.l $004211               ; acknowledge
    pla
    plp
    rti

; Timeless clock routine, end (code/timeless/clock.asm): the broadcast audio (track 4, loaded
; at name select) starts at :06.
Dub_StoreMinuteEnd:
    pha
    lda.l Clock_Minute
    cmp.b #!MINUTE_FIRST
    bne .done
    lda.b #$01                  ; play once
    sta.l $002007
.done:
    pla
    rep #$20
    rtl

; Weeks 1-3, end of the week (code/week_end.asm, WeekEnd_StartNextWeek): the last picture of
; the game stays, dimmed, while the broadcast audio plays its ending narration to the end; a
; button skips it.
Dub_EndWeek:
    sei
    sep #$30
    lda.b #$01                  ; joypad auto-read only
    sta.l $004200
    lda.l MSU_ID
    cmp.b #$53
    bne .done
    lda.b #$07                  ; half brightness
    sta.l $002100
    ldx.b #$00                  ; 1 once all buttons are up
.frame:
-   lda.l $004212               ; next vblank, auto-read finished
    bpl -
-   lda.l $004212
    lsr
    bcs -
    lda.l MSU_STATUS
    and.b #$10                  ; audio playing?
    beq .done
    lda.l $004218
    ora.l $004219
    beq .up
    cpx.b #$00
    bne .done                   ; a button pressed after all were up
    bra .next
.up:
    ldx.b #$01
.next:
-   lda.l $004212
    bmi -
    bra .frame
.done:
    lda.b #$00
    pha
    plb
    jml $00F0A1                 ; (after sei : sep #$30 : phk : plb)

; ---------------------------------------------------------------------------------------------
; Video player (Conn's, from $C1:F000)
;
; The video is shown on a mode 3 (256-colour) background. Each frame's tiles are streamed by
; DMA from MSU_DATA into one half of VRAM while the other half is shown, then its palette.
; The stream starts with a header: frame count (16-bit), tile transfers per frame, then the
; count for every n-th frame and n (so the frame rate averages out).
; Any button ends the video. Track !Dub_Track+1 is its audio.
; ---------------------------------------------------------------------------------------------
Dub_Video:
    sep #$20
    jsr Dub_StopIrq
    jsr Dub_ClearDma
    jsr Dub_WaitVblank
    jsr Dub_InitRegisters
    nop #3
    lda.b #$01
    sta.w $420D                 ; FastROM
    jsr Dub_InitVram
    jsr Dub_ScreenOff
    jsr Dub_InitHdma
    jsr Dub_InitScreen
    sep #$20
    jsr Dub_OpenVideo
    cli
    jsr Dub_PlayVideo
    jmp Dub_VideoEnd

Dub_ClearDma:
    stz.w $420B
    stz.w $420C
    stz.w $4310 : stz.w $4311 : stz.w $4312 : stz.w $4313 : stz.w $4314
    stz.w $4320 : stz.w $4321 : stz.w $4322 : stz.w $4323 : stz.w $4324
    stz.w $4330 : stz.w $4331 : stz.w $4332 : stz.w $4333 : stz.w $4334
    stz.w $4340 : stz.w $4341 : stz.w $4342 : stz.w $4343 : stz.w $4344
    stz.w $4350 : stz.w $4351 : stz.w $4352 : stz.w $4353 : stz.w $4354
    stz.w $4360 : stz.w $4361 : stz.w $4362 : stz.w $4363 : stz.w $4364
    rts

Dub_WaitVblank:
-   lda.w $4212
    and.b #$80
    bne -
-   lda.w $4212
    and.b #$80
    beq -
    rts

Dub_ScreenOff:
    sep #$20
    rep #$10
    stz.w $2130
    rts

; DMA arguments for Dub_Dma
Dub_DmaSource   = $000A     ; 24-bit
Dub_DmaDest     = $000D     ; B-bus register
Dub_DmaSize     = $000E
Dub_DmaMode     = $0010

macro dub_dma(mode, source, size, dest)
    lda.b #<mode>
    sta.w Dub_DmaMode
    ldx.w #<source>
    lda.b #<source>>>16
    stx.w Dub_DmaSource+1
    sta.w Dub_DmaSource
    ldx.w #<size>
    stx.w Dub_DmaSize
    lda.b #<dest>
    sta.w Dub_DmaDest
    jsr Dub_Dma
endmacro

Dub_InitVram:
    sep #$20
    rep #$10
    stz.w $4200
    stz.w $420B
    stz.w $420C
    ldx.w #$0000
    stx.w $2116
    %dub_dma($09, Dub_Zero, $0000, $18)         ; clear VRAM
    ldx.w #$3F80
    stx.w $2116
    %dub_dma($01, Dub_TileMap, $0100, $18)
    ldx.w #$7F80
    stx.w $2116
    %dub_dma($01, Dub_TileMap2, $0020, $18)
    ldx.w #$0000
    stx.w $2102
    %dub_dma($08, Dub_Zero, $0220, $04)         ; clear OAM
    rts

Dub_InitScreen:
    sep #$20
    rep #$10
    lda.b #$13 : sta.w $2105    ; mode 3
    lda.b #$3C : sta.w $2107
    lda.b #$00 : sta.w $210B
    lda.b #$01 : sta.w $212C
    lda.b #$01 : sta.w $212D
    lda.b #$20 : sta.w $2125
    lda.b #$10 : sta.w $2126
    lda.b #$EF : sta.w $2127
    lda.b #$40 : sta.w $2130
    stz.w $2121
    lda.b #$0F : sta.w $2100
    rts

Dub_InitRegisters:
    sep #$20
    rep #$10
    stz.w $4200
    lda.b #$FF
    sta.w $4201
    stz.w $4202 : stz.w $4203 : stz.w $4204 : stz.w $4205 : stz.w $4206 : stz.w $4207
    stz.w $4208 : stz.w $4209 : stz.w $420A : stz.w $420B : stz.w $420C : stz.w $420D
    lda.b #$8F
    sta.w $2100
    stz.w $2101 : stz.w $2102 : stz.w $2103 : stz.w $2105 : stz.w $2106 : stz.w $2107
    stz.w $2108 : stz.w $2109 : stz.w $210A : stz.w $210B : stz.w $210C
    stz.w $210D : stz.w $210D : stz.w $210E : stz.w $210E : stz.w $210F : stz.w $210F
    stz.w $2110 : stz.w $2110 : stz.w $2111 : stz.w $2111 : stz.w $2112 : stz.w $2112
    stz.w $2113 : stz.w $2113 : stz.w $2114 : stz.w $2114
    lda.b #$80
    sta.w $2115
    stz.w $2116 : stz.w $2117 : stz.w $211A
    stz.w $211B
    lda.b #$01
    sta.w $211B
    stz.w $211C : stz.w $211C : stz.w $211D : stz.w $211D
    stz.w $211E
    sta.w $211E
    stz.w $211F : stz.w $211F : stz.w $2120 : stz.w $2120
    stz.w $2121 : stz.w $2123 : stz.w $2124 : stz.w $2125 : stz.w $2126 : stz.w $2127
    stz.w $2128 : stz.w $2129 : stz.w $212A : stz.w $212B : stz.w $212C : stz.w $212D
    stz.w $212E : stz.w $212F : stz.w $2130 : stz.w $2131
    lda.b #$E0
    sta.w $2132
    stz.w $2133
    rts

Dub_Zero:
    dw $0000

; HDMA tables: brightness ($2100), BG1 scroll ($210D-$210E), BG1 tile map ($2107)
Dub_HdmaBrightness:
    db $28,$8F, $7F,$0F, $11,$0F, $01,$8F, $00
Dub_HdmaScroll:
    db $38 : dw $0000,$0197
    db $10 : dw $0100,$0187
    db $10 : dw $0000,$0187
    db $10 : dw $0100,$0177
    db $10 : dw $0000,$0177
    db $10 : dw $0100,$0167
    db $10 : dw $0000,$0167
    db $10 : dw $0100,$0157
    db $10 : dw $0000,$0117
    db $00
Dub_HdmaTileMap:
    db $28,$BC, $7F,$BC, $01,$BC, $01,$FC, $00

Dub_TileMap:
    dw $0000,$0000,$0002,$0004,$0006,$0008,$000A,$000C,$000E,$0020,$0022,$0024,$0026,$0028,$002A,$0000
    dw $0000,$002C,$002E,$0040,$0042,$0044,$0046,$0048,$004A,$004C,$004E,$0060,$0062,$0064,$0066,$0000
    dw $0000,$0068,$006A,$006C,$006E,$0080,$0082,$0084,$0086,$0088,$008A,$008C,$008E,$00A0,$00A2,$0000
    dw $0000,$00A4,$00A6,$00A8,$00AA,$00AC,$00AE,$00C0,$00C2,$00C4,$00C6,$00C8,$00CA,$00CC,$00CE,$0000
    dw $0000,$00E0,$00E2,$00E4,$00E6,$00E8,$00EA,$00EC,$00EE,$0100,$0102,$0104,$0106,$0108,$010A,$0000
    dw $0000,$010C,$010E,$0120,$0122,$0124,$0126,$0128,$012A,$012C,$012E,$0140,$0142,$0144,$0146,$0000
    dw $0000,$0148,$014A,$014C,$014E,$0160,$0162,$0164,$0166,$0168,$016A,$016C,$016E,$0180,$0182,$0000
    dw $0000,$0184,$0186,$0188,$018A,$018C,$018E,$01A0,$01A2,$01A4,$01A6,$01A8,$01AA,$01AC,$01AE,$0000
Dub_TileMap2:
    dw $0000,$01C0,$01C2,$01C4,$01C6,$01C8,$01CA,$01CC,$01CE,$01E0,$01E2,$01E4,$01E6,$01E8,$01EA,$0000

; Seeks to this week's video: the data file starts with four 32-bit offsets, one per week
; (Conn's player started at offset 0 of the week's own file).
Dub_OpenVideo:
    sep #$20
    rep #$10
    ldx.w #(!week-1)*4
    stx.w MSU_SEEK
    ldx.w #$0000
    stx.w MSU_SEEK+2
-   bit.w MSU_STATUS
    bmi -
    lda.w MSU_DATA : pha
    lda.w MSU_DATA : pha
    lda.w MSU_DATA : pha
    lda.w MSU_DATA : xba
    pla : sta.w MSU_SEEK+2
    pla : sta.w MSU_SEEK+1
    pla : sta.w MSU_SEEK
    xba : sta.w MSU_SEEK+3      ; starts the seek
-   bit.w MSU_STATUS
    bmi -
    stx.w MSU_TRACK             ; (X = 0)
-   bit.w MSU_STATUS
    bvs -
    ldx.w #$0000
    stx.w $2116
    lda.b #$04
    sta.w Dub_Half
    sta.w $210B
    ldx.w #MSU_DATA
    stx.w $4302
    stz.w $4304
    lda.b #$01
    sta.w Dub_StartAudio
    rts

; variables (bank $00)
Dub_Frames      = $0002     ; 2: transfers per frame normally / every n-th frame, 3: n
Dub_Transfers   = $0004     ; transfers in this frame
Dub_FrameCount  = $0005
Dub_Total       = $0006     ; 16-bit: frames left
Dub_StartAudio  = $0008
Dub_Half        = $0009     ; VRAM half being written
Dub_NewFrame    = $0012     ; set by the IRQ
Dub_Transfer    = $0020
Dub_Normal      = $0021

Dub_PlayVideo:
    sep #$20
    rep #$10
    stz.w Dub_Transfer
    lda.w MSU_DATA : sta.w Dub_Total
    lda.w MSU_DATA : sta.w Dub_Total+1
    lda.w MSU_DATA : sta.w Dub_Transfers : sta.w Dub_Normal
    lda.w MSU_DATA : sta.w Dub_Frames
    lda.w MSU_DATA : sta.w Dub_Frames+1
    lda.b #$01
    sta.w Dub_FrameCount
    ldx.w Dub_Total
    dex
.wait:
    lda.w Dub_NewFrame
    beq .wait
    jsr Dub_CheckButton
    lda.w Dub_Transfer
    cmp.b #$02
    bpl .skip_dma
    lda.b #$18                  ; tiles: MSU_DATA -> VRAM
    sta.w $4301
    lda.b #$09
    sta.w $4300
    ldy.w #$3F80
    sty.w $4305
    lda.b #$01
    sta.w $420B
.skip_dma:
    inc.w Dub_Transfer
    lda.w Dub_Transfer
    cmp.w Dub_Transfers
    bne .wait
    lda.w Dub_StartAudio
    beq .playing
    lda.b #$01
    jsr Dub_PlayAudio
    stz.w Dub_StartAudio
.playing:
    lda.w Dub_FrameCount
    cmp.w Dub_Frames+1
    bne .normal
    stz.w Dub_FrameCount
    lda.w Dub_Frames
    bra .set
.normal:
    lda.w Dub_Normal
    inc.w Dub_FrameCount
.set:
    sta.w Dub_Transfers
    stz.w Dub_Transfer
    dex
    beq .end
    stz.w $2121                 ; palette: MSU_DATA -> CGRAM
    lda.b #$22
    sta.w $4301
    lda.b #$08
    sta.w $4300
    ldy.w #$0200
    sty.w $4305
    lda.b #$01
    sta.w $420B
    lda.w Dub_Half
    bne .second_half
    lda.b #$04
    sta.w $210B
    sta.w Dub_Half
    ldy.w #$0000
    sty.w $2116
    jmp Dub_NextFrame
.second_half:
    stz.w $210B
    stz.w Dub_Half
    ldy.w #$4000
    sty.w $2116
    jmp Dub_NextFrame
.end:
    stz.w MSU_CONTROL
    rts

Dub_NextFrame:
    jsr Dub_ReadJoypad
    lda.b $F4
    beq +
    ldx.w #$0001                ; a button: last frame
+   jmp Dub_PlayVideo_wait

Dub_CheckButton:
    jsr Dub_ReadJoypad
    lda.b $F4
    beq +
    ldx.w #$0001
+   stz.w Dub_NewFrame
    rts

Dub_PlayAudio:
    lda.b #$FF
    sta.w MSU_VOLUME
    lda.b #!Dub_Track+1         ; the video's audio (was track 1)
    sta.w MSU_TRACK
    stz.w MSU_TRACK+1
-   bit.w MSU_STATUS
    bvs -
    lda.b #$01
    sta.w MSU_CONTROL
    lda.b #$F1
    sta.w APU_MUSIC
    sta.w Music_Current
    rts

; $F4: buttons newly pressed (high byte of joypad 1)
Dub_ReadJoypad:
    phy
    lda.w $4219
    sta.b $F0
    tay
    eor.b $F8
    and.b $F0
    sta.b $F4
    sty.b $F8
    ply
    rts

Dub_VideoEnd:
    sep #$30
    sei
    stz.w $4200
    stz.w $420C
    inc.w $0136
    lda.b #$FF
    sta.w APU_MUSIC
    jsl $A080D0
    lda.b #$81
    sta.w $4200
    lda.b #$01
    sta.l $7F503F
    lda.b #$00
    sta.l $7FFFF0
    lda.b #$01
    sta.l Dub_VideoMode
    stz.w $2107
    stz.w $420C
    stz.b $10
    jml Game_TitleAfterIntro

Dub_StopIrq:
    stz.w $4200
    stz.b $12
    rts

Dub_Dma:
    rep #$10
    sep #$20
    lda.w Dub_DmaMode
    sta.w $4300
    lda.w Dub_DmaDest
    sta.w $4301
    lda.w Dub_DmaSource
    ldx.w Dub_DmaSource+1
    stx.w $4302
    sta.w $4304
    ldx.w Dub_DmaSize
    stx.w $4305
    lda.b #$01
    sta.w $420B
    rts

macro hdma(channel, mode, register, table)
    lda.b #<mode>
    sta.w $43<channel>0
    lda.b #<register>
    sta.w $43<channel>1
    lda.b #<table>>>16
    ldy.w #<table>
    sty.w $43<channel>2
    sta.w $43<channel>4
endmacro

Dub_InitHdma:
    lda.b #$02
    sta.l Dub_VideoMode
    sep #$20
    rep #$10
    stz.w $420B
    stz.w $420C
    %hdma(1, $00, $00, Dub_HdmaBrightness)
    %hdma(2, $00, $07, Dub_HdmaTileMap)
    %hdma(3, $03, $0D, Dub_HdmaScroll)
    ldx.w #$00B9
    stx.w $4209                 ; IRQ at line 185
    lda.b #$21
    sta.w $4200
    lda.b #$0E
    sta.w $420C
    jsr Dub_ReadJoypad
    rts

assert pc() <= $400000

endif
