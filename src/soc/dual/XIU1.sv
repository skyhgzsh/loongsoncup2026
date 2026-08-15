`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Port-1 execute unit: ALU and MUL only (no branch, no LSU).  The ALU
// result passes through a two-entry output buffer so the bypass always
// reads a register.
module XIU1 (
    input logic clk,
    input logic rst,

    input  logic     RRU_IXU_valid,
    input  RFU_XIU_t RRU_IXU_data,
    output logic     IXU_RRU_ready,

    output logic XIU_WBU_valid,
    output WBU_t XIU_WBU_data,
    input  logic WBU_XIU_ready,

    output logic     XIU_MUL_valid,
    output XIU_MUL_t XIU_MUL_data,
    input  logic     MUL_XIU_ready
);

    logic reg_WBU_valid;
    WBU_t reg_WBU_data;
    logic skd_WBU_valid;
    WBU_t skd_WBU_data;

    RFU_XIU_t v;
    logic rs1_ready;
    logic rs2_ready;
    logic operands_ready;
    logic is_mul;
    logic fu_ready;
    logic issue;
    logic wbu_new_valid;
    WBU_t wbu_new_data;
    logic xiu_wbu_out;
    logic xiu_wbu_in;
    WBU_t xiu_wbu_nxt;

    data_t alu_result;

    always_comb begin : xiu1_comb
        v = RRU_IXU_data;

        rs1_ready = v.Rs1.byp == BypRdy;
        rs2_ready = v.Rs2.byp == BypRdy;
        operands_ready = rs1_ready && rs2_ready;
        is_mul = v.Fu == FuMul;

        unique case (OpAlu_t'(v.OpSub))
            AluAdd: alu_result = v.Rs1.rdata + v.Rs2.rdata;
            AluSub: alu_result = v.Rs1.rdata - v.Rs2.rdata;
            AluSlt: alu_result = {31'b0, ($signed(v.Rs1.rdata) < $signed(v.Rs2.rdata))};
            AluAnd: alu_result = v.Rs1.rdata & v.Rs2.rdata;
            AluBor: alu_result = v.Rs1.rdata | v.Rs2.rdata;
            AluXor: alu_result = v.Rs1.rdata ^ v.Rs2.rdata;
            AluSll: alu_result = v.Rs1.rdata << v.Rs2.rdata[4:0];
            AluSrl: alu_result = v.Rs1.rdata >> v.Rs2.rdata[4:0];
            default: alu_result = 'x;
        endcase

        fu_ready = is_mul ? MUL_XIU_ready : !skd_WBU_valid;

        issue = !rst && RRU_IXU_valid && operands_ready && fu_ready;
        IXU_RRU_ready = !rst && operands_ready && fu_ready;

        wbu_new_valid       = issue && !is_mul;
        wbu_new_data        = '0;
        wbu_new_data.prd    = v.prd;
        wbu_new_data.old_wd = v.old_wd;
        wbu_new_data.wdata  = alu_result;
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

        xiu_wbu_out = !reg_WBU_valid || WBU_XIU_ready;
        xiu_wbu_nxt = skd_WBU_valid ? skd_WBU_data : wbu_new_data;
        xiu_wbu_in  = skd_WBU_valid || wbu_new_valid;
    end

    always_ff @(posedge clk) begin : xiu1_ff
        if (rst) begin
            reg_WBU_valid <= 1'b0;
            skd_WBU_valid <= 1'b0;
        end
        else begin
            if (xiu_wbu_out) begin
                reg_WBU_valid <= xiu_wbu_in;
                reg_WBU_data  <= xiu_wbu_nxt;
            end

            skd_WBU_valid <= !xiu_wbu_out && xiu_wbu_in;
            if (!xiu_wbu_out && wbu_new_valid && !skd_WBU_valid) begin
                skd_WBU_data <= wbu_new_data;
            end
        end
    end

    assign XIU_WBU_valid = reg_WBU_valid;
    assign XIU_WBU_data  = reg_WBU_data;

endmodule
