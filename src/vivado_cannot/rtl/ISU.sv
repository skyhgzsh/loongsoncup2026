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
    output logic    ISU_IFU_valid,
    output BUS_PC_t ISU_IFU_data,

    // SKD interface
    output logic   ISU_SKD_valid,
    output GPR_W_t ISU_SKD_data,
    input  logic   SKD_ISU_ready,

    input  logic   SKD_ISU_valid,
    input  GPR_W_t SKD_ISU_data,
    output logic   ISU_SKD_ready,

    // MUL interface
    output logic     ISU_MUL_valid,
    output ISU_MUL_t ISU_MUL_data,
    input  logic     MUL_ISU_ready,

    input  logic   MUL_ISU_valid,
    input  GPR_W_t MUL_ISU_data,
    output logic   ISU_MUL_ready,

    // BSE interface
    output logic     ISU_BSE_valid,
    output MEM_req_t ISU_BSE_data,
    input  logic     BSE_ISU_ready,

    input  logic   BSE_ISU_valid,
    input  GPR_W_t BSE_ISU_data,
    output logic   ISU_BSE_ready,

    // EXT interface
    output logic     ISU_EXT_valid,
    output MEM_req_t ISU_EXT_data,
    input  logic     EXT_ISU_ready,

    input  logic   EXT_ISU_valid,
    input  GPR_W_t EXT_ISU_data,
    output logic   ISU_EXT_ready,

    // URT interface
    output logic     ISU_URT_valid,
    output MEM_req_t ISU_URT_data,
    input  logic     URT_ISU_ready,

    input  logic   URT_ISU_valid,
    input  GPR_W_t URT_ISU_data,
    output logic   ISU_URT_ready
);

    //==========================================================================
    // Decode
    //==========================================================================

    inst_t inst;
    PC_t   PC;
    gpr_t  ri;
    gpr_t  rj;
    gpr_t  rk;
    OP_t   op;
    src_t  src;
    data_t imm;

    logic isJIRL;

    always_comb begin
        inst = IFU_ISU_data.inst;
        PC   = IFU_ISU_data.PC;

        isJIRL = 0;

        ri  = inst[4:0];
        rj  = inst[9:5];
        rk  = inst[14:10];
        op  = OP_t'('x);
        src = src_t'('x);
        imm = 'x;
        priority case (inst) inside
            ICP_DOP: begin
                op  = OP_t'(inst[21:17]);
                src = src_t'(inst[16:15]);
                imm = {27'bx, rk};
            end
            ICP_SOP: begin
                op = OP_t'(inst[26:22]);
                unique case (op) inside
                    OP_ADD, OP_SUB, OP_MUL, OP_LDB, OP_LDW: begin
                        src = src_Im_Rj_Rd;
                        imm = {{20{inst[21]}}, inst[21:10]};
                    end
                    OP_AND, OP_BOR, OP_XOR: begin
                        src = src_Im_Rj_Rd;
                        imm = {20'b0, inst[21:10]};
                    end
                    OP_SLL, OP_SRL: begin
                        src = src_Im_Rj_Rd;
                        imm = {27'bx, rk};
                    end
                    OP_STB, OP_STW: begin
                        src = src_Rk_Rj_St;
                        imm = {{20{inst[21]}}, inst[21:15], inst[4:0]};
                    end
                    OP_NUL: begin
                        src = src_t'('x);
                        imm = 'x;
                    end
                endcase
            end
            ICP_JRL: begin
                op     = OP_ADD;
                src    = src_Im_PC_Rd;
                isJIRL = 1;
                imm    = 4;
            end
            ICP_BIL: begin
                op  = OP_ADD;
                src = src_Im_PC_Rd;
                imm = 4;
            end
            ICP_LUI: begin
                op  = OP_NUL;  // PS2
                src = src_Im_PC_Rd;
                imm = {inst[9:5], inst[24:10], 12'b0};
            end
            ICP_BEQ: begin  // St with NUL op will send to NUL
                op  = OP_NUL;
                src = src_Rk_Rj_St;
                imm = 'x;
            end
            ICP_PAI: begin
                op  = OP_ADD;  // PS2
                src = src_Im_PC_Rd;
                imm = {inst[9:5], inst[24:10], 12'b0};
            end
            ICP_BNE: begin
                op  = OP_NUL;
                src = src_Rk_Rj_St;
                imm = 'x;
            end
        endcase
    end

    //==========================================================================
    // GPR
    //==========================================================================

    data_t               reg_GPR       [GPR_CNT-1:1];
    logic  [GPR_CNT-1:1] reg_GPR_valid;

    logic  WBU_valid;
    gpr_t  WBU_rd;
    data_t WBU_data;

    // `ri` is the low five-bit field of the compressed instruction.  It is
    // an architectural destination only for the *_Rd source forms; stores
    // and conditional branches repurpose that field.  Keep the selected
    // architectural destination separate so every consumer agrees on it.
    gpr_t rd;

    logic shake_OUT;
    logic fire;
    logic rd_used;

    logic [GPR_CNT-1:0] wbu_GPR_valid;
    logic [GPR_CNT-1:0] use_GPR_valid;
    logic [GPR_CNT-1:1] nxt_GPR_valid;

    always_comb begin
        unique case (src)
            src_Rk_Rj_Rd, src_Im_Rj_Rd, src_Im_PC_Rd: rd = ri;
            default:                                  rd = '0;
        endcase
    end

    always_ff @(posedge clk) begin
        if (WBU_valid && WBU_rd != 0) reg_GPR[WBU_rd] <= WBU_data;
    end

    always_comb begin
        // `fire` is the accepted IDU instruction; store/branch forms do not
        // reserve a destination GPR.  Allocation wins over same-cycle WBU,
        // so a newly issued writer keeps its scoreboard bit invalid.
        fire    = shake_OUT;
        rd_used = rd != 0;

        wbu_GPR_valid = {{(GPR_CNT - 1) {1'b0}}, WBU_valid} << WBU_rd;
        use_GPR_valid = ~({{(GPR_CNT - 1) {1'b0}}, fire && rd_used} << rd);

        nxt_GPR_valid = ((reg_GPR_valid | wbu_GPR_valid[GPR_CNT-1:1]) & use_GPR_valid[GPR_CNT-1:1]) |
            {GPR_CNT - 1{rst}};
    end

    always_ff @(posedge clk) begin : GPR_valid_ff
        reg_GPR_valid <= nxt_GPR_valid;
    end

    logic  Rsrc1_valid;
    data_t Rsrc1_data;

    logic  Rsrc2_valid;
    data_t Rsrc2_data;

    logic rd_ready;

    logic GR_ready;

    data_t Src1;
    data_t Src2;

`ifdef SIMU
    Commit_t Commit;
`endif

    always_comb begin
        // No WBU-to-IDU bypass: a dependent instruction waits until the
        // writeback edge has updated both the register file and its scoreboard
        // bit, then issues with the registered source value on the next cycle.
        Rsrc1_valid = rj == 0 ? 1 : reg_GPR_valid[rj];
        Rsrc1_data  = rj == 0 ? 0 : reg_GPR[rj];

        Rsrc2_valid = rk == 0 ? 1 : reg_GPR_valid[rk];
        Rsrc2_data  = rk == 0 ? 0 : reg_GPR[rk];

        // A store/branch has rd == 0, so it must not acquire a false
        // dependency on the compressed instruction's low five-bit field.
        rd_ready = rd == 0 ? 1 : reg_GPR_valid[rd];

        unique case (src)
            src_Rk_Rj_Rd: begin
                GR_ready = Rsrc2_valid && Rsrc1_valid && rd_ready;
                Src1     = Rsrc1_data;
                Src2     = Rsrc2_data;
            end
            src_Im_Rj_Rd: begin
                GR_ready = Rsrc1_valid && rd_ready;
                Src1     = Rsrc1_data;
                Src2     = imm;
            end
            src_Rk_Rj_St: begin
                GR_ready = Rsrc2_valid && Rsrc1_valid;
                Src1     = Rsrc1_data;
                Src2     = Rsrc2_data;
            end
            src_Im_PC_Rd: begin
                GR_ready = rd_ready && (!isJIRL || Rsrc1_valid);
                Src1     = pc_ext(PC);
                Src2     = imm;
            end
        endcase

    end

    //==========================================================================
    // BJU
    //==========================================================================

    logic flush_valid;
    PC_t  flush_NPC;

    always_comb begin

        flush_valid = redirect_flush(inst, Rsrc1_data, Rsrc2_data);
        flush_NPC   = redirect_NPC(inst, PC, Rsrc1_data);

        ISU_IFU_valid        = shake_OUT && flush_valid;
        ISU_IFU_data.real_PC = flush_NPC;

`ifdef SIMU
        Commit     = IFU_ISU_data.Commit;
        Commit.rd  = rd;
        Commit.NPC = flush_valid ? pc_ext(flush_NPC) : IFU_ISU_data.Commit.NPC;

        ISU_IFU_data.Commit      = '0;
        ISU_IFU_data.Commit.PC   = pc_ext(flush_NPC);
        ISU_IFU_data.Commit.cntr = Commit.cntr + 1;
`endif
    end

    //==========================================================================
    // LSU
    //==========================================================================

    logic FU_LSU;

    logic [ADDR_SUB_H:0] addr_sub;

    logic [ 10:0] Rsrc1_l;
    logic [ 10:0] waddr_l;
    logic         waddr_l_carry;
    logic [21:11] Rsrc1_m;
    logic [21:11] Rsrc1_m_a1;
    logic [21:11] Rsrc1_m_s1;
    logic         Rsrc1_m_all0;
    logic         Rsrc1_m_all1;
    logic [21:11] waddr_m;
    logic [24:22] Rsrc1_h;
    logic         Rsrc_ha1;
    logic         Rsrc_hs1;

    logic FU_BSE;
    logic FU_EXT;
    logic FU_URT;

    logic     ISU_MEM_valid;
    MEM_req_t ISU_MEM_data;
    logic     MEM_ISU_ready;

    logic shake_LSU;

    always_comb begin
        FU_LSU        = OP_dom_t'(op[4:3]) == DOM_LSU;
        ISU_MEM_valid = !rst && IFU_ISU_valid && GR_ready && FU_LSU;

        {Rsrc1_h, Rsrc1_m, Rsrc1_l} = Rsrc1_data[ADDR_H:0];
        {waddr_l_carry, waddr_l}    = Rsrc1_l + imm[10:0];

        Rsrc1_m_a1 = Rsrc1_m + 1;
        Rsrc1_m_s1 = Rsrc1_m - 1;

        Rsrc1_m_all0 = ~|Rsrc1_m;
        Rsrc1_m_all1 = &Rsrc1_m;

        waddr_m = waddr_l_carry ? (imm[11] ? Rsrc1_m : Rsrc1_m_a1) : (imm[11] ? Rsrc1_m_s1 : Rsrc1_m);

        addr_sub = {waddr_m, waddr_l};
        Rsrc_ha1 = Rsrc1_m_all1 && !imm[11] && waddr_l_carry;
        Rsrc_hs1 = Rsrc1_m_all0 && imm[11] && !waddr_l_carry;

        FU_BSE = Rsrc1_h == 3'b111 || (Rsrc1_h == 3'b000 && !Rsrc_ha1) || (Rsrc1_h == 3'b001 && Rsrc_hs1);
        FU_EXT = Rsrc1_h == 3'b010 || (Rsrc1_h == 3'b000 && Rsrc_ha1) || (Rsrc1_h == 3'b001 && !Rsrc_hs1);
        FU_URT = Rsrc1_h == 3'b011 || Rsrc1_h[24:23] == 2'b10;

        ISU_MEM_data.addr  = addr_sub[ADDR_SUB_H:ADDR_SUB_L];
        ISU_MEM_data.extra = rd;
        ISU_MEM_data.strb  = op[1] ? 4'b1111 : 4'b1 << addr_sub[1:0];
        ISU_MEM_data.sign  = 1;
        ISU_MEM_data.wdata = Rsrc2_data << {addr_sub[1:0], 3'b0};
        ISU_MEM_data.wen   = op[2];

`ifdef SIMU
        ISU_MEM_data.Commit      = Commit;
        ISU_MEM_data.Commit.addr = Rsrc1_data + imm;
        ISU_MEM_data.Commit.len  = op[1] ? 4 : 1;
        ISU_MEM_data.Commit.wen  = op[2];
        ISU_MEM_data.Commit.sign = 1;
        ISU_MEM_data.Commit.data = Rsrc2_data;
`endif

        ISU_BSE_valid = ISU_MEM_valid && FU_BSE;
        ISU_EXT_valid = ISU_MEM_valid && FU_EXT;
        ISU_URT_valid = ISU_MEM_valid && FU_URT;

        ISU_BSE_data = ISU_MEM_data;
        ISU_EXT_data = ISU_MEM_data;
        ISU_URT_data = ISU_MEM_data;

        MEM_ISU_ready = (FU_BSE && BSE_ISU_ready) || (FU_EXT && EXT_ISU_ready) || (FU_URT && URT_ISU_ready);
        shake_LSU     = ISU_MEM_valid && MEM_ISU_ready;

    end

    //==========================================================================
    // Mul
    //==========================================================================

    logic FU_MUL;

    logic shake_MUL;

    always_comb begin
        FU_MUL = OP_dom_t'(op[4:3]) == DOM_MUL && rd != 0;

        ISU_MUL_data.src1 = Rsrc1_data;
        ISU_MUL_data.src2 = Rsrc2_data;
        ISU_MUL_data.rd   = rd;

`ifdef SIMU
        ISU_MUL_data.Commit = Commit;
`endif

        ISU_MUL_valid = !rst && IFU_ISU_valid && GR_ready && FU_MUL;
        shake_MUL     = ISU_MUL_valid && MUL_ISU_ready;
    end

    //==========================================================================
    // ALU
    //==========================================================================

    logic  FU_ALU;
    data_t res;

    logic shake_ALU;

    always_comb begin
        FU_ALU = OP_dom_t'(op[4:3]) == DOM_ALU && rd != 0;

        unique case (ALU_OP_t'(op[2:0]))
            ALU_PS2: res = Src2;
            ALU_ADD: res = Src1 + Src2;
            ALU_SUB: res = Src1 - Src2;
            ALU_AND: res = Src1 & Src2;
            ALU_BOR: res = Src1 | Src2;
            ALU_XOR: res = Src1 ^ Src2;
            ALU_SLL: res = Src1 << Src2[4:0];
            ALU_SRL: res = Src1 >> Src2[4:0];
        endcase

        ISU_SKD_data.data = res;
        ISU_SKD_data.rd   = rd;

        ISU_SKD_valid = !rst && IFU_ISU_valid && GR_ready && FU_ALU;
        shake_ALU     = ISU_SKD_valid && SKD_ISU_ready;

`ifdef SIMU
        ISU_SKD_data.Commit      = Commit;
        ISU_SKD_data.Commit.data = res;
`endif
    end

    //==========================================================================
    // NUL
    //==========================================================================

    logic FU_NUL;
    logic shake_NUL;

    always_comb begin
        FU_NUL    = (OP_dom_t'(op[4:3]) == DOM_ALU || OP_dom_t'(op[4:3]) == DOM_MUL) && rd == 0;
        shake_NUL = !rst && IFU_ISU_valid && GR_ready && FU_NUL;  // Dont care GR

        shake_OUT = shake_ALU || shake_LSU || shake_MUL || shake_NUL;

        ISU_IFU_ready = shake_OUT;
    end

    //==========================================================================
    // WBU
    //==========================================================================

    logic   cmp_MUL_URT;
    logic   valid_MUL_URT;
    GPR_W_t data_MUL_URT;
    logic   cmp_ALU_MUL;
    logic   valid_ALU_MUL;
    GPR_W_t data_ALU_MUL;
    logic   cmp_EXT_BSE;
    logic   valid_EXT_BSE;
    GPR_W_t data_EXT_BSE;
    logic   cmp_EXT_ALU;
    logic   valid_EXT_ALU;
    GPR_W_t data_EXT_ALU;

    always_comb begin
        cmp_MUL_URT   = MUL_ISU_valid;
        valid_MUL_URT = cmp_MUL_URT ? MUL_ISU_valid : URT_ISU_valid;
        data_MUL_URT  = cmp_MUL_URT ? MUL_ISU_data : URT_ISU_data;

        cmp_ALU_MUL   = SKD_ISU_valid;
        valid_ALU_MUL = cmp_ALU_MUL ? SKD_ISU_valid : valid_MUL_URT;
        data_ALU_MUL  = cmp_ALU_MUL ? SKD_ISU_data : data_MUL_URT;

        cmp_EXT_BSE   = EXT_ISU_valid;
        valid_EXT_BSE = cmp_EXT_BSE ? EXT_ISU_valid : BSE_ISU_valid;
        data_EXT_BSE  = cmp_EXT_BSE ? EXT_ISU_data : BSE_ISU_data;

        cmp_EXT_ALU   = valid_EXT_BSE;
        valid_EXT_ALU = cmp_EXT_ALU ? valid_EXT_BSE : valid_ALU_MUL;
        data_EXT_ALU  = cmp_EXT_ALU ? data_EXT_BSE : data_ALU_MUL;

        WBU_valid = valid_EXT_ALU;
        WBU_rd    = data_EXT_ALU.rd;
        WBU_data  = data_EXT_ALU.data;

        ISU_URT_ready = !rst && !cmp_EXT_ALU && !cmp_ALU_MUL && !cmp_MUL_URT;
        ISU_MUL_ready = !rst && !cmp_EXT_ALU && !cmp_ALU_MUL && cmp_MUL_URT;
        ISU_SKD_ready = !rst && !cmp_EXT_ALU && cmp_ALU_MUL;
        ISU_BSE_ready = !rst && cmp_EXT_ALU && !cmp_EXT_BSE;
        ISU_EXT_ready = !rst && cmp_EXT_ALU && cmp_EXT_BSE;
    end


endmodule
