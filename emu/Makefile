CC       ?= gcc
CFLAGS   ?= -std=c11 -O2 -Wall -Wextra
GZIP     ?= gzip
TARGET   := la32r-emu

SRCDIR   := src
INCDIR   := inc
BUILDDIR := build
KONATA_DIR ?= $(BUILDDIR)/konata
KONATA_START ?= 0
KONATA_COUNT ?= 100000
KONATA_TESTS := stream mixed matrix crypto

SRCS := $(wildcard $(SRCDIR)/*.c)
OBJS := $(patsubst $(SRCDIR)/%.c, $(BUILDDIR)/%.o, $(SRCS))

.PHONY: all run konata-all $(addprefix konata-,$(KONATA_TESTS)) clean

all: $(BUILDDIR)/$(TARGET)

$(BUILDDIR)/$(TARGET): $(OBJS) | $(BUILDDIR)
	$(CC) $(CFLAGS) -o $@ $^

$(BUILDDIR)/%.o: $(SRCDIR)/%.c | $(BUILDDIR)
	$(CC) $(CFLAGS) -I$(INCDIR) -c -o $@ $<

$(BUILDDIR):
	mkdir -p $@

run: $(BUILDDIR)/$(TARGET)
	./$(BUILDDIR)/$(TARGET) tests/fib.test

$(addprefix konata-,$(KONATA_TESTS)): konata-%: $(BUILDDIR)/$(TARGET)
	mkdir -p $(KONATA_DIR)
	./$(BUILDDIR)/$(TARGET) tests/$*.test \
		--konata-trace $(KONATA_DIR)/$*.emu.konata \
		--konata-start $(KONATA_START) --konata-count $(KONATA_COUNT)
	$(GZIP) -f $(KONATA_DIR)/$*.emu.konata

konata-all: $(addprefix konata-,$(KONATA_TESTS))

clean:
	rm -rf $(BUILDDIR)
