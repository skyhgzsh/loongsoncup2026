`include "ISA.svh"

module isa_decode_audit;
    import CFG::*;
    import ISA::*;

    int errors;
    int bl_bad_op;
    int branch_errors;
    int imm_errors;
    int npc_errors;

    data_t         raw;
    PC_t           pc;
    inst_cmp_t     packed_inst;
    inst_pre_dec_t pre;
    inst_op_dec_t  op;
    PC_t           npc;

    function automatic logic [20:0] sext12_21(input logic [11:0] value);
        return {{9{value[11]}}, value};
    endfunction

    function automatic logic [20:0] sext16_21(input logic [15:0] value);
        return {{5{value[15]}}, value};
    endfunction

    function automatic PC_t branch_redirect(input PC_t pc_i, input logic [20:0] add_i);
        return {pc_i[22:17], 15'b0} + PC_t'(add_i);
    endfunction

    task automatic decode_raw(input data_t raw_i, input PC_t pc_i);
        packed_inst = inst_compress(raw_i, pc_i);
        pre         = inst_pre_decode(packed_inst.inst_cmp, pc_i);
        op          = inst_op_decode(pre.inst, pre.PC);
        npc         = pre.NPC;
    endtask

    initial begin
        errors        = 0;
        bl_bad_op     = 0;
        branch_errors = 0;
        imm_errors    = 0;
        npc_errors    = 0;
        pc            = 21'h12345;

        // Register-register operations and register placement.
        raw = {6'b000000, 4'b0000, 7'b0100000, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluAdd || pre.rs1 != 2 || pre.rs2 != 3 || pre.rd != 1 ||
            op.src1_type != S1_Rs1 || op.src2_type != S2_Rs2)
            errors++;
        if (npc != pc + PC_t'(1)) npc_errors++;

        raw = {6'b000000, 4'b0000, 7'b0100010, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluSub) errors++;

        raw = {6'b000000, 4'b0000, 7'b0100100, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluSlt) errors++;

        raw = {6'b000000, 4'b0000, 7'b0101001, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluAnd) errors++;

        raw = {6'b000000, 4'b0000, 7'b0101010, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluBor) errors++;

        raw = {6'b000000, 4'b0000, 7'b0101011, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluXor) errors++;

        raw = {6'b000000, 4'b0000, 7'b0101110, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuAlu || op.OpSub != AluSll) errors++;

        raw = {6'b000000, 4'b0000, 7'b0111000, 5'd3, 5'd2, 5'd1};
        decode_raw(raw, pc);
        if (op.Fu != FuMul || op.OpSub != MulMul || pre.rs1 != 2 || pre.rs2 != 3 || pre.rd != 1) errors++;

        // Exhaust all 12-bit immediates for the implemented immediate and LSU forms.
        for (int i = 0; i < 4096; i++) begin
            raw = {10'b0000001010, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuAlu || op.OpSub != AluAdd || op.imm != sext12_21(i[11:0])) imm_errors++;

            raw = {10'b0000001101, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuAlu || op.OpSub != AluAnd || op.imm != {9'b0, i[11:0]}) imm_errors++;

            raw = {10'b0000001110, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuAlu || op.OpSub != AluBor || op.imm != {9'b0, i[11:0]}) imm_errors++;

            raw = {10'b0010100000, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuLsu || op.OpSub != LsuLdB || pre.rs1 != 2 || pre.rs2 != 0 || pre.rd != 1 ||
                op.imm != sext12_21(
                    i[11:0]
                ))
                imm_errors++;

            raw = {10'b0010100010, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuLsu || op.OpSub != LsuLdW || op.imm != sext12_21(i[11:0])) imm_errors++;

            raw = {10'b0010100100, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuLsu || op.OpSub != LsuStB || pre.rs1 != 2 || pre.rs2 != 1 || pre.rd != 0 ||
                op.imm != sext12_21(
                    i[11:0]
                ))
                imm_errors++;

            raw = {10'b0010100110, i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuLsu || op.OpSub != LsuStW || op.imm != sext12_21(i[11:0])) imm_errors++;
        end

        // Exhaust immediate shift amounts.
        for (int i = 0; i < 32; i++) begin
            raw = {6'b000000, 4'b0001, 7'b0000001, i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuAlu || op.OpSub != AluSll || op.imm[4:0] != i[4:0]) imm_errors++;

            raw = {6'b000000, 4'b0001, 7'b0001001, i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuAlu || op.OpSub != AluSrl || op.imm[4:0] != i[4:0]) imm_errors++;
        end

        // Exhaust JIRL's 16-bit offset reconstruction.
        for (int i = 0; i < 65536; i++) begin
            raw = {6'b010011, i[15:12], i[11:5], i[4:0], 5'd2, 5'd1};
            decode_raw(raw, pc);
            if (op.Fu != FuBju || op.OpSub != BjuJrl || pre.rs1 != 2 || pre.rd != 1 || op.src1_type != S1_Rs1 ||
                op.src2_type != S2_ImmL || op.imm != sext16_21(
                    i[15:0]
                ))
                imm_errors++;
            if (npc != pc + PC_t'(1)) npc_errors++;

            // ISU resolves JIRL as Rsrc1[22:2] + the decoded signed word
            // offset.  Exercise wraparound as well as ordinary addresses.
            for (int b = 0; b < 4; b++) begin
                PC_t base;
                unique case (b)
                    0:       base = 21'h00000;
                    1:       base = 21'h07fff;
                    2:       base = 21'h10000;
                    default: base = 21'h1fffff;
                endcase
                if (base + PC_t'(op.imm) != base + PC_t'(sext16_21(i[15:0]))) npc_errors++;
            end
        end

        // Exhaust branch offsets at representative PC high/low boundaries.
        for (int p = 0; p < 8; p++) begin
            unique case (p)
                0:       pc = 21'h00000;
                1:       pc = 21'h00001;
                2:       pc = 21'h07fff;
                3:       pc = 21'h08000;
                4:       pc = 21'h0ffff;
                5:       pc = 21'h10000;
                6:       pc = 21'h1fffff;
                default: pc = 21'h15555;
            endcase
            for (int i = 0; i < 65536; i++) begin
                raw = {6'b010110, i[15:12], i[11:5], i[4:0], 5'd2, 5'd1};
                decode_raw(raw, pc);
                if (op.Fu != FuBju || op.OpSub != BjuBeq || pre.rs1 != 2 || pre.rs2 != 1 || pre.rd != 0 ||
                    branch_redirect(
                        pc, op.imm
                    ) != pc + PC_t'(sext16_21(
                        i[15:0]
                    )))
                    branch_errors++;
                if (npc != pc + PC_t'(1)) npc_errors++;

                raw = {6'b010111, i[15:12], i[11:5], i[4:0], 5'd2, 5'd1};
                decode_raw(raw, pc);
                if (op.Fu != FuBju || op.OpSub != BjuBeq || pre.rs1 != 2 || pre.rs2 != 1 || pre.rd != 0 ||
                    branch_redirect(
                        pc, op.imm
                    ) != pc + PC_t'(1))
                    branch_errors++;
                if (npc != pc + PC_t'(sext16_21(i[15:0]))) npc_errors++;
            end
        end

        // B/BL are unconditional FuBju with zero sources: the complete
        // compressed target is predicted by IFU, and the PC+4 link value is
        // produced by IXU.  OpSub is the fixed BjuLnk discriminator.
        for (int p = 0; p < 8; p++) begin
            logic [20:0] offset;
            unique case (p)
                0: begin
                    pc     = 21'h00000;
                    offset = 21'h00000;
                end
                1: begin
                    pc     = 21'h00001;
                    offset = 21'h00001;
                end
                2: begin
                    pc     = 21'h07fff;
                    offset = 21'h00001;
                end
                3: begin
                    pc     = 21'h08000;
                    offset = 21'h1fffff;
                end
                4: begin
                    pc     = 21'h0ffff;
                    offset = 21'h10000;
                end
                5: begin
                    pc     = 21'h10000;
                    offset = 21'h0ffff;
                end
                6: begin
                    pc     = 21'h1fffff;
                    offset = 21'h00001;
                end
                default: begin
                    pc     = 21'h15555;
                    offset = 21'h0aaaa;
                end
            endcase

            raw = {6'b010100, offset[15:0], 5'b0, offset[20:16]};
            decode_raw(raw, pc);
            if (op.Fu != FuBju || op.OpSub != BjuLnk || pre.rd != 0 || pre.rs1 != 0 || pre.rs2 != 0 ||
                op.src1_type != S1_Rs1 || op.src2_type != S2_Rs2 || npc != pc + PC_t'(offset))
                npc_errors++;

            raw = {6'b010101, offset[15:0], 5'b0, offset[20:16]};
            decode_raw(raw, pc);
            if (op.Fu != FuBju || op.OpSub != BjuLnk || pre.rd != 1 || pre.rs1 != 0 || pre.rs2 != 0 ||
                op.src1_type != S1_Rs1 || op.src2_type != S2_Rs2 || npc != pc + PC_t'(offset))
                npc_errors++;
        end

        // BL must decode as unconditional FuBju with rd=1 regardless of the
        // encoded target bits (OpSub is fixed, no longer sampled from target).
        pc = 21'h12345;
        for (int i = 0; i < 64; i++) begin
            raw = {6'b010101, i[15:12], 7'(i), 5'(i), i[4:0], 5'(i)};
            decode_raw(raw, pc);
            if (op.Fu != FuBju || op.OpSub != BjuLnk || pre.rd != 1 || pre.rs1 != 0 || pre.rs2 != 0 ||
                op.src1_type != S1_Rs1 || op.src2_type != S2_Rs2)
                bl_bad_op++;
        end

        // CPUCFG currently aliases LU12I.W rd, 0 after compression.
        pc  = 21'h12345;
        raw = {6'b000000, 4'b0000, 7'b0000000, 5'b11011, 5'd16, 5'd1};
        decode_raw(raw, pc);
        if (pre.rs1 != 0 || op.Fu != FuAlu || op.imm != 0) errors++;

        $display("structural_errors=%0d immediate_errors=%0d branch_errors=%0d npc_errors=%0d bl_bad_op=%0d", errors,
                 imm_errors, branch_errors, npc_errors, bl_bad_op);
        if (errors != 0 || imm_errors != 0 || branch_errors != 0 || npc_errors != 0 || bl_bad_op != 0) begin
            $fatal(1, "ISA decode/NPC audit failed");
        end
        $finish;
    end
endmodule
