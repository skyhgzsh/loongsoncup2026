`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

module lsu_direct_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic rxd = 1'b1;
    logic txd;

    logic     ifu_valid;
    IFU_RAM_t ifu_data;
    logic     ifu_ready;
    logic     ifu_rsp_valid;
    RAM_IFU_t ifu_rsp_data;
    logic     ifu_rsp_ready = 1'b1;

    logic     xiu_valid;
    XIU_LSU_t xiu_data;
    logic     xiu_ready;
    logic     rfu_valid;
    RFU_XIU_t rfu_data;
    logic     rfu_ready;
    logic     alu_wbu_valid;
    WBU_t     alu_wbu_data;
    logic     mul_wbu_valid;
    WBU_t     mul_wbu_data;
    logic     wbu_valid;
    WBU_t     wbu_data;
    logic     wbu_ready = 1'b1;

    logic     lsu_req_valid;
    XIU_LSU_t lsu_req_data;

`ifdef SIMU
    logic    commit_valid_bse;
    Commit_t commit_bse;
    logic    commit_valid_ext;
    Commit_t commit_ext;
    logic    commit_valid_urt;
    Commit_t commit_urt;
    logic    trace_bse_req_valid;
    Commit_t trace_bse_req_commit;
    logic    trace_bse_rsp_valid;
    Commit_t trace_bse_rsp_commit;
    logic    trace_ext_req_valid;
    Commit_t trace_ext_req_commit;
    logic    trace_ext_rsp_valid;
    Commit_t trace_ext_rsp_commit;
    logic    trace_urt_req_valid;
    Commit_t trace_urt_req_commit;
    logic    trace_urt_rsp_valid;
    Commit_t trace_urt_rsp_commit;
`endif

    tri [31:0] base_data;
    tri [31:0] ext_data;
    logic [19:0] base_addr;
    logic [3:0]  base_be_n;
    logic        base_ce_n;
    logic        base_oe_n;
    logic        base_we_n;
    logic [19:0] ext_addr;
    logic [3:0]  ext_be_n;
    logic        ext_ce_n;
    logic        ext_oe_n;
    logic        ext_we_n;

    logic [31:0] base_mem [0:1023];
    logic [31:0] ext_mem  [0:1023];

    LSU dut (
        .clk,
        .rst,
        .IFU_LSU_valid(ifu_valid),
        .IFU_LSU_data (ifu_data),
        .LSU_IFU_ready(ifu_ready),
        .LSU_IFU_valid(ifu_rsp_valid),
        .LSU_IFU_data (ifu_rsp_data),
        .IFU_LSU_ready(ifu_rsp_ready),
        .XIU_LSU_valid(xiu_valid),
        .XIU_LSU_data (xiu_data),
        .LSU_XIU_ready(xiu_ready),
        .RFU_LSU_valid(rfu_valid),
        .RFU_LSU_data (rfu_data),
        .LSU_RFU_ready(rfu_ready),
        .ALU_WBU_valid(alu_wbu_valid),
        .ALU_WBU_data (alu_wbu_data),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .LSU_WBU_valid(wbu_valid),
        .LSU_WBU_data (wbu_data),
        .WBU_LSU_ready(wbu_ready),
        .lsu_req_valid(lsu_req_valid),
        .lsu_req_data (lsu_req_data),
        .base_ram_data(base_data),
        .base_ram_addr(base_addr),
        .base_ram_be_n(base_be_n),
        .base_ram_ce_n(base_ce_n),
        .base_ram_oe_n(base_oe_n),
        .base_ram_we_n(base_we_n),
        .ext_ram_data(ext_data),
        .ext_ram_addr(ext_addr),
        .ext_ram_be_n(ext_be_n),
        .ext_ram_ce_n(ext_ce_n),
        .ext_ram_oe_n(ext_oe_n),
        .ext_ram_we_n(ext_we_n),
        .txd,
        .rxd
`ifdef SIMU
        , .commit_valid_bse  (commit_valid_bse)
        , .commit_bse        (commit_bse)
        , .commit_valid_ext  (commit_valid_ext)
        , .commit_ext        (commit_ext)
        , .commit_valid_urt  (commit_valid_urt)
        , .commit_urt        (commit_urt)
        , .trace_bse_req_valid (trace_bse_req_valid)
        , .trace_bse_req_commit(trace_bse_req_commit)
        , .trace_bse_rsp_valid (trace_bse_rsp_valid)
        , .trace_bse_rsp_commit(trace_bse_rsp_commit)
        , .trace_ext_req_valid (trace_ext_req_valid)
        , .trace_ext_req_commit(trace_ext_req_commit)
        , .trace_ext_rsp_valid (trace_ext_rsp_valid)
        , .trace_ext_rsp_commit(trace_ext_rsp_commit)
        , .trace_urt_req_valid (trace_urt_req_valid)
        , .trace_urt_req_commit(trace_urt_req_commit)
        , .trace_urt_rsp_valid (trace_urt_rsp_valid)
        , .trace_urt_rsp_commit(trace_urt_rsp_commit)
`endif
    );

    assign base_data = (!base_ce_n && !base_oe_n && base_we_n)
                     ? base_mem[base_addr[9:0]] : 32'bz;
    assign ext_data  = (!ext_ce_n && !ext_oe_n && ext_we_n)
                     ? ext_mem[ext_addr[9:0]] : 32'bz;

    always @(posedge clk) begin
        if (!base_ce_n && !base_we_n) begin
            if (!base_be_n[0]) base_mem[base_addr[9:0]][7:0]   <= base_data[7:0];
            if (!base_be_n[1]) base_mem[base_addr[9:0]][15:8]  <= base_data[15:8];
            if (!base_be_n[2]) base_mem[base_addr[9:0]][23:16] <= base_data[23:16];
            if (!base_be_n[3]) base_mem[base_addr[9:0]][31:24] <= base_data[31:24];
        end
        if (!ext_ce_n && !ext_we_n) begin
            if (!ext_be_n[0]) ext_mem[ext_addr[9:0]][7:0]   <= ext_data[7:0];
            if (!ext_be_n[1]) ext_mem[ext_addr[9:0]][15:8]  <= ext_data[15:8];
            if (!ext_be_n[2]) ext_mem[ext_addr[9:0]][23:16] <= ext_data[23:16];
            if (!ext_be_n[3]) ext_mem[ext_addr[9:0]][31:24] <= ext_data[31:24];
        end
    end

    always #5 clk = ~clk;

    task automatic expect_uart_byte(input logic [7:0] expected);
        begin
            // SIMULATION mode in async.v emits one start/data/stop bit per
            // clock.  Sample at negedges so each value is stable after the
            // transmitter's posedge state transition.
            @(negedge clk);
            while (txd !== 1'b0) @(negedge clk);
            for (int i = 0; i < 8; i++) begin
                @(negedge clk);
                if (txd !== expected[i]) begin
                    $fatal(1, "UART TX bit[%0d]=%b expected %b",
                           i, txd, expected[i]);
                end
            end
            @(negedge clk);
            if (txd !== 1'b1) begin
                $fatal(1, "UART TX stop bit=%b", txd);
            end
        end
    endtask

    task automatic issue_data(
        input OpLsu_t op,
        input logic [24:0] addr,
        input data_t data,
        input pgr_t gr,
        output data_t result
    );
        begin
            xiu_data           = '0;
            xiu_data.op        = op;
            xiu_data.be_n      = op[1] ? 4'b0000 : ~(4'b0001 << addr[1:0]);
            xiu_data.addr      = addr;
            xiu_data.data      = data;
            xiu_data.Rs2.prs   = 0;
            xiu_data.Rs2.byp   = BypRdy;
            xiu_data.Rs2.rdata = data;
            xiu_data.prd       = gr;
            xiu_data.old_wd    = 0;
            result             = '0;

            @(negedge clk);
            xiu_valid = 1'b1;
            while (!xiu_ready) @(negedge clk);
            @(negedge clk);
            xiu_valid = 1'b0;
            xiu_data  = '0;

            if (op == LsuLdB || op == LsuLdW) begin
                while (!wbu_valid) @(negedge clk);
                result = wbu_data.wdata;
                if (wbu_data.prd !== gr) begin
                    $fatal(1, "LSU response register=%0d expected=%0d", wbu_data.prd, gr);
                end
                @(negedge clk);
            end
        end
    endtask

    data_t result;
    localparam logic [24:0] BASE0 = BASE_RAM_START[24:0];
    localparam logic [24:0] EXT0  = EXT_RAM_START[24:0];
    localparam logic [24:0] UART0 = UART_BASE_ADDR[24:0];

    initial begin
        ifu_valid = 1'b0;
        ifu_data  = '0;
        xiu_valid = 1'b0;
        xiu_data  = '0;
        rfu_valid = 1'b0;
        rfu_data  = '0;
        alu_wbu_valid = 1'b0;
        alu_wbu_data  = '0;
        mul_wbu_valid = 1'b0;
        mul_wbu_data  = '0;
        for (int i = 0; i < 1024; i++) begin
            base_mem[i] = '0;
            ext_mem[i]  = '0;
        end
        base_mem[3] = 32'h80ff_a512;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        issue_data(LsuLdB, BASE0 + 25'd14, '0, 5'd3, result);
        if (result !== 32'hffff_ffff) begin
            $fatal(1, "BaseRAM signed byte load=%08x", result);
        end

        issue_data(LsuStB, BASE0 + 25'd14, 32'h0000_007e, '0, result);
        issue_data(LsuLdW, BASE0 + 25'd12, '0, 5'd4, result);
        if (result !== 32'h807e_a512) begin
            $fatal(1, "BaseRAM byte store result=%08x", result);
        end

        issue_data(LsuStW, EXT0 + 25'd16, 32'h1234_5678, '0, result);
        issue_data(LsuLdW, EXT0 + 25'd16, '0, 5'd5, result);
        if (result !== 32'h1234_5678) begin
            $fatal(1, "ExtRAM word readback=%08x", result);
        end

        issue_data(LsuLdB, UART0 + 25'd5, '0, 5'd6, result);
        if (result[5] !== 1'b1 || result[0] !== 1'b0) begin
            $fatal(1, "UART initial status=%08x", result);
        end

        issue_data(LsuStB, UART0 + 25'd3, 32'h0000_0001, '0, result);
        issue_data(LsuLdB, UART0 + 25'd5, '0, 5'd7, result);
        if (result[5] !== 1'b1) begin
            $fatal(1, "UART LCR write changed TX_READY: %08x", result);
        end

        // Exercise the supervisor's setup writes.  +1/+2/+4 are accepted and
        // intentionally ignored by the fixed-baud implementation.
        issue_data(LsuStB, UART0 + 25'd2, 32'h0000_0007, '0, result);
        issue_data(LsuStB, UART0 + 25'd3, 32'h0000_0080, '0, result);
        issue_data(LsuStB, UART0 + 25'd1, '0, '0, result);
        issue_data(LsuStB, UART0, 32'h0000_000e, '0, result);
        issue_data(LsuStB, UART0 + 25'd3, 32'h0000_0003, '0, result);
        issue_data(LsuStB, UART0 + 25'd4, '0, '0, result);
        issue_data(LsuStB, UART0, 32'h0000_00a5, '0, result);
        expect_uart_byte(8'ha5);

        repeat (15) @(negedge clk);
        issue_data(LsuLdB, UART0 + 25'd5, '0, 5'd8, result);
        if (result[5] !== 1'b1) begin
            $fatal(1, "UART TX did not return ready: %08x", result);
        end

        $display("[SIM] LSU BaseRAM/ExtRAM/UART test passed");
        $finish;
    end
endmodule
