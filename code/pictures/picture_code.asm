; Changes to the code that comes with each full-screen picture.
;
; Every picture carries its own display code at $F000 in its second ROM bank. The pictures are
; now unpacked into WRAM bank $7F and run from $7F:F000, so this code is adjusted before
; compression: graphics are read from $7F, calls into the picture itself use bank $7F, and
; jumps to the next picture or back to the game go through the picture kernel.
;
; Assembled onto build/<config>/pictures.bin (all pictures, 64 KiB each, in the order of
; code/pictures/list.asm). Code offset $F000 of a picture = runtime address $7F:F000.

asar 1.91
norom
incsrc "list.asm"
incsrc "kernel_entry_points.asm"

macro picture(name)
    !pic #= (Picture_<name>*$10000)+$F000-$7FF000
endmacro

; Intro01 (week 1 ROM, banks $40-$41)
%picture(Intro01)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C1)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C1)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C0)
org !pic+$7FF1B0 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C1)
org !pic+$7FF245 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF24B : jml Kernel_Picture_Intro02        ; was $C3F000

; Intro02 (week 1 ROM, banks $42-$43)
%picture(Intro02)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C3)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C3)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C2)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C3)
org !pic+$7FF22E : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF234 : jml Kernel_Picture_Intro03        ; was $C5F000

; Intro03 (week 1 ROM, banks $44-$45)
%picture(Intro03)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C4)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C5)
org !pic+$7FF233 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF240 : jml Kernel_Picture_Intro04        ; was $C7F000

; Intro04 (week 1 ROM, banks $46-$47)
%picture(Intro04)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C6)
org !pic+$7FF19E : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C7)
org !pic+$7FF233 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF239 : jml Kernel_Picture_Intro05        ; was $C9F000

; Intro05 (week 1 ROM, banks $48-$49)
%picture(Intro05)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C9)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C9)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C8)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $C9)
org !pic+$7FF254 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF25A : jml Kernel_Picture_Intro06        ; was $CBF000

; Intro06 (week 1 ROM, banks $4A-$4B)
%picture(Intro06)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CB)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CB)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CA)
org !pic+$7FF19E : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CB)
org !pic+$7FF259 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF25F : jml Kernel_Picture_Intro07        ; was $CDF000

; Intro07 (week 1 ROM, banks $4C-$4D)
%picture(Intro07)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CD)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CD)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CC)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CD)
org !pic+$7FF240 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF246 : jml Kernel_Picture_Intro08        ; was $CFF000

; Intro08 (week 1 ROM, banks $4E-$4F)
%picture(Intro08)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CF)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CF)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CE)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $CF)
org !pic+$7FF254 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF25A : jml Kernel_Picture_Intro09        ; was $D1F000

; Intro09 (week 1 ROM, banks $50-$51)
%picture(Intro09)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D1)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D1)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D0)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D1)
org !pic+$7FF239 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23F : jml Kernel_Picture_Intro10        ; was $D3F000

; Intro10 (week 1 ROM, banks $52-$53)
%picture(Intro10)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D3)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D3)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D2)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D3)
org !pic+$7FF239 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23F : jml Kernel_Picture_Intro11        ; was $D5F000

; Intro11 (week 1 ROM, banks $54-$55)
%picture(Intro11)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D4)
org !pic+$7FF1B5 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D5)
org !pic+$7FF255 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF25B : jml Kernel_Picture_Intro12        ; was $D7F000

; Intro12 (week 1 ROM, banks $56-$57)
%picture(Intro12)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D6)
org !pic+$7FF19E : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D7)
org !pic+$7FF23D : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF243 : jml Kernel_Picture_Intro13        ; was $D9F000

; Intro13 (week 1 ROM, banks $58-$59)
%picture(Intro13)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D9)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D9)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D8)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $D9)
org !pic+$7FF236 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23C : jml Kernel_Picture_Intro14        ; was $DBF000

; Intro14 (week 1 ROM, banks $5A-$5B)
%picture(Intro14)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DB)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DB)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DA)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DB)
org !pic+$7FF236 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23C : jml Kernel_Picture_Intro15        ; was $DDF000

; Intro15 (week 1 ROM, banks $5C-$5D)
%picture(Intro15)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DD)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DD)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DC)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DD)
org !pic+$7FF236 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23C : jml Kernel_Picture_Intro16        ; was $DFF000

; Intro16 (week 1 ROM, banks $5E-$5F)
%picture(Intro16)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DF)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DF)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DE)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $DF)
org !pic+$7FF236 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23C : jml Kernel_Picture_Intro17        ; was $E1F000

; Intro17 (week 1 ROM, banks $60-$61)
%picture(Intro17)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E1)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E1)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E0)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E1)
org !pic+$7FF236 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF23C : jml Kernel_Picture_Intro18        ; was $E3F000

; Intro18 (week 1 ROM, banks $62-$63)
%picture(Intro18)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E3)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E3)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E2)
org !pic+$7FF19E : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E3)
org !pic+$7FF24B : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF251 : jml Kernel_Picture_Intro19        ; was $E5F000

; Intro19 (week 1 ROM, banks $64-$65)
%picture(Intro19)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E4)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E5)
org !pic+$7FF246 : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF24C : jml Kernel_Picture_Intro20        ; was $E7F000

; Intro20 (week 1 ROM, banks $66-$67)
%picture(Intro20)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E6)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E7)
org !pic+$7FF23E : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF249 : jml Kernel_Picture_Intro21        ; was $E9F000

; Intro21 (week 1 ROM, banks $68-$69)
%picture(Intro21)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E9)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E9)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E8)
org !pic+$7FF1B0 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $E9)
org !pic+$7FF25D : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF263 : jml Kernel_Picture_Intro22        ; was $EBF000

; Intro22 (week 1 ROM, banks $6A-$6B)
%picture(Intro22)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EB)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EB)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EA)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EB)
org !pic+$7FF23E : jml Kernel_ExitTo_A88690          ; was $A88690
org !pic+$7FF256 : jml Kernel_ExitTo_A88690          ; was $A88690

; Ending1 (week 4 ROM, banks $6C-$6D)
%picture(Ending1)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EC)
org !pic+$7FF1B0 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF243 : jml.l $7FF280                     ; runs from $7F now (was $EDF280)
org !pic+$7FF249 : jml.l $7FF280                     ; runs from $7F now (was $EDF280)
org !pic+$7FF286 : jml Kernel_Picture_Ending2        ; was $EFF000

; Ending2 (week 4 ROM, banks $6E-$6F)
%picture(Ending2)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EE)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF22C : jml Kernel_Picture_Ending5        ; was $F5F000
org !pic+$7FF232 : jml Kernel_Picture_Ending5        ; was $F5F000

; Ending3 (week 4 ROM, banks $70-$71)
%picture(Ending3)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F1)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F1)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F0)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F1)
org !pic+$7FF22C : jml Kernel_Picture_Ending4        ; was $F3F000
org !pic+$7FF232 : jml Kernel_Picture_Ending4        ; was $F3F000

; Ending4 (week 4 ROM, banks $72-$73)
%picture(Ending4)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F3)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F3)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F2)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F3)
org !pic+$7FF22C : jml Kernel_Picture_Ending5        ; was $F5F000
org !pic+$7FF232 : jml Kernel_Picture_Ending5        ; was $F5F000

; Ending5 (week 4 ROM, banks $74-$75)
%picture(Ending5)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F4)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF22C : jml Kernel_Picture_Ending6        ; was $F7F000
org !pic+$7FF232 : jml Kernel_Picture_Ending6        ; was $F7F000

; Ending6 (week 4 ROM, banks $76-$77)
%picture(Ending6)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F6)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF22C : jml Kernel_ExitTo_9CD22A          ; was $9CD22A
org !pic+$7FF232 : jml Kernel_ExitTo_9CD22A          ; was $9CD22A

; Ending7 (week 4 ROM, banks $78-$79)
%picture(Ending7)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F9)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F9)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F8)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F9)
org !pic+$7FF224 : jml Kernel_ExitTo_B28000          ; was $B28000
org !pic+$7FF22A : jml Kernel_ExitTo_B28000          ; was $B28000

; Ending8 (week 4 ROM, banks $7A-$7B)
%picture(Ending8)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $FB)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $FB)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $FA)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $FB)
org !pic+$7FF22C : jml Kernel_ExitTo_9CD22A          ; was $9CD22A
org !pic+$7FF232 : jml Kernel_ExitTo_9CD22A          ; was $9CD22A

; Week1End1 (week 1 ROM, banks $6C-$6D)
%picture(Week1End1)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EC)
org !pic+$7FF1B0 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF243 : jml Kernel_Picture_Week1End2      ; was $EFF000
org !pic+$7FF249 : jml Kernel_Picture_Week1End2      ; was $EFF000

; Week1End2 (week 1 ROM, banks $6E-$6F)
%picture(Week1End2)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EE)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF22C : jml Kernel_Picture_Week1End3      ; was $F5F000
org !pic+$7FF232 : jml Kernel_Picture_Week1End3      ; was $F5F000

; Week1End3 (week 1 ROM, banks $74-$75)
%picture(Week1End3)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F4)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF22C : jml Kernel_Picture_Week1End4      ; was $F7F000
org !pic+$7FF232 : jml Kernel_Picture_Week1End4      ; was $F7F000

; Week1End4 (week 1 ROM, banks $76-$77)
%picture(Week1End4)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F6)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF22C : jml Kernel_EndWeek                ; was $9CD21B
org !pic+$7FF232 : jml Kernel_EndWeek                ; was $9CD21B

; Week2End1 (week 2 ROM, banks $6C-$6D)
%picture(Week2End1)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EC)
org !pic+$7FF1B0 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF243 : jml Kernel_Picture_Week2End2      ; was $EFF000
org !pic+$7FF249 : jml Kernel_Picture_Week2End2      ; was $EFF000

; Week2End2 (week 2 ROM, banks $6E-$6F)
%picture(Week2End2)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EE)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF22C : jml Kernel_Picture_Week2End3      ; was $F5F000
org !pic+$7FF232 : jml Kernel_Picture_Week2End3      ; was $F5F000

; Week2End3 (week 2 ROM, banks $74-$75)
%picture(Week2End3)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F4)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF22C : jml Kernel_Picture_Week2End4      ; was $F7F000
org !pic+$7FF232 : jml Kernel_Picture_Week2End4      ; was $F7F000

; Week2End4 (week 2 ROM, banks $76-$77)
%picture(Week2End4)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F6)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF22C : jml Kernel_EndWeek                ; was $9CD21B
org !pic+$7FF232 : jml Kernel_EndWeek                ; was $9CD21B

; Week3End1 (week 3 ROM, banks $6C-$6D)
%picture(Week3End1)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EC)
org !pic+$7FF1B0 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $ED)
org !pic+$7FF243 : jml Kernel_Picture_Week3End2      ; was $EFF000
org !pic+$7FF249 : jml Kernel_Picture_Week3End2      ; was $EFF000

; Week3End2 (week 3 ROM, banks $6E-$6F)
%picture(Week3End2)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EE)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $EF)
org !pic+$7FF22C : jml Kernel_Picture_Week3End3      ; was $F5F000
org !pic+$7FF232 : jml Kernel_Picture_Week3End3      ; was $F5F000

; Week3End3 (week 3 ROM, banks $74-$75)
%picture(Week3End3)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F4)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F5)
org !pic+$7FF22C : jml Kernel_Picture_Week3End4      ; was $F7F000
org !pic+$7FF232 : jml Kernel_Picture_Week3End4      ; was $F7F000

; Week3End4 (week 3 ROM, banks $76-$77)
%picture(Week3End4)
org !pic+$7FF13A : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF15B : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF17A : ldx.w #$0000                      ; graphics start at $7F:0000 (was $8000)
org !pic+$7FF180 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F6)
org !pic+$7FF199 : lda.b #$7F                        ; DMA source bank: the unpacked picture (was $F7)
org !pic+$7FF22C : jml Kernel_EndWeek                ; was $9CD21B
org !pic+$7FF232 : jml Kernel_EndWeek                ; was $9CD21B

; Optional patch "Green Aginah" also recolours him in the pictures
!opt_green_aginah ?= 0
if !opt_green_aginah
    incsrc "green_aginah.asm"
endif
