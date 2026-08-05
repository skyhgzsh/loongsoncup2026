VERILATOR ?= verilator
PYTHON ?= python3
HOSTCC ?= gcc
GZIP ?= gzip
CROSS_PREFIX ?= loongarch32r-linux-gnusf-
CROSS_CC := $(CROSS_PREFIX)gcc
CROSS_LD := $(CROSS_PREFIX)ld
CROSS_OBJCOPY := $(CROSS_PREFIX)objcopy
AS_INCLUDE := -I../asm/supervisor/kernel/include

# The submitted RTL lives in src/soc. Keep this overridable for alternate
# generated RTL trees, but use the repository's actual source tree by default.
RTL_DIR ?= ../src/soc
BUILD_DIR := build

SIMU ?= 1
TRACE ?= 0
FREQ ?= 200000000
RAM_FREQ ?= 65000000

# Verilator binaries bake macro values into generated C++.  Keep each macro
# configuration separate so, for example, a later default `make fib` cannot
# accidentally execute the previously built 333.333 MHz binary.
CONFIG_TAG := f$(FREQ)_sim$(SIMU)_trace$(TRACE)
OBJ_DIR := $(BUILD_DIR)/obj_$(CONFIG_TAG)
URT_OBJ_DIR := $(BUILD_DIR)/urt_obj_$(CONFIG_TAG)
SUP_OBJ_DIR := $(BUILD_DIR)/supervisor_obj_$(CONFIG_TAG)
ISA_AUDIT_OBJ_DIR := $(BUILD_DIR)/isa_decode_audit_obj
CCACHE_DIR ?= $(abspath $(BUILD_DIR)/ccache)

WARN_FLAGS := -Wall -Wno-fatal -Wno-DECLFILENAME -Wno-UNUSED -Wno-PINCONNECTEMPTY
DEFINES := -DFREQ=$(FREQ)
ifeq ($(SIMU),1)
DEFINES += -DSIMU -DSIMULATION
endif
ifeq ($(TRACE),1)
DEFINES += -DTRACE --trace --trace-structs
endif

VFLAGS := --binary --timing --sv $(WARN_FLAGS) $(DEFINES) \
	-I$(RTL_DIR) -f $(RTL_DIR)/filelist.f \
	--top-module cpu_tb --Mdir $(OBJ_DIR)
URT_VFLAGS := --binary --timing --sv $(WARN_FLAGS) $(DEFINES) \
	-I$(RTL_DIR) -f $(RTL_DIR)/filelist.f \
	--top-module lsu_direct_tb --Mdir $(URT_OBJ_DIR)
SUP_VFLAGS := --binary --timing --sv $(WARN_FLAGS) $(DEFINES) \
	-I$(RTL_DIR) -f $(RTL_DIR)/filelist.f \
	--top-module supervisor_tb --Mdir $(SUP_OBJ_DIR)

TB_SRCS := tb_cpu.sv sram_model.sv KonataTrace.sv
RTL_SRCS := $(foreach f,$(shell sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$$/d' $(RTL_DIR)/filelist.f),$(RTL_DIR)/$(f))
SIM_EXE := $(OBJ_DIR)/Vcpu_tb
URT_EXE := $(URT_OBJ_DIR)/Vlsu_direct_tb
SUP_EXE := $(SUP_OBJ_DIR)/Vsupervisor_tb
RBQ_OBJ_DIR := $(BUILD_DIR)/rbq_obj_$(CONFIG_TAG)
RBQ_EXE := $(RBQ_OBJ_DIR)/Vrbq_tb
ISA_AUDIT_EXE := $(ISA_AUDIT_OBJ_DIR)/Visa_decode_audit

FIB_BIN := ../asm/supervisor/kernel/build/fib.bin
FIB_MEM := $(BUILD_DIR)/fib.mem
FIB_CYCLES ?= 10000

STREAM_DIR := $(BUILD_DIR)/stream
STREAM_OBJ := $(STREAM_DIR)/stream.o
STREAM_ELF := $(STREAM_DIR)/stream.elf
STREAM_BIN := $(STREAM_DIR)/stream.bin
STREAM_MIF := $(STREAM_DIR)/axi_ram.mif
STREAM_CYCLES ?= 20000000

MATRIX_DIR := $(BUILD_DIR)/matrix
MATRIX_OBJ := $(MATRIX_DIR)/matrix.o
MATRIX_ELF := $(MATRIX_DIR)/matrix.elf
MATRIX_BIN := $(MATRIX_DIR)/matrix.bin
MATRIX_CODE_MIF := $(MATRIX_DIR)/matrix_code.mif
MATRIX_EXT_DIR := $(MATRIX_DIR)/data
MATRIX_EXT_MIF := $(MATRIX_EXT_DIR)/matrix.mif
MATRIX_CYCLES ?= 120000000

MIXED_DIR := $(BUILD_DIR)/mixed
MIXED_OBJ := $(MIXED_DIR)/mixed.o
MIXED_ELF := $(MIXED_DIR)/mixed.elf
MIXED_BIN := $(MIXED_DIR)/mixed.bin
MIXED_CODE_MIF := $(MIXED_DIR)/mixed_code.mif
MIXED_EXT_DIR := $(MIXED_DIR)/data
MIXED_EXT_MIF := $(MIXED_EXT_DIR)/mixed.mif
MIXED_CYCLES ?= 20000000

CRYPTO_DIR := $(BUILD_DIR)/crypto
CRYPTO_OBJ := $(CRYPTO_DIR)/crypto.o
CRYPTO_ELF := $(CRYPTO_DIR)/crypto.elf
CRYPTO_BIN := $(CRYPTO_DIR)/crypto.bin
CRYPTO_CODE_MIF := $(CRYPTO_DIR)/crypto_code.mif
CRYPTO_GEN := $(CRYPTO_DIR)/gen_cryptonight
CRYPTO_EXPECTED_BIN := $(CRYPTO_DIR)/crypto_expected.bin
CRYPTO_REF_MIF := $(CRYPTO_DIR)/crypto_expected.mif
CRYPTO_CYCLES ?= 200000000

# Standard supervisor (CACHE_MODE=auto) integration tests.  The CPU reports
# no L1 cache through CPUCFG, so the unmodified auto kernel takes its intended
# no-cache/direct-address path without executing CSR or cache operations.
SUPERVISOR_KERNEL_DIR := ../asm/supervisor/kernel
SUPERVISOR_KERNEL_MIF := $(SUPERVISOR_KERNEL_DIR)/build/axi_ram.mif
SUPERVISOR_KERNEL_BIN := $(SUPERVISOR_KERNEL_DIR)/build/kernel.bin
SUPERVISOR_STREAM_DIR := $(BUILD_DIR)/supervisor_stream
SUPERVISOR_STREAM_MIF := $(SUPERVISOR_STREAM_DIR)/axi_ram.mif

SUPERVISOR_STREAM_UART := ../asm/supervisor/kernel/test/stream/uart_in.bin
SUPERVISOR_MATRIX_UART := ../asm/supervisor/kernel/test/matrix/uart_in.bin
SUPERVISOR_MIXED_UART := ../asm/supervisor/kernel/test/mixed/uart_in.bin
SUPERVISOR_CRYPTO_UART := ../asm/supervisor/kernel/test/crypto/uart_in.bin

SUPERVISOR_STREAM_CYCLES ?= 20000000
SUPERVISOR_MIXED_CYCLES ?= 20000000
SUPERVISOR_MATRIX_CYCLES ?= 120000000
SUPERVISOR_CRYPTO_CYCLES ?= 250000000

KONATA_DIR ?= $(BUILD_DIR)/konata
KONATA_PERIOD ?= 200000
KONATA_SAMPLE ?= 200
KONATA_ARGS = +KONATA_PERIOD=$(KONATA_PERIOD) +KONATA_SAMPLE=$(KONATA_SAMPLE)

.PHONY: all lint isa-decode-audit run fib stream matrix mixed crypto uart \
	supervisor-build supervisor-run supervisor-stream supervisor-mixed \
	supervisor-matrix supervisor-crypto supervisor-all \
	konata-stream konata-mixed konata-matrix konata-crypto konata-all clean

all: run

lint:
	$(VERILATOR) --lint-only --sv $(WARN_FLAGS) $(DEFINES) \
		-I$(RTL_DIR) -f $(RTL_DIR)/filelist.f --top-module CPU

$(ISA_AUDIT_EXE): isa_decode_audit.sv $(RTL_DIR)/ISA.svh $(RTL_DIR)/CFG.svh
	mkdir -p $(BUILD_DIR) $(CCACHE_DIR)
	env CCACHE_DIR=$(CCACHE_DIR) $(VERILATOR) --binary --sv $(WARN_FLAGS) \
		-I$(RTL_DIR) $< --top-module isa_decode_audit --Mdir $(ISA_AUDIT_OBJ_DIR)

isa-decode-audit: $(ISA_AUDIT_EXE)
	$(ISA_AUDIT_EXE)

$(SIM_EXE): $(TB_SRCS) $(RTL_SRCS)
	mkdir -p $(BUILD_DIR) $(CCACHE_DIR)
	env CCACHE_DIR=$(CCACHE_DIR) $(VERILATOR) $(VFLAGS) $(TB_SRCS)

$(URT_EXE): tb_lsu_direct.sv $(RTL_SRCS)
	mkdir -p $(BUILD_DIR) $(CCACHE_DIR)
	env CCACHE_DIR=$(CCACHE_DIR) $(VERILATOR) $(URT_VFLAGS) tb_lsu_direct.sv

$(RBQ_EXE): tb_rbq.sv $(RTL_SRCS)
	mkdir -p $(BUILD_DIR) $(CCACHE_DIR)
	env CCACHE_DIR=$(CCACHE_DIR) $(VERILATOR) --binary --timing --sv \
		$(WARN_FLAGS) $(DEFINES) -I$(RTL_DIR) -f $(RTL_DIR)/filelist.f \
		--top-module rbq_tb --Mdir $(RBQ_OBJ_DIR) tb_rbq.sv

$(SUP_EXE): tb_supervisor.sv sram_model.sv KonataTrace.sv $(RTL_SRCS)
	mkdir -p $(BUILD_DIR) $(CCACHE_DIR)
	env CCACHE_DIR=$(CCACHE_DIR) $(VERILATOR) $(SUP_VFLAGS) tb_supervisor.sv sram_model.sv KonataTrace.sv

run: $(SIM_EXE)
	$(SIM_EXE) $(ARGS)

supervisor-run: $(SUP_EXE)
	$(SUP_EXE) $(ARGS)

$(FIB_MEM): $(FIB_BIN)
	mkdir -p $(BUILD_DIR)
	$(PYTHON) ../asm/supervisor/utility/bin_to_mem.py $< $@ --format hex

$(FIB_BIN):
	$(MAKE) -C ../asm/supervisor/kernel fib

fib: $(FIB_MEM)
	$(MAKE) run ARGS="+BSE_HEX=$(FIB_MEM) +CYCLES=$(FIB_CYCLES) +CHECK_FIB"

$(STREAM_OBJ): stream.S
	mkdir -p $(STREAM_DIR)
	$(CROSS_CC) -nostdinc -nostdlib -fno-builtin -mabi=ilp32s -c -o $@ $<

$(STREAM_ELF): $(STREAM_OBJ)
	$(CROSS_LD) -Ttext 0x1c000000 -e _start -o $@ $<

$(STREAM_BIN): $(STREAM_ELF)
	$(CROSS_OBJCOPY) -j .text -O binary $< $@

$(STREAM_MIF): $(STREAM_BIN) ../asm/supervisor/utility/stream/gen_stream.py
	$(PYTHON) ../asm/supervisor/utility/stream/gen_stream.py \
		--kernel-bin $(STREAM_BIN) --output-dir $(STREAM_DIR)

stream: $(STREAM_MIF)
	$(MAKE) run ARGS="+BSE_MIF=$(STREAM_MIF) +CYCLES=$(STREAM_CYCLES) +WAIT_DONE +CHECK_STREAM"

$(MATRIX_OBJ): matrix.S ../asm/supervisor/kernel/include/regdef.h
	mkdir -p $(MATRIX_DIR)
	$(CROSS_CC) -nostdinc -nostdlib -fno-builtin -mabi=ilp32s $(AS_INCLUDE) -c -o $@ $<

$(MATRIX_ELF): $(MATRIX_OBJ)
	$(CROSS_LD) -Ttext 0x1c000000 -e _start -o $@ $<

$(MATRIX_BIN): $(MATRIX_ELF)
	$(CROSS_OBJCOPY) -j .text -O binary $< $@

$(MATRIX_CODE_MIF): $(MATRIX_BIN) ../asm/supervisor/utility/bin_to_mem.py
	$(PYTHON) ../asm/supervisor/utility/bin_to_mem.py $< $@

$(MATRIX_EXT_MIF): ../asm/supervisor/utility/matrix/gen_matrix.py
	mkdir -p $(MATRIX_EXT_DIR)
	$(PYTHON) ../asm/supervisor/utility/matrix/gen_matrix.py --output-dir $(MATRIX_EXT_DIR)

matrix: $(MATRIX_CODE_MIF) $(MATRIX_EXT_MIF)
	$(MAKE) run ARGS="+BSE_MIF=$(MATRIX_CODE_MIF) +EXT_MIF=$(MATRIX_EXT_MIF) +CYCLES=$(MATRIX_CYCLES) +WAIT_DONE +CHECK_MATRIX"

$(MIXED_OBJ): mixed.S ../asm/supervisor/kernel/include/regdef.h
	mkdir -p $(MIXED_DIR)
	$(CROSS_CC) -nostdinc -nostdlib -fno-builtin -mabi=ilp32s $(AS_INCLUDE) -c -o $@ $<

$(MIXED_ELF): $(MIXED_OBJ)
	$(CROSS_LD) -Ttext 0x1c000000 -e _start -o $@ $<

$(MIXED_BIN): $(MIXED_ELF)
	$(CROSS_OBJCOPY) -j .text -O binary $< $@

$(MIXED_CODE_MIF): $(MIXED_BIN) ../asm/supervisor/utility/bin_to_mem.py
	$(PYTHON) ../asm/supervisor/utility/bin_to_mem.py $< $@

$(MIXED_EXT_MIF): ../asm/supervisor/utility/mixed/gen_mixed.py
	mkdir -p $(MIXED_EXT_DIR)
	$(PYTHON) ../asm/supervisor/utility/mixed/gen_mixed.py --output-dir $(MIXED_EXT_DIR)

mixed: $(MIXED_CODE_MIF) $(MIXED_EXT_MIF)
	$(MAKE) run ARGS="+BSE_MIF=$(MIXED_CODE_MIF) +EXT_MIF=$(MIXED_EXT_MIF) +CYCLES=$(MIXED_CYCLES) +WAIT_DONE +CHECK_MIXED"

$(CRYPTO_OBJ): crypto.S ../asm/supervisor/kernel/include/regdef.h
	mkdir -p $(CRYPTO_DIR)
	$(CROSS_CC) -nostdinc -nostdlib -fno-builtin -mabi=ilp32s $(AS_INCLUDE) -c -o $@ $<

$(CRYPTO_ELF): $(CRYPTO_OBJ)
	$(CROSS_LD) -Ttext 0x1c000000 -e _start -o $@ $<

$(CRYPTO_BIN): $(CRYPTO_ELF)
	$(CROSS_OBJCOPY) -j .text -O binary $< $@

$(CRYPTO_CODE_MIF): $(CRYPTO_BIN) ../asm/supervisor/utility/bin_to_mem.py
	$(PYTHON) ../asm/supervisor/utility/bin_to_mem.py $< $@

$(CRYPTO_GEN): ../asm/supervisor/utility/crypto/gen_cryptonight.c
	mkdir -p $(CRYPTO_DIR)
	$(HOSTCC) -std=c11 -O2 -Wall -Wextra -Werror $< -o $@

$(CRYPTO_EXPECTED_BIN): $(CRYPTO_GEN)
	$(CRYPTO_GEN) $@

$(CRYPTO_REF_MIF): $(CRYPTO_EXPECTED_BIN) ../asm/supervisor/utility/bin_to_mem.py
	$(PYTHON) ../asm/supervisor/utility/bin_to_mem.py $< $@

crypto: $(CRYPTO_CODE_MIF) $(CRYPTO_REF_MIF)
	$(MAKE) run ARGS="+BSE_MIF=$(CRYPTO_CODE_MIF) +BSE_REF_MIF=$(CRYPTO_REF_MIF) +BSE_REF_START=80000 +CYCLES=$(CRYPTO_CYCLES) +WAIT_DONE +CHECK_CRYPTO"

supervisor-build:
	$(MAKE) -C $(SUPERVISOR_KERNEL_DIR) CACHE_MODE=auto all

$(SUPERVISOR_STREAM_MIF): $(SUPERVISOR_KERNEL_BIN) ../asm/supervisor/utility/stream/gen_stream.py
	mkdir -p $(SUPERVISOR_STREAM_DIR)
	$(PYTHON) ../asm/supervisor/utility/stream/gen_stream.py \
		--kernel-bin $(SUPERVISOR_KERNEL_BIN) --output-dir $(SUPERVISOR_STREAM_DIR)

supervisor-stream: supervisor-build $(SUPERVISOR_STREAM_MIF) $(SUP_EXE)
	$(MAKE) supervisor-run ARGS="+BSE_MIF=$(SUPERVISOR_STREAM_MIF) +UART_SCRIPT=$(SUPERVISOR_STREAM_UART) +CYCLES=$(SUPERVISOR_STREAM_CYCLES) +CHECK_STREAM"

supervisor-matrix: supervisor-build $(MATRIX_EXT_MIF) $(SUP_EXE)
	$(MAKE) supervisor-run ARGS="+BSE_MIF=$(SUPERVISOR_KERNEL_MIF) +EXT_MIF=$(MATRIX_EXT_MIF) +UART_SCRIPT=$(SUPERVISOR_MATRIX_UART) +CYCLES=$(SUPERVISOR_MATRIX_CYCLES) +CHECK_MATRIX"

supervisor-mixed: supervisor-build $(MIXED_EXT_MIF) $(SUP_EXE)
	$(MAKE) supervisor-run ARGS="+BSE_MIF=$(SUPERVISOR_KERNEL_MIF) +EXT_MIF=$(MIXED_EXT_MIF) +UART_SCRIPT=$(SUPERVISOR_MIXED_UART) +CYCLES=$(SUPERVISOR_MIXED_CYCLES) +CHECK_MIXED"

supervisor-crypto: supervisor-build $(CRYPTO_REF_MIF) $(SUP_EXE)
	$(MAKE) supervisor-run ARGS="+BSE_MIF=$(SUPERVISOR_KERNEL_MIF) +BSE_REF_MIF=$(CRYPTO_REF_MIF) +BSE_REF_START=80000 +UART_SCRIPT=$(SUPERVISOR_CRYPTO_UART) +CYCLES=$(SUPERVISOR_CRYPTO_CYCLES) +CHECK_CRYPTO"

supervisor-all: supervisor-stream supervisor-mixed supervisor-matrix supervisor-crypto

konata-stream: supervisor-build $(SUPERVISOR_STREAM_MIF) $(SUP_EXE)
	mkdir -p $(KONATA_DIR)
	$(SUP_EXE) +BSE_MIF=$(SUPERVISOR_STREAM_MIF) \
		+UART_SCRIPT=$(SUPERVISOR_STREAM_UART) \
		+CYCLES=$(SUPERVISOR_STREAM_CYCLES) +CHECK_STREAM \
		+KONATA_TRACE=$(KONATA_DIR)/stream.rtl.konata $(KONATA_ARGS)
	$(GZIP) -f $(KONATA_DIR)/stream.rtl.konata

konata-mixed: supervisor-build $(MIXED_EXT_MIF) $(SUP_EXE)
	mkdir -p $(KONATA_DIR)
	$(SUP_EXE) +BSE_MIF=$(SUPERVISOR_KERNEL_MIF) \
		+EXT_MIF=$(MIXED_EXT_MIF) +UART_SCRIPT=$(SUPERVISOR_MIXED_UART) \
		+CYCLES=$(SUPERVISOR_MIXED_CYCLES) +CHECK_MIXED \
		+KONATA_TRACE=$(KONATA_DIR)/mixed.rtl.konata $(KONATA_ARGS)
	$(GZIP) -f $(KONATA_DIR)/mixed.rtl.konata

konata-matrix: supervisor-build $(MATRIX_EXT_MIF) $(SUP_EXE)
	mkdir -p $(KONATA_DIR)
	$(SUP_EXE) +BSE_MIF=$(SUPERVISOR_KERNEL_MIF) \
		+EXT_MIF=$(MATRIX_EXT_MIF) +UART_SCRIPT=$(SUPERVISOR_MATRIX_UART) \
		+CYCLES=$(SUPERVISOR_MATRIX_CYCLES) +CHECK_MATRIX \
		+KONATA_TRACE=$(KONATA_DIR)/matrix.rtl.konata $(KONATA_ARGS)
	$(GZIP) -f $(KONATA_DIR)/matrix.rtl.konata

konata-crypto: supervisor-build $(CRYPTO_REF_MIF) $(SUP_EXE)
	mkdir -p $(KONATA_DIR)
	$(SUP_EXE) +BSE_MIF=$(SUPERVISOR_KERNEL_MIF) \
		+BSE_REF_MIF=$(CRYPTO_REF_MIF) +BSE_REF_START=80000 \
		+UART_SCRIPT=$(SUPERVISOR_CRYPTO_UART) \
		+CYCLES=$(SUPERVISOR_CRYPTO_CYCLES) +CHECK_CRYPTO \
		+KONATA_TRACE=$(KONATA_DIR)/crypto.rtl.konata $(KONATA_ARGS)
	$(GZIP) -f $(KONATA_DIR)/crypto.rtl.konata

konata-all: konata-stream konata-mixed konata-matrix konata-crypto

uart: $(URT_EXE)
	$(URT_EXE)

rbq: $(RBQ_EXE)
	$(RBQ_EXE)

clean:
	rm -rf $(BUILD_DIR)
