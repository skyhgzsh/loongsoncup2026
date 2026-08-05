`include "CFG.svh"

import CFG::*;

// Generic valid/ready RBQ with a registered output.  out_data is a register
// preloaded from the queue head, so no combinational index MUX sits on the
// output path.  push and pop may happen in the same cycle; the queue is
// strictly ordered (no flush port), which is the contract required by the
// ISU-to-LSU request stream.
module RBQ #(
    parameter type T     = logic,
    parameter int  DEPTH = 4
) (
    input logic clk,
    input logic rst,

    input  logic in_valid,
    input  T     in_data,
    output logic in_ready,

`ifdef SIMU
    output logic trace_valid [DEPTH-1:0],
    output Commit_t trace_commit [DEPTH-1:0],
`endif

    output logic out_valid,
    output T     out_data,
    input  logic out_ready
);

    localparam int PTR_W = $clog2(DEPTH);
    typedef logic [PTR_W-1:0] ptr_t;
    localparam int COUNT_W = $clog2(DEPTH + 1);
    typedef logic [COUNT_W-1:0] count_t;

    T       data  [DEPTH-1:0];
    ptr_t   head;
    ptr_t   tail;
    count_t count;

    // Registered output holding the current queue head.
    T out_q;

    logic push;
    logic pop;
    ptr_t next_head;

    assign push      = in_valid && in_ready;
    assign pop       = out_valid && out_ready;
    assign in_ready  = count != count_t'(DEPTH);
    assign out_valid = count != 0;
    assign out_data  = out_q;
    // Explicit wrap so DEPTH does not have to be a power of two.
    assign next_head = (head == ptr_t'(DEPTH - 1)) ? '0 : head + 1'b1;

`ifdef SIMU
    // Per-slot occupancy for the Konata trace: every queue slot appears as
    // a commit, while Konata displays the whole queue under one QSL stage.
    logic slot_valid [DEPTH-1:0];

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < DEPTH; i = i + 1) begin
                slot_valid[i] <= 1'b0;
            end
        end
        else begin
            if (push) slot_valid[tail] <= 1'b1;
            if (pop)  slot_valid[head] <= 1'b0;
        end
    end

    always_comb begin
        for (int i = 0; i < DEPTH; i = i + 1) begin
            trace_valid[i] = slot_valid[i];
            trace_commit[i] = data[i].Commit;
        end
    end
`endif

    always_ff @(posedge clk) begin
        if (rst) begin
            head  <= '0;
            tail  <= '0;
            count <= '0;
            out_q <= '0;
        end
        else begin
            if (push) begin
                data[tail] <= in_data;
                tail       <= (tail == ptr_t'(DEPTH - 1)) ? '0 : tail + 1'b1;
                // First item goes straight into the registered output.
                if (count == 0) begin
                    out_q <= in_data;
                end
            end

            if (pop) begin
                head <= next_head;
                if (count > 1) begin
                    // Preload the next head so the output register updates on
                    // the pop edge instead of through a combinational index.
                    out_q <= data[next_head];
                end
                else if (push) begin
                    // count==1 and the pop is immediately followed by a push:
                    // the pushed item becomes the new head, but it is written
                    // to data[tail] on this same edge, so take it from the
                    // input directly instead of reading the stale slot.
                    out_q <= in_data;
                end
            end

            if (push && !pop) begin
                count <= count + 1'b1;
            end
            else if (pop && !push) begin
                count <= count - 1'b1;
            end
        end
    end

endmodule
