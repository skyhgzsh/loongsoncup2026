`include "CFG.svh"

import CFG::*;

// Word-addressed asynchronous SRAM model for the CPU RAM interfaces.
// A write is sampled on every asserted clock edge; repeated writes while the
// CPU holds RAM_valid high are harmless because the data and byte strobes are
// stable for that transaction.
module sim_sram_model #(
    parameter int WORDS = 1 << ADDR_SUB_W
) (
    input logic      clk,
    input logic      valid,
    input addr_sub_t addr,
    input logic      wen,
    input data_t     wdata,
    input strb_t     strb,
    output data_t    rdata
);

    data_t mem [0:WORDS-1];

    always_comb begin
        rdata = mem[addr];
    end

    always_ff @(posedge clk) begin
        if (valid && wen) begin
            if (strb[0]) mem[addr][7:0]   <= wdata[7:0];
            if (strb[1]) mem[addr][15:8]  <= wdata[15:8];
            if (strb[2]) mem[addr][23:16] <= wdata[23:16];
            if (strb[3]) mem[addr][31:24] <= wdata[31:24];
        end
    end

    task automatic clear();
        for (int i = 0; i < WORDS; i = i + 1) begin
            mem[i] = '0;
        end
    endtask

    task automatic load_hex(input string path);
        $display("[SIM] load %s", path);
        $readmemh(path, mem);
    endtask

    task automatic load_memb(input string path);
        $display("[SIM] load %s", path);
        $readmemb(path, mem);
    endtask

    task automatic load_memb_at(input string path, input int unsigned start_word);
        $display("[SIM] load %s at word 0x%0x", path, start_word);
        $readmemb(path, mem, start_word);
    endtask

endmodule

// Pin-level asynchronous SRAM model for the board-facing CPU interface.
// Reads are combinational; writes are sampled while CE_N and WE_N are low.
module sim_board_sram_model #(
    parameter int WORDS = 1 << ADDR_SUB_W
) (
    input  logic        clk,
    inout  wire  [31:0] data,
    input  wire  [19:0] addr,
    input  wire  [ 3:0] be_n,
    input  wire         ce_n,
    input  wire         oe_n,
    input  wire         we_n
);

    data_t mem [0:WORDS-1];

    assign data = (ce_n === 1'b0 && oe_n === 1'b0 && we_n === 1'b1) ? mem[addr] : 32'bz;

    always_ff @(posedge clk) begin
        // Only sample a real write: the controls must be known-low.  During
        // the very first edge after power-up they are X in some simulators,
        // which would otherwise clobber the preloaded image.
        if (ce_n === 1'b0 && we_n === 1'b0) begin
            if (addr == 20'h0) begin
                $display("[MEM] WRITE addr0 data=%08x at %0t", data, $time);
            end
            if (!be_n[0]) mem[addr][7:0]   <= data[7:0];
            if (!be_n[1]) mem[addr][15:8]  <= data[15:8];
            if (!be_n[2]) mem[addr][23:16] <= data[23:16];
            if (!be_n[3]) mem[addr][31:24] <= data[31:24];
        end
    end

    task automatic clear();
        for (int i = 0; i < WORDS; i = i + 1) begin
            mem[i] = '0;
        end
    endtask

    task automatic load_hex(input string path);
        $display("[SIM] load %s", path);
        $readmemh(path, mem);
    endtask

    task automatic load_memb(input string path);
        $display("[SIM] load %s", path);
        $readmemb(path, mem);
    endtask

    task automatic load_memb_at(input string path, input int unsigned start_word);
        $display("[SIM] load %s at word 0x%0x", path, start_word);
        $readmemb(path, mem, start_word);
    endtask

endmodule
