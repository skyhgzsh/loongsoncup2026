CC       ?= gcc
CFLAGS   ?= -std=c11 -O2 -Wall -Wextra
TARGET   := la32r-emu

SRCDIR   := src
INCDIR   := inc
BUILDDIR := build

SRCS := $(wildcard $(SRCDIR)/*.c)
OBJS := $(patsubst $(SRCDIR)/%.c, $(BUILDDIR)/%.o, $(SRCS))

.PHONY: all run clean

all: $(BUILDDIR)/$(TARGET)

$(BUILDDIR)/$(TARGET): $(OBJS) | $(BUILDDIR)
	$(CC) $(CFLAGS) -o $@ $^

$(BUILDDIR)/%.o: $(SRCDIR)/%.c | $(BUILDDIR)
	$(CC) $(CFLAGS) -I$(INCDIR) -c -o $@ $<

$(BUILDDIR):
	mkdir -p $@

run: $(BUILDDIR)/$(TARGET)
	./$(BUILDDIR)/$(TARGET) tests/fib.test

clean:
	rm -rf $(BUILDDIR)
