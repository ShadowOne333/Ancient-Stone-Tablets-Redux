; Picture kernel: shows the full-screen pictures (intro, week endings, week 4 ending).
;
; The original game keeps each picture uncompressed in the upper half of its 4 MiB ROM, which
; does not fit in a 2 MiB week image. Here every picture is compressed by tools/picpack into
; free banks of the 8 MiB ROM. When the game jumps to a picture, the kernel unpacks it into
; WRAM bank $7F (graphics at $7F:0000-$DFFF; tile map, palette and code at $7F:E100-$FFFF)
; and runs the picture's own code at $7F:F000, which was adjusted by picture_code.asm.
;
; Compressed format (one list of chunks per picture, see tools/picpack.c):
;   $00-$7E  literal run of (c+1) bytes follows
;   $7F      end of chunk
;   $80-$FF  copy (c&$7F)+3 bytes from the 16-bit address in bank $7F that follows
;
; WRAM used while unpacking: $7F:E0E0 (copy length), $7F:E0E4 (chunk list pointer) and a
; four-byte MVN stub at $7F:E0F0. All of it is later overwritten by the picture itself.

!MMC_D = !MMC_SELECT|((!week-1)*2+1)    ; this week's second 1 MiB block (banks $20-$3F, $A0-$BF)

MvnStub         = $7FE0F0               ; mvn $7F,<ROM bank> : rtl
MvnStub_SrcBank = $7FE0F2
Unpack_Length   = $7FE0E0
Unpack_List     = $7FE0E4
Unpack_Picture  = $7FE0E6               ; number of the picture being shown (list.asm)
PictureCode     = $7FF000

org Kernel

; The game's intro starts here (hook in code/pictures/hooks.asm). After a week has ended the
; console is reset into the next week; then the intro is skipped and the game starts at the
; title screen, like the original week ROMs that have no intro of their own.
Kernel_Intro:
    sep #$30
    lda.l WeekState_SkipIntro
    cmp.b #!SKIP_INTRO
    bne .play
    lda.b #$00
    sta.l WeekState_SkipIntro
    jml Game_TitleAfterIntro
.play:
    jmp Kernel_Load_Intro01

; One entry per picture, at fixed addresses (kernel_entry_points.asm)
Kernel_Jumps:
    jmp Kernel_Load_Intro01
    jmp Kernel_Load_Intro02
    jmp Kernel_Load_Intro03
    jmp Kernel_Load_Intro04
    jmp Kernel_Load_Intro05
    jmp Kernel_Load_Intro06
    jmp Kernel_Load_Intro07
    jmp Kernel_Load_Intro08
    jmp Kernel_Load_Intro09
    jmp Kernel_Load_Intro10
    jmp Kernel_Load_Intro11
    jmp Kernel_Load_Intro12
    jmp Kernel_Load_Intro13
    jmp Kernel_Load_Intro14
    jmp Kernel_Load_Intro15
    jmp Kernel_Load_Intro16
    jmp Kernel_Load_Intro17
    jmp Kernel_Load_Intro18
    jmp Kernel_Load_Intro19
    jmp Kernel_Load_Intro20
    jmp Kernel_Load_Intro21
    jmp Kernel_Load_Intro22
    jmp Kernel_Load_Ending1
    jmp Kernel_Load_Ending2
    jmp Kernel_Load_Ending3
    jmp Kernel_Load_Ending4
    jmp Kernel_Load_Ending5
    jmp Kernel_Load_Ending6
    jmp Kernel_Load_Ending7
    jmp Kernel_Load_Ending8
    jmp Kernel_Load_Week1End1
    jmp Kernel_Load_Week1End2
    jmp Kernel_Load_Week1End3
    jmp Kernel_Load_Week1End4
    jmp Kernel_Load_Week2End1
    jmp Kernel_Load_Week2End2
    jmp Kernel_Load_Week2End3
    jmp Kernel_Load_Week2End4
    jmp Kernel_Load_Week3End1
    jmp Kernel_Load_Week3End2
    jmp Kernel_Load_Week3End3
    jmp Kernel_Load_Week3End4

; The game keeps data in WRAM bank $7F (the clock at $7F:FFFA-FFFF among it) that it still
; needs after the intro and after week 4's ending. Bank $7F is copied to BW-RAM $41:0000
; before the first picture of either and restored when the game resumes.
Kernel_Backup7F:
    php
    rep #$30
    phb
    lda.w #$FFFF
    ldx.w #$0000
    ldy.w #$0000
    mvn $41,$7F                 ; (operands in byte order: destination $41, source $7F)
    plb
    plp
    rts

Kernel_Restore7F:
    php
    rep #$30
    phb
    lda.w #$FFFF
    ldx.w #$0000
    ldy.w #$0000
    mvn $7F,$41
    plb
    plp
    rts

; Back to the game: put this week's block back in the $A0-$BF window first.
macro exit_to(addr)
Kernel_Exit_<addr>:
    !restore = 0
    if $<addr> == $A88690
        !restore = 1                ; end of the intro
    endif
    if !week == 4
        if $<addr> == $9CD22A
            !restore = 1
        elseif $<addr> == $B28000
            !restore = 1
        endif
    endif
    if !restore
        jsr Kernel_Restore7F
    else
        nop #3
    endif
    sep #$20
    lda.b #!MMC_D
    sta.l SA1_MMC_F
    jml $<addr>
endmacro

    %exit_to(A88690)
    %exit_to(9CD22A)
    %exit_to(B28000)
    %exit_to(9CD21B)

; Weeks 1-3: the week's ending pictures are over, start the next week (code/week_end.asm)
Kernel_Exit_EndWeek:
    sep #$20
    lda.b #!MMC_D
    sta.l SA1_MMC_F
    jml $00F09C                 ; WeekEnd_StartNextWeek (code/week_end.asm, weeks 1-3)

Kernel_Zero:
    dw $0000                    ; DMA source used to clear VRAM

; Unpack one chunk. X = compressed data (data bank = its ROM bank), Y = destination in $7F.
Kernel_Decompress:
    sep #$20
    lda.w $0000,x
    inx
    cmp.b #$7F
    beq .done
    bcs .copy
    rep #$20                    ; literal run: A = length-1, MVN through the stub
    and.w #$00FF
    phb
    jsl MvnStub
    plb
    bra Kernel_Decompress
.copy:
    and.b #$7F                  ; repeat earlier output: length-1 = (c&$7F)+2
    inc a
    inc a
    sta.l Unpack_Length
    rep #$20
    lda.w $0000,x               ; source address in bank $7F
    inx
    inx
    phx
    tax
    lda.l Unpack_Length
    and.w #$00FF
    phb
    mvn $7F,$7F
    plb
    plx
    bra Kernel_Decompress
.done:
    rts

; Unpack every chunk of a picture, then run its code. X = its chunk list (in this bank).
; Each entry: SA-1 window value for $A0-$BF, ROM bank, source address, destination.
Kernel_LoadPicture:
    sep #$20
    lda.w $0000,x
    beq .run
    sta.w SA1_MMC_F             ; show the 1 MiB block that holds the chunk at $A0-$BF
    lda.w $0001,x
    sta.l MvnStub_SrcBank
    pha
    ldy.w $0004,x
    rep #$20
    txa
    sta.l Unpack_List
    lda.w $0002,x
    tax
    sep #$20
    plb                         ; data bank = the chunk's ROM bank
    jsr Kernel_Decompress
    phk
    plb
    rep #$20
    lda.l Unpack_List
    clc
    adc.w #$0006
    tax
    sep #$20
    bra Kernel_LoadPicture
.run:
    lda.b #!MMC_D
    sta.w SA1_MMC_F
    plb                         ; the caller's data bank, as the original JML kept it
    jsl Kernel_PictureHook      ; optional patches can change the unpacked picture code here
    jml PictureCode

; Start one picture: screen off, VRAM cleared, MVN stub written, chunks unpacked.
macro load_picture(name)
Kernel_Load_<name>:
    if !week != 1 && Picture_<name> == Picture_Intro20
        ; week 1's "Chapter 1" title card: only shown in week 1
        sep #$30
        jmp Kernel_Exit_A88690
    else
        phb
        sei
        sep #$30
        rep #$10
        phk
        plb
        lda.b #$01
        sta.w $4200                 ; NMI off, auto joypad read on
        lda.b #$80
        sta.w $2100                 ; forced blank
        stz.w $420C                 ; HDMA off
        if Picture_<name> == Picture_Intro01
            jsr Kernel_Backup7F     ; the game keeps data in $7F that it needs after the intro
        elseif Picture_<name> == Picture_Ending1
            jsr Kernel_Backup7F     ; the week 4 ending returns to the game afterwards
        elseif Picture_<name> == Picture_Ending7
            jsr Kernel_Backup7F
        endif
        ldx.w #$1000
        stx.w $2116                 ; clear VRAM from word $1000 ($E000 bytes)
        ldx.w #$1809
        stx.w $4300                 ; DMA 0: fixed source, to $2118/$2119
        ldx.w #Kernel_Zero
        stx.w $4302
        lda.b #Kernel_Zero>>16
        sta.w $4304
        ldx.w #$E000
        stx.w $4305
        lda.b #$01
        sta.w $420B
        lda.b #$54                  ; MVN stub: mvn $7F,<bank> : rtl
        sta.l MvnStub
        lda.b #$7F
        sta.l MvnStub+1
        lda.b #$6B
        sta.l MvnStub+3
        lda.b #Picture_<name>
        sta.l Unpack_Picture
        ldx.w #PictureChunks_<name>
        jmp Kernel_LoadPicture
    endif
endmacro

    %load_picture(Intro01)
    %load_picture(Intro02)
    %load_picture(Intro03)
    %load_picture(Intro04)
    %load_picture(Intro05)
    %load_picture(Intro06)
    %load_picture(Intro07)
    %load_picture(Intro08)
    %load_picture(Intro09)
    %load_picture(Intro10)
    %load_picture(Intro11)
    %load_picture(Intro12)
    %load_picture(Intro13)
    %load_picture(Intro14)
    %load_picture(Intro15)
    %load_picture(Intro16)
    %load_picture(Intro17)
    %load_picture(Intro18)
    %load_picture(Intro19)
    %load_picture(Intro20)
    %load_picture(Intro21)
    %load_picture(Intro22)
    %load_picture(Ending1)
    %load_picture(Ending2)
    %load_picture(Ending3)
    %load_picture(Ending4)
    %load_picture(Ending5)
    %load_picture(Ending6)
    %load_picture(Ending7)
    %load_picture(Ending8)
    %load_picture(Week1End1)
    %load_picture(Week1End2)
    %load_picture(Week1End3)
    %load_picture(Week1End4)
    %load_picture(Week2End1)
    %load_picture(Week2End2)
    %load_picture(Week2End3)
    %load_picture(Week2End4)
    %load_picture(Week3End1)
    %load_picture(Week3End2)
    %load_picture(Week3End3)
    %load_picture(Week3End4)

Kernel_End:
    assert pc() <= $3F9600              ; the week-end check follows (week_end.asm, week4.asm)

; The addresses the picture code was assembled against
assert Kernel_Jumps == Kernel_PictureJumps, "kernel jump table moved"
assert Kernel_Exit_A88690 == Kernel_ExitTo_A88690, "kernel exits moved"
assert Kernel_Exit_9CD22A == Kernel_ExitTo_9CD22A, "kernel exits moved"
assert Kernel_Exit_B28000 == Kernel_ExitTo_B28000, "kernel exits moved"
assert Kernel_Exit_9CD21B == Kernel_ExitTo_9CD21B, "kernel exits moved"
assert Kernel_Exit_EndWeek == Kernel_EndWeek, "kernel exits moved"

; Called after a picture is unpacked, before its code runs. Optional patches that change
; the picture code replace this RTL (code/optional/msu_spc.asm), so the compressed pictures
; stay the same and the patches cannot collide with each other there.
org Kernel_PictureHook
    rtl

; Chunk lists and compressed pictures (generated by tools/picpack)
incsrc "pictures.asm"
