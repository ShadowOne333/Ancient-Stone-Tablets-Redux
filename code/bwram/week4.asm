; Save RAM moved to SA-1 BW-RAM - week 4 image.
;
; The original cartridge has 8 KiB of SRAM at $70:0000-$1FFF (mirrored up to $70:3FFF).
; On the SA-1 board the same memory is BW-RAM at $40:0000-$1FFF, so every place the game
; reaches SRAM now points there instead (mirror addresses are folded into $0000-$1FFF).
; Each line is the original instruction with only its address changed; the comment
; gives the address it used before.

; Save/load routine: data bank for the copy loop, and its five indexed stores
org $008998
    lda.b #!BWRAM_BANK              ; was #$70
org $0089B9 : sta.w $0000,y         ; was $2000,y
org $0089C0 : sta.w $0100,y         ; was $2100,y
org $0089C7 : sta.w $0200,y         ; was $2200,y
org $0089CE : sta.w $0300,y         ; was $2300,y
org $0089D5 : sta.w $0400,y         ; was $2400,y

; table of save-slot addresses (long pointers)
org $0CEA12
    dl $400418,$40041A,$40041C,$40041E         ; was $702418,$70241A,$70241C,$70241E
    dl $400E18,$400E1A,$400E1C,$400E1E         ; was $702E18,$702E1A,$702E1C,$702E1E

; instructions that read or write save RAM
org $0089E5 : sta.l $400004         ; was $700004
org $0089EA : sta.l $400002         ; was $700002
org $0089F8 : lda.l $400000,x       ; was $700000
org $008A14 : lda.l $401000,x       ; was $701000
org $008A30 : lda.l $400000,x       ; was $702000
org $008A46 : sta.l $400004         ; was $700004
org $008A4D : sta.l $400002         ; was $700002
org $00F787 : sta.l $40036F         ; was $70236F
org $00F78F : sta.l $400360         ; was $702360
org $00F797 : sta.l $400362         ; was $702362
org $00F79F : sta.l $400364         ; was $702364
org $00F7A7 : sta.l $4003EC         ; was $7023EC
org $00F7AF : sta.l $4003EE         ; was $7023EE
org $00F7B7 : sta.l $4003F0         ; was $7023F0
org $00F7BF : sta.l $4003F2         ; was $7023F2
org $00F7C7 : sta.l $4003E5         ; was $7023E5
org $00F7CF : sta.l $4003E7         ; was $7023E7
org $00F7D7 : sta.l $4003E9         ; was $7023E9
org $00F7DF : sta.l $4003EB         ; was $7023EB
org $00F7E9 : sta.l $400342         ; was $702342
org $00F7F1 : sta.l $400379         ; was $702379
org $02F495 : lda.l $40001C         ; was $70001C
org $0CE75E : lda.l $400416         ; was $702416
org $0CE76D : lda.l $4003E3         ; was $7023E3
org $0CE777 : lda.l $400411         ; was $702411
org $0CE79E : sta.l $40040E         ; was $70240E
org $0CE7A2 : lda.l $400418         ; was $702418
org $0CE7A7 : lda.l $40041A         ; was $70241A
org $0CE7AC : lda.l $40041C         ; was $70241C
org $0CE7B1 : lda.l $40041E         ; was $70241E
org $0CE7BA : cmp.l $40040E         ; was $70240E
org $0CE7C9 : lda.l $400410         ; was $702410
org $0CE7D3 : lda.l $400412         ; was $702412
org $0CE7DF : lda.l $400414         ; was $702414
org $0CE822 : sta.l $4000D6         ; was $7020D6
org $0CE841 : sta.l $40041E         ; was $70241E
org $0CE846 : sta.l $40041C         ; was $70241C
org $0CE84B : sta.l $40041A         ; was $70241A
org $0CE850 : sta.l $400418         ; was $702418
org $0CE855 : sta.l $400416         ; was $702416
org $0CE864 : sta.l $4003DB         ; was $7023DB
org $0CE868 : sta.l $4003DD         ; was $7023DD
org $0CE86C : sta.l $4003DF         ; was $7023DF
org $0CE870 : sta.l $4003E1         ; was $7023E1
org $0CE8BF : sta.l $4003C7         ; was $7023C7
org $0CE8D0 : sta.l $4003E3         ; was $7023E3
org $0CE8DC : sta.l $400410         ; was $702410
org $0CE8E8 : sta.l $400412         ; was $702412
org $0CE8F4 : sta.l $400414         ; was $702414
org $0CE947 : lda.l $40040E         ; was $70240E
org $0CE97C : lda.l $400416         ; was $702416
org $0CE9DE : lda.l $40001C         ; was $70001C
org $0CEA5B : sta.l $400000,x       ; was $702000
org $0CEA5F : sta.l $400100,x       ; was $702100
org $0CEA63 : sta.l $400200,x       ; was $702200
org $0CEA67 : sta.l $400300,x       ; was $702300
org $0CEA6B : sta.l $400400,x       ; was $702400
org $0CEA7A : lda.l $400000,x       ; was $702000
org $0CEA7E : sta.l $400500,x       ; was $702500
org $0CEA82 : lda.l $400100,x       ; was $702100
org $0CEA86 : sta.l $400600,x       ; was $702600
org $0CEA8A : lda.l $400200,x       ; was $702200
org $0CEA8E : sta.l $400700,x       ; was $702700
org $0CEA92 : lda.l $400300,x       ; was $702300
org $0CEA96 : sta.l $400800,x       ; was $702800
org $0CEA9A : lda.l $400400,x       ; was $702400
org $0CEA9E : sta.l $400900,x       ; was $702900
org $0CEAAD : lda.l $400000,x       ; was $702000
org $0CEAB5 : lda.l $400100,x       ; was $702100
org $0CEABD : lda.l $400200,x       ; was $702200
org $0CEAC5 : lda.l $400300,x       ; was $702300
org $0CEACD : lda.l $400400,x       ; was $702400
org $0CEAE0 : lda.l $400000,x       ; was $702000
org $0CEAE4 : sta.l $400A00,x       ; was $702A00
org $0CEAE8 : lda.l $400100,x       ; was $702100
org $0CEAEC : sta.l $400B00,x       ; was $702B00
org $0CEAF0 : lda.l $400200,x       ; was $702200
org $0CEAF4 : sta.l $400C00,x       ; was $702C00
org $0CEAF8 : lda.l $400300,x       ; was $702300
org $0CEAFC : sta.l $400D00,x       ; was $702D00
org $0CEB00 : lda.l $400400,x       ; was $702400
org $0CEB04 : sta.l $400E00,x       ; was $702E00
org $0CEB08 : lda.l $400500,x       ; was $702500
org $0CEB10 : lda.l $400600,x       ; was $702600
org $0CEB18 : lda.l $400700,x       ; was $702700
org $0CEB20 : lda.l $400800,x       ; was $702800
org $0CEB28 : lda.l $400900,x       ; was $702900
org $0CEBC2 : lda.l $400421         ; was $702421
org $0CEBD1 : sta.l $400420         ; was $702420
org $0CEBD5 : sta.l $400421         ; was $702421
org $0CEBE5 : sta.l $40036E         ; was $70236E
org $0CEBE9 : cmp.l $40036F         ; was $70236F
org $0CEC2E : sta.l $400340,x       ; was $702340
org $0CF007 : lda.l $400412         ; was $702412
org $0CF685 : sta.l $4004FF         ; was $7024FF
org $1CD1CE : sta.l $4003EB         ; was $7023EB
org $1CD274 : sta.l $400000,x       ; was $702000
org $1CD27C : sta.l $400100,x       ; was $702100
org $1CD284 : sta.l $400200,x       ; was $702200
org $1CD28C : sta.l $400300,x       ; was $702300
org $1CD294 : sta.l $400400,x       ; was $702400
org $1CD2A4 : sta.l $400004         ; was $700004
org $1F8016 : sta.l $40040E         ; was $70240E
org $208BFB : sta.l $4000B5         ; was $7000B5
org $208C19 : sta.l $400340         ; was $700340
org $208C23 : sta.l $4002C3         ; was $7002C3
org $208C2D : sta.l $4003CE         ; was $7003CE
org $248516 : lda.l $4004FA         ; was $7024FA
org $248704 : sta.l $4004FA         ; was $7024FA
org $24870C : sta.l $40001C         ; was $70201C
org $248714 : lda.l $40001C         ; was $70001C
org $24874E : lda.l $4004F8         ; was $7024F8
org $248758 : sta.l $4004F8         ; was $7024F8
org $248768 : lda.l $4004F8         ; was $7024F8
org $24877A : lda.l $40036E         ; was $70236E
org $2487AB : lda.l $4004FE         ; was $7024FE
org $248822 : sta.l $40036E         ; was $70036E
org $248826 : sta.l $4003E5         ; was $7003E5
org $24882A : sta.l $4004FF         ; was $7004FF
org $24882E : sta.l $4004FE         ; was $7004FE
org $248A61 : sta.l $4004FF         ; was $7024FF
org $248A6A : sta.l $400000,x       ; was $700000
org $248B10 : lda.l $40001C         ; was $70201C
org $248C2F : lda.l $4003EB         ; was $7023EB
org $248C33 : adc.l $4003E9         ; was $7023E9
org $248C37 : adc.l $4003E7         ; was $7023E7
org $248C3B : adc.l $4003E5         ; was $7023E5
org $248C5E : sta.l $4004F8         ; was $7024F8
org $248C80 : sta.l $4004FE         ; was $7024FE
org $248C88 : lda.l $4009FA         ; was $7029FA
org $248C90 : lda.l $40036E         ; was $70236E
org $248C9D : sta.l $4004FA         ; was $7024FA
org $248CA1 : lda.l $40051C         ; was $70251C
org $248CA5 : sta.l $40001C         ; was $70201C
org $248CB3 : lda.l $40086E         ; was $70286E
org $248CB7 : sta.l $40036E         ; was $70236E
org $248CC1 : sta.l $400849         ; was $702849
org $248CC5 : lda.l $40085A         ; was $70285A
org $248CD3 : sta.l $40085A         ; was $70285A
org $248CDD : lda.l $4008EB         ; was $7028EB
org $248CE1 : adc.l $4008E9         ; was $7028E9
org $248CE5 : adc.l $4008E7         ; was $7028E7
org $248CE9 : adc.l $4008E5         ; was $7028E5
org $248D0C : sta.l $4004F8         ; was $7024F8
org $268516 : lda.l $40001C         ; was $70201C
org $268556 : lda.l $4003EB         ; was $7023EB
org $26855A : adc.l $4003E9         ; was $7023E9
org $26855E : adc.l $4003E7         ; was $7023E7
org $268562 : adc.l $4003E5         ; was $7023E5
org $268585 : sta.l $4004F8         ; was $7024F8
org $268597 : lda.l $4004F8         ; was $7024F8
org $268ED0 : lda.l $40001C         ; was $70201C
