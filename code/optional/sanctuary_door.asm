; Sanctuary exit door (week 4)
;
; From ALttP Redux (ShadowOne333): the game has an unused special exit door for the
; Sanctuary, door type $0A. Redux draws it over the plain door the Sanctuary uses: its room
; data ends with the doors A1 02, A1 12, and Redux adds A1 0A.
;
; In AST the Sanctuary (where week 4 starts) is room $0E of week 4. Its data ends with the
; same two doors. The room data is packed with the next room's, so a copy with the extra
; door goes in free space and the room's pointer ($1F:8021 + 3 x room) points to it.
; Both editions (the Master Quest room differs only in its first bytes, which are copied).

if !opt_sanctuary_door && !week == 4

!SANCTUARY_PTR = $1F8021+($0E*3)
!sanctuary_room #= read3(!SANCTUARY_PTR)

assert read2(!sanctuary_room+5) == $FFF0, "Sanctuary room data: door list not found"
assert read4(!sanctuary_room+7) == $12A102A1 && read2(!sanctuary_room+11) == $FFFF, "Sanctuary room data: doors changed"

org !SANCTUARY_PTR
    dl Sanctuary_RoomData

org $3EFF00
Sanctuary_RoomData:
    ; header, objects and door list as in the original room
    db read1(!sanctuary_room+0), read1(!sanctuary_room+1), read1(!sanctuary_room+2)
    db read1(!sanctuary_room+3), read1(!sanctuary_room+4)
    db $F0, $FF                     ; doors:
    db $A1, $02                     ;   plain door, bottom
    db $A1, $12                     ;   its other half
    db $A1, $0A                     ;   Sanctuary exit door over them (new)
    dw $FFFF
assert pc() <= $3EFF40

; The door's tiles (10 x 8, row by row). Redux uses the game's own: a gold-bordered red mat in
; front of the door and daylight in the doorway (tiles $C0-$C5, $D1, $E8, $F8). AST draws
; other graphics with those tiles in this tileset (a red lattice), so the mat uses the
; Sanctuary carpet's tile ($1CC6), and the door's own tiles for the glow ($C4, $C5, $E8,
; $F8), the mat's border squares ($D0) and the step ($88, $89), which the Sanctuary shows only
; in this door, are put into VRAM as Redux shows them (sanctuary_door/light.bin,
; tools/gen/sanctuary_light.py, pixel for pixel), so the door looks as in Redux.
!SANCTUARY_DOOR_TILES = $00C343
assert read2(!SANCTUARY_DOOR_TILES) == $08D0 && read2(!SANCTUARY_DOOR_TILES+22) == $14C0 && read2(!SANCTUARY_DOOR_TILES+86) == $14C4, "door tiles moved"

!M = $1CC6                          ; red carpet
org !SANCTUARY_DOOR_TILES
    dw $08D0, $08D0, $08D0, $08D0, $08D0, $48D0, $48D0, $48D0, $48D0, $48D0
    dw $08D0, !M, !M, !M, !M, !M, !M, !M, !M, $48D0
    dw $08D0, !M, !M, !M, !M, !M, !M, !M, !M, $48D0
    dw $08D0, !M, !M, !M, !M, !M, !M, !M, !M, $48D0
    dw $097C, $097D, $097F, $14C4, $14C5, $54C5, $54C4, $497F, $497D, $497C
    dw $096C, $096D, $096F, $0908, $14E8, $54E8, $4908, $496F, $496D, $496C
    dw $095C, $095D, $095F, $0918, $14F8, $54F8, $4918, $495F, $495D, $495C
    dw $094C, $094D, $094F, $A888, $A889, $E889, $E888, $494F, $494D, $494C

endif

; The door's tiles go into VRAM in NMI while the Sanctuary is shown (week 4, dungeon play,
; room $0E), once each time the game has (re)loaded the room's graphics (entering it, after
; the map and such): each frame reads one word of VRAM back to see whether they are still
; there, and only if not, puts them in by DMA. (v1.9.5-1.9.7 wrote them by CPU every frame,
; which made NMI run long, so the screen's iris fade-in flickered.) Leaving the Sanctuary
; (outside, its only way out) loads other graphics anyway. In all weeks' images, as the NMI
; code can run from any of them.
if !opt_sanctuary_door
assert read2($008E37) == $17A5 && read2($008E39) == $AA0A && read2($008E3B) == $1764, "NMI updates moved"
org $008E37
    jsl Sanctuary_LightNMI          ; was lda.b $17 : asl : tax (A, X 8-bit)

!SL_CHECK = $2000+($D0*16)          ; VRAM word checked: the border square's first word
org $3EFD00
Sanctuary_LightNMI:
    lda.l $7E02B2
    cmp.b #$06                      ; week 4
    bne .done
    lda.l $7E0010
    cmp.b #$03                      ; dungeon play (ALttP's module 7)
    bne .done
    lda.l $7E00A1
    bne .done
    lda.l $7E00A0
    cmp.b #$0E                      ; the Sanctuary
    beq .go
.done:
    lda.b $17
    asl
    tax
    rtl
.go:
    lda.b #$80
    sta.w $2115
    rep #$20
    lda.w #!SL_CHECK
    sta.w $2116                     ; (setting the address fetches the word to read)
    lda.w $2139
    cmp.l Sanctuary_Light+(4*32)
    beq .done8                      ; still there
    ldx.b #6                        ; keep DMA channel 0 as it was
-   lda.w $4300,x
    pha
    dex
    dex
    bpl -
    lda.w #$1801 : sta.w $4300      ; to $2118/$2119, A-bus increasing
    sep #$20
    lda.b #Sanctuary_Light>>16 : sta.w $4304
    rep #$20
    lda.w #$2000+($C4*16) : ldx.b #0 : ldy.b #2 : jsr .dma      ; the glow: $C4-$C5
    lda.w #$2000+($E8*16) : ldx.b #2 : ldy.b #1 : jsr .dma      ;   $E8
    lda.w #$2000+($F8*16) : ldx.b #3 : ldy.b #1 : jsr .dma      ;   $F8
    lda.w #$2000+($D0*16) : ldx.b #4 : ldy.b #1 : jsr .dma      ; the mat's border
    lda.w #$2000+($88*16) : ldx.b #5 : ldy.b #2 : jsr .dma      ; the step: $88-$89
    ldx.b #0
-   pla
    sta.w $4300,x
    inx
    inx
    cpx.b #8
    bcc -
.done8:
    sep #$20
    jmp .done
.dma:                               ; A 16-bit: VRAM word; X: first tile in the data; Y: tiles
    sta.w $2116
    txa                             ; (X, Y 8-bit)
    and.w #$00FF
    asl #5
    clc
    adc.w #Sanctuary_Light
    sta.w $4302
    tya
    and.w #$00FF
    asl #5
    sta.w $4305
    sep #$20
    lda.b #$01
    sta.w $420B
    rep #$20
    rts
Sanctuary_Light:
    incbin "sanctuary_door/light.bin"
assert pc() <= $3EFF00

endif
