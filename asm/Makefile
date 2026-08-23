GCCPREFIX?=loongarch32r-linux-gnusf-

override FLAGS += -nostdinc -nostdlib -fno-builtin -mabi=ilp32s -g

CC :=$(GCCPREFIX)gcc
LD      := $(GCCPREFIX)ld
AR      := $(GCCPREFIX)ar
OBJCOPY := $(GCCPREFIX)objcopy
OBJDUMP := $(GCCPREFIX)objdump

SRC   := $(wildcard *.S)
BINS  := $(patsubst %.S, %.bin, $(SRC))

all: $(BINS)

%.bin: %.elf
	$(OBJCOPY) -j .text -O binary $^ $@

%.elf: %.S
	$(CC) $(FLAGS) -Ttext 0x1c100000 -o $@ $^
