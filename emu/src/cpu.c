// cpu.c -- CPU state and instruction execution
#include "cpu.h"
#include "mem.h"
#include <stdio.h>

static uint32_t sext(uint32_t val, int bits) {
  uint32_t m = 1u << (bits - 1);
  return (val ^ m) - m;
}

Step cpu_step(const Core *core, const Mem *mem) {
  Step s = {0};
  uint32_t insn = mem_exec(mem, core->PC);
  uint32_t op = (insn >> 26) & 0x3F;
  uint32_t sb = (insn >> 22) & 0x0F;
  uint32_t rj = (insn >> 5) & 0x1F;
  uint32_t rd = (insn >> 0) & 0x1F;
  uint32_t rk = (insn >> 10) & 0x1F;
  uint32_t v_rj = core->gr[rj], v_rd = core->gr[rd], v_rk = core->gr[rk];
  int32_t si12 = sext((insn >> 10) & 0xFFF, 12);
  uint32_t ui12 = (insn >> 10) & 0xFFF;
  uint32_t ui5 = (insn >> 10) & 0x1F;
  uint32_t hi20 = (insn >> 5) & 0xFFFFF;
  int32_t offs16 = sext((insn >> 10) & 0xFFFF, 16) << 2;
  uint32_t offs26_lo = (insn >> 10) & 0xFFFF;
  uint32_t offs26_hi = (insn >> 0) & 0x3FF;
  int32_t offs26 = sext((offs26_hi << 16) | offs26_lo, 26) << 2;

  s.commit.cntr = core->cntr;
  s.commit.PC = core->PC;
  s.commit.inst = insn;
  s.commit.NPC = core->PC + 4;
  s.commit.strb = 0;

  switch (op) {
  case 0x00:
    switch (sb) {
    case 0x0: {
      uint32_t f7 = (insn >> 15) & 0x7F, r = 0;
      switch (f7) {
      case 0x00:
        if (rk == 0x1B) {
          s.commit.rd = rd;
          s.commit.data = 0;
          s.cls.is_alu = 1;
          return s;
        }
        return s;
      case 0x20:
        r = v_rj + v_rk;
        s.cls.is_alu = 1;
        break;
      case 0x22:
        r = v_rj - v_rk;
        s.cls.is_alu = 1;
        break;
      case 0x24:
        r = ((int32_t)v_rj < (int32_t)v_rk) ? 1 : 0;
        s.cls.is_alu = 1;
        break;
      case 0x25:
        r = (v_rj < v_rk) ? 1 : 0;
        s.cls.is_alu = 1;
        break;
      case 0x28:
        r = ~(v_rj | v_rk);
        s.cls.is_alu = 1;
        break;
      case 0x29:
        r = v_rj & v_rk;
        s.cls.is_alu = 1;
        break;
      case 0x2A:
        r = v_rj | v_rk;
        s.cls.is_alu = 1;
        break;
      case 0x2B:
        r = v_rj ^ v_rk;
        s.cls.is_alu = 1;
        break;
      case 0x2E:
        r = v_rj << (v_rk & 0x1F);
        s.cls.is_alu = 1;
        break;
      case 0x2F:
        r = v_rj >> (v_rk & 0x1F);
        s.cls.is_alu = 1;
        break;
      case 0x30:
        r = (int32_t)v_rj >> (v_rk & 0x1F);
        s.cls.is_alu = 1;
        break;
      case 0x38:
        r = (int32_t)v_rj * (int32_t)v_rk;
        s.cls.is_mul = 1;
        break;
      case 0x39:
        r = (uint32_t)(((int64_t)(int32_t)v_rj * (int64_t)(int32_t)v_rk) >> 32);
        s.cls.is_mul = 1;
        break;
      case 0x3A:
        r = (uint32_t)(((uint64_t)v_rj * (uint64_t)v_rk) >> 32);
        s.cls.is_mul = 1;
        break;
      case 0x40:
        r = v_rk ? (int32_t)v_rj / (int32_t)v_rk : 0;
        s.cls.is_alu = 1;
        break;
      case 0x41:
        r = v_rk ? (int32_t)v_rj % (int32_t)v_rk : 0;
        s.cls.is_alu = 1;
        break;
      case 0x42:
        r = v_rk ? v_rj / v_rk : 0;
        s.cls.is_alu = 1;
        break;
      case 0x43:
        r = v_rk ? v_rj % v_rk : 0;
        s.cls.is_alu = 1;
        break;
      default:
        return s;
      }
      s.commit.rd = rd;
      s.commit.data = r;
      break;
    }
    case 0x1: {
      uint32_t f7 = (insn >> 15) & 0x7F, r = 0;
      if (f7 == 0x01)
        r = v_rj << ui5;
      else if (f7 == 0x09)
        r = v_rj >> ui5;
      else if (f7 == 0x11)
        r = (int32_t)v_rj >> ui5;
      s.commit.rd = rd;
      s.commit.data = r;
      s.cls.is_alu = 1;
      break;
    }
    case 0x8:
      s.commit.rd = rd;
      s.commit.data = ((int32_t)v_rj < si12) ? 1 : 0;
      s.cls.is_alu = 1;
      break;
    case 0x9:
      s.commit.rd = rd;
      s.commit.data = (v_rj < (uint32_t)si12) ? 1 : 0;
      s.cls.is_alu = 1;
      break;
    case 0xA:
      s.commit.rd = rd;
      s.commit.data = v_rj + si12;
      s.cls.is_alu = 1;
      break;
    case 0xD:
      s.commit.rd = rd;
      s.commit.data = v_rj & ui12;
      s.cls.is_alu = 1;
      break;
    case 0xE:
      s.commit.rd = rd;
      s.commit.data = v_rj | ui12;
      s.cls.is_alu = 1;
      break;
    case 0xF:
      s.commit.rd = rd;
      s.commit.data = v_rj ^ ui12;
      s.cls.is_alu = 1;
      break;
    }
    break;
  case 0x05:
    s.commit.rd = rd;
    s.commit.data = hi20 << 12;
    s.cls.is_alu = 1;
    break;
  case 0x07:
    s.commit.rd = rd;
    s.commit.data = core->PC + (hi20 << 12);
    s.cls.is_alu = 1;
    break;
  case 0x0A: {
    uint32_t addr = v_rj + si12;
    s.commit.addr = addr;
    switch (sb) {
    case 0x0:
      s.commit.strb = 1;
      s.commit.sign = 1;
      s.commit.data = mem_load(mem, addr, 1, 0);
      s.commit.rd = rd;
      s.cls.is_load = 1;
      break;
    case 0x1:
      s.commit.strb = 2;
      s.commit.sign = 1;
      s.commit.data = mem_load(mem, addr, 2, 0);
      s.commit.rd = rd;
      s.cls.is_load = 1;
      break;
    case 0x2:
      s.commit.strb = 4;
      s.commit.sign = 0;
      s.commit.data = mem_load(mem, addr, 4, 0);
      s.commit.rd = rd;
      s.cls.is_load = 1;
      break;
    case 0x4:
      s.commit.strb = 1;
      s.commit.sign = 0;
      s.commit.wen = 1;
      s.commit.data = v_rd;
      s.cls.is_store = 1;
      break;
    case 0x5:
      s.commit.strb = 2;
      s.commit.sign = 0;
      s.commit.wen = 1;
      s.commit.data = v_rd;
      s.cls.is_store = 1;
      break;
    case 0x6:
      s.commit.strb = 4;
      s.commit.sign = 0;
      s.commit.wen = 1;
      s.commit.data = v_rd;
      s.cls.is_store = 1;
      break;
    case 0x8:
      s.commit.strb = 1;
      s.commit.sign = 0;
      s.commit.data = mem_load(mem, addr, 1, 0);
      s.commit.rd = rd;
      s.cls.is_load = 1;
      break;
    case 0x9:
      s.commit.strb = 2;
      s.commit.sign = 0;
      s.commit.data = mem_load(mem, addr, 2, 0);
      s.commit.rd = rd;
      s.cls.is_load = 1;
      break;
    }
    break;
  }
  case 0x13:
    s.commit.rd = rd;
    s.commit.data = core->PC + 4;
    s.commit.NPC = v_rj + offs16;
    s.cls.is_bj = 1;
    break;
  case 0x14:
    s.commit.data = core->PC + 4;
    s.commit.NPC = core->PC + offs26;
    s.cls.is_bj = 1;
    break;
  case 0x15:
    s.commit.rd = 1;
    s.commit.data = core->PC + 4;
    s.commit.NPC = core->PC + offs26;
    s.cls.is_bj = 1;
    break;
  case 0x16:
    s.commit.data = core->PC + 4;
    if (v_rj == v_rd)
      s.commit.NPC = core->PC + offs16;
    s.cls.is_bj = 1;
    break;
  case 0x17:
    s.commit.data = core->PC + 4;
    if (v_rj != v_rd)
      s.commit.NPC = core->PC + offs16;
    s.cls.is_bj = 1;
    break;
  case 0x18:
    s.commit.data = core->PC + 4;
    if ((int32_t)v_rj < (int32_t)v_rd)
      s.commit.NPC = core->PC + offs16;
    s.cls.is_bj = 1;
    break;
  case 0x19:
    s.commit.data = core->PC + 4;
    if ((int32_t)v_rj >= (int32_t)v_rd)
      s.commit.NPC = core->PC + offs16;
    s.cls.is_bj = 1;
    break;
  case 0x1A:
    s.commit.data = core->PC + 4;
    if (v_rj < v_rd)
      s.commit.NPC = core->PC + offs16;
    s.cls.is_bj = 1;
    break;
  case 0x1B:
    s.commit.data = core->PC + 4;
    if (v_rj >= v_rd)
      s.commit.NPC = core->PC + offs16;
    s.cls.is_bj = 1;
    break;
  }
  return s;
}

void cpu_apply(Core *core, Mem *mem, Perf *perf, Check *check, const Step *s) {
  core->cntr++;
  core->PC = s->commit.NPC;
  if (s->commit.rd)
    core->gr[s->commit.rd] = s->commit.data;
  core->gr[0] = 0;

  if (s->commit.wen)
    mem_write(mem, perf, check, s->commit.addr, s->commit.strb, s->commit.data);
  else if (s->commit.addr)
    mem_read(mem, s->commit.addr, s->commit.strb);
}

void cpu_perf(Perf *perf, const Class *cls) {
  if (perf->perf_en) {
    perf->perf++;
    if (cls->is_alu)
      perf->perf_alu++;
    if (cls->is_mul)
      perf->perf_mul++;
    if (cls->is_bj)
      perf->perf_bj++;
    if (cls->is_load)
      perf->perf_load++;
    if (cls->is_store)
      perf->perf_store++;
  }
}

static void write_commit(FILE *trace, const Commit *commit) {
  if (!trace)
    return;
  fprintf(trace, "%u %08x %08x %08x %08x %u %u %u %08x %u\n",
          commit->cntr, commit->PC, commit->inst, commit->NPC,
          commit->addr, commit->strb, commit->wen, commit->sign,
          commit->data, commit->rd);
}

// Recover the architectural source registers from the original 32-bit
// instruction.  This is only metadata for Konata dependency arrows; execution
// itself already happened in cpu_step().
static void source_regs(uint32_t insn, uint8_t *src1, uint8_t *src2,
                        uint8_t *src1_valid, uint8_t *src2_valid) {
  uint32_t op = (insn >> 26) & 0x3F;
  uint32_t sb = (insn >> 22) & 0x0F;
  uint8_t rj = (uint8_t)((insn >> 5) & 0x1F);
  uint8_t rd = (uint8_t)(insn & 0x1F);
  uint8_t rk = (uint8_t)((insn >> 10) & 0x1F);

  *src1 = 0;
  *src2 = 0;
  *src1_valid = 0;
  *src2_valid = 0;

  switch (op) {
  case 0x00:
    switch (sb) {
    case 0x00:
      // CPUCFG uses rk=27 as a fixed discriminator and reads only rj.
      *src1 = rj;
      *src1_valid = 1;
      if (((insn >> 15) & 0x7F) != 0x00 || rk != 0x1B) {
        *src2 = rk;
        *src2_valid = 1;
      }
      break;
    case 0x01:
    case 0x08:
    case 0x09:
    case 0x0A:
    case 0x0D:
    case 0x0E:
    case 0x0F:
      *src1 = rj;
      *src1_valid = 1;
      break;
    default:
      break;
    }
    break;
  case 0x0A:
    *src1 = rj;
    *src1_valid = 1;
    if (sb == 0x04 || sb == 0x05 || sb == 0x06) {
      *src2 = rd;
      *src2_valid = 1;
    }
    break;
  case 0x13:
    *src1 = rj;
    *src1_valid = 1;
    break;
  case 0x16:
  case 0x17:
  case 0x18:
  case 0x19:
  case 0x1A:
  case 0x1B:
    *src1 = rj;
    *src2 = rd;
    *src1_valid = 1;
    *src2_valid = 1;
    break;
  default:
    break;
  }
}

static const char *konata_stage(const Step *step) {
  if (step->cls.is_load || step->cls.is_store)
    return "LSU_X";
  if (step->cls.is_mul)
    return "MUL_X";
  if (step->cls.is_bj)
    return "BJU_X";
  if (step->cls.is_alu)
    return "ALU_X";
  return "OTHER_X";
}

void konata_trace_init(KonataTrace *trace, FILE *file, uint32_t start_cntr,
                       uint32_t count) {
  *trace = (KonataTrace){0};
  trace->file = file;
  trace->start_cntr = start_cntr;
  trace->count = count;
  if (file) {
    fprintf(file, "Kanata\t0004\n");
    fprintf(file, "C=\t0\n");
  }
}

static void konata_trace_write_step(KonataTrace *trace, const Step *step) {
  if (!trace || !trace->file)
    return;
  if (step->commit.cntr < trace->start_cntr ||
      (trace->count != 0 &&
       step->commit.cntr - trace->start_cntr >= trace->count))
    return;

  uint32_t id = trace->next_id++;
  uint8_t src1, src2, src1_valid, src2_valid;
  source_regs(step->commit.inst, &src1, &src2, &src1_valid, &src2_valid);

  fprintf(trace->file, "I\t%u\t%u\t0\n", id, step->commit.cntr);
  fprintf(trace->file,
          "L\t%u\t0\tPC=%08x inst=%08x NPC=%08x rd=%u data=%08x addr=%08x len=%u wen=%u\n",
          id, step->commit.PC, step->commit.inst, step->commit.NPC,
          step->commit.rd, step->commit.data, step->commit.addr,
          step->commit.strb, step->commit.wen);
  fprintf(trace->file,
          "L\t%u\t1\tmodel=functional-step; RTL pipeline stages are unavailable\n",
          id);
  fprintf(trace->file, "S\t%u\t0\tF\n", id);

  if (src1_valid && src1 != 0 && trace->producer_valid[src1])
    fprintf(trace->file, "W\t%u\t%u\t0\n", id, trace->producer[src1]);
  if (src2_valid && src2 != 0 && trace->producer_valid[src2] &&
      (!src1_valid || src1 != src2))
    fprintf(trace->file, "W\t%u\t%u\t0\n", id, trace->producer[src2]);

  fprintf(trace->file, "C\t1\n");
  fprintf(trace->file, "S\t%u\t0\t%s\n", id, konata_stage(step));
  fprintf(trace->file, "C\t1\n");
  fprintf(trace->file, "E\t%u\t0\t%s\n", id, konata_stage(step));
  fprintf(trace->file, "R\t%u\t%u\t0\n", id, id);

  // r0 instructions are still traced and retire normally. They simply cannot
  // become a producer for a later register dependency.
  if (step->commit.rd != 0) {
    trace->producer_valid[step->commit.rd] = 1;
    trace->producer[step->commit.rd] = id;
  }
}

void main_loop(Core *core, Mem *mem, Perf *perf, Check *check,
               FILE *commit_trace, KonataTrace *konata_trace) {
  while (check->stage == RUN) {
    Step s = cpu_step(core, mem);
    write_commit(commit_trace, &s.commit);
    konata_trace_write_step(konata_trace, &s);
    cpu_perf(perf, &s.cls);
    cpu_apply(core, mem, perf, check, &s);
    if (check->stage == RUN && core->cntr >= check->max_cycles)
      check->stage = TIMEOUT;
  }
}

void check_mem(const Mem *mem, const Check *check) {
  if (!check->check_len) {
    printf("[check] no check data\n");
    return;
  }
  size_t off = (size_t)(check->check_addr - SRAM_BASE);
  for (size_t i = 0; i < check->check_len; i++) {
    if (mem->mem[off + i] != check->check_buf[i]) {
      printf("[check] MISMATCH at 0x%08X\n", check->check_addr + (uint32_t)i);
      return;
    }
  }
  printf("[check] PASSED\n");
}
