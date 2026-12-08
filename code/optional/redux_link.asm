; Redux Link (all weeks)
;
; Original patch: ShadowOne333
; Original files: ast_mascot/redux_link.ips
;
; Gives Link (the boy mascot, the Satellaview player character) ALttP Redux's colour scheme
; (blonde hair).
;
; It goes on top of a mascot patch: the mascot patches make the boy Link, and this changes
; only his graphics and colours. Use it with one of them (the Master Quest ROMs already have
; Malon), applied after it. Its IPS is made against the ROM with Mascot - Malon; the boy is
; the same in every mascot patch.
;
; The graphics blocks are whole files, taken from a ROM with the Redux Link patch applied:
;   in-game sprites  0x80000-0x87000   ($10:8000; the girl's are at 0xC0000-0xC7000)
;   file select      0x121160-0x1211E0 ($24:9160; the girl's follow, up to 0x121260)
;   game over        0x131160-0x1311E0 ($26:9160; the girl's follow, up to 0x131260)

if !opt_redux_link

if !mq == 0
    assert !opt_mascot_impa+!opt_mascot_malon+!opt_mascot_saria+!opt_mascot_terra+!opt_mascot_terra2 == 1, "Redux Link goes on top of one mascot patch"
endif

;----------------------------------------
; Palette and sprite attributes modifications
;----------------------------------------
; Change Link's hair colour to match his official artwork
;----------------------------------------
; Green tunic
org $1BCA6C	; 0x0DCA6C
	dw $7FFF,$237E,$11B7,$369E,$14A5,$065E,$1078,$06FE,$3647,$3B68,$0A4A,$12EF,$2A5C,$1571,$7A18
	; Originally $7FFF,$237E,$11B7,$369E,$14A5,$01FF,$1078,$599D,$3647,$3B68,$0A4A,$12EF,$2A5C,$1571,$7A18

;----------------------------------------
; Blue tunic
; 0x0DCA8A
	dw $7FFF,$237E,$11B7,$369E,$14A5,$065E,$1078,$06FE,$6980,$7691,$26B8,$437F,$2A5C,$1199,$7A18
	; ALttP: $7FFF,$237E,$11B7,$369E,$14A5,$01FF,$1078,$599D,$6980,$7691,$26B8,$437F,$2A5C,$1199,$7A18
	; Originally $7FFF,$237E,$11B7,$369E,$14A5,$01FF,$1078,$599D,$6980,$7691,$0A4A,$12EF,$2A5C,$1199,$7A18

;----------------------------------------
; Red tunic
; 0x0DCAA8
	dw $7FFF,$237E,$11B7,$369E,$14A5,$065E,$1078,$06FE,$1057,$457E,$6DF3,$7EB9,$2A5C,$2227,$7A18
	; ALttP: $7FFF,$237E,$11B7,$369E,$14A5,$01FF,$1078,$599D,$1057,$457E,$6DF3,$7EB9,$2A5C,$2227,$7A18
	; Originally $7FFF,$237E,$11B7,$369E,$14A5,$01FF,$1078,$599D,$1057,$457E,$0A4A,$12EF,$2A5C,$2227,$7A18

;----------------------------------------
; Bunny palette (Unused?)
; 0x0DCAC6
	dw $7FFF,$237E,$11DA,$369E,$14A5,$01FF,$1078,$3D97,$3647,$3B68,$0A4A,$12EF,$567E,$1872,$7A18


;----------------------------------------
; Graphics
;----------------------------------------
org $108000	; 0x80000-0x87000 (in-game sprites)
    incbin "redux_link/Redux_Link.chr"

org $249160	; 0x121160-0x1211E0 (file select sprite)
    incbin "redux_link/Menu_Redux_Link.chr"

org $269160	; 0x131160-0x1311E0 (game over sprite)
    incbin "redux_link/GameOver_Redux_Link.chr"

;----------------------------------------
; File select palette: the boy's colours only (the girl's belong to the mascot patch)
;----------------------------------------
org $248F02	; 0x120F02
	dw $7FFF,$1078,$11B7,$369E,$14A5,$065E,$64A5,$463D,$295C,$3B68,$3647,$06FE,$463D,$1571,$7A18
	;dw $065E	; hair, was $01FF
	;dw $3647,$06FE	; as in the mascot patches, but hair $06FE instead of $237A

endif
