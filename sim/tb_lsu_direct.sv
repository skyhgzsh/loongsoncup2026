`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

module lsu_direct_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic rxd = 1'b1;
    logic txd;

    logic     ifu_valid;
    IFU_LSU_t ifu_data;
    logic     ifu_ready;
    logic     ifu_rsp_valid;
    LSU_IFU_t ifu_rsp_data;
    logic     ifu_rsp_ready = 1'b1;

    logic     isu_valid;
    ISU_LSU_t isu_data;
    logic     isu_ready;
    logic     wbu_valid;
    WBU_t     wbu_data;
    logic     wbu_ready = 1'b1;

    tri [31:0] base_data;
    tri [31:0] ext_data;
    logic [19:0] base_addr;
    logic [3:0]  base_be_n;
    logic        base_ce_n;
    logic        base_oe_n;
    logic        base_we_n;
    logic [19:0] ext_addr;
    logic [3:0]  ext_be_n;
    logic        ext_ce_n;
    logic        ext_oe_n;
    logic        ext_we_n;

    logic [31:0] base_mem [0:1023];
    logic [31:0] ext_mem  [0:1023];

    LSU dut (
        .clk,
        .rst,
        .IFU_LSU_valid(ifu_valid),
        .IFU_LSU_data (ifu_data),
        .LSU_IFU_ready(ifu_ready),
        .LSU_IFU_valid(ifu_rsp_valid),
        .LSU_IFU_data (ifu_rsp_data),
        .IFU_LSU_ready(ifu_rsp_ready),
        .ISU_LSU_valid(isu_valid),
        .ISU_LSU_data (isu_data),
        .LSU_ISU_ready(isu_ready),
        .LSU_WBU_valid(wbu_valid),
        .LSU_WBU_data (wbu_data),
        .WBU_LSU_ready(wbu_ready),
        .base_ram_data(base_data),
        .base_ram_addr(base_addr),
        .base_ram_be_n(base_be_n),
        .base_ram_ce_n(base_ce_n),
        .base_ram_oe_n(base_oe_n),
        .base_ram_we_n(base_we_n),
        .ext_ram_data(ext_data),
        .ext_ram_addr(ext_addr),
        .ext_ram_be_n(ext_be_n),
        .ext_ram_ce_n(ext_ce_n),
        .ext_ram_oe_n(ext_oe_n),
        .ext_ram_we_n(ext_we_n),
        .txd,
        .rxd
    );

    assign base_data = (!base_ce_n && !base_oe_n && base_we_n)
                     ? base_mem[base_addr[9:0]] : 32'bz;
    assign ext_data  = (!ext_ce_n && !ext_oe_n && ext_we_n)
                     ? ext_mem[ext_addr[9:0]] : 32'bz;

    always @(posedge clk) begin
        if (!base_ce_n && !base_we_n) begin
            if (!base_be_n[0]) base_mem[base_addr[9:0]][7:0]   <= base_data[7:0];
            if (!base_be_n[1]) base_mem[base_addr[9:0]][15:8]  <= base_data[15:8];
            if (!base_be_n[2]) base_mem[base_addr[9:0]][23:16] <= base_data[23:16];
            if (!base_be_n[3]) base_mem[base_addr[9:0]][31:24] <= base_data[31:24];
        end
        if (!ext_ce_n && !ext_we_n) begin
            if (!ext_be_n[0]) ext_mem[ext_addr[9:0]][7:0]   <= ext_data[7:0];
            if (!ext_be_n[1]) ext_mem[ext_addr[9:0]][15:8]  <= ext_data[15:8];
            if (!ext_be_n[2]) ext_mem[ext_addr[9:0]][23:16] <= ext_data[23:16];
            if (!ext_be_n[3]) ext_mem[ext_addr[9:0]][31:24] <= ext_data[31:24];
        end
    end

    always #5 clk = ~clk;

    task automatic expect_uart_byte(input logic [7:0] expected);
        begin
            // SIMULATION mode in async.v emits one start/data/stop bit per
            // clock.  Sample at negedges so each value is stable after the
            // transmitter's posedge state transition.
            @(negedge clk);
            while (txd !== 1'b0) @(negedge clk);
            for (int i = 0; i < 8; i++) begin
                @(negedge clk);
                if (txd !== expected[i]) begin
                    $fatal(1, "UART TX bit[%0d]=%b expected %b",
                           i, txd, expected[i]);
                end
            end
            @(negedge clk);
            if (txd !== 1'b1) begin
                $fatal(1, "UART TX stop bit=%b", txd);
            end
        end
    endtask

    task automatic issue_data(
        input OpLsu_t op,
        input logic [24:0] addr,
        input data_t data,
        input gpr_t gr,
        output data_t result
    );
        begin
            isu_data      = '0;
            isu_data.oplsu = op;
            isu_data.addr_dom = addr[ADDR_DOM_H:ADDR_DOM_L];
            isu_data.addr_sub = addr[ADDR_SUB_H:0];
            isu_data.data = data;
            isu_data.gr   = gr;
            result        = '0;

            @(negedge clk);
            isu_valid = 1'b1;
            while (!isu_ready) @(negedge clk);
            @(negedge clk);
            isu_valid = 1'b0;
            isu_data  = '0;

            if (op == LsuLdB || op == LsuLdW) begin
                while (!wbu_valid) @(negedge clk);
                result = wbu_data.data;
                if (wbu_data.gr !== gr) begin
                    $fatal(1, "LSU response register=%0d expected=%0d", wbu_data.gr, gr);
                end
                @(negedge clk);
            end
        end
    endtask

    data_t result;
    localparam logic [24:0] BASE0 = BASE_RAM_START[24:0];
    localparam logic [24:0] EXT0  = EXT_RAM_START[24:0];
    localparam logic [24:0] UART0 = UART_BASE_ADDR[24:0];

    initial begin
        ifu_valid = 1'b0;
        ifu_data  = '0;
        isu_valid = 1'b0;
        isu_data  = '0;
        for (int i = 0; i < 1024; i++) begin
            base_mem[i] = '0;
            ext_mem[i]  = '0;
        end
        base_mem[3] = 32'h80ff_a512;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        issue_data(LsuLdB, BASE0 + 25'd14, '0, 5'd3, result);
        if (result !== 32'hffff_ffff) begin
            $fatal(1, "BaseRAM signed byte load=%08x", result);
        end

        issue_data(LsuStB, BASE0 + 25'd14, 32'h0000_007e, '0, result);
        issue_data(LsuLdW, BASE0 + 25'd12, '0, 5'd4, result);
        if (result !== 32'h807e_a512) begin
            $fatal(1, "BaseRAM byte store result=%08x", result);
        end

        issue_data(LsuStW, EXT0 + 25'd16, 32'h1234_5678, '0, result);
        issue_data(LsuLdW, EXT0 + 25'd16, '0, 5'd5, result);
        if (result !== 32'h1234_5678) begin
            $fatal(1, "ExtRAM word readback=%08x", result);
        end

        issue_data(LsuLdB, UART0 + 25'd5, '0, 5'd6, result);
        if (result[5] !== 1'b1 || result[0] !== 1'b0) begin
            $fatal(1, "UART initial status=%08x", result);
        end

        issue_data(LsuStB, UART0 + 25'd3, 32'h0000_0001, '0, result);
        issue_data(LsuLdB, UART0 + 25'd5, '0, 5'd7, result);
        if (result[5] !== 1'b1) begin
            $fatal(1, "UART LCR write changed TX_READY: %08x", result);
        end

        // Exercise the supervisor's setup writes.  +1/+2/+4 are accepted and
        // intentionally ignored by the fixed-baud implementation.
        issue_data(LsuStB, UART0 + 25'd2, 32'h0000_0007, '0, result);
        issue_data(LsuStB, UART0 + 25'd3, 32'h0000_0080, '0, result);
        issue_data(LsuStB, UART0 + 25'd1, '0, '0, result);
        issue_data(LsuStB, UART0, 32'h0000_000e, '0, result);
        issue_data(LsuStB, UART0 + 25'd3, 32'h0000_0003, '0, result);
        issue_data(LsuStB, UART0 + 25'd4, '0, '0, result);
        fork
            issue_data(LsuStB, UART0, 32'h0000_00a5, '0, result);
            expect_uart_byte(8'ha5);
        join

        repeat (15) @(negedge clk);
        issue_data(LsuLdB, UART0 + 25'd5, '0, 5'd8, result);
        if (result[5] !== 1'b1) begin
            $fatal(1, "UART TX did not return ready: %08x", result);
        end

        $display("[SIM] LSU BaseRAM/ExtRAM/UART test passed");
        $finish;
    end
endmodule
