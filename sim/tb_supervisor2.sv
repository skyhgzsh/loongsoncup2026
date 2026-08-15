`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

// Supervisor integration bench for CPU2 (dual issue): drives the official
// UART script, measures the 0x06/0x07 timing interval and checks each
// workload's ExtRAM result.  Commit/Konata plumbing is omitted for now.
module supervisor2_tb;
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

    CPU2 dut (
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
        .rxd          (Rx)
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

    logic        count_active;
    int unsigned elapsed_cycles;
    logic        timer_started;
    logic        timer_stopped;
    int unsigned timer_start_cycle;
    int unsigned timer_stop_cycle;

    longint unsigned iss0, iss1, stall_q0full, stall_front;
    longint unsigned cache_hit, cache_miss;
    always @(posedge clk) begin
        if (!rst && timer_started && !timer_stopped) begin
            if (dut.u_BPU2.IXU0_valid) iss0++;
            if (dut.u_BPU2.IXU1_valid) iss1++;
            if (dut.u_BPU2.q_valid[0] && !dut.u_BPU2.IXU0_valid)
                stall_q0full++;
            if (dut.u_IFU2.IFU_RRU2_valid0 && !dut.u_RAU2.accept0)
                stall_front++;
            if (dut.u_LSU.u_EXT.u_EXT_CACHE.CACHE_LSU_valid) cache_hit++;
            if (dut.u_LSU.u_EXT.u_EXT_CACHE.CACHE_MEM_valid) cache_miss++;
        end
    end

    always @(posedge clk) begin
        if (!rst && elapsed_cycles >= 11500 && elapsed_cycles < 12000) begin
            if (dut.u_RAU2.push_restore && dut.u_RAU2.bju_undo_prd == 43)
                $display("[F43 %0d] restore push tail=%0d", elapsed_cycles, dut.u_RAU2.flt_tail);
            if (dut.u_RAU2.push_wb && dut.merged_wbu_data.old_wd == 43)
                $display("[F43 %0d] wb push old=43 tail=%0d restore=%b", elapsed_cycles, dut.u_RAU2.flt_tail, dut.u_RAU2.push_restore);
            if (dut.u_RAU2.accept0 && dut.u_RAU2.RAU_RFU_data0.prd == 43)
                $display("[F43 %0d] pop0 pc=%05x head=%0d", elapsed_cycles, dut.u_RAU2.RAU_RFU_data0.PC, dut.u_RAU2.flt_head);
            if (dut.u_RAU2.accept1 && dut.u_RAU2.RAU_RFU_data1.prd == 43)
                $display("[F43 %0d] pop1 pc=%05x head=%0d", elapsed_cycles, dut.u_RAU2.RAU_RFU_data1.PC, dut.u_RAU2.flt_head);
        end
        if (!rst && elapsed_cycles < 20000 &&
            dut.u_RAU2.accept0 &&
            dut.u_RAU2.RAU_RFU_data0.Fu == FuBju) begin
            $display("[CAP %0d] pc0=%05x fu0=%b pc1=%05x fu1=%b | accept1=%b ard1=%0d prd1=%0d old1=%0d",
                     elapsed_cycles,
                     dut.u_RAU2.RAU_RFU_data0.PC,
                     dut.u_RAU2.RAU_RFU_data0.Fu,
                     dut.u_RAU2.RAU_RFU_data1.PC,
                     dut.u_RAU2.RAU_RFU_data1.Fu,
                     dut.u_RAU2.accept1,
                     dut.u_RAU2.RAU_RFU_data1.ard,
                     dut.u_RAU2.RAU_RFU_data1.prd,
                     dut.u_RAU2.RAU_RFU_data1.old_wd);
        end
        if (!rst && elapsed_cycles < 20000 &&
            dut.u_RFU2.wen0 && dut.u_RFU2.wen1 &&
            dut.u_RFU2.waddr0 == dut.u_RFU2.waddr1) begin
            $display("[DUP %0d] prd=%0d head=%0d tail=%0d free=%0d | flt=%0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                     elapsed_cycles, dut.u_RFU2.waddr0,
                     dut.u_RAU2.flt_head, dut.u_RAU2.flt_tail,
                     dut.u_RAU2.flt_free,
                     dut.u_RAU2.FLT_q[0], dut.u_RAU2.FLT_q[1],
                     dut.u_RAU2.FLT_q[2], dut.u_RAU2.FLT_q[3],
                     dut.u_RAU2.FLT_q[4], dut.u_RAU2.FLT_q[5],
                     dut.u_RAU2.FLT_q[6], dut.u_RAU2.FLT_q[7],
                     dut.u_RAU2.FLT_q[8], dut.u_RAU2.FLT_q[9],
                     dut.u_RAU2.FLT_q[10], dut.u_RAU2.FLT_q[11],
                     dut.u_RAU2.FLT_q[12], dut.u_RAU2.FLT_q[13],
                     dut.u_RAU2.FLT_q[14], dut.u_RAU2.FLT_q[15]);
        end
        if (!rst && elapsed_cycles >= 9000 && elapsed_cycles <= 12000 &&
            (dut.xiu0_lsu_valid || dut.u_BPU2.IXU0_valid ||
             dut.u_BPU2.IXU1_valid)) begin
            $display("[IS %0d] ixu0=%b pc=%05x fu=%b prd=%0d | ixu1=%b pc=%05x fu=%b prd=%0d | lsu_v=%b lsu_prd=%0d op=%b",
                     elapsed_cycles,
                     dut.u_BPU2.IXU0_valid, dut.u_BPU2.IXU0_data.PC,
                     dut.u_BPU2.IXU0_data.Fu, dut.u_BPU2.IXU0_data.prd,
                     dut.u_BPU2.IXU1_valid, dut.u_BPU2.IXU1_data.PC,
                     dut.u_BPU2.IXU1_data.Fu, dut.u_BPU2.IXU1_data.prd,
                     dut.xiu0_lsu_valid, dut.xiu0_lsu_data.prd,
                     dut.xiu0_lsu_data.op);
        end
        if (!rst && elapsed_cycles % 5000 == 0 && elapsed_cycles < 200000) begin
            $display("[LSU %0d] xiureq_v=%b prd=%0d store=%b st_rdy=%b fast_v=%b | bse_rsv=%b ext_rsv=%b | wbu_reg=%b prd=%0d | xi0_lsu_v=%b xi0_lsu_prd=%0d",
                     elapsed_cycles,
                     dut.u_LSU.reg_xiu_req_valid,
                     dut.u_LSU.reg_xiu_req_data.prd,
                     dut.u_LSU.reg_xiu_store,
                     dut.u_LSU.reg_store_ready,
                     dut.u_LSU.reg_fast_valid,
                     dut.u_LSU.bse_xiu_rsp_valid,
                     dut.u_LSU.ext_xiu_rsp_valid,
                     dut.u_LSU.reg_wbu_valid,
                     dut.u_LSU.reg_wbu_data.prd,
                     dut.xiu0_lsu_valid,
                     dut.xiu0_lsu_data.prd);
        end
        if (!rst && elapsed_cycles >= 5000 && elapsed_cycles <= 30000 &&
            ((dut.u_RFU2.wen0 && dut.u_RFU2.waddr0 == 14) ||
             (dut.u_RFU2.wen1 && dut.u_RFU2.waddr1 == 14) ||
             (dut.merged_wbu_valid && dut.merged_wbu_data.prd == 14) ||
             (dut.u_RAU2.RAU_restore_valid && dut.u_RAU2.RAU_restore_prd == 14))) begin
            $display("[P14 %0d] wen0=%b addr0=%0d wen1=%b addr1=%0d | wbu=%b prd=%0d | restore=%b prd=%0d | rau accept0=%b pc0=%05x pc1=%05x",
                     elapsed_cycles,
                     dut.u_RFU2.wen0, dut.u_RFU2.waddr0,
                     dut.u_RFU2.wen1, dut.u_RFU2.waddr1,
                     dut.merged_wbu_valid, dut.merged_wbu_data.prd,
                     dut.u_RAU2.RAU_restore_valid, dut.u_RAU2.RAU_restore_prd,
                     dut.u_RAU2.accept0,
                     dut.u_RAU2.RAU_RFU_data0.PC,
                     dut.u_RAU2.RAU_RFU_data1.PC);
        end
        if (!rst && (dut.flush_bcast || dut.u_RAU2.RAU_restore_valid) &&
            elapsed_cycles < 200000) begin
            $display("[FL %0d] bcast=%b out_pc=%05x restore=%b prd=%0d undo_v=%b undo_prd=%0d undo_ard=%0d undo_old=%0d",
                     elapsed_cycles, dut.flush_bcast,
                     dut.xiu_out_data.flush_PC,
                     dut.u_RAU2.RAU_restore_valid,
                     dut.u_RAU2.RAU_restore_prd,
                     dut.u_RAU2.bju_undo_valid,
                     dut.u_RAU2.bju_undo_prd,
                     dut.u_RAU2.bju_undo_ard,
                     dut.u_RAU2.bju_undo_old);
        end
        if (rst) begin
            elapsed_cycles <= '0;
        end
        else if (count_active && !timer_stopped) begin
            elapsed_cycles <= elapsed_cycles + 1;
        end
        if (!rst && count_active && elapsed_cycles % 200000 == 0 &&
            elapsed_cycles < 4000000) begin
            $display("[PC %0d] ifu_pc=%05x bpu0=%05x bpu1=%05x ifu_v=%b bpu_rdy=%b",
                     elapsed_cycles,
                     {dut.u_IFU2.PCU_top, dut.u_IFU2.PCU_tag,
                      dut.u_IFU2.PCU_idx, dut.u_IFU2.PCU_off},
                     dut.u_BPU2.q_data[0].PC,
                     dut.u_BPU2.q_data[1].PC,
                     dut.u_IFU2.IFU_RRU2_valid0,
                     dut.u_BPU2.BPU_RFU_ready);
        end
        if (!rst && count_active && dut.u_BPU2.q_valid[0] &&
            dut.u_BPU2.q_data[0].PC == 21'h591 && elapsed_cycles < 3000000 &&
            (elapsed_cycles % 1000 == 0 || elapsed_cycles < 200)) begin
            $display("[Q %0d] q0=%05x fu=%b rs1 prs=%0d byp=%b data=%08x rs2 prs=%0d byp=%b data=%08x | q1=%05x fu=%b | wbu=%b prd=%0d | rau undo=%b restore=%b | rfust=[%b]",
                     elapsed_cycles,
                     dut.u_BPU2.q_data[0].PC, dut.u_BPU2.q_data[0].Fu,
                     dut.u_BPU2.q_data[0].Rs1.prs, dut.u_BPU2.q_data[0].Rs1.byp,
                     dut.u_BPU2.q_data[0].Rs1.rdata,
                     dut.u_BPU2.q_data[0].Rs2.prs, dut.u_BPU2.q_data[0].Rs2.byp,
                     dut.u_BPU2.q_data[0].Rs2.rdata,
                     dut.u_BPU2.q_data[1].PC, dut.u_BPU2.q_data[1].Fu,
                     dut.merged_wbu_valid, dut.merged_wbu_data.prd,
                     dut.u_RAU2.bju_undo_valid, dut.u_RAU2.flush_busy,
                     dut.u_RFU2.RFU_state[dut.u_BPU2.q_data[0].Rs1.prs]);
        end
        if (!rst && count_active && dut.u_BPU2.q_valid[0] &&
            dut.u_BPU2.q_data[0].PC == 21'h59c && elapsed_cycles < 3000000 &&
            elapsed_cycles % 5000 == 0) begin
            $display("[Q2 %0d] q0=%05x fu=%b rs1 prs=%0d byp=%b data=%08x rs2 prs=%0d byp=%b | rfust=%b wbust=%b | wbu=%b prd=%0d | rat1=%0d",
                     elapsed_cycles,
                     dut.u_BPU2.q_data[0].PC, dut.u_BPU2.q_data[0].Fu,
                     dut.u_BPU2.q_data[0].Rs1.prs, dut.u_BPU2.q_data[0].Rs1.byp,
                     dut.u_BPU2.q_data[0].Rs1.rdata,
                     dut.u_BPU2.q_data[0].Rs2.prs, dut.u_BPU2.q_data[0].Rs2.byp,
                     dut.u_RFU2.RFU_state[dut.u_BPU2.q_data[0].Rs1.prs],
                     dut.u_RFU2.WBU_state[dut.u_BPU2.q_data[0].Rs1.prs],
                     dut.merged_wbu_valid, dut.merged_wbu_data.prd,
                     dut.u_RAU2.RAT_probe[1]);
        end
        if (!rst && count_active && elapsed_cycles % 5000 == 0 &&
            elapsed_cycles < 3000000) begin
            $display("[WB %0d] lsu=%b mul=%b alu1=%b(%0d) alu0=%b(%0d) merged=%b(%0d) | rfu_st14=%b wbu_st14=%b owner14=%b | rau tail=%0d free=%0d",
                     elapsed_cycles,
                     dut.lsu_wbu_valid, dut.mul_wbu_valid,
                     dut.alu1_wbu_valid, dut.alu1_wbu_data.prd,
                     dut.alu0_wbu_valid, dut.alu0_wbu_data.prd,
                     dut.merged_wbu_valid, dut.merged_wbu_data.prd,
                     dut.u_RFU2.RFU_state[14], dut.u_RFU2.WBU_state[14],
                     dut.u_RFU2.RFU_owner[14],
                     dut.u_RAU2.flt_tail, dut.u_RAU2.flt_free);
        end
    end

    // URT sends one serial bit per clock under SIMU.
    logic       tx_frame;
    logic [7:0] tx_byte;
    int unsigned tx_bit;
    int unsigned tx_byte_count;

    always @(negedge clk) begin
        if (rst) begin
            tx_frame       <= 1'b0;
            tx_byte        <= '0;
            tx_bit         <= '0;
            tx_byte_count  <= '0;
            timer_started  <= 1'b0;
            timer_stopped  <= 1'b0;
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
            tx_byte_count <= tx_byte_count + 1;
            if (tx_byte_count < 120) begin
                $display("[TX %0d] %02x", tx_byte_count, tx_byte);
            end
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
            while (dut.u_LSU.u_URT.rx_ready !== 1'b0) @(posedge clk);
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
            while (dut.u_LSU.u_URT.rx_ready !== 1'b1) @(posedge clk);
            while (dut.u_LSU.u_URT.rx_ready !== 1'b0) @(posedge clk);
        end
    endtask

    task automatic send_uart_script(input string path);
        integer fd;
        integer character;
        begin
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

    initial begin
        count_active = 1'b0;
        u_bse_mem.clear();
        u_ext_mem.clear();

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
            $display("[SIM] FATAL no TIMETOKEN: elapsed=%0d tx_bytes=%0d tx_byte=%02x",
                     elapsed_cycles, tx_byte_count, tx_byte);
            $fatal(1, "supervisor did not emit TIMETOKEN within %0d cycles", max_cycles);
        end
        disable uart_driver;

        if ($test$plusargs("CHECK_STREAM")) check_stream();
        if ($test$plusargs("CHECK_MATRIX")) check_matrix();
        if ($test$plusargs("CHECK_MIXED"))  check_mixed();
        if ($test$plusargs("CHECK_CRYPTO")) check_crypto();

        $display("[SIM] supervisor interval: %0d cycles (reset-to-stop %0d cycles, %0d TX bytes)",
                 timer_stop_cycle - timer_start_cycle, timer_stop_cycle, tx_byte_count);
        $display("[IPC] issue0=%0d issue1=%0d q0_block=%0d front_stall=%0d cache_hit=%0d miss=%0d",
                 iss0, iss1, stall_q0full, stall_front, cache_hit, cache_miss);
        @(negedge clk);
        $finish;
    end

endmodule
