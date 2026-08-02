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

    // BSE
    output logic     ISU_BSE_valid,
    output ISU_LSU_t ISU_BSE_data,
    input  logic     BSE_ISU_ready,

    // EXT
    output logic     ISU_EXT_valid,
    output ISU_LSU_t ISU_EXT_data,
    input  logic     EXT_ISU_ready,

    // URT
    output logic     ISU_URT_valid,
    output ISU_LSU_t ISU_URT_data,
    input  logic     URT_ISU_ready,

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

    logic             bju_flush;
    PC_t              bju_PC_src;
    PC_t              bju_PC_add;
    logic      [20:0] imm;
    data_t            imm_low;
    data_t            imm_high;
    data_t            exec_src1;
    data_t            exec_src2;
    waddr_t           mem_addr;
    addr_dom_t        mem_dom;
    logic             mem_ready;

`ifdef SIMU
    // Architectural metadata follows the instruction through every execution
    // path. The result-producing unit updates data; a direct memory unit
    // updates the memory fields.
    Commit_t Commit;
`endif

    always_comb begin
        BJU_IFU_data = '0;
        ISU_ALU_data = '0;
        ISU_MUL_data = '0;
        ISU_BSE_data = '0;
        ISU_EXT_data = '0;
        ISU_URT_data = '0;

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

        mem_addr = Rsrc1[ADDR_H:0] + imm_low[ADDR_H:0];
        mem_dom  = mem_addr[ADDR_DOM_H:ADDR_DOM_L];
        unique0 case (mem_dom)
            BAS_DOM: mem_ready = BSE_ISU_ready;
            EXT_DOM: mem_ready = EXT_ISU_ready;
            URT_DOM: mem_ready = URT_ISU_ready;
            default: mem_ready = 1'b0;
        endcase

        bju_flush  = Fu == FuBju && (OpSub[2] || ~|(Rsrc1 ^ Rsrc2));
        bju_PC_src = OpSub[2] ? Rsrc1[22:2] : {PC[22:17], 15'b0};
        bju_PC_add = imm;

`ifdef SIMU
        // For a redirected control transfer, NPC is the resolved target.  For
        // all other instructions IFU already supplied the predicted/sequential
        // architectural next PC.
        if (bju_flush) begin
            Commit.NPC = pc_ext(bju_PC_src + bju_PC_add);
        end
`endif

        GR_rs1_valid = rs1 == 0 || WBU_bypass_rs1 ? 1 : (ISU_GPR_state[rs1] == WBU_GPR_state[rs1]);
        GR_rs2_valid = rs2 == 0 || WBU_bypass_rs2 ? 1 : (ISU_GPR_state[rs2] == WBU_GPR_state[rs2]);
        GR_rd_ready  = rd == 0 || WBU_bypass_rd ? 1 : (ISU_GPR_state[rd] == WBU_GPR_state[rd]);
        GR_ok        = GR_rs1_valid && GR_rs2_valid && GR_rd_ready;

        Fu_ready = ((Fu == FuAlu || Fu == FuBju) && ALU_ISU_ready) || (Fu == FuLsu && mem_ready) ||
            (Fu == FuMul && MUL_ISU_ready);
        src_ready = !rst && reg_state == WORKING && IFU_ISU_valid;

        out_shake = src_ready && GR_ok && Fu_ready;

        ISU_GPR_state_wen   = reg_state == INITIAL ? 1 : out_shake && rd != 0;
        ISU_GPR_state_waddr = reg_state == INITIAL ? init_counter : rd;
        ISU_GPR_state_wdata = reg_state == INITIAL ? 0 : ~ISU_GPR_state[ISU_GPR_state_waddr];

        WBU_GPR_state_wen   = reg_state == INITIAL ? 1 : WBU_valid && WBU_rd != 0;
        WBU_GPR_state_waddr = reg_state == INITIAL ? init_counter : WBU_rd;
        WBU_GPR_state_wdata = reg_state == INITIAL ? 0 : ~WBU_GPR_state[WBU_GPR_state_waddr];

        ISU_ALU_valid = src_ready && GR_ok && (Fu == FuAlu || Fu == FuBju);
        ISU_MUL_valid = src_ready && GR_ok && Fu == FuMul;
        ISU_BSE_valid = src_ready && GR_ok && Fu == FuLsu && mem_dom == BAS_DOM;
        ISU_EXT_valid = src_ready && GR_ok && Fu == FuLsu && mem_dom == EXT_DOM;
        ISU_URT_valid = src_ready && GR_ok && Fu == FuLsu && mem_dom == URT_DOM;
        ISU_IFU_ready = !rst && reg_state == WORKING && Fu_ready && GR_ok;
        ISU_WBU_ready = !rst && reg_state == WORKING;

        ISU_ALU_data.opalu = Fu == FuBju ? AluAdd : OpAlu_t'(OpSub);
        ISU_ALU_data.src1  = exec_src1;
        ISU_ALU_data.src2  = exec_src2;
        ISU_ALU_data.gr    = rd;

        ISU_MUL_data.src1 = Rsrc1;
        ISU_MUL_data.src2 = Rsrc2;
        ISU_MUL_data.gr   = rd;

        ISU_BSE_data.oplsu = OpLsu_t'(OpSub);
        ISU_BSE_data.addr  = mem_addr;
        ISU_BSE_data.data  = Rsrc2;
        ISU_BSE_data.gr    = rd;
        ISU_EXT_data       = ISU_BSE_data;
        ISU_URT_data       = ISU_BSE_data;

`ifdef SIMU
        if (Fu == FuLsu) begin
            Commit.addr = Rsrc1 + imm_low;
            Commit.len  = OpSub[1] ? 3'd4 : 3'd1;
            Commit.wen  = OpSub[2];
            Commit.sign = OpSub == LsuLdB;
            Commit.data = Rsrc2;
        end

        ISU_ALU_data.Commit = Commit;
        ISU_MUL_data.Commit = Commit;
        ISU_BSE_data.Commit = Commit;
        ISU_EXT_data.Commit = Commit;
        ISU_URT_data.Commit = Commit;
`endif

        BJU_IFU_valid      = bju_flush && out_shake;
        BJU_IFU_data.PCsrc = bju_PC_src;
        BJU_IFU_data.PCadd = bju_PC_add;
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
