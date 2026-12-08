; Move blocks indefinitely (all weeks)
;
; From ALttP Redux: code/optional/move_blocks_infinitely.asm (Conn). A pushable block can be
; pushed again and again, instead of only once. While a block slides, the hookshot cannot be
; fired (it could go through the block).
;
; Same code as Redux's, at AST's addresses: AST is built on the Japanese ALttP, where these
; routines sit $D6 bytes (blocks) and $298 bytes (ancillae) further on than in Redux's US ROM.
;   RoomDraw_16x16Single, block attributes:  US $01:D87D  -> AST $01:D951
;   AddAncilla (sta $0C4A,x : tay):          US $09:9CEB  -> AST $09:9F6F
;   the arrow's ancilla slot, the same:      US $09:9D76  -> AST $09:9FFA
; $7E:D010 keeps the tile a moved block covered (unused RAM, as in Redux).

if !opt_move_blocks

assert read2($01D951) == $00A5 && read4($01D953) == $7F20009F, "block attribute write moved"
org $01D951
    nop #2
    jsl MoveBlocks_Attribute            ; was lda.b $00 : sta.l $7F2000,x

assert read2($099F6F) == $4A9D && read2($099F71) == $A80C && read2($099FFA) == $4A9D && read2($099FFC) == $A80C, "ancilla slot writes moved"
org $099F6F
    jsl MoveBlocks_AddAncilla           ; was sta.w $0C4A,x : tay
org $099FFA
    jsl MoveBlocks_AddAncilla           ; was sta.w $0C4A,x : tay

org $3EF000
MoveBlocks_Attribute:                   ; A, X 16-bit
    cmp.w #$2727                        ; the block has already moved from here?
    beq .moved
    lda.l $7F2000,x                     ; remember the tile under the block
    sta.l $7ED010
    lda.b $00                           ; and mark it moved
    sta.l $7F2000,x
    rtl
.moved:
    lda.l $7ED010                       ; put the remembered tile back
    sta.l $7F2000,x
    rtl

MoveBlocks_AddAncilla:                  ; A = ancilla type, 8-bit
    tay
    cmp.b #$1F                          ; the hookshot?
    beq .hookshot
    sta.w $0C4A,x
    rtl
.hookshot:
    lda.w $05FD                         ; is a block sliding?
    beq +
    rtl
+   lda.w $05FC
    beq +
    rtl
+   tya
    sta.w $0C4A,x
    rtl
assert pc() <= $3EF100

endif
