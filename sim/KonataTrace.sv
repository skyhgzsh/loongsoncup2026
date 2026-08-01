`timescale 1ns/1ps

`include "CFG.svh"
`include "ISA.svh"

import CFG::*;
import ISA::*;

// Convert the CPU's sampled Commit locations into a Kanata v4 event stream.
// A Commit.cntr identifies an instruction while it is alive. A redirect may
// reuse a counter after flushing the wrong path, so file IDs remain separate.
module KonataTrace (
    input logic clk,
    input logic rst,

    input KonataLane_t lanes [0:KONATA_LANE_COUNT-1],
    input logic        flush_valid,
    input logic [31:0] flush_cntr,

    input logic    retire_valid_bse,
    input Commit_t retire_bse,
    input logic    retire_valid_ext,
    input Commit_t retire_ext,
    input logic    retire_valid_urt,
    input Commit_t retire_urt,
    input logic    retire_valid_wbu,
    input Commit_t retire_wbu
);

    localparam int MAP_SIZE = 128;

    string  trace_path;
    integer trace_fd;
    longint unsigned sample_period;
    longint unsigned sample_cycles;
    longint unsigned trace_cycle;
    int unsigned next_file_id;
    int unsigned written_ops;
    int unsigned cycle_delta;
    logic        cycle_has_output;

    logic         active        [0:MAP_SIZE-1];
    logic [31:0]  active_cntr   [0:MAP_SIZE-1];
    int unsigned  file_id       [0:MAP_SIZE-1];
    KonataStage_t current_stage [0:MAP_SIZE-1];
    Commit_t      latest_commit [0:MAP_SIZE-1];

    logic         seen          [0:MAP_SIZE-1];
    KonataStage_t seen_stage    [0:MAP_SIZE-1];

    function automatic int slot_for(input logic [31:0] cntr);
        slot_for = cntr % MAP_SIZE;
    endfunction

    function automatic logic sampling_now();
        sampling_now = trace_cycle % sample_period < sample_cycles;
    endfunction

    function automatic logic sample_ends_now();
        sample_ends_now = trace_cycle % sample_period == sample_cycles - 1;
    endfunction

    // This deliberately decodes only the LA32R subset implemented by ISA.svh.
    // Unsupported or illegal words remain visible as data instead of being
    // assigned a misleading mnemonic.
    function automatic string reg_name(input logic [4:0] reg_num);
        return $sformatf("r%0d", reg_num);
    endfunction

    function automatic string asm_rr(input string mnemonic,
                                     input logic [4:0] rd,
                                     input logic [4:0] rj,
                                     input logic [4:0] rk);
        return $sformatf("%-7s %-3s, %-3s, %-3s", mnemonic,
                         reg_name(rd), reg_name(rj), reg_name(rk));
    endfunction

    function automatic string asm_ri(input string mnemonic,
                                     input logic [4:0] rd,
                                     input logic [4:0] rj,
                                     input int signed imm);
        return $sformatf("%-7s %-3s, %-3s, %0d", mnemonic,
                         reg_name(rd), reg_name(rj), imm);
    endfunction

    function automatic string asm_mem(input string mnemonic,
                                      input logic [4:0] rd,
                                      input logic [4:0] rj,
                                      input int signed imm);
        return $sformatf("%-7s %-3s, %-3s, %0d", mnemonic,
                         reg_name(rd), reg_name(rj), imm);
    endfunction

    function automatic string asm_branch(input string mnemonic,
                                         input logic [4:0] rj,
                                         input logic [4:0] rd,
                                         input int signed imm);
        return $sformatf("%-7s %-3s, %-3s, %0d", mnemonic,
                         reg_name(rj), reg_name(rd), imm);
    endfunction

    function automatic string disassemble(input data_t inst);
        int signed simm12;
        int signed simm16;
        int signed simm26;
        logic [11:0] uimm12;
        logic [19:0] uimm20;
        logic [4:0]  ui5;
        logic [4:0]  rd;
        logic [4:0]  rj;
        logic [4:0]  rk;
        logic [25:0] offs26;

        rd      = inst[4:0];
        rj      = inst[9:5];
        rk      = inst[14:10];
        simm12  = $signed({{20{inst[21]}}, inst[21:10]});
        simm16  = $signed({{16{inst[25]}}, inst[25:10]}) * 4;
        offs26  = {inst[9:0], inst[25:10]};
        simm26  = $signed({{6{offs26[25]}}, offs26}) * 4;
        uimm12  = inst[21:10];
        uimm20  = inst[24:5];
        ui5     = inst[14:10];

        if (inst == 32'h03400000) begin
            return $sformatf("%-7s", "nop");
        end

        unique0 case (inst) inside
            IPT_CPUCFG:    return $sformatf("%-7s %-3s, %-3s", "cpucfg", reg_name(rd), reg_name(rj));
            IPT_ADDW:      return asm_rr("add.w", rd, rj, rk);
            IPT_SUBW:      return asm_rr("sub.w", rd, rj, rk);
            IPT_SLT:       return asm_rr("slt", rd, rj, rk);
            IPT_AND:       return asm_rr("and", rd, rj, rk);
            IPT_OR:        return asm_rr("or", rd, rj, rk);
            IPT_XOR:       return asm_rr("xor", rd, rj, rk);
            IPT_SLLW:      return asm_rr("sll.w", rd, rj, rk);
            IPT_MULW:      return asm_rr("mul.w", rd, rj, rk);
            IPT_SLLIW:     return asm_ri("slli.w", rd, rj, ui5);
            IPT_SRLIW:     return asm_ri("srli.w", rd, rj, ui5);
            IPT_ADDIW:     return asm_ri("addi.w", rd, rj, simm12);
            IPT_ANDI:      return $sformatf("%-7s %-3s, %-3s, 0x%03x", "andi", reg_name(rd), reg_name(rj), uimm12);
            IPT_ORI:       return $sformatf("%-7s %-3s, %-3s, 0x%03x", "ori", reg_name(rd), reg_name(rj), uimm12);
            IPT_LDB:       return asm_mem("ld.b", rd, rj, simm12);
            IPT_LDW:       return asm_mem("ld.w", rd, rj, simm12);
            IPT_STB:       return asm_mem("st.b", rd, rj, simm12);
            IPT_STW:       return asm_mem("st.w", rd, rj, simm12);
            IPT_LU12I:     return $sformatf("%-7s %-3s, 0x%05x", "lu12i.w", reg_name(rd), uimm20);
            IPT_PCADDU12I: return $sformatf("%-7s %-3s, 0x%05x", "pcaddu12i", reg_name(rd), uimm20);
            IPT_JIRL:      return $sformatf("%-7s %-3s, %-3s, %0d", "jirl", reg_name(rd), reg_name(rj), simm16);
            IPT_B:         return $sformatf("%-7s %0d", "b", simm26);
            IPT_BL:        return $sformatf("%-7s %0d", "bl", simm26);
            IPT_BEQ:       return asm_branch("beq", rj, rd, simm16);
            IPT_BNE:       return asm_branch("bne", rj, rd, simm16);
            default:       return $sformatf("%-7s 0x%08x", ".word", inst);
        endcase
    endfunction

    function automatic string stage_name(input KonataStage_t stage);
        case (stage)
            // U + module identifies ordinary units; only multi-cycle units
            // append a cycle. S/R + source + destination identify buffers.
            KonataIFU:             stage_name = "UF";
            KonataSKD_IFU_ISU:     stage_name = "SFS";
            KonataISU:             stage_name = "US";
            KonataSKD_ISU_BJU:     stage_name = "SSJ";
            KonataBJU:             stage_name = "UJ";
            KonataSKD_BJU_WBU:     stage_name = "SJW";
            KonataREG_BJU_WBU:     stage_name = "RJW";
            KonataSKD_ISU_ALU:     stage_name = "SSA";
            KonataALU:             stage_name = "UA";
            KonataSKD_ALU_WBU:     stage_name = "SAW";
            KonataREG_ALU_WBU:     stage_name = "RAW";
            KonataSKD_ISU_MUL:     stage_name = "SSM";
            KonataMUL0:            stage_name = "UM0";
            KonataMUL1:            stage_name = "UM1";
            KonataMUL2:            stage_name = "UM2";
            KonataSKD_MUL_WBU:     stage_name = "SMW";
            KonataREG_MUL_WBU:     stage_name = "RMW";
            KonataSKD_ISU_LSU:     stage_name = "SSL";
            KonataLSU:             stage_name = "UL";
            KonataBSE:             stage_name = "UB";
            KonataEXT:             stage_name = "UE";
            KonataURT:             stage_name = "UU";
            KonataSKD_LSU_WBU:     stage_name = "SLW";
            KonataREG_LSU_WBU:     stage_name = "RLW";
            KonataWBU:             stage_name = "UW";
            default:               stage_name = "";
        endcase
    endfunction

    task automatic emit_time();
        if (!cycle_has_output) begin
            if (cycle_delta != 0) begin
                $fdisplay(trace_fd, "C\t%0d", cycle_delta);
            end
            cycle_delta      = 0;
            cycle_has_output = 1'b1;
        end
    endtask

    task automatic ensure_op(input Commit_t commit, output int slot);
        slot = slot_for(commit.cntr);
        if (active[slot] && active_cntr[slot] != commit.cntr) begin
            $fatal(1,
                   "Konata live-window collision: cntr %0d conflicts with %0d",
                   commit.cntr, active_cntr[slot]);
        end

        if (!active[slot]) begin
            emit_time();
            active[slot]        = 1'b1;
            active_cntr[slot]   = commit.cntr;
            file_id[slot]       = next_file_id;
            current_stage[slot] = KonataNone;
            next_file_id        = next_file_id + 1;
            written_ops         = written_ops + 1;

            $fdisplay(trace_fd, "I\t%0d\t%0d\t0",
                      file_id[slot], commit.cntr);
            $fdisplay(trace_fd,
                      "L\t%0d\t0\tasm=%s PC=%08x inst=%08x pred_NPC=%08x",
                      file_id[slot], disassemble(commit.inst), commit.PC,
                      commit.inst, commit.NPC);
        end
        latest_commit[slot] = commit;
    endtask

    task automatic observe(input KonataLane_t lane);
        int slot;
        if (!lane.valid) begin
            return;
        end

        ensure_op(lane.Commit, slot);
        if (slot >= 0) begin
            latest_commit[slot] = lane.Commit;
            if (!seen[slot] || lane.stage > seen_stage[slot]) begin
                seen[slot]       = 1'b1;
                seen_stage[slot] = lane.stage;
            end
        end
    endtask

    task automatic update_stages();
        string old_name;
        string new_name;
        for (int slot = 0; slot < MAP_SIZE; slot = slot + 1) begin
            if (active[slot] && seen[slot] &&
                current_stage[slot] != seen_stage[slot]) begin
                emit_time();
                old_name = stage_name(current_stage[slot]);
                new_name = stage_name(seen_stage[slot]);
                if (current_stage[slot] != KonataNone) begin
                    $fdisplay(trace_fd, "E\t%0d\t0\t%s",
                              file_id[slot], old_name);
                end
                $fdisplay(trace_fd, "S\t%0d\t0\t%s",
                          file_id[slot], new_name);
                current_stage[slot] = seen_stage[slot];
            end
        end
    endtask

    task automatic retire_op(input Commit_t commit, input logic through_wbu);
        int slot;
        string name;
        ensure_op(commit, slot);
        if (slot < 0) begin
            return;
        end

        emit_time();
        latest_commit[slot] = commit;
        if (through_wbu && current_stage[slot] != KonataWBU) begin
            if (current_stage[slot] != KonataNone) begin
                name = stage_name(current_stage[slot]);
                $fdisplay(trace_fd, "E\t%0d\t0\t%s", file_id[slot], name);
            end
            $fdisplay(trace_fd, "S\t%0d\t0\tUW", file_id[slot]);
            current_stage[slot] = KonataWBU;
        end
        $fdisplay(trace_fd,
                  "L\t%0d\t1\tNPC=%08x rd=%0d data=%08x addr=%08x len=%0d wen=%0d sign=%0d",
                  file_id[slot], commit.NPC, commit.rd, commit.data,
                  commit.addr, commit.len, commit.wen, commit.sign);
        if (current_stage[slot] != KonataNone) begin
            name = stage_name(current_stage[slot]);
            $fdisplay(trace_fd, "E\t%0d\t0\t%s", file_id[slot], name);
        end
        $fdisplay(trace_fd, "R\t%0d\t%0d\t0", file_id[slot],
                  commit.cntr);
        active[slot]        = 1'b0;
        current_stage[slot] = KonataNone;
    endtask

    task automatic flush_younger(input logic [31:0] first_wrong_cntr);
        string name;
        for (int slot = 0; slot < MAP_SIZE; slot = slot + 1) begin
            if (active[slot] && active_cntr[slot] >= first_wrong_cntr) begin
                emit_time();
                if (current_stage[slot] != KonataNone) begin
                    name = stage_name(current_stage[slot]);
                    $fdisplay(trace_fd, "E\t%0d\t0\t%s",
                              file_id[slot], name);
                end
                $fdisplay(trace_fd, "R\t%0d\t%0d\t1", file_id[slot],
                          active_cntr[slot]);
                active[slot]        = 1'b0;
                current_stage[slot] = KonataNone;
            end
        end
    endtask

    task automatic close_sample();
        string name;
        for (int slot = 0; slot < MAP_SIZE; slot = slot + 1) begin
            if (active[slot]) begin
                emit_time();
                $fdisplay(trace_fd,
                          "L\t%0d\t1\tsample=truncated cycle=%0d",
                          file_id[slot], trace_cycle);
                if (current_stage[slot] != KonataNone) begin
                    name = stage_name(current_stage[slot]);
                    $fdisplay(trace_fd, "E\t%0d\t0\t%s",
                              file_id[slot], name);
                end
                $fdisplay(trace_fd, "R\t%0d\t%0d\t1", file_id[slot],
                          active_cntr[slot]);
                active[slot]        = 1'b0;
                current_stage[slot] = KonataNone;
            end
        end
    endtask

    always @(posedge clk) begin
        if (!rst && trace_fd != 0) begin
            cycle_has_output = 1'b0;
            if (sampling_now()) begin
                for (int slot = 0; slot < MAP_SIZE; slot = slot + 1) begin
                    seen[slot]       = 1'b0;
                    seen_stage[slot] = KonataNone;
                end

                for (int lane = 0; lane < KONATA_LANE_COUNT; lane = lane + 1) begin
                    observe(lanes[lane]);
                end
                update_stages();

                if (retire_valid_wbu) retire_op(retire_wbu, 1'b1);
                if (retire_valid_bse) retire_op(retire_bse, 1'b0);
                if (retire_valid_ext) retire_op(retire_ext, 1'b0);
                if (retire_valid_urt) retire_op(retire_urt, 1'b0);
                if (flush_valid)      flush_younger(flush_cntr);
                if (sample_ends_now()) close_sample();
            end

            cycle_delta = cycle_delta + 1;
            trace_cycle = trace_cycle + 1;
        end
    end

    initial begin
        trace_fd        = 0;
        sample_period   = 200000;
        sample_cycles   = 200;
        trace_cycle     = 0;
        next_file_id    = 0;
        written_ops     = 0;
        cycle_delta     = 0;
        cycle_has_output = 1'b0;

        for (int slot = 0; slot < MAP_SIZE; slot = slot + 1) begin
            active[slot]        = 1'b0;
            active_cntr[slot]   = '0;
            file_id[slot]       = '0;
            current_stage[slot] = KonataNone;
            latest_commit[slot] = '0;
            seen[slot]          = 1'b0;
            seen_stage[slot]    = KonataNone;
        end

        void'($value$plusargs("KONATA_PERIOD=%d", sample_period));
        void'($value$plusargs("KONATA_SAMPLE=%d", sample_cycles));
        if (sample_period == 0 || sample_cycles == 0 ||
            sample_cycles > sample_period) begin
            $fatal(1,
                   "invalid Konata sampling: period=%0d sample=%0d",
                   sample_period, sample_cycles);
        end
        if ($value$plusargs("KONATA_TRACE=%s", trace_path)) begin
            trace_fd = $fopen(trace_path, "w");
            if (trace_fd == 0) begin
                $fatal(1, "cannot open Konata trace %s", trace_path);
            end
            $fdisplay(trace_fd, "Kanata\t0004");
            $fdisplay(trace_fd, "C=\t0");
            $display("[SIM] Konata samples %0d cycles every %0d cycles",
                     sample_cycles, sample_period);
        end
    end

    final begin
        if (trace_fd != 0) begin
            $fclose(trace_fd);
            $display("[SIM] wrote %0d Konata operations to %s",
                     written_ops, trace_path);
        end
    end

endmodule
