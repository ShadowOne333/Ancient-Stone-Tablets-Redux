; Fixed entry points of the MSU-1 SPC replacement code (code/optional/msu_spc.asm checks them).
; The picture code calls them too, and it is assembled before the main ROM.
MsuSpc                  = $3FC000
MsuSpc_NewTrack         = MsuSpc+$00    ; the game's "play music" ($00:8174)
MsuSpc_Busy             = MsuSpc+$04    ; every frame ($00:8158): loop / fade handling
MsuSpc_Play05           = MsuSpc+$08    ; start a track and wait until it is ready
MsuSpc_Play0B           = MsuSpc+$0C
MsuSpc_Play0F           = MsuSpc+$10
MsuSpc_Play10           = MsuSpc+$14
MsuSpc_Play11           = MsuSpc+$18
MsuSpc_Play15           = MsuSpc+$1C
MsuSpc_Play1A           = MsuSpc+$20
MsuSpc_Play21           = MsuSpc+$24
MsuSpc_Mute             = MsuSpc+$28    ; stop the MSU-1 track and silence the SPC
