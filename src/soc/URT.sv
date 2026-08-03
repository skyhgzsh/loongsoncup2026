`include "CFG.svh"
`include "BUS.svh"
`include "ISA.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// Minimal fixed-baud UART target required by doc/supervisor.md.
// DATA(+0) and STATUS(+5) are functional; +1/+2/+3/+4 writes are accepted so
// the supervisor's 16550-style setup sequence can run unchanged.
module URT (
    input logic clk,
    input logic rst,

    input  logic     ISU_URT_valid,
    input  ISU_LSU_t ISU_URT_data,
    output logic     URT_ISU_ready,

    output logic URT_ISU_valid,
    output WBU_t URT_ISU_data,
    input  logic ISU_URT_ready,

`ifdef SIMU
    output logic    trace_read_valid,
    output Commit_t trace_read_commit,
    output logic    trace_store_done,
    output Commit_t trace_store_commit,
`endif

    output logic txd,
    input  wire  rxd
);

`ifdef SIMULATION
    localparam int BIT_CYCLES = 1;
`else
    localparam int BIT_CYCLES = (CLK_FREQ + UART_BAUD / 2) / UART_BAUD;
`endif
    localparam int BAUD_CNT_W = (BIT_CYCLES <= 1) ? 1 : $clog2(BIT_CYCLES);
    localparam int HALF_CYCLES = BIT_CYCLES / 2;
    typedef logic [BAUD_CNT_W-1:0] baud_cnt_t;

    typedef enum logic [1:0] {
        rx_idle,
        rx_start,
        rx_data,
        rx_stop
    } rx_state_t;

    logic  [5:0] reg_offs;
    logic        is_store;
    logic        is_byte;
    logic        data_access;
    logic        lcr_access;
    logic        status_access;
    logic  [7:0] write_byte;
    logic        dlab_q;
    data_t       read_data;

    logic req_fire;
    logic rsp_fire;
    logic data_write;
    logic data_read;
    logic tx_ready;

    logic rsp_valid_q;
    WBU_t rsp_data_q;

    logic            tx_pending_q;
    logic            tx_active;
    logic      [9:0] tx_frame_q;
    logic      [3:0] tx_bits_left_q;
    baud_cnt_t       tx_cnt_q;

    rx_state_t       rx_state_q;
    baud_cnt_t       rx_cnt_q;
    logic      [2:0] rx_bit_q;
    logic      [7:0] rx_shift_q;
    logic      [7:0] rx_data_q;
    logic            rx_ready_q;
    logic            rx_clear;

`ifndef SIMULATION
    logic [1:0] rxd_sync_q;
    wire        rx_pin = rxd_sync_q[1];
`else
    wire rx_pin = rxd;
`endif

    always_comb begin
        reg_offs      = ISU_URT_data.addr[5:0];
        is_store      = ISU_URT_data.oplsu[2];
        is_byte       = !ISU_URT_data.oplsu[1];
        data_access   = is_byte && reg_offs == UART_DATA_OFFS[5:0];
        lcr_access    = is_byte && reg_offs == UART_CTRL_OFFS[5:0];
        status_access = is_byte && reg_offs == UART_STAT_OFFS[5:0];
        write_byte    = ISU_URT_data.data[7:0];
        data_write    = is_store && data_access && !dlab_q;
        data_read     = !is_store && data_access && !dlab_q;
        tx_active     = tx_bits_left_q != '0;
        tx_ready      = !(tx_active || tx_pending_q);

        read_data = '0;
        if (data_read) begin
            read_data = {{24{rx_data_q[7]}}, rx_data_q};
        end
        else if (!is_store && status_access) begin
            read_data[0] = rx_ready_q;
            read_data[5] = tx_ready;
            read_data[6] = tx_ready;
        end
        else if (!is_store && lcr_access) begin
            read_data = {24'b0, dlab_q, 7'b0};
        end

        URT_ISU_ready = !rst && (!rsp_valid_q || ISU_URT_ready) && !(ISU_URT_valid && data_write && !tx_ready);
        req_fire      = ISU_URT_valid && URT_ISU_ready;
        rsp_fire      = !rst && rsp_valid_q && ISU_URT_ready;
        rx_clear      = rst || (req_fire && data_read);

        URT_ISU_valid = !rst && rsp_valid_q;
        URT_ISU_data  = rsp_data_q;

`ifdef SIMU
        trace_read_valid   = URT_ISU_valid;
        trace_read_commit  = URT_ISU_data.Commit;
        trace_store_done   = !rst && req_fire && is_store;
        trace_store_commit = ISU_URT_data.Commit;
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            dlab_q      <= 1'b0;
            rsp_valid_q <= 1'b0;
            rsp_data_q  <= '0;
        end
        else begin
            if (rsp_fire) begin
                rsp_valid_q <= 1'b0;
            end

            if (req_fire) begin
                if (is_store) begin
                    if (lcr_access) begin
                        dlab_q <= write_byte[7];
                    end
                end
                else begin
                    rsp_valid_q     <= 1'b1;
                    rsp_data_q      <= '0;
                    rsp_data_q.data <= read_data;
                    rsp_data_q.gr   <= ISU_URT_data.gr;
`ifdef SIMU
                    rsp_data_q.Commit      <= ISU_URT_data.Commit;
                    rsp_data_q.Commit.data <= read_data;
`endif
                end
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            tx_pending_q   <= 1'b0;
            tx_frame_q     <= 10'b11_1111_1111;
            tx_bits_left_q <= '0;
            tx_cnt_q       <= '0;
            txd            <= 1'b1;
        end
        else if (!tx_active && tx_pending_q) begin
            tx_pending_q   <= 1'b0;
            tx_bits_left_q <= 4'd10;
            tx_cnt_q       <= '0;
            txd            <= tx_frame_q[0];
        end
        else if (!tx_active) begin
            tx_cnt_q <= '0;
            txd      <= 1'b1;
            if (req_fire && data_write) begin
                tx_pending_q <= 1'b1;
                tx_frame_q   <= {1'b1, write_byte, 1'b0};
            end
        end
        else if (tx_cnt_q != baud_cnt_t'(BIT_CYCLES - 1)) begin
            tx_cnt_q <= tx_cnt_q + 1'b1;
        end
        else begin
            tx_cnt_q <= '0;
            if (tx_bits_left_q == 4'd1) begin
                tx_bits_left_q <= '0;
                txd            <= 1'b1;
            end
            else begin
                txd            <= tx_frame_q[1];
                tx_frame_q     <= {1'b1, tx_frame_q[9:1]};
                tx_bits_left_q <= tx_bits_left_q - 1'b1;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_state_q <= rx_idle;
            rx_cnt_q   <= '0;
            rx_bit_q   <= '0;
            rx_shift_q <= '0;
            rx_data_q  <= '0;
            rx_ready_q <= 1'b0;
`ifndef SIMULATION
            rxd_sync_q <= 2'b11;
`endif
        end
        else begin
`ifndef SIMULATION
            rxd_sync_q <= {rxd_sync_q[0], rxd};
`endif

            if (rx_clear) begin
                rx_ready_q <= 1'b0;
            end

            unique case (rx_state_q)
                rx_idle: begin
                    rx_cnt_q <= '0;
                    if (!rx_pin) begin
                        rx_bit_q <= '0;
                        if (HALF_CYCLES == 0) begin
                            rx_state_q <= rx_data;
                        end
                        else begin
                            rx_state_q <= rx_start;
                            rx_cnt_q   <= baud_cnt_t'(HALF_CYCLES - 1);
                        end
                    end
                end
                rx_start: begin
                    if (rx_cnt_q != '0) begin
                        rx_cnt_q <= rx_cnt_q - 1'b1;
                    end
                    else if (!rx_pin) begin
                        rx_state_q <= rx_data;
                        rx_cnt_q   <= baud_cnt_t'(BIT_CYCLES - 1);
                    end
                    else begin
                        rx_state_q <= rx_idle;
                    end
                end
                rx_data: begin
                    if (rx_cnt_q != '0) begin
                        rx_cnt_q <= rx_cnt_q - 1'b1;
                    end
                    else begin
                        rx_shift_q <= {rx_pin, rx_shift_q[7:1]};
                        rx_cnt_q   <= baud_cnt_t'(BIT_CYCLES - 1);
                        if (rx_bit_q == 3'd7) begin
                            rx_state_q <= rx_stop;
                        end
                        else begin
                            rx_bit_q <= rx_bit_q + 1'b1;
                        end
                    end
                end
                rx_stop: begin
                    if (rx_cnt_q != '0) begin
                        rx_cnt_q <= rx_cnt_q - 1'b1;
                    end
                    else begin
                        rx_state_q <= rx_idle;
                        if (rx_pin) begin
                            rx_data_q <= rx_shift_q;
                            if (!rx_clear) begin
                                rx_ready_q <= 1'b1;
                            end
                        end
                    end
                end
            endcase
        end
    end

endmodule
