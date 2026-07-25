# asm/sample/Makefile — build user sample programs to build/
#
# Targets:
#   make            build all .s → build/*.elf, build/*.bin, build/*.dis
#   make run        alias for make
#   make clean      remove build/

BUILD_DIR := build
GCCPREFIX  ?= loongarch32r-linux-gnusf-
override FLAGS += -nostdinc -nostdlib -fno-builtin -mabi=ilp32s -g

CC      := $(GCCPREFIX)gcc
OBJCOPY := $(GCCPREFIX)objcopy
OBJDUMP := $(GCCPREFIX)objdump

SRC := $(wildcard *.s)
ELF := $(addprefix $(BUILD_DIR)/, $(SRC:.s=.elf))
BIN := $(addprefix $(BUILD_DIR)/, $(SRC:.s=.bin))
DIS := $(addprefix $(BUILD_DIR)/, $(SRC:.s=.dis))

.PHONY: all run
all run: $(ELF) $(BIN) $(DIS)

$(BUILD_DIR)/%.elf: %.s | $(BUILD_DIR)
	$(CC) $(FLAGS) -Ttext 0x1c300000 -o $@ $^

$(BUILD_DIR)/%.bin: $(BUILD_DIR)/%.elf
	$(OBJCOPY) -j .text -O binary $< $@

$(BUILD_DIR)/%.dis: $(BUILD_DIR)/%.elf
	$(OBJDUMP) -d -S -l $< > $@

$(BUILD_DIR):
	mkdir -p $@

.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)
