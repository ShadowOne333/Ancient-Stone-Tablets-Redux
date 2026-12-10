; BS Zelda: Ancient Stone Tablets - all four weeks in one SA-1 ROM.
;
; Assembled once per week onto that week's 2 MiB image (see the Makefile):
;     asar -Dweek=<1-4> [-Dopt_<name>=1 ...] code/main.asm build/<config>/week<n>.sfc
; The four images are then joined into the 8 MiB ROM and code/finalize.asm fixes the checksum.
; -Dmq=1 builds the Master Quest edition from the MQ week ROMs (make mq).

asar 1.91
lorom

!week ?= 1
!mq ?= 0

; Optional patches (each one is a separate IPS; see code/optional/optional.asm)
!opt_hidden_clock ?= 1
!opt_original_events ?= 0
!opt_itemfix_official ?= 1
!opt_pots_all ?= 1
!opt_pots_l2 ?= 0
!opt_mascot_impa ?= 0
!opt_mascot_malon ?= 1
!opt_mascot_saria ?= 0
!opt_mascot_terra ?= 0
!opt_mascot_terra2 ?= 0
!opt_redux_link ?= 1
!opt_quarter_magic ?= 1
!opt_hurricane ?= 1
!opt_grab_items ?= 1
!opt_cancel_flute ?= 1
!opt_stronger_bosses ?= 0
!opt_maple ?= 0
!opt_green_aginah ?= 0
!opt_lamp_burns ?= 1
!opt_alt_title ?= 1
!opt_msu_spc ?= 1
!opt_remove_sublines ?= 1
!opt_msu_dub ?= 0
!opt_sanctuary_door ?= 1
!opt_move_blocks ?= 1
!opt_new_gfx ?= 1
!opt_remove_low_health_beep ?= 0

incsrc "defines.asm"
incsrc "pictures/list.asm"
incsrc "pictures/kernel_entry_points.asm"
incsrc "optional/msu_spc_entries.asm"

; Third-party patches that are part of the ROM. The Master Quest week ROMs already contain
; Timeless (hidden clock); only its clock routine is written, with save RAM moved to BW-RAM.
if !mq
    incsrc "timeless/clock.asm"
else
    incsrc "timeless/timeless.asm"
endif

; The merge
incsrc "header.asm"
incsrc "boot.asm"
if !mq
    incsrc "mq/bwram/week!week.asm"
else
    incsrc "bwram/week!week.asm"
endif
incsrc "restart.asm"
incsrc "weather.asm"
incsrc "erase.asm"
if !opt_original_events == 0
    incsrc "timed_events.asm"
endif
if !week == 4
    incsrc "week4.asm"
else
    incsrc "week_end.asm"
endif
incsrc "pictures/hooks.asm"
incsrc "pictures/kernel.asm"

; The text: the language's text.asm (code/text/ for English, code/text/translations/<folder>/
; for a translation), with the dialogue and the item descriptions made from its text files
; (see code/text/README.md)
!text_dir ?= text
incsrc "!text_dir/text.asm"

; Optional patches last: they hold the final bytes of everything they change
if !mq
    incsrc "mq/optional/optional.asm"
else
    incsrc "optional/optional.asm"
endif
