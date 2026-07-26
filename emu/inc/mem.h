// mem.h -- memory and UART interface
#ifndef EMU_MEM_H
#define EMU_MEM_H
#include "cpu.h"

#define SRAM_BASE 0x1c000000u
#define UART_BASE 0x1f000000u
#define UART_SIZE 0x100000

// -- load: pure read, optional sign-extension, no side effects
uint32_t mem_load(const Mem *m, uint32_t addr, uint32_t strb, int sign);

// -- read: trigger read side effects (UART RX), no return value
void mem_read(Mem *m, uint32_t addr, uint32_t strb);

// -- exec: instruction fetch, 4B from SRAM ---------------
uint32_t mem_exec(const Mem *m, uint32_t addr);

// -- write: instruction write, may trigger UART TX + side effects
void mem_write(Mem *m, Perf *p, Check *chk, uint32_t addr, uint32_t strb,
               uint32_t data);
#endif
