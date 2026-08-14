`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Multi-cycle multiply unit with three pipeline stages:
//   s0: request from XIU
//   s1: three 16x16 partial products
//   s2: sum of the partial products, direct registered WBU output
module MUL (
    input logic clk,
    input logic rst,

    input  logic     MUL_XIU_valid,
    input  XIU_MUL_t MUL_XIU_data,
    output logic     XIU_MUL_ready,

    output logic MUL_WBU_valid,
    output WBU_t MUL_WBU_data,
    input  logic WBU_MUL_ready,

    output logic     mul_s0_valid,
    output XIU_MUL_t mul_s0_data,
    output logic     mul_s1_valid,
    output logic     mul_s2_valid,
    output WBU_t     mul_s2_data
`ifdef SIMU
    ,
    output Commit_t  mul_s1_commit
`endif
);

    logic     reg_s0_valid;
    XIU_MUL_t reg_s0;

    logic         reg_s1_valid;
    logic [ 31:0] s1_pp0;
    logic [31:18] s1_pp1;
    logic [31:18] s1_pp2;
    pgr_t         s1_prd;
    pgr_t         s1_old_wd;
`ifdef SIMU
    Commit_t s1_Commit;
`endif

    logic reg_s2_valid;
    WBU_t reg_s2;

    logic        s0_ready;
    logic        s1_ready;
    logic        s2_ready;
    logic [31:0] s2_sum;

    always_comb begin : mul_comb
        // Low 32 bits only: aH*bH starts at bit 32 and is dropped.
        s2_sum = {s1_pp0[31:18] + s1_pp1 + s1_pp2, s1_pp0[17:0]};

        s2_ready = !reg_s2_valid || WBU_MUL_ready;
        s1_ready = !reg_s1_valid || s2_ready;
        s0_ready = !reg_s0_valid || s1_ready;

        XIU_MUL_ready = !rst && s0_ready;

        MUL_WBU_valid = !rst && reg_s2_valid;
        MUL_WBU_data  = reg_s2;
    end

    always_ff @(posedge clk) begin : mul_ff
        if (rst) begin
            reg_s0_valid <= 1'b0;
            reg_s1_valid <= 1'b0;
            reg_s2_valid <= 1'b0;
        end
        else begin
            if (s2_ready) begin
                reg_s2_valid <= reg_s1_valid;
                if (reg_s1_valid) begin
                    reg_s2        <= '0;
                    reg_s2.prd    <= s1_prd;
                    reg_s2.old_wd <= s1_old_wd;
                    reg_s2.wdata  <= s2_sum[31:0];
`ifdef SIMU
                    reg_s2.Commit    <= s1_Commit;
                    reg_s2.Commit.rd <= s1_Commit.rd;
`endif
                end
            end

            if (s1_ready) begin
                reg_s1_valid <= reg_s0_valid;
                if (reg_s0_valid) begin
                    s1_pp0    <= reg_s0.src1[17:0] * reg_s0.src2[17:0];
                    s1_pp1    <= reg_s0.src1[13:0] * reg_s0.src2[31:18];
                    s1_pp2    <= reg_s0.src1[31:18] * reg_s0.src2[13:0];
                    s1_prd    <= reg_s0.prd;
                    s1_old_wd <= reg_s0.old_wd;
`ifdef SIMU
                    s1_Commit <= reg_s0.Commit;
`endif
                end
            end

            if (s0_ready) begin
                reg_s0_valid <= MUL_XIU_valid;
                // Data latches whenever the slot is open (an early,
                // register-derived condition); the late issue signal only
                // gates the one-bit valid flag, keeping it off the 32-bit
                // request-data capture mux.
                reg_s0 <= MUL_XIU_data;
            end
        end
    end

    // Konata observation ports.
    assign mul_s0_valid = reg_s0_valid;
    assign mul_s0_data  = reg_s0;
    assign mul_s1_valid = reg_s1_valid;
    assign mul_s2_valid = reg_s2_valid;
    assign mul_s2_data  = reg_s2;
`ifdef SIMU
    assign mul_s1_commit = s1_Commit;
`endif

endmodule
