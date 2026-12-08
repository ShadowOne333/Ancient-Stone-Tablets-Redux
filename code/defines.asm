; Addresses and constants used by the merge code.

; ---------------------------------------------------------------------------------------------
; SA-1 registers (written by the SNES CPU)
; ---------------------------------------------------------------------------------------------
SA1_MMC_C       = $2220     ; ROM block shown at banks $00-$1F (and $C0-$CF)
SA1_MMC_D       = $2221     ; ROM block shown at banks $20-$3F (and $D0-$DF)
SA1_MMC_E       = $2222     ; ROM block shown at banks $80-$9F (and $E0-$EF)
SA1_MMC_F       = $2223     ; ROM block shown at banks $A0-$BF (and $F0-$FF)
SA1_BWRAM_BANK  = $2224     ; BW-RAM block shown at $6000-$7FFF
SA1_BWRAM_WRITE = $2226     ; bit 7: BW-RAM writes allowed

; Each week image is 2 MiB = two 1 MiB blocks of the 8 MiB ROM. Week n (0-3) uses blocks 2n
; (banks $00-$1F and $80-$9F) and 2n+1 (banks $20-$3F and $A0-$BF). Bit 7 of the value
; written to an MMC register selects the block instead of the power-on default.
!MMC_SELECT     = $80

; ---------------------------------------------------------------------------------------------
; BW-RAM (the cartridge save RAM; the original game's SRAM at $70:0000 lives here)
; ---------------------------------------------------------------------------------------------
!BWRAM_BANK     = $40
BWRAM           = $400000

; Our own variables, after the game's 8 KiB save area.
WeekState_Week      = $402000   ; week index to boot (0-3)
WeekState_Magic     = $402001   ; $A5 once the values above are valid
WeekState_SkipIntro = $402002   ; $5A: boot straight into the game (set when a week ends)
WeekStart_Bombs     = $402003   ; bomb capacity level when the current week started
WeekStart_Arrows    = $402004   ; arrow capacity level when the current week started
WeekStart_Week      = $402005   ; week the three snapshots belong to, | $C0 (0 = none)
WeekStart_Hearts    = $402006   ; maximum health when the current week started
!WEEKSTATE_MAGIC    = $A5
!SKIP_INTRO         = $5A

; Copy of save slot 1 in BW-RAM (save RAM $70:0300 in the original game)
Save1_Tablets       = $40037C
Save1_BombLevel     = $400372
Save1_ArrowLevel    = $400373
Save1_MaxHealth     = $40036E

; Backup of WRAM bank $7F while the week 4 ending pictures use it
BWRAM_Backup7F      = $410000

; ---------------------------------------------------------------------------------------------
; WRAM
; ---------------------------------------------------------------------------------------------
Joy1_New            = $7E00F0   ; buttons pressed this frame (B Y Select Start Up Down Left Right)
Joy1_HeldAXLR       = $7E00F2   ; buttons held: A X L R (bits 7-4)
Week_Index2         = $02B2     ; current week * 2 (data bank $7E/$00)

; Save data being played ($7EF000 is copied to and from save RAM)
Save_GanonState     = $7EF0B5   ; 8 = Ganon defeated
Save_Sword          = $7EF359
Save_Shield         = $7EF35A
Save_Mail           = $7EF35B
Save_Bottles        = $7EF35C   ; 4 slots, 0 = none, 2 = empty bottle
Save_MaxHealth      = $7EF36E   ; 8 per heart
Save_BombLevel      = $7EF372   ; capacity upgrades bought from the thief
Save_ArrowLevel     = $7EF373
Save_Tablets        = $7EF37C   ; one bit per stone tablet
Save_HalfMagic      = $7EF37D
Save_ClockMinute    = $7EF4FF

Clock_FramesLeft    = $7FFFFA   ; frames left in the current minute (3600 per minute)
Clock_Minute        = $7FFFFF   ; minute shown on the clock

!MINUTE_FIRST       = $06       ; a week starts at :06
!MINUTE_HOLD        = $37       ; the clock holds at :55 until the week is complete
!MINUTE_END         = $38       ; :56 ends the week

; Tablets that complete each week (two per week)
!TABLETS_W1         = $03
!TABLETS_W2         = $0F
!TABLETS_W3         = $3F
!TABLETS_W4         = $FF

; ---------------------------------------------------------------------------------------------
; Game routines and entry points
; ---------------------------------------------------------------------------------------------
Game_Reset          = $00FFA5   ; the game's own reset code (its reset vector)
Game_SaveToSRAM     = $008996   ; writes the save data to save RAM
Game_TitleAfterIntro = $A88690  ; title screen, reached after the intro pictures
