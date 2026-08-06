`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// ALU with the ISU->ALU two-entry elastic buffer inlined and an internal
// WBU bypass.  The ISU may issue ALU/BJU instructions while rs1/rs2 are
// still in flight: rs{1,2}_valid=0 marks an unresolved source.  Both the
// visible reg entry and the skid entry try to capture the value from the
// WBU->ISU writeback stream when its destination matches; captured operands
// move with the instruction when the skid advances into reg.
module ALU (
    input  logic     clk,
    input  logic     rst,

    input  logic     ISU_ALU_valid,
    input  ISU_ALU_t ISU_ALU_data,
    output logic     ALU_ISU_ready,

    // WBU->ISU skid output, copied here for source bypass.
    input  logic WBU_ISU_valid,
    input  WBU_t WBU_ISU_data,

    // ALU->WBU SKD output, copied back for a shorter self-bypass path.
    input  logic ALU_WBU_SKD_valid,
    input  WBU_t ALU_WBU_SKD_data,

`ifdef SIMU
    output logic    trace_valid,
    output Commit_t trace_commit,
    output logic    trace_skd_valid,
    output ISU_ALU_t trace_skd_data,
`endif

    output logic ALU_WBU_valid,
    output WBU_t ALU_WBU_data,
    input  logic WBU_ALU_ready

);

    ISU_ALU_t reg_data;
    ISU_ALU_t skid_data;
    logic     reg_valid;
    logic     skid_valid;

    // Captured bypass values for unresolved sources of the reg entry.
    logic     src1_cap_valid;
    data_t    src1_cap_data;
    logic     src2_cap_valid;
    data_t    src2_cap_data;

    // Same captures for the skid entry; they migrate to reg on advance.
    logic     skd1_cap_valid;
    data_t    skd1_cap_data;
    logic     skd2_cap_valid;
    data_t    skd2_cap_data;

    logic wbu1;
    logic wbu2;
    logic wbu1_skd;
    logic wbu2_skd;
    logic wbu_self1;
    logic wbu_self2;
    logic wbu_self1_skd;
    logic wbu_self2_skd;
    logic src1_ready;
    logic src2_ready;
    logic operands_ready;
    logic alu_out_ready;
    data_t src1_use;
    data_t src2_use;
    logic out_valid;

    assign out_valid = reg_valid;

    always_comb begin
        ALU_ISU_ready = !skid_valid;

        wbu1 = WBU_ISU_valid && WBU_ISU_data.gr == reg_data.rs1;
        wbu2 = WBU_ISU_valid && WBU_ISU_data.gr == reg_data.rs2;
        wbu1_skd = WBU_ISU_valid && WBU_ISU_data.gr == skid_data.rs1;
        wbu2_skd = WBU_ISU_valid && WBU_ISU_data.gr == skid_data.rs2;
        wbu_self1 = ALU_WBU_SKD_valid && ALU_WBU_SKD_data.gr == reg_data.rs1;
        wbu_self2 = ALU_WBU_SKD_valid && ALU_WBU_SKD_data.gr == reg_data.rs2;
        wbu_self1_skd = ALU_WBU_SKD_valid && ALU_WBU_SKD_data.gr == skid_data.rs1;
        wbu_self2_skd = ALU_WBU_SKD_valid && ALU_WBU_SKD_data.gr == skid_data.rs2;

        src1_ready = reg_data.rs1_valid || src1_cap_valid || wbu1 || wbu_self1;
        src2_ready = reg_data.rs2_valid || src2_cap_valid || wbu2 || wbu_self2;
        operands_ready = src1_ready && src2_ready;
        alu_out_ready  = operands_ready && WBU_ALU_ready;

        src1_use = reg_data.rs1_valid ? reg_data.src1 :
                   src1_cap_valid ? src1_cap_data :
                   wbu_self1 ? ALU_WBU_SKD_data.data : WBU_ISU_data.data;
        src2_use = reg_data.rs2_valid ? reg_data.src2 :
                   src2_cap_valid ? src2_cap_data :
                   wbu_self2 ? ALU_WBU_SKD_data.data : WBU_ISU_data.data;

        ALU_WBU_valid = out_valid && operands_ready;
        ALU_WBU_data.gr = reg_data.gr;

        unique case (reg_data.opalu)
            AluAdd: ALU_WBU_data.data = src1_use + src2_use;
            AluSub: ALU_WBU_data.data = src1_use - src2_use;
            AluSlt: ALU_WBU_data.data = {{31'b0}, $signed(src1_use) < $signed(src2_use)};
            AluAnd: ALU_WBU_data.data = src1_use & src2_use;
            AluBor: ALU_WBU_data.data = src1_use | src2_use;
            AluXor: ALU_WBU_data.data = src1_use ^ src2_use;
            AluSll: ALU_WBU_data.data = src1_use << src2_use[4:0];
            AluSrl: ALU_WBU_data.data = src1_use >> src2_use[4:0];
        endcase

`ifdef SIMU
        ALU_WBU_data.Commit      = reg_data.Commit;
        ALU_WBU_data.Commit.data = ALU_WBU_data.data;

        // Expose the result-producing point directly to Konata.  This also
        // covers FuBju instructions because they execute through this ALU.
        trace_valid  = ALU_WBU_valid;
        trace_commit = ALU_WBU_data.Commit;
        trace_skd_valid = skid_valid;
        trace_skd_data  = skid_data;
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_valid  <= 1'b0;
            skid_valid <= 1'b0;
            src1_cap_valid <= 1'b0;
            src2_cap_valid <= 1'b0;
            skd1_cap_valid <= 1'b0;
            skd2_cap_valid <= 1'b0;
        end
        else begin
            if (!reg_valid || alu_out_ready) begin
                // Advance: skid moves into reg, carrying its captures.
                // A WBU match on the same edge is also captured directly.
                if (skid_valid) begin
                    reg_valid <= 1'b1;
                    reg_data  <= skid_data;
                    src1_cap_valid <= skd1_cap_valid ||
                                      ((wbu1_skd || wbu_self1_skd) &&
                                       !skid_data.rs1_valid);
                    src1_cap_data  <= ((wbu1_skd || wbu_self1_skd) &&
                                       !skid_data.rs1_valid) ?
                                      (wbu_self1_skd ? ALU_WBU_SKD_data.data :
                                                       WBU_ISU_data.data) :
                                      skd1_cap_data;
                    src2_cap_valid <= skd2_cap_valid ||
                                      ((wbu2_skd || wbu_self2_skd) &&
                                       !skid_data.rs2_valid);
                    src2_cap_data  <= ((wbu2_skd || wbu_self2_skd) &&
                                       !skid_data.rs2_valid) ?
                                      (wbu_self2_skd ? ALU_WBU_SKD_data.data :
                                                       WBU_ISU_data.data) :
                                      skd2_cap_data;
                end
                else begin
                    reg_valid <= ISU_ALU_valid;
                    reg_data  <= ISU_ALU_data;
                    src1_cap_valid <= 1'b0;
                    src2_cap_valid <= 1'b0;
                end
                skd1_cap_valid <= 1'b0;
                skd2_cap_valid <= 1'b0;
            end
            else begin
                // reg waits for its unresolved sources.
                if ((wbu1 || wbu_self1) && !reg_data.rs1_valid &&
                    !src1_cap_valid) begin
                    src1_cap_valid <= 1'b1;
                    src1_cap_data  <= wbu_self1 ? ALU_WBU_SKD_data.data :
                                                  WBU_ISU_data.data;
                end
                else if ((wbu2 || wbu_self2) && !reg_data.rs2_valid &&
                         !src2_cap_valid) begin
                    src2_cap_valid <= 1'b1;
                    src2_cap_data  <= wbu_self2 ? ALU_WBU_SKD_data.data :
                                                  WBU_ISU_data.data;
                end
            end

            // skid also tries to capture WBU results for its unresolved
            // sources while it is waiting (not while advancing into reg).
            if (skid_valid && reg_valid && !alu_out_ready) begin
                if ((wbu1_skd || wbu_self1_skd) && !skid_data.rs1_valid &&
                    !skd1_cap_valid) begin
                    skd1_cap_valid <= 1'b1;
                    skd1_cap_data  <= wbu_self1_skd ? ALU_WBU_SKD_data.data :
                                                      WBU_ISU_data.data;
                end
                else if ((wbu2_skd || wbu_self2_skd) && !skid_data.rs2_valid &&
                         !skd2_cap_valid) begin
                    skd2_cap_valid <= 1'b1;
                    skd2_cap_data  <= wbu_self2_skd ? ALU_WBU_SKD_data.data :
                                                      WBU_ISU_data.data;
                end
            end

            // Elastic buffer control.
            if (reg_valid && !skid_valid && !alu_out_ready) begin
                skid_valid <= ISU_ALU_valid;
                skid_data  <= ISU_ALU_data;
                skd1_cap_valid <= 1'b0;
                skd2_cap_valid <= 1'b0;
            end
            else if ((!reg_valid || alu_out_ready) && skid_valid) begin
                skid_valid <= 1'b0;
            end
        end
    end

endmodule
