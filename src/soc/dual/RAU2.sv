`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue rename unit.
//
// Two instructions rename in program order per accepted cycle.  Port 0's
// destination is visible to port 1's source reads in the same cycle.
// The RAT is register based (4 reads, 2 writes).
//
// Rollback: the comb-through BPU2 queue accepts a pair only when its slot 0
// is empty, so from the moment a branch is renamed no younger instruction
// can rename until that branch issues.  The only younger rename a taken
// branch ever has to undo is therefore its own port-1 partner, captured in
// a single-entry undo register at branch rename time.  On a taken branch
// that entry restores RAT[ard], returns the physical register to the free
// list and tells RFU2 to un-flip the destination's readiness toggle.
module RAU2 (
    input logic clk,
    input logic rst,

    input  logic     IFU_RRU2_valid0,
    input  IFU_RFU_t IFU_RRU2_data0,
    input  logic     IFU_RRU2_valid1,
    input  IFU_RFU_t IFU_RRU2_data1,
    output logic     RRU2_IFU_ready,
    output logic     RRU2_IFU_ready1,

    output logic     RAU_RFU_valid0,
    output RAU_RFU_t RAU_RFU_data0,
    output logic     RAU_RFU_valid1,
    output RAU_RFU_t RAU_RFU_data1,
    input  logic     RFU_RAU_ready0,
    input  logic     RFU_RAU_ready1,

    input  logic     q0_branch,       // a branch occupies BPU2 slot 0

    input  logic     WBU_RAU_valid,
    input  pgr_t     WBU_RAU_old,

    input  logic     flush_req,       // a BJU flushed (taken)
    input  logic     branch_retired,  // a BJU resolved without a flush
    output logic     flush_busy,

    output logic     RAU_restore_valid,
    output pgr_t     RAU_restore_prd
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

    // Free list.
    pgr_t FLT_q [FLT_CNT];
    logic [FLT_W-1:0] flt_head;
    logic [FLT_W-1:0] flt_tail;
    logic [FLT_W:0]   flt_free;

    // Single-entry undo for the youngest rename behind the in-flight
    // branch (always the branch's own port-1 partner, see header).
    logic bju_undo_valid;
    agr_t bju_undo_ard;
    pgr_t bju_undo_prd;
    pgr_t bju_undo_old;

    pgr_t prs1_0_v, prs2_0_v, prs1_1_v, prs2_1_v;
    pgr_t prd_0_v, prd_1_v, old_wd_0, old_wd_1;
    logic accept0, accept1;
    logic need2;
    logic push_restore;
    logic push_wb;

    logic signed [FLT_W+1:0] flt_delta;

    function automatic logic [FLT_W-1:0] flt_incr(input logic [FLT_W-1:0] v);
        flt_incr = (v == FLT_CNT[FLT_W-1:0] - 1) ? '0 : v + 1'b1;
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
        // Port 1 writes the same architectural register as port 0: its old
        // mapping is port 0's fresh allocation, so the two destinations get
        // distinct physical registers and both writebacks stay well-formed.
        old_wd_1 = (|rd_0 && rd_1 == rd_0) ? prd_0_v : RAT[rd_1];

        // Same-cycle propagation into port 1's sources.
        if (|rd_0 && rs1_1 == rd_0) prs1_1_v = prd_0_v;
        if (|rd_0 && rs2_1 == rd_0) prs2_1_v = prd_0_v;

        need2   = |rd_0 && |rd_1;

        accept0 = IFU_RRU2_valid0 && !flush_req && !bju_undo_valid &&
                  (flt_free >= 1) && RFU_RAU_ready0;
        accept1 = accept0 && IFU_RRU2_valid1 && RFU_RAU_ready1 &&
                  (!need2 || flt_free >= 2);
        RRU2_IFU_ready  = accept0;
        RRU2_IFU_ready1 = accept1;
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
        RAU_restore_valid = flush_req && bju_undo_valid;
        RAU_restore_prd   = bju_undo_prd;
        flush_busy        = RAU_restore_valid;

        push_restore = flush_req && bju_undo_valid;
        push_wb      = WBU_RAU_valid && WBU_RAU_old != 0;

        flt_delta = 0;
        if (push_restore) flt_delta = flt_delta + 1;
        if (accept0) begin
            if (|rd_0)              flt_delta = flt_delta - 1;
            if (accept1 && |rd_1)   flt_delta = flt_delta - 1;
        end
        if (push_wb) flt_delta = flt_delta + 1;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < 32; i++) RAT[i] <= pgr_t'(i);
            for (int i = 0; i < FLT_CNT; i++) FLT_q[i] <= pgr_t'(ARCH_GPR_CNT + i);
            flt_head <= '0;
            flt_tail <= '0;
            flt_free <= FLT_CNT[FLT_W:0];
            bju_undo_valid <= 1'b0;
            bju_undo_ard   <= '0;
            bju_undo_prd   <= '0;
            bju_undo_old   <= '0;
        end
        else begin
            //------------------ rollback (taken branch) ------------------
            if (flush_req && bju_undo_valid) begin
                RAT[bju_undo_ard] <= bju_undo_old;
                bju_undo_valid <= 1'b0;
            end
            else if (flush_req || branch_retired) begin
                bju_undo_valid <= 1'b0;
            end

            //---------------------- rename ---------------------------
            if (accept0) begin
                if (|rd_0) begin
                    RAT[rd_0] <= prd_0_v;
                end
                if (accept1 && |rd_1) begin
                    RAT[rd_1] <= prd_1_v;
                end
                if (|rd_0 && accept1 && |rd_1) begin
                    flt_head <= flt_incr(flt_incr(flt_head));
                end
                else if (|rd_0 || (accept1 && |rd_1)) begin
                    flt_head <= flt_incr(flt_head);
                end
                if (q0_branch) begin
                    // A younger instruction renamed while a branch occupies
                    // slot 0: it is the branch's rollback target.
                    bju_undo_valid <= |rd_0;
                    bju_undo_ard   <= rd_0;
                    bju_undo_prd   <= prd_0_v;
                    bju_undo_old   <= old_wd_0;
                end
                else if (op0.Fu == FuBju) begin
                    // The branch itself just renamed; its pair partner is
                    // the only younger rename.
                    bju_undo_valid <= accept1 && |rd_1;
                    bju_undo_ard   <= rd_1;
                    bju_undo_prd   <= prd_1_v;
                    bju_undo_old   <= old_wd_1;
                end
            end

            //--------------------- free-list pushes ------------------
            // The restored register and the writeback's old register both
            // enter at the tail so a rollback push can never collide with
            // a same-cycle writeback push.
            if (push_restore) begin
                FLT_q[flt_tail] <= bju_undo_prd;
            end
            if (push_wb) begin
                FLT_q[push_restore ? flt_incr(flt_tail) : flt_tail]
                    <= WBU_RAU_old;
            end
            if (push_restore && push_wb) begin
                flt_tail <= flt_incr(flt_incr(flt_tail));
            end
            else if (push_restore || push_wb) begin
                flt_tail <= flt_incr(flt_tail);
            end

            flt_free <= flt_free + flt_delta;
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
