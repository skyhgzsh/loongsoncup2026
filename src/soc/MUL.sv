`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Two-cycle multiply unit.
//   s0: capture the request from XIU
//   s1: capture the low 32 bits of the product
// The low 32 bits of a*b are
//   aL*bL[17:0] | (aL*bL[31:18] + aL[13:0]*bH + aH*bL[13:0])
// with aL/aH and bL/bH the low-18 / high-14 halves, matching the DSP48E1
// 18-bit B port.  This is written behaviorally so simulation and hardware
// evaluate the same expression: Vivado infers three independent DSP48E1s
// plus one small CARRY4 adder, avoiding both the hand-wired OPMODE/PREG
// configurations (hard to validate without a board) and the PCOUT/PCIN
// cascade that a plain 32x32 multiply would infer.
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

    logic     reg_s1_valid;
    data_t    s1_prod;
    pgr_t     s1_prd;
    pgr_t     s1_old_wd;
`ifdef SIMU
    Commit_t s1_Commit;
`endif

    logic  s0_ready;
    logic  s1_ready;
    data_t s2_sum;

    // Unsigned partial products sized to the 18-bit B port.  The high bits
    // of pp1/pp2 are discarded by the adder below, matching mod-2^32.
    (* use_dsp = "yes" *) wire [35:0] pp0 = reg_s0.src1[17:0] * reg_s0.src2[17:0];
    (* use_dsp = "yes" *) wire [27:0] pp1 = reg_s0.src1[13:0] * reg_s0.src2[31:18];
    (* use_dsp = "yes" *) wire [27:0] pp2 = reg_s0.src1[31:18] * reg_s0.src2[13:0];
    // Keep the final 14-bit add in fabric CARRY4: if left to inference, the
    // tool routes one DSP's P output into another DSP's C input, and that
    // P->C->P chain dominates the multiply critical path.
    (* use_dsp = "no" *) wire [15:0] hi_sum =
        pp0[31:18] + pp1[13:0] + pp2[13:0];
    wire [31:0] prod = {hi_sum, pp0[17:0]};

    always_comb begin : mul_comb
        s2_sum = s1_prod;

        s1_ready = !reg_s1_valid || WBU_MUL_ready;
        s0_ready = !reg_s0_valid || s1_ready;

        XIU_MUL_ready = !rst && s0_ready;

        MUL_WBU_valid      = !rst && reg_s1_valid;
        MUL_WBU_data       = '0;
        MUL_WBU_data.prd    = s1_prd;
        MUL_WBU_data.old_wd = s1_old_wd;
        MUL_WBU_data.wdata  = s2_sum;
`ifdef SIMU
        MUL_WBU_data.Commit      = s1_Commit;
        MUL_WBU_data.Commit.data = s2_sum;
`endif
    end

    always_ff @(posedge clk) begin : mul_ff
        if (rst) begin
            reg_s0_valid <= 1'b0;
            reg_s1_valid <= 1'b0;
        end
        else begin
            if (s1_ready) begin
                reg_s1_valid <= reg_s0_valid;
                if (reg_s0_valid) begin
                    s1_prod    <= prod;
                    s1_prd     <= reg_s0.prd;
                    s1_old_wd  <= reg_s0.old_wd;
`ifdef SIMU
                    s1_Commit <= reg_s0.Commit;
`endif
                end
            end

            if (s0_ready) begin
                reg_s0_valid <= MUL_XIU_valid;
                // Data latches whenever the slot is open (an early,
                // register-derived condition); the late issue signal only
                // gates the one-bit valid flag, keeping it off the request
                // capture mux.
                reg_s0 <= MUL_XIU_data;
            end
        end
    end

    assign mul_s0_valid = reg_s0_valid;
    assign mul_s0_data  = reg_s0;
    assign mul_s1_valid = reg_s1_valid;
    assign mul_s2_valid = reg_s1_valid;
    assign mul_s2_data  = MUL_WBU_data;
`ifdef SIMU
    assign mul_s1_commit = s1_Commit;
`endif

endmodule
