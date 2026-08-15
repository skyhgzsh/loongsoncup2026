`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue register-read unit.
//
// Reads both sources of two renamed instructions from the physical
// register file (four read ports via four replicated banks, two write
// ports for dual writeback) and resolves the writeback bypass in the same
// cycle.  The ready state uses the same RFU_state/WBU_state toggle pair
// as the single-issue design, one pair per physical register.
module RFU2 (
    input logic clk,
    input logic rst,

    input  logic     RAU_RFU_valid0,
    input  RAU_RFU_t RAU_RFU_data0,
    input  logic     RAU_RFU_valid1,
    input  RAU_RFU_t RAU_RFU_data1,
    output logic     RFU_RAU_ready0,
    output logic     RFU_RAU_ready1,

    output logic     RFU_BPU_valid0,
    output RFU_XIU_t RFU_BPU_data0,
    output logic     RFU_BPU_valid1,
    output RFU_XIU_t RFU_BPU_data1,
    input  logic     BPU_RFU_ready,
    input  logic     BPU_RFU_ready1,

    // Dual writeback ports: each is (valid, prd, old_wd, data).
    input  logic WBU0_valid,
    input  WBU_t WBU0_data,
    input  logic WBU1_valid,
    input  WBU_t WBU1_data,

    // Rollback repair: the squashed partner of a taken branch had its
    // destination toggle flipped at rename; un-flip it here.
    input  logic RAU_restore_valid,
    input  pgr_t RAU_restore_prd
);

    // Physical register file: four replicated banks for the read ports.
    (* ram_style = "distributed" *) data_t PRF_bank [0:3][PHY_GPR_CNT];
    (* ram_style = "distributed" *) logic RFU_state [PHY_GPR_CNT];
    (* ram_style = "distributed" *) logic WBU_state [PHY_GPR_CNT];
    (* ram_style = "distributed" *) byp_t RFU_owner [PHY_GPR_CNT];

`ifdef SIMU
    initial begin
        for (int b = 0; b < 4; b++) begin
            for (int i = 0; i < PHY_GPR_CNT; i++) PRF_bank[b][i] = '0;
        end
        for (int i = 0; i < PHY_GPR_CNT; i++) begin
            RFU_state[i] = '0;
            WBU_state[i] = '0;
            RFU_owner[i] = BypRdy;
        end
    end
`endif

    //-----------------------------------------------------------------
    // Read + bypass + ready for each of the four sources.
    //-----------------------------------------------------------------
    // Source bundle per instruction: {prs, rdata, byp}.
    Rsrc_t src_00, src_01, src_10, src_11;

    // Write ports.
    logic  wen0, wen1;
    pgr_t  waddr0, waddr1;
    data_t wdata0, wdata1;
    byp_t  owner0, owner1;
    logic  state_flip0, state_flip1;

    // Which bank feeds which source read (round-robin fixed mapping).
    function automatic Rsrc_t read_src(input pgr_t prs, input int bank,
                                       input pgr_t prd_new,
                                       input byp_t owner_new);
        Rsrc_t r;
        r = '0;
        r.prs   = prs;
        r.byp   = BypRdy;
        r.rdata = PRF_bank[bank][prs];
        if (prs != 0) begin
            if (WBU0_valid && WBU0_data.prd == prs) begin
                r.rdata = WBU0_data.wdata;
            end
            else if (WBU1_valid && WBU1_data.prd == prs) begin
                r.rdata = WBU1_data.wdata;
            end
            else if (prs == prd_new) begin
                // Same-cycle renamed destination: its value does not exist
                // yet, so park the operand on the new owner's bypass.
                r.byp = owner_new;
            end
            else if (RFU_state[prs] != WBU_state[prs]) begin
                r.byp = RFU_owner[prs];
            end
        end
        return r;
    endfunction

    // Packet assembly.
    RFU_XIU_t pkt0, pkt1;
    logic     rd_ready0, rd_ready1;
    byp_t     owner0_new;

    always_comb begin
        owner0_new = RAU_RFU_data0.Fu == FuBju ? BypAlu :
                     byp_t'(RAU_RFU_data0.Fu);
        src_00 = read_src(RAU_RFU_data0.prs1, 0,
                          RAU_RFU_data0.prd, owner0_new);
        src_01 = read_src(RAU_RFU_data0.prs2, 1,
                          RAU_RFU_data0.prd, owner0_new);
        src_10 = read_src(RAU_RFU_data1.prs1, 2,
                          RAU_RFU_data0.prd, owner0_new);
        src_11 = read_src(RAU_RFU_data1.prs2, 3,
                          RAU_RFU_data0.prd, owner0_new);

        // A destination is ready for reuse when the previous owner has
        // written back (the toggle pair matches).
        rd_ready0 = RAU_RFU_data0.prd == 0 ||
                    (RFU_state[RAU_RFU_data0.prd] ==
                     WBU_state[RAU_RFU_data0.prd]);
        rd_ready1 = RAU_RFU_data1.prd == 0 ||
                    (RFU_state[RAU_RFU_data1.prd] ==
                     WBU_state[RAU_RFU_data1.prd]);

        pkt0 = '0;
        pkt0.ard    = RAU_RFU_data0.ard;
        pkt0.prd    = RAU_RFU_data0.prd;
        pkt0.old_wd = RAU_RFU_data0.old_wd;
        pkt0.Fu     = RAU_RFU_data0.Fu;
        pkt0.OpSub  = RAU_RFU_data0.OpSub;
        pkt0.imm    = RAU_RFU_data0.imm;
        pkt0.PC     = RAU_RFU_data0.PC;
`ifdef SIMU
        pkt0.Commit = RAU_RFU_data0.Commit;
`endif
        unique case (RAU_RFU_data0.src1_type)
            S1_Rs1: begin
                pkt0.Rs1 = src_00;
            end
            S1_PC: begin
                pkt0.Rs1.prs   = 0;
                pkt0.Rs1.byp   = BypRdy;
                pkt0.Rs1.rdata = pc_ext(RAU_RFU_data0.PC);
            end
        endcase
        unique case (RAU_RFU_data0.src2_type)
            S2_Rs2: begin
                pkt0.Rs2 = src_01;
            end
            S2_ImmL: begin
                pkt0.Rs2.prs   = 0;
                pkt0.Rs2.byp   = BypRdy;
                pkt0.Rs2.rdata = {{11{RAU_RFU_data0.imm[20]}},
                                  RAU_RFU_data0.imm};
            end
            S2_ImmH: begin
                pkt0.Rs2.prs   = 0;
                pkt0.Rs2.byp   = BypRdy;
                pkt0.Rs2.rdata = {RAU_RFU_data0.imm[19:0], 12'b0};
            end
        endcase

        pkt1 = '0;
        pkt1.ard    = RAU_RFU_data1.ard;
        pkt1.prd    = RAU_RFU_data1.prd;
        pkt1.old_wd = RAU_RFU_data1.old_wd;
        pkt1.Fu     = RAU_RFU_data1.Fu;
        pkt1.OpSub  = RAU_RFU_data1.OpSub;
        pkt1.imm    = RAU_RFU_data1.imm;
        pkt1.PC     = RAU_RFU_data1.PC;
`ifdef SIMU
        pkt1.Commit = RAU_RFU_data1.Commit;
`endif
        unique case (RAU_RFU_data1.src1_type)
            S1_Rs1: begin
                pkt1.Rs1 = src_10;
            end
            S1_PC: begin
                pkt1.Rs1.prs   = 0;
                pkt1.Rs1.byp   = BypRdy;
                pkt1.Rs1.rdata = pc_ext(RAU_RFU_data1.PC);
            end
        endcase
        unique case (RAU_RFU_data1.src2_type)
            S2_Rs2: begin
                pkt1.Rs2 = src_11;
            end
            S2_ImmL: begin
                pkt1.Rs2.prs   = 0;
                pkt1.Rs2.byp   = BypRdy;
                pkt1.Rs2.rdata = {{11{RAU_RFU_data1.imm[20]}},
                                  RAU_RFU_data1.imm};
            end
            S2_ImmH: begin
                pkt1.Rs2.prs   = 0;
                pkt1.Rs2.byp   = BypRdy;
                pkt1.Rs2.rdata = {RAU_RFU_data1.imm[19:0], 12'b0};
            end
        endcase

        // Port 0 proceeds whenever its destination is reusable and any BPU
        // slot is free; port 1 needs a whole free pair (slot 0 free).
        RFU_RAU_ready0 = BPU_RFU_ready  && rd_ready0;
        RFU_RAU_ready1 = BPU_RFU_ready1 && rd_ready1;
    end

    // Comb-through to the BPU slots: the rename already gates its valid
    // with RFU_RAU_ready, so the same-cycle acceptance and capture align
    // without a staging register (the BPU's own queue is the stage).
    assign RFU_BPU_valid0 = RAU_RFU_valid0;
    assign RFU_BPU_data0  = pkt0;
    assign RFU_BPU_valid1 = RAU_RFU_valid1;
    assign RFU_BPU_data1  = pkt1;

    //-----------------------------------------------------------------
    // Array updates: renames set the owner + flip RFU_state; writebacks
    // write the PRF banks and flip WBU_state.
    //-----------------------------------------------------------------
    always_comb begin
        wen0  = RAU_RFU_valid0 && (RAU_RFU_data0.prd != 0);
        waddr0 = RAU_RFU_data0.prd;
        owner0 = RAU_RFU_data0.Fu == FuBju ? BypAlu :
                 byp_t'(RAU_RFU_data0.Fu);
        state_flip0 = 1'b1;

        wen1  = RAU_RFU_valid1 && (RAU_RFU_data1.prd != 0);
        waddr1 = RAU_RFU_data1.prd;
        owner1 = RAU_RFU_data1.Fu == FuBju ? BypAlu :
                 byp_t'(RAU_RFU_data1.Fu);
        state_flip1 = 1'b1;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < PHY_GPR_CNT; i++) begin
                RFU_state[i] <= 1'b0;
                WBU_state[i] <= 1'b0;
                RFU_owner[i] <= BypRdy;
            end
        end
        else begin
            if (wen0) begin
                RFU_state[waddr0] <= ~RFU_state[waddr0];
                RFU_owner[waddr0] <= owner0;
            end
            if (wen1) begin
                RFU_state[waddr1] <= ~RFU_state[waddr1];
                RFU_owner[waddr1] <= owner1;
            end
            if (RAU_restore_valid) begin
                RFU_state[RAU_restore_prd] <= ~RFU_state[RAU_restore_prd];
            end

            if (WBU0_valid && WBU0_data.prd != 0) begin
                for (int b = 0; b < 4; b++) PRF_bank[b][WBU0_data.prd] <= WBU0_data.wdata;
                WBU_state[WBU0_data.prd] <= ~WBU_state[WBU0_data.prd];
            end
            if (WBU1_valid && WBU1_data.prd != 0) begin
                for (int b = 0; b < 4; b++) PRF_bank[b][WBU1_data.prd] <= WBU1_data.wdata;
                WBU_state[WBU1_data.prd] <= ~WBU_state[WBU1_data.prd];
            end
        end
    end

endmodule
