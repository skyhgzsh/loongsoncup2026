// mem.h -- memory and UART interface
#ifndef EMU_MEM_H
#define EMU_MEM_H
#include "cpu.h"

#define SRAM_BASE 0x1c000000u
#define UART_BASE 0x1f000000u
#define UART_SIZE 0x100000

// addr is 4B-aligned, strb is byte mask

// -- load: pure read, optional sign-extension, no side effects
uint32_t mem_load(const CPU *c, uint32_t addr, uint32_t strb, int sign);

// -- read: trigger read side effects (UART RX), no return value
void mem_read(CPU *c, uint32_t addr, uint32_t strb);

// -- exec: instruction fetch, 4B from SRAM ---------------
uint32_t mem_exec(const CPU *c, uint32_t addr);

// -- write: instruction write, may trigger UART TX
void mem_write(CPU *c, uint32_t addr, uint32_t strb, uint32_t data);
#endif
