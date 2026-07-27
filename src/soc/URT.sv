`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module URT (
    input logic clk,
    input logic rst,

    output logic Tx,
    input  logic Rx,

    input  logic     ISU_URT_valid,
    input  MEM_req_t ISU_URT_data,
    output logic     URT_ISU_ready,

    output logic     URT_ISU_valid,
    output GPR_W_t   URT_ISU_data,
    input  logic     ISU_URT_ready
);

    // addr is word addressed ([21:2]).  The byte registers used by the
    // supervisor therefore occupy the following word/lane combinations:
    //   +0 DATA : word 0, byte lane 0
    //   +3 CTRL : word 0, byte lane 3
    //   +5 STAT : word 1, byte lane 1
    // Only byte accesses are defined for this small UART subset.
    localparam logic [1:0] UART_WORD_DATA = UART_DATA_OFFS[3:2];
    localparam logic [1:0] UART_WORD_CTRL = UART_CTRL_OFFS[3:2];
    localparam logic [1:0] UART_WORD_STAT = UART_STAT_OFFS[3:2];
    localparam strb_t UART_STRB_DATA = strb_t'(4'b1 << UART_DATA_OFFS[1:0]);
    localparam strb_t UART_STRB_CTRL = strb_t'(4'b1 << UART_CTRL_OFFS[1:0]);
    localparam strb_t UART_STRB_STAT = strb_t'(4'b1 << UART_STAT_OFFS[1:0]);

    logic [1:0] req_word;
    logic       req_data;
    logic       req_ctrl;
    logic       req_stat;
    logic [7:0] req_wbyte;

    logic       tx_on_q;
    logic       tx_start_q;
    logic [7:0] tx_data_q;
    logic       txd_raw;
    logic       tx_busy;

    logic       rxd_data_ready;
    logic       rxd_clear;
    logic [7:0] rxd_data;

    // A read has no device-side wait state.  This one-entry response register
    // only preserves the result if writeback is temporarily back-pressured.
    logic     rsp_valid_q;
    GPR_W_t rsp_data_q;
    logic     req_fire;
    logic     rsp_fire;
    data_t    read_rdata;

    async_transmitter #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_async_transmitter (
        .clk      (clk),
        .TxD_start(tx_start_q),
        .TxD_data (tx_data_q),
        .TxD      (txd_raw),
        .TxD_busy (tx_busy)
    );

    async_receiver #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_async_receiver (
        .clk           (clk),
        .RxD           (Rx),
        .RxD_data_ready(rxd_data_ready),
        .RxD_clear     (rxd_clear),
        .RxD_data      (rxd_data)
    );

    always_comb begin
        req_word = ISU_URT_data.addr[3:2];
        req_data = req_word == UART_WORD_DATA && ISU_URT_data.strb == UART_STRB_DATA;
        req_ctrl = req_word == UART_WORD_CTRL && ISU_URT_data.strb == UART_STRB_CTRL;
        req_stat = req_word == UART_WORD_STAT && ISU_URT_data.strb == UART_STRB_STAT;

        unique case (ISU_URT_data.strb)
            4'b0001: req_wbyte = ISU_URT_data.wdata[7:0];
            4'b0010: req_wbyte = ISU_URT_data.wdata[15:8];
            4'b0100: req_wbyte = ISU_URT_data.wdata[23:16];
            4'b1000: req_wbyte = ISU_URT_data.wdata[31:24];
            default: req_wbyte = '0;
        endcase

        read_rdata = '0;
        if (req_data) begin
            read_rdata = ISU_URT_data.sign ? {{24{rxd_data[7]}}, rxd_data}
                                              : {24'b0, rxd_data};
        end
        else if (req_stat) begin
            // bit 0 reports a received byte; bit 5 is TX_READY.  tx_start_q
            // closes the one-cycle gap before async_transmitter raises busy.
            // The emulator has no serial shift time, so its tx_on status is
            // equivalent to tx_on && !(tx_busy || tx_start_q) here.
            read_rdata[0] = rxd_data_ready;
            read_rdata[5] = tx_on_q && !(tx_busy || tx_start_q);
        end

        URT_ISU_valid = !rst && rsp_valid_q;
        URT_ISU_data  = rsp_data_q;
        rsp_fire      = rsp_valid_q && ISU_URT_ready;

        // Writes do not allocate a response entry.  A read may replace a
        // response consumed in this cycle, so adjacent UART reads remain
        // one request per cycle when writeback is ready.
        if (rst) begin
            URT_ISU_ready = 1'b0;
        end
        else if (!rsp_valid_q || ISU_URT_ready || !ISU_URT_valid) begin
            URT_ISU_ready = 1'b1;
        end
        else begin
            URT_ISU_ready = ISU_URT_data.wen;
        end
        req_fire = ISU_URT_valid && URT_ISU_ready;
        // Clear in the same edge that captures a DATA read.  The response
        // uses the pre-edge byte, while the next request observes RX_READY=0.
        rxd_clear = rst || (req_fire && !ISU_URT_data.wen && req_data);

        // Disable drives the UART pin back to its idle value.  A DATA write
        // while disabled is deliberately acknowledged but does not start TX;
        // this also makes the supervisor's DLL setup write harmless.
        Tx = (!rst && tx_on_q) ? txd_raw : 1'b1;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            tx_on_q      <= 1'b0;
            tx_start_q   <= 1'b0;
            tx_data_q    <= '0;
            rsp_valid_q  <= 1'b0;
            rsp_data_q   <= '0;
        end
        else begin
            // Both async helpers consume pulse-style controls.
            tx_start_q <= 1'b0;

            if (rsp_fire) begin
                rsp_valid_q <= 1'b0;
            end

            if (req_fire) begin
                if (ISU_URT_data.wen) begin
                    if (req_ctrl) begin
                        tx_on_q <= req_wbyte[0];
                    end
                    if (req_data && tx_on_q) begin
                        tx_data_q  <= req_wbyte;
                        tx_start_q <= 1'b1;
                    end
                end
                else begin
                    rsp_valid_q       <= 1'b1;
                    rsp_data_q.data   <= read_rdata;
                    rsp_data_q.rd     <= ISU_URT_data.extra;
`ifdef SIMU
                    rsp_data_q.Commit      <= ISU_URT_data.Commit;
                    rsp_data_q.Commit.data <= read_rdata;
`endif
                end
            end
        end
    end

endmodule
