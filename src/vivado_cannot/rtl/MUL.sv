`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module MUL (
    input logic clk,
    input logic rst,

    input  logic     IDU_MUL_valid,
    input  ISU_MUL_t IDU_MUL_data,
    output logic     MUL_IDU_ready,

    output logic   MUL_WBU_valid,
    output GPR_W_t MUL_WBU_data,
    input  logic   WBU_MUL_ready
);
    // logic     skd_valid;
    // ISU_MUL_t skd_data;

    // s2 registers the final partial-product accumulation.  Keeping this
    // carry-propagating addition out of the WBU-facing combinational path
    // gives the multiplier three elastic stages: s0 -> s1 -> s2.
    logic  reg_s2_valid;
    logic  s2_ready;
    data_t s2_data;
    gpr_t  s2_rd;
`ifdef SIMU
    Commit_t s2_Commit;
`endif

    logic         reg_s1_valid;
    logic         s1_ready;
    logic [ 31:0] s1_albl;
    logic [31:18] s1_albh;
    logic [31:18] s1_ahbl;
    gpr_t         s1_rd;
`ifdef SIMU
    Commit_t s1_Commit;
`endif

    logic         reg_s0_valid;
    logic         s0_ready;
    logic [ 17:0] s0_al;
    logic [31:18] s0_ah;
    logic [ 17:0] s0_bl;
    logic [31:18] s0_bh;
    gpr_t         s0_rd;
`ifdef SIMU
    Commit_t s0_Commit;
`endif

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_s2_valid <= 0;
            reg_s1_valid <= 0;
            reg_s0_valid <= 0;
        end
        else begin
            if (s2_ready) begin
                reg_s2_valid <= reg_s1_valid;
                if (reg_s1_valid) begin
                    s2_data <= {s1_ahbl + s1_albh + s1_albl[31:18], s1_albl[17:0]};
                    s2_rd   <= s1_rd;
`ifdef SIMU
                    s2_Commit <= s1_Commit;
`endif
                end
            end

            if (s1_ready) begin
                reg_s1_valid <= reg_s0_valid;
                if (reg_s0_valid) begin
                    s1_albl <= s0_al * s0_bl;
                    s1_albh <= s0_al[13:0] * s0_bh;
                    s1_ahbl <= s0_ah * s0_bl[13:0];
                    s1_rd   <= s0_rd;
`ifdef SIMU
                    s1_Commit <= s0_Commit;
`endif
                end
            end

            if (s0_ready) begin
                reg_s0_valid <= IDU_MUL_valid;
                if (IDU_MUL_valid) begin
                    s0_al <= IDU_MUL_data.src1[17:0];
                    s0_ah <= IDU_MUL_data.src1[31:18];
                    s0_bl <= IDU_MUL_data.src2[17:0];
                    s0_bh <= IDU_MUL_data.src2[31:18];
                    s0_rd <= IDU_MUL_data.rd;
`ifdef SIMU
                    s0_Commit <= IDU_MUL_data.Commit;
`endif
                end
            end
        end
    end

    always_comb begin
        MUL_WBU_valid     = !rst && reg_s2_valid;
        MUL_WBU_data.rd   = s2_rd;
        MUL_WBU_data.data = s2_data;
`ifdef SIMU
        MUL_WBU_data.Commit      = s2_Commit;
        MUL_WBU_data.Commit.data = MUL_WBU_data.data;
`endif
        s2_ready      = !reg_s2_valid || WBU_MUL_ready;
        s1_ready      = !reg_s1_valid || s2_ready;
        s0_ready      = !reg_s0_valid || s1_ready;
        MUL_IDU_ready = !rst && s0_ready;
    end

endmodule
