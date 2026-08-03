`include "CFG.svh"
`include "BUS.svh"
`include "ISA.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// Address-domain router for BaseRAM, ExtRAM and the UART.  BaseRAM and
// ExtRAM have independent controllers; this module only arbitrates their
// shared IFU/WBU response streams.
module LSU (
    input logic clk,
    input logic rst,

    input  logic     IFU_LSU_valid,
    input  IFU_LSU_t IFU_LSU_data,
    output logic     LSU_IFU_ready,

    output logic     LSU_IFU_valid,
    output LSU_IFU_t LSU_IFU_data,
    input  logic     IFU_LSU_ready,

    input  logic     ISU_LSU_valid,
    input  ISU_LSU_t ISU_LSU_data,
    output logic     LSU_ISU_ready,

    output logic LSU_WBU_valid,
    output WBU_t LSU_WBU_data,
    input  logic WBU_LSU_ready,

`ifdef SIMU
    // Physical completion points used by the simulation commit stream.
    // RAM writes complete when the physical SRAM cycle finishes; RAM/UART
    // reads are reported later through LSU_WBU.
    output logic    commit_valid_bse,
    output Commit_t commit_bse,
    output logic    commit_valid_ext,
    output Commit_t commit_ext,
    output logic    commit_valid_urt,
    output Commit_t commit_urt,
    output logic    trace_bse_valid,
    output Commit_t trace_bse_commit,
    output logic    trace_ext_valid,
    output Commit_t trace_ext_commit,
    output logic    trace_urt_valid,
    output Commit_t trace_urt_commit,
`endif

    inout  wire [31:0] base_ram_data,
    output wire [19:0] base_ram_addr,
    output wire [ 3:0] base_ram_be_n,
    output wire        base_ram_ce_n,
    output wire        base_ram_oe_n,
    output wire        base_ram_we_n,

    inout  wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [ 3:0] ext_ram_be_n,
    output wire        ext_ram_ce_n,
    output wire        ext_ram_oe_n,
    output wire        ext_ram_we_n,

    output wire txd,
    input  wire rxd
);

    //=========================================================================
    // Address decode
    //=========================================================================

    addr_dom_t isu_dom;
    waddr_t    isu_addr;
    logic      ifu_is_ext;
    logic      isu_is_ext;
    logic      isu_is_uart;
    logic      isu_is_base;
    logic      isu_is_store;
    logic      isu_is_word;

    always_comb begin
        isu_dom      = ISU_LSU_data.addr_dom;
        isu_addr     = {ISU_LSU_data.addr_dom, ISU_LSU_data.addr_sub};
        ifu_is_ext   = IFU_LSU_data.addr[ADDR_SUB_H+1];
        isu_is_ext   = isu_dom == EXT_DOM;
        isu_is_uart  = isu_dom == URT_DOM;
        isu_is_base  = isu_dom == BAS_DOM;
        isu_is_store = ISU_LSU_data.oplsu inside {LsuStB, LsuStW};
        isu_is_word  = ISU_LSU_data.oplsu inside {LsuLdW, LsuStW};
    end

    //=========================================================================
    // Independent BaseRAM and ExtRAM controllers
    //=========================================================================

    logic      bse_ram_valid;
    addr_sub_t bse_ram_addr;
    logic      bse_ram_wen;
    data_t     bse_ram_wdata;
    strb_t     bse_ram_be_n;
    logic      bse_ram_ce_n;
    logic      bse_ram_oe_n;
    logic      bse_ram_we_n;
    logic      bse_ram_data_oe;
    data_t     bse_ram_rdata;

    logic      ext_ram_valid;
    addr_sub_t ext_ram_addr_i;
    logic      ext_ram_wen;
    data_t     ext_ram_wdata;
    strb_t     ext_ram_be_n_i;
    logic      ext_ram_ce_n_q;
    logic      ext_ram_oe_n_q;
    logic      ext_ram_we_n_q;
    logic      ext_ram_data_oe_q;
    data_t     ext_ram_rdata;

    logic     bse_ifu_req_valid;
    IFU_LSU_t bse_ifu_req_data;
    logic     bse_ifu_req_ready;
    logic     bse_ifu_rsp_valid;
    LSU_IFU_t bse_ifu_rsp_data;
    logic     bse_ifu_rsp_ready;

    logic     ext_ifu_req_valid;
    IFU_LSU_t ext_ifu_req_data;
    logic     ext_ifu_req_ready;
    logic     ext_ifu_rsp_valid;
    LSU_IFU_t ext_ifu_rsp_data;
    logic     ext_ifu_rsp_ready;

    logic     bse_isu_req_valid;
    ISU_LSU_t bse_isu_req_data;
    logic     bse_isu_req_ready;
    logic     bse_isu_rsp_valid;
    WBU_t     bse_isu_rsp_data;
    logic     bse_isu_rsp_ready;

    logic     ext_isu_req_valid;
    ISU_LSU_t ext_isu_req_data;
    logic     ext_isu_req_ready;
    logic     ext_isu_rsp_valid;
    WBU_t     ext_isu_rsp_data;
    logic     ext_isu_rsp_ready;

`ifdef SIMU
    logic bse_trace_store_done;
    logic ext_trace_store_done;
`endif

    BSE u_BSE (
        .clk,
        .rst,
          .RAM_valid       (bse_ram_valid),
          .RAM_addr        (bse_ram_addr),
          .RAM_wen         (bse_ram_wen),
          .RAM_wdata       (bse_ram_wdata),
          .RAM_be_n        (bse_ram_be_n),
          .RAM_ce_n        (bse_ram_ce_n),
          .RAM_oe_n        (bse_ram_oe_n),
          .RAM_we_n        (bse_ram_we_n),
          .RAM_data_oe     (bse_ram_data_oe),
          .RAM_rdata       (bse_ram_rdata),
          .IFU_RAM_valid   (bse_ifu_req_valid),
          .IFU_RAM_data    (bse_ifu_req_data),
          .RAM_IFU_ready   (bse_ifu_req_ready),
          .RAM_IFU_valid   (bse_ifu_rsp_valid),
          .RAM_IFU_data    (bse_ifu_rsp_data),
          .IFU_RAM_ready   (bse_ifu_rsp_ready),
          .ISU_RAM_valid   (bse_isu_req_valid),
          .ISU_RAM_data    (bse_isu_req_data),
          .RAM_ISU_ready   (bse_isu_req_ready),
          .RAM_ISU_valid   (bse_isu_rsp_valid),
          .RAM_ISU_data    (bse_isu_rsp_data),
          .ISU_RAM_ready   (bse_isu_rsp_ready)
`ifdef SIMU,
          .trace_isu_valid (trace_bse_valid)
        , .trace_store_done(bse_trace_store_done)
        , .trace_commit    (trace_bse_commit)
`endif
    );

    EXT u_EXT (
        .clk,
        .rst,
          .RAM_valid       (ext_ram_valid),
          .RAM_addr        (ext_ram_addr_i),
          .RAM_wen         (ext_ram_wen),
          .RAM_wdata       (ext_ram_wdata),
          .RAM_be_n        (ext_ram_be_n_i),
          .RAM_ce_n        (ext_ram_ce_n_q),
          .RAM_oe_n        (ext_ram_oe_n_q),
          .RAM_we_n        (ext_ram_we_n_q),
          .RAM_data_oe     (ext_ram_data_oe_q),
          .RAM_rdata       (ext_ram_rdata),
          .IFU_RAM_valid   (ext_ifu_req_valid),
          .IFU_RAM_data    (ext_ifu_req_data),
          .RAM_IFU_ready   (ext_ifu_req_ready),
          .RAM_IFU_valid   (ext_ifu_rsp_valid),
          .RAM_IFU_data    (ext_ifu_rsp_data),
          .IFU_RAM_ready   (ext_ifu_rsp_ready),
          .ISU_RAM_valid   (ext_isu_req_valid),
          .ISU_RAM_data    (ext_isu_req_data),
          .RAM_ISU_ready   (ext_isu_req_ready),
          .RAM_ISU_valid   (ext_isu_rsp_valid),
          .RAM_ISU_data    (ext_isu_rsp_data),
          .ISU_RAM_ready   (ext_isu_rsp_ready)
`ifdef SIMU,
          .trace_isu_valid (trace_ext_valid)
        , .trace_store_done(ext_trace_store_done)
        , .trace_commit    (trace_ext_commit)
`endif
    );

    assign bse_ram_rdata = base_ram_data;
    assign ext_ram_rdata = ext_ram_data;

    // Active-low board controls are registered by BSE/EXT.  The LSU only
    // wires them through and uses the registered write-enable to gate the bus.
    assign base_ram_addr = bse_ram_addr;
    assign base_ram_be_n = bse_ram_be_n;
    assign base_ram_ce_n = bse_ram_ce_n;
    assign base_ram_oe_n = bse_ram_oe_n;
    assign base_ram_we_n = bse_ram_we_n;
    assign base_ram_data = bse_ram_data_oe ? bse_ram_wdata : 'z;

    assign ext_ram_addr = ext_ram_addr_i;
    assign ext_ram_be_n = ext_ram_be_n_i;
    assign ext_ram_ce_n = ext_ram_ce_n_q;
    assign ext_ram_oe_n = ext_ram_oe_n_q;
    assign ext_ram_we_n = ext_ram_we_n_q;
    assign ext_ram_data = ext_ram_data_oe_q ? ext_ram_wdata : 'z;

    // Requests are routed by address domain.  Each controller arbitrates its
    // own IFU/ISU inputs, so BaseRAM and ExtRAM can be active simultaneously.
    always_comb begin
        bse_ifu_req_valid = IFU_LSU_valid && !ifu_is_ext;
        bse_ifu_req_data  = IFU_LSU_data;
        ext_ifu_req_valid = IFU_LSU_valid && ifu_is_ext;
        ext_ifu_req_data  = IFU_LSU_data;

        bse_isu_req_valid = ISU_LSU_valid && isu_is_base;
        bse_isu_req_data  = ISU_LSU_data;
        ext_isu_req_valid = ISU_LSU_valid && isu_is_ext;
        ext_isu_req_data  = ISU_LSU_data;

        LSU_IFU_ready = ifu_is_ext ? ext_ifu_req_ready : bse_ifu_req_ready;
    end

`ifdef SIMU
    always_comb begin
        commit_valid_bse = 1'b0;
        commit_bse       = '0;
        commit_valid_ext = 1'b0;
        commit_ext       = '0;
        commit_valid_urt = 1'b0;
        commit_urt       = '0;

        // RAM stores complete at the end of the physical SRAM cycle. Reads
        // retire later through WBU after their response has propagated back.
        if (bse_trace_store_done) begin
            commit_valid_bse = 1'b1;
            commit_bse       = trace_bse_commit;
        end
        if (ext_trace_store_done) begin
            commit_valid_ext = 1'b1;
            commit_ext       = trace_ext_commit;
        end
        if (uart_req_fire && isu_is_store) begin
            commit_valid_urt = 1'b1;
            commit_urt       = ISU_LSU_data.Commit;
        end

        trace_urt_valid  = !rst && uart_rsp_valid;
        trace_urt_commit = uart_rsp_data.Commit;
    end
`endif

    // IFU responses are ordered at this single mux.  A non-selected response
    // keeps valid asserted in its controller until the mux accepts it.
    always_comb begin

        if (bse_ifu_rsp_valid) begin
            LSU_IFU_valid     = 1'b1;
            LSU_IFU_data      = bse_ifu_rsp_data;
            bse_ifu_rsp_ready = IFU_LSU_ready;
            ext_ifu_rsp_ready = 0;
        end
        else if (ext_ifu_rsp_valid) begin
            LSU_IFU_valid     = 1'b1;
            LSU_IFU_data      = ext_ifu_rsp_data;
            bse_ifu_rsp_ready = IFU_LSU_ready;
            ext_ifu_rsp_ready = IFU_LSU_ready;
        end
        else begin
            LSU_IFU_valid     = 1'b0;
            LSU_IFU_data      = ext_ifu_rsp_data;
            bse_ifu_rsp_ready = IFU_LSU_ready;
            ext_ifu_rsp_ready = IFU_LSU_ready;
        end
    end

    //=========================================================================
    // UART response slot
    //=========================================================================

    logic         uart_req_valid;
    logic         uart_req_ready;
    logic         uart_req_fire;
    logic         uart_rsp_valid;
    WBU_t         uart_rsp_data;
    logic         uart_rsp_ready;
    logic         uart_rsp_fire;
    logic  [24:0] uart_addr;
    logic  [ 5:0] uart_offset;
    logic         uart_req_data;
    logic         uart_reg_access;
    logic  [ 7:0] uart_wbyte;
    logic  [ 7:0] uart_lcr;
    logic         uart_dlab;
    logic         uart_tx_ready;
    logic         uart_tx_write;
    logic         uart_tx_start;
    logic  [ 7:0] uart_tx_data;
    logic         uart_txd_raw;
    (* IOB = "TRUE" *) logic uart_txd_buffer;
    (* IOB = "TRUE" *) logic uart_rxd_buffer;
    logic         uart_tx_busy;
    logic         uart_rx_ready;
    logic         uart_rx_clear;
    logic  [ 7:0] uart_rx_data;
    data_t        uart_read_data;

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
        .RxD           (uart_rxd_buffer),
        .RxD_data_ready(uart_rx_ready),
        .RxD_clear     (uart_rx_clear),
        .RxD_data      (uart_rx_data)
    );

    assign txd = uart_txd_buffer;

    always_ff @(posedge clk) begin
        if (rst) uart_txd_buffer <= 1'b1;
        else uart_txd_buffer <= uart_txd_raw;
    end

    always_ff @(posedge clk) begin
        if (rst) uart_rxd_buffer <= 1'b1;
        else uart_rxd_buffer <= rxd;
    end

    always_comb begin
        uart_addr       = isu_addr - UART_BASE_ADDR[ADDR_H:0];
        uart_offset     = uart_addr[5:0];
        uart_reg_access = !isu_is_word && uart_offset <= 6'd5;
        uart_req_data   = uart_reg_access && uart_offset == UART_DATA_OFFS[5:0];
        uart_wbyte      = ISU_LSU_data.data[7:0];
        uart_dlab       = uart_lcr[7];
        uart_tx_ready   = !(uart_tx_busy || uart_tx_start);
        uart_tx_write   = isu_is_store && uart_req_data && !uart_dlab;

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

        uart_req_valid = !rst && ISU_LSU_valid && isu_is_uart;
        uart_req_ready = !rst && (!uart_rsp_valid || uart_rsp_ready) &&
            !(uart_req_valid && uart_tx_write && !uart_tx_ready);
        uart_req_fire = uart_req_valid && uart_req_ready;
        uart_rx_clear = rst || (uart_req_fire && !isu_is_store && uart_req_data && !uart_dlab);

        if (isu_is_uart) begin
            LSU_ISU_ready = uart_req_ready;
        end
        else if (isu_is_ext) begin
            LSU_ISU_ready = ext_isu_req_ready;
        end
        else if (isu_is_base) begin
            LSU_ISU_ready = bse_isu_req_ready;
        end
        else begin
            // Addresses outside the documented BaseRAM/ExtRAM/UART map are
            // outside this LSU's contract.
            LSU_ISU_ready = 1'b0;
        end

    end

    // WBU is a single response stream.  The selected source receives ready;
    // all other sources retain their response until a later cycle.
    always_comb begin
        if (bse_isu_rsp_valid) begin
            LSU_WBU_valid     = 1'b1;
            LSU_WBU_data      = bse_isu_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = 1'b0;
            uart_rsp_ready    = 1'b0;
        end
        else if (ext_isu_rsp_valid) begin
            LSU_WBU_valid     = 1'b1;
            LSU_WBU_data      = ext_isu_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = WBU_LSU_ready;
            uart_rsp_ready    = 1'b0;
        end
        else if (uart_rsp_valid) begin
            LSU_WBU_valid     = 1'b1;
            LSU_WBU_data      = uart_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = WBU_LSU_ready;
            uart_rsp_ready    = WBU_LSU_ready;
        end
        else begin
            LSU_WBU_valid     = 1'b0;
            LSU_WBU_data      = uart_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = WBU_LSU_ready;
            uart_rsp_ready    = WBU_LSU_ready;
        end

        uart_rsp_fire = uart_rsp_valid && uart_rsp_ready;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            uart_tx_start  <= 1'b0;
            uart_tx_data   <= '0;
            uart_lcr       <= 8'h03;
            uart_rsp_valid <= 1'b0;
            uart_rsp_data  <= '0;
        end
        else begin
            uart_tx_start <= 1'b0;

            if (uart_rsp_fire) begin
                uart_rsp_valid <= 1'b0;
            end
            if (uart_req_fire) begin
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
                    uart_rsp_valid     <= 1'b1;
                    uart_rsp_data      <= '0;
                    uart_rsp_data.data <= uart_read_data;
                    uart_rsp_data.gr   <= ISU_LSU_data.gr;
`ifdef SIMU
                    uart_rsp_data.Commit      <= ISU_LSU_data.Commit;
                    uart_rsp_data.Commit.data <= uart_read_data;
`endif
                end
            end

        end
    end

endmodule
