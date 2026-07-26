# Top-level Makefile — delegates to asm/

.PHONY: all run run-user run-supervisor clean

all run run-user:
	$(MAKE) -C asm $@

run-supervisor:
	$(MAKE) -C asm $@

clean:
	$(MAKE) -C asm $@
