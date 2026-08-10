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

    input logic     XIU_OUT_valid,
    input XIU_OUT_t XIU_OUT_data,

    input  logic WBU_RRU_valid,
    input  WBU_t WBU_RRU_data,
    output logic RRU_WBU_ready,

    output logic     RRU_IXU_valid,
    output RFU_XIU_t RRU_IXU_data,
    input  logic     IXU_RRU_ready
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
        RFU_REG
    } state_t;

    state_t                 reg_state;
    logic   [PHY_GPR_W-1:0] init_ptr;

    always_ff @(posedge clk) begin : state_ff
        if (rst) begin
            reg_state <= INITING;
            init_ptr  <= 0;
        end
        else begin
            if (reg_state == INITING) init_ptr <= init_ptr + 1'b1;
            unique0 case (reg_state)
                INITING: if (init_ptr + 1 == PHY_GPR_CNT[PHY_GPR_W-1:0]) reg_state <= WORKING;
                WORKING: if (XIU_OUT_valid && XIU_OUT_data.flush_valid) reg_state <= RAU_SKD;
                RAU_SKD: reg_state <= RAU_REG;
                RAU_REG: reg_state <= RFU_SKD;
                RFU_SKD: reg_state <= RFU_REG;
                RFU_REG: reg_state <= WORKING;
                default: reg_state <= INITING;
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

    logic     RAU_RFU_valid;
    RAU_RFU_t RAU_RFU_data;
    logic     RFU_RAU_ready;

    //==========================================================================
    // RFU reg
    //==========================================================================

    (* ram_style = "distributed" *)data_t RFU_PRF  [PHY_GPR_CNT];
    (* ram_style = "distributed" *)Fu_t   RFU_owner[PHY_GPR_CNT];
    (* ram_style = "distributed" *)logic  RFU_state[PHY_GPR_CNT];
    (* ram_style = "distributed" *)logic  WBU_state[PHY_GPR_CNT];

    RFU_XIU_t res_RFU_IXU;
    logic     res_RFU_IXU_valid;
    logic     res_IXU_RFU_ready;
    logic     res_RFU_IXU_shake;
    RFU_XIU_t reg_RFU_IXU;
    logic     reg_RFU_IXU_valid;
    RFU_XIU_t skd_RFU_IXU;
    logic     skd_RFU_IXU_valid;

    //==========================================================================
    // RAU comb
    //==========================================================================

    logic flush;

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

    always_comb begin : rau_comb
        flush = XIU_OUT_valid && XIU_OUT_data.flush_valid;

        res_RFU_RAU_ready = !rst && reg_state == WORKING && !flush && !skd_RAU_RFU_valid;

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

        res_RAU_RFU_valid = !rst && reg_state == WORKING && !flush && IFU_RRU_valid && !FLT_empty;
        RRU_IFU_ready     = !rst && reg_state == WORKING && !flush && !FLT_empty && res_RFU_RAU_ready;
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
`ifdef SIMU
        res_RAU_RFU.Commit = IFU_RRU_data.Commit;
`endif

        RRU_WBU_ready = !rst && reg_state == WORKING && !flush && !FLT_full;
        WBU_RRU_shake = WBU_RRU_valid && RRU_WBU_ready;

        unique0 case (reg_state)
            INITING: begin
                RAT_wen   = init_ptr < ARCH_GPR_CNT[PHY_GPR_W-1:0];
                RAT_waddr = init_ptr[ARCH_GPR_W-1:0];
                RAT_wdata = init_ptr;

                FLT_wen   = init_ptr >= ARCH_GPR_CNT[PHY_GPR_W-1:0];
                FLT_wdata = init_ptr;

                FLT_ren = 0;
            end
            WORKING: begin
                RAT_wen   = res_RAU_RFU_shake && |ard;
                RAT_waddr = ard;
                RAT_wdata = prd;

                FLT_wen   = WBU_RRU_shake && |WBU_RRU_data.old_wd;
                FLT_wdata = WBU_RRU_data.old_wd;

                FLT_ren = res_RAU_RFU_shake && |ard;
            end
            RAU_SKD: begin
                RAT_wen   = skd_RAU_RFU_valid && |skd_RAU_RFU.ard;
                RAT_waddr = skd_RAU_RFU.ard;
                RAT_wdata = skd_RAU_RFU.old_wd;

                FLT_wen   = skd_RAU_RFU_valid && |skd_RAU_RFU.prd;
                FLT_wdata = skd_RAU_RFU.prd;

                FLT_ren = 0;
            end
            RAU_REG: begin
                RAT_wen   = reg_RAU_RFU_valid && |reg_RAU_RFU.ard;
                RAT_waddr = reg_RAU_RFU.ard;
                RAT_wdata = reg_RAU_RFU.old_wd;

                FLT_wen   = reg_RAU_RFU_valid && |reg_RAU_RFU.prd;
                FLT_wdata = reg_RAU_RFU.prd;

                FLT_ren = 0;
            end
            RFU_SKD: begin
                RAT_wen   = skd_RFU_IXU_valid && |skd_RFU_IXU.ard;
                RAT_waddr = skd_RFU_IXU.ard;
                RAT_wdata = skd_RFU_IXU.old_wd;

                FLT_wen   = skd_RFU_IXU_valid && |skd_RFU_IXU.prd;
                FLT_wdata = skd_RFU_IXU.prd;

                FLT_ren = 0;
            end
            RFU_REG: begin
                RAT_wen   = reg_RFU_IXU_valid && |reg_RFU_IXU.ard;
                RAT_waddr = reg_RFU_IXU.ard;
                RAT_wdata = reg_RFU_IXU.old_wd;

                FLT_wen   = reg_RFU_IXU_valid && |reg_RFU_IXU.prd;
                FLT_wdata = reg_RFU_IXU.prd;

                FLT_ren = 0;
            end
            default: begin
                RAT_wen   = 0;
                RAT_waddr = 0;
                RAT_wdata = 0;

                FLT_wen   = 0;
                FLT_wdata = 0;

                FLT_ren = 0;
            end
        endcase
    end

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
            end

            if (FLT_ren) begin
                RAU_FLT_head <= RAU_FLT_head == FLT_CNT[FLT_W-1:0] - 1 ? 0 : RAU_FLT_head + 1;
            end

            RAU_FLT_may_full <= FLT_ren ? 0 : FLT_wen ? 1 : RAU_FLT_may_full;
        end
    end

    //==========================================================================
    // RAU skd
    //==========================================================================

    always_comb begin : rau_skd_comb
        RAU_RFU_valid = !rst && reg_state == WORKING && !flush && reg_RAU_RFU_valid;
        RAU_RFU_data  = reg_RAU_RFU;
    end

    always_ff @(posedge clk) begin : rau_skd_ff
        if (rst) begin
            reg_RAU_RFU_valid <= 1'b0;
            skd_RAU_RFU_valid <= 1'b0;
        end
        else begin
            if (reg_state == WORKING && !flush) begin
                if (!reg_RAU_RFU_valid || RFU_RAU_ready) begin
                    reg_RAU_RFU_valid <= skd_RAU_RFU_valid ? 1'b1 : res_RAU_RFU_valid;
                    reg_RAU_RFU       <= skd_RAU_RFU_valid ? skd_RAU_RFU : res_RAU_RFU;
                end

                if (reg_RAU_RFU_valid && !skd_RAU_RFU_valid && !RFU_RAU_ready) begin
                    skd_RAU_RFU_valid <= res_RAU_RFU_valid;
                    skd_RAU_RFU       <= res_RAU_RFU;
                end
                else if ((!reg_RAU_RFU_valid || RFU_RAU_ready) && skd_RAU_RFU_valid) begin
                    skd_RAU_RFU_valid <= 1'b0;
                end
            end

            else if (reg_state == RAU_SKD) skd_RAU_RFU_valid <= 1'b0;
            else if (reg_state == RAU_REG) reg_RAU_RFU_valid <= 1'b0;
        end
    end

    //==========================================================================
    // RFU comb
    //==========================================================================

    data_t imm_low;
    data_t imm_high;

    logic rs1_valid;
    logic rs2_valid;
    logic rd_ready;

    logic rs1_bypass;
    logic rs2_bypass;
    logic rd_bypass;

    logic RFU_pwen;
    pgr_t RFU_pwaddr;
    logic RFU_state_wdata;
    Fu_t  RFU_owner_wdata;

    logic  PRF_wen;
    pgr_t  PRF_waddr;
    data_t PRF_wdata;
    logic  WBU_state_wdata;

    always_comb begin : rfu_comb
        res_IXU_RFU_ready = !rst && reg_state == WORKING && !flush && !skd_RFU_IXU_valid;
        RFU_RAU_ready     = res_IXU_RFU_ready;

        imm_low  = {{11{RAU_RFU_data.imm[20]}}, RAU_RFU_data.imm};
        imm_high = {RAU_RFU_data.imm[19:0], 12'b0};

        rs1_valid = RAU_RFU_data.prs1 == 0 || RFU_state[RAU_RFU_data.prs1] == WBU_state[RAU_RFU_data.prs1];
        rs2_valid = RAU_RFU_data.prs2 == 0 || RFU_state[RAU_RFU_data.prs2] == WBU_state[RAU_RFU_data.prs2];
        rd_ready  = RAU_RFU_data.prd == 0 || RFU_state[RAU_RFU_data.prd] == WBU_state[RAU_RFU_data.prd];

        rs1_bypass = WBU_RRU_data.prd != 0 && WBU_RRU_valid && WBU_RRU_data.prd == RAU_RFU_data.prs1;
        rs2_bypass = WBU_RRU_data.prd != 0 && WBU_RRU_valid && WBU_RRU_data.prd == RAU_RFU_data.prs2;
        rd_bypass  = WBU_RRU_data.prd != 0 && WBU_RRU_valid && WBU_RRU_data.prd == RAU_RFU_data.prd;

        res_RFU_IXU_valid = !rst && reg_state == WORKING && !flush && RAU_RFU_valid && (rd_ready || rd_bypass);
        res_RFU_IXU_shake = res_RFU_IXU_valid && res_IXU_RFU_ready;


        res_RFU_IXU.ard    = RAU_RFU_data.ard;
        res_RFU_IXU.prd    = RAU_RFU_data.prd;
        res_RFU_IXU.old_wd = RAU_RFU_data.old_wd;
        res_RFU_IXU.old_Fu = RFU_owner[RAU_RFU_data.prd];
        res_RFU_IXU.Fu     = RAU_RFU_data.Fu;
        res_RFU_IXU.OpSub  = RAU_RFU_data.OpSub;
        res_RFU_IXU.imm    = RAU_RFU_data.imm;
        res_RFU_IXU.PC     = RAU_RFU_data.PC;
`ifdef SIMU
        res_RFU_IXU.Commit = RAU_RFU_data.Commit;
`endif

        unique case (RAU_RFU_data.src1_type)
            S1_Rs1: begin
                res_RFU_IXU.Rs1.prs   = RAU_RFU_data.prs1;
                res_RFU_IXU.Rs1.rsrc  = RFU_owner[RAU_RFU_data.prs1];
                res_RFU_IXU.Rs1.rdata = rs1_bypass ? WBU_RRU_data.wdata : RFU_PRF[RAU_RFU_data.prs1];
                res_RFU_IXU.Rs1.ready = rs1_valid || rs1_bypass;
            end
            S1_PC: begin
                res_RFU_IXU.Rs1.prs   = 0;
                res_RFU_IXU.Rs1.rsrc  = FuAlu;
                res_RFU_IXU.Rs1.rdata = pc_ext(RAU_RFU_data.PC);
                res_RFU_IXU.Rs1.ready = 1;
            end
        endcase

        unique0 case (RAU_RFU_data.src2_type)
            S2_Rs2: begin
                res_RFU_IXU.Rs2.prs   = RAU_RFU_data.prs2;
                res_RFU_IXU.Rs2.rsrc  = RFU_owner[RAU_RFU_data.prs2];
                res_RFU_IXU.Rs2.rdata = rs2_bypass ? WBU_RRU_data.wdata : RFU_PRF[RAU_RFU_data.prs2];
                res_RFU_IXU.Rs2.ready = rs2_valid || rs2_bypass;
            end
            S2_ImmL: begin
                res_RFU_IXU.Rs2.prs   = 0;
                res_RFU_IXU.Rs2.rsrc  = FuAlu;
                res_RFU_IXU.Rs2.rdata = imm_low;
                res_RFU_IXU.Rs2.ready = 1;
            end
            S2_ImmH: begin
                res_RFU_IXU.Rs2.prs   = 0;
                res_RFU_IXU.Rs2.rsrc  = FuAlu;
                res_RFU_IXU.Rs2.rdata = imm_high;
                res_RFU_IXU.Rs2.ready = 1;
            end
            default: begin
                res_RFU_IXU.Rs2.prs   = 0;
                res_RFU_IXU.Rs2.rsrc  = FuAlu;
                res_RFU_IXU.Rs2.rdata = 0;
                res_RFU_IXU.Rs2.ready = 0;
            end
        endcase

        unique0 case (reg_state) inside
            INITING: begin
                RFU_pwen        = 1;
                RFU_pwaddr      = init_ptr;
                RFU_state_wdata = 0;
                RFU_owner_wdata = FuAlu;

                PRF_wen         = 1;
                PRF_waddr       = init_ptr;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            WORKING: begin
                RFU_pwen        = res_RFU_IXU_shake && |RAU_RFU_data.prd;
                RFU_pwaddr      = RAU_RFU_data.prd;
                RFU_state_wdata = ~RFU_state[RAU_RFU_data.prd];
                RFU_owner_wdata = (RAU_RFU_data.Fu == FuBju) ? FuAlu : RAU_RFU_data.Fu;

                PRF_wen         = WBU_RRU_shake && |WBU_RRU_data.prd;
                PRF_waddr       = WBU_RRU_data.prd;
                PRF_wdata       = WBU_RRU_data.wdata;
                WBU_state_wdata = ~WBU_state[WBU_RRU_data.prd];
            end
            RAU_SKD, RAU_REG: begin
                RFU_pwen        = 0;
                RFU_pwaddr      = 0;
                RFU_state_wdata = 0;
                RFU_owner_wdata = FuAlu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            RFU_SKD: begin
                RFU_pwen        = skd_RFU_IXU_valid && |skd_RFU_IXU.prd;
                RFU_pwaddr      = skd_RFU_IXU.prd;
                RFU_state_wdata = WBU_state[skd_RFU_IXU.prd];
                RFU_owner_wdata = skd_RFU_IXU.old_Fu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            RFU_REG: begin
                RFU_pwen        = reg_RFU_IXU_valid && |reg_RFU_IXU.prd;
                RFU_pwaddr      = reg_RFU_IXU.prd;
                RFU_state_wdata = WBU_state[reg_RFU_IXU.prd];
                RFU_owner_wdata = reg_RFU_IXU.old_Fu;

                PRF_wen         = 0;
                PRF_waddr       = 0;
                PRF_wdata       = 0;
                WBU_state_wdata = 0;
            end
            default: begin
                RFU_pwen        = 0;
                RFU_pwaddr      = 0;
                RFU_state_wdata = 0;
                RFU_owner_wdata = FuAlu;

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

    RFU_XIU_t reg_RFU_IXU_cap;
    RFU_XIU_t skd_RFU_IXU_cap;

    function automatic RFU_XIU_t rfu_bypass(input RFU_XIU_t v);
        rfu_bypass = v;
        if (WBU_RRU_valid) begin
            if (!v.Rs1.ready && v.Rs1.prs == WBU_RRU_data.prd) begin
                rfu_bypass.Rs1.rdata = WBU_RRU_data.wdata;
                rfu_bypass.Rs1.ready = 1'b1;
            end
            if (!v.Rs2.ready && v.Rs2.prs == WBU_RRU_data.prd) begin
                rfu_bypass.Rs2.rdata = WBU_RRU_data.wdata;
                rfu_bypass.Rs2.ready = 1'b1;
            end
        end
    endfunction

    always_comb begin : rfu_skd_comb
        RRU_IXU_valid   = !rst && reg_state == WORKING && !flush && reg_RFU_IXU_valid;
        RRU_IXU_data    = reg_RFU_IXU;
        reg_RFU_IXU_cap = rfu_bypass(reg_RFU_IXU);
        skd_RFU_IXU_cap = rfu_bypass(skd_RFU_IXU);
    end

    always_ff @(posedge clk) begin : rfu_skd_ff
        if (rst) begin
            reg_RFU_IXU_valid <= 1'b0;
            skd_RFU_IXU_valid <= 1'b0;
        end
        else begin
            if (reg_state == WORKING && !flush) begin
                if (!reg_RFU_IXU_valid || IXU_RRU_ready) begin
                    reg_RFU_IXU_valid <= skd_RFU_IXU_valid ? 1'b1 : res_RFU_IXU_valid;
                    reg_RFU_IXU       <= skd_RFU_IXU_valid ? skd_RFU_IXU_cap : res_RFU_IXU;
                end
                else begin
                    reg_RFU_IXU <= reg_RFU_IXU_cap;
                end

                if (reg_RFU_IXU_valid && !skd_RFU_IXU_valid && !IXU_RRU_ready) begin
                    skd_RFU_IXU_valid <= res_RFU_IXU_valid;
                    skd_RFU_IXU       <= res_RFU_IXU;
                end
                else if ((!reg_RFU_IXU_valid || IXU_RRU_ready) && skd_RFU_IXU_valid) begin
                    skd_RFU_IXU_valid <= 1'b0;
                end
                else begin
                    skd_RFU_IXU <= skd_RFU_IXU_cap;
                end
            end

            else if (reg_state == RFU_SKD) skd_RFU_IXU_valid <= 1'b0;
            else if (reg_state == RFU_REG) reg_RFU_IXU_valid <= 1'b0;
        end
    end

endmodule
