`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

// Integration bench for the unmodified supervisor monitor.  It drives the
// official five-byte UART script (G plus a UTEST_* entry address), waits for
// the monitor's 0x06/0x07 timing tokens, and then checks the test result.
module supervisor_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic Rx  = 1'b1;
    logic Tx;

    tri  [31:0] base_ram_data;
    wire [19:0] base_ram_addr;
    wire [ 3:0] base_ram_be_n;
    wire        base_ram_ce_n;
    wire        base_ram_oe_n;
    wire        base_ram_we_n;

    tri  [31:0] ext_ram_data;
    wire [19:0] ext_ram_addr;
    wire [ 3:0] ext_ram_be_n;
    wire        ext_ram_ce_n;
    wire        ext_ram_oe_n;
    wire        ext_ram_we_n;

    logic    commit_valid_bse;
    Commit_t commit_bse;
    logic    commit_valid_ext;
    Commit_t commit_ext;
    logic    commit_valid_urt;
    Commit_t commit_urt;
    logic    commit_valid_nul;
    Commit_t commit_nul;
    logic    commit_valid_wbu;
    Commit_t commit_wbu;
    KonataLane_t konata_lanes [0:KONATA_LANE_COUNT-1];
    logic        konata_flush_valid;
    logic [31:0] konata_flush_cntr;

    CPU dut (
        .clk          (clk),
        .rst          (rst),
        .base_ram_data(base_ram_data),
        .base_ram_addr(base_ram_addr),
        .base_ram_be_n(base_ram_be_n),
        .base_ram_ce_n(base_ram_ce_n),
        .base_ram_oe_n(base_ram_oe_n),
        .base_ram_we_n(base_ram_we_n),
        .ext_ram_data (ext_ram_data),
        .ext_ram_addr (ext_ram_addr),
        .ext_ram_be_n (ext_ram_be_n),
        .ext_ram_ce_n (ext_ram_ce_n),
        .ext_ram_oe_n (ext_ram_oe_n),
        .ext_ram_we_n (ext_ram_we_n),
        .txd          (Tx),
        .rxd          (Rx),
        .commit_valid_bse(commit_valid_bse),
        .commit_bse      (commit_bse),
        .commit_valid_ext(commit_valid_ext),
        .commit_ext      (commit_ext),
        .commit_valid_urt(commit_valid_urt),
        .commit_urt      (commit_urt),
        .commit_valid_nul(commit_valid_nul),
        .commit_nul      (commit_nul),
        .commit_valid_wbu(commit_valid_wbu),
        .commit_wbu      (commit_wbu),
        .konata_lanes    (konata_lanes),
        .konata_flush_valid(konata_flush_valid),
        .konata_flush_cntr(konata_flush_cntr)
    );

    KonataTrace u_konata_trace (
        .clk,
        .rst,
        .lanes(konata_lanes),
        .flush_valid(konata_flush_valid),
        .flush_cntr(konata_flush_cntr),
        .retire_valid_bse(commit_valid_bse),
        .retire_bse(commit_bse),
        .retire_valid_ext(commit_valid_ext),
        .retire_ext(commit_ext),
        .retire_valid_urt(commit_valid_urt),
        .retire_urt(commit_urt),
        .retire_valid_wbu(commit_valid_wbu),
        .retire_wbu(commit_wbu)
    );

    sim_board_sram_model u_bse_mem (
        .clk  (clk),
        .data (base_ram_data),
        .addr (base_ram_addr),
        .be_n (base_ram_be_n),
        .ce_n (base_ram_ce_n),
        .oe_n (base_ram_oe_n),
        .we_n (base_ram_we_n)
    );

    sim_board_sram_model u_ext_mem (
        .clk  (clk),
        .data (ext_ram_data),
        .addr (ext_ram_addr),
        .be_n (ext_ram_be_n),
        .ce_n (ext_ram_ce_n),
        .oe_n (ext_ram_oe_n),
        .we_n (ext_ram_we_n)
    );

    always #5 clk = ~clk;

    // Counter starts when reset is released.  The reported benchmark interval
    // is the supervisor-defined span between the serial 0x06 and 0x07 tokens.
    logic        count_active;
    int unsigned elapsed_cycles;
    logic        timer_started;
    logic        timer_stopped;
    int unsigned timer_start_cycle;
    int unsigned timer_stop_cycle;

    always @(posedge clk) begin
        if (rst) begin
            elapsed_cycles <= '0;
        end
        else if (count_active && !timer_stopped) begin
            elapsed_cycles <= elapsed_cycles + 1;
        end
    end

    // URT sends one serial bit per clock under SIMU.  Sampling at the
    // falling edge observes each bit after the transmitter state update.
    logic       tx_frame;
    logic [7:0] tx_byte;
    int unsigned tx_bit;
    int unsigned tx_byte_count;
    string expected_welcome = "MONITOR for Loongarch32 - initialized.";

    function automatic bit expected_tx_byte(
        input int unsigned index,
        output logic [7:0] expected
    );
        if (index < expected_welcome.len()) begin
            expected = expected_welcome[index];
            return 1'b1;
        end
        if (index == expected_welcome.len()) begin
            expected = 8'h06;
            return 1'b1;
        end
        if (index == expected_welcome.len() + 1) begin
            expected = 8'h07;
            return 1'b1;
        end
        expected = '0;
        return 1'b0;
    endfunction

    always @(negedge clk) begin
        if (rst) begin
            tx_frame        <= 1'b0;
            tx_byte         <= '0;
            tx_bit          <= '0;
            tx_byte_count   <= '0;
            timer_started   <= 1'b0;
            timer_stopped   <= 1'b0;
            timer_start_cycle <= '0;
            timer_stop_cycle  <= '0;
        end
        else if (!tx_frame) begin
            if (!Tx) begin
                tx_frame <= 1'b1;
                tx_bit   <= '0;
                tx_byte  <= '0;
            end
        end
        else if (tx_bit < 8) begin
            tx_byte[tx_bit] <= Tx;
            tx_bit          <= tx_bit + 1;
        end
        else begin
            if (Tx !== 1'b1) begin
                $fatal(1, "UART TX frame has no stop bit");
            end
            begin : check_expected_tx
                logic [7:0] expected;
                if (expected_tx_byte(tx_byte_count, expected)) begin
                    if (tx_byte !== expected) begin
                        $fatal(1, "UART TX byte[%0d]=%02x expected %02x",
                               tx_byte_count, tx_byte, expected);
                    end
                end
                else begin
                    $fatal(1, "UART TX extra byte[%0d]=%02x", tx_byte_count, tx_byte);
                end
            end
            tx_byte_count <= tx_byte_count + 1;
            if (tx_byte == 8'h06) begin
                timer_started     <= 1'b1;
                timer_start_cycle <= elapsed_cycles;
                $display("[SIM] supervisor TIMERSET at cycle %0d", elapsed_cycles);
            end
            if (tx_byte == 8'h07 && timer_started) begin
                timer_stopped    <= 1'b1;
                timer_stop_cycle <= elapsed_cycles;
                $display("[SIM] supervisor TIMETOKEN at cycle %0d", elapsed_cycles);
            end
            tx_frame <= 1'b0;
        end
    end

    task automatic send_rx_byte(input logic [7:0] value);
        begin
            // Preserve the one-byte UART receiver contract: do not send the
            // next command byte until the shell has consumed the previous one.
            while (dut.u_LSU.u_URT.rx_ready_q !== 1'b0) @(posedge clk);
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
            while (dut.u_LSU.u_URT.rx_ready_q !== 1'b1) @(posedge clk);
            while (dut.u_LSU.u_URT.rx_ready_q !== 1'b0) @(posedge clk);
        end
    endtask

    task automatic send_uart_script(input string path);
        integer fd;
        integer character;
        begin
            // Wait until the supervisor has reached WELCOME and emitted at
            // least one byte.  This keeps the UART script aligned with the
            // shell without depending on internal UART control registers.
            while (tx_byte_count == 0) @(posedge clk);
            repeat (64) @(posedge clk);

            fd = $fopen(path, "rb");
            if (fd == 0) begin
                $fatal(1, "cannot open UART script %s", path);
            end
            while (1) begin
                character = $fgetc(fd);
                if (character == -1) begin
                    break;
                end
                send_rx_byte(character[7:0]);
            end
            $fclose(fd);
            $display("[SIM] injected supervisor UART script %s", path);
        end
    endtask

    localparam int unsigned STREAM_SOURCE_WORD = 32'h0010_0000 / 4;
    localparam int unsigned STREAM_WORDS       = 32'h0030_0000 / 4;
    localparam int unsigned MATRIX_C_WORD      = 32'h0002_0000 / 4;
    localparam int unsigned MATRIX_REF_WORD    = 32'h0003_0000 / 4;
    localparam int unsigned MIXED_SOURCE_WORD  = 32'h0010_0000 / 4;
    localparam int unsigned MIXED_DEST_WORD    = 32'h0011_0000 / 4;
    localparam int unsigned MIXED_SIG_WORD     = 32'h0012_0000 / 4;
    localparam int unsigned MIXED_REF_DEST_WORD = 32'h0001_0000 / 4;
    localparam int unsigned MIXED_REF_SIG_WORD  = 32'h0002_0000 / 4;
    localparam int unsigned CRYPTO_WORDS       = 32'h0020_0000 / 4;
    localparam int unsigned CRYPTO_REF_WORD    = 32'h0020_0000 / 4;

    task automatic check_stream();
        for (int i = 0; i < STREAM_WORDS; i = i + 1) begin
            if (u_ext_mem.mem[i] !== u_bse_mem.mem[STREAM_SOURCE_WORD + i]) begin
                $fatal(1, "STREAM word[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[i], u_bse_mem.mem[STREAM_SOURCE_WORD + i]);
            end
        end
        $display("[SIM] supervisor STREAM result passed (%0d words)", STREAM_WORDS);
    endtask

    task automatic check_matrix();
        for (int i = 0; i < 16_384; i = i + 1) begin
            if (u_ext_mem.mem[MATRIX_C_WORD + i] !== u_ext_mem.mem[MATRIX_REF_WORD + i]) begin
                $fatal(1, "MATRIX C[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[MATRIX_C_WORD + i], u_ext_mem.mem[MATRIX_REF_WORD + i]);
            end
        end
        $display("[SIM] supervisor MATRIX result passed (128 x 128 words)");
    endtask

    task automatic check_mixed();
        for (int i = 0; i < 16_384; i = i + 1) begin
            if (u_ext_mem.mem[MIXED_SOURCE_WORD + i] !== u_ext_mem.mem[i]) begin
                $fatal(1, "MIXED source[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[MIXED_SOURCE_WORD + i], u_ext_mem.mem[i]);
            end
            if (u_ext_mem.mem[MIXED_DEST_WORD + i] !== u_ext_mem.mem[MIXED_REF_DEST_WORD + i]) begin
                $fatal(1, "MIXED destination[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[MIXED_DEST_WORD + i], u_ext_mem.mem[MIXED_REF_DEST_WORD + i]);
            end
        end
        for (int i = 0; i < 5; i = i + 1) begin
            if (u_ext_mem.mem[MIXED_SIG_WORD + i] !== u_ext_mem.mem[MIXED_REF_SIG_WORD + i]) begin
                $fatal(1, "MIXED signature[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[MIXED_SIG_WORD + i], u_ext_mem.mem[MIXED_REF_SIG_WORD + i]);
            end
        end
        $display("[SIM] supervisor MIXED result passed");
    endtask

    task automatic check_crypto();
        for (int i = 0; i < CRYPTO_WORDS; i = i + 1) begin
            if (u_ext_mem.mem[i] !== u_bse_mem.mem[CRYPTO_REF_WORD + i]) begin
                $fatal(1, "CRYPTO pad[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[i], u_bse_mem.mem[CRYPTO_REF_WORD + i]);
            end
        end
        $display("[SIM] supervisor CryptoNight result passed (%0d words)", CRYPTO_WORDS);
    endtask

    string bse_mif;
    string bse_ref_mif;
    string ext_mif;
    string uart_script;
    int unsigned bse_ref_start;
    int unsigned ext_mif_start;
    int unsigned max_cycles = 10_000_000;
    string commit_trace_path;
    integer commit_trace_fd;
    task automatic write_commit(input Commit_t commit);
        if (commit_trace_fd != 0) begin
            $fdisplay(commit_trace_fd,
                "%0d %08x %08x %08x %08x %0d %0d %0d %08x %0d",
                commit.cntr, commit.PC, commit.inst, commit.NPC,
                commit.addr, commit.len, commit.wen, commit.sign,
                commit.data, commit.rd);
        end
    endtask

    always @(posedge clk) begin
        if (!rst && commit_trace_fd != 0) begin
            if (commit_valid_wbu) write_commit(commit_wbu);
            if (commit_valid_bse) write_commit(commit_bse);
            if (commit_valid_ext) write_commit(commit_ext);
            if (commit_valid_urt) write_commit(commit_urt);
        end
    end

    initial begin
        commit_trace_fd = 0;
        count_active = 1'b0;
        u_bse_mem.clear();
        u_ext_mem.clear();

        if ($value$plusargs("COMMIT_TRACE=%s", commit_trace_path)) begin
            commit_trace_fd = $fopen(commit_trace_path, "w");
            if (commit_trace_fd == 0) begin
                $fatal(1, "cannot open commit trace %s", commit_trace_path);
            end
        end

        if (!$value$plusargs("BSE_MIF=%s", bse_mif)) begin
            $fatal(1, "BSE_MIF is required for supervisor simulation");
        end
        if (!$value$plusargs("UART_SCRIPT=%s", uart_script)) begin
            $fatal(1, "UART_SCRIPT is required for supervisor simulation");
        end
        u_bse_mem.load_memb(bse_mif);

        if ($value$plusargs("BSE_REF_MIF=%s", bse_ref_mif)) begin
            if (!$value$plusargs("BSE_REF_START=%h", bse_ref_start)) begin
                bse_ref_start = '0;
            end
            u_bse_mem.load_memb_at(bse_ref_mif, bse_ref_start);
        end
        if ($value$plusargs("EXT_MIF=%s", ext_mif)) begin
            if ($value$plusargs("EXT_MIF_START=%h", ext_mif_start)) begin
                u_ext_mem.load_memb_at(ext_mif, ext_mif_start);
            end
            else begin
                u_ext_mem.load_memb(ext_mif);
            end
        end
        void'($value$plusargs("CYCLES=%d", max_cycles));

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst          = 1'b0;
        count_active = 1'b1;

        fork
            begin : uart_driver
                send_uart_script(uart_script);
            end
        join_none

        while (!timer_stopped && elapsed_cycles <= max_cycles) begin
            @(posedge clk);
        end
        if (!timer_stopped) begin
            $fatal(1, "supervisor did not emit TIMETOKEN within %0d cycles", max_cycles);
        end
        disable uart_driver;

        if (tx_byte_count != expected_welcome.len() + 2) begin
            $fatal(1, "UART TX byte count=%0d expected=%0d",
                   tx_byte_count, expected_welcome.len() + 2);
        end

        if ($test$plusargs("CHECK_STREAM")) check_stream();
        if ($test$plusargs("CHECK_MATRIX")) check_matrix();
        if ($test$plusargs("CHECK_MIXED"))  check_mixed();
        if ($test$plusargs("CHECK_CRYPTO")) check_crypto();

        $display("[SIM] supervisor interval: %0d cycles (reset-to-stop %0d cycles, %0d TX bytes)",
                 timer_stop_cycle - timer_start_cycle, timer_stop_cycle, tx_byte_count);
        @(negedge clk);
        if (commit_trace_fd != 0) $fclose(commit_trace_fd);
        $finish;
    end

endmodule
