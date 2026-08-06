`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

// Multiplier with the ISU->MUL two-entry elastic buffer inlined.  The
// visible entry (reg) feeds the s0 stage; the skid entry is exposed as
// trace_skd_* for Konata.
module MUL (
    input logic clk,
    input logic rst,

    input  logic     ISU_MUL_valid,
    input  ISU_MUL_t ISU_MUL_data,
    output logic     MUL_ISU_ready,

`ifdef SIMU
    output logic    trace_in_valid,
    output ISU_MUL_t trace_in_data,
    output logic    trace_skd_valid,
    output ISU_MUL_t trace_skd_data,
    output logic    trace_s0_valid,
    output Commit_t trace_s0_commit,
    output logic    trace_s1_valid,
    output Commit_t trace_s1_commit,
`endif

    output logic MUL_WBU_valid,
    output WBU_t MUL_WBU_data,
    input  logic WBU_MUL_ready

);

    ISU_MUL_t reg_data;
    ISU_MUL_t skid_data;
    logic     reg_valid;
    logic     skid_valid;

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
            reg_valid  <= 1'b0;
            skid_valid <= 1'b0;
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
                reg_s0_valid <= reg_valid;
                if (reg_valid) begin
                    s0_a  <= reg_data.src1;
                    s0_b  <= reg_data.src2;
                    s0_gr <= reg_data.gr;
`ifdef SIMU
                    s0_Commit <= reg_data.Commit;
`endif
                end
            end

            // ISU->MUL elastic buffer (flu=0).
            if (!reg_valid || s0_ready) begin
                reg_valid <= skid_valid ? 1'b1 : ISU_MUL_valid;
                reg_data  <= skid_valid ? skid_data : ISU_MUL_data;
            end

            if (reg_valid && !skid_valid && !s0_ready) begin
                skid_valid <= ISU_MUL_valid;
                skid_data  <= ISU_MUL_data;
            end
            else if ((!reg_valid || s0_ready) && skid_valid) begin
                skid_valid <= 1'b0;
            end
        end
    end

    always_comb begin
        s1_ready      = !reg_s1_valid || WBU_MUL_ready;
        s0_ready      = !reg_s0_valid || s1_ready;
        MUL_ISU_ready = !skid_valid;

        MUL_WBU_valid     = !rst && reg_s1_valid;
        MUL_WBU_data.data = s1_ab;
        MUL_WBU_data.gr   = s1_gr;
`ifdef SIMU
        MUL_WBU_data.Commit      = s1_Commit;
        MUL_WBU_data.Commit.data = MUL_WBU_data.data;

        trace_in_valid  = reg_valid;
        trace_in_data   = reg_data;
        trace_skd_valid = skid_valid;
        trace_skd_data  = skid_data;
        trace_s0_valid  = !rst && reg_s0_valid;
        trace_s0_commit = s0_Commit;
        trace_s1_valid  = !rst && reg_s1_valid;
        trace_s1_commit = MUL_WBU_data.Commit;
`endif
    end

endmodule
