; MSU-1 SPC replacement (all weeks)
;
; Original patch: Conn (ast1-4_msu_spc_rep.ips, with his source ast#_spc_replacement_msu.asm;
; where the source and the IPS files differ, this follows the IPS files).
; Thanks in the original readme: mwreichelt, Ikari_01, byuu, TheRetromancer, EmuandCo,
; qwertmode, SePH and others.
;
; Plays the game's music from MSU-1 PCM tracks instead of the SPC: music number n is
; MSU-1 track n. When no MSU-1 is present the game plays exactly as before (unlike the
; original patch, the title screen checks also look for the MSU-1 first).
; The original patch keeps its code in the picture area of the 4 MiB ROM ($FB:F300), which
; the single ROM compresses, so the code is in bank $3F here. Its hooks in the pictures'
; code are written into WRAM after each picture is unpacked (MsuSpc_PatchPicture), so the
; compressed pictures stay the same. The same file serves the Master Quest edition.

MSU_STATUS      = $2000
MSU_ID          = $2002     ; "S-MSU1"
MSU_TRACK       = $2004
MSU_VOLUME      = $2006
MSU_CONTROL     = $2007     ; bit 0 play, bit 1 repeat
APU_MUSIC       = $2140

Msu_Track       = $0127     ; track playing (or $F1-$F3: fade out / fade half / fade in)
Msu_Busy        = $0129
Msu_Volume      = $012B
Music_Current   = $0133

if !opt_msu_spc

; The game's music routine: A = music number
org $008174
    jsl MsuSpc_NewTrack         ; was sta.w $2140 : sta.w $0133
    nop #2

; Once per frame, in the NMI wait
org $008158
    jsl MsuSpc_Busy             ; was sep #$30 : lda.w $4210
    nop

org $248378
    jsl MsuSpc_Play0B           ; was lda.b #$0B : sta.w $2140
    nop
org $2882A6
    jsl MsuSpc_Play0F           ; was lda.b #$0F : sta.w $2140
    nop
; A frame counter on the title screen: with MSU-1 it runs on to $FF instead of $90. The
; original patch changes the $90 itself; here that byte stays as it is (the Alternate title
; screen changes it too) and the check is made in MsuSpc_TitleLimit.
org $2886DA
    jml MsuSpc_TitleLimit       ; was beq $86DF : jmp $82C6 : jmp $82DC
    nop #4
org $2888F8                     ; title screen: with MSU-1, stay until the track ends
    jml MsuSpc_TitleWait        ; was cpx.b #$F0

org MsuSpc
MsuSpc_Entries:
    jml MsuSpc_NewTrack_Code
    jml MsuSpc_Busy_Code
    jml MsuSpc_Play05_Code
    jml MsuSpc_Play0B_Code
    jml MsuSpc_Play0F_Code
    jml MsuSpc_Play10_Code
    jml MsuSpc_Play11_Code
    jml MsuSpc_Play15_Code
    jml MsuSpc_Play1A_Code
    jml MsuSpc_Play21_Code
    jml MsuSpc_Mute_Code
assert MsuSpc_Entries+$28 == MsuSpc_Mute, "MSU-1 entry table moved"

MsuSpc_NewTrack_Code:
    sta.w Music_Current
    pha
    lda.w MSU_ID
    cmp.b #$53
    beq .msu
    pla
    sta.w APU_MUSIC             ; no MSU-1: the SPC plays it
    rtl
.msu:
    lda.b #$01
    sta.w Msu_Busy
    pla
    if !week == 4
        cmp.b #$02              ; week 4: music 2 at :56 (the ending) fades out instead
        bne .store
        lda.l Clock_Minute
        cmp.b #!MINUTE_END
        beq .ending
        lda.b #$02
        bra .store
    .ending:
        lda.b #$F1
    .store:
    endif
    sta.w Msu_Track
    pha
    and.b #$F0
    cmp.b #$F0
    beq .fade
    pla
    sta.w MSU_TRACK
    stz.w MSU_TRACK+1
    stz.w MSU_VOLUME
    pha
    lda.b #$F1                  ; silence the SPC
    sta.w APU_MUSIC
    pla
    rtl
.fade:
    lda.b #$F1
    sta.w APU_MUSIC
    pla
    rtl

MsuSpc_Busy_Code:
    sep #$30
    lda.w $4210
    lda.w Msu_Busy
    bne .busy
.done:
    rtl
.busy:
    lda.w Msu_Track
    cmp.b #$F1
    beq .fade_out
    cmp.b #$F2
    beq .fade_half
    cmp.b #$F3
    beq .fade_in
    bit.w MSU_STATUS
    bvs .done                   ; track not loaded yet
    stz.w Msu_Busy
    lda.w Msu_Track
    tax
    lda.l MsuSpc_Loop,x
    sta.w MSU_CONTROL
    lda.b #$FF
    sta.w MSU_VOLUME
    sta.w Msu_Volume
    bra .done
.fade_out:
    lda.w Msu_Volume
    dec #3
    cmp.b #$10
    bcs .fade_out_set
    lda.b #$00
    sta.w Msu_Busy
.fade_out_set:
    sta.w MSU_VOLUME
    sta.w Msu_Volume
    bra .done
.fade_half:
    lda.w Msu_Volume
    dec #3
    cmp.b #$60
    bcs .fade_half_set
    stz.w Msu_Busy
.fade_half_set:
    sta.w Msu_Volume
    sta.w MSU_VOLUME
    bra .done
.fade_in:
    lda.w Msu_Volume
    inc #3
    cmp.b #$FB
    bcc .fade_in_set
    stz.w Msu_Busy
    lda.b #$FF
.fade_in_set:
    sta.w MSU_VOLUME
    sta.w Msu_Volume
    bra .done

; Tracks started by the pictures and the title screen
MsuSpc_Play05_Code:
    lda.b #$05
    bra MsuSpc_Play
MsuSpc_Play0B_Code:
    lda.b #$0B
    bra MsuSpc_Play
MsuSpc_Play0F_Code:
    lda.b #$0F
    bra MsuSpc_Play
MsuSpc_Play10_Code:
    lda.b #$10
    bra MsuSpc_Play
MsuSpc_Play11_Code:
    lda.b #$11
    bra MsuSpc_Play
MsuSpc_Play15_Code:
    lda.b #$15
    bra MsuSpc_Play
MsuSpc_Play1A_Code:
    lda.b #$1A
    bra MsuSpc_Play
MsuSpc_Play21_Code:
    lda.b #$21
    bra MsuSpc_Play

MsuSpc_Play:                    ; A = track
    pha
    lda.w MSU_ID
    cmp.b #$53
    beq .msu
    pla
    sta.w APU_MUSIC
    rtl
.msu:
    pla
    phx
    php
    sep #$30
    sta.w MSU_TRACK
    stz.w MSU_TRACK+1
.wait:
    bit.w MSU_STATUS
    bvs .wait                   ; track not loaded yet
    tax
    lda.l MsuSpc_Loop,x
    sta.w MSU_CONTROL
    lda.b #$FF
    sta.w MSU_VOLUME
    plp
    plx
    rtl

MsuSpc_Mute_Code:
    lda.b #$F1
    sta.w APU_MUSIC
    lda.w MSU_ID
    cmp.b #$53
    bne .done
    stz.w MSU_CONTROL
.done:
    rtl

MsuSpc_TitleWait:               ; X = frame counter
    pha
    lda.w MSU_ID
    cmp.b #$53
    beq .msu
    pla
    cpx.b #$F0                  ; no MSU-1: the original check
    beq .end
.wait:
    jml $28861F
.end:
    jml $288639
.msu:
    pla
    lda.w MSU_STATUS            ; as the original patch
    and.b #$10
    beq .msu_end
    jml $28861F
.msu_end:
    ldx.b #$D8
    jml $288639

MsuSpc_TitleLimit:              ; Z = X reached the limit; X = frame counter
    php
    pha
    lda.w MSU_ID
    cmp.b #$53
    beq .msu
    pla
    plp
    beq .stop
.go_on:
    jml $2882C6
.msu:
    pla
    plp
    cpx.b #$FF                  ; MSU-1: run on to $FF
    bne .go_on
.stop:
    jml $2882DC

; Picture code hooks: after a picture is unpacked, "lda #music : sta $2140" at these places
; becomes "jsl <play> : nop".
MsuSpc_PatchPicture:
    php
    phb
    phk
    plb
    rep #$30
    pha
    phx
    phy
    sep #$20
    ldy.w #$0000
.next:
    lda.w MsuSpc_PictureHooks,y
    cmp.b #$FF
    beq .done
    cmp.l Unpack_Picture
    bne .skip
    rep #$20
    lda.w MsuSpc_PictureHooks+1,y
    tax
    sep #$20
    lda.b #$22                  ; jsl
    sta.l $7F0000,x
    lda.w MsuSpc_PictureHooks+3,y
    sta.l $7F0001,x
    lda.w MsuSpc_PictureHooks+4,y
    sta.l $7F0002,x
    lda.w MsuSpc_PictureHooks+5,y
    sta.l $7F0003,x
    lda.b #$EA                  ; nop
    sta.l $7F0004,x
.skip:
    iny #6
    bra .next
.done:
    rep #$30
    ply
    plx
    pla
    plb
    plp
    rtl

macro picture_hook(name, addr, entry)
    db Picture_<name> : dw <addr> : dl <entry>
endmacro
MsuSpc_PictureHooks:
    %picture_hook(Intro01, $F1A2, MsuSpc_Play10)
    %picture_hook(Intro04, $F190, MsuSpc_Play11)
    %picture_hook(Intro08, $F26F, MsuSpc_Mute)
    %picture_hook(Intro11, $F1A2, MsuSpc_Play05)
    %picture_hook(Intro18, $F190, MsuSpc_Play0B)
    %picture_hook(Intro21, $F1A2, MsuSpc_Play15)
    %picture_hook(Week1End1, $F1A2, MsuSpc_Play1A)
    %picture_hook(Week2End1, $F1A2, MsuSpc_Play1A)
    %picture_hook(Week3End1, $F1A2, MsuSpc_Play1A)
    %picture_hook(Ending1, $F1A2, MsuSpc_Play21)
    db $FF

; MSU_CONTROL value per track: $03 loop, $01 play once
MsuSpc_Loop:
    db $03,$01,$03,$03,$03,$03,$03,$03,$01,$03,$01,$03,$03,$03,$03,$01  ; $00-$0F
    db $03,$03,$03,$01,$03,$03,$03,$03,$03,$03,$03,$03,$03,$01,$03,$03  ; $10-$1F
    db $03,$01,$01,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03  ; $20-$2F

assert pc() <= $3FD000

org Kernel_PictureHook
    jml MsuSpc_PatchPicture

endif
