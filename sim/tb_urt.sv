`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module urt_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic Rx  = 1'b1;
    logic Tx;
    logic [15:0] leds;
    logic [7:0]  dpy0;
    logic [7:0]  dpy1;

    logic     req_valid;
    MEM_req_t req_data;
    logic     req_ready;
    logic     rsp_valid;
    GPR_W_t   rsp_data;
    logic     rsp_ready = 1'b1;

    URT dut (
        .clk          (clk),
        .rst          (rst),
        .Tx           (Tx),
        .Rx           (Rx),
        .ISU_URT_valid(req_valid),
        .ISU_URT_data (req_data),
        .URT_ISU_ready(req_ready),
        .URT_ISU_valid(rsp_valid),
        .URT_ISU_data (rsp_data),
        .ISU_URT_ready(rsp_ready),
        .leds         (leds),
        .dpy0         (dpy0),
        .dpy1         (dpy1)
    );

    always #5 clk = ~clk;

    function automatic MEM_req_t byte_request(
        input logic wen,
        input logic [1:0] word,
        input strb_t strb,
        input logic [7:0] value,
        input logic sign,
        input gpr_t rd
    );
        MEM_req_t request;
        begin
            request       = '0;
            request.wen   = wen;
            request.addr  = addr_sub_t'(word);
            request.strb  = strb;
            request.sign  = sign;
            request.extra = rd;
            unique case (strb)
                4'b0001: request.wdata[7:0]   = value;
                4'b0010: request.wdata[15:8]  = value;
                4'b0100: request.wdata[23:16] = value;
                4'b1000: request.wdata[31:24] = value;
                default: request.wdata = '0;
            endcase
            return request;
        end
    endfunction

    task automatic issue_request(input MEM_req_t request);
        begin
            // Present a request before a rising edge, then hold it until the
            // ready/valid handshake.  The device is allowed to take a write
            // in one cycle and a read whenever its response slot is free.
            @(negedge clk);
            req_data  = request;
            req_valid = 1'b1;
            do begin
                @(posedge clk);
            end while (!req_ready);
            @(negedge clk);
            req_valid = 1'b0;
            req_data  = '0;
        end
    endtask

    task automatic read_byte(
        input logic [1:0] word,
        input strb_t strb,
        input logic sign,
        input gpr_t rd,
        output data_t value
    );
        MEM_req_t request;
        begin
            request = byte_request(1'b0, word, strb, '0, sign, rd);
            issue_request(request);
            do begin
                @(posedge clk);
            end while (!rsp_valid);
            if (rsp_data.rd !== rd) begin
                $fatal(1, "UART response rd=%0d, expected %0d", rsp_data.rd, rd);
            end
            value = rsp_data.data;
        end
    endtask

    task automatic send_rx_byte(input logic [7:0] value);
        begin
            // SIMU mode samples one serial bit per clock.  Present the start,
            // eight LSB-first data bits, and the stop bit at successive edges.
            @(negedge clk);
            Rx = 1'b0;
            @(posedge clk);
            for (int i = 0; i < 8; i = i + 1) begin
                @(negedge clk);
                Rx = value[i];
                @(posedge clk);
            end
            @(negedge clk);
            Rx = 1'b1;
            @(posedge clk);
        end
    endtask

    data_t status;
    data_t received;
    MEM_req_t request;

    initial begin
        req_valid = 1'b0;
        req_data  = '0;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        // Initially both status bits are low, and the gated UART output idles
        // high even though the asynchronous transmitter is not resettable.
        read_byte(2'd1, 4'b0010, 1'b0, 5'd1, status);
        if (status !== '0 || Tx !== 1'b1) begin
            $fatal(1, "unexpected UART reset status=%08x Tx=%b", status, Tx);
        end
        if (leds[5] !== 1'b1 || leds[4:0] !== '0) begin
            $fatal(1, "UART byte 5 access LED mapping is incorrect: %b", leds[5:0]);
        end

        // +3, byte lane 3: enable serial output.  +5 must then report TX_READY.
        request = byte_request(1'b1, 2'd0, 4'b1000, 8'h01, 1'b0, '0);
        issue_request(request);
        if (leds[3] !== 1'b1 || leds[0] !== 1'b0 || leds[1] !== 1'b0 ||
            leds[2] !== 1'b0 || leds[4] !== 1'b0 || leds[5] !== 1'b1) begin
            $fatal(1, "UART byte 3 access LED mapping is incorrect: %b", leds[5:0]);
        end
        if (leds[15] !== 1'b1) begin
            $fatal(1, "LED15 did not reflect UART TX enable");
        end
        read_byte(2'd1, 4'b0010, 1'b0, 5'd2, status);
        if (status !== 32'h0000_0020) begin
            $fatal(1, "TX_READY missing after enable: %08x", status);
        end

        // +0 launches a byte only after enable.  In SIMU it begins with a
        // start bit on the following clock, then returns to TX_READY.
        request = byte_request(1'b1, 2'd0, 4'b0001, 8'hA5, 1'b0, '0);
        issue_request(request);
        if (leds[0] !== 1'b1 || leds[7:6] !== 2'b01 || leds[13:8] !== 6'b101001) begin
            $fatal(1, "UART data debug LEDs are incorrect: %b", leds[13:0]);
        end
        if (dpy0 !== 8'h92 || dpy1 !== 8'h88) begin
            $fatal(1, "UART debug display=%02x%02x, expected 8892", dpy1, dpy0);
        end
        repeat (2) @(posedge clk);
        if (Tx !== 1'b0) begin
            $fatal(1, "UART did not emit the TX start bit");
        end
        repeat (12) @(posedge clk);
        read_byte(2'd1, 4'b0010, 1'b0, 5'd3, status);
        if (status !== 32'h0000_0020) begin
            $fatal(1, "TX_READY did not recover: %08x", status);
        end

        // Receive a negative byte, verify status, then verify that the +0
        // byte read captures the old byte and clears RX_READY in the same edge.
        send_rx_byte(8'hA6);
        read_byte(2'd1, 4'b0010, 1'b0, 5'd4, status);
        if (status !== 32'h0000_0021) begin
            $fatal(1, "RX_READY missing after receive: %08x", status);
        end
        read_byte(2'd0, 4'b0001, 1'b1, 5'd5, received);
        if (received !== 32'hFFFF_FFA6) begin
            $fatal(1, "UART DATA read=%08x, expected ffffffa6", received);
        end
        read_byte(2'd1, 4'b0010, 1'b0, 5'd6, status);
        if (status !== 32'h0000_0020) begin
            $fatal(1, "RX_READY was not cleared: %08x", status);
        end

        // Disable returns Tx to its idle state and makes TX_READY low.
        request = byte_request(1'b1, 2'd0, 4'b1000, 8'h00, 1'b0, '0);
        issue_request(request);
        if (leds[15] !== 1'b0) begin
            $fatal(1, "LED15 did not clear after UART TX disable");
        end
        read_byte(2'd1, 4'b0010, 1'b0, 5'd7, status);
        if (status !== '0 || Tx !== 1'b1) begin
            $fatal(1, "UART disable failed: status=%08x Tx=%b", status, Tx);
        end

        $display("[SIM] UART register and serial-path test passed");
        $finish;
    end
endmodule
