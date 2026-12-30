.SUFFIXES:

# ==================
# = PROJECT CONFIG =
# ==================

VERSION ?= US

ifeq ($(VERSION),EU)
  BUILD_NAME := aw2bhr_eu
  BUILD_DIR  := build/eu
  VERSION_CPPFLAGS := -DEU
  VERSION_ASFLAGS  := --defsym EU=1
else ifeq ($(VERSION),US)
  BUILD_NAME := aw2bhr
  BUILD_DIR  := build/us
  VERSION_CPPFLAGS := -DUS
  VERSION_ASFLAGS  := --defsym US=1
else
  $(error Unknown VERSION '$(VERSION)'. Use VERSION=US or VERSION=EU)
endif

SRC_DIR = src
ASM_DIR = asm

CLEAN_FILES :=
CLEAN_DIRS  :=

all: compare

# ====================
# = TOOL DEFINITIONS =
# ====================

ifeq ($(OS),Windows_NT)
  EXE := .exe
else
  EXE :=
  UNAME_S := $(shell uname -s)
endif

TOOLCHAIN ?= $(DEVKITARM)
AGBCC_HOME ?= tools/agbcc

ifneq (,$(TOOLCHAIN))
  export PATH := $(TOOLCHAIN)/bin:$(PATH)
endif

PREFIX := arm-none-eabi-

ifeq ($(UNAME_S),Darwin)
  ifneq (,$(TOOLCHAIN))
    PREFIX := $(TOOLCHAIN)/bin/$(PREFIX)
  endif
  SHASUM ?= shasum
endif

export OBJCOPY := $(PREFIX)objcopy
export OBJDUMP := $(PREFIX)objdump
export AS := $(PREFIX)as
export CPP := $(PREFIX)cpp
export LD := $(PREFIX)ld
export STRIP := $(PREFIX)strip

CC1_OLD := $(AGBCC_HOME)/bin/old_agbcc$(EXE)
CC1     := $(AGBCC_HOME)/bin/agbcc$(EXE)

SHASUM ?= sha1sum
PERL := perl

# ================
# = BUILD CONFIG =
# ================

CPPFLAGS := -I $(AGBCC_HOME)/include -iquote include -iquote . -nostdinc -undef $(VERSION_CPPFLAGS)
CFLAGS := -g -mthumb-interwork -Wimplicit -Wparentheses -Werror -fhex-asm -ffix-debug-line -fforce-addr -fprologue-bugfix -O2
ASFLAGS := -mcpu=arm7tdmi -I asm/include -I include $(VERSION_ASFLAGS)
LDFLAGS :=

LDS := $(BUILD_NAME).lds
C_SRCS := $(shell find $(SRC_DIR) -maxdepth 1 -name '*.c')

ifeq ($(VERSION),EU)
  ASM_SRCS := $(shell find $(SRC_DIR) -maxdepth 1 -name '*.s') \
              $(shell find $(ASM_DIR) -maxdepth 1 -name '*.s') \
              $(shell find $(ASM_DIR)/eu -name '*.s')
  DATA_SRCS := $(shell find data/eu -name '*.s')
else
  ASM_SRCS := $(shell find $(SRC_DIR) -maxdepth 1 -name '*.s') \
              $(shell find $(ASM_DIR) -maxdepth 1 -name '*.s')
  DATA_SRCS := $(shell find data -maxdepth 1 -name '*.s')
endif

C_GENERATED :=

# ===========
# = TARGETS =
# ===========

ROM := $(BUILD_NAME).gba
ELF := $(ROM:%.gba=%.elf)
MAP := $(ROM:%.gba=%.map)
SYM := $(ROM:%.gba=%.sym)

ifeq (,$(findstring $(C_GENERATED),$(C_SRCS)))
C_SRCS += $(C_GENERATED)
endif

C_OBJS := $(C_SRCS:%.c=$(BUILD_DIR)/%.o)
ASM_OBJS := $(ASM_SRCS:%.s=$(BUILD_DIR)/%.o)
DATA_OBJS := $(DATA_SRCS:%.s=$(BUILD_DIR)/%.o)

ALL_OBJS := $(C_OBJS) $(ASM_OBJS) $(DATA_OBJS)
ALL_DEPS := $(ALL_OBJS:%.o=%.d)

SUBDIRS := $(sort $(dir $(ALL_OBJS)))
$(shell mkdir -p $(SUBDIRS))

# ===========
# = RECIPES =
# ===========

compare: $(ROM)
	@echo "[SHA]	$<"
	@$(SHASUM) -c $(BUILD_NAME).sha1

.PHONY: compare

syms: $(SYM)

%.gba: %.elf
	@echo "[GEN]	$@"
	@$(OBJCOPY) --strip-debug -O binary $< $@

CLEAN_FILES += aw2bhr.gba aw2bhr_eu.gba

$(ELF): $(ALL_OBJS) $(LDS)
	@echo "[ LD]	$@"
	@cd $(BUILD_DIR) && $(LD) -T ../../$(LDS) -Map ../../$(MAP) -L../../tools/agbcc/lib $(ALL_OBJS:$(BUILD_DIR)/%=%) -lc -lgcc -o ../../$@ $(LDFLAGS)

CLEAN_FILES += aw2bhr.elf aw2bhr.map aw2bhr_eu.elf aw2bhr_eu.map

# C dependency files
$(BUILD_DIR)/%.d: %.c
	@$(CPP) $(CPPFLAGS) $< -o $@ -MM -MG -MT $@ -MT $(BUILD_DIR)/$*.o

# C object
$(BUILD_DIR)/%.o: %.c $(BUILD_DIR)/%.d
	@echo "[ CC]	$<"
	@$(CPP) $(CPPFLAGS) $< | iconv -f UTF-8 -t CP932 | $(CC1) $(CFLAGS) -o $(BUILD_DIR)/$*.s
	@printf ".text\n\t.align\t2, 0\n" >> $(BUILD_DIR)/$*.s
	@$(AS) $(ASFLAGS) $(BUILD_DIR)/$*.s -o $@
	@$(STRIP) -N .gcc2_compiled. $@

# ASM dependency file (dummy, generated with the object)
$(BUILD_DIR)/%.d: $(BUILD_DIR)/%.o
	@touch $@

# ASM object
$(BUILD_DIR)/%.o: %.s
	@echo "[ AS]	$<"
	@$(AS) $(ASFLAGS) $< -o $@ --MD $(BUILD_DIR)/$*.d

ifneq (clean,$(MAKECMDGOALS))
  -include $(ALL_DEPS)
  .PRECIOUS: $(BUILD_DIR)/%.d
endif

CLEAN_DIRS += build

# ===============
# = Symbol file =
# ===============

$(SYM): $(ELF)
	@echo "[GEN]	$@"
	@$(OBJDUMP) -t $< | sort -u | grep -E "^0[2389]" | $(PERL) -p -e 's/^(\w{8}) (\w).{6} \S+\t(\w{8}) (\S+)$$/\1 \2 \3 \4/g' > $@

CLEAN_FILES += aw2bhr.sym aw2bhr_eu.sym

# ==============
# = Make clean =
# ==============

CLEAN_DIRS += $(shell find . -type d -name "__pycache__")

clean:
	@rm -f $(CLEAN_FILES)
	@rm -rf $(CLEAN_DIRS)
	@echo "all cleaned..."

.PHONY: clean
