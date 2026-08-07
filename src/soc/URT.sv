`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

// 16550-compatible subset UART built on the async_transmitter / async_receiver
// cores from async.v.  This module only owns the register map, the LSU
// handshake and the byte-level buffering; the serial bit stream, baud-rate
// generation and Rx oversampling live in async.v.
//
// Register map (+0 DATA, +1 DLH, +2 FCR, +3 LCR, +4 MCR, +5 STATUS):
//   +0 write  : start a TX frame when DLAB=0 and the transmitter is armed;
//               otherwise (DLAB=1) it is the DLL divisor write.
//   +0 read   : return the last received byte (sign extended) and clear RX_READY.
//   +3 write  : LCR.  Writing 0x03 arms the transmitter (tx_en) and clears
//               DLAB; until that point txd stays idle high and DATA writes
//               are ignored.  This keeps the supervisor divisor sequence
//               (+3=0x80, +1=0x00, +0=0x0e, +3=0x03) from emitting frames.
//   +5 read   : bit0 RX_READY, bit5 TX_READY, bit6 TX_EMPTY.
module URT (
    input logic clk,
    input logic rst,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
`endif

    input  logic     ISU_URT_valid,
    input  ISU_LSU_t ISU_URT_data,
    output logic     URT_ISU_ready,
    output logic     URT_ISU_valid,
    output WBU_t     URT_ISU_data,
    input  logic     ISU_URT_ready,

    output logic txd,
    input  wire  rxd
);

    // One pipeline register on each serial direction: rxd is synchronized
    // before sampling, txd is a registered output.
    (* iob = "true" *)logic rxd_d;
    (* iob = "true" *)logic txd_q;

    // Registers
    logic [7:0] lcr;
    logic       dlab;
    logic       tx_en;

    // TX byte buffering: the monitor polls TX_READY before writing, so a
    // single pending byte is enough.  The async core is started one cycle
    // after the write is accepted so the start bit lines up with the
    // testbench sample points.
    logic       tx_pend_valid;
    logic [7:0] tx_pend_data;
    logic [7:0] tx_data;
    logic       tx_start;
    logic       tx_busy_d;

    // RX byte capture: latch RxD_data on the ready edge and clear the async
    // ready flag afterwards so the next byte produces a fresh edge.
    logic       rx_dready_q;
    logic [7:0] rx_data;
    logic       rx_ready;

    data_t status;

    // Request/response slot.
    logic        req_state;
    logic        rsp_pend;
    agr_t        rsp_gr;
    logic  [5:0] rsp_off;
    data_t       rsp_data;
`ifdef SIMU
    Commit_t rsp_Commit;
`endif
    logic       req_taken;
    logic       req_is_write;
    logic [5:0] req_off;
    logic [7:0] req_wdata;
    logic       tx_load;
    logic       rx_clear;

    logic       tx_serial;
    logic       tx_busy;
    logic       rx_dready;
    logic [7:0] rx_byte;

    async_transmitter #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_tx (
        .clk       (clk),
        .TxD_start (tx_start),
        .TxD_data  (tx_data),
        .TxD       (tx_serial),
        .TxD_busy  (tx_busy)
    );

    async_receiver #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_rx (
        .clk            (clk),
        .RxD            (rxd_d),
        .RxD_data_ready (rx_dready),
        .RxD_clear      (rx_dready_q),
        .RxD_data       (rx_byte)
    );

    assign req_is_write = ISU_URT_data.oplsu[2];
    assign req_off      = ISU_URT_data.addr[5:0];
    assign req_wdata    = ISU_URT_data.data[7:0];

    assign URT_ISU_ready = !rst && !req_state;
    assign req_taken     = ISU_URT_valid && URT_ISU_ready;
    // One-cycle events sampled by the TX/RX capture logic so no register is
    // driven from two always_ff blocks.
    assign tx_load = req_taken && req_is_write &&
                     req_off == UART_DATA_OFFS[5:0] && !dlab && tx_en;
    assign rx_clear = req_taken && !req_is_write &&
                      req_off == UART_DATA_OFFS[5:0];

    assign dlab = lcr[7];
    assign txd  = txd_q;

    always_comb begin
        status = '0;
        status[0] = rx_ready;
        status[5] = !tx_busy && !tx_pend_valid;
        status[6] = 1'b1;
    end

    //------------------------------------------------------------------------
    // Serial pipeline registers and async cores
    //------------------------------------------------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            txd_q <= 1'b1;
            rxd_d <= 1'b1;
        end
        else begin
            txd_q <= tx_serial;
            rxd_d <= rxd;
        end
    end

    //------------------------------------------------------------------------
    // TX pending/start
    //------------------------------------------------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            tx_pend_valid <= 1'b0;
            tx_pend_data  <= '0;
            tx_data       <= '0;
            tx_start      <= 1'b0;
            tx_busy_d     <= 1'b0;
        end
        else begin
            tx_busy_d <= tx_busy;

            // Accept a DATA write into the pending register.
            if (tx_load) begin
                tx_pend_valid <= 1'b1;
                tx_pend_data  <= req_wdata;
            end

            // Start one cycle later when the transmitter is free.
            if (tx_pend_valid && !tx_busy && !tx_start) begin
                tx_data       <= tx_pend_data;
                tx_start      <= 1'b1;
                tx_pend_valid <= 1'b0;
            end
            else if (tx_start) begin
                tx_start <= 1'b0;
            end
        end
    end

    //------------------------------------------------------------------------
    // RX capture
    //------------------------------------------------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_dready_q <= 1'b0;
            rx_data     <= '0;
            rx_ready    <= 1'b0;
        end
        else begin
            rx_dready_q <= rx_dready;

            if (rx_dready && !rx_dready_q) begin
                rx_data  <= rx_byte;
                rx_ready <= 1'b1;
            end

            if (rx_clear) begin
                rx_ready <= 1'b0;
            end
        end
    end

    //------------------------------------------------------------------------
    // Register access and LSU handshake
    //------------------------------------------------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            lcr       <= '0;
            tx_en     <= 1'b0;
            req_state <= 1'b0;
            rsp_pend  <= 1'b0;
            rsp_gr    <= '0;
            rsp_off   <= '0;
            rsp_data  <= '0;
`ifdef SIMU
            rsp_Commit <= '0;
`endif
        end
        else begin
            if (req_taken) begin
                if (req_is_write) begin
                    // LCR: 0x80 sets DLAB; 0x03 clears DLAB and arms TX.
                    if (req_off == UART_CTRL_OFFS[5:0]) begin
                        lcr <= req_wdata;
                        if (req_wdata == 8'h03) begin
                            tx_en <= 1'b1;
                        end
                    end
                    // DATA writes are forwarded via the tx_load pulse; the
                    // TX pending logic owns the byte buffers.
                end
                else begin
                    // Response becomes valid one cycle later so a RX_READY
                    // set by the async receiver on the same edge as the
                    // STATUS request is already visible in the status word.
                    rsp_pend  <= 1'b1;
                    rsp_gr    <= ISU_URT_data.gr;
                    rsp_off   <= req_off;
                    if (req_off == UART_DATA_OFFS[5:0]) begin
                        rsp_data <= {{24{rx_data[7]}}, rx_data};
                    end
                    else begin
                        rsp_data <= '0;
                    end
`ifdef SIMU
                    rsp_Commit <= ISU_URT_data.Commit;
`endif
                end
            end
            else if (rsp_pend) begin
                rsp_pend  <= 1'b0;
                req_state <= 1'b1;
            end
            else if (req_state && ISU_URT_ready) begin
                req_state <= 1'b0;
            end
        end
    end

    assign URT_ISU_valid = req_state;
    assign URT_ISU_data.gr   = rsp_gr;
    // STATUS is output live during the response cycle so a RX_READY set in
    // the same cycle as the request is accepted is not lost; DATA and other
    // registers use the value captured when the request was accepted.
    assign URT_ISU_data.data = (rsp_off == UART_STAT_OFFS[5:0]) ? status : rsp_data;
`ifdef SIMU
    assign URT_ISU_data.Commit = rsp_Commit;

    always_comb begin
        trace_isu_valid  = !rst && req_taken;
        trace_store_done = !rst && req_taken && req_is_write;
        trace_commit     = ISU_URT_data.Commit;
    end
`endif

`ifdef SIMU
    // The async cores have no reset port; make sure the serial pipeline
    // registers start high so no spurious start bit is seen at time zero.
    initial begin
        rxd_d = 1'b1;
        txd_q = 1'b1;
    end
`endif

endmodule
