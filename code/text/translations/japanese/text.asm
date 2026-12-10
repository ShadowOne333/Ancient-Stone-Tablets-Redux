; Japanese text: where the original Japanese week ROMs keep it. Included by code/main.asm;
; dialogue.asm and descriptions.asm are made from dialogue.txt and descriptions.txt by
; tools/textconv (in build/japanese/text/; see code/text/README.md).

pushpc

; The dialogue, from $1C:8000. At boot the game scans it (1C:C098) to make the table of the
; messages, up to the address at 1C:C0F2. The table of the control codes' lengths follows
; it at $1C:C073.
org $1C8000
incsrc "dialogue.asm"
assert pc() <= $1CC073, "the dialogue is too long: it ends past $1C:C073"
org $1CC0A6 : db bank(Dialogue)|$80     ; bank of the scan
org $0E9938 : db bank(Dialogue)|$80     ; bank of the message loader
org $1CC0F2 : dw Dialogue_End           ; end of the scan

; The item descriptions (R button screen): three lines each, in bank $0D before their
; pointers. The translation's table at $0D:E070 turns their codes into the menu font's tiles.
org $0DD95D
incsrc "descriptions.asm"
assert pc() <= $0DE02E, "the item descriptions are too long: they end past $0D:E02E"
org $0DE02E
    %Descriptions_Pointers()

pullpc
