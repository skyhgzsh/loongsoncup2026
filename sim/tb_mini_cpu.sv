`timescale 1ns/1ps

module tb_mini_cpu;
    localparam logic [31:0] MEM_BASE = 32'h1c00_0000;
    localparam logic [31:0] DONE_ADDR = 32'h1c00_10fc;

    logic        clk = 1'b0;
    logic        rst = 1'b1;
    logic        mem_valid;
    logic        mem_wen;
    logic [31:0] mem_addr;
    logic [3:0]  mem_strb;
    logic [31:0] mem_wdata;
    logic [31:0] mem_rdata;
    logic        mem_ready = 1'b1;
    logic        halted;
    logic [31:0] debug_pc;
    logic        commit_valid;
    logic [31:0] commit_pc;
    logic [31:0] memory [0:4095];

    integer i;
    integer cycles;
    string program_hex;

    MiniCPU dut (
        .clk(clk), .rst(rst),
        .mem_valid(mem_valid), .mem_wen(mem_wen), .mem_addr(mem_addr),
        .mem_strb(mem_strb), .mem_wdata(mem_wdata), .mem_rdata(mem_rdata),
        .mem_ready(mem_ready), .halted(halted), .debug_pc(debug_pc),
        .commit_valid(commit_valid), .commit_pc(commit_pc)
    );

    always #5 clk = ~clk;

    function automatic integer word_index(input logic [31:0] address);
        word_index = (address - MEM_BASE) >> 2;
    endfunction

    always_comb begin
        mem_rdata = 32'd0;
        if ((mem_addr >= MEM_BASE) && (mem_addr < (MEM_BASE + 32'd16384))) begin
            mem_rdata = memory[word_index(mem_addr)];
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            cycles <= 0;
        end
        else begin
            cycles <= cycles + 1;
            if (mem_valid && mem_ready && mem_wen &&
                (mem_addr >= MEM_BASE) && (mem_addr < (MEM_BASE + 32'd16384))) begin
                for (i = 0; i < 4; i = i + 1) begin
                    if (mem_strb[i]) memory[word_index(mem_addr)][8*i +: 8] <= mem_wdata[8*i +: 8];
                end
                if (mem_addr == DONE_ADDR) begin
                    if (memory[1024] !== 32'd8 ||
                        memory[1026] !== 32'd85 ||
                        memory[1027] !== 32'd5 ||
                        memory[1028] !== 32'd1 ||
                        memory[1029] !== 32'd1 ||
                        memory[1030] !== 32'd1 ||
                        memory[1031] !== 32'd7 ||
                        memory[1032] !== 32'd128 ||
                        memory[1033] !== 32'd6 ||
                        memory[1034] !== 32'd96 ||
                        memory[1035] !== 32'd12 ||
                        memory[1036] !== 32'd12 ||
                        memory[1037] !== 32'd15 ||
                        memory[1038] !== 32'd0 ||
                        memory[1039] !== 32'h1c00_0040 ||
                        memory[1040] !== 32'd8 ||
                        memory[1041] !== 32'hffff_ff80 ||
                        memory[1042] !== 32'd85 ||
                        memory[1044] !== 32'h0000_005a) begin
                        $display("results: %08x %08x %08x %08x %08x %08x %08x %08x", memory[1024], memory[1026], memory[1027], memory[1028], memory[1029], memory[1030], memory[1031], memory[1032]);
                        $display("         %08x %08x %08x %08x %08x %08x %08x %08x", memory[1033], memory[1034], memory[1035], memory[1036], memory[1037], memory[1038], memory[1039], memory[1040]);
                        $display("         %08x %08x %08x", memory[1041], memory[1042], memory[1044]);
                        $fatal(1, "mini CPU result mismatch");
                    end
                    $display("[SIM] mini CPU passed in %0d cycles", cycles);
                    $finish;
                end
            end
            if (halted) $fatal(1, "mini CPU halted at PC %08x", debug_pc);
            if (cycles > 2000) $fatal(1, "mini CPU timeout at PC %08x", debug_pc);
        end
    end

    initial begin
        for (i = 0; i < 4096; i = i + 1) memory[i] = 32'd0;
        if (!$value$plusargs("PROGRAM=%s", program_hex)) begin
            $fatal(1, "PROGRAM=<hex file> is required");
        end
        $readmemh(program_hex, memory);
        repeat (2) @(posedge clk);
        rst = 1'b0;
    end
endmodule
