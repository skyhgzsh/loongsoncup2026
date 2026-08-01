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

    output logic     ISU_BJU_valid,
    output ISU_BJU_t ISU_BJU_data,
    input  logic     BJU_ISU_ready,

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
    input logic WBU_ISU_valid,
    input WBU_t WBU_ISU_data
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

    PC_t   PC;
    inst_t inst;
    // logic  src1_Rj;
    logic  src2_Rk_Im;
    // logic  dst_Rd;

    logic GR_rs1_valid;
    logic GR_rs2_valid;
    logic GR_rd_ready;
    logic GR_ok;

    gpr_t       rs1;
    gpr_t       rs2;
    gpr_t       rd;
    logic [2:0] OpSub;
    Fu_t        Fu;
    logic       Fu_ready;
    logic       src_ready;

    logic ISU_GPR_state_wen;
    gpr_t ISU_GPR_state_waddr;
    logic ISU_GPR_state_wdata;
    logic WBU_GPR_state_wen;
    gpr_t WBU_GPR_state_waddr;
    logic WBU_GPR_state_wdata;

    data_t Rsrc1, Rsrc2;

    logic  bju_flush;
    PC_t   bju_PC_src;
    PC_t   bju_PC_add;
    data_t bju_data_src;
    data_t imm;

`ifdef SIMU
    // Architectural metadata follows the instruction through every execution
    // path.  The result-producing unit updates data; LSU updates memory fields.
    Commit_t Commit;
`endif

    always_comb begin
        BJU_IFU_data = '0;
        ISU_BJU_data = '0;
        ISU_ALU_data = '0;
        ISU_MUL_data = '0;
        ISU_LSU_data = '0;

        PC   = IFU_ISU_data.PC;
        inst = IFU_ISU_data.inst;
        rs1  = IFU_ISU_data.rs1;
        rs2  = IFU_ISU_data.rs2;
        rd   = IFU_ISU_data.rd;

`ifdef SIMU
        Commit    = IFU_ISU_data.Commit;
        Commit.rd = rd;
`endif

        src2_Rk_Im = IFU_ISU_data.src2_Rk_Im;

        WBU_valid = WBU_ISU_valid;
        WBU_rd    = WBU_ISU_data.gr;
        WBU_data  = WBU_ISU_data.data;

        Rsrc1 = rs1 == 0 ? 0 : reg_GPR[rs1];
        Rsrc2 = rs2 == 0 ? 0 : reg_GPR[rs2];

        OpSub = inst[24:22];
        Fu    = FuBju;

        bju_flush    = 0;
        bju_PC_src   = PC;
        bju_PC_add   = 1;
        bju_data_src = pc_ext(PC);
        imm          = 4;

        unique case (Cate_t'(inst[28:25])) inside
            AluReg: begin
                Fu = FuAlu;
            end
            AluImm: begin
                Fu = FuAlu;
                unique case (OpAlu_t'(OpSub)) inside
                    AluAdd, AluSub, AluSlt:                 imm = {{20{inst[21]}}, inst[21:10]};
                    AluAnd, AluBor, AluXor, AluSll, AluSrl: imm = {20'b0, inst[21:10]};
                endcase
            end
            LduStu: begin
                if (inst[24]) begin  // store
                    imm = {{20{inst[21]}}, inst[21:15], inst[4:0]};
                end
                else begin
                    imm = {{20{inst[21]}}, inst[21:10]};
                end
                Fu = FuLsu;
            end
            LudMul: begin
                Fu = FuMul;
            end
            JpILk0, JpILk1: begin  // B/BL
            end
            JpRLk0, JpRLk1: begin  // JIRL
                bju_flush  = 1;
                bju_PC_src = Rsrc1[22:2];
                bju_PC_add = {{6{inst[25]}}, inst[24:10]};
            end
            BeqKp0, BeqAd1, BeqSb1: begin
                bju_flush  = ~|(Rsrc1 ^ Rsrc2);
                bju_PC_src = {PC[22:17], 15'b0};
                bju_PC_add = {{5{inst[26]}}, inst[25], inst[24:15], inst[4:0]};
            end
            BneKp0, BneAd1, BneSb1: begin
                bju_flush  = ~|(Rsrc1 ^ Rsrc2);
                bju_PC_add = 1;
            end
            LoadHi: begin
                bju_data_src = 0;
                imm          = {inst[24:5], 12'b0};
            end
            PcAdHi: begin
                imm = {inst[24:5], 12'b0};
            end
        endcase

`ifdef SIMU
        // For a redirected control transfer, NPC is the resolved target.  For
        // all other instructions IFU already supplied the predicted/sequential
        // architectural next PC.
        if (bju_flush) begin
            Commit.NPC = pc_ext(bju_PC_src + bju_PC_add);
        end
`endif

        GR_rs1_valid = rs1 == 0 ? 1 : (ISU_GPR_state[rs1] == WBU_GPR_state[rs1]);
        GR_rs2_valid = rs2 == 0 ? 1 : (ISU_GPR_state[rs2] == WBU_GPR_state[rs2]);
        GR_rd_ready  = rd == 0 ? 1 : (ISU_GPR_state[rd] == WBU_GPR_state[rd]);
        GR_ok        = GR_rs1_valid && GR_rs2_valid && GR_rd_ready;

        Fu_ready = (Fu == FuAlu && ALU_ISU_ready) || (Fu == FuLsu && LSU_ISU_ready) || (Fu == FuBju && BJU_ISU_ready) ||
            (Fu == FuMul && MUL_ISU_ready);
        src_ready = !rst && reg_state == WORKING && IFU_ISU_valid;

        out_shake = src_ready && GR_ok && Fu_ready;

        ISU_GPR_state_wen   = reg_state == INITIAL ? 1 : out_shake && rd != 0;
        ISU_GPR_state_waddr = reg_state == INITIAL ? init_counter : rd;
        ISU_GPR_state_wdata = reg_state == INITIAL ? 0 : ~ISU_GPR_state[ISU_GPR_state_waddr];

        WBU_GPR_state_wen   = reg_state == INITIAL ? 1 : WBU_valid && WBU_rd != 0;
        WBU_GPR_state_waddr = reg_state == INITIAL ? init_counter : WBU_rd;
        WBU_GPR_state_wdata = reg_state == INITIAL ? 0 : ~WBU_GPR_state[WBU_GPR_state_waddr];

        ISU_BJU_valid = src_ready && GR_ok && Fu == FuBju;
        ISU_ALU_valid = src_ready && GR_ok && Fu == FuAlu;
        ISU_MUL_valid = src_ready && GR_ok && Fu == FuMul;
        ISU_LSU_valid = src_ready && GR_ok && Fu == FuLsu;
        ISU_IFU_ready = !rst && reg_state == WORKING && Fu_ready && GR_ok;

        ISU_BJU_data.gr   = rd;
        ISU_BJU_data.src1 = bju_data_src;
        ISU_BJU_data.src2 = imm;

        ISU_ALU_data.opalu = OpAlu_t'(OpSub);
        ISU_ALU_data.src1  = Rsrc1;
        ISU_ALU_data.src2  = src2_Rk_Im ? Rsrc2 : imm;
        ISU_ALU_data.gr    = rd;

        ISU_MUL_data.src1 = Rsrc1;
        ISU_MUL_data.src2 = Rsrc2;
        ISU_MUL_data.gr   = rd;

        ISU_LSU_data.oplsu = OpLsu_t'(OpSub);
        ISU_LSU_data.addr  = Rsrc1[ADDR_H:0] + imm[ADDR_H:0];
        ISU_LSU_data.data  = Rsrc2;
        ISU_LSU_data.gr    = rd;

`ifdef SIMU
        if (Fu == FuLsu) begin
            Commit.addr = Rsrc1 + imm;
            Commit.len  = OpSub[1] ? 3'd4 : 3'd1;
            Commit.wen  = OpSub[2];
            Commit.sign = OpSub == LsuLdB;
            Commit.data = Rsrc2;
        end

        ISU_BJU_data.Commit = Commit;
        ISU_ALU_data.Commit = Commit;
        ISU_MUL_data.Commit = Commit;
        ISU_LSU_data.Commit = Commit;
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
