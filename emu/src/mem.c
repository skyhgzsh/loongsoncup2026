// mem.c -- memory access: Mem.mem is the SRAM, UART at 0x1f000000
#include "mem.h"
#include <assert.h>
#include <stdio.h>

static uint32_t sext(uint32_t val, int bits) {
  uint32_t m = 1u << (bits - 1); return (val ^ m) - m;
}
static inline size_t off(uint32_t addr) { return (size_t)(addr - SRAM_BASE); }
static int in_sram(uint32_t addr) {
  return addr >= SRAM_BASE && addr + 3 < SRAM_BASE + BIN_SZ;
}
static int in_uart(uint32_t addr) {
  return addr >= UART_BASE && addr < UART_BASE + UART_SIZE;
}

// -- SRAM raw read (aligned 4B) -------------------------------
static uint32_t sram_read32(const Mem *m, uint32_t addr) {
  size_t o = off(addr);
  return m->mem[o] | ((uint32_t)m->mem[o+1]<<8) |
         ((uint32_t)m->mem[o+2]<<16) | ((uint32_t)m->mem[o+3]<<24);
}

// -- mem_load: pure read, optional sign-extension, no side fx -
uint32_t mem_load(const Mem *m, uint32_t addr, uint32_t len, int sign) {
  assert(in_sram(addr) || in_uart(addr));
  if (in_uart(addr)) {
    uint32_t reg = addr - UART_BASE;
    if (reg == 0x0)
      return (m->uart_index < m->uart_len) ? m->uart_in[m->uart_index] : 0;
    if (reg == 0x5) {
      uint32_t st = 0;
      if (m->uart_index < m->uart_len) st |= 0x01;
      if (m->tx_on) st |= 0x20;
      return st;
    }
    return 0;
  }
  size_t o = off(addr);
  uint32_t val = 0;
  switch (len) {
    case 1: val = m->mem[o]; break;
    case 2: val = m->mem[o] | ((uint32_t)m->mem[o+1] << 8); break;
    default: val = sram_read32(m, addr); break;
  }
  if (sign && len < 4) val = sext(val, (int)(len * 8));
  return val;
}

// -- mem_read: trigger read side effects, no return value ------
void mem_read(Mem *m, uint32_t addr, uint32_t len) {
  (void)len;
  assert(in_sram(addr) || in_uart(addr));
  if (!in_uart(addr)) return;
  uint32_t reg = addr - UART_BASE;
  if (reg == 0x0) { if (m->uart_index < m->uart_len) m->uart_index++; }
}

// -- mem_exec: instruction fetch, 4B from SRAM ---------------
uint32_t mem_exec(const Mem *m, uint32_t addr) {
  assert(in_sram(addr));
  return sram_read32(m, addr);
}

// -- mem_write: instruction write, may trigger UART TX ---------
void mem_write(Mem *m, Perf *p, Check *chk, uint32_t addr, uint32_t len,
               uint32_t data) {
  assert(in_sram(addr) || in_uart(addr));
  if (in_uart(addr)) {
    uint32_t reg = addr - UART_BASE;
    if (reg == 0x0) {
      uint8_t ch = data & 0xFF;
      if (ch == 0x06) p->perf_en = 1;
      if (ch == 0x07) chk->stage = FINISH;
      if (m->tx_on) printf("[UART] %c", ch);
      return;
    }
    if (reg == 0x3) { m->tx_on = data & 1; return; }
    return;
  }
  size_t o = off(addr);
  uint32_t mask = (len == 4) ? 0xFFFFFFFFu : ((1u << (len * 8)) - 1);
  uint32_t cur = sram_read32(m, addr);
  cur = (cur & ~mask) | (data & mask);
  m->mem[o] = cur & 0xFF;          m->mem[o+1] = (cur>>8) & 0xFF;
  m->mem[o+2] = (cur>>16) & 0xFF;  m->mem[o+3] = (cur>>24) & 0xFF;
}
