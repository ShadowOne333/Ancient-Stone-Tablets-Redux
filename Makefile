# BS Zelda: Ancient Stone Tablets - Single ROM (SA-1), built from asar source.
#
#   make              the ROM: out/BS Zelda AST - Single ROM (SA-1).sfc
#   make optional     every optional patch as an IPS in out/Optional patches/, plus a collision check
#   make mq           the Master Quest ROM, from the MQ week ROMs: out/BS Zelda AST MQ - Single ROM (SA-1).sfc
#   make mq-optional  the optional patches for the Master Quest ROM, in out/Optional patches (MQ)/
#   make clean
#
#   TR=<translation> with any of these builds it in that language (code/text/translations/):
#   make TR=french, make mq TR=french, make optional TR=spanish ...  Its files go to build/<TR>/
#   and the outputs are named after it, e.g. "BS Zelda AST - Single ROM (SA-1) (French).sfc".
#
# Needs: asar 1.91 or 2.00 (on the PATH, or ASAR=...), GNU make, dd, cat, cp, and either
# a C compiler or the prebuilt tools in tools/win32 (used automatically on Windows).
# The text is built from the text files in code/text/ (code/text/translations/<folder>/):
# code/text/README.md.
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

# ------------------------------------------------------------------------------------------
# Translations (code/text/translations/<folder>/): the text files (see code/text/README.md),
# and asar source of everything else the translation changes, assembled onto each week ROM
# before the merge. TR_DIR_<name>: the folder. TR_ASM_<name>: its asar files, in order.
# TR_MQ_<name>: set when it has the Master Quest edition. TR_TITLE_<name>: the language's
# display name. TR_BANKS_<name> / TR_BANKS_MQ_<name>: the pictures' banks, where the
# translation needs others. Translated pictures: <folder>/pictures/w<n>.ips (mq<n>.ips; a
# Master Quest week without one uses w<n>.ips): the translation's changes in the upper 2 MiB
# of that week ROM, where the full-screen pictures are, applied after its asar files.
# ------------------------------------------------------------------------------------------
TRANSLATIONS := japanese japanese-darkshade spanish french

TR_TITLE_japanese := Japanese
TR_DIR_japanese := japanese
TR_ASM_japanese := code/text/translations/japanese/japanese.asm
TR_TITLE_japanese-darkshade := Japanese, Darkshade's title screen
TR_DIR_japanese-darkshade := japanese
TR_ASM_japanese-darkshade := code/text/translations/japanese/japanese.asm code/text/translations/japanese/title_darkshade.asm
TR_TITLE_spanish := Spanish
TR_DIR_spanish := spanish
TR_ASM_spanish := code/text/translations/spanish/spanish.asm
TR_TITLE_french := French
TR_DIR_french := french
TR_ASM_french := code/text/translations/french/french.asm
TR_MQ_french := yes

# The pictures' banks with a translation whose pictures differ (see PICTURE_BANKS below). Its
# translated pictures compress less well, so there are more banks: $22 in weeks 2-4 (MQ: from
# $9200, as the MQ ROMs use its start), and bank $3D only between the translation's own data
# at its start and end.
TR_BANKS_french := 1=22,27,34,35,36,37,39,3A,3B,3D:9100-FF00;2=22,27,34,35,36,37,39,3A,3B,3D:9100-FF00;3=22,27,34,35,36,37,39,3A,3B,3D:9100-FF00;4=22,27,39,3A,3B,3D:9100-FF00
TR_BANKS_MQ_french := 1=22,27,34,35,36,37,39,3A,3B,3D:9100-FF00;2=22:9200,27,34,35,36,37,39,3A,3B,3D:9100-FF00;3=22:9200,27,34,35,36,37,39,3A,3B,3D:9100-FF00;4=22:9200,27,39,3A,3B,3D:9100-FF00

comma := ,
B := build
ifdef TR
  ifeq ($(filter $(TR),$(TRANSLATIONS)),)
    $(error unknown translation TR=$(TR); choose one of: $(TRANSLATIONS))
  endif
  B := build/$(TR)
endif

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

# A target whose recipe fails is deleted (an unpatched copy must not count as built).
.DELETE_ON_ERROR:

CC     ?= cc
OUT    := out
NAME   := BS Zelda AST - Single ROM (SA-1)$(if $(TR), ($(TR_TITLE_$(TR))))
NAME_MQ := BS Zelda AST MQ - Single ROM (SA-1)$(if $(TR), ($(TR_TITLE_$(TR))))
ASARFLAGS := --no-title-check

ifeq ($(OS),Windows_NT)
  EXE := .exe
  PICPACK := tools/win32/picpack.exe
  MKIPS   := tools/win32/mkips.exe
  TEXTCONV := tools/win32/textconv.exe
else
  EXE :=
  PICPACK := build/tools/picpack
  MKIPS   := build/tools/mkips
  TEXTCONV := build/tools/textconv
endif

# Free banks of each week image that receive the compressed pictures (hex). They are empty
# in the original ROMs; banks used by any optional patch are left out so the patches never
# collide with the pictures.
PICTURE_BANKS := 1=22,27,34,35,36,37,39,3A,3B,3D;2=27,34,35,36,37,39,3A,3B,3D;3=27,34,35,36,37,39,3A,3B,3D;4=27,39,3A,3B,3D
PICTURE_BANKS_MQ := $(PICTURE_BANKS)
ifdef TR
  PICTURE_BANKS := $(or $(TR_BANKS_$(TR)),$(PICTURE_BANKS))
  PICTURE_BANKS_MQ := $(or $(TR_BANKS_MQ_$(TR)),$(PICTURE_BANKS_MQ))
endif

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

# With a translation, the optional patches that would change its bytes are left out:
#   New GFX (its menu labels and texts are English), the English dub, and the patches that
#   have English messages (Item fix, Hurricane spin, 1/4 magic meter: text/dialogue.txt);
#   Japanese with Darkshade's title screen: the Alternate title screen as well;
#   French: also the patches that change code the French translation changed (file select:
#   the mascots and so Redux Link; the item menu's time label: Timeless - hidden clock; the
#   flute map: Cancel flute transport; the title screen: Alternate title screen).
TR_NO_OPT := new_gfx msu_dub itemfix_official hurricane quarter_magic
TR_NO_OPT_japanese-darkshade := alt_title
TR_NO_OPT_french := mascot_impa mascot_malon mascot_saria mascot_terra mascot_terra2 \
  redux_link hidden_clock cancel_flute alt_title
TR_NO_MQ_OPT := new_gfx
TR_NO_MQ_OPT_french := alt_title mascot_impa mascot_saria mascot_terra mascot_terra2
ifdef TR
  OPT_IDS_OUT := $(filter-out $(TR_NO_OPT) $(TR_NO_OPT_$(TR)),$(OPT_IDS))
  # and they are off in its ROMs too, whatever code/main.asm turns on by default
  TR_OFF = $(foreach o,$(sort $(TR_NO_OPT) $(TR_NO_OPT_$(TR)) $(TR_NO_MQ_OPT) $(TR_NO_MQ_OPT_$(TR))),-Dopt_$o=0)
  MQ_OPT_IDS_OUT := $(filter-out $(TR_NO_MQ_OPT) $(TR_NO_MQ_OPT_$(TR)),$(MQ_OPT_IDS))
else
  OPT_IDS_OUT := $(OPT_IDS)
  MQ_OPT_IDS_OUT := $(MQ_OPT_IDS)
endif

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
all: $(B)/base/ast.sfc | $(OUT)
	cp $(B)/base/ast.sfc "$(OUT)/$(NAME).sfc"

# ------------------------------------------------------------------------------------------
# Data extracted from the original ROMs
# ------------------------------------------------------------------------------------------
# A copier header (512 bytes) is detected from the file size and skipped.
romskip = $(shell echo $$(( $$(wc -c < "$1" 2>/dev/null || echo 0) % 1024 )))

# With a translation, its asar files are first assembled onto the week ROMs (without a copier
# header), saved as $(B)/rom/week<n>.sfc (MQ: mq<n>.sfc), which then stand in for the ROM_
# variables. $1 = output, $2 = ROM file, $3 = week, $4 = 1 for Master Quest
TR_FOLDER = code/text/translations/$(TR_DIR_$(TR))
TR_FILES = $(TR_ASM_$(TR)) $(shell find $(TR_FOLDER) -name '*.bin' -o -name '*.ips' -path '*/pictures/*' 2>/dev/null)
TR_PICS = $(firstword $(wildcard $(if $(filter 1,$2),$(TR_FOLDER)/pictures/mq$1.ips) $(TR_FOLDER)/pictures/w$1.ips))
define TR_ROM_RULE
$1: $2 $(TR_FILES) $(MKIPS)
	@test -f "$2" || { echo "missing $2: put the week ROM in rom/ or set its ROM_ variable"; exit 1; }
	@test "$4" = 0 -o -n "$(TR_MQ_$(TR))" || { echo "translation $(TR) has no Master Quest edition"; exit 1; }
	mkdir -p $(dir $1)
	dd if="$2" of="$$@" iflag=skip_bytes skip=$(call romskip,$2) status=none
	$(foreach a,$(TR_ASM_$(TR)),$(ASAR) $(ASARFLAGS) --fix-checksum=off -Dweek=$3 -Dmq=$4 $a $$@ &&) true
	$(if $(call TR_PICS,$3,$4),$(MKIPS) apply $$@ $(call TR_PICS,$3,$4))
endef
ifdef TR
  $(foreach w,1 2 3 4,$(eval $(call TR_ROM_RULE,$(B)/rom/week$w.sfc,$(ROM_W$w),$w,0)))
  $(foreach w,1 2 3 4,$(eval $(call TR_ROM_RULE,$(B)/rom/mq$w.sfc,$(ROM_MQ$w),$w,1)))
  $(foreach w,1 2 3 4,$(eval ROM_W$w := $(B)/rom/week$w.sfc))
  $(foreach w,1 2 3 4,$(eval ROM_MQ$w := $(B)/rom/mq$w.sfc))
endif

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
$(eval $(call EXTRACT_RULES,$(B)/extracted,ROM_W))
$(eval $(call EXTRACT_RULES,$(B)/extracted-mq,ROM_MQ))

# ------------------------------------------------------------------------------------------
# Tools
# ------------------------------------------------------------------------------------------
build/tools/%: tools/%.c | build/tools
	$(CC) -O2 -o $@ $<

# ------------------------------------------------------------------------------------------
# The text (code/text/README.md): the language's text files, turned into asar source in $(B)/text
# by textconv; the language's text.asm (included by code/main.asm) places it.
# ------------------------------------------------------------------------------------------
TEXT_DIR := $(if $(TR),code/text/translations/$(TR_DIR_$(TR)),code/text)
LABEL_dialogue := Dialogue
LABEL_descriptions := Descriptions

$(B)/text/%.asm: $(TEXT_DIR)/%.txt $(TEXT_DIR)/%.tbl $(TEXTCONV) | $(B)/text
	$(TEXTCONV) $(TEXT_DIR)/$*.tbl $(TEXT_DIR)/$*.txt $@ $(LABEL_$*)

TEXT_ASM := $(B)/text/dialogue.asm $(B)/text/descriptions.asm $(TEXT_DIR)/text.asm

# ------------------------------------------------------------------------------------------
# One configuration: a main ROM or a main ROM plus one optional patch
# ------------------------------------------------------------------------------------------
ASM_SOURCES := $(shell find code -name '*.asm') $(shell find bin -name '*.bin' 2>/dev/null)

define CONFIG_RULES
# $1 = configuration, $2 = asar defines, $3 = extracted data, $4 = picture banks
$(B)/$1/pictures.bin: $3/pictures.bin $(ASM_SOURCES) | $(B)/$1
	cp $$< $$@
	$(ASAR) $(ASARFLAGS) --fix-checksum=off $(TR_OFF) $2 code/pictures/picture_code.asm $$@

$(B)/$1/pictures.asm: $(B)/$1/pictures.bin $(PICPACK)
	$(PICPACK) $$< $(B)/$1 "$4" $(PIC_NAMES)

$(B)/$1/week%.sfc: $3/week%.sfc $(B)/$1/pictures.asm $(ASM_SOURCES) $(TEXT_ASM)
	cp $$< $$@
	$(ASAR) $(ASARFLAGS) --fix-checksum=off -I$(B)/$1 -I$(B)/text -Dtext_dir=$(patsubst code/%,%,$(TEXT_DIR)) -Dweek=$$* $(TR_OFF) $2 code/main.asm $$@

$(B)/$1/ast.sfc: $(B)/$1/week1.sfc $(B)/$1/week2.sfc $(B)/$1/week3.sfc $(B)/$1/week4.sfc
	cat $$^ > $$@
	$(ASAR) $(ASARFLAGS) code/finalize.asm $$@
endef

$(eval $(call CONFIG_RULES,base,,$(B)/extracted,$(PICTURE_BANKS)))
$(foreach o,$(OPT_IDS),$(eval $(call CONFIG_RULES,$o,-Dopt_$o=1 $(WITH_$o),$(B)/extracted,$(PICTURE_BANKS))))
$(eval $(call CONFIG_RULES,mq,-Dmq=1,$(B)/extracted-mq,$(PICTURE_BANKS_MQ)))
$(foreach o,$(MQ_OPT_IDS),$(eval $(call CONFIG_RULES,mq_$o,-Dmq=1 -Dopt_$o=1,$(B)/extracted-mq,$(PICTURE_BANKS_MQ))))

# ------------------------------------------------------------------------------------------
# Main ROMs and optional patches
# ------------------------------------------------------------------------------------------
.PHONY: mq mq-optional
mq: $(B)/mq/ast.sfc | $(OUT)
	cp $(B)/mq/ast.sfc "$(OUT)/$(NAME_MQ).sfc"

IPS_DIR := $(OUT)/Optional patches$(if $(TR), ($(TR_TITLE_$(TR))))
optional: all $(foreach o,$(OPT_IDS_OUT),$(B)/$o.ips) | $(OUT)
	mkdir -p "$(IPS_DIR)"
	$(foreach o,$(OPT_IDS_OUT),cp $(B)/$o.ips "$(IPS_DIR)/$(IPS_$o).ips" &&) true
	$(MKIPS) check $(B)/base/ast.sfc $(foreach o,$(OPT_IDS_OUT),$(GROUP_$o):$(B)/$o.ips)

IPS_DIR_MQ := $(OUT)/Optional patches (MQ$(if $(TR),$(comma) $(TR_TITLE_$(TR))))
mq-optional: mq $(foreach o,$(MQ_OPT_IDS_OUT),$(B)/mq_$o.ips) | $(OUT)
	mkdir -p "$(IPS_DIR_MQ)"
	$(foreach o,$(MQ_OPT_IDS_OUT),cp $(B)/mq_$o.ips "$(IPS_DIR_MQ)/$(IPS_$o).ips" &&) true
	$(MKIPS) check $(B)/mq/ast.sfc $(foreach o,$(MQ_OPT_IDS_OUT),$(GROUP_$o):$(B)/mq_$o.ips)

# English dub MSU-1: joins Conn's video files and renames his audio tracks (see README)
.PHONY: msudub
msudub: build/tools/msudub

$(B)/mq_%.ips: $(B)/mq_%/ast.sfc $(B)/mq/ast.sfc $(MKIPS)
	$(MKIPS) make $(B)/mq/ast.sfc $< $@

$(B)/redux_link.ips: $(B)/redux_link/ast.sfc $(B)/mascot_malon/ast.sfc $(MKIPS)
	$(MKIPS) make $(B)/mascot_malon/ast.sfc $< $@

$(B)/%.ips: $(B)/%/ast.sfc $(B)/base/ast.sfc $(MKIPS)
	$(MKIPS) make $(B)/base/ast.sfc $< $@

$(B)/extracted $(B)/extracted-mq $(B)/text build/tools $(OUT) $(foreach c,base mq $(OPT_IDS) $(addprefix mq_,$(MQ_OPT_IDS)),$(B)/$c):
	mkdir -p $@

clean:
	rm -rf build

.SECONDARY:
