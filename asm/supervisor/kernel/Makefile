BUILD_DIR := build
RM	:= rm -f
ifeq ($(OS),Windows_NT)
# Windows Host
GCCPREFIX	?= 
else
GCCPREFIX	?= loongarch32r-linux-gnusf-
endif
LD	:= $(GCCPREFIX)ld
CC	:= $(GCCPREFIX)gcc
OBJCOPY	:= $(GCCPREFIX)objcopy
OBJDUMP	:= $(GCCPREFIX)objdump
PYTHON	?= python3
OBJDIR	:= $(BUILD_DIR)/obj
INCLUDE	:= include
SRCDIR	:= kern
LDSCRIPT	:= kern/kernel.ld
SDKDIR	:= ../../../..
MIF_CONVERTER	:= ../utility/bin_to_mem.py
SRC	:= $(foreach sdir, $(SRCDIR), $(wildcard $(sdir)/*.S))
OBJ	:= $(patsubst $(SRCDIR)/%.S, $(OBJDIR)/%.o, $(SRC))
DEP	:= $(OBJ:.o=.d)
TARGET	:= $(BUILD_DIR)/kernel.elf
ASFLAG	:= -nostdinc -nostdlib -fno-builtin -mabi=ilp32s -g -fdebug-prefix-map=$(CURDIR)=.
CACHE_MODE ?= auto

override ON_FPGA ?= y
ifeq ($(ON_FPGA), y)
	MACH_DEF = -DMACH_FPGA
else
   	MACH_DEF = -DMACH_QEMU
endif
ASFLAG += $(MACH_DEF)
ifeq ($(CACHE_MODE), uncache)
	ASFLAG += -DSUPERVISOR_FORCE_UNCACHE
endif
CONFIG_FILE := $(BUILD_DIR)/.config_$(ON_FPGA)_$(CACHE_MODE)

.PHONY: all uncache install install-uncache clean checkdirs show-utest test fib

all: $(TARGET) $(BUILD_DIR)/kernel.bin $(BUILD_DIR)/kernel.dis $(BUILD_DIR)/axi_ram.mif show-utest test

uncache:
	$(MAKE) CACHE_MODE=uncache all

install: all
	cp $(BUILD_DIR)/axi_ram.mif $(SDKDIR)/axi_ram.mif

install-uncache:
	$(MAKE) CACHE_MODE=uncache install

$(CONFIG_FILE): | $(BUILD_DIR)
	@rm -f $(BUILD_DIR)/.config_*
	touch $@

$(BUILD_DIR):
	mkdir -p $@

$(TARGET): $(OBJ) $(LDSCRIPT) | $(OBJDIR)
	$(LD) $(OBJ) -T$(LDSCRIPT) -o $@

$(OBJ): $(OBJDIR)/%.o : $(SRCDIR)/%.S $(CONFIG_FILE) | $(OBJDIR)
	$(CC) -o $@ $< -c -I$(INCLUDE) $(ASFLAG) -MMD -MP -MF $(@:.o=.d)

checkdirs: $(OBJDIR)

$(OBJDIR):
	mkdir -p $@

$(BUILD_DIR)/kernel.bin: $(TARGET)
	@$(OBJCOPY) -j .text -j .rodata -j .got -O binary $< $@

$(BUILD_DIR)/kernel.dis: $(TARGET)
	$(OBJDUMP) -d -S -l $< > $@

$(BUILD_DIR)/axi_ram.mif: $(BUILD_DIR)/kernel.bin $(MIF_CONVERTER)
	$(PYTHON) $(MIF_CONVERTER) $< $@

$(BUILD_DIR)/test.bin: $(BUILD_DIR)/kernel.bin
	$(PYTHON) merge_test.py --kernel-bin $< --cwd $(CURDIR) -o $@

.PHONY: test
test: $(BUILD_DIR)/test.bin

show-utest: $(TARGET)
	@$(OBJDUMP) -D $< | grep "^[0-9a-f]\{8\} <UTEST_" | grep -n --color=auto 'UTEST_'

clean:
	-$(RM) -r $(BUILD_DIR)

-include $(DEP)

# ---- fibonacci test binary ---------------------------------
.PHONY: fib
fib: $(BUILD_DIR)/fib.bin $(BUILD_DIR)/fib.dis

$(BUILD_DIR)/fib.elf: test/fib/fib.S | $(BUILD_DIR)
	$(CC) $(ASFLAG) -Ttext 0x1c300000 -o $@ $<

$(BUILD_DIR)/fib.bin: $(BUILD_DIR)/fib.elf
	$(OBJCOPY) -j .text -O binary $< $@

$(BUILD_DIR)/fib.dis: $(BUILD_DIR)/fib.elf
	$(OBJDUMP) -d -S -l $< > $@
