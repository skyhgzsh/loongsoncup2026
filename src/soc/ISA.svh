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
    // SLT:    ri = ($signed(rj[31:0]) < $signed(rk[31:0])) ? 1 : 0
    localparam data_t IPT_SLT = 32'b000000_0000_0100100_?????_?????_?????;
    // AND:    ri = rj & rk
    localparam data_t IPT_AND = 32'b000000_0000_0101001_?????_?????_?????;
    // OR:     ri = rj | rk
    localparam data_t IPT_OR = 32'b000000_0000_0101010_?????_?????_?????;
    // XOR:    ri = rj ^ rk
    localparam data_t IPT_XOR = 32'b000000_0000_0101011_?????_?????_?????;
    // SLL.W:  ri = sign_ext(rj[31:0] << rk[4:0])
    localparam data_t IPT_SLLW = 32'b000000_0000_0101110_?????_?????_?????;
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

    typedef enum logic [28:25] {
        AluReg = 4'b0000,
        AluImm = 4'b0001,
        LduStu = 4'b0010,
        LudMul = 4'b0011,

        JpILk0 = 4'b0100,
        JpILk1 = 4'b0101,
        JpRLk0 = 4'b0110,
        JpRLk1 = 4'b0111,
        BeqKp0 = 4'b1000,
        BeqAd1 = 4'b1001,
        LoadHi = 4'b1010,
        BeqSb1 = 4'b1011,
        BneKp0 = 4'b1100,
        BneAd1 = 4'b1101,
        PcAdHi = 4'b1110,
        BneSb1 = 4'b1111
    } Cate_t;

    typedef enum logic [24:22] {
        AluAdd = 3'b000,
        AluSub = 3'b001,
        AluSlt = 3'b010,
        AluAnd = 3'b011,
        AluBor = 3'b100,
        AluXor = 3'b101,
        AluSll = 3'b110,
        AluSrl = 3'b111
    } OpAlu_t;

    typedef enum logic [2:0] {
        LsuLdB = 3'b000,
        LsuLdW = 3'b010,
        LsuStB = 3'b100,
        LsuStW = 3'b110
    } OpLsu_t;

    // BJU op codes deliberately avoid 000/001/010 (the ALU add/sub/slt
    // codes), so a BJU's OpSub never selects an adder-using ALU result and
    // the adder ops keep a plain 8-way select on OpSub alone.
    typedef enum logic [2:0] {
        BjuBeq = 3'b011,
        BjuLnk = 3'b101,
        BjuJrl = 3'b111
    } OpBju_t;

    typedef enum logic [1:0] {
        FuAlu = 2'b00,
        FuBju = 2'b01,
        FuMul = 2'b10,
        FuLsu = 2'b11
    } Fu_t;

    typedef enum logic [1:0] {
        BypAlu = 2'b00,
        BypRdy = 2'b01,
        BypMul = 2'b10,
        BypLsu = 2'b11
    } byp_t;

    typedef enum logic [24:22] {MulMul = 3'b100} OpExt_t;

    //==========================================================================
    // Inst Compress
    //==========================================================================

    // Ordinary instructions use:
    //   Cate[28:25] | Op[24:22] | imm12 | rs1 | rd
    // or
    //   Cate[28:25] | Op[24:22] | dc7 | rs2 | rs1 | rd
    //
    // The jump/branch and high-immediate forms retain the original packed
    // representation used by the previous single-issue decoder.  The extra
    // category bit stores the sign/high bit that no longer fits in the body.
    typedef struct packed {
        inst_t inst_cmp;
`ifdef FORMAL
        logic  legal;
`endif
    } inst_cmp_t;

    function automatic inst_cmp_t inst_compress(input data_t inst_raw, input PC_t PC);
        logic [25:22] func4 = inst_raw[25:22];
        logic [21:15] func7 = inst_raw[21:15];

        agr_t rk = inst_raw[14:10];
        agr_t rj = inst_raw[9:5];
        agr_t ri = inst_raw[4:0];

        logic [11:0] m12 = {func7, rk};
        logic [19:0] h20 = {func4[24:22], func7, rk, rj};
        logic [17:2] o16 = {func4, func7, rk};
        PC_t         o21 = {ri, func4, func7, rk};

        logic [ 17:2] pc16 = PC[16:2] + o16[16:2];
        logic [18:17] ee02 = {o16[17] & ~pc16[17], o16[17] ^ pc16[17]};
        logic [ 22:2] pc21 = PC + o21;

        inst_cmp_t pack;
        inst_t     inst_cmp;
`ifdef FORMAL
        logic legal;
        legal = 1'b1;
`endif

        unique0 case (inst_raw) inside
            // Register-register ALU: dc7 is retained for the operation's
            // fixed discriminator and rs2 remains in the middle register slot.
            IPT_ADDW: inst_cmp = {AluReg, AluAdd, func7, rk, rj, ri};
            IPT_SUBW: inst_cmp = {AluReg, AluSub, func7, rk, rj, ri};
            IPT_SLT:  inst_cmp = {AluReg, AluSlt, func7, rk, rj, ri};
            IPT_AND:  inst_cmp = {AluReg, AluAnd, func7, rk, rj, ri};
            IPT_OR:   inst_cmp = {AluReg, AluBor, func7, rk, rj, ri};
            IPT_XOR:  inst_cmp = {AluReg, AluXor, func7, rk, rj, ri};
            IPT_SLLW: inst_cmp = {AluReg, AluSll, func7, rk, rj, ri};

            // MUL.W has its own category and operation field.
            IPT_MULW: inst_cmp = {LudMul, MulMul, func7, rk, rj, ri};

            // Shift-immediate instructions use the same 12-bit immediate
            // slot; their five-bit immediate is zero-extended.
            IPT_SLLIW: inst_cmp = {AluImm, AluSll, func7, rk, rj, ri};
            IPT_SRLIW: inst_cmp = {AluImm, AluSrl, func7, rk, rj, ri};

            IPT_ADDIW: inst_cmp = {AluImm, AluAdd, m12, rj, ri};
            IPT_ANDI:  inst_cmp = {AluImm, AluAnd, m12, rj, ri};
            IPT_ORI:   inst_cmp = {AluImm, AluBor, m12, rj, ri};

            IPT_LDB: inst_cmp = {LduStu, LsuLdB, m12, rj, ri};
            IPT_LDW: inst_cmp = {LduStu, LsuLdW, m12, rj, ri};
            IPT_STB: inst_cmp = {LduStu, LsuStB, m12[11:5], ri, rj, m12[4:0]};
            IPT_STW: inst_cmp = {LduStu, LsuStW, m12[11:5], ri, rj, m12[4:0]};

            // CPUCFG is represented as the old zero-immediate high-immediate
            // form so it remains distinguishable from ordinary ALU operations.
            IPT_CPUCFG:    inst_cmp = {LoadHi, 20'b0, ri};
            IPT_LU12I:     inst_cmp = {LoadHi, h20, ri};
            IPT_PCADDU12I: inst_cmp = {PcAdHi, h20, ri};

            // B/BL: JpILk[0/1], with k carrying the target high bit.  The
            // low field retains the architectural link register (r0/r1).
            IPT_B:  inst_cmp = {2'b01, 1'b0, pc21[17], pc21[16:2], pc21[22:18], 5'b0};
            IPT_BL: inst_cmp = {2'b01, 1'b0, pc21[17], pc21[16:2], pc21[22:18], 5'b1};

            // JIRL: JpRLk[0/1], with k carrying the offset sign bit.
            IPT_JIRL: inst_cmp = {2'b01, 1'b1, o16[17], o16[16:2], rj, ri};

            // The branch categories encode the old ee02 prediction state.
            IPT_BEQ: inst_cmp = {2'b10, ee02, pc16[16:7], ri, rj, pc16[6:2]};
            IPT_BNE: inst_cmp = {2'b11, ee02, pc16[16:7], ri, rj, pc16[6:2]};

            default: begin
                inst_cmp = 'x;
`ifdef FORMAL
                legal = 1'b0;
`endif
            end
        endcase

`ifdef FORMAL
        pack.legal = legal;
`endif
        pack.inst_cmp = inst_cmp;
        return pack;
    endfunction

    //==========================================================================
    // Decode
    //==========================================================================

    typedef enum logic {
        S1_Rs1,
        S1_PC
    } src1_t;

    typedef enum logic [1:0] {
        S2_Rs2,
        S2_ImmL,
        S2_ImmH
    } src2_t;

    // Op-field decode (src types, Fu, OpSub, imm) -- computed in RAU.
    typedef struct packed {
        src1_t       src1_type;
        src2_t       src2_type;
        Fu_t         Fu;
        logic [2:0]  OpSub;
        logic [20:0] imm;
    } inst_op_dec_t;

    // Pre-decode in IFU: register indices and NPC prediction only.
    typedef struct packed {
        PC_t   PC;
        agr_t  rs1;
        agr_t  rs2;
        agr_t  rd;
        PC_t   NPC;
        inst_t inst;
    } inst_pre_dec_t;

    function automatic inst_pre_dec_t inst_pre_decode(input inst_t inst, PC_t PC);
        inst_pre_dec_t pre;
        PC_t           NPC;

        agr_t ri = inst[4:0];
        agr_t rj = inst[9:5];
        agr_t rk = inst[14:10];

        PC_t APC = PC + PC_t'(1);
        PC_t BPC = {PC[22:17] + {{5{inst[26]}}, inst[25]}, inst[24:15], inst[4:0]};
        PC_t CPC = {inst[9:5], inst[25], inst[24:10]};

        pre.PC   = PC;
        pre.rs1  = rj;
        pre.rs2  = 0;
        pre.rd   = ri;
        pre.inst = inst;
        NPC      = APC;

        unique case (Cate_t'(inst[28:25])) inside
            AluReg, LudMul: begin
                pre.rs2 = rk;
            end
            AluImm: begin
            end
            LduStu: begin
                if (inst[24]) begin  // store
                    pre.rd  = 0;
                    pre.rs2 = rk;
                end
            end
            JpILk0, JpILk1: begin  // B/BL
                pre.rs1 = 0;
                NPC     = CPC;
            end
            JpRLk0, JpRLk1: begin  // JIRL
            end
            BeqKp0, BeqAd1, BeqSb1: begin  // BEQ
                pre.rd  = 0;
                pre.rs2 = rk;
            end
            BneKp0, BneAd1, BneSb1: begin  // BNE
                pre.rd  = 0;
                pre.rs2 = rk;
                NPC     = BPC;
            end
            LoadHi, PcAdHi: begin
                pre.rs1 = 0;
            end
        endcase

        pre.NPC = NPC;
        return pre;
    endfunction

    function automatic inst_op_dec_t inst_op_decode(input inst_t inst, PC_t PC);
        inst_op_dec_t op;
        agr_t         ri = inst[4:0];
        agr_t         rk = inst[14:10];

        op.src1_type = S1_Rs1;
        op.src2_type = S2_Rs2;
        op.Fu        = FuBju;
        op.OpSub     = inst[24:22];
        op.imm       = {{9{inst[21]}}, inst[21:10]};

        unique case (Cate_t'(inst[28:25])) inside
            AluReg: begin
                op.src1_type = S1_Rs1;
                op.src2_type = S2_Rs2;
                op.Fu        = FuAlu;
            end
            AluImm: begin
                op.src1_type = S1_Rs1;
                op.src2_type = S2_ImmL;
                op.Fu        = FuAlu;
                unique0 case (OpAlu_t'(op.OpSub)) inside
                    AluAnd, AluBor, AluXor: op.imm = {9'b0, inst[21:10]};
                    default:                ;
                endcase
            end
            LduStu: begin
                op.Fu = FuLsu;
                if (inst[24]) begin  // store
                    op.imm = {{9{inst[21]}}, inst[21:15], ri};
                end
            end
            LudMul: begin
                op.Fu = FuMul;
            end
            JpILk0, JpILk1: begin  // B/BL
                op.src1_type = S1_Rs1;
                op.src2_type = S2_Rs2;
                op.Fu        = FuBju;
                op.OpSub     = BjuLnk;
            end
            JpRLk0, JpRLk1: begin  // JIRL
                op.src1_type = S1_Rs1;
                op.src2_type = S2_ImmL;
                op.Fu        = FuBju;
                op.OpSub     = BjuJrl;
                op.imm       = {{6{inst[25]}}, inst[24:10]};
            end
            BeqKp0, BeqAd1, BeqSb1: begin  // BEQ
                op.Fu    = FuBju;
                op.OpSub = BjuBeq;
                op.imm   = {{5{inst[26]}}, inst[25], inst[24:15], inst[4:0]};
            end
            BneKp0, BneAd1, BneSb1: begin
                op.Fu    = FuBju;
                op.OpSub = BjuBeq;
                op.imm   = {6'b0, PC[16:2]} + 1;
            end
            LoadHi: begin
                op.src1_type = S1_Rs1;
                op.src2_type = S2_ImmH;
                op.Fu        = FuAlu;
                op.OpSub     = AluAdd;
                op.imm       = {1'b0, inst[24:5]};
            end
            PcAdHi: begin
                op.src1_type = S1_PC;
                op.src2_type = S2_ImmH;
                op.Fu        = FuAlu;
                op.OpSub     = AluAdd;
                op.imm       = {1'b0, inst[24:5]};
            end
        endcase

        return op;
    endfunction

endpackage

`endif  // ISA_SVH
