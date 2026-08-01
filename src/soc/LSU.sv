`include "CFG.svh"
`include "BUS.svh"
`include "ISA.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// Single-issue load/store unit.  The SRAM pins are driven only while the
// corresponding transaction is in state_work; UART accesses are handled by
// the serial logic below and never alias either SRAM.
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

    output logic txd,
    input  wire  rxd,

    output logic [15:0] leds,
    output logic [ 7:0] dpy0,
    output logic [ 7:0] dpy1
);

    typedef enum logic [1:0] {
        state_idle  = 2'b00,
        state_work  = 2'b01,
        state_send  = 2'b10,
        state_dummy = 2'b11
    } state_t;

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    state_t    BSE_state;
    addr_sub_t BSE_addr;
    data_t     BSE_wdata;
    strb_t     BSE_ben_n;
    data_t     BSE_rdata;
    data_t     BSE_odata;
    cyc_t      BSE_cyc;
    logic      BSE_ext;
    logic      BSE_write;
    logic      BSE_dst;  // 0: instruction fetch, 1: data writeback
    gpr_t      BSE_rd;

`ifdef SIMU
    Commit_t   BSE_Commit;
`endif

    logic      isu_is_ext;
    logic      isu_is_uart;
    logic      isu_is_store;
    logic      isu_is_word;
    addr_dom_t isu_dom;

    logic      bse_req_valid;
    logic      bse_req_shake;
    logic      bse_wbu_valid;
    logic      bse_ifu_valid;
    logic      bse_wbu_ready;

    // UART state is intentionally inside LSU: it is another target of the
    // same instruction-side request stream, not a separately visible FU.
    logic       uart_req_valid;
    logic       uart_req_ready;
    logic       uart_wbu_valid;
    WBU_t      uart_wbu_data;
    logic       uart_wbu_ready;
    logic [24:0] uart_addr;
    logic [5:0] uart_offset;
    logic       uart_req_data;
    logic       uart_req_ctrl;
    logic       uart_req_stat;
    logic [7:0] uart_wbyte;
    logic       uart_byte_access;
    logic [2:0] uart_byte_index;
    logic       uart_tx_on;
    logic       uart_tx_start;
    logic [7:0] uart_tx_data;
    logic       uart_txd_raw;
    logic       uart_tx_busy;
    logic       uart_rx_ready;
    logic       uart_rx_clear;
    logic [7:0] uart_rx_data;
    logic       uart_rsp_valid;
    WBU_t      uart_rsp_data;
    logic [5:0] uart_access;
    logic [7:0] uart_debug_data;
    data_t      uart_read_data;
    logic       uart_req_fire;
    logic       uart_rsp_fire;

    function automatic logic [7:0] hex_to_7seg(input logic [3:0] value);
        unique case (value)
            4'h0: hex_to_7seg = 8'hc0;
            4'h1: hex_to_7seg = 8'hf9;
            4'h2: hex_to_7seg = 8'ha4;
            4'h3: hex_to_7seg = 8'hb0;
            4'h4: hex_to_7seg = 8'h99;
            4'h5: hex_to_7seg = 8'h92;
            4'h6: hex_to_7seg = 8'h82;
            4'h7: hex_to_7seg = 8'hf8;
            4'h8: hex_to_7seg = 8'h80;
            4'h9: hex_to_7seg = 8'h90;
            4'ha: hex_to_7seg = 8'h88;
            4'hb: hex_to_7seg = 8'h83;
            4'hc: hex_to_7seg = 8'hc6;
            4'hd: hex_to_7seg = 8'ha1;
            4'he: hex_to_7seg = 8'h86;
            4'hf: hex_to_7seg = 8'h8e;
        endcase
    endfunction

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

    // Keep ingress readiness in a data-independent process.  The request
    // decoder below consumes ISU_LSU_data; combining both in one process can
    // make synthesis/lint conservatively report a false ready/data loop.
    always_comb begin
        LSU_IFU_ready = !rst && BSE_state == state_idle;
        LSU_ISU_ready = !rst && BSE_state == state_idle && !IFU_LSU_valid &&
                        (!uart_rsp_valid || WBU_LSU_ready);
    end

    always_comb begin
        isu_dom      = ISU_LSU_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        isu_is_ext   = isu_dom == EXT_DOM;
        isu_is_uart  = isu_dom == URT_DOM;
        isu_is_store = ISU_LSU_data.oplsu inside {LsuStB, LsuStW};
        isu_is_word  = ISU_LSU_data.oplsu inside {LsuLdW, LsuStW};

        // Decode the UART by its complete byte offset.  Comparing only the
        // word index aliases DATA and CTRL, and aliases STATUS with all of
        // word 1.
        uart_addr   = ISU_LSU_data.addr[ADDR_H:0] - UART_BASE_ADDR[ADDR_H:0];
        uart_offset = uart_addr[5:0];
        uart_req_data = !isu_is_store && !isu_is_word &&
                        uart_offset == UART_DATA_OFFS[5:0];
        uart_req_ctrl = isu_is_store && !isu_is_word &&
                        uart_offset == UART_CTRL_OFFS[5:0];
        uart_req_stat = !isu_is_store && !isu_is_word &&
                        uart_offset == UART_STAT_OFFS[5:0];

        // ST.B carries the architectural source byte in bits [7:0].
        uart_wbyte = ISU_LSU_data.data[7:0];

        uart_byte_access = 1'b1;
        uart_byte_index = '0;
        unique case (uart_offset)
            6'd0: uart_byte_index = 3'd0;
            6'd1: uart_byte_index = 3'd1;
            6'd2: uart_byte_index = 3'd2;
            6'd3: uart_byte_index = 3'd3;
            6'd4: uart_byte_index = 3'd4;
            6'd5: uart_byte_index = 3'd5;
            default: uart_byte_access = 1'b0;
        endcase

        uart_read_data = '0;
        if (uart_req_data) begin
            uart_read_data = {{24{uart_rx_data[7]}}, uart_rx_data};
        end
        else if (uart_req_stat) begin
            uart_read_data[0] = uart_rx_ready;
            uart_read_data[5] = uart_tx_on && !(uart_tx_busy || uart_tx_start);
        end

        // UART response and request handshakes are local to LSU.  A write is
        // complete at request acceptance; reads occupy the one response slot.
        uart_wbu_valid = !rst && uart_rsp_valid;
        uart_wbu_data  = uart_rsp_data;
        uart_wbu_ready = WBU_LSU_ready;
        uart_rsp_fire  = uart_rsp_valid && uart_wbu_ready;
        uart_req_valid = !rst && BSE_state == state_idle &&
                         !IFU_LSU_valid && ISU_LSU_valid && isu_is_uart;
        // Keep ready independent of the current ISU valid/data.  Otherwise
        // ISU's ready calculation and this UART request calculation form a
        // combinational loop through the IFU/ISU skid buffer.
        uart_req_ready = !rst && BSE_state == state_idle && !IFU_LSU_valid &&
                         (!uart_rsp_valid || uart_wbu_ready);
        uart_req_fire  = uart_req_valid && uart_req_ready;
        uart_rx_clear  = rst || (uart_req_fire && !isu_is_store && uart_req_data);

        // Physical requests are accepted only while no SRAM transaction is
        // active. IFU has priority over a data request during line refill.
        bse_req_valid = !rst && BSE_state == state_idle &&
                        (IFU_LSU_valid || (ISU_LSU_valid && !isu_is_uart));
        bse_req_shake = bse_req_valid &&
                        (IFU_LSU_valid ? LSU_IFU_ready : LSU_ISU_ready);

        BSE_odata = BSE_rdata;
        unique case (BSE_ben_n)
            4'b1110: BSE_odata = {{24{BSE_rdata[7]}}, BSE_rdata[7:0]};
            4'b1101: BSE_odata = {{24{BSE_rdata[15]}}, BSE_rdata[15:8]};
            4'b1011: BSE_odata = {{24{BSE_rdata[23]}}, BSE_rdata[23:16]};
            4'b0111: BSE_odata = {{24{BSE_rdata[31]}}, BSE_rdata[31:24]};
            default: BSE_odata = BSE_rdata;
        endcase

        bse_ifu_valid = !rst && BSE_state == state_send && !BSE_dst;
        bse_wbu_valid = !rst && BSE_state == state_send && BSE_dst;
        bse_wbu_ready = WBU_LSU_ready && !uart_wbu_valid;

        LSU_IFU_valid = bse_ifu_valid;
        LSU_IFU_data = '0;
        LSU_IFU_data.data = BSE_rdata;

        LSU_WBU_valid = uart_wbu_valid || bse_wbu_valid;
        LSU_WBU_data = '0;
        if (uart_wbu_valid) begin
            LSU_WBU_data = uart_wbu_data;
        end
        else if (bse_wbu_valid) begin
            LSU_WBU_data.data = BSE_odata;
            LSU_WBU_data.gr = BSE_rd;
`ifdef SIMU
            LSU_WBU_data.Commit = BSE_Commit;
            LSU_WBU_data.Commit.data = BSE_odata;
`endif
        end

`ifdef SIMU
        LSU_IFU_data.Commit = BSE_Commit;
        LSU_IFU_data.Commit.data = BSE_rdata;
`endif

        txd = (!rst && uart_tx_on) ? uart_txd_raw : 1'b1;
        leds = '0;
        leds[5:0] = uart_access;
        leds[13:6] = uart_debug_data;
        leds[15] = uart_tx_on;
        dpy0 = hex_to_7seg(uart_debug_data[3:0]);
        dpy1 = hex_to_7seg(uart_debug_data[7:4]);
    end

    // SRAM pins are inactive, and the bidirectional data buses are released,
    // in every state other than the active SRAM transaction state.
    wire BSE_active = BSE_state == state_work;
    assign base_ram_addr = (!BSE_active || BSE_ext) ? '0 : BSE_addr;
    assign base_ram_be_n = (!BSE_active || BSE_ext) ? 4'b1111 : BSE_ben_n;
    assign base_ram_ce_n = (!BSE_active || BSE_ext) ? 1'b1 : 1'b0;
    assign base_ram_oe_n = (!BSE_active || BSE_ext || BSE_write) ? 1'b1 : 1'b0;
    assign base_ram_we_n = (!BSE_active || BSE_ext || !BSE_write) ? 1'b1 : 1'b0;
    assign base_ram_data = BSE_active && !BSE_ext && BSE_write ? BSE_wdata : 'z;

    assign ext_ram_addr = (!BSE_active || !BSE_ext) ? '0 : BSE_addr;
    assign ext_ram_be_n = (!BSE_active || !BSE_ext) ? 4'b1111 : BSE_ben_n;
    assign ext_ram_ce_n = (!BSE_active || !BSE_ext) ? 1'b1 : 1'b0;
    assign ext_ram_oe_n = (!BSE_active || !BSE_ext || BSE_write) ? 1'b1 : 1'b0;
    assign ext_ram_we_n = (!BSE_active || !BSE_ext || !BSE_write) ? 1'b1 : 1'b0;
    assign ext_ram_data = BSE_active && BSE_ext && BSE_write ? BSE_wdata : 'z;

    always_ff @(posedge clk) begin
        if (rst) begin
            BSE_state <= state_idle;
            BSE_addr <= '0;
            BSE_wdata <= '0;
            BSE_ben_n <= 4'b1111;
            BSE_rdata <= '0;
            BSE_cyc <= '0;
            BSE_ext <= 1'b0;
            BSE_write <= 1'b0;
            BSE_dst <= 1'b0;
            BSE_rd <= '0;
`ifdef SIMU
            BSE_Commit <= '0;
`endif
        end
        else begin
            unique case (BSE_state)
                state_idle: begin
                    if (bse_req_shake) begin
                        BSE_state <= state_work;
                        BSE_cyc <= '0;
                        if (IFU_LSU_valid) begin
                            BSE_addr <= IFU_LSU_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                            BSE_ben_n <= 4'b0000;
                            BSE_ext <= IFU_LSU_data.addr[ADDR_SUB_H+1];
                            BSE_write <= 1'b0;
                            BSE_dst <= 1'b0;
`ifdef SIMU
                            BSE_Commit <= IFU_LSU_data.Commit;
`endif
                        end
                        else begin
                            BSE_addr <= ISU_LSU_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                            BSE_wdata <= ISU_LSU_data.data << {ISU_LSU_data.addr[ADDR_SUB_L-1:0], 3'b0};
                            BSE_ben_n <= isu_is_word ? 4'b0000 :
                                         ~(4'b0001 << ISU_LSU_data.addr[ADDR_SUB_L-1:0]);
                            BSE_ext <= isu_is_ext;
                            BSE_write <= isu_is_store;
                            BSE_dst <= 1'b1;
                            BSE_rd <= ISU_LSU_data.gr;
`ifdef SIMU
                            BSE_Commit <= ISU_LSU_data.Commit;
`endif
                            if (!(isu_dom inside {BAS_DOM, EXT_DOM})) begin
                                BSE_state <= isu_is_store ? state_idle : state_dummy;
                                BSE_rdata <= '0;
                            end
                        end
                    end
                end

                state_work: begin
                    if (BSE_cyc >= cyc_t'(RAM_CYC - 1)) begin
                        if (BSE_write) begin
                            BSE_state <= state_idle;
                        end
                        else begin
                            BSE_rdata <= BSE_ext ? ext_ram_data : base_ram_data;
                            BSE_state <= state_send;
                        end
                    end
                    else begin
                        BSE_cyc <= BSE_cyc + 1'b1;
                    end
                end

                state_dummy: begin
                    BSE_state <= state_send;
                end

                state_send: begin
                    if (BSE_dst ? bse_wbu_ready : IFU_LSU_ready) begin
                        BSE_state <= state_idle;
                    end
                end
            endcase
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            uart_tx_on <= 1'b0;
            uart_tx_start <= 1'b0;
            uart_tx_data <= '0;
            uart_access <= '0;
            uart_debug_data <= '0;
            uart_rsp_valid <= 1'b0;
            uart_rsp_data <= '0;
        end
        else begin
            uart_tx_start <= 1'b0;

            if (uart_rsp_fire) begin
                uart_rsp_valid <= 1'b0;
            end

            if (uart_req_fire) begin
                if (uart_byte_access) begin
                    uart_access[uart_byte_index] <= 1'b1;
                end

                if (ISU_LSU_data.oplsu inside {LsuStB, LsuStW}) begin
                    uart_debug_data <= uart_wbyte;
                    if (uart_req_ctrl) begin
                        uart_tx_on <= uart_wbyte[0];
                    end
                    if (uart_req_data && uart_tx_on) begin
                        uart_tx_data <= uart_wbyte;
                        uart_tx_start <= 1'b1;
                    end
                end
                else begin
                    uart_rsp_valid <= 1'b1;
                    uart_rsp_data <= '0;
                    uart_rsp_data.data <= uart_read_data;
                    uart_rsp_data.gr <= ISU_LSU_data.gr;
`ifdef SIMU
                    uart_rsp_data.Commit <= ISU_LSU_data.Commit;
                    uart_rsp_data.Commit.data <= uart_read_data;
`endif
                end
            end
        end
    end

endmodule
