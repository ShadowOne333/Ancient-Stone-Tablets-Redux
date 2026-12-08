; Timeless patch by Conn (Con) and JamesBond007 (07/22/11), converted to asar source.
;
; "this patch will let the last minute loop until you found both Tablets (week 1-3) or
;  defeated Ganon (w4)"
;
; Two versions, as in the original release:
;   clock visible - built into the main ROM (original files timecrack_w1-4.ips)
;   clock hidden  - the "Timeless - hidden clock" optional patch, !opt_hidden_clock
;                   (original files timeless_w1-4.ips): the clock is not drawn, the magic
;                   meter takes its place and the minute chime is silenced.
; Records of the original IPS files that matched the ROM already are left out.
; Save RAM addresses use BW-RAM ($40:xxxx) instead of $70:xxxx (see code/bwram).

incsrc "clock.asm"

if !opt_hidden_clock
    incsrc "hidden_week!week.asm"
else
    incsrc "visible_week!week.asm"
endif
