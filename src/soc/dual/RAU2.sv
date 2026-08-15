`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue rename unit.
//
// Two instructions rename in program order per accepted cycle.  Port 0's
// destination is visible to port 1's source reads in the same cycle.  The
// RAT is register based (4 reads, 2 writes).
//
// Rollback: every RAT overwrite pushes (ard, old_prd) onto a 16-deep undo
// FIFO.  A BJU rename records a checkpoint (undo watermark + FLT head).
// On flush, the checkpoint is restored by popping two undo entries per
// cycle: each pop writes RAT[ard] back to old_prd and re-inserts the
// just-freed physical register at the FLT head.  Legitimate writeback
// pushes at the FLT tail are untouched.  Two checkpoints cover two
// in-flight branches.
module RAU2 (
    input logic clk,
    input logic rst,

    input  logic     IFU_RRU2_valid0,
    input  IFU_RFU_t IFU_RRU2_data0,
    input  logic     IFU_RRU2_valid1,
    input  IFU_RFU_t IFU_RRU2_data1,
    output logic     RRU2_IFU_ready,

    output logic     RAU_RFU_valid0,
    output RAU_RFU_t RAU_RFU_data0,
    output logic     RAU_RFU_valid1,
    output RAU_RFU_t RAU_RFU_data1,
    input  logic     RFU_RAU_ready,

    input  logic     WBU_RAU_valid,
    input  pgr_t     WBU_RAU_old,

    input  logic     flush_req,       // a BJU flushed (taken)
    input  logic     branch_retired,  // a BJU resolved without a flush
    output logic     flush_busy
`ifdef SIMU
    , output pgr_t   RAT_probe [32]
`endif
);

    inst_op_dec_t op0;
    inst_op_dec_t op1;
    agr_t rs1_0, rs2_0, rd_0;
    agr_t rs1_1, rs2_1, rd_1;

    // RAT registers.
    pgr_t RAT [32];

    // Undo FIFO of overwritten RAT entries.
    logic [4:0] undo_ard [16];
    pgr_t       undo_prd [16];
    logic [4:0] undo_wp;

    // Two-deep ordered list of in-flight branch checkpoints: [0] is the
    // oldest.  In-order issue resolves the oldest first, so a flush always
    // restores slot 0 and squashes everything (all younger branches die
    // with it); a not-taken retire discards slot 0 and shifts slot 1 down.
    logic       cp_valid [2];
    logic [4:0] cp_wp [2];
    logic [FLT_W-1:0] cp_head [2];
    logic       bju_inflight2;

    // Free list.
    pgr_t FLT_q [FLT_CNT];
    logic [FLT_W-1:0] flt_head;
    logic [FLT_W-1:0] flt_tail;
    logic       flt_may_full;

    logic flt_empty;
    logic flt_full;

    pgr_t prs1_0_v, prs2_0_v, prs1_1_v, prs2_1_v;
    pgr_t prd_0_v, prd_1_v, old_wd_0, old_wd_1;
    logic accept0, accept1;
    logic flt_need2;

    // Restore state machine.
    logic       restore_active;
    logic [4:0] restore_wp;      // watermark target
    logic [FLT_W-1:0] restore_head;    // FLT head target
    logic [1:0] pop_nxt;

    // Comb decode of the two newest undo entries for the restore.
    logic [4:0] undo_ard_a;
    pgr_t       undo_prd_a;
    logic [4:0] undo_ard_b;
    pgr_t       undo_prd_b;
    pgr_t       free_a;
    pgr_t       free_b;

    always_comb begin
        undo_ard_a = undo_ard[undo_wp - 1];
        undo_prd_a = undo_prd[undo_wp - 1];
        undo_ard_b = undo_ard[undo_wp - 2];
        undo_prd_b = undo_prd[undo_wp - 2];
        free_a = RAT[undo_ard_a];
        free_b = (undo_ard_b == undo_ard_a) ? undo_prd_a : RAT[undo_ard_b];
    end

    function automatic logic [FLT_W-1:0] flt_incr(input logic [FLT_W-1:0] v);
        flt_incr = (v == FLT_CNT[FLT_W-1:0] - 1) ? '0 : v + 1'b1;
    endfunction

    function automatic logic [FLT_W-1:0] flt_decr(input logic [FLT_W-1:0] v);
        flt_decr = (v == '0) ? FLT_CNT[FLT_W-1:0] - 1 : v - 1'b1;
    endfunction

    always_comb begin
        op0 = inst_op_decode(IFU_RRU2_data0.inst, IFU_RRU2_data0.PC);
        op1 = inst_op_decode(IFU_RRU2_data1.inst, IFU_RRU2_data1.PC);
        rs1_0 = IFU_RRU2_data0.rs1;
        rs2_0 = IFU_RRU2_data0.rs2;
        rd_0  = IFU_RRU2_data0.rd;
        rs1_1 = IFU_RRU2_data1.rs1;
        rs2_1 = IFU_RRU2_data1.rs2;
        rd_1  = IFU_RRU2_data1.rd;

        prs1_0_v = RAT[rs1_0];
        prs2_0_v = RAT[rs2_0];
        prs1_1_v = RAT[rs1_1];
        prs2_1_v = RAT[rs2_1];

        prd_0_v  = |rd_0 ? FLT_q[flt_head] : '0;
        prd_1_v  = |rd_1 ? FLT_q[(|rd_0 ? flt_incr(flt_head) : flt_head)] : '0;
        old_wd_0 = RAT[rd_0];
        old_wd_1 = (|rd_0 && rd_1 == rd_0) ? prd_0_v : RAT[rd_1];

        // Same-cycle propagation into port 1's sources.
        if (|rd_0 && rs1_1 == rd_0) prs1_1_v = prd_0_v;
        if (|rd_0 && rs2_1 == rd_0) prs2_1_v = prd_0_v;

        flt_empty = (flt_head == flt_tail) && !flt_may_full;
        flt_full  = (flt_head == flt_tail) && flt_may_full;
        flt_need2 = |rd_0 && |rd_1;

        accept0 = IFU_RRU2_valid0 && !flush_req && !restore_active &&
                  !bju_inflight2 &&
                  !flt_empty && RFU_RAU_ready;
        accept1 = accept0 && IFU_RRU2_valid1 && RFU_RAU_ready &&
                  (!flt_need2 || !flt_full);
        RRU2_IFU_ready = accept0;
    end

    always_comb begin
        RAU_RFU_valid0 = accept0;
        RAU_RFU_valid1 = accept1;

        RAU_RFU_data0 = '0;
        RAU_RFU_data0.prs1      = prs1_0_v;
        RAU_RFU_data0.src1_type = op0.src1_type;
        RAU_RFU_data0.prs2      = prs2_0_v;
        RAU_RFU_data0.src2_type = op0.src2_type;
        RAU_RFU_data0.ard       = rd_0;
        RAU_RFU_data0.prd       = prd_0_v;
        RAU_RFU_data0.old_wd    = old_wd_0;
        RAU_RFU_data0.Fu        = op0.Fu;
        RAU_RFU_data0.OpSub     = op0.OpSub;
        RAU_RFU_data0.imm       = op0.imm;
        RAU_RFU_data0.PC        = IFU_RRU2_data0.PC;
        RAU_RFU_data0.imm_zero  = !(|op0.imm);
`ifdef SIMU
        RAU_RFU_data0.Commit    = IFU_RRU2_data0.Commit;
`endif

        RAU_RFU_data1 = '0;
        RAU_RFU_data1.prs1      = prs1_1_v;
        RAU_RFU_data1.src1_type = op1.src1_type;
        RAU_RFU_data1.prs2      = prs2_1_v;
        RAU_RFU_data1.src2_type = op1.src2_type;
        RAU_RFU_data1.ard       = rd_1;
        RAU_RFU_data1.prd       = prd_1_v;
        RAU_RFU_data1.old_wd    = old_wd_1;
        RAU_RFU_data1.Fu        = op1.Fu;
        RAU_RFU_data1.OpSub     = op1.OpSub;
        RAU_RFU_data1.imm       = op1.imm;
        RAU_RFU_data1.PC        = IFU_RRU2_data1.PC;
        RAU_RFU_data1.imm_zero  = !(|op1.imm);
`ifdef SIMU
        RAU_RFU_data1.Commit    = IFU_RRU2_data1.Commit;
`endif
    end

    always_comb begin
        if (restore_active) begin
            if (undo_wp - restore_wp >= 2) pop_nxt = 2'd2;
            else if (undo_wp > restore_wp)    pop_nxt = 2'd1;
            else                               pop_nxt = 2'd0;
        end
        else begin
            pop_nxt = 2'd0;
        end
        flush_busy = restore_active;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < 32; i++) RAT[i] <= pgr_t'(i);
            for (int i = 0; i < 16; i++) begin
                undo_ard[i] <= '0;
                undo_prd[i] <= '0;
            end
            undo_wp <= '0;
            cp_valid[0] <= 1'b0;
            cp_valid[1] <= 1'b0;
            bju_inflight2 <= 1'b0;
            for (int i = 0; i < FLT_CNT; i++) FLT_q[i] <= pgr_t'(ARCH_GPR_CNT + i);
            flt_head <= '0;
            flt_tail <= '0;
            flt_may_full <= 1'b1;   // FLT starts full (16 free registers)
            restore_active <= 1'b0;
            restore_wp <= '0;
            restore_head <= '0;
        end
        else begin
            //------------------ restore (rollback) -------------------
            if (restore_active) begin
                if (pop_nxt >= 2'd1) begin
                    undo_wp <= undo_wp - 1;
                    RAT[undo_ard_a] <= undo_prd_a;
                    FLT_q[flt_decr(flt_head)] <= free_a;
                    flt_head <= flt_decr(flt_head);
                end
                if (pop_nxt == 2'd2) begin
                    undo_wp <= undo_wp - 2;
                    RAT[undo_ard_b] <= undo_prd_b;
                    FLT_q[flt_decr(flt_decr(flt_head))] <= free_b;
                    flt_head <= flt_decr(flt_decr(flt_head));
                end
                if (pop_nxt == 0) restore_active <= 1'b0;
            end
            else if (flush_req && cp_valid[0]) begin
                restore_active <= 1'b1;
                restore_wp     <= cp_wp[0];
                restore_head   <= cp_head[0];
                cp_valid[0]    <= 1'b0;
                cp_valid[1]    <= 1'b0;
                bju_inflight2  <= 1'b0;
            end
            else if (branch_retired) begin
                // Not taken: discard the oldest checkpoint; slot 1 (if any)
                // becomes the new oldest.  Its undo entries stand.
                cp_valid[0]    <= cp_valid[1];
                cp_wp[0]       <= cp_wp[1];
                cp_head[0]     <= cp_head[1];
                cp_valid[1]    <= 1'b0;
                bju_inflight2  <= cp_valid[1];
            end

            //---------------------- rename ---------------------------
            if (accept0) begin
                if (|rd_0) begin
                    undo_ard[undo_wp] <= rd_0;
                    undo_prd[undo_wp] <= old_wd_0;
                    undo_wp <= undo_wp + 1;
                    RAT[rd_0] <= prd_0_v;
                end
                if (op0.Fu == FuBju) begin
                    if (!cp_valid[0]) begin
                        cp_valid[0] <= 1'b1;
                        cp_wp[0]    <= undo_wp + (|rd_0 ? 1 : 0);
                        cp_head[0]  <= flt_head;
                    end
                    else begin
                        cp_valid[1] <= 1'b1;
                        cp_wp[1]    <= undo_wp + (|rd_0 ? 1 : 0);
                        cp_head[1]  <= flt_head;
                    end
                    bju_inflight2 <= cp_valid[0] ? 1'b1 : cp_valid[1];
                end
                if (accept1 && |rd_1) begin
                    undo_ard[undo_wp + (|rd_0 ? 1 : 0)] <= rd_1;
                    undo_prd[undo_wp + (|rd_0 ? 1 : 0)] <= old_wd_1;
                    undo_wp <= undo_wp + (|rd_0 ? 2 : 1);
                    RAT[rd_1] <= prd_1_v;
                end
                if (|rd_0) flt_head <= flt_incr(flt_head);
                if (accept1 && |rd_1) flt_head <= flt_incr(flt_incr(flt_head));
                flt_may_full <= flt_may_full && !(|rd_0 || (accept1 && |rd_1));
            end

            //--------------------- writeback -------------------------
            if (WBU_RAU_valid && WBU_RAU_old != 0) begin
                FLT_q[flt_tail] <= WBU_RAU_old;
                flt_tail <= flt_incr(flt_tail);
                flt_may_full <= 1'b1;
            end
        end
    end

`ifdef SIMU
    genvar pi;
    generate
        for (pi = 0; pi < 32; pi++) begin : rat_probe_gen
            assign RAT_probe[pi] = RAT[pi];
        end
    endgenerate
`endif

endmodule
