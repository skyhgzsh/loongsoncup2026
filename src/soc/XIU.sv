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
    data_t alu_binv;
    logic  alu_cin;
    logic  alu_c16;
    logic [15:0] alu_lo;
    logic [15:0] alu_hi0;
    logic [15:0] alu_hi1;
    logic  alu_c31_0;
    logic  alu_c31_1;
    logic  alu_c31;
    data_t alu_addsub;
    logic  alu_slt;

    waddr_t lsu_addr;

    logic bju_flush;
    PC_t  bju_target;
    logic [3:0] wbu_sel;

    always_comb begin : xiu_comb
        v = RRU_IXU_data;

        // Operands are consumed only when already ready; WBU/Fu bypass is
        // handled by the BPU capture stage upstream.
        rs1_ready = v.Rs1.byp == BypRdy;
        rs2_ready = v.Rs2.byp == BypRdy;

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

        // Carry-select add/sub/slt: the low half produces the carry into
        // bit 16 while both upper-half sums run in parallel and are selected
        // by that carry, so bits 16-31 no longer wait for the full 32-bit
        // carry chain.  The signed compare uses the overflow-safe identity
        // a < b = ~(a31 ^ b31 ^ c31) with c31 the two's-complement carry
        // out of the subtraction.
        alu_cin  = v.OpSub == OpAlu_t'(AluSub) || v.OpSub == OpAlu_t'(AluSlt);
        alu_binv = alu_cin ? ~v.Rs2.rdata : v.Rs2.rdata;
        {alu_c16, alu_lo} = v.Rs1.rdata[15:0] + alu_binv[15:0] + alu_cin;
        {alu_c31_0, alu_hi0} = v.Rs1.rdata[31:16] + alu_binv[31:16];
        {alu_c31_1, alu_hi1} = v.Rs1.rdata[31:16] + alu_binv[31:16] + 1'b1;
        alu_addsub = {alu_c16 ? alu_hi1 : alu_hi0, alu_lo};
        alu_c31    = alu_c16 ? alu_c31_1 : alu_c31_0;
        alu_slt    = ~(v.Rs1.rdata[31] ^ alu_binv[31] ^ alu_c31);

        // Single merged 9-way result select: the BJU link value or one of
        // the eight ALU results.  The selector is normalized to one fixed
        // BJU entry so a BJU's OpSub never selects an adder-using ALU op,
        // and the link mux no longer adds a level after the ALU select.
        wbu_sel = is_bju ? 4'b1000 : {1'b0, OpAlu_t'(v.OpSub)};
        unique case (wbu_sel)
            4'b1000: alu_result = pc_ext(v.PC) + 32'd4;
            4'b0000: alu_result = alu_addsub;
            4'b0001: alu_result = alu_addsub;
            4'b0010: alu_result = {31'b0, alu_slt};
            4'b0011: alu_result = v.Rs1.rdata & v.Rs2.rdata;
            4'b0100: alu_result = v.Rs1.rdata | v.Rs2.rdata;
            4'b0101: alu_result = v.Rs1.rdata ^ v.Rs2.rdata;
            4'b0110: alu_result = v.Rs1.rdata << v.Rs2.rdata[4:0];
            4'b0111: alu_result = v.Rs1.rdata >> v.Rs2.rdata[4:0];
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
        wbu_new_data.wdata  = alu_result;
`ifdef SIMU
        wbu_new_data.Commit      = v.Commit;
        wbu_new_data.Commit.data = alu_result;
        wbu_new_data.Commit.rd   = v.ard;
`endif

        // MUL request to the external MUL module (accepted when issue=1).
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
            // the new result are captured on separate data paths: a new
            // result can only arrive while the skid slot is empty (the ALU
            // lane's fu_ready is !skd_WBU_valid), so the old
            // skd-vs-new select mux is redundant and would otherwise sit on
            // the BPU -> ALU -> WBU data path.
            if (xiu_wbu_out) begin
                if (skd_WBU_valid) begin
                    reg_WBU_valid <= 1'b1;
                    reg_WBU_data  <= skd_WBU_data;
                    skd_WBU_valid <= wbu_new_valid;
                    if (wbu_new_valid) skd_WBU_data <= wbu_new_data;
                end
                else begin
                    reg_WBU_valid <= wbu_new_valid;
                    if (wbu_new_valid) reg_WBU_data <= wbu_new_data;
                    skd_WBU_valid <= 1'b0;
                end
            end
            else if (wbu_new_valid) begin
                skd_WBU_valid <= 1'b1;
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
