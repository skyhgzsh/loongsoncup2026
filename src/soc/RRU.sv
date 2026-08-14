`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module RRU (
    input logic clk,
    input logic rst,

    input  logic     IFU_RRU_valid,
    input  IFU_RFU_t IFU_RRU_data,
    output logic     RRU_IFU_ready,

    output logic     XIU_OUT_valid,
    output XIU_OUT_t XIU_OUT_data,

    input  logic MUL_WBU_valid,
    input  WBU_t MUL_WBU_data,
    output logic WBU_MUL_ready,

    input  logic LSU_WBU_valid,
    input  WBU_t LSU_WBU_data,
    output logic WBU_LSU_ready,

    output logic     XIU_MUL_valid,
    output XIU_MUL_t XIU_MUL_data,
    input  logic     MUL_XIU_ready,

    output logic     XIU_LSU_valid,
    output XIU_LSU_t XIU_LSU_data,
    input  logic     LSU_XIU_ready,

    // Store fast path: a store whose address is resolved at the RFU level
    // may be dispatched straight to the LSU while the BPU issue slot keeps
    // issuing ALU/MUL work, as long as no older load or branch is queued
    // ahead of it.  The LSU still latches a not-yet-ready rs2 via its own
    // writeback bypass.
    output logic     RFU_LSU_valid,
    output RFU_XIU_t RFU_LSU_data,
    input  logic     LSU_RFU_ready,

    output logic     rau_reg_valid,
    output RAU_RFU_t rau_reg_data,
    output logic     rau_skd_valid,
    output RAU_RFU_t rau_skd_data,

    output logic     rfu_reg_valid,
    output RFU_XIU_t rfu_reg_data,
    output logic     rfu_skd_valid,
    output RFU_XIU_t rfu_skd_data,

    output logic     bpu_reg_valid,
    output RFU_XIU_t bpu_reg_data,
    output logic     bpu_skd_valid,
    output RFU_XIU_t bpu_skd_data,

    output logic wbu_reg_valid,
    output WBU_t wbu_reg_data,
    output logic wbu_skd_valid,
    output WBU_t wbu_skd_data,

    output logic xiu_wbu_reg_valid,
    output WBU_t xiu_wbu_reg_data,
    output logic xiu_wbu_skd_valid,
    output WBU_t xiu_wbu_skd_data,

    output logic     ixu_valid,
    output RFU_XIU_t ixu_data,

    output logic ALU_WBU_valid,
    output WBU_t ALU_WBU_data,

    output logic wbu_done_valid,
    output WBU_t wbu_done_data
);

    //==========================================================================
    // states
    //==========================================================================

    typedef enum logic [2:0] {
        INITING,
        WORKING,
        RAU_SKD,
        RAU_REG,
        RFU_SKD,
        RFU_REG,
        BPU_SKD,
        BPU_REG
    } state_t;

    (* max_fanout = 40 *) state_t reg_state;

    logic [PHY_GPR_W-1:0] init_ptr;

    always_ff @(posedge clk) begin : state_ff
        if (rst) begin
            reg_state <= INITING;
            init_ptr  <= 0;
        end
        else begin
            if (reg_state == INITING) init_ptr <= init_ptr + 1'b1;
            unique case (reg_state)
                INITING: if (init_ptr + 1 == PHY_GPR_CNT[PHY_GPR_W-1:0]) reg_state <= WORKING;
                WORKING: if (flush_bcast) reg_state <= RAU_SKD;
                RAU_SKD: reg_state <= RAU_REG;
                RAU_REG: reg_state <= RFU_SKD;
                RFU_SKD: reg_state <= RFU_REG;
                RFU_REG: reg_state <= BPU_SKD;
                BPU_SKD: reg_state <= BPU_REG;
                BPU_REG: reg_state <= WORKING;
            endcase
        end
    end

    //==========================================================================
    // RAU reg
    //==========================================================================

    (* ram_style = "distributed" *)pgr_t RAU_RAT[ARCH_GPR_CNT];
    (* ram_style = "distributed" *)pgr_t RAU_FLT[     FLT_CNT];

    logic [FLT_W-1:0] RAU_FLT_head;
    logic [FLT_W-1:0] RAU_FLT_tail;
    logic             RAU_FLT_may_full;

    RAU_RFU_t res_RAU_RFU;
    logic     res_RAU_RFU_valid;
    logic     res_RFU_RAU_ready;
    logic     res_RAU_RFU_shake;
    RAU_RFU_t reg_RAU_RFU;
    logic     reg_RAU_RFU_valid;
    RAU_RFU_t skd_RAU_RFU;
    logic     skd_RAU_RFU_valid;
    logic     RAU_RFU_out;
    logic     RAU_RFU_in;
    RAU_RFU_t RAU_RFU_nxt;

    logic     RAU_RFU_valid;
    RAU_RFU_t RAU_RFU_data;
    logic     RFU_RAU_ready;

    //==========================================================================
    // RFU reg
    //==========================================================================

    (* ram_style = "distributed" *)data_t RFU_PRF  [PHY_GPR_CNT];
    (* ram_style = "distributed" *)byp_t  RFU_owner[PHY_GPR_CNT];
    (* ram_style = "distributed" *)logic  RFU_state[PHY_GPR_CNT];
    (* ram_style = "distributed" *)logic  WBU_state[PHY_GPR_CNT];

    RFU_XIU_t res_RFU_BPU;
    logic     res_RFU_BPU_valid;
    logic     res_RFU_BPU_shake;
    RFU_XIU_t reg_RFU_BPU;
    logic     reg_RFU_BPU_valid;
    RFU_XIU_t skd_RFU_BPU;
    logic     skd_RFU_BPU_valid;

    logic     RFU_input_ready;
    logic     BPU_RFU_ready;
    logic     RFU_BPU_valid;
    RFU_XIU_t RFU_BPU_data;

    //==========================================================================
    // WBU reg
    //==========================================================================

    WBU_t reg_WBU_RRU;
    logic reg_WBU_RRU_valid;
    WBU_t skd_WBU_RRU;
    logic skd_WBU_RRU_valid;

    //==========================================================================
    // BPU reg
    //==========================================================================

    RFU_XIU_t reg_BPU_IXU;
    logic     reg_BPU_IXU_valid;
    RFU_XIU_t skd_BPU_IXU;
    logic     skd_BPU_IXU_valid;

    //=========================================================================
    // Execute stage (merged from XIU): the BPU reg slot is the issue slot,
    // so the ALU/link result, the WBU output buffer, the MUL/LSU request
    // ports and the flush broadcast are all computed here.  Keeping the
    // whole execute datapath in RRU makes the BPU Fu bypass a local
    // register read instead of an RRU -> XIU -> RRU round trip.
    //=========================================================================

    RFU_XIU_t v;
    data_t    imm_low;

    logic rs1_ready;
    logic rs2_ready;
    logic operands_ready;
    logic issue_operands_ready;
    logic lsu_store;

    logic is_alu;
    logic is_mul;
    logic is_lsu;
    logic is_bju;
    logic fu_ready;
    logic issue;
    logic wbu_new_valid;
    WBU_t wbu_new_data;
    logic xiu_wbu_out;
    logic xiu_wbu_in;
    WBU_t xiu_wbu_nxt;

    logic     flush_q;
    XIU_OUT_t flush_data;
    XIU_OUT_t flush_data_q;
    logic     flush_bcast;

    data_t alu_result;

    waddr_t lsu_addr;

    logic bju_flush;
    PC_t  bju_target;

    logic reg_WBU_valid;
    WBU_t reg_WBU_data;
    logic skd_WBU_valid;
    WBU_t skd_WBU_data;

    //==========================================================================
    // RAU comb
    //==========================================================================


    agr_t ars1;
    agr_t ars2;
    agr_t ard;

    pgr_t         prs1;
    pgr_t         prs2;
    pgr_t         old_wd;
    pgr_t         prd;
    inst_op_dec_t op;

    logic FLT_empty;
    logic FLT_full;

    logic WBU_RRU_shake;

    logic RAT_wen;
    agr_t RAT_waddr;
    pgr_t RAT_wdata;

    logic FLT_wen;
    pgr_t FLT_wdata;

    logic FLT_ren;

    logic WBU_RRU_valid;
    WBU_t WBU_RRU_data;
    logic RRU_WBU_ready;

    always_comb begin : rau_comb
        res_RFU_RAU_ready = !rst && reg_state == WORKING && !flush_bcast && !skd_RAU_RFU_valid;

        op   = inst_op_decode(IFU_RRU_data.inst, IFU_RRU_data.PC);
        ars1 = IFU_RRU_data.rs1;
        ars2 = IFU_RRU_data.rs2;
        ard  = IFU_RRU_data.rd;

        prs1   = RAU_RAT[ars1];
        prs2   = RAU_RAT[ars2];
        prd    = ~|ard ? 0 : RAU_FLT[RAU_FLT_head];
        old_wd = RAU_RAT[ard];

        FLT_empty = (RAU_FLT_head == RAU_FLT_tail) && !RAU_FLT_may_full;
        FLT_full  = (RAU_FLT_head == RAU_FLT_tail) && RAU_FLT_may_full;

        RRU_WBU_ready = !rst && reg_state == WORKING && !flush_bcast && !FLT_full;

        res_RAU_RFU_valid = !rst && reg_state == WORKING && !flush_bcast && IFU_RRU_valid && !FLT_empty;
        RRU_IFU_ready     = !rst && reg_state == WORKING && !flush_bcast && !FLT_empty && res_RFU_RAU_ready;
        res_RAU_RFU_shake = res_RAU_RFU_valid && res_RFU_RAU_ready;

        res_RAU_RFU.prs1      = prs1;
        res_RAU_RFU.src1_type = op.src1_type;

        res_RAU_RFU.prs2      = prs2;
        res_RAU_RFU.src2_type = op.src2_type;

        res_RAU_RFU.ard    = ard;
        res_RAU_RFU.prd    = prd;
        res_RAU_RFU.old_wd = old_wd;

        res_RAU_RFU.Fu    = op.Fu;
        res_RAU_RFU.OpSub = op.OpSub;
        res_RAU_RFU.imm   = op.imm;
        res_RAU_RFU.PC    = IFU_RRU_data.PC;
        res_RAU_RFU.imm_zero = !(|op.imm);
`ifdef SIMU
        res_RAU_RFU.Commit = IFU_RRU_data.Commit;
`endif

        FLT_ren = reg_state == WORKING && res_RAU_RFU_shake && |ard;

        unique case (reg_state)
            INITING: begin
                RAT_wen   = init_ptr < ARCH_GPR_CNT[PHY_GPR_W-1:0];
                RAT_waddr = init_ptr[ARCH_GPR_W-1:0];
                RAT_wdata = init_ptr;

                FLT_wen   = init_ptr >= ARCH_GPR_CNT[PHY_GPR_W-1:0];
                FLT_wdata = init_ptr;
            end
            WORKING: begin
                RAT_wen   = res_RAU_RFU_shake && |ard;
                RAT_waddr = ard;
                RAT_wdata = prd;

                FLT_wen   = WBU_RRU_shake && |WBU_RRU_data.old_wd;
                FLT_wdata = WBU_RRU_data.old_wd;
            end
            RAU_SKD: begin
                RAT_wen   = skd_RAU_RFU_valid && |skd_RAU_RFU.ard;
                RAT_waddr = skd_RAU_RFU.ard;
                RAT_wdata = skd_RAU_RFU.old_wd;

                FLT_wen   = skd_RAU_RFU_valid && |skd_RAU_RFU.prd;
                FLT_wdata = skd_RAU_RFU.prd;
            end
            RAU_REG: begin
                RAT_wen   = reg_RAU_RFU_valid && |reg_RAU_RFU.ard;
                RAT_waddr = reg_RAU_RFU.ard;
                RAT_wdata = reg_RAU_RFU.old_wd;

                FLT_wen   = reg_RAU_RFU_valid && |reg_RAU_RFU.prd;
                FLT_wdata = reg_RAU_RFU.prd;
            end
            RFU_SKD: begin
                RAT_wen   = skd_RFU_BPU_valid && |skd_RFU_BPU.ard;
                RAT_waddr = skd_RFU_BPU.ard;
                RAT_wdata = skd_RFU_BPU.old_wd;

                FLT_wen   = skd_RFU_BPU_valid && |skd_RFU_BPU.prd;
                FLT_wdata = skd_RFU_BPU.prd;
            end
            RFU_REG: begin
                RAT_wen   = reg_RFU_BPU_valid && |reg_RFU_BPU.ard;
                RAT_waddr = reg_RFU_BPU.ard;
                RAT_wdata = reg_RFU_BPU.old_wd;

                FLT_wen   = reg_RFU_BPU_valid && |reg_RFU_BPU.prd;
                FLT_wdata = reg_RFU_BPU.prd;
            end
            BPU_SKD: begin
                RAT_wen   = skd_BPU_IXU_valid && |skd_BPU_IXU.ard;
                RAT_waddr = skd_BPU_IXU.ard;
                RAT_wdata = skd_BPU_IXU.old_wd;

                FLT_wen   = skd_BPU_IXU_valid && |skd_BPU_IXU.prd;
                FLT_wdata = skd_BPU_IXU.prd;
            end
            BPU_REG: begin
                RAT_wen   = reg_BPU_IXU_valid && |reg_BPU_IXU.ard;
                RAT_waddr = reg_BPU_IXU.ard;
                RAT_wdata = reg_BPU_IXU.old_wd;

                FLT_wen   = reg_BPU_IXU_valid && |reg_BPU_IXU.prd;
                FLT_wdata = reg_BPU_IXU.prd;
            end
        endcase
    end

    assign WBU_RRU_shake = WBU_RRU_valid && RRU_WBU_ready;

    //==========================================================================
    // RAU ff
    //==========================================================================

    always_ff @(posedge clk) begin : rau_ff
        if (rst) begin
            RAU_FLT_head     <= 0;
            RAU_FLT_tail     <= 0;
            RAU_FLT_may_full <= 0;
        end
        else begin
            if (RAT_wen) begin
                RAU_RAT[RAT_waddr] <= RAT_wdata;
            end

            if (FLT_wen) begin
                RAU_FLT_tail <= RAU_FLT_tail == FLT_CNT[FLT_W-1:0] - 1 ? 0 : RAU_FLT_tail + 1;

                RAU_FLT[RAU_FLT_tail] <= FLT_wdata;
                RAU_FLT_may_full      <= 1;
            end

            if (FLT_ren) begin
                RAU_FLT_head     <= RAU_FLT_head == FLT_CNT[FLT_W-1:0] - 1 ? 0 : RAU_FLT_head + 1;
                RAU_FLT_may_full <= 0;
            end
        end
    end

    //==========================================================================
    // RAU skd
    //==========================================================================

    always_comb begin : rau_skd_comb
        RAU_RFU_valid = !rst && reg_state == WORKING && !flush_bcast && reg_RAU_RFU_valid;
        RAU_RFU_data  = reg_RAU_RFU;

        RAU_RFU_out = !reg_RAU_RFU_valid || RFU_RAU_ready;
        RAU_RFU_nxt = skd_RAU_RFU_valid ? skd_RAU_RFU : res_RAU_RFU;
        RAU_RFU_in  = skd_RAU_RFU_valid || res_RAU_RFU_valid;
    end

    always_ff @(posedge clk) begin : rau_skd_ff
        if (rst || reg_state == BPU_REG) begin
            reg_RAU_RFU_valid <= 1'b0;
            skd_RAU_RFU_valid <= 1'b0;
        end
        else if (reg_state == WORKING) begin
            if (RAU_RFU_out) begin
                reg_RAU_RFU_valid <= RAU_RFU_in;
                reg_RAU_RFU       <= RAU_RFU_nxt;
            end

            skd_RAU_RFU_valid <= !RAU_RFU_out && RAU_RFU_in;
            skd_RAU_RFU       <= RAU_RFU_nxt;
        end
    end

    //==========================================================================
    // WBU skd
    //==========================================================================

    logic sel_lsu;
    logic sel_mul;
    logic sel_alu;

    logic wbu_in_valid;
    WBU_t wbu_in_data;
    logic wbu_in_ready;
    logic wbu_out;
    logic wbu_in_buf;
    WBU_t wbu_nxt;

    always_comb begin : wbu_comb
        sel_lsu = LSU_WBU_valid;
        sel_mul = MUL_WBU_valid && !LSU_WBU_valid;
        sel_alu = reg_WBU_valid && !LSU_WBU_valid && !MUL_WBU_valid;

        wbu_in_valid = sel_lsu || sel_mul || sel_alu;
        if (sel_lsu) wbu_in_data = LSU_WBU_data;
        else if (sel_mul) wbu_in_data = MUL_WBU_data;
        else wbu_in_data = reg_WBU_data;

        // flush is now the registered XIU_OUT broadcast, so gating here no
        // longer forms a combinational loop.
        // No flush gate here: the merge presentation and the PRF write are
        // already gated by !flush_bcast, and dropping the term breaks the
        // combinational loop through the MUL/LSU ready chains.
        wbu_in_ready = !rst && reg_state == WORKING && !skd_WBU_RRU_valid;

        // Arbitration-ready must not depend on the channel's own valid,
        // otherwise a combinational loop forms with the producer's issue.
        WBU_MUL_ready = wbu_in_ready && !LSU_WBU_valid;
        WBU_LSU_ready = wbu_in_ready;

        WBU_RRU_valid = !rst && reg_state == WORKING && !flush_bcast && reg_WBU_RRU_valid;
        WBU_RRU_data  = reg_WBU_RRU;

        wbu_out    = !reg_WBU_RRU_valid || RRU_WBU_ready;
        wbu_in_buf = skd_WBU_RRU_valid || (wbu_in_valid && wbu_in_ready);
        wbu_nxt    = skd_WBU_RRU_valid ? skd_WBU_RRU : wbu_in_data;
    end

    always_ff @(posedge clk) begin : wbu_ff
        if (rst) begin
            reg_WBU_RRU_valid <= 1'b0;
            skd_WBU_RRU_valid <= 1'b0;
        end
        else if (reg_state == WORKING && !flush_bcast) begin
            if (wbu_out) begin
                reg_WBU_RRU_valid <= wbu_in_buf;
                reg_WBU_RRU       <= wbu_nxt;
            end

            // CE-direct capture: the skid slot only ever receives a fresh
            // writeback, so take it from the three-way selector without the
            // recirculation mux on the datapath.
            skd_WBU_RRU_valid <= !wbu_out && wbu_in_buf;
            if (!wbu_out && wbu_in_valid && wbu_in_ready && !skd_WBU_RRU_valid) begin
                skd_WBU_RRU <= wbu_in_data;
            end
        end
    end

    //==========================================================================
    // RFU comb
    //==========================================================================

    data_t ex_imm_low;
    data_t imm_high;

    logic rs1_valid;
    logic rs2_valid;
    logic rd_ready;

    logic rs1_bypass;
    logic rs2_bypass;
    logic store_fast;
    logic older_ok;

    logic RFU_pwen;
    pgr_t RFU_pwaddr;
    logic RFU_state_wdata;
    byp_t RFU_owner_wdata;

    logic  PRF_wen;
    pgr_t  PRF_waddr;
    data_t PRF_wdata;
    logic  WBU_state_wdata;

    always_comb begin : rfu_comb
        RFU_BPU_valid = !rst && reg_state == WORKING && !flush_bcast && reg_RFU_BPU_valid;

        imm_low  = {{11{RAU_RFU_data.imm[20]}}, RAU_RFU_data.imm};
        imm_high = {RAU_RFU_data.imm[19:0], 12'b0};

        rs1_valid = RAU_RFU_data.prs1 == 0 || RFU_state[RAU_RFU_data.prs1] == WBU_state[RAU_RFU_data.prs1];
        rs2_valid = RAU_RFU_data.prs2 == 0 || RFU_state[RAU_RFU_data.prs2] == WBU_state[RAU_RFU_data.prs2];
        rd_ready  = RAU_RFU_data.prd == 0 || RFU_state[RAU_RFU_data.prd] == WBU_state[RAU_RFU_data.prd];

        RFU_input_ready = !rst && reg_state == WORKING && !flush_bcast && !skd_RFU_BPU_valid;

        rs1_bypass = WBU_RRU_data.prd != 0 && WBU_RRU_valid && WBU_RRU_data.prd == RAU_RFU_data.prs1;
        rs2_bypass = WBU_RRU_data.prd != 0 && WBU_RRU_valid && WBU_RRU_data.prd == RAU_RFU_data.prs2;

        res_RFU_BPU_valid = !rst && reg_state == WORKING && !flush_bcast && RAU_RFU_valid && rd_ready;

        // A store may take the fast path only when no older load (memory
        // order) or branch (a later flush would have to squash it) is queued
        // in the RFU/BPU registers ahead of it.
        older_ok = (!reg_RFU_BPU_valid ||
                    (reg_RFU_BPU.Fu != FuLsu && reg_RFU_BPU.Fu != FuBju)) &&
                   (!skd_RFU_BPU_valid ||
                    (skd_RFU_BPU.Fu != FuLsu && skd_RFU_BPU.Fu != FuBju)) &&
                   (!reg_BPU_IXU_valid ||
                    (reg_BPU_IXU.Fu != FuLsu && reg_BPU_IXU.Fu != FuBju)) &&
                   (!skd_BPU_IXU_valid ||
                    (skd_BPU_IXU.Fu != FuLsu && skd_BPU_IXU.Fu != FuBju));

        res_RFU_BPU.ard    = RAU_RFU_data.ard;
        res_RFU_BPU.prd    = RAU_RFU_data.prd;
        res_RFU_BPU.old_wd = RAU_RFU_data.old_wd;
        res_RFU_BPU.old_Fu = RFU_owner[RAU_RFU_data.prd];
        res_RFU_BPU.Fu     = RAU_RFU_data.Fu;
        res_RFU_BPU.OpSub  = RAU_RFU_data.OpSub;
        res_RFU_BPU.imm    = RAU_RFU_data.imm;
        res_RFU_BPU.PC     = RAU_RFU_data.PC;
`ifdef SIMU
        res_RFU_BPU.Commit = RAU_RFU_data.Commit;
`endif

        unique case (RAU_RFU_data.src1_type)
            S1_Rs1: begin
                res_RFU_BPU.Rs1.prs   = RAU_RFU_data.prs1;
                res_RFU_BPU.Rs1.byp   = rs1_valid || rs1_bypass ? BypRdy : RFU_owner[RAU_RFU_data.prs1];
                res_RFU_BPU.Rs1.rdata = rs1_bypass ? WBU_RRU_data.wdata : RFU_PRF[RAU_RFU_data.prs1];
            end
            S1_PC: begin
                res_RFU_BPU.Rs1.prs   = 0;
                res_RFU_BPU.Rs1.byp   = BypRdy;
                res_RFU_BPU.Rs1.rdata = pc_ext(RAU_RFU_data.PC);
            end
        endcase

        unique0 case (RAU_RFU_data.src2_type)
            S2_Rs2: begin
                res_RFU_BPU.Rs2.prs   = RAU_RFU_data.prs2;
                res_RFU_BPU.Rs2.byp   = rs2_valid || rs2_bypass ? BypRdy : RFU_owner[RAU_RFU_data.prs2];
                res_RFU_BPU.Rs2.rdata = rs2_bypass ? WBU_RRU_data.wdata : RFU_PRF[RAU_RFU_data.prs2];
            end
            S2_ImmL: begin
                res_RFU_BPU.Rs2.prs   = 0;
                res_RFU_BPU.Rs2.byp   = BypRdy;
                res_RFU_BPU.Rs2.rdata = imm_low;
            end
            S2_ImmH: begin
                res_RFU_BPU.Rs2.prs   = 0;
                res_RFU_BPU.Rs2.byp   = BypRdy;
                res_RFU_BPU.Rs2.rdata = imm_high;
            end
            default: begin
                res_RFU_BPU.Rs2.prs   = 0;
                res_RFU_BPU.Rs2.byp   = BypRdy;
                res_RFU_BPU.Rs2.rdata = 0;
            end
        endcase

        // Decided only after the operand select above.  The address is
        // ready exactly when the state/owner check resolves, which is the
        // same condition Rs1.byp == BypRdy; using it directly keeps the
        // RFU_owner[prs1] read off the store-fast valid chain.
        store_fast = res_RFU_BPU_valid &&
            RAU_RFU_data.Fu == FuLsu && RAU_RFU_data.OpSub[2] &&
            RAU_RFU_data.imm_zero &&
            (rs1_valid || rs1_bypass) && older_ok;

        RFU_LSU_valid = store_fast && LSU_RFU_ready;
        RFU_LSU_data  = res_RFU_BPU;

        res_RFU_BPU_shake = res_RFU_BPU_valid &&
            (RFU_input_ready || RFU_LSU_valid);

        unique case (reg_state)
            INITING: begin
                RFU_pwen        = 1;
                RFU_pwaddr      = init_ptr;
                RFU_state_wdata = 0;
                RFU_owner_wdata = BypRdy;

                PRF_wen         = 1;
                PRF_waddr       = init_ptr;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            WORKING: begin
                RFU_pwen        = res_RFU_BPU_shake && |RAU_RFU_data.prd;
                RFU_pwaddr      = RAU_RFU_data.prd;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = (RAU_RFU_data.Fu == FuBju) ? BypAlu : byp_t'(RAU_RFU_data.Fu);

                PRF_wen         = WBU_RRU_shake && |WBU_RRU_data.prd;
                PRF_waddr       = WBU_RRU_data.prd;
                PRF_wdata       = WBU_RRU_data.wdata;
                WBU_state_wdata = ~WBU_state[WBU_RRU_data.prd];
            end
            RAU_SKD: begin
                RFU_pwen        = 0;
                RFU_pwaddr      = 0;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = BypRdy;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            RAU_REG: begin
                RFU_pwen        = 0;
                RFU_pwaddr      = 0;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = BypRdy;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            RFU_SKD: begin
                RFU_pwen        = skd_RFU_BPU_valid && |skd_RFU_BPU.prd;
                RFU_pwaddr      = skd_RFU_BPU.prd;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = skd_RFU_BPU.old_Fu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            RFU_REG: begin
                RFU_pwen        = reg_RFU_BPU_valid && |reg_RFU_BPU.prd;
                RFU_pwaddr      = reg_RFU_BPU.prd;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = reg_RFU_BPU.old_Fu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            BPU_SKD: begin
                RFU_pwen        = skd_BPU_IXU_valid && |skd_BPU_IXU.prd;
                RFU_pwaddr      = skd_BPU_IXU.prd;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = skd_BPU_IXU.old_Fu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            BPU_REG: begin
                RFU_pwen        = reg_BPU_IXU_valid && |reg_BPU_IXU.prd;
                RFU_pwaddr      = reg_BPU_IXU.prd;
                RFU_state_wdata = ~RFU_state[RFU_pwaddr];
                RFU_owner_wdata = reg_BPU_IXU.old_Fu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
        endcase
    end

    //==========================================================================
    // RFU ff
    //==========================================================================

    always_ff @(posedge clk) begin : rfu_ff
        if (RFU_pwen) begin
            RFU_state[RFU_pwaddr] <= RFU_state_wdata;
            RFU_owner[RFU_pwaddr] <= RFU_owner_wdata;
        end

        if (PRF_wen) begin
            RFU_PRF[PRF_waddr]   <= PRF_wdata;
            WBU_state[PRF_waddr] <= WBU_state_wdata;
        end
    end

    //==========================================================================
    // RFU skd
    //==========================================================================

    RFU_XIU_t reg_RFU_BPU_cap;
    RFU_XIU_t skd_RFU_BPU_cap;
    logic     RFU_BPU_out;
    logic     RFU_BPU_in;
    RFU_XIU_t RFU_BPU_nxt;

    function automatic RFU_XIU_t rfu_bypass(input RFU_XIU_t v);
        rfu_bypass           = v;
        rfu_bypass.Rs1.rdata = v.Rs1.byp == BypRdy ? v.Rs1.rdata : WBU_RRU_data.wdata;
        rfu_bypass.Rs1.byp   = WBU_RRU_valid && v.Rs1.prs == WBU_RRU_data.prd ? BypRdy : v.Rs1.byp;
        rfu_bypass.Rs2.rdata = v.Rs2.byp == BypRdy ? v.Rs2.rdata : WBU_RRU_data.wdata;
        rfu_bypass.Rs2.byp   = WBU_RRU_valid && v.Rs2.prs == WBU_RRU_data.prd ? BypRdy : v.Rs2.byp;
    endfunction

    always_comb begin : rfu_skd_comb
        BPU_RFU_ready   = !rst && reg_state == WORKING && !flush_bcast && !skd_BPU_IXU_valid;
        RFU_RAU_ready   = RFU_LSU_valid ||
            (RFU_input_ready && (!RAU_RFU_valid || rd_ready));
        RFU_BPU_data    = reg_RFU_BPU;
        reg_RFU_BPU_cap = rfu_bypass(reg_RFU_BPU);
        skd_RFU_BPU_cap = rfu_bypass(skd_RFU_BPU);

        RFU_BPU_out = !reg_RFU_BPU_valid || BPU_RFU_ready;
        RFU_BPU_nxt = skd_RFU_BPU_valid ? skd_RFU_BPU_cap : res_RFU_BPU;
        RFU_BPU_in  = skd_RFU_BPU_valid ||
            (res_RFU_BPU_valid && !RFU_LSU_valid);
    end

    always_ff @(posedge clk) begin : rfu_skd_ff
        if (rst || reg_state == BPU_REG) begin
            reg_RFU_BPU_valid <= 1'b0;
            skd_RFU_BPU_valid <= 1'b0;
        end
        else if (reg_state == WORKING) begin
            if (RFU_BPU_out) begin
                reg_RFU_BPU_valid <= RFU_BPU_in;
                reg_RFU_BPU       <= RFU_BPU_nxt;
            end
            else begin
                reg_RFU_BPU <= reg_RFU_BPU_cap;
            end

            skd_RFU_BPU_valid <= !RFU_BPU_out && RFU_BPU_in;
            skd_RFU_BPU       <= RFU_BPU_nxt;
        end
    end

    //==========================================================================
    // BPU skd
    //==========================================================================

    RFU_XIU_t res_BPU_IXU;
    logic     res_BPU_IXU_valid;
    RFU_XIU_t reg_BPU_IXU_cap;
    RFU_XIU_t skd_BPU_IXU_cap;
    (* max_fanout = 12 *) logic [31:0] cap_rs1_rdata;
    (* max_fanout = 12 *) logic [31:0] cap_rs2_rdata;
    logic     BPU_IXU_out;
    logic     BPU_IXU_in;
    RFU_XIU_t BPU_IXU_nxt;

    // Fu-only bypass: the only source stored into reg/skd.
    function automatic RFU_XIU_t bpu_fu_bypass(input RFU_XIU_t v);
        bpu_fu_bypass = v;
        unique case (v.Rs1.byp)
            BypAlu: begin
                bpu_fu_bypass.Rs1.rdata = reg_WBU_data.wdata;
                bpu_fu_bypass.Rs1.byp   = reg_WBU_valid && reg_WBU_data.prd == v.Rs1.prs ? BypRdy : v.Rs1.byp;
            end
            BypRdy: begin
                bpu_fu_bypass.Rs1.rdata = v.Rs1.rdata;
            end
            BypMul: begin
                bpu_fu_bypass.Rs1.rdata = MUL_WBU_data.wdata;
                bpu_fu_bypass.Rs1.byp   = MUL_WBU_valid && MUL_WBU_data.prd == v.Rs1.prs ? BypRdy : v.Rs1.byp;
            end
            BypLsu: begin
                bpu_fu_bypass.Rs1.rdata = LSU_WBU_data.wdata;
                bpu_fu_bypass.Rs1.byp   = LSU_WBU_valid && LSU_WBU_data.prd == v.Rs1.prs ? BypRdy : v.Rs1.byp;
            end
        endcase

        unique case (v.Rs2.byp)
            BypAlu: begin
                bpu_fu_bypass.Rs2.rdata = reg_WBU_data.wdata;
                bpu_fu_bypass.Rs2.byp   = reg_WBU_valid && reg_WBU_data.prd == v.Rs2.prs ? BypRdy : v.Rs2.byp;
            end
            BypRdy: begin
                bpu_fu_bypass.Rs2.rdata = v.Rs2.rdata;
            end
            BypMul: begin
                bpu_fu_bypass.Rs2.rdata = MUL_WBU_data.wdata;
                bpu_fu_bypass.Rs2.byp   = MUL_WBU_valid && MUL_WBU_data.prd == v.Rs2.prs ? BypRdy : v.Rs2.byp;
            end
            BypLsu: begin
                bpu_fu_bypass.Rs2.rdata = LSU_WBU_data.wdata;
                bpu_fu_bypass.Rs2.byp   = LSU_WBU_valid && LSU_WBU_data.prd == v.Rs2.prs ? BypRdy : v.Rs2.byp;
            end
        endcase
    endfunction

    always_comb begin : bpu_comb
        res_BPU_IXU       = bpu_fu_bypass(rfu_bypass(RFU_BPU_data));
        res_BPU_IXU_valid = RFU_BPU_valid;

        // flush is the registered XIU_OUT broadcast, so gating here no longer
        // forms a combinational loop.
        reg_BPU_IXU_cap = bpu_fu_bypass(reg_BPU_IXU);
        skd_BPU_IXU_cap = bpu_fu_bypass(skd_BPU_IXU);

        // Split the operand data onto attributed low-fanout nets so the tool
        // replicates the Fu-bypass mux drivers instead of routing one
        // high-fanout tree into every ALU/shifter/AGU/MUL sink.
        cap_rs1_rdata = reg_BPU_IXU_cap.Rs1.rdata;
        cap_rs2_rdata = reg_BPU_IXU_cap.Rs2.rdata;

        v = reg_BPU_IXU_cap;
        v.Rs1.rdata = cap_rs1_rdata;
        v.Rs2.rdata = cap_rs2_rdata;

        // Execute stage (merged from XIU).
        rs1_ready = v.Rs1.byp == BypRdy;
        rs2_ready = v.Rs2.byp == BypRdy;

        operands_ready = rs1_ready && rs2_ready;

        is_alu = v.Fu == FuAlu;
        is_mul = v.Fu == FuMul;
        is_lsu = v.Fu == FuLsu;
        is_bju = v.Fu == FuBju;

        lsu_store            = is_lsu && v.OpSub[2];
        issue_operands_ready = lsu_store ? rs1_ready : operands_ready;

        ex_imm_low = {{11{v.imm[20]}}, v.imm};

        unique case (OpAlu_t'(v.OpSub))
            AluAdd: alu_result = v.Rs1.rdata + v.Rs2.rdata;
            AluSub: alu_result = v.Rs1.rdata - v.Rs2.rdata;
            AluSlt: alu_result = {31'b0, ($signed(v.Rs1.rdata) < $signed(v.Rs2.rdata))};
            AluAnd: alu_result = v.Rs1.rdata & v.Rs2.rdata;
            AluBor: alu_result = v.Rs1.rdata | v.Rs2.rdata;
            AluXor: alu_result = v.Rs1.rdata ^ v.Rs2.rdata;
            AluSll: alu_result = v.Rs1.rdata << v.Rs2.rdata[4:0];
            AluSrl: alu_result = v.Rs1.rdata >> v.Rs2.rdata[4:0];
        endcase

        lsu_addr = v.Rs1.rdata[ADDR_H:0] + ex_imm_low[ADDR_H:0];

        if (is_bju || is_alu) begin
            fu_ready = !skd_WBU_valid;
        end
        else if (is_mul) begin
            fu_ready = MUL_XIU_ready;
        end
        else if (is_lsu) begin
            fu_ready = LSU_XIU_ready;
        end
        else begin
            fu_ready = 1'b0;
        end

        unique0 case (OpBju_t'(v.OpSub))
            BjuLnk: begin
                bju_flush  = 1'b0;
                bju_target = '0;
            end
            BjuJrl: begin
                bju_flush  = 1'b1;
                bju_target = PC_t'(v.Rs1.rdata[22:2]) + PC_t'(v.imm);
            end
            BjuBeq: begin
                bju_flush  = ~|(v.Rs1.rdata ^ v.Rs2.rdata);
                bju_target = PC_t'({v.PC[22:17], 15'b0}) + PC_t'(v.imm);
            end
            default: begin
                bju_flush  = 1'b0;
                bju_target = '0;
            end
        endcase

        flush_data             = '0;
        flush_data.flush_valid = bju_flush;
        flush_data.flush_PC    = bju_target;
`ifdef SIMU
        flush_data.Commit      = '0;
        flush_data.Commit.cntr = v.Commit.cntr + 1'b1;
        flush_data.Commit.PC   = pc_ext(bju_target);
`endif

        flush_bcast = flush_q && flush_data_q.flush_valid;

        issue = !rst && reg_state == WORKING && !flush_bcast &&
            reg_BPU_IXU_valid && issue_operands_ready && fu_ready && !flush_bcast;

        wbu_new_valid       = issue && (is_alu || is_bju);
        wbu_new_data        = '0;
        wbu_new_data.prd    = v.prd;
        wbu_new_data.old_wd = v.old_wd;
        wbu_new_data.wdata  = is_bju ? pc_ext(v.PC) + 32'd4 : alu_result;
`ifdef SIMU
        wbu_new_data.Commit      = v.Commit;
        wbu_new_data.Commit.data = alu_result;
        wbu_new_data.Commit.rd   = v.ard;
`endif

        XIU_MUL_valid       = issue && is_mul;
        XIU_MUL_data        = '0;
        XIU_MUL_data.src1   = v.Rs1.rdata;
        XIU_MUL_data.src2   = v.Rs2.rdata;
        XIU_MUL_data.prd    = v.prd;
        XIU_MUL_data.old_wd = v.old_wd;
`ifdef SIMU
        XIU_MUL_data.Commit    = v.Commit;
        XIU_MUL_data.Commit.rd = v.ard;
`endif

        XIU_LSU_valid       = issue && is_lsu;
        XIU_LSU_data        = '0;
        XIU_LSU_data.op     = OpLsu_t'(v.OpSub);
        XIU_LSU_data.be_n   = v.OpSub[1] ? 4'b0000 : ~(4'b0001 << lsu_addr[1:0]);
        XIU_LSU_data.addr   = lsu_addr;
        XIU_LSU_data.data   = v.Rs2.rdata;
        XIU_LSU_data.Rs2    = v.Rs2;
        XIU_LSU_data.prd    = v.prd;
        XIU_LSU_data.old_wd = v.old_wd;
`ifdef SIMU
        XIU_LSU_data.Commit      = v.Commit;
        XIU_LSU_data.Commit.addr = v.Rs1.rdata + ex_imm_low;
        XIU_LSU_data.Commit.len  = v.OpSub[1] ? 3'd4 : 3'd1;
        XIU_LSU_data.Commit.wen  = v.OpSub[2];
        XIU_LSU_data.Commit.sign = v.OpSub == LsuLdB;
        XIU_LSU_data.Commit.data = v.Rs2.rdata;
        XIU_LSU_data.Commit.rd   = v.ard;
`endif

        xiu_wbu_out = !reg_WBU_valid ||
            (wbu_in_ready && !LSU_WBU_valid && !MUL_WBU_valid);
        xiu_wbu_nxt = skd_WBU_valid ? skd_WBU_data : wbu_new_data;
        xiu_wbu_in  = skd_WBU_valid || wbu_new_valid;

        // Match the former IXU_RRU_ready semantics: the BPU issue slot only
        // advances once the resident op has actually issued (or is empty).
        // Holding the op here lets bpu_fu_bypass() re-resolve its operands
        // every cycle instead of silently dropping an op that cannot issue.
        BPU_IXU_out = !reg_BPU_IXU_valid || issue;
        BPU_IXU_nxt = skd_BPU_IXU_valid ? skd_BPU_IXU_cap : res_BPU_IXU;
        BPU_IXU_in  = skd_BPU_IXU_valid || res_BPU_IXU_valid;
    end

    always_ff @(posedge clk) begin : bpu_ff
        if (rst || reg_state == BPU_REG) begin
            reg_BPU_IXU_valid <= 1'b0;
            skd_BPU_IXU_valid <= 1'b0;
        end
        else if (reg_state == WORKING) begin
            if (BPU_IXU_out) begin
                reg_BPU_IXU_valid <= BPU_IXU_in;
                reg_BPU_IXU       <= BPU_IXU_nxt;
            end
            else begin
                reg_BPU_IXU <= reg_BPU_IXU_cap;
            end

            skd_BPU_IXU_valid <= !BPU_IXU_out && BPU_IXU_in;
            skd_BPU_IXU       <= BPU_IXU_nxt;
        end
    end

    always_ff @(posedge clk) begin : xiu_ff
        if (rst) begin
            reg_WBU_valid <= 1'b0;
            skd_WBU_valid <= 1'b0;
            flush_q       <= 1'b0;
        end
        else begin
            // Two-entry elastic buffer for ALU/link results.  The head is
            // consumed by the WBU merge below; the skid captures a fresh
            // result CE-direct whenever the slot is free, so the late issue
            // signal only gates the one-bit valid flag.
            if (xiu_wbu_out) begin
                reg_WBU_valid <= xiu_wbu_in;
                reg_WBU_data  <= xiu_wbu_nxt;
            end

            skd_WBU_valid <= !xiu_wbu_out && xiu_wbu_in;
            if (!xiu_wbu_out && !skd_WBU_valid) begin
                skd_WBU_data <= wbu_new_data;
            end

            flush_q      <= issue && is_bju;
            flush_data_q <= flush_data;
        end
    end

    assign XIU_OUT_valid = flush_q;
    assign XIU_OUT_data  = flush_data_q;

    // Konata observation ports: raw stage validity/data.
    assign rau_reg_valid = reg_RAU_RFU_valid;
    assign rau_reg_data  = reg_RAU_RFU;
    assign rau_skd_valid = skd_RAU_RFU_valid;
    assign rau_skd_data  = skd_RAU_RFU;

    assign rfu_reg_valid = reg_RFU_BPU_valid;
    assign rfu_reg_data  = reg_RFU_BPU;
    assign rfu_skd_valid = skd_RFU_BPU_valid;
    assign rfu_skd_data  = skd_RFU_BPU;

    assign bpu_reg_valid = reg_BPU_IXU_valid;
    assign bpu_reg_data  = reg_BPU_IXU;
    assign bpu_skd_valid = skd_BPU_IXU_valid;
    assign bpu_skd_data  = skd_BPU_IXU;

    assign wbu_reg_valid = reg_WBU_RRU_valid;
    assign wbu_reg_data  = reg_WBU_RRU;
    assign wbu_skd_valid = skd_WBU_RRU_valid;
    assign wbu_skd_data  = skd_WBU_RRU;

    assign xiu_wbu_reg_valid = reg_WBU_valid;
    assign xiu_wbu_reg_data  = reg_WBU_data;
    assign xiu_wbu_skd_valid = skd_WBU_valid;
    assign xiu_wbu_skd_data  = skd_WBU_data;

    assign ixu_valid = !rst && reg_state == WORKING && !flush_bcast && reg_BPU_IXU_valid;
    assign ixu_data  = v;

    assign ALU_WBU_valid = reg_WBU_valid;
    assign ALU_WBU_data  = reg_WBU_data;


    assign wbu_done_valid = WBU_RRU_shake;
    assign wbu_done_data  = WBU_RRU_data;

endmodule
