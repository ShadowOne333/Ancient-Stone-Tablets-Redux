; French text: in the same places as the English text, except for the end of the dialogue.
; Included by code/main.asm; dialogue.asm and descriptions.asm are made from dialogue.txt
; and descriptions.txt by tools/textconv (in build/french/text/; see code/text/README.md).

pushpc

; The dialogue, from $3C:8000. At boot the game scans it (1C:C098) to make the table of the
; messages: the French translation's code (at $3D:FF00, jumped to from 1C:C0F1) stops after
; 364 messages, and has moved the VWF font code to $3D:FFC0, so the whole bank is free.
org $3C8000
incsrc "dialogue.asm"
assert pc() <= $3D0000, "the dialogue is too long: it ends past bank $3C"
assert !Dialogue_Count == 364, "the French scan of the dialogue stops after 364 messages"
org $1CC0A6 : db bank(Dialogue)|$80     ; bank of the scan
org $0E9938 : db bank(Dialogue)|$80     ; bank of the message loader

; The item descriptions (R button screen), from $23:8000, and their pointers.
org $238000
incsrc "descriptions.asm"
assert pc() <= $23F000, "the item descriptions are too long: they end past $23:F000"
org $0DE02E
    %Descriptions_Pointers()

pullpc
