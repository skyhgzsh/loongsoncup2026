`ifndef ISA_SVH
`define ISA_SVH

`include "CFG.svh"

package ISA;

    import CFG::*;

    //==========================================================================
    // ISA Inst Pattern
    //==========================================================================

    // 32-bit fixed, 4-byte aligned. opcode at MSB, regs at LSB, imm in between.
    //
    // Field extraction by inst_compress():
    //   func4 = inst[25:22]   func7 = inst[21:15]   rk    = inst[14:10]
    //   rj    = inst[9:5]     ri    = inst[4:0]
    //
    // '?' = variable field; matched via SV "inside" operator.

    // System
    // CPUCFG: read CPU configuration word indexed by rj into ri
    localparam data_t IPT_CPUCFG = 32'b000000_0000_0000000_11011_?????_?????;

    // 3R: register-register ALU  (opcode[17] | rk[5] | rj[5] | ri[5])
    // ADD.W:  ri = sign_ext(rj[31:0] + rk[31:0])
    localparam data_t IPT_ADDW = 32'b000000_0000_0100000_?????_?????_?????;
    // SUB.W:  ri = sign_ext(rj[31:0] - rk[31:0])
    localparam data_t IPT_SUBW = 32'b000000_0000_0100010_?????_?????_?????;
    // AND:    ri = rj & rk
    localparam data_t IPT_AND = 32'b000000_0000_0101001_?????_?????_?????;
    // OR:     ri = rj | rk
    localparam data_t IPT_OR = 32'b000000_0000_0101010_?????_?????_?????;
    // XOR:    ri = rj ^ rk
    localparam data_t IPT_XOR = 32'b000000_0000_0101011_?????_?????_?????;
    // MUL.W:  ri = sign_ext((rj[31:0] * rk[31:0])[31:0])
    localparam data_t IPT_MULW = 32'b000000_0000_0111000_?????_?????_?????;

    // 2RI shift: opcode[17] | ui5[14:10] | rj[9:5] | ri[4:0]
    // SLLI.W: ri = sign_ext(rj[31:0] << ui5)
    localparam data_t IPT_SLLIW = 32'b000000_0001_0000001_?????_?????_?????;
    // SRLI.W: ri = sign_ext(rj[31:0] >> ui5)   (logical, zero-fill)
    localparam data_t IPT_SRLIW = 32'b000000_0001_0001001_?????_?????_?????;

    // 2RI12 ALU imm: opcode[10] | imm12[21:10] | rj[9:5] | ri[4:0]
    // ADDI.W: ri = sign_ext(rj[31:0] + sign_ext(si12))
    localparam data_t IPT_ADDIW = 32'b000000_1010_???????_?????_?????_?????;
    // ANDI:   ri = rj & zero_ext(ui12)
    localparam data_t IPT_ANDI = 32'b000000_1101_???????_?????_?????_?????;
    // ORI:    ri = rj | zero_ext(ui12)
    localparam data_t IPT_ORI = 32'b000000_1110_???????_?????_?????_?????;

    // 2RI12 load/store: opcode[10] | si12[21:10] | rj[9:5] | ri[4:0]
    // LD.B:   ri = sign_ext(mem[rj + sign_ext(si12)][7:0])
    localparam data_t IPT_LDB = 32'b001010_0000_???????_?????_?????_?????;
    // LD.W:   ri = sign_ext(mem[rj + sign_ext(si12)][31:0])
    localparam data_t IPT_LDW = 32'b001010_0010_???????_?????_?????_?????;
    // ST.B:   mem[rj + sign_ext(si12)][7:0]  = ri[7:0]
    localparam data_t IPT_STB = 32'b001010_0100_???????_?????_?????_?????;
    // ST.W:   mem[rj + sign_ext(si12)][31:0] = ri[31:0]
    localparam data_t IPT_STW = 32'b001010_0110_???????_?????_?????_?????;

    // 1RI20: opcode[7] | si20[24:5] | ri[4:0]
    // LU12I.W:     ri = sign_ext({si20, 12'b0})
    localparam data_t IPT_LU12I = 32'b000101_0???_???????_?????_?????_?????;
    // PCADDU12I:   ri = PC + sign_ext({si20, 12'b0})
    localparam data_t IPT_PCADDU12I = 32'b000111_0???_???????_?????_?????_?????;

    // I26 jump: opcode[6] | offs26[15:0] | offs26[25:16]
    // B:  PC += sign_ext({offs26, 2'b0})
    localparam data_t IPT_B = 32'b010100_????_???????_?????_?????_?????;
    // BL: r1 = PC+4;  PC += sign_ext({offs26, 2'b0})
    localparam data_t IPT_BL = 32'b010101_????_???????_?????_?????_?????;

    // I16 jump/branch: opcode[6] | offs16[25:10] | rj[9:5] | ri[4:0]
    // JIRL: ri = PC+4;  PC = rj + sign_ext({offs16, 2'b0})
    localparam data_t IPT_JIRL = 32'b010011_????_???????_?????_?????_?????;
    // BEQ:  if (rj == ri) PC += sign_ext({offs16, 2'b0})
    localparam data_t IPT_BEQ = 32'b010110_????_???????_?????_?????_?????;
    // BNE:  if (rj != ri) PC += sign_ext({offs16, 2'b0})
    localparam data_t IPT_BNE = 32'b010111_????_???????_?????_?????_?????;

    //==========================================================================
    // Enums
    //==========================================================================

    typedef enum logic [1:0] {
        CA_ALU_LSU = 0,
        CA_JIRL_BL = 1,
        CA_LUI_BEQ = 2,
        CA_PAI_BNE = 3
    } CA_t;

    typedef enum logic [1:0] {
        DOM_ALU = 0,
        DOM_LSU = 1,
        //DOM_SPC = 2,
        DOM_MUL = 3
    } OP_dom_t;

    typedef enum logic [2:0] {
        ALU_PS2 = 0,
        ALU_ADD = 1,
        ALU_SUB = 2,
        ALU_AND = 3,
        ALU_BOR = 4,
        ALU_XOR = 5,
        ALU_SLL = 6,
        ALU_SRL = 7
    } ALU_OP_t;

    typedef enum logic [2:0] {
        LSU_LDB = 0,
        LSU_LDW = 2,
        LSU_STB = 4,
        LSU_STW = 6
    } LSU_OP_t;

    typedef enum logic [2:0] {MUL_MUL = 0} MUL_OP_t;

    typedef enum logic [4:0] {
        // NUL
        OP_NUL = 0,
        // ALU
        OP_ADD = {DOM_ALU, ALU_ADD},
        OP_SUB = {DOM_ALU, ALU_SUB},
        OP_AND = {DOM_ALU, ALU_AND},
        OP_BOR = {DOM_ALU, ALU_BOR},
        OP_XOR = {DOM_ALU, ALU_XOR},
        OP_SLL = {DOM_ALU, ALU_SLL},
        OP_SRL = {DOM_ALU, ALU_SRL},
        // LSU
        OP_LDB = {DOM_LSU, LSU_LDB},
        OP_LDW = {DOM_LSU, LSU_LDW},
        OP_STB = {DOM_LSU, LSU_STB},
        OP_STW = {DOM_LSU, LSU_STW},
        // MUL
        OP_MUL = {DOM_MUL, MUL_MUL}
    } OP_t;

    typedef enum logic [1:0] {
        src_Rk_Rj_Rd = 2'b11,
        src_Im_Rj_Rd = 2'b01,
        src_Rk_Rj_St = 2'b10,
        src_Im_PC_Rd = 2'b00
    } src_t;

    //==========================================================================
    // Inst Compress Pattern
    //==========================================================================

    // ICP_DPH: Depth OP
    // CA_ALU_LSU[28:27] | OP_NUL[26:22] | OP[21:17] | src[16:15] | rs2/ui05[14:11] | rs1[9:5] | rd[4:0]
    localparam inst_t ICP_DOP = 29'b00_00000_?????_??_?????_?????_?????;

    // ICP_SLW: Shallow OP
    // CA_ALU_LSU[28:27] | OP[26:22] | si12/ui12[21:10] | rs1[9:5] | rd[4:0] for ALU and LD
    // CA_ALU_LSU[28:27] | OP[26:22] | si12_h7[21:10] | rs2[14:10] | rs1[9:5] | si12_l5[4:0] for ST
    // OP != OP_NUL
    localparam inst_t ICP_SOP = 29'b00_?????_?????_??_?????_?????_?????;

    // ICP_JRL: J jump by Register with Link
    // CA_JIRL_BL[28:27] | 1'b0[26] | of16[25:10] | rs1[9:5] | rd[4:0]
    localparam inst_t ICP_JRL = 29'b01_0????_?????_??_?????_?????_?????;

    // ICP_BIL: B jump by immediate with Link
    // CA_JIRL_BL[28:27] | 1'b1[26] | pc21_l16[25:10] | pc21_h5[9:5] | rd[4:0]
    localparam inst_t ICP_BIL = 29'b01_1????_?????_??_?????_?????_?????;

    // ICP_LUI: Load Upper Imm
    // CA_LUI_BEQ[28:27] | 2'b10[26:25] | hi20 | rd[4:0]
    localparam inst_t ICP_LUI = 29'b10_10???_?????_??_?????_?????_?????;

    // ICP_BEQ: Branch if EQ
    // NOTE: ICP_BEQ/ICP_BNE patterns also match ICP_LUI/ICP_PAI under the same CA.
    // Downstream decode must match ICP_LUI/ICP_PAI before ICP_BEQ/ICP_BNE.
    // CA_LUI_BEQ[28:27] | ee02[26:25] | pc15_h10[24:15] | rs2[14:11] | rs1[9:5] | pc15_l5[4:0]
    // ee02 != 2'b10
    localparam inst_t ICP_BEQ = 29'b10_?????_?????_??_?????_?????_?????;

    // ICP_PAI: PC Add Imm
    // CA_PAI_BNE[28:27] | 2'b10[26:25] | hi20 | rd[4:0]
    localparam inst_t ICP_PAI = 29'b11_10???_?????_??_?????_?????_?????;

    // ICP_BNE: Branch if NE
    // CA_PAI_BNE[28:27] | ee02[26:25] | pc15_h10[24:15] | rs2[14:11] | rs1[9:5] | pc15_l5[4:0]
    // ee02 != 2'b10
    localparam inst_t ICP_BNE = 29'b11_?????_?????_??_?????_?????_?????;

    typedef struct packed {
        inst_t inst_cmp;
`ifdef FORMAL
        logic  legal;
`endif
    } inst_legal_t;

    function automatic inst_legal_t inst_compress(input data_t inst_raw, input PC_t PC);
        logic [25:22] func4 = inst_raw[25:22];
        logic [21:15] func7 = inst_raw[21:15];

        gpr_t rk = inst_raw[14:10];
        gpr_t rj = inst_raw[9:5];
        gpr_t ri = inst_raw[4:0];

        logic [ 4:0] t05 = rk;
        logic [11:0] m12 = {func7, rk};
        logic [19:0] h20 = {func4[24:22], func7, rk, rj};
        logic [17:2] o16 = {func4, func7, rk};
        PC_t         o21 = {ri, func4, func7, rk};

        logic [18:17] ee02b = {2{o16[17]}} + 1;
        logic [22:17] pch6a = PC[22:17] + o21[22:17];
        logic [22:17] pch6b = PC[22:17] + o21[22:17] + 1;
        logic [ 17:2] pc16 = PC[16:2] + o16[16:2];
        logic [18:17] ee02 = pc16[17] ? ee02b : {2{o16[17]}};
        logic [22:17] pch6 = pc16[17] ? pch6b : pch6a;

        inst_legal_t unpack;
        inst_t       inst_cmp;
`ifdef FORMAL
        logic legal;
        legal = 1;
`endif

        unique0 case (inst_raw) inside
            IPT_ADDW:  inst_cmp = {CA_ALU_LSU, OP_NUL, OP_ADD, src_Rk_Rj_Rd, rk, rj, ri};
            IPT_SUBW:  inst_cmp = {CA_ALU_LSU, OP_NUL, OP_SUB, src_Rk_Rj_Rd, rk, rj, ri};
            IPT_AND:   inst_cmp = {CA_ALU_LSU, OP_NUL, OP_AND, src_Rk_Rj_Rd, rk, rj, ri};
            IPT_OR:    inst_cmp = {CA_ALU_LSU, OP_NUL, OP_BOR, src_Rk_Rj_Rd, rk, rj, ri};
            IPT_XOR:   inst_cmp = {CA_ALU_LSU, OP_NUL, OP_XOR, src_Rk_Rj_Rd, rk, rj, ri};
            IPT_MULW:  inst_cmp = {CA_ALU_LSU, OP_NUL, OP_MUL, src_Rk_Rj_Rd, rk, rj, ri};
            IPT_SLLIW: inst_cmp = {CA_ALU_LSU, OP_NUL, OP_SLL, src_Im_Rj_Rd, t05, rj, ri};
            IPT_SRLIW: inst_cmp = {CA_ALU_LSU, OP_NUL, OP_SRL, src_Im_Rj_Rd, t05, rj, ri};

            IPT_ADDIW: inst_cmp = {CA_ALU_LSU, OP_ADD, m12, rj, ri};
            IPT_ANDI:  inst_cmp = {CA_ALU_LSU, OP_AND, m12, rj, ri};
            IPT_ORI:   inst_cmp = {CA_ALU_LSU, OP_BOR, m12, rj, ri};
            IPT_LDB:   inst_cmp = {CA_ALU_LSU, OP_LDB, m12, rj, ri};
            IPT_LDW:   inst_cmp = {CA_ALU_LSU, OP_LDW, m12, rj, ri};
            IPT_STB:   inst_cmp = {CA_ALU_LSU, OP_STB, func7, ri, rj, rk};  // swap ri to rs2 field
            IPT_STW:   inst_cmp = {CA_ALU_LSU, OP_STW, func7, ri, rj, rk};  // swap ri to rs2 field

            IPT_CPUCFG:    inst_cmp = {CA_LUI_BEQ, 2'b10, 20'b0, ri};  // as LU12I with imm = 0
            IPT_LU12I:     inst_cmp = {CA_LUI_BEQ, 2'b10, h20[14:0], h20[19:15], ri};
            IPT_PCADDU12I: inst_cmp = {CA_PAI_BNE, 2'b10, h20[14:0], h20[19:15], ri};

            IPT_JIRL: inst_cmp = {CA_JIRL_BL, 1'b0, o16, rj, ri};

            IPT_B:  inst_cmp = {CA_JIRL_BL, 1'b1, pch6[17], pc16[16:2], pch6[22:18], 5'b0};
            IPT_BL: inst_cmp = {CA_JIRL_BL, 1'b1, pch6[17], pc16[16:2], pch6[22:18], 5'b1};

            IPT_BEQ: inst_cmp = {CA_LUI_BEQ, ee02, pc16[16:7], ri, rj, pc16[6:2]};
            IPT_BNE: inst_cmp = {CA_PAI_BNE, ee02, pc16[16:7], ri, rj, pc16[6:2]};

            default: begin
                inst_cmp = 'x;
`ifdef FORMAL
                legal = 0;
`endif

            end
        endcase

`ifdef FORMAL
        unpack.legal = legal;
`endif

        unpack.inst_cmp = inst_cmp;
        return unpack;
    endfunction

    //==========================================================================
    // Predict NPC
    //==========================================================================

    function automatic PC_t pred_NPC(input inst_t inst, input PC_t PC);
        CA_t ca = CA_t'(inst[28:27]);

        logic [22:17] PCh6 = PC[22:17];
        logic [22:17] PCh6a1 = PC[22:17] + 1;
        logic [22:17] PCh6s1 = PC[22:17] - 1;

        logic [22:17] PCadd = inst[26] ? PCh6s1 : inst[25] ? PCh6a1 : PCh6;

        PC_t APC = {&(PC[16:2]) ? PCh6a1 : PCh6, PC[16:2] + 15'b1};
        PC_t BPC = {PCadd, inst[24:15], inst[4:0]};
        PC_t CPC = {inst[9:5], inst[25:10]};

        unique0 case (ca)
            CA_PAI_BNE: if (inst[26:25] != 2'b10) return BPC;
 else return APC;  // BNE
            CA_JIRL_BL: if (inst[26]) return CPC;
 else return APC;  // B/BL
            default:    return APC;
        endcase
    endfunction

    //==========================================================================
    // Redirect flush
    //==========================================================================

    function automatic logic redirect_flush(input inst_t inst, input data_t Rsrc1, input data_t Rsrc2);
        CA_t ca = CA_t'(inst[28:27]);

        unique case (ca) inside
            // if Rsrc1 == Rsrc2, BEQ jump, BNE revert it's jump
            CA_LUI_BEQ, CA_PAI_BNE: return inst[26:25] != 2'b10 && ~|(Rsrc1 ^ Rsrc2);
            CA_JIRL_BL:             return !inst[26];  // JIRL redirect
            CA_ALU_LSU:             return 0;  // BNE cancelled, ALU/LSU never redirect
        endcase
    endfunction

    //==========================================================================
    // Redirect NPC
    //==========================================================================

    function automatic PC_t redirect_NPC(input inst_t inst, input PC_t PC, input data_t Rsrc1);
        CA_t ca = CA_t'(inst[28:27]);

        logic [22:17] PCh6 = PC[22:17];
        logic [22:17] PCh6a1 = PC[22:17] + 1;
        logic [22:17] PCh6s1 = PC[22:17] - 1;

        logic [22:17] PCadd = inst[26] ? PCh6s1 : inst[25] ? PCh6a1 : PCh6;

        logic [22:17] Rs1h6 = Rsrc1[22:17];
        logic [22:17] Rs1h6a1 = Rsrc1[22:17] + 1;
        logic [22:17] Rs1h6s1 = Rsrc1[22:17] - 1;

        logic [16:2] DPClo;
        logic        DPClo_carry;

        logic [22:17] DPChi;

        PC_t APC = {&(PC[16:2]) ? PCh6a1 : PCh6, PC[16:2] + 15'b1};
        PC_t BPC = {PCadd, inst[24:15], inst[4:0]};

        PC_t DPC;

        {DPClo_carry, DPClo} = Rsrc1[16:2] + inst[24:10];

        DPChi = DPClo_carry ? (inst[25] ? Rs1h6 : Rs1h6a1) : (inst[25] ? Rs1h6s1 : Rs1h6);
        DPC   = {DPChi, DPClo};

        unique0 case (ca) inside
            CA_LUI_BEQ: return BPC;  // BEQ taken: jump to target, LUI won't flush
            CA_JIRL_BL: return DPC;  // JIRL redirect, B/BL won't flush
            default:    return APC;  // BNE cancelled, ALU/LSU never redirect
        endcase
    endfunction

endpackage

`endif  // ISA_SVH
