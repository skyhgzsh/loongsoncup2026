`timescale 1ns/1ps

// Minimal multi-cycle LoongArch32R CPU used for isolated RTL experiments.
// The interface is a single word-addressed-by-byte memory port with ready.

module MiniCPU #(
    parameter logic [31:0] RESET_PC = 32'h1c00_0000
) (
    input  logic        clk,
    input  logic        rst,

    output logic        mem_valid,
    output logic        mem_wen,
    output logic [31:0] mem_addr,
    output logic [3:0]  mem_strb,
    output logic [31:0] mem_wdata,
    input  logic [31:0] mem_rdata,
    input  logic        mem_ready,

    output logic        halted,
    output logic [31:0] debug_pc,
    output logic        commit_valid,
    output logic [31:0] commit_pc
);

    typedef enum logic [4:0] {
        D_ILLEGAL,
        D_ADD, D_SUB, D_SLT, D_AND, D_OR, D_XOR, D_MUL,
        D_SLL, D_SLLI, D_SRLI,
        D_ADDI, D_ANDI, D_ORI,
        D_LDB, D_LDW, D_STB, D_STW,
        D_LU12I, D_PCADDU12I,
        D_B, D_BL, D_BEQ, D_BNE, D_JIRL,
        D_CPUCFG
    } decode_t;

    typedef enum logic [2:0] {
        S_FETCH,
        S_EXEC,
        S_MEM_REQ,
        S_MEM_WB,
        S_HALT
    } state_t;

    logic [31:0] regs [0:31];
    logic [31:0] pc;
    logic [31:0] ir;
    logic [31:0] ir_pc;
    state_t      state;
    integer      reset_index;

    decode_t     decoded;
    logic [31:0] imm12;
    logic [31:0] uimm12;
    logic [31:0] imm16;
    logic [31:0] imm20;
    logic [31:0] imm26;
    logic [31:0] effective_mem_addr;
    logic [31:0] shift_reg_value;

    logic [31:0] mem_addr_q;
    logic [31:0] mem_wdata_q;
    logic [31:0] mem_rdata_q;
    logic [3:0]  mem_strb_q;
    logic        mem_wen_q;
    logic        mem_is_load_q;
    logic        mem_is_byte_q;
    logic [1:0]  mem_byte_offset_q;
    logic [4:0]  mem_rd_q;

    function automatic logic [31:0] read_reg(input logic [4:0] index);
        if (index == 5'd0) begin
            read_reg = 32'd0;
        end
        else begin
            read_reg = regs[index];
        end
    endfunction

    always_comb begin
        imm12 = {{20{ir[21]}}, ir[21:10]};
        uimm12 = {20'd0, ir[21:10]};
        imm16 = {{14{ir[25]}}, ir[25:10], 2'b00};
        imm20 = {ir[24:5], 12'b0};
        // I26 stores offs26[15:0] in [25:10] and offs26[25:16] in [9:0].
        imm26 = {{4{ir[9]}}, ir[9:0], ir[25:10], 2'b00};

        decoded = D_ILLEGAL;
        case (ir[31:22])
            10'b0000000000: begin
                if ((ir[21:15] == 7'b0000000) && (ir[14:10] == 5'b11011)) begin
                    decoded = D_CPUCFG;
                end
                else begin
                    case (ir[21:15])
                        7'b0100000: decoded = D_ADD;
                        7'b0100010: decoded = D_SUB;
                        7'b0100100: decoded = D_SLT;
                        7'b0101110: decoded = D_SLL;
                        7'b0101001: decoded = D_AND;
                        7'b0101010: decoded = D_OR;
                        7'b0101011: decoded = D_XOR;
                        7'b0111000: decoded = D_MUL;
                        default:    decoded = D_ILLEGAL;
                    endcase
                end
            end
            10'b0000000001: begin
                case (ir[21:15])
                    7'b0000001: decoded = D_SLLI;
                    7'b0001001: decoded = D_SRLI;
                    default:    decoded = D_ILLEGAL;
                endcase
            end
            10'b0000001010: decoded = D_ADDI;
            10'b0000001101: decoded = D_ANDI;
            10'b0000001110: decoded = D_ORI;
            10'b0010100000: decoded = D_LDB;
            10'b0010100010: decoded = D_LDW;
            10'b0010100100: decoded = D_STB;
            10'b0010100110: decoded = D_STW;
            default: begin
                case (ir[31:25])
                    7'b0001010: decoded = D_LU12I;
                    7'b0001110: decoded = D_PCADDU12I;
                    default: begin
                        case (ir[31:26])
                            6'b010100: decoded = D_B;
                            6'b010101: decoded = D_BL;
                            6'b010110: decoded = D_BEQ;
                            6'b010111: decoded = D_BNE;
                            6'b010011: decoded = D_JIRL;
                            default:    decoded = D_ILLEGAL;
                        endcase
                    end
                endcase
            end
        endcase
    end

    always_comb begin
        mem_valid = 1'b0;
        mem_wen   = 1'b0;
        mem_addr  = 32'd0;
        mem_strb  = 4'b0000;
        mem_wdata = 32'd0;

        case (state)
            S_FETCH: begin
                mem_valid = 1'b1;
                mem_addr  = pc;
                mem_strb  = 4'b1111;
            end
            S_MEM_REQ: begin
                mem_valid = 1'b1;
                mem_wen   = mem_wen_q;
                mem_addr  = mem_addr_q;
                mem_strb  = mem_strb_q;
                mem_wdata = mem_wdata_q;
            end
            default: begin
            end
        endcase
    end

    assign debug_pc = ir_pc;
    assign effective_mem_addr = read_reg(ir[9:5]) + imm12;
    assign shift_reg_value = read_reg(ir[14:10]);

    function automatic logic [31:0] load_byte_value(
        input logic [31:0] word,
        input logic [1:0]  byte_offset
    );
        logic [7:0] byte_value;
        begin
            case (byte_offset)
                2'd0: byte_value = word[7:0];
                2'd1: byte_value = word[15:8];
                2'd2: byte_value = word[23:16];
                default: byte_value = word[31:24];
            endcase
            load_byte_value = {{24{byte_value[7]}}, byte_value};
        end
    endfunction

    always_ff @(posedge clk) begin
        if (rst) begin
            pc              <= RESET_PC;
            ir              <= 32'd0;
            ir_pc           <= RESET_PC;
            state           <= S_FETCH;
            halted          <= 1'b0;
            commit_valid    <= 1'b0;
            commit_pc       <= 32'd0;
            mem_addr_q      <= 32'd0;
            mem_wdata_q     <= 32'd0;
            mem_rdata_q     <= 32'd0;
            mem_strb_q      <= 4'd0;
            mem_wen_q       <= 1'b0;
            mem_is_load_q   <= 1'b0;
            mem_is_byte_q   <= 1'b0;
            mem_byte_offset_q <= 2'd0;
            mem_rd_q        <= 5'd0;
            for (reset_index = 0; reset_index < 32; reset_index = reset_index + 1) begin
                regs[reset_index] <= 32'd0;
            end
        end
        else begin
            regs[0]       <= 32'd0;
            commit_valid  <= 1'b0;

            case (state)
                S_FETCH: begin
                    if (mem_ready) begin
                        ir    <= mem_rdata;
                        ir_pc <= pc;
                        pc    <= pc + 32'd4;
                        state <= S_EXEC;
                    end
                end

                S_EXEC: begin
                    case (decoded)
                        D_ADD: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) + read_reg(ir[14:10]);
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_SUB: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) - read_reg(ir[14:10]);
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_SLT: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= ($signed(read_reg(ir[9:5])) < $signed(read_reg(ir[14:10]))) ? 32'd1 : 32'd0;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_AND: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) & read_reg(ir[14:10]);
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_OR: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) | read_reg(ir[14:10]);
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_XOR: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) ^ read_reg(ir[14:10]);
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_MUL: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) * read_reg(ir[14:10]);
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_SLL: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) << shift_reg_value[4:0];
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_SLLI: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) << ir[14:10];
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_SRLI: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) >> ir[14:10];
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_ADDI: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) + imm12;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_ANDI: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) & uimm12;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_ORI: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= read_reg(ir[9:5]) | uimm12;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_LU12I: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= imm20;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_PCADDU12I: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= ir_pc + imm20;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_CPUCFG: begin
                            if (ir[4:0] != 0) begin
                                case (read_reg(ir[9:5]))
                                    32'd0: regs[ir[4:0]] <= 32'h0000_0000;
                                    32'd1: regs[ir[4:0]] <= 32'h0000_0001;
                                    default: regs[ir[4:0]] <= 32'h0000_0000;
                                endcase
                            end
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_B: begin
                            pc <= ir_pc + imm26;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_BL: begin
                            if (5'd1 != 0) regs[1] <= ir_pc + 32'd4;
                            pc <= ir_pc + imm26;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_BEQ: begin
                            if (read_reg(ir[9:5]) == read_reg(ir[4:0])) pc <= ir_pc + imm16;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_BNE: begin
                            if (read_reg(ir[9:5]) != read_reg(ir[4:0])) pc <= ir_pc + imm16;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_JIRL: begin
                            if (ir[4:0] != 0) regs[ir[4:0]] <= ir_pc + 32'd4;
                            pc <= read_reg(ir[9:5]) + imm16;
                            commit_valid <= 1'b1; commit_pc <= ir_pc; state <= S_FETCH;
                        end
                        D_LDB, D_LDW, D_STB, D_STW: begin
                            mem_addr_q        <= effective_mem_addr;
                            mem_byte_offset_q <= effective_mem_addr[1:0];
                            mem_is_byte_q     <= (decoded == D_LDB) || (decoded == D_STB);
                            mem_is_load_q     <= (decoded == D_LDB) || (decoded == D_LDW);
                            mem_wen_q         <= (decoded == D_STB) || (decoded == D_STW);
                            mem_rd_q          <= ir[4:0];
                            if ((decoded == D_STB)) begin
                                mem_strb_q  <= 4'b0001 << effective_mem_addr[1:0];
                                mem_wdata_q <= read_reg(ir[4:0]) << (effective_mem_addr[1:0] * 8);
                            end
                            else begin
                                mem_strb_q  <= 4'b1111;
                                mem_wdata_q <= read_reg(ir[4:0]);
                            end
                            state <= S_MEM_REQ;
                        end
                        default: begin
                            halted <= 1'b1;
                            state  <= S_HALT;
                        end
                    endcase
                end

                S_MEM_REQ: begin
                    if (mem_ready) begin
                        if (mem_is_load_q) begin
                            mem_rdata_q <= mem_rdata;
                            state <= S_MEM_WB;
                        end
                        else begin
                            commit_valid <= 1'b1;
                            commit_pc    <= ir_pc;
                            state <= S_FETCH;
                        end
                    end
                end

                S_MEM_WB: begin
                    if (mem_rd_q != 0) begin
                        if (mem_is_byte_q) regs[mem_rd_q] <= load_byte_value(mem_rdata_q, mem_byte_offset_q);
                        else regs[mem_rd_q] <= mem_rdata_q;
                    end
                    commit_valid <= 1'b1;
                    commit_pc    <= ir_pc;
                    state <= S_FETCH;
                end

                S_HALT: begin
                    halted <= 1'b1;
                end

                default: state <= S_HALT;
            endcase
        end
    end

endmodule
