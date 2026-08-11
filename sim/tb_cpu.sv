`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module cpu_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic rxd = 1'b1;
    wire  txd;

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

    CPU dut (
        .clk,
        .rst,
        .base_ram_data,
        .base_ram_addr,
        .base_ram_be_n,
        .base_ram_ce_n,
        .base_ram_oe_n,
        .base_ram_we_n,
        .ext_ram_data,
        .ext_ram_addr,
        .ext_ram_be_n,
        .ext_ram_ce_n,
        .ext_ram_oe_n,
        .ext_ram_we_n,
        .txd,
        .rxd,
        .commit_valid_bse,
        .commit_bse,
        .commit_valid_ext,
        .commit_ext,
        .commit_valid_urt,
        .commit_urt,
        .commit_valid_nul,
        .commit_nul,
        .commit_valid_wbu,
        .commit_wbu,
        .konata_lanes,
        .konata_flush_valid,
        .konata_flush_cntr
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
        .clk,
        .data(base_ram_data),
        .addr(base_ram_addr),
        .be_n(base_ram_be_n),
        .ce_n(base_ram_ce_n),
        .oe_n(base_ram_oe_n),
        .we_n(base_ram_we_n)
    );

    sim_board_sram_model u_ext_mem (
        .clk,
        .data(ext_ram_data),
        .addr(ext_ram_addr),
        .be_n(ext_ram_be_n),
        .ce_n(ext_ram_ce_n),
        .oe_n(ext_ram_oe_n),
        .we_n(ext_ram_we_n)
    );

    // Bare-metal benchmarks finish by writing this word to the otherwise
    // unused last ExtRAM location.  Count through the end of its RAM
    // transaction, rather than treating a configured timeout as a cycle count.
    localparam addr_sub_t DONE_RAM_ADDR = addr_sub_t'(20'hf_ffff);
    localparam data_t     DONE_MAGIC    = 32'hC0DE_C0DE;

    logic        measure_active;
    logic        done_marker_seen;
    logic        test_done;
    int unsigned elapsed_cycles;
    int unsigned done_cycles;

    always @(posedge clk) begin
        if (rst) begin
            done_marker_seen <= 1'b0;
            test_done        <= 1'b0;
            elapsed_cycles   <= '0;
            done_cycles      <= '0;
        end
        else if (measure_active && !test_done) begin
            elapsed_cycles <= elapsed_cycles + 1;
            if (!done_marker_seen) begin
                if (!ext_ram_ce_n && !ext_ram_we_n &&
                    ext_ram_addr == DONE_RAM_ADDR &&
                    ext_ram_data === DONE_MAGIC && ext_ram_be_n == 4'b0000) begin
                    done_marker_seen <= 1'b1;
                end
            end
            else if (ext_ram_ce_n) begin
                test_done   <= 1'b1;
                done_cycles <= elapsed_cycles + 1;
            end
        end
    end

    always #5 clk = ~clk;

    function automatic data_t fibonacci_expected(input int index);
        unique case (index)
            0: fibonacci_expected = 32'd2;
            1: fibonacci_expected = 32'd3;
            2: fibonacci_expected = 32'd5;
            3: fibonacci_expected = 32'd8;
            4: fibonacci_expected = 32'd13;
            5: fibonacci_expected = 32'd21;
            6: fibonacci_expected = 32'd34;
            7: fibonacci_expected = 32'd55;
            default: fibonacci_expected = 'x;
        endcase
    endfunction

    task automatic check_fibonacci();
        for (int i = 0; i < 8; i = i + 1) begin
            if (u_ext_mem.mem[i] !== fibonacci_expected(i)) begin
                $fatal(1, "fib[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[i], fibonacci_expected(i));
            end
        end
        $display("[SIM] Fibonacci result passed");
    endtask

    localparam int STREAM_SOURCE_WORD = 32'h0010_0000 / 4;
    localparam int STREAM_WORDS       = 32'h0030_0000 / 4;

    task automatic check_stream();
        // STREAM copies 3 MiB from BaseRAM +1 MiB to ExtRAM +0.  Compare the
        // complete output against the image actually loaded into BaseRAM, so
        // the check remains valid if the official pattern generator changes.
        for (int i = 0; i < STREAM_WORDS; i = i + 1) begin
            if (u_ext_mem.mem[i] !== u_bse_mem.mem[STREAM_SOURCE_WORD + i]) begin
                $fatal(1, "STREAM word[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[i], u_bse_mem.mem[STREAM_SOURCE_WORD + i]);
            end
        end
        $display("[SIM] STREAM result passed (%0d words)", STREAM_WORDS);
    endtask

    task automatic check_matrix();
        // C begins at ExtRAM +0x20000; the official reference is loaded at
        // +0x30000 in the same image.
        for (int i = 0; i < 16_384; i = i + 1) begin
            if (u_ext_mem.mem[20'h08000 + i] !== u_ext_mem.mem[20'h0c000 + i]) begin
                $fatal(1, "MATRIX C[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[20'h08000 + i], u_ext_mem.mem[20'h0c000 + i]);
            end
        end
        $display("[SIM] MATRIX result passed (128 x 128 words)");
    endtask

    task automatic check_mixed();
        // The official final source, destination, and signature are loaded
        // at ExtRAM +0x000000; the benchmark itself uses +0x100000 onward.
        for (int i = 0; i < 16_384; i = i + 1) begin
            if (u_ext_mem.mem[20'h40000 + i] !== u_ext_mem.mem[i]) begin
                $fatal(1, "MIXED source[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[20'h40000 + i], u_ext_mem.mem[i]);
            end
            if (u_ext_mem.mem[20'h44000 + i] !== u_ext_mem.mem[20'h04000 + i]) begin
                $fatal(1, "MIXED destination[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[20'h44000 + i], u_ext_mem.mem[20'h04000 + i]);
            end
        end
        for (int i = 0; i < 5; i = i + 1) begin
            if (u_ext_mem.mem[20'h48000 + i] !== u_ext_mem.mem[20'h08000 + i]) begin
                $fatal(1, "MIXED signature[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[20'h48000 + i], u_ext_mem.mem[20'h08000 + i]);
            end
        end
        $display("[SIM] MIXED result passed");
    endtask

    task automatic check_crypto();
        // The 2 MiB CryptoNight reference is loaded in the upper half of
        // BaseRAM, leaving all ExtRAM locations available to the benchmark.
        for (int i = 0; i < 20'h80000; i = i + 1) begin
            if (u_ext_mem.mem[i] !== u_bse_mem.mem[20'h80000 + i]) begin
                $fatal(1, "CRYPTO pad[%0d] = %08x, expected %08x", i,
                       u_ext_mem.mem[i], u_bse_mem.mem[20'h80000 + i]);
            end
        end
        $display("[SIM] CryptoNight result passed (524288 words)");
    endtask

    string bse_hex;
    string bse_mif;
    string bse_ref_mif;
    string ext_hex;
    string ext_mif;
    string commit_trace_path;
    integer commit_trace_fd;
    int unsigned bse_ref_start;
    int unsigned ext_mif_start;
    int unsigned cycles = 10_000;
    int unsigned measured_cycles;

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
        commit_trace_fd      = 0;
        u_bse_mem.clear();
        u_ext_mem.clear();

        if ($value$plusargs("COMMIT_TRACE=%s", commit_trace_path)) begin
            commit_trace_fd = $fopen(commit_trace_path, "w");
            if (commit_trace_fd == 0) begin
                $fatal(1, "cannot open commit trace %s", commit_trace_path);
            end
        end

        if ($value$plusargs("BSE_HEX=%s", bse_hex)) begin
            u_bse_mem.load_hex(bse_hex);
        end
        if ($value$plusargs("BSE_MIF=%s", bse_mif)) begin
            u_bse_mem.load_memb(bse_mif);
        end
        if ($value$plusargs("BSE_REF_MIF=%s", bse_ref_mif)) begin
            if (!$value$plusargs("BSE_REF_START=%h", bse_ref_start)) begin
                bse_ref_start = '0;
            end
            u_bse_mem.load_memb_at(bse_ref_mif, bse_ref_start);
        end
        if ($value$plusargs("EXT_HEX=%s", ext_hex)) begin
            u_ext_mem.load_hex(ext_hex);
        end
        if ($value$plusargs("EXT_MIF=%s", ext_mif)) begin
            if ($value$plusargs("EXT_MIF_START=%h", ext_mif_start)) begin
                u_ext_mem.load_memb_at(ext_mif, ext_mif_start);
            end
            else begin
                u_ext_mem.load_memb(ext_mif);
            end
        end
        void'($value$plusargs("CYCLES=%d", cycles));

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst            = 1'b0;
        measure_active = 1'b1;

        if ($test$plusargs("WAIT_DONE")) begin
            while (!test_done && elapsed_cycles <= cycles) begin
                @(posedge clk);
            end
            if (!test_done) begin
                $fatal(1, "benchmark did not reach completion marker within %0d cycles", cycles);
            end
            // The marker store has completed before test_done is asserted;
            // use one more edge to keep check timing independent of NBA order.
            @(posedge clk);
            $display("[SIM] completion marker finished after %0d cycles", done_cycles);
            measured_cycles = done_cycles;
        end
        else begin
            repeat (cycles) @(posedge clk);
            measured_cycles = cycles;
        end

        if ($test$plusargs("CHECK_FIB")) begin
            check_fibonacci();
        end
        if ($test$plusargs("CHECK_STREAM")) begin
            check_stream();
        end
        if ($test$plusargs("CHECK_MATRIX")) begin
            check_matrix();
        end
        if ($test$plusargs("CHECK_MIXED")) begin
            check_mixed();
        end
        if ($test$plusargs("CHECK_CRYPTO")) begin
            check_crypto();
        end
        if (!$test$plusargs("WAIT_DONE")) begin
            $display("[SIM] finished after %0d cycles", cycles);
        end
        $display("[SIM] elapsed time at %0d Hz: %.3f us (%0d cycles)",
                 CLK_FREQ, measured_cycles * 1.0e6 / CLK_FREQ,
                 measured_cycles);
        if ($test$plusargs("DEBUG_STATE")) begin
            $display("[SIM] IFU PC=%08x a0=%08x a1=%08x a2=%08x marker=%08x",
                     pc_ext({dut.u_IFU.PCU_top, dut.u_IFU.PCU_tag,
                             dut.u_IFU.PCU_idx, dut.u_IFU.PCU_off}),
                     dut.u_RRU.RFU_PRF[dut.u_RRU.RAU_RAT[4]],
                     dut.u_RRU.RFU_PRF[dut.u_RRU.RAU_RAT[5]],
                     dut.u_RRU.RFU_PRF[dut.u_RRU.RAU_RAT[6]],
                     u_ext_mem.mem[DONE_RAM_ADDR]);
        end
        @(negedge clk);
        if (commit_trace_fd != 0) $fclose(commit_trace_fd);
        $finish;
    end

`ifdef TRACE
    initial begin
        $dumpfile("build/cpu.vcd");
        $dumpvars(0, cpu_tb);
    end
`endif

endmodule
