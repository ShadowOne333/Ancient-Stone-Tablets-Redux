; Spanish text: in the same places as the English text. Included by code/main.asm;
; dialogue.asm and descriptions.asm are made from dialogue.txt and descriptions.txt by
; tools/textconv (in build/spanish/text/; see code/text/README.md).

pushpc

; The dialogue, from $3C:8000. At boot the game scans it (1C:C098) to make the table of the
; messages, up to the address at 1C:C0F2. The VWF font code follows it at $3C:FF00.
org $3C8000
incsrc "dialogue.asm"
assert pc() <= $3CFF00, "the dialogue is too long: it ends past $3C:FF00"
org $1CC0A6 : db bank(Dialogue)|$80     ; bank of the scan
org $0E9938 : db bank(Dialogue)|$80     ; bank of the message loader
org $1CC0F2 : dw Dialogue_End           ; end of the scan

; The item descriptions (R button screen), from $23:8000, and their pointers.
org $238000
incsrc "descriptions.asm"
assert pc() <= $23F000, "the item descriptions are too long: they end past $23:F000"
org $0DE02E
    %Descriptions_Pointers()

pullpc
