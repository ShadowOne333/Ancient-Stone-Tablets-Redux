; Green Aginah (all weeks)
;
; Original patch: Con
; Original files: aginah/aginah.ips (+ aginah_cut1-4.ips: code/pictures/green_aginah.asm)
;
; "japanese programmers must have forgotten to give him his original green outfit"
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_green_aginah

org $0DB2CD
    ; was 4D
    db $4B

endif
