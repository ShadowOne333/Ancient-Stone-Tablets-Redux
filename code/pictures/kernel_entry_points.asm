; Fixed addresses inside the picture kernel (code/pictures/kernel.asm checks each one).
;
; The picture code is adjusted and compressed before the kernel is assembled, so the
; addresses it jumps to are fixed here instead of being taken from kernel labels.

Kernel                  = $3F8000
Kernel_PictureJumps     = $3F8017   ; one JMP per picture, in the order of list.asm

Kernel_ExitTo_A88690    = $3F80BB   ; back to the game: title screen after the intro
Kernel_ExitTo_9CD22A    = $3F80CA   ; back to the game: after the week 4 ending pictures
Kernel_ExitTo_B28000    = $3F80D9   ; back to the game: after the last week 4 ending picture
Kernel_ExitTo_9CD21B    = $3F80E8   ; back to the game: after a week's ending pictures
Kernel_EndWeek          = $3F80F7   ; weeks 1-3: after the week's ending pictures, start the next week

Kernel_PictureHook      = $3F9FF0   ; RTL, or a JML to an optional patch (see kernel.asm)
Kernel_PictureTables    = $3FA000   ; chunk lists written by tools/picpack (pictures.asm)

; Entry point of each picture: its slot in the jump table
macro picture_entry(name)
    Kernel_Picture_<name> = Kernel_PictureJumps+(3*Picture_<name>)
endmacro

%picture_entry(Intro01)
%picture_entry(Intro02)
%picture_entry(Intro03)
%picture_entry(Intro04)
%picture_entry(Intro05)
%picture_entry(Intro06)
%picture_entry(Intro07)
%picture_entry(Intro08)
%picture_entry(Intro09)
%picture_entry(Intro10)
%picture_entry(Intro11)
%picture_entry(Intro12)
%picture_entry(Intro13)
%picture_entry(Intro14)
%picture_entry(Intro15)
%picture_entry(Intro16)
%picture_entry(Intro17)
%picture_entry(Intro18)
%picture_entry(Intro19)
%picture_entry(Intro20)
%picture_entry(Intro21)
%picture_entry(Intro22)
%picture_entry(Ending1)
%picture_entry(Ending2)
%picture_entry(Ending3)
%picture_entry(Ending4)
%picture_entry(Ending5)
%picture_entry(Ending6)
%picture_entry(Ending7)
%picture_entry(Ending8)
%picture_entry(Week1End1)
%picture_entry(Week1End2)
%picture_entry(Week1End3)
%picture_entry(Week1End4)
%picture_entry(Week2End1)
%picture_entry(Week2End2)
%picture_entry(Week2End3)
%picture_entry(Week2End4)
%picture_entry(Week3End1)
%picture_entry(Week3End2)
%picture_entry(Week3End3)
%picture_entry(Week3End4)
