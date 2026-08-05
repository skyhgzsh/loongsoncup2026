`timescale 1ns/1ps

`include "CFG.svh"

import CFG::*;

// Unit test for the RBQ registered-output queue used on the ISU->LSU request
// stream.  It covers fill/empty backpressure, strict ordering, the
// same-cycle push+pop corner cases (including the count==1 preload bug), and
// a randomized soak against a shadow queue.
module rbq_tb;
    localparam int DEPTH = 3;
    localparam int unsigned W = 32;

    typedef struct packed {
        logic [W-1:0] data;
        Commit_t      Commit;
    } rbq_item_t;

    logic            clk = 1'b0;
    logic            rst = 1'b1;
    logic            in_valid;
    logic            in_ready;
    rbq_item_t       in_data;
    logic            out_valid;
    logic            out_ready;
    rbq_item_t       out_data;
    logic            trace_valid [0:DEPTH-1];
    Commit_t         trace_commit [0:DEPTH-1];

    RBQ #(.T(rbq_item_t), .DEPTH(DEPTH)) dut (
        .clk, .rst,
        .in_valid, .in_data, .in_ready,
        .out_valid, .out_data, .out_ready,
        .trace_valid, .trace_commit
    );

    always #5 clk = ~clk;

    // Shadow queue: mirrors every accepted push/pop and validates order and
    // the registered output against the queue head.
    rbq_item_t ref_q[$];
    int unsigned  pushed;
    int unsigned  popped;

    always @(posedge clk) begin
        if (rst) begin
            ref_q.delete();
            pushed <= '0;
            popped <= '0;
        end
        else begin
            // Check pre-edge consistency before the shadow queue is updated.
            if (out_valid !== (ref_q.size() != 0)) begin
                $fatal(1, "out_valid mismatch at t=%0t: dut=%b shadow_size=%0d",
                       $time, out_valid, ref_q.size());
            end
            if ($countones({trace_valid[2], trace_valid[1], trace_valid[0]})
                !== dut.count) begin
                $fatal(1, "trace_valid count=%0d != dut.count=%0d at t=%0t",
                       $countones({trace_valid[2], trace_valid[1], trace_valid[0]}),
                       dut.count, $time);
            end

            if (in_valid && in_ready) begin
                ref_q.push_back(in_data);
                pushed <= pushed + 1;
            end
            if (out_valid && out_ready) begin
                if (ref_q.size() == 0) begin
                    $fatal(1, "pop on empty shadow queue");
                end
                if (ref_q.pop_front() !== out_data) begin
                    $fatal(1, "out_data mismatch: got %08x, expected %08x (pushed=%0d popped=%0d)",
                           out_data, ref_q[0], pushed, popped);
                end
                popped <= popped + 1;
            end
        end
    end

    task automatic drive(input logic v, input rbq_item_t d, input logic r);
        begin
            @(negedge clk);
            in_valid  = v;
            in_data   = d;
            out_ready = r;
        end
    endtask

    task automatic expect_pop(input rbq_item_t expected);
        begin
            @(negedge clk);
            if (!out_valid || out_data !== expected) begin
                $fatal(1, "expected pop %08x, got valid=%b data=%08x",
                       expected, out_valid, out_data);
            end
            out_ready = 1'b1;
        end
    endtask

    int unsigned cycle_count;
    always @(posedge clk) begin
        if (!rst) cycle_count <= cycle_count + 1;
    end

    initial begin
        int unsigned i;

        in_valid  = 1'b0;
        in_data   = '0;
        out_ready = 1'b0;

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        //--- Fill to full with out_ready=0 --------------------------------
        for (i = 0; i < DEPTH; i = i + 1) begin
            drive(1'b1, '{data: 32'(i), Commit: '0}, 1'b0);
            @(posedge clk);
            #1;
            if (pushed != i + 1) begin
                $fatal(1, "push %0d was not accepted", i);
            end
        end
        drive(1'b0, '0, 1'b0);
        @(posedge clk);
        #1;
        if (in_ready) begin
            $fatal(1, "queue should be full but in_ready=1");
        end
        if (!out_valid || out_data.data !== 32'd0) begin
            $fatal(1, "head after fill: valid=%b data=%08x", out_valid, out_data);
        end
        $display("[RBQ] fill/full backpressure OK");

        //--- Drain in order ------------------------------------------------
        for (i = 0; i < DEPTH; i = i + 1) begin
            expect_pop('{data: 32'(i), Commit: '0});
        end
        @(posedge clk);
        #1;
        if (out_valid) begin
            $fatal(1, "queue should be empty after drain");
        end
        $display("[RBQ] ordered drain OK");

        //--- Same-cycle push+pop from count==1 (regression) ---------------
        drive(1'b1, '{data: 32'h1111_1111, Commit: '0}, 1'b0);
        @(posedge clk);                       // push A, count 0->1
        #1;
        drive(1'b1, '{data: 32'h2222_2222, Commit: '0}, 1'b1);
        @(posedge clk);                       // pop A + push B same edge
        #1;
        if (!out_valid || out_data.data !== 32'h2222_2222) begin
            $fatal(1, "count==1 push+pop: valid=%b data=%08x", out_valid, out_data);
        end
        drive(1'b0, '0, 1'b1);
        @(posedge clk);                       // pop B
        #1;
        if (out_valid) begin
            $fatal(1, "queue should be empty after count==1 sequence");
        end
        $display("[RBQ] count==1 push+pop OK");

        //--- Randomized soak ----------------------------------------------
        for (i = 0; i < 2000; i = i + 1) begin
            drive($urandom_range(0, 9) < 7,
                  '{data: $urandom, Commit: '0},
                  $urandom_range(0, 9) < 7);
            @(posedge clk);
        end

        //--- Drain remainder -----------------------------------------------
        drive(1'b0, '0, 1'b1);
        while (out_valid) begin
            @(posedge clk);
        end
        @(posedge clk);
        if (pushed !== popped) begin
            $fatal(1, "mismatch pushed=%0d popped=%0d", pushed, popped);
        end

        $display("[RBQ] randomized soak OK: %0d pushes, %0d pops in %0d cycles",
                 pushed, popped, cycle_count);
        $display("[RBQ] ALL TESTS PASSED");
        $finish;
    end

endmodule
