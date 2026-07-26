// mem.c -- memory access: CPU.mem is the SRAM, UART at 0x1f000000
#include "mem.h"
#include <assert.h>
#include <stdio.h>

// -- helpers --------------------------------------------------
static int ctz(uint32_t x) {
  if (!x)
    return 32;
  int n = 0;
  while (!(x & 1)) {
    n++;
    x >>= 1;
  }
  return n;
}

static int popcount(uint32_t x) {
  int n = 0;
  while (x) {
    n += x & 1;
    x >>= 1;
  }
  return n;
}

static uint32_t sext(uint32_t val, int bits) {
  uint32_t m = 1u << (bits - 1);
  return (val ^ m) - m;
}

static inline size_t off(uint32_t addr) { return (size_t)(addr - SRAM_BASE); }

static int in_sram(uint32_t addr) {
  return addr >= SRAM_BASE && addr + 3 < SRAM_BASE + BIN_SZ;
}

static int in_uart(uint32_t byte_addr) {
  return byte_addr >= UART_BASE && byte_addr < UART_BASE + UART_SIZE;
}

// -- SRAM raw read (aligned 4B) -------------------------------
static uint32_t sram_read32(const CPU *c, uint32_t addr) {
  size_t o = off(addr);
  return c->mem[o] | ((uint32_t)c->mem[o + 1] << 8) |
         ((uint32_t)c->mem[o + 2] << 16) | ((uint32_t)c->mem[o + 3] << 24);
}

// -- mem_load: pure read, optional sign-extension, no side fx -
uint32_t mem_load(const CPU *c, uint32_t addr, uint32_t strb, int sign) {
  uint32_t byte_addr = addr + (uint32_t)ctz(strb);
  assert(in_sram(addr) || in_uart(byte_addr));

  if (in_uart(byte_addr)) {
    uint32_t reg = byte_addr - UART_BASE;
    if (reg == 0x0) // DATA: peek without consume
      return (c->uart_index < c->uart_len) ? c->uart_in[c->uart_index] : 0;
    if (reg == 0x5) { // STAT
      uint32_t st = 0;
      if (c->uart_index < c->uart_len)
        st |= 0x01;
      if (c->tx_on)
        st |= 0x20;
      return st;
    }
    return 0;
  }

  uint32_t val = sram_read32(c, addr);
  int shift = ctz(strb) * 8;
  val >>= shift;
  if (sign) {
    int bits = popcount(strb) * 8;
    val = sext(val, bits);
  }
  return val;
}

// -- mem_read: trigger read side effects, no return value ------
void mem_read(CPU *c, uint32_t addr, uint32_t strb) {
  uint32_t byte_addr = addr + (uint32_t)ctz(strb);
  assert(in_sram(addr) || in_uart(byte_addr));
  if (!in_uart(byte_addr))
    return;

  uint32_t reg = byte_addr - UART_BASE;
  if (reg == 0x0) { // DATA: consume from uart_in
    if (c->uart_index < c->uart_len)
      c->uart_index++;
  }
}

// -- mem_exec: instruction fetch, 4B from SRAM ---------------
uint32_t mem_exec(const CPU *c, uint32_t addr) {
  assert(in_sram(addr));
  return sram_read32(c, addr);
}

// -- mem_write: instruction write, may trigger UART TX ---------
void mem_write(CPU *c, uint32_t addr, uint32_t strb, uint32_t data) {
  uint32_t byte_addr = addr + (uint32_t)ctz(strb);
  assert(in_sram(addr) || in_uart(byte_addr));

  if (in_uart(byte_addr)) {
    uint32_t reg = byte_addr - UART_BASE;
    if (reg == 0x0) { // DATA: output char + control
      uint8_t ch = data & 0xFF;
      if (ch == 0x06)
        c->perf_en = 1; // ACK: start timing
      if (ch == 0x07)
        c->stage = FINISH; // BEL: end simulation
      if (c->tx_on)
        printf("[UART] %c", ch);
      return;
    }
    if (reg == 0x3) { // LCR: update tx_on
      c->tx_on = data & 1;
      return;
    }
    return;
  }

  int shift = ctz(strb) * 8;
  data <<= shift;
  uint32_t mask = 0;
  for (int i = 0; i < 4; i++)
    if (strb & (1u << i))
      mask |= 0xFFu << (i * 8);

  size_t o = off(addr);
  uint32_t cur = sram_read32(c, addr);
  cur = (cur & ~mask) | (data & mask);
  c->mem[o] = cur & 0xFF;
  c->mem[o + 1] = (cur >> 8) & 0xFF;
  c->mem[o + 2] = (cur >> 16) & 0xFF;
  c->mem[o + 3] = (cur >> 24) & 0xFF;
}
