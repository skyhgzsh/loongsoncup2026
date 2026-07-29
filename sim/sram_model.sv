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
