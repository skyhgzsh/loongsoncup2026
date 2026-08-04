`include "CFG.svh"
`include "BUS.svh"
`include "ISA.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// UART MMIO controller.  It shares the LSU-side request/response shape used
// by RAM, but only accepts ISU data requests.
module URT (
    input logic clk,
    input logic rst,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
`endif

    input  logic     ISU_RAM_valid,
    input  ISU_LSU_t ISU_RAM_data,
    output logic     RAM_ISU_ready,
    output logic     RAM_ISU_valid,
    output WBU_t     RAM_ISU_data,
    input  logic     ISU_RAM_ready,

    output logic txd,
    input  wire  rxd
);

    logic        isu_is_store;
    logic        isu_is_word;
    logic        req_fire;
    logic        rsp_fire;
    logic [24:0] uart_addr;
    logic [ 5:0] uart_offset;
    logic        uart_req_data;
    logic        uart_reg_access;
    logic [ 7:0] uart_wbyte;
    logic [ 7:0] uart_lcr;
    logic        uart_dlab;
    logic        uart_tx_ready;
    logic        uart_tx_write;
    logic        uart_tx_start;
    logic [ 7:0] uart_tx_data;
    logic        uart_txd_raw;
    logic        uart_tx_busy;
    logic        uart_rx_ready;
    logic        uart_rx_clear;
    logic [ 7:0] uart_rx_data;
    data_t       uart_read_data;

    async_transmitter #(
        .ClkFrequency(CLK_FREQ),
        .Baud        (UART_BAUD)
    ) u_async_transmitter (
        .clk      (clk),
        .rst      (rst),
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
        .rst           (rst),
        .RxD           (rxd),
        .RxD_data_ready(uart_rx_ready),
        .RxD_clear     (uart_rx_clear),
        .RxD_data      (uart_rx_data)
    );

    always_comb begin
        isu_is_store = ISU_RAM_data.oplsu inside {LsuStB, LsuStW};
        isu_is_word  = ISU_RAM_data.oplsu inside {LsuLdW, LsuStW};

        uart_addr        = ISU_RAM_data.addr[ADDR_H:0] - UART_BASE_ADDR[ADDR_H:0];
        uart_offset      = uart_addr[5:0];
        uart_reg_access  = !isu_is_word && uart_offset <= 6'd5;
        uart_req_data    = uart_reg_access && uart_offset == UART_DATA_OFFS[5:0];
        uart_wbyte       = ISU_RAM_data.data[7:0];
        uart_dlab        = uart_lcr[7];
        uart_tx_ready    = !(uart_tx_busy || uart_tx_start);
        uart_tx_write    = isu_is_store && uart_req_data && !uart_dlab;

        uart_read_data = '0;
        if (!isu_is_store && uart_reg_access) begin
            unique case (uart_offset)
                UART_DATA_OFFS[5:0]: begin
                    if (!uart_dlab) begin
                        uart_read_data = {{24{uart_rx_data[7]}}, uart_rx_data};
                    end
                end
                UART_CTRL_OFFS[5:0]: begin
                    uart_read_data = {24'b0, uart_lcr};
                end
                UART_STAT_OFFS[5:0]: begin
                    uart_read_data[0] = uart_rx_ready;
                    uart_read_data[5] = uart_tx_ready;
                    uart_read_data[6] = uart_tx_ready;
                end
                default: begin
                    uart_read_data = '0;
                end
            endcase
        end

        RAM_ISU_ready = !rst && (!RAM_ISU_valid || ISU_RAM_ready) &&
            !(ISU_RAM_valid && uart_tx_write && !uart_tx_ready);
        req_fire = !rst && ISU_RAM_valid && RAM_ISU_ready;
        rsp_fire = RAM_ISU_valid && ISU_RAM_ready;

        uart_rx_clear = rst || (req_fire && !isu_is_store && uart_req_data && !uart_dlab);
        txd = !rst ? uart_txd_raw : 1'b1;

`ifdef SIMU
        trace_store_done = !rst && req_fire && isu_is_store;
        trace_isu_valid  = !rst && (RAM_ISU_valid || trace_store_done);
        trace_commit     = '0;
        if (trace_store_done) begin
            trace_commit = ISU_RAM_data.Commit;
        end
        else if (RAM_ISU_valid) begin
            trace_commit = RAM_ISU_data.Commit;
        end
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            uart_tx_start <= 1'b0;
            uart_tx_data  <= '0;
            uart_lcr      <= 8'h03;
            RAM_ISU_valid <= 1'b0;
            RAM_ISU_data  <= '0;
        end
        else begin
            uart_tx_start <= 1'b0;

            if (rsp_fire) begin
                RAM_ISU_valid <= 1'b0;
            end
            if (req_fire) begin
                if (isu_is_store) begin
                    unique case (uart_offset)
                        UART_DATA_OFFS[5:0]: begin
                            if (uart_reg_access && !uart_dlab) begin
                                uart_tx_data  <= uart_wbyte;
                                uart_tx_start <= 1'b1;
                            end
                        end
                        UART_CTRL_OFFS[5:0]: begin
                            if (uart_reg_access) begin
                                uart_lcr <= uart_wbyte;
                            end
                        end
                        default: begin
                            // +1, +2 and +4 are accepted for the supervisor's
                            // 16550-style setup sequence, but fixed-baud RTL
                            // does not need to store those registers.
                        end
                    endcase
                end
                else begin
                    RAM_ISU_valid     <= 1'b1;
                    RAM_ISU_data      <= '0;
                    RAM_ISU_data.data <= uart_read_data;
                    RAM_ISU_data.gr   <= ISU_RAM_data.gr;
`ifdef SIMU
                    RAM_ISU_data.Commit      <= ISU_RAM_data.Commit;
                    RAM_ISU_data.Commit.data <= uart_read_data;
`endif
                end
            end
        end
    end

endmodule


////////////////////////////////////////////////////////
// RS-232 RX and TX module
// (c) fpga4fun.com & KNJN LLC - 2003 to 2016

// The RS-232 settings are fixed
// TX: 8-bit data, 2 stop, no-parity
// RX: 8-bit data, 1 stop, no-parity (the receiver can accept more stop bits of course)

//`define SIMULATION   // in this mode, TX outputs one bit per clock cycle
// and RX receives one bit per clock cycle (for fast simulations)

////////////////////////////////////////////////////////

module async_transmitter (
    input  wire       clk,
    input  wire       rst,
    input  wire       TxD_start,
    input  wire [7:0] TxD_data,
    output wire       TxD,
    output wire       TxD_busy
);

    // Assert TxD_start for (at least) one clock cycle to start transmission of TxD_data
    // TxD_data is latched so that it doesn't have to stay valid while it is being sent

    parameter ClkFrequency = 25000000;  // 25MHz
    parameter Baud = 115200;

    // generate
    // 	if(ClkFrequency<Baud*8 && (ClkFrequency % Baud!=0)) ASSERTION_ERROR PARAMETER_OUT_OF_RANGE("Frequency incompatible with requested Baud rate");
    // endgenerate

    ////////////////////////////////
`ifdef SIMULATION
    wire BitTick = 1'b1;  // output one bit per clock cycle
`else
    wire BitTick;
    BaudTickGen #(ClkFrequency, Baud) tickgen (
        .clk   (clk),
        .enable(TxD_busy),
        .tick  (BitTick)
    );
`endif

    reg  [3:0] TxD_state;
    wire       TxD_ready = (TxD_state == 0);
    assign TxD_busy = ~TxD_ready;

    reg [7:0] TxD_shift;
    always @(posedge clk) begin
        if (rst) begin
            TxD_state <= 4'b0000;
            TxD_shift <= 8'b0;
        end
        else begin
            if (TxD_ready & TxD_start) TxD_shift <= TxD_data;
            else if (TxD_state[3] & BitTick) TxD_shift <= (TxD_shift >> 1);

            case (TxD_state)
                4'b0000: if (TxD_start) TxD_state <= 4'b0100;
                4'b0100: if (BitTick) TxD_state <= 4'b1000;  // start bit
                4'b1000: if (BitTick) TxD_state <= 4'b1001;  // bit 0
                4'b1001: if (BitTick) TxD_state <= 4'b1010;  // bit 1
                4'b1010: if (BitTick) TxD_state <= 4'b1011;  // bit 2
                4'b1011: if (BitTick) TxD_state <= 4'b1100;  // bit 3
                4'b1100: if (BitTick) TxD_state <= 4'b1101;  // bit 4
                4'b1101: if (BitTick) TxD_state <= 4'b1110;  // bit 5
                4'b1110: if (BitTick) TxD_state <= 4'b1111;  // bit 6
                4'b1111: if (BitTick) TxD_state <= 4'b0010;  // bit 7
                4'b0010: if (BitTick) TxD_state <= 4'b0000;  // stop1
                //4'b0011: if(BitTick) TxD_state <= 4'b0000;  // stop2
                default: if (BitTick) TxD_state <= 4'b0000;
            endcase
        end
    end

    assign TxD = (TxD_state < 4) | (TxD_state[3] & TxD_shift[0]);  // put together the start, data and stop bits
endmodule


////////////////////////////////////////////////////////
module async_receiver (
    input wire clk,
    input wire rst,
    input wire RxD,
    output reg RxD_data_ready,
    input wire RxD_clear,
    output reg [7:0] RxD_data  // data received, valid only (for one clock cycle) when RxD_data_ready is asserted
);

    parameter ClkFrequency = 25000000;  // 25MHz
    parameter Baud = 115200;

    parameter Oversampling = 8;  // needs to be a power of 2
    // we oversample the RxD line at a fixed rate to capture each RxD data bit at the "right" time
    // 8 times oversampling by default, use 16 for higher quality reception

    // generate
    // 	if(ClkFrequency<Baud*Oversampling) ASSERTION_ERROR PARAMETER_OUT_OF_RANGE("Frequency too low for current Baud rate and oversampling");
    // 	if(Oversampling<8 || ((Oversampling & (Oversampling-1))!=0)) ASSERTION_ERROR PARAMETER_OUT_OF_RANGE("Invalid oversampling value");
    // endgenerate

    ////////////////////////////////

    // We also detect if a gap occurs in the received stream of characters
    // That can be useful if multiple characters are sent in burst
    //  so that multiple characters can be treated as a "packet"
    wire RxD_idle;  // asserted when no data has been received for a while
    reg  RxD_endofpacket;  // asserted for one clock cycle when a packet has been detected (i.e. RxD_idle is going high)


    reg [3:0] RxD_state;

`ifdef SIMULATION
    wire RxD_bit = RxD;
    wire sampleNow = 1'b1;  // receive one bit per clock cycle

`else
    wire OversamplingTick;
    BaudTickGen #(ClkFrequency, Baud, Oversampling) tickgen (
        .clk   (clk),
        .enable(1'b1),
        .tick  (OversamplingTick)
    );

    // synchronize RxD to our clk domain
    reg [1:0] RxD_sync;
    always @(posedge clk) begin
        if (rst) RxD_sync <= 2'b11;
        else if (OversamplingTick) RxD_sync <= {RxD_sync[0], RxD};
    end

    // and filter it
    reg [1:0] Filter_cnt;
    reg       RxD_bit;

    always @(posedge clk)
        if (rst) begin
            Filter_cnt <= 2'b11;
            RxD_bit    <= 1'b1;
        end
        else if (OversamplingTick) begin
            if (RxD_sync[1] == 1'b1 && Filter_cnt != 2'b11) Filter_cnt <= Filter_cnt + 1'd1;
            else if (RxD_sync[1] == 1'b0 && Filter_cnt != 2'b00) Filter_cnt <= Filter_cnt - 1'd1;

            if (Filter_cnt == 2'b11) RxD_bit <= 1'b1;
            else if (Filter_cnt == 2'b00) RxD_bit <= 1'b0;
        end

    // and decide when is the good time to sample the RxD line
    function integer log2(input integer v);
        begin
            log2 = 0;
            while (v >> log2) log2 = log2 + 1;
        end
    endfunction
    localparam l2o = log2(Oversampling);
    reg [l2o-2:0] OversamplingCnt;
    always @(posedge clk) begin
        if (rst) OversamplingCnt <= 0;
        else if (OversamplingTick) OversamplingCnt <= (RxD_state == 0) ? 1'd0 : OversamplingCnt + 1'd1;
    end
    wire sampleNow = OversamplingTick && (OversamplingCnt == Oversampling / 2 - 1);
`endif

    // now we can accumulate the RxD bits in a shift-register
    always @(posedge clk)
        if (rst) begin
            RxD_state <= 4'b0000;
        end
        else begin
            case (RxD_state)

`ifdef SIMULATION
                4'b0000: if (~RxD_bit) RxD_state <= 4'b1000;  // start bit found?
`else
                4'b0000: if (~RxD_bit) RxD_state <= 4'b0001;  // start bit found?
`endif
                4'b0001: if (sampleNow) RxD_state <= 4'b1000;  // sync start bit to sampleNow
                4'b1000: if (sampleNow) RxD_state <= 4'b1001;  // bit 0
                4'b1001: if (sampleNow) RxD_state <= 4'b1010;  // bit 1
                4'b1010: if (sampleNow) RxD_state <= 4'b1011;  // bit 2
                4'b1011: if (sampleNow) RxD_state <= 4'b1100;  // bit 3
                4'b1100: if (sampleNow) RxD_state <= 4'b1101;  // bit 4
                4'b1101: if (sampleNow) RxD_state <= 4'b1110;  // bit 5
                4'b1110: if (sampleNow) RxD_state <= 4'b1111;  // bit 6
                4'b1111: if (sampleNow) RxD_state <= 4'b0010;  // bit 7
                4'b0010: if (sampleNow) RxD_state <= 4'b0000;  // stop bit
                default: RxD_state <= 4'b0000;
            endcase
        end

    always @(posedge clk) begin
        if (rst) RxD_data <= 8'b0;
        else if (sampleNow && RxD_state[3]) RxD_data <= {RxD_bit, RxD_data[7:1]};
    end

    //reg RxD_data_error = 0;
    always @(posedge clk) begin
        if (rst || RxD_clear) RxD_data_ready <= 0;
        else
            RxD_data_ready <= RxD_data_ready |
                (sampleNow && RxD_state == 4'b0010 && RxD_bit);  // make sure a stop bit is received
        //RxD_data_error <= (sampleNow && RxD_state==4'b0010 && ~RxD_bit);  // error if a stop bit is not received
    end

`ifdef SIMULATION
    assign RxD_idle = 0;
`else
    reg [l2o+1:0] GapCnt;
    always @(posedge clk)
        if (rst) GapCnt <= 0;
        else if (RxD_state != 0) GapCnt <= 0;
        else if (OversamplingTick & ~GapCnt[log2(Oversampling)+1]) GapCnt <= GapCnt + 1'h1;
    assign RxD_idle = GapCnt[l2o+1];
    always @(posedge clk) begin
        if (rst) RxD_endofpacket <= 1'b0;
        else RxD_endofpacket <= OversamplingTick & ~GapCnt[l2o+1] & &GapCnt[l2o:0];
    end
`endif

endmodule


////////////////////////////////////////////////////////
// dummy module used to be able to raise an assertion in Verilog
module ASSERTION_ERROR ();
endmodule


////////////////////////////////////////////////////////
module BaudTickGen (
    input  wire clk,
    enable,
    output wire tick  // generate a tick at the specified baud rate * oversampling
);
    parameter ClkFrequency = 25000000;
    parameter Baud = 115200;
    parameter Oversampling = 1;

    function integer log2(input integer v);
        begin
            log2 = 0;
            while (v >> log2) log2 = log2 + 1;
        end
    endfunction
    localparam AccWidth = log2(ClkFrequency / Baud) + 8;  // +/- 2% max timing error over a byte
    reg [AccWidth:0] Acc = 0;
    localparam ShiftLimiter = log2(
        Baud * Oversampling >> (31 - AccWidth)
    );  // this makes sure Inc calculation doesn't overflow
    localparam Inc = ((Baud * Oversampling << (AccWidth - ShiftLimiter)) + (ClkFrequency >> (ShiftLimiter + 1))) /
        (ClkFrequency >> ShiftLimiter);
    always @(posedge clk)
        if (enable) Acc <= Acc[AccWidth-1:0] + Inc[AccWidth:0];
        else Acc <= Inc[AccWidth:0];
    assign tick = Acc[AccWidth];
endmodule
