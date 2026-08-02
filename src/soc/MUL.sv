`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module MUL (
    input logic clk,
    input logic rst,

    input  logic     ISU_MUL_valid,
    input  ISU_MUL_t ISU_MUL_data,
    output logic     MUL_ISU_ready,

`ifdef SIMU
    output logic    trace_s0_valid,
    output Commit_t trace_s0_commit,
    output logic    trace_s1_valid,
    output Commit_t trace_s1_commit,
`endif

    output logic MUL_WBU_valid,
    output WBU_t MUL_WBU_data,
    input  logic WBU_MUL_ready

);

    logic        reg_s0_valid;
    logic        s0_ready;
    logic [31:0] s0_a;
    logic [31:0] s0_b;
    gpr_t        s0_gr;
`ifdef SIMU
    Commit_t s0_Commit;
`endif

    logic        reg_s1_valid;
    logic        s1_ready;
    logic [31:0] s1_ab;
    gpr_t        s1_gr;
`ifdef SIMU
    Commit_t s1_Commit;
`endif

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_s0_valid <= 1'b0;
            reg_s1_valid <= 1'b0;
        end
        else begin
            if (s1_ready) begin
                reg_s1_valid <= reg_s0_valid;
                if (reg_s0_valid) begin
                    s1_ab <= s0_a * s0_b;
                    s1_gr <= s0_gr;
`ifdef SIMU
                    s1_Commit <= s0_Commit;
`endif
                end
            end

            if (s0_ready) begin
                reg_s0_valid <= ISU_MUL_valid;
                if (ISU_MUL_valid) begin
                    s0_a  <= ISU_MUL_data.src1;
                    s0_b  <= ISU_MUL_data.src2;
                    s0_gr <= ISU_MUL_data.gr;
`ifdef SIMU
                    s0_Commit <= ISU_MUL_data.Commit;
`endif
                end
            end
        end
    end

    always_comb begin
        s1_ready      = !reg_s1_valid || WBU_MUL_ready;
        s0_ready      = !reg_s0_valid || s1_ready;
        MUL_ISU_ready = !rst && s0_ready;

        MUL_WBU_valid     = !rst && reg_s1_valid;
        MUL_WBU_data.data = s1_ab;
        MUL_WBU_data.gr   = s1_gr;
`ifdef SIMU
        MUL_WBU_data.Commit      = s1_Commit;
        MUL_WBU_data.Commit.data = MUL_WBU_data.data;

        trace_s0_valid  = !rst && reg_s0_valid;
        trace_s0_commit = s0_Commit;
        trace_s1_valid  = !rst && reg_s1_valid;
        trace_s1_commit = MUL_WBU_data.Commit;
`endif
    end

endmodule
