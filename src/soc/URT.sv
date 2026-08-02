`include "CFG.svh"
`include "BUS.svh"
`include "ISA.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// UART is a memory functional unit. ISU selects it using the effective
// address; it owns its request/response slot and has no LSU dependency.
module URT (
    input logic clk,
    input logic rst,

    input  logic     ISU_URT_valid,
    input  ISU_LSU_t ISU_URT_data,
    output logic     URT_ISU_ready,

    output logic URT_WBU_valid,
    output WBU_t URT_WBU_data,
    input  logic WBU_URT_ready,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
`endif

    output logic txd,
    input  wire  rxd
);

    logic         req_store;
    logic         req_word;
    logic [24:0]  uart_addr;
    logic [5:0]   uart_offset;
    logic         uart_data_access;
    logic         uart_req_data;
    logic         uart_req_ctrl;
    logic         uart_req_stat;
    logic [7:0]   uart_wbyte;
    logic         uart_tx_on;
    logic         uart_tx_start;
    logic [7:0]   uart_tx_data;
    logic         uart_txd_raw;
    logic         uart_tx_busy;
    logic         uart_rx_ready;
    logic         uart_rx_clear;
    logic [7:0]   uart_rx_data;
    data_t        uart_read_data;
    logic         req_fire;
    logic         rsp_fire;

    async_transmitter #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_async_transmitter (
        .clk      (clk),
        .TxD_start(uart_tx_start),
        .TxD_data (uart_tx_data),
        .TxD      (uart_txd_raw),
        .TxD_busy (uart_tx_busy)
    );

    async_receiver #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_async_receiver (
        .clk           (clk),
        .RxD           (rxd),
        .RxD_data_ready(uart_rx_ready),
        .RxD_clear     (uart_rx_clear),
        .RxD_data      (uart_rx_data)
    );

    always_comb begin
        req_store        = ISU_URT_data.oplsu inside {LsuStB, LsuStW};
        req_word         = ISU_URT_data.oplsu inside {LsuLdW, LsuStW};
        uart_addr        = ISU_URT_data.addr[ADDR_H:0] - UART_BASE_ADDR[ADDR_H:0];
        uart_offset      = uart_addr[5:0];
        uart_data_access = !req_word && uart_offset == UART_DATA_OFFS[5:0];
        uart_req_data    = uart_data_access;
        uart_req_ctrl    = req_store && !req_word && uart_offset == UART_CTRL_OFFS[5:0];
        uart_req_stat    = !req_store && !req_word && uart_offset == UART_STAT_OFFS[5:0];
        uart_wbyte       = ISU_URT_data.data[7:0];

        uart_read_data = '0;
        if (!req_store && uart_req_data) begin
            uart_read_data = {{24{uart_rx_data[7]}}, uart_rx_data};
        end
        else if (uart_req_stat) begin
            uart_read_data[0] = uart_rx_ready;
            uart_read_data[5] = uart_tx_on && !(uart_tx_busy || uart_tx_start);
        end

        URT_ISU_ready = !rst && (!URT_WBU_valid || WBU_URT_ready);
        req_fire      = ISU_URT_valid && URT_ISU_ready;
        rsp_fire      = URT_WBU_valid && WBU_URT_ready;
        uart_rx_clear = rst || (req_fire && !req_store && uart_req_data);
        txd           = (!rst && uart_tx_on) ? uart_txd_raw : 1'b1;

`ifdef SIMU
        trace_isu_valid  = !rst && ISU_URT_valid;
        trace_store_done = !rst && req_fire && req_store;
        trace_commit     = ISU_URT_data.Commit;
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            uart_tx_on     <= 1'b0;
            uart_tx_start  <= 1'b0;
            uart_tx_data   <= '0;
            URT_WBU_valid  <= 1'b0;
            URT_WBU_data   <= '0;
        end
        else begin
            uart_tx_start <= 1'b0;
            if (rsp_fire) begin
                URT_WBU_valid <= 1'b0;
            end
            if (req_fire) begin
                if (req_store) begin
                    if (uart_req_ctrl) begin
                        uart_tx_on <= uart_wbyte[0];
                    end
                    if (uart_req_data && uart_tx_on) begin
                        uart_tx_data  <= uart_wbyte;
                        uart_tx_start <= 1'b1;
                    end
                end
                else begin
                    URT_WBU_valid      <= 1'b1;
                    URT_WBU_data       <= '0;
                    URT_WBU_data.data  <= uart_read_data;
                    URT_WBU_data.gr    <= ISU_URT_data.gr;
`ifdef SIMU
                    URT_WBU_data.Commit      <= ISU_URT_data.Commit;
                    URT_WBU_data.Commit.data <= uart_read_data;
`endif
                end
            end
        end
    end

endmodule
