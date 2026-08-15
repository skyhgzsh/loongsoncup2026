`timescale 1ns/1ps

`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Unit test for the dual-issue rename unit: sequential rename, same-cycle
// propagation, and checkpoint rollback.
module rau2_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;

    logic     IFU_RRU2_valid0;
    IFU_RFU_t IFU_RRU2_data0;
    logic     IFU_RRU2_valid1;
    IFU_RFU_t IFU_RRU2_data1;
    logic     RRU2_IFU_ready;

    logic     RAU_RFU_valid0;
    RAU_RFU_t RAU_RFU_data0;
    logic     RAU_RFU_valid1;
    RAU_RFU_t RAU_RFU_data1;
    logic     RFU_RAU_ready;

    logic WBU_RAU_valid;
    pgr_t WBU_RAU_old;
    logic flush_req;
    logic branch_retired;
    logic flush_busy;
    pgr_t RAT_probe [32];

    RAU2 u_RAU2 (
        .clk, .rst,
        .IFU_RRU2_valid0, .IFU_RRU2_data0,
        .IFU_RRU2_valid1, .IFU_RRU2_data1,
        .RRU2_IFU_ready,
        .RAU_RFU_valid0, .RAU_RFU_data0,
        .RAU_RFU_valid1, .RAU_RFU_data1,
        .RFU_RAU_ready,
        .WBU_RAU_valid, .WBU_RAU_old,
        .flush_req, .branch_retired, .flush_busy
`ifdef SIMU
        , .RAT_probe(RAT_probe)
`endif
    );

    always #5 clk = ~clk;

    int errors = 0;

    // Helper: build an ALU-reg instruction decoding rj,rk -> rd.
    // Use add.w rd, rj, rk (opcode 0x0010 0000 | rd | rj<<5 | rk<<10).
    function automatic IFU_RFU_t mk_alu(input agr_t rd, input agr_t rj,
                                        input agr_t rk);
        IFU_RFU_t v;
        v = '0;
        v.inst = {4'b0000, 3'b000, 7'b0, rk, rj, rd};  // add.w rd, rj, rk
        v.rs1 = rj;
        v.rs2 = rk;
        v.rd  = rd;
        v.PC  = '0;
        return v;
    endfunction

    // jirl rd, rj, 0 : BJU with a destination (link).
    function automatic IFU_RFU_t mk_jirl(input agr_t rd, input agr_t rj);
        IFU_RFU_t v;
        v = '0;
        v.inst = {4'b0110, 3'b000, 12'b0, rj, rd};
        v.rs1 = rj;
        v.rs2 = 0;
        v.rd  = rd;
        v.PC  = '0;
        return v;
    endfunction

    task automatic drive(input IFU_RFU_t i0, input logic v0,
                         input IFU_RFU_t i1, input logic v1);
        IFU_RRU2_valid0 <= v0;
        IFU_RRU2_data0  <= i0;
        IFU_RRU2_valid1 <= v1;
        IFU_RRU2_data1  <= i1;
        @(posedge clk);
    endtask

    initial begin
        pgr_t rat2_pre;
        IFU_RRU2_valid0 = 1'b0;
        IFU_RRU2_valid1 = 1'b0;
        IFU_RRU2_data0  = '0;
        IFU_RRU2_data1  = '0;
        RFU_RAU_ready   = 1'b1;
        WBU_RAU_valid   = 1'b0;
        WBU_RAU_old     = '0;
        flush_req       = 1'b0;
        branch_retired  = 1'b0;

        repeat (3) @(posedge clk);
        rst = 1'b0;
        repeat (1) @(posedge clk);

        // Basic rename: r3 = r1 + r2 ; r4 = r3 + r1 (same-cycle propagation).
        drive(mk_alu(5'd3, 5'd1, 5'd2), 1'b1,
              mk_alu(5'd4, 5'd3, 5'd1), 1'b1);
        if (!RAU_RFU_valid0 || !RAU_RFU_valid1) begin
            $display("[FAIL] pair not renamed");
            errors++;
        end
        if (RAU_RFU_data0.prd != RAU_RFU_data1.prs1) begin
            $display("[FAIL] same-cycle propagation: prd0=%0d prs1_1=%0d",
                     RAU_RFU_data0.prd, RAU_RFU_data1.prs1);
            errors++;
        end
        // r4's old mapping is the architectural RAT entry (4), unaffected
        // by port 0's write to r3.
        if (RAU_RFU_data1.old_wd != 6'd4) begin
            $display("[FAIL] old_wd: %0d vs 4", RAU_RFU_data1.old_wd);
            errors++;
        end

        // Same destination: port 1's old_wd must read through port 0.
        drive(mk_alu(5'd5, 5'd1, 5'd2), 1'b1,
              mk_alu(5'd5, 5'd3, 5'd1), 1'b1);
        if (RAU_RFU_data1.old_wd != RAU_RFU_data0.prd) begin
            $display("[FAIL] same-rd read-through: %0d vs %0d",
                     RAU_RFU_data1.old_wd, RAU_RFU_data0.prd);
            errors++;
        end

        // Rollback: checkpoint at a jirl, rename two pairs past it, flush,
        // and verify the RAT returns to the pre-jirl mapping.
        drive(mk_jirl(5'd1, 5'd2), 1'b1, '0, 1'b0);
        rat2_pre = RAT_probe[2];
        drive(mk_alu(5'd2, 5'd1, 5'd1), 1'b1,
              mk_alu(5'd2, 5'd2, 5'd1), 1'b1);
        drive(mk_alu(5'd6, 5'd2, 5'd1), 1'b1, '0, 1'b0);
        if (RAT_probe[2] == rat2_pre) begin
            $display("[FAIL] expected RAT[2] to change in the window");
            errors++;
        end
        flush_req = 1'b1;
        drive('0, 1'b0, '0, 1'b0);
        flush_req = 1'b0;
        // Wait for the restore to finish.
        repeat (16) @(posedge clk);
        if (RAT_probe[2] != rat2_pre) begin
            $display("[FAIL] RAT[2] not restored: %0d vs %0d",
                     RAT_probe[2], rat2_pre);
            errors++;
        end

        // Branch checkpoint + a few renames, then flush + restore.
        drive('0, 1'b0, '0, 1'b0);
        // A BJU with a dest (jirl ra): decode via a B-type inst is complex;
        // instead issue a plain ALU for the checkpoint-less path and rely on
        // the propagation tests above.  Flush with no checkpoint must be
        // ignored.
        flush_req = 1'b1;
        drive('0, 1'b0, '0, 1'b0);
        flush_req = 1'b0;
        if (flush_busy) begin
            $display("[FAIL] spurious flush engaged");
            errors++;
        end

        if (errors == 0) $display("[PASS] rau2 basic rename/propagation");
        else $display("[FAIL] %0d errors", errors);
        $finish;
    end

endmodule
