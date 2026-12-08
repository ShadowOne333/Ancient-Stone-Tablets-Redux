# BS Zelda: Ancient Stone Tablets - Single ROM (SA-1), built from asar source.
#
#   make              the ROM: out/BS Zelda AST - Single ROM (SA-1).sfc
#   make optional     every optional patch as an IPS in out/Optional patches/, plus a collision check
#   make mq           the Master Quest ROM, from the MQ week ROMs: out/BS Zelda AST MQ - Single ROM (SA-1).sfc
#   make mq-optional  the optional patches for the Master Quest ROM, in out/Optional patches (MQ)/
#   make clean
#
# Needs: asar 1.91 or 2.00 (on the PATH, or ASAR=...), GNU make, dd, cat, cp, and either
# a C compiler or the prebuilt tools in tools/win32 (used automatically on Windows).
# Put the four original week ROMs in rom/ (headered .smc or headerless .sfc both work), or
# point ROM_W1..ROM_W4 at them:  make ROM_W1=path/to/week1.smc ...

ROM_W1 ?= rom/bszelda_ast1.smc
ROM_W2 ?= rom/bszelda_ast2.smc
ROM_W3 ?= rom/bszelda_ast3.smc
ROM_W4 ?= rom/bszelda_ast4.smc
ROM_MQ1 ?= rom/bszelda_mq1.smc
ROM_MQ2 ?= rom/bszelda_mq2.smc
ROM_MQ3 ?= rom/bszelda_mq3.smc
ROM_MQ4 ?= rom/bszelda_mq4.smc

# Resolve ASAR from PATH, or fall back to a binary beside this Makefile
# or in its bin/ directory. An explicit ASAR=... setting still takes priority.
ifndef ASAR
MAKEFILE_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
ASAR_LOCAL := $(firstword $(wildcard \
	$(MAKEFILE_DIR)asar $(MAKEFILE_DIR)asar.exe \
	$(MAKEFILE_DIR)bin/asar $(MAKEFILE_DIR)bin/asar.exe))

	ifneq ($(shell command -v asar 2>/dev/null),)
		ASAR := asar
	else ifneq ($(ASAR_LOCAL),)
		ASAR := "$(ASAR_LOCAL)"
	else
		ASAR := asar
	endif
endif

CC     ?= cc
OUT    := out
NAME   := BS Zelda AST - Single ROM (SA-1)
NAME_MQ := BS Zelda AST MQ - Single ROM (SA-1)
ASARFLAGS := --no-title-check

ifeq ($(OS),Windows_NT)
  EXE := .exe
  PICPACK := tools/win32/picpack.exe
  MKIPS   := tools/win32/mkips.exe
else
  EXE :=
  PICPACK := build/tools/picpack
  MKIPS   := build/tools/mkips
endif

# Free banks of each week image that receive the compressed pictures (hex). They are empty
# in the original ROMs; banks used by any optional patch are left out so the patches never
# collide with the pictures.
PICTURE_BANKS := 1=22,27,34,35,36,37,39,3A,3B,3D;2=27,34,35,36,37,39,3A,3B,3D;3=27,34,35,36,37,39,3A,3B,3D;4=27,39,3A,3B,3D

# The full-screen pictures: name:week:first bank. Each is two LoROM banks (64 KiB) of the
# original 4 MiB week ROM. Same order as code/pictures/list.asm.
PICTURES := \
  Intro01:1:40 Intro02:1:42 Intro03:1:44 Intro04:1:46 Intro05:1:48 Intro06:1:4A \
  Intro07:1:4C Intro08:1:4E Intro09:1:50 Intro10:1:52 Intro11:1:54 Intro12:1:56 \
  Intro13:1:58 Intro14:1:5A Intro15:1:5C Intro16:1:5E Intro17:1:60 Intro18:1:62 \
  Intro19:1:64 Intro20:1:66 Intro21:1:68 Intro22:1:6A \
  Ending1:4:6C Ending2:4:6E Ending3:4:70 Ending4:4:72 Ending5:4:74 Ending6:4:76 \
  Ending7:4:78 Ending8:4:7A \
  Week1End1:1:6C Week1End2:1:6E Week1End3:1:74 Week1End4:1:76 \
  Week2End1:2:6C Week2End2:2:6E Week2End3:2:74 Week2End4:2:76 \
  Week3End1:3:6C Week3End2:3:6E Week3End3:3:74 Week3End4:3:76

PIC_NAMES := $(foreach p,$(PICTURES),$(word 1,$(subst :, ,$p)))

# Optional patches (code/optional/optional.asm): asar define opt_<id>, IPS file name, and
# group - patches in one group are alternatives and may change the same bytes (a patch can
# be in several groups: "a,b").
OPT_IDS := original_events hidden_clock itemfix_official pots_all pots_l2 \
  mascot_impa mascot_malon mascot_saria mascot_terra mascot_terra2 quarter_magic hurricane \
  grab_items cancel_flute stronger_bosses maple green_aginah lamp_burns alt_title \
  remove_sublines msu_spc msu_dub redux_link sanctuary_door move_blocks new_gfx

IPS_original_events  := Original timed events
IPS_hidden_clock     := Timeless - hidden clock
IPS_itemfix_official := Item fix
IPS_remove_sublines  := Remove sublines
IPS_msu_spc          := MSU-1 SPC replacement
IPS_msu_dub          := MSU-1 English dub
IPS_redux_link       := Redux Link
IPS_sanctuary_door   := Sanctuary exit door
IPS_move_blocks      := Move blocks indefinitely
IPS_new_gfx          := New GFX
IPS_pots_all         := Pot smashing - all swords
IPS_pots_l2          := Pot smashing - sword level 2+
IPS_mascot_impa      := Mascot - Impa
IPS_mascot_malon     := Mascot - Malon
IPS_mascot_saria     := Mascot - Saria
IPS_mascot_terra     := Mascot - Terra
IPS_mascot_terra2    := Mascot - Terra 2
IPS_quarter_magic    := 1-4 magic meter
IPS_hurricane        := Hurricane spin
IPS_grab_items       := Grab items with sword
IPS_cancel_flute     := Cancel flute transport
IPS_stronger_bosses  := Stronger bosses
IPS_maple            := Maple as Witch assistant
IPS_green_aginah     := Green Aginah
IPS_lamp_burns       := Lamp burns enemies
IPS_alt_title        := Alternate title screen

# Master Quest: its week ROMs already contain Timeless (hidden clock), Link-Malon, Stronger
# Bosses, Maple, Green Aginah, Item fix, Pot smashing (level 2+), 1/4 magic, Hurricane,
# Cancel flute, Grab items and Lamp burns enemies, so only these remain optional. The MQ
# versions are in code/mq/optional (the mascots also undo Malon).
MQ_OPT_IDS := original_events alt_title mascot_impa mascot_saria mascot_terra mascot_terra2 \
  remove_sublines msu_spc redux_link sanctuary_door move_blocks new_gfx

GROUP_pots_all         := pots
GROUP_pots_l2          := pots
GROUP_mascot_impa      := mascot
GROUP_mascot_malon     := mascot
GROUP_mascot_saria     := mascot
GROUP_mascot_terra     := mascot
GROUP_mascot_terra2    := mascot
# Redux Link goes on top of a mascot patch: built and diffed with Mascot - Malon (the boy is
# the same in all of them); it overwrites their boy, so it is not checked against them.
GROUP_redux_link       := mascot
WITH_redux_link        := -Dopt_mascot_malon=1
GROUP_msu_spc          := msu
GROUP_msu_dub          := msu,w4text
# The dub's week 4 credits reuse three item messages; Item fix rewrites one of them (the
# boomerang's). Both can be applied; the one applied last decides that message.
GROUP_itemfix_official := w4text
# New GFX moves the HUD's clock; the hidden clock removes it from the same code: one or the other.
GROUP_hidden_clock     := clock
GROUP_new_gfx          := clock

.PHONY: all optional clean
all: build/base/ast.sfc | $(OUT)
	cp build/base/ast.sfc "$(OUT)/$(NAME).sfc"

# ------------------------------------------------------------------------------------------
# Data extracted from the original ROMs
# ------------------------------------------------------------------------------------------
# A copier header (512 bytes) is detected from the file size and skipped.
romskip = $(shell echo $$(( $$(wc -c < "$1" 2>/dev/null || echo 0) % 1024 )))

# $1 = directory, $2 = week, $3 = ROM file
define WEEK_RULE
$1/week$2.sfc: $3 | $1
	@test -f "$3" || { echo "missing $3: put the week ROM in rom/ or set its ROM_ variable"; exit 1; }
	dd if="$3" of="$$@" iflag=skip_bytes,count_bytes skip=$(call romskip,$3) count=2097152 status=none
endef
# $1 = directory, $2 = name:week:bank, $3 = ROM variable prefix
define PICTURE_RULE
$1/picture_$(word 1,$(subst :, ,$2)).bin: $($3$(word 2,$(subst :, ,$2))) | $1
	dd if="$$<" of="$$@" iflag=skip_bytes,count_bytes skip=$$$$(( $(call romskip,$($3$(word 2,$(subst :, ,$2)))) + 0x$(word 3,$(subst :, ,$2)) * 32768 )) count=65536 status=none
endef
# $1 = directory, $2 = ROM variable prefix
define EXTRACT_RULES
$(foreach w,1 2 3 4,$(eval $(call WEEK_RULE,$1,$w,$($2$w))))
$(foreach p,$(PICTURES),$(eval $(call PICTURE_RULE,$1,$p,$2)))
$1/pictures.bin: $(foreach n,$(PIC_NAMES),$1/picture_$n.bin)
	cat $$^ > $$@
endef
$(eval $(call EXTRACT_RULES,build/extracted,ROM_W))
$(eval $(call EXTRACT_RULES,build/extracted-mq,ROM_MQ))

# ------------------------------------------------------------------------------------------
# Tools
# ------------------------------------------------------------------------------------------
build/tools/%: tools/%.c | build/tools
	$(CC) -O2 -o $@ $<

# ------------------------------------------------------------------------------------------
# One configuration: a main ROM or a main ROM plus one optional patch
# ------------------------------------------------------------------------------------------
ASM_SOURCES := $(shell find code -name '*.asm') $(shell find bin -name '*.bin' 2>/dev/null)

define CONFIG_RULES
# $1 = configuration, $2 = asar defines, $3 = extracted data
build/$1/pictures.bin: $3/pictures.bin $(ASM_SOURCES) | build/$1
	cp $$< $$@
	$(ASAR) $(ASARFLAGS) --fix-checksum=off $2 code/pictures/picture_code.asm $$@

build/$1/pictures.asm: build/$1/pictures.bin $(PICPACK)
	$(PICPACK) $$< build/$1 "$(PICTURE_BANKS)" $(PIC_NAMES)

build/$1/week%.sfc: $3/week%.sfc build/$1/pictures.asm $(ASM_SOURCES)
	cp $$< $$@
	$(ASAR) $(ASARFLAGS) --fix-checksum=off -Ibuild/$1 -Dweek=$$* $2 code/main.asm $$@

build/$1/ast.sfc: build/$1/week1.sfc build/$1/week2.sfc build/$1/week3.sfc build/$1/week4.sfc
	cat $$^ > $$@
	$(ASAR) $(ASARFLAGS) code/finalize.asm $$@
endef

$(eval $(call CONFIG_RULES,base,,build/extracted))
$(foreach o,$(OPT_IDS),$(eval $(call CONFIG_RULES,$o,-Dopt_$o=1 $(WITH_$o),build/extracted)))
$(eval $(call CONFIG_RULES,mq,-Dmq=1,build/extracted-mq))
$(foreach o,$(MQ_OPT_IDS),$(eval $(call CONFIG_RULES,mq_$o,-Dmq=1 -Dopt_$o=1,build/extracted-mq)))

# ------------------------------------------------------------------------------------------
# Main ROMs and optional patches
# ------------------------------------------------------------------------------------------
.PHONY: mq mq-optional
mq: build/mq/ast.sfc | $(OUT)
	cp build/mq/ast.sfc "$(OUT)/$(NAME_MQ).sfc"

IPS_DIR := $(OUT)/Optional patches
optional: all $(foreach o,$(OPT_IDS),build/$o.ips) | $(OUT)
	mkdir -p "$(IPS_DIR)"
	$(foreach o,$(OPT_IDS),cp build/$o.ips "$(IPS_DIR)/$(IPS_$o).ips" &&) true
	$(MKIPS) check build/base/ast.sfc $(foreach o,$(OPT_IDS),$(GROUP_$o):build/$o.ips)

IPS_DIR_MQ := $(OUT)/Optional patches (MQ)
mq-optional: mq $(foreach o,$(MQ_OPT_IDS),build/mq_$o.ips) | $(OUT)
	mkdir -p "$(IPS_DIR_MQ)"
	$(foreach o,$(MQ_OPT_IDS),cp build/mq_$o.ips "$(IPS_DIR_MQ)/$(IPS_$o).ips" &&) true
	$(MKIPS) check build/mq/ast.sfc $(foreach o,$(MQ_OPT_IDS),$(GROUP_$o):build/mq_$o.ips)

# English dub MSU-1: joins Conn's video files and renames his audio tracks (see README)
.PHONY: msudub
msudub: build/tools/msudub

build/mq_%.ips: build/mq_%/ast.sfc build/mq/ast.sfc $(MKIPS)
	$(MKIPS) make build/mq/ast.sfc $< $@

build/redux_link.ips: build/redux_link/ast.sfc build/mascot_malon/ast.sfc $(MKIPS)
	$(MKIPS) make build/mascot_malon/ast.sfc $< $@

build/%.ips: build/%/ast.sfc build/base/ast.sfc $(MKIPS)
	$(MKIPS) make build/base/ast.sfc $< $@

build/extracted build/extracted-mq build/tools $(OUT) $(foreach c,base mq $(OPT_IDS) $(addprefix mq_,$(MQ_OPT_IDS)),build/$c):
	mkdir -p $@

clean:
	rm -rf build

.SECONDARY:
