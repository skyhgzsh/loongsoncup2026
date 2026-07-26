// cpu.c -- CPU state and instruction execution
#include "cpu.h"
#include "mem.h"
#include <stdio.h>

CPU cpu;

static uint32_t sext(uint32_t val, int bits) {
  uint32_t m = 1u << (bits - 1);
  return (val ^ m) - m;
}

Commit cpu_commit(const CPU *cpu) {
  Commit c = {0};
  uint32_t insn = mem_exec(cpu, cpu->pc);
  uint32_t op = (insn >> 26) & 0x3F;
  uint32_t sb = (insn >> 22) & 0x0F;
  uint32_t rj = (insn >> 5) & 0x1F;
  uint32_t rd = (insn >> 0) & 0x1F;
  uint32_t rk = (insn >> 10) & 0x1F;
  uint32_t v_rj = cpu->gr[rj], v_rd = cpu->gr[rd], v_rk = cpu->gr[rk];
  int32_t si12 = sext((insn >> 10) & 0xFFF, 12);
  uint32_t ui12 = (insn >> 10) & 0xFFF;
  uint32_t ui5 = (insn >> 10) & 0x1F;
  uint32_t hi20 = (insn >> 5) & 0xFFFFF;
  int32_t offs16 = sext((insn >> 10) & 0xFFFF, 16) << 2;
  uint32_t offs26_lo = (insn >> 10) & 0xFFFF;
  uint32_t offs26_hi = (insn >> 0) & 0x3FF;
  int32_t offs26 = sext((offs26_hi << 16) | offs26_lo, 26) << 2;

  c.cntr = cpu->cntr;
  c.pc = cpu->pc;
  c.inst = insn;
  c.npc = cpu->pc + 4;

  switch (op) {
  case 0x00:
    switch (sb) {
    case 0x0: {
      uint32_t f7 = (insn >> 15) & 0x7F, r = 0;
      switch (f7) {
      case 0x00: // CPUCFG: rk == 0x1B, returns 0
        if (rk == 0x1B) {
          c.rd = rd;
          c.data = 0;
          c.is_alu = 1;
          return c;
        }
        return c;
      case 0x20:
        r = v_rj + v_rk;
        c.is_alu = 1;
        break; // ADD.W
      case 0x22:
        r = v_rj - v_rk;
        c.is_alu = 1;
        break; // SUB.W
      case 0x24:
        r = ((int32_t)v_rj < (int32_t)v_rk) ? 1 : 0;
        c.is_alu = 1;
        break; // SLT
      case 0x25:
        r = (v_rj < v_rk) ? 1 : 0;
        c.is_alu = 1;
        break; // SLTU
      case 0x28:
        r = ~(v_rj | v_rk);
        c.is_alu = 1;
        break; // NOR
      case 0x29:
        r = v_rj & v_rk;
        c.is_alu = 1;
        break; // AND
      case 0x2A:
        r = v_rj | v_rk;
        c.is_alu = 1;
        break; // OR
      case 0x2B:
        r = v_rj ^ v_rk;
        c.is_alu = 1;
        break; // XOR
      case 0x2E:
        r = v_rj << (v_rk & 0x1F);
        c.is_alu = 1;
        break; // SLL.W
      case 0x2F:
        r = v_rj >> (v_rk & 0x1F);
        c.is_alu = 1;
        break; // SRL.W
      case 0x30:
        r = (int32_t)v_rj >> (v_rk & 0x1F);
        c.is_alu = 1;
        break; // SRA.W
      case 0x38:
        r = (int32_t)v_rj * (int32_t)v_rk;
        c.is_mul = 1;
        break; // MUL.W
      case 0x39:
        r = (uint32_t)(((int64_t)(int32_t)v_rj * (int64_t)(int32_t)v_rk) >> 32);
        c.is_mul = 1;
        break; // MULH.W
      case 0x3A:
        r = (uint32_t)(((uint64_t)v_rj * (uint64_t)v_rk) >> 32);
        c.is_mul = 1;
        break; // MULH.WU
      case 0x40:
        r = v_rk ? (int32_t)v_rj / (int32_t)v_rk : 0;
        c.is_alu = 1;
        break; // DIV.W
      case 0x41:
        r = v_rk ? (int32_t)v_rj % (int32_t)v_rk : 0;
        c.is_alu = 1;
        break; // MOD.W
      case 0x42:
        r = v_rk ? v_rj / v_rk : 0;
        c.is_alu = 1;
        break; // DIV.WU
      case 0x43:
        r = v_rk ? v_rj % v_rk : 0;
        c.is_alu = 1;
        break; // MOD.WU
      default:
        return c;
      }
      c.rd = rd;
      c.data = r;
      break;
    }
    case 0x1: { // shift-immediate
      uint32_t f7 = (insn >> 15) & 0x7F, r = 0;
      if (f7 == 0x01)
        r = v_rj << ui5; // SLLI.W
      else if (f7 == 0x09)
        r = v_rj >> ui5; // SRLI.W
      else if (f7 == 0x11)
        r = (int32_t)v_rj >> ui5; // SRAI.W
      c.rd = rd;
      c.data = r;
      c.is_alu = 1;
      break;
    }
    case 0x8:
      c.rd = rd;
      c.data = ((int32_t)v_rj < si12) ? 1 : 0;
      c.is_alu = 1;
      break; // SLTI
    case 0x9:
      c.rd = rd;
      c.data = (v_rj < (uint32_t)si12) ? 1 : 0;
      c.is_alu = 1;
      break; // SLTUI
    case 0xA:
      c.rd = rd;
      c.data = v_rj + si12;
      c.is_alu = 1;
      break; // ADDI.W
    case 0xD:
      c.rd = rd;
      c.data = v_rj & ui12;
      c.is_alu = 1;
      break; // ANDI
    case 0xE:
      c.rd = rd;
      c.data = v_rj | ui12;
      c.is_alu = 1;
      break; // ORI
    case 0xF:
      c.rd = rd;
      c.data = v_rj ^ ui12;
      c.is_alu = 1;
      break; // XORI
    }
    break;

  case 0x05:
    c.rd = rd;
    c.data = hi20 << 12;
    c.is_alu = 1;
    break; // LU12I.W
  case 0x07:
    c.rd = rd;
    c.data = cpu->pc + (hi20 << 12);
    c.is_alu = 1;
    break; // PCADDU12I

  case 0x0A: { // load/store
    uint32_t addr = v_rj + si12;
    c.addr = addr;
    switch (sb) {
    case 0x0:
      c.strb = 0x1;
      c.sign = 1;
      c.data = mem_load(cpu, addr, 0x1, 1);
      c.rd = rd;
      c.is_load = 1;
      break; // LD.B
    case 0x1:
      c.strb = 0x3;
      c.sign = 1;
      c.data = mem_load(cpu, addr, 0x3, 1);
      c.rd = rd;
      c.is_load = 1;
      break; // LD.H
    case 0x2:
      c.strb = 0xF;
      c.data = mem_load(cpu, addr, 0xF, 0);
      c.rd = rd;
      c.is_load = 1;
      break; // LD.W
    case 0x4:
      c.strb = 0x1;
      c.wen = 1;
      c.data = v_rd & 0xFF;
      c.is_store = 1;
      break; // ST.B
    case 0x5:
      c.strb = 0x3;
      c.wen = 1;
      c.data = v_rd & 0xFFFF;
      c.is_store = 1;
      break; // ST.H
    case 0x6:
      c.strb = 0xF;
      c.wen = 1;
      c.data = v_rd;
      c.is_store = 1;
      break; // ST.W
    case 0x8:
      c.strb = 0x1;
      c.data = mem_load(cpu, addr, 0x1, 0);
      c.rd = rd;
      c.is_load = 1;
      break; // LD.BU
    case 0x9:
      c.strb = 0x3;
      c.data = mem_load(cpu, addr, 0x3, 0);
      c.rd = rd;
      c.is_load = 1;
      break; // LD.HU
    }
    break;
  }

  case 0x13:
    c.rd = rd;
    c.data = cpu->pc + 4;
    c.npc = v_rj + offs16;
    c.is_bj = 1;
    break; // JIRL
  case 0x14:
    c.npc = cpu->pc + offs26;
    c.is_bj = 1;
    break; // B
  case 0x15:
    c.rd = 1;
    c.data = cpu->pc + 4;
    c.npc = cpu->pc + offs26;
    c.is_bj = 1;
    break; // BL
  case 0x16:
    if (v_rj == v_rd)
      c.npc = cpu->pc + offs16;
    c.is_bj = 1;
    break; // BEQ
  case 0x17:
    if (v_rj != v_rd)
      c.npc = cpu->pc + offs16;
    c.is_bj = 1;
    break; // BNE
  case 0x18:
    if ((int32_t)v_rj < (int32_t)v_rd)
      c.npc = cpu->pc + offs16;
    c.is_bj = 1;
    break; // BLT
  case 0x19:
    if ((int32_t)v_rj >= (int32_t)v_rd)
      c.npc = cpu->pc + offs16;
    c.is_bj = 1;
    break; // BGE
  case 0x1A:
    if (v_rj < v_rd)
      c.npc = cpu->pc + offs16;
    c.is_bj = 1;
    break; // BLTU
  case 0x1B:
    if (v_rj >= v_rd)
      c.npc = cpu->pc + offs16;
    c.is_bj = 1;
    break; // BGEU
  }

  return c;
}

void cpu_apply(CPU *cpu, const Commit *c) {
  cpu->cntr++;
  cpu->pc = c->npc;
  if (c->rd)
    cpu->gr[c->rd] = c->data;
  cpu->gr[0] = 0;

  if (c->wen)
    mem_write(cpu, c->addr, c->strb, c->data);
  else if (c->addr)
    mem_read(cpu, c->addr, c->strb);

  // performance counters by instruction class
  if (cpu->perf_en) {
    cpu->perf++;
    if (c->is_alu)
      cpu->perf_alu++;
    if (c->is_mul)
      cpu->perf_mul++;
    if (c->is_bj)
      cpu->perf_bj++;
    if (c->is_load)
      cpu->perf_load++;
    if (c->is_store)
      cpu->perf_store++;
  }

  if (cpu->cntr >= cpu->max_cycles)
    cpu->stage = TIMEOUT;
}

void main_loop(CPU *cpu) {
  while (cpu->stage == RUN) {
    Commit c = cpu_commit(cpu);
    cpu_apply(cpu, &c);
  }
}

void check_mem(const CPU *cpu) {
  if (!cpu->check_len) {
    printf("[check] no check data\n");
    return;
  }
  size_t off = (size_t)(cpu->check_addr - SRAM_BASE);
  for (size_t i = 0; i < cpu->check_len; i++) {
    if (cpu->mem[off + i] != cpu->check_buf[i]) {
      printf("[check] MISMATCH at 0x%08X\n", cpu->check_addr + (uint32_t)i);
      return;
    }
  }
  printf("[check] PASSED\n");
}
