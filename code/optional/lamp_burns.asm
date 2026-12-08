; Lamp burns enemies (all weeks)
;
; Original patch: Con
; Original files: ast_lamp_burnsEnemies/ast_lampburnsEnemies.ips
;
; "lamp burns enemies (same attack class as firerod)."
;
; Converted from the IPS files to asar source: each change is listed as code where it is
; code (with the instruction it replaces) and as data otherwise. Large data is in the folder named after the patch, next to this file.

if !opt_lamp_burns

org $0883E6
    sbc.b $16                      ; was sbc.b $38
    sbc.b $96,x                    ; was inc.b $96

org $08F516
    ; (free space)
    jsr.w $EFC5
    lda.b #$01
    sta.w $0C54,x
    jsr.w $86EC
    rts

endif
