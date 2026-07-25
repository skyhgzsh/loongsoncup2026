BUILD_DIR := build
GCCPREFIX  ?= loongarch32r-linux-gnusf-
override FLAGS += -nostdinc -nostdlib -fno-builtin -mabi=ilp32s -g

CC      := $(GCCPREFIX)gcc
OBJCOPY := $(GCCPREFIX)objcopy
OBJDUMP := $(GCCPREFIX)objdump

# -- all: build sample + supervisor ---------------------------
.PHONY: all
all: run run-supervisor

# -- user sample (delegate to asm/sample/) --------------------
.PHONY: run run-user
run run-user:
	$(MAKE) -C sample GCCPREFIX="$(GCCPREFIX)"

# -- supervisor → asm/supervisor/kernel/build/ --------------
SUPERVISOR_DIR := supervisor
KERNEL_DIR    := $(SUPERVISOR_DIR)/kernel

.PHONY: run-supervisor
run-supervisor:
	$(MAKE) -C $(KERNEL_DIR) GCCPREFIX="$(GCCPREFIX)" CACHE_MODE=auto all

# -- generic: loose .s files in asm/ → build/ ----------------
SRC  := $(wildcard *.s)
BINS := $(addprefix $(BUILD_DIR)/, $(SRC:.s=.bin))

$(BUILD_DIR)/%.bin: $(BUILD_DIR)/%.elf
	$(OBJCOPY) -j .text -O binary $^ $@

$(BUILD_DIR)/%.elf: %.s | $(BUILD_DIR)
	$(CC) $(FLAGS) -Ttext 0x80100000 -o $@ $^

$(BUILD_DIR):
	mkdir -p $@

# -- clean ----------------------------------------------------
.PHONY: clean
clean:
	$(MAKE) -C sample clean
	$(MAKE) -C $(KERNEL_DIR) clean
	$(MAKE) -C $(SUPERVISOR_DIR) -f build_all.sh --clean 2>/dev/null || true
	rm -rf $(SUPERVISOR_DIR)/build
	rm -rf $(BUILD_DIR)
