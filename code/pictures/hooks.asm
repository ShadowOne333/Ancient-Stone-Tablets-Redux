; Where the game jumps to the full-screen pictures. Originally these JMLs go to the
; picture's code in the upper half of the 4 MiB ROM ($C1:F000 and so on).

org $288138 : jml Kernel_Intro                          ; the intro (was $C1F000)

if !week == 1
    org $1CD296 : jml Kernel_Picture_Week1End1          ; the week's ending (was $EDF000)
elseif !week == 2
    org $1CD296 : jml Kernel_Picture_Week2End1
elseif !week == 3
    org $1CD296 : jml Kernel_Picture_Week3End1
else
    org $1CD226 : jml Kernel_Picture_Ending1            ; the ending (was $EDF000)
    org $268F39 : jml Kernel_Picture_Ending7            ; (was $F9F000)
endif
