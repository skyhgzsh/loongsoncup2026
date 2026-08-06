`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module ISU (
    input logic clk,
    input logic rst,

    // IFU
    input  logic     IFU_ISU_valid,
    input  IFU_ISU_t IFU_ISU_data,
    output logic     ISU_IFU_ready,

    // BJU
    output logic     BJU_IFU_valid,
    output BJU_IFU_t BJU_IFU_data,

    // ALU
    output logic     ISU_ALU_valid,
    output ISU_ALU_t ISU_ALU_data,
    input  logic     ALU_ISU_ready,

    // MUL
    output logic     ISU_MUL_valid,
    output ISU_MUL_t ISU_MUL_data,
    input  logic     MUL_ISU_ready,

    // LSU
    output logic     ISU_LSU_valid,
    output ISU_LSU_t ISU_LSU_data,
    input  logic     LSU_ISU_ready,

    // WBU
    input  logic WBU_ISU_valid,
    input  WBU_t WBU_ISU_data,
    output logic ISU_WBU_ready
);

    logic out_shake;

    (* ram_style = "distributed" *) data_t reg_GPR[GPR_CNT-1:1];

    (* ram_style = "distributed" *)logic ISU_GPR_state[GPR_CNT-1:0];
    (* ram_style = "distributed" *)logic WBU_GPR_state[GPR_CNT-1:0];

    typedef enum logic {
        INITIAL,
        WORKING
    } state_t;

    state_t reg_state;
    gpr_t   init_counter;

    logic  WBU_valid;
    gpr_t  WBU_rd;
    data_t WBU_data;

    PC_t PC;

    logic GR_rs1_valid;
    logic GR_rs2_valid;
    logic GR_rd_ready;
    logic GR_ok;

    gpr_t        rs1;
    gpr_t        rs2;
    gpr_t        rd;
    src1_t       src1_type;
    src2_t       src2_type;
    logic  [2:0] OpSub;
    Fu_t         Fu;
    logic        Fu_ready;
    logic        src_ready;

    logic ISU_GPR_state_wen;
    gpr_t ISU_GPR_state_waddr;
    logic ISU_GPR_state_wdata;
    logic WBU_GPR_state_wen;
    gpr_t WBU_GPR_state_waddr;
    logic WBU_GPR_state_wdata;

    data_t Rsrc1, Rsrc2;
    logic WBU_bypass_rs1;
    logic WBU_bypass_rs2;
    logic WBU_bypass_rd;

    PC_t          bju_PC_src;
    PC_t          bju_PC_add;
    logic  [20:0] imm;
    data_t        imm_low;
    data_t        imm_high;
    data_t        exec_src1;
    data_t        exec_src2;

`ifdef SIMU
    // Architectural metadata follows the instruction through every execution
    // path.  The result-producing unit updates data; LSU updates memory fields.
    Commit_t Commit;
`endif

    always_comb begin
        BJU_IFU_data = '0;
        ISU_ALU_data = '0;
        ISU_MUL_data = '0;
        ISU_LSU_data = '0;

        PC        = IFU_ISU_data.PC;
        rs1       = IFU_ISU_data.rs1;
        rs2       = IFU_ISU_data.rs2;
        rd        = IFU_ISU_data.rd;
        src1_type = IFU_ISU_data.src1_type;
        src2_type = IFU_ISU_data.src2_type;
        Fu        = IFU_ISU_data.Fu;
        OpSub     = IFU_ISU_data.OpSub;
        imm       = IFU_ISU_data.imm;

`ifdef SIMU
        Commit    = IFU_ISU_data.Commit;
        Commit.rd = rd;
`endif

        WBU_valid = WBU_ISU_valid;
        WBU_rd    = WBU_ISU_data.gr;
        WBU_data  = WBU_ISU_data.data;

        // WBU is now one registered stage away from ISU.  Forward its
        // completion directly into the operand and scoreboard checks so the
        // extra cycle does not create a false RAW/WAW stall.
        WBU_bypass_rs1 = WBU_valid && WBU_rd == rs1;
        WBU_bypass_rs2 = WBU_valid && WBU_rd == rs2;
        WBU_bypass_rd  = WBU_valid && WBU_rd == rd;

        Rsrc1 = rs1 == 0 ? 0 : WBU_bypass_rs1 ? WBU_data : reg_GPR[rs1];
        Rsrc2 = rs2 == 0 ? 0 : WBU_bypass_rs2 ? WBU_data : reg_GPR[rs2];

        imm_low  = {{11{imm[20]}}, imm};
        imm_high = {imm[19:0], 12'b0};

        exec_src1 = '0;
        unique case (src1_type)
            S1_Rs1: exec_src1 = Rsrc1;
            S1_PC:  exec_src1 = pc_ext(PC);
        endcase

        exec_src2 = '0;
        unique case (src2_type)
            S2_Rs2:  exec_src2 = Rsrc2;
            S2_4:    exec_src2 = 4;
            S2_ImmL: exec_src2 = imm_low;
            S2_ImmH: exec_src2 = imm_high;
        endcase

        bju_PC_src = OpSub[2] ? Rsrc1[22:2] : {PC[22:17], 15'b0};
        bju_PC_add = imm;

        GR_rs1_valid = rs1 == 0 || WBU_bypass_rs1 ? 1 : (ISU_GPR_state[rs1] == WBU_GPR_state[rs1]);
        GR_rs2_valid = rs2 == 0 || WBU_bypass_rs2 ? 1 : (ISU_GPR_state[rs2] == WBU_GPR_state[rs2]);
        GR_rd_ready  = rd == 0 || WBU_bypass_rd ? 1 : (ISU_GPR_state[rd] == WBU_GPR_state[rd]);
        GR_ok        = GR_rs1_valid && GR_rs2_valid && GR_rd_ready;

        Fu_ready = ((Fu == FuAlu || Fu == FuBju) && ALU_ISU_ready) || (Fu == FuLsu && LSU_ISU_ready) ||
            (Fu == FuMul && MUL_ISU_ready);
        src_ready = !rst && reg_state == WORKING && IFU_ISU_valid;

        // ALU may issue while rs1/rs2 are still in flight; the ALU resolves
        // those operands through its internal WBU bypass.  BJU must keep the
        // full GR_ok because its taken/not-taken decision is made in ISU
        // from Rsrc1/Rsrc2.  MUL/LSU also keep GR_ok.
        out_shake = src_ready && Fu_ready &&
                    ((Fu == FuAlu) ? GR_rd_ready : GR_ok);

        ISU_GPR_state_wen   = reg_state == INITIAL ? 1 : out_shake && rd != 0;
        ISU_GPR_state_waddr = reg_state == INITIAL ? init_counter : rd;
        ISU_GPR_state_wdata = reg_state == INITIAL ? 0 : ~ISU_GPR_state[ISU_GPR_state_waddr];

        WBU_GPR_state_wen   = reg_state == INITIAL ? 1 : WBU_valid && WBU_rd != 0;
        WBU_GPR_state_waddr = reg_state == INITIAL ? init_counter : WBU_rd;
        WBU_GPR_state_wdata = reg_state == INITIAL ? 0 : ~WBU_GPR_state[WBU_GPR_state_waddr];

        ISU_ALU_valid = src_ready &&
                        ((Fu == FuAlu) ? GR_rd_ready : GR_ok) &&
                        (Fu == FuAlu || Fu == FuBju);
        ISU_MUL_valid = src_ready && GR_ok && Fu == FuMul;
        ISU_LSU_valid = src_ready && GR_ok && Fu == FuLsu;
        ISU_IFU_ready = !rst && reg_state == WORKING && Fu_ready &&
                        ((Fu == FuAlu) ? GR_rd_ready : GR_ok);
        ISU_WBU_ready = !rst && reg_state == WORKING;

        ISU_ALU_data.opalu = Fu == FuBju ? AluAdd : OpAlu_t'(OpSub);
        ISU_ALU_data.src1  = exec_src1;
        ISU_ALU_data.src2  = exec_src2;
        ISU_ALU_data.gr    = rd;
        ISU_ALU_data.rs1   = rs1;
        ISU_ALU_data.rs2   = rs2;
        ISU_ALU_data.rs1_valid =
            (src1_type != S1_Rs1) || (rs1 == 0) || WBU_bypass_rs1 || GR_rs1_valid;
        ISU_ALU_data.rs2_valid =
            (src2_type != S2_Rs2) || (rs2 == 0) || WBU_bypass_rs2 || GR_rs2_valid;

        ISU_MUL_data.src1 = Rsrc1;
        ISU_MUL_data.src2 = Rsrc2;
        ISU_MUL_data.gr   = rd;

        ISU_LSU_data.oplsu = OpLsu_t'(OpSub);
        ISU_LSU_data.addr  = Rsrc1[ADDR_H:0] + imm_low[ADDR_H:0];
        ISU_LSU_data.data  = Rsrc2;
        ISU_LSU_data.gr    = rd;

`ifdef SIMU
        if (Fu == FuLsu) begin
            Commit.addr = Rsrc1 + imm_low;
            Commit.len  = OpSub[1] ? 3'd4 : 3'd1;
            Commit.wen  = OpSub[2];
            Commit.sign = OpSub == LsuLdB;
            Commit.data = Rsrc2;
        end

        // Resolve NPC before Commit is copied into the FU bundles.  This is
        // the same taken-branch predicate as the CPU-side redirect check
        // bju_ifu_valid && (flush_bne || flush_jrl); BJU_IFU_valid itself is
        // assigned later in this block, so keep the equivalent expression.
        if (Fu == FuBju && out_shake &&
            (OpSub[2] || ~|(Rsrc1 ^ Rsrc2))) begin
            Commit.NPC = pc_ext(bju_PC_src + bju_PC_add);
        end

        ISU_ALU_data.Commit = Commit;
        ISU_MUL_data.Commit = Commit;
        ISU_LSU_data.Commit = Commit;
`endif

        BJU_IFU_valid          = Fu == FuBju && out_shake;
        BJU_IFU_data.flush_jrl = OpSub[2];
        BJU_IFU_data.flush_bne = ~|(Rsrc1 ^ Rsrc2);
        BJU_IFU_data.PCsrc     = bju_PC_src;
        BJU_IFU_data.PCadd     = bju_PC_add;
`ifdef SIMU
        BJU_IFU_data.Commit      = '0;
        BJU_IFU_data.Commit.cntr = Commit.cntr + 1'b1;
        BJU_IFU_data.Commit.PC   = pc_ext(bju_PC_src + bju_PC_add);
`endif
    end

    always_ff @(posedge clk) begin
        if (ISU_GPR_state_wen) begin
            ISU_GPR_state[ISU_GPR_state_waddr] <= ISU_GPR_state_wdata;
        end

        if (WBU_GPR_state_wen) begin
            WBU_GPR_state[WBU_GPR_state_waddr] <= WBU_GPR_state_wdata;
        end

        if (WBU_valid && WBU_rd != 0) begin
            reg_GPR[WBU_rd] <= WBU_data;
        end

        if (rst) begin
            reg_state    <= INITIAL;
            init_counter <= '0;
        end
        else begin
            init_counter <= init_counter + 1'b1;

            if (init_counter == gpr_t'(GPR_CNT - 1)) begin
                reg_state <= WORKING;
            end
        end
    end

endmodule
