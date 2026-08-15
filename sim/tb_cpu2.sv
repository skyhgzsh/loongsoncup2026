`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

// Minimal harness for CPU2: boots the fib image and checks the first eight
// ExtRAM words once the completion marker appears.
module cpu2_tb;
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
        .clk(clk),
        .rst(rst),
        .base_ram_data(base_ram_data),
        .base_ram_addr(base_ram_addr),
        .base_ram_be_n(base_ram_be_n),
        .base_ram_ce_n(base_ram_ce_n),
        .base_ram_oe_n(base_ram_oe_n),
        .base_ram_we_n(base_ram_we_n),
        .ext_ram_data(ext_ram_data),
        .ext_ram_addr(ext_ram_addr),
        .ext_ram_be_n(ext_ram_be_n),
        .ext_ram_ce_n(ext_ram_ce_n),
        .ext_ram_oe_n(ext_ram_oe_n),
        .ext_ram_we_n(ext_ram_we_n),
        .txd(Tx),
        .rxd(Rx)
    );

    sim_board_sram_model u_bse_mem (
        .clk(clk),
        .data(base_ram_data),
        .addr(base_ram_addr),
        .be_n(base_ram_be_n),
        .ce_n(base_ram_ce_n),
        .oe_n(base_ram_oe_n),
        .we_n(base_ram_we_n)
    );

    sim_board_sram_model u_ext_mem (
        .clk(clk),
        .data(ext_ram_data),
        .addr(ext_ram_addr),
        .be_n(ext_ram_be_n),
        .ce_n(ext_ram_ce_n),
        .oe_n(ext_ram_oe_n),
        .we_n(ext_ram_we_n)
    );

    always #5 clk = ~clk;

    int unsigned cycles = 10000;
    int unsigned elapsed_cycles;
    logic measure_active;
    logic test_done;
    int unsigned done_cycles;
    logic done_marker_seen;
    // TEMP watchdog.
    int unsigned last_progress;

    always @(posedge clk) begin
        if (rst) begin
            done_marker_seen <= 1'b0;
            test_done       <= 1'b0;
            elapsed_cycles <= '0;
            done_cycles    <= '0;
        end
        else if (measure_active && !test_done) begin
            elapsed_cycles <= elapsed_cycles + 1;
            if (!done_marker_seen) begin
                if (!ext_ram_ce_n && !ext_ram_we_n &&
                    ext_ram_addr == 20'hf_ffff &&
                    ext_ram_data === 32'hC0DE_C0DE &&
                    ext_ram_be_n == 4'b0000) begin
                    done_marker_seen <= 1'b1;
                end
            end
            else if (ext_ram_ce_n) begin
                test_done   <= 1'b1;
                done_cycles <= elapsed_cycles + 1;
            end
            if (dut.merged_wbu_valid) begin
                last_progress <= elapsed_cycles;
            end
            else if (elapsed_cycles - last_progress > 3000) begin
                $display("[WATCHDOG] stalled at %0d | BPU q0 v=%b pc=%05x fu=%b byp=%b/%b q1 v=%b pc=%05x fu=%b | RAU flt_busy=%b | IFU v0=%b v1=%b state=%b hit=%b req_end=%b rsp_end=%b rdy=%b",
                         elapsed_cycles,
                         dut.u_BPU2.q_valid[0],
                         dut.u_BPU2.q_data[0].PC,
                         dut.u_BPU2.q_data[0].Fu,
                         dut.u_BPU2.q_data[0].Rs1.byp,
                         dut.u_BPU2.q_data[0].Rs2.byp,
                         dut.u_BPU2.q_valid[1],
                         dut.u_BPU2.q_data[1].PC,
                         dut.u_BPU2.q_data[1].Fu,
                         dut.u_RAU2.flush_busy,
                         dut.u_IFU2.IFU_RRU2_valid0,
                         dut.u_IFU2.IFU_RRU2_valid1,
                         dut.u_IFU2.ICU_state,
                         dut.u_IFU2.hit,
                         dut.u_IFU2.req_end,
                         dut.u_IFU2.rsp_end,
                         dut.u_IFU2.RRU2_IFU_ready);
                $display("[WATCHDOG] IFU rsp_off=%0d | LSU ifu_rsp valid=%b | BSE ifu_req v=%b rdy=%b rsp_v=%b | BSE req_state=%b busy=%b",
                         dut.u_IFU2.rsp_off,
                         dut.u_LSU.LSU_IFU_valid,
                         dut.u_LSU.bse_ifu_req_valid,
                         dut.u_LSU.bse_ifu_req_ready,
                         dut.u_LSU.bse_ifu_rsp_valid,
                         dut.u_LSU.u_BSE.u_RAM.req_state,
                         dut.u_LSU.u_BSE.u_RAM.req_busy);
                $display("[WATCHDOG] WBU lsu_v=%b mul_v=%b alu1_v=%b alu0_v=%b merged=%b | IXU0 rdy=%b skd=%b | XIU1 rdy=%b",
                         dut.lsu_wbu_valid,
                         dut.mul_wbu_valid,
                         dut.alu1_wbu_valid,
                         dut.alu0_wbu_valid,
                         dut.merged_wbu_valid,
                         dut.ixu0_ready,
                         dut.u_XIU0.skd_WBU_valid,
                         dut.ixu1_ready);
                $display("[WATCHDOG] RAU head=%0d tail=%0d mayfull=%b empty=%b inflight2=%b accept0=%b | RFU rd_rdy0=%b rd_rdy1=%b bpu_rdy=%b",
                         dut.u_RAU2.flt_head,
                         dut.u_RAU2.flt_tail,
                         dut.u_RAU2.flt_may_full,
                         dut.u_RAU2.flt_empty,
                         dut.u_RAU2.bju_inflight2,
                         dut.u_RAU2.accept0,
                         dut.u_RFU2.rd_ready0,
                         dut.u_RFU2.rd_ready1,
                         dut.u_BPU2.BPU_RFU_ready);
                $display("[WATCHDOG] BPU ixu0_v=%b cap0_rdy=%b fu_ok=%b | ixu1_v=%b | xi0_issue=%b",
                         dut.u_BPU2.IXU0_valid,
                         dut.u_BPU2.cap0_ready,
                         dut.u_BPU2.cap0_fu_ok,
                         dut.u_BPU2.IXU1_valid,
                         dut.u_XIU0.issue);
                $fatal(1, "watchdog: stalled");
            end
        end
    end

    // TEMP: branch/flush trace.
    always @(posedge clk) begin
        if (!rst && elapsed_cycles < 3000 &&
            (dut.flush_bcast || dut.branch_retired)) begin
            $display("[BR %0d] flush=%b retired=%b out_pc=%05x out_fl=%b",
                     elapsed_cycles, dut.flush_bcast, dut.branch_retired,
                     dut.xiu_out_data.flush_PC,
                     dut.xiu_out_data.flush_valid);
        end
    end

    // TEMP: trace the first 40 cycles of the refill handshake.
    always @(posedge clk) begin
        if (!rst && elapsed_cycles < 40) begin
            $display("[T %0d] IFU st=%b req_v=%b req_rdy=%b shake=%b req_off=%0d req_end=%b rsp_off=%0d rsp_end=%b rsp_rdy=%b rsp_v=%b | BSE req_state=%b busy=%b rsp_q2=%b",
                     elapsed_cycles,
                     dut.u_IFU2.ICU_state,
                     dut.u_IFU2.IFU_RAM_valid,
                     dut.u_IFU2.RAM_IFU_ready,
                     dut.u_IFU2.IFU_RAM_shake,
                     dut.u_IFU2.req_off,
                     dut.u_IFU2.req_end,
                     dut.u_IFU2.rsp_off,
                     dut.u_IFU2.rsp_end,
                     dut.u_IFU2.IFU_RAM_ready,
                     dut.u_IFU2.RAM_IFU_valid,
                     dut.u_LSU.u_BSE.u_RAM.req_state,
                     dut.u_LSU.u_BSE.u_RAM.req_busy,
                     dut.u_LSU.u_BSE.u_RAM.rsp_valid_q2);
        end
        if (!rst && elapsed_cycles % 2000 == 0 && elapsed_cycles < 20000) begin
            $display("[PC %0d] q0=%05x q1=%05x | ixu0=%b ixu1=%b accept0=%b bpu_rdy=%b ifu_v=%b",
                     elapsed_cycles, dut.u_BPU2.q_data[0].PC,
                     dut.u_BPU2.q_data[1].PC,
                     dut.u_BPU2.IXU0_valid, dut.u_BPU2.IXU1_valid,
                     dut.u_RAU2.accept0, dut.u_BPU2.BPU_RFU_ready,
                     dut.u_IFU2.IFU_RRU2_valid0);
        end
    end

    // TEMP: issue/stall counters.
    longint unsigned cnt_ixu0, cnt_ixu1, cnt_accept, cnt_ifu;
    always @(posedge clk) begin
        if (!rst) begin
            if (dut.u_BPU2.IXU0_valid) cnt_ixu0++;
            if (dut.u_BPU2.IXU1_valid) cnt_ixu1++;
            if (dut.u_RAU2.accept0) cnt_accept++;
            if (dut.u_IFU2.IFU_RRU2_valid0) cnt_ifu++;
        end
        if (elapsed_cycles == 4000) begin
            $display("[STATS] ixu0=%0d ixu1=%0d accept=%0d ifu=%0d over 4000",
                     cnt_ixu0, cnt_ixu1, cnt_accept, cnt_ifu);
        end
    end

    string bse_mif;
    initial begin
        measure_active = 1'b0;
        test_done      = 1'b0;
        u_bse_mem.clear();
        u_ext_mem.clear();

        if (!$value$plusargs("BSE_MIF=%s", bse_mif)) begin
            $fatal(1, "BSE_MIF required");
        end
        u_bse_mem.load_hex(bse_mif);
        void'($value$plusargs("CYCLES=%d", cycles));

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst            = 1'b0;
        measure_active = 1'b1;

        while (!test_done && elapsed_cycles <= cycles) @(posedge clk);
        if (!test_done) begin
            $fatal(1, "fib did not complete within %0d cycles", cycles);
        end
        @(posedge clk);

        if (u_ext_mem.mem[0] !== 32'd2  || u_ext_mem.mem[1] !== 32'd3 ||
            u_ext_mem.mem[2] !== 32'd5  || u_ext_mem.mem[3] !== 32'd8 ||
            u_ext_mem.mem[4] !== 32'd13 || u_ext_mem.mem[5] !== 32'd21 ||
            u_ext_mem.mem[6] !== 32'd34 || u_ext_mem.mem[7] !== 32'd55) begin
            $display("[FAIL] fib words: %0d %0d %0d %0d %0d %0d %0d %0d",
                     u_ext_mem.mem[0], u_ext_mem.mem[1], u_ext_mem.mem[2],
                     u_ext_mem.mem[3], u_ext_mem.mem[4], u_ext_mem.mem[5],
                     u_ext_mem.mem[6], u_ext_mem.mem[7]);
            $fatal(1, "fib result mismatch");
        end
        $display("[PASS] CPU2 fib completed in %0d cycles", done_cycles);
        $finish;
    end

endmodule
