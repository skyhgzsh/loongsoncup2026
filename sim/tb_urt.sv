`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

module urt_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic rxd = 1'b1;
    logic txd;

    logic     req_valid;
    ISU_LSU_t req_data;
    logic     req_ready;
    logic     rsp_valid;
    WBU_t     rsp_data;
    logic     rsp_ready = 1'b1;

`ifdef SIMU
    logic    trace_isu_valid;
    logic    trace_store_done;
    Commit_t trace_commit;
`endif

    URT dut (
        .clk,
        .rst,
        .ISU_URT_valid(req_valid),
        .ISU_URT_data (req_data),
        .URT_ISU_ready(req_ready),
        .URT_ISU_valid(rsp_valid),
        .URT_ISU_data (rsp_data),
        .ISU_URT_ready(rsp_ready),
`ifdef SIMU
        .trace_isu_valid(trace_isu_valid),
        .trace_store_done(trace_store_done),
        .trace_commit    (trace_commit),
`endif
        .txd,
        .rxd
    );

    always #5 clk = ~clk;

    function automatic ISU_LSU_t request(
        input OpLsu_t      op,
        input logic [ 5:0] offset,
        input data_t       data,
        input gpr_t        gr
    );
        ISU_LSU_t item;
        begin
            item       = '0;
            item.oplsu = op;
            item.addr  = waddr_t'(UART_BASE_ADDR[ADDR_H:0] + waddr_t'(offset));
            item.data  = data;
            item.gr    = gr;
            return item;
        end
    endfunction

    task automatic issue_request(input ISU_LSU_t item);
        begin
            @(negedge clk);
            req_data  = item;
            req_valid = 1'b1;
            do begin
                @(posedge clk);
            end while (!req_ready);
            @(negedge clk);
            req_valid = 1'b0;
            req_data  = '0;
        end
    endtask

    task automatic read_reg(
        input logic [5:0] offset,
        input gpr_t       gr,
        output data_t     value
    );
        begin
            issue_request(request(LsuLdB, offset, '0, gr));
            do begin
                @(posedge clk);
            end while (!rsp_valid);
            if (rsp_data.gr !== gr) begin
                $fatal(1, "UART response gr=%0d, expected %0d", rsp_data.gr, gr);
            end
            value = rsp_data.data;
            @(negedge clk);
        end
    endtask

    task automatic write_reg(input logic [5:0] offset, input logic [7:0] value);
        begin
            issue_request(request(LsuStB, offset, {24'b0, value}, '0));
        end
    endtask

    task automatic expect_tx_byte(input logic [7:0] expected);
        begin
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

    task automatic send_rx_byte(input logic [7:0] value);
        begin
            @(negedge clk);
            rxd = 1'b0;
            @(posedge clk);
            for (int i = 0; i < 8; i++) begin
                @(negedge clk);
                rxd = value[i];
                @(posedge clk);
            end
            @(negedge clk);
            rxd = 1'b1;
            @(posedge clk);
        end
    endtask

    data_t status;
    data_t received;

    initial begin
        req_valid = 1'b0;
        req_data  = '0;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        read_reg(UART_STAT_OFFS[5:0], 5'd1, status);
        if (status[6] !== 1'b1 || status[5] !== 1'b1 || status[0] !== 1'b0 || txd !== 1'b1) begin
            $fatal(1, "unexpected UART reset status=%08x txd=%b", status, txd);
        end

        write_reg(UART_CTRL_OFFS[5:0], 8'h80);
        write_reg(UART_DATA_OFFS[5:0], 8'h0e);
        write_reg(UART_CTRL_OFFS[5:0], 8'h03);
        write_reg(UART_DATA_OFFS[5:0], 8'ha5);
        expect_tx_byte(8'ha5);

        repeat (15) @(negedge clk);
        read_reg(UART_STAT_OFFS[5:0], 5'd2, status);
        if (status[5] !== 1'b1 || status[0] !== 1'b0) begin
            $fatal(1, "UART TX did not return ready: %08x", status);
        end

        send_rx_byte(8'ha6);
        read_reg(UART_STAT_OFFS[5:0], 5'd3, status);
        if (status[0] !== 1'b1) begin
            $fatal(1, "RX_READY missing after receive: %08x", status);
        end

        read_reg(UART_DATA_OFFS[5:0], 5'd4, received);
        if (received !== 32'hffff_ffa6) begin
            $fatal(1, "UART DATA read=%08x, expected ffffffa6", received);
        end

        read_reg(UART_STAT_OFFS[5:0], 5'd5, status);
        if (status[0] !== 1'b0) begin
            $fatal(1, "RX_READY was not cleared: %08x", status);
        end

        $display("[SIM] UART register and serial-path test passed");
        $finish;
    end
endmodule
