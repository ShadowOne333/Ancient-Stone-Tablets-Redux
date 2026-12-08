;*****************************************************************
; 	Remove the low health beep
;*****************************************************************

if !opt_remove_low_health_beep

org $0ABD86	; 0x053D86
	lda #$00		; Originally LDA #$2B
endif
