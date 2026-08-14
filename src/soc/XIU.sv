`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Execute/issue unit without its own register: the BPU reg slot is the
// issue slot, so RRU_IXU_data is consumed combinationally.  ALU/link
// results pass through a two-entry (reg + skd) output buffer so the BPU Fu
// bypass always reads a register instead of the combinational ALU; memory
// operations go through a single LSU request port; multiplies go to an
// external multi-cycle MUL.  The flush payload (bju_flush/bju_target) and
// the flush broadcast ("issued a BJU") are registered separately.
module XIU (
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
    input  logic     MUL_XIU_ready,

    input  logic     LSU_RAW_valid,
    input  WBU_t     LSU_RAW_data,

    output logic     XIU_LSU_valid,
    output XIU_LSU_t XIU_LSU_data,
    input  logic     LSU_XIU_ready,

    output logic     XIU_OUT_valid,
    output XIU_OUT_t XIU_OUT_data,

    output logic xiu_wbu_reg_valid,
    output WBU_t xiu_wbu_reg_data,
    output logic xiu_wbu_skd_valid,
    output WBU_t xiu_wbu_skd_data
);

    logic reg_WBU_valid;
    WBU_t reg_WBU_data;
    logic skd_WBU_valid;
    WBU_t skd_WBU_data;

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

    logic     flush_q;
    XIU_OUT_t flush_data;
    XIU_OUT_t flush_data_q;
    logic     flush_bcast;

    data_t alu_result;

    waddr_t lsu_addr;

    logic bju_flush;
    PC_t  bju_target;

    always_comb begin : xiu_comb
        v = RRU_IXU_data;

        // Operands are consumed only when already ready; WBU/Fu bypass is
        // handled by the BPU capture stage upstream.
        // A MUL consumer may also take its operand from the raw SRAM
        // response, one cycle before the registered LSU writeback.  The
        // data then lands directly in the MUL input register; ALU consumers
        // keep the registered path so the late raw data never has to cross
        // the adder into the WBU capture register.
        rs1_ready = v.Rs1.byp == BypRdy ||
            (is_mul && LSU_RAW_valid && LSU_RAW_data.prd == v.Rs1.prs);
        rs2_ready = v.Rs2.byp == BypRdy ||
            (is_mul && LSU_RAW_valid && LSU_RAW_data.prd == v.Rs2.prs);

        operands_ready = rs1_ready && rs2_ready;

        is_alu = v.Fu == FuAlu;
        is_mul = v.Fu == FuMul;
        is_lsu = v.Fu == FuLsu;
        is_bju = v.Fu == FuBju;

        // Stores may issue with rs2 (write data) not ready: LSU latches the
        // ALU/MUL/LSU writeback that produces rs2 and only then starts the
        // memory access.  The address (rs1) must still be ready.
        lsu_store            = is_lsu && v.OpSub[2];
        issue_operands_ready = lsu_store ? rs1_ready : operands_ready;

        imm_low = {{11{v.imm[20]}}, v.imm};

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

        // AGU: load/store address (domain routing is done inside LSU).
        lsu_addr = v.Rs1.rdata[ADDR_H:0] + imm_low[ADDR_H:0];

        // ALU/link results go through the two-entry WBU output buffer, so
        // the BPU Fu bypass reads a register instead of the combinational
        // ALU.  The buffer accepts whenever its skid slot is free.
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

        // Actual registered flush: a BJU was issued and its payload says
        // "flush".  Only this combined signal gates/squashes the pipeline.
        flush_bcast = flush_q && flush_data_q.flush_valid;

        issue         = !rst && RRU_IXU_valid && issue_operands_ready && fu_ready && !flush_bcast;
        IXU_RRU_ready = !rst && !flush_bcast && issue_operands_ready && fu_ready;

        // New ALU/link result for the two-entry WBU output buffer.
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

        // MUL request to the external MUL module (accepted when issue=1).
        XIU_MUL_valid       = issue && is_mul;
        XIU_MUL_data        = '0;
        XIU_MUL_data.src1   = (LSU_RAW_valid && LSU_RAW_data.prd == v.Rs1.prs) ?
                              LSU_RAW_data.wdata : v.Rs1.rdata;
        XIU_MUL_data.src2   = (LSU_RAW_valid && LSU_RAW_data.prd == v.Rs2.prs) ?
                              LSU_RAW_data.wdata : v.Rs2.rdata;
        XIU_MUL_data.prd    = v.prd;
        XIU_MUL_data.old_wd = v.old_wd;
`ifdef SIMU
        XIU_MUL_data.Commit    = v.Commit;
        XIU_MUL_data.Commit.rd = v.ard;
`endif

        // Memory request through the unified LSU port.
        XIU_LSU_valid       = issue && is_lsu;
        XIU_LSU_data        = '0;
        XIU_LSU_data.op     = OpLsu_t'(v.OpSub);
        XIU_LSU_data.addr   = lsu_addr;
        XIU_LSU_data.data   = v.Rs2.rdata;
        XIU_LSU_data.Rs2    = v.Rs2;
        XIU_LSU_data.prd    = v.prd;
        XIU_LSU_data.old_wd = v.old_wd;
`ifdef SIMU
        XIU_LSU_data.Commit      = v.Commit;
        XIU_LSU_data.Commit.addr = v.Rs1.rdata + imm_low;
        XIU_LSU_data.Commit.len  = v.OpSub[1] ? 3'd4 : 3'd1;
        XIU_LSU_data.Commit.wen  = v.OpSub[2];
        XIU_LSU_data.Commit.sign = v.OpSub == LsuLdB;
        XIU_LSU_data.Commit.data = v.Rs2.rdata;
        XIU_LSU_data.Commit.rd   = v.ard;
`endif

        xiu_wbu_out = !reg_WBU_valid || WBU_XIU_ready;
    end

    always_comb begin : xiu_out_comb
        XIU_WBU_valid = reg_WBU_valid;
        XIU_WBU_data  = reg_WBU_data;
        XIU_OUT_valid = flush_q;
        XIU_OUT_data  = flush_data_q;
    end

    always_ff @(posedge clk) begin : xiu_ff
        if (rst) begin
            reg_WBU_valid <= 1'b0;
            skd_WBU_valid <= 1'b0;
        end
        else begin
            // Two-entry elastic buffer for ALU/link results.  The head and
            // the new result are captured on separate data paths: the data
            // registers latch whenever their slot is open (an early,
            // register-derived condition), while only the one-bit valid
            // flags are gated by the late issue signal.  This keeps the
            // BPU -> operand-ready -> issue chain off the 32-bit WBU data
            // capture mux, which was the route-dominated worst path.
            if (xiu_wbu_out) begin
                if (skd_WBU_valid) begin
                    reg_WBU_valid <= 1'b1;
                    reg_WBU_data  <= skd_WBU_data;
                    skd_WBU_valid <= wbu_new_valid;
                end
                else begin
                    reg_WBU_valid <= wbu_new_valid;
                    reg_WBU_data  <= wbu_new_data;
                    skd_WBU_valid <= 1'b0;
                end
                skd_WBU_data <= wbu_new_data;
            end
            else if (!skd_WBU_valid) begin
                skd_WBU_valid <= wbu_new_valid;
                skd_WBU_data  <= wbu_new_data;
            end

            // "Issued a BJU" and its payload are registered separately.
            flush_q      <= issue && is_bju;
            flush_data_q <= flush_data;
        end
    end

    // Konata observation ports.
    assign xiu_wbu_reg_valid = reg_WBU_valid;
    assign xiu_wbu_reg_data  = reg_WBU_data;
    assign xiu_wbu_skd_valid = skd_WBU_valid;
    assign xiu_wbu_skd_data  = skd_WBU_data;

endmodule
