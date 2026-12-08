; Cartridge header: SA-1, 8 MiB ROM, 128 KiB save RAM (the game's 8 KiB, our week state,
; and room to back up WRAM bank $7F during the week 4 ending). Written in every week image.
org $00FFC0
if !mq
    db "BS ZELDA AST MQ 4IN1 "      ; title (21 bytes)
else
    db "BS ZELDA AST 4IN1    "
endif
    db $23                          ; map mode: SA-1. Must be exactly $23: emulators and flash
                                    ; carts recognise SA-1 by it. This byte does not set the ROM
                                    ; speed: the game turns FastROM on itself ($420D = 1 at
                                    ; $00:8073) and runs from banks $80-$BF, which works on SA-1.
    db $35                          ; cartridge: SA-1 + RAM + battery
    db $0D                          ; ROM size: 8 MiB
    db $07                          ; RAM size: 128 KiB
