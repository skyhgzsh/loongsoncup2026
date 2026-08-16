`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue unit: a two-slot in-order issue queue.
//
// q[0] is the older instruction and may issue to port 0 (ALU0/BJU/LSU).
// q[1] is the younger and may issue to port 1 (ALU1/MUL) in the same
// cycle, provided it is ready and is neither a branch nor a memory
// operation.  A source produced by q[0]'s same-cycle result is simply not
// resolved yet (no writeback carries that physical register), so the
// readiness check alone keeps slot 1 from consuming it.
//
// Bypass: each parked operand re-resolves its Byp* tag against the live
// writeback broadcasts every cycle, exactly like the single-issue BPU
// stage; BypAlu matches either ALU port by physical register.  Port 0's
// ALU and port 1's ALU share the same WBU0/WBU1 wires.
module BPU2 (
    input logic clk,
    input logic rst,

    input  logic     RFU_BPU_valid0,
    input  RFU_XIU_t RFU_BPU_data0,
    input  logic     RFU_BPU_valid1,
    input  RFU_XIU_t RFU_BPU_data1,
    output logic     BPU_RFU_ready,
    output logic     BPU_RFU_ready1,
    output logic     q0_branch,

    output logic     IXU0_valid,
    output RFU_XIU_t IXU0_data,
    input  logic     IXU0_ready,

    output logic     IXU1_valid,
    output RFU_XIU_t IXU1_data,
    input  logic     IXU1_ready,

    input  logic WBU0_valid,
    input  WBU_t WBU0_data,
    input  logic WBU1_valid,
    input  WBU_t WBU1_data,
    input  logic MUL_WBU_valid,
    input  WBU_t MUL_WBU_data,
    input  logic LSU_WBU_valid,
    input  WBU_t LSU_WBU_data,

    input  logic flush
);

    logic     q_valid [2];
    RFU_XIU_t q_data  [2];

    function automatic Rsrc_t resolve_src(input Rsrc_t s);
        resolve_src = s;
        if (s.byp != BypRdy) begin
            if (WBU0_valid && WBU0_data.prd == s.prs) begin
                resolve_src.rdata = WBU0_data.wdata;
                resolve_src.byp   = BypRdy;
            end
            else if (WBU1_valid && WBU1_data.prd == s.prs) begin
                resolve_src.rdata = WBU1_data.wdata;
                resolve_src.byp   = BypRdy;
            end
            else if (MUL_WBU_valid && MUL_WBU_data.prd == s.prs) begin
                resolve_src.rdata = MUL_WBU_data.wdata;
                resolve_src.byp   = BypRdy;
            end
            else if (LSU_WBU_valid && LSU_WBU_data.prd == s.prs) begin
                resolve_src.rdata = LSU_WBU_data.wdata;
                resolve_src.byp   = BypRdy;
            end
        end
    endfunction

    RFU_XIU_t cap0, cap1;
    logic     cap0_ready, cap1_ready;
    logic     cap0_fu_ok, cap1_fu_ok;

    always_comb begin
        cap0 = q_data[0];
        cap0.Rs1 = resolve_src(q_data[0].Rs1);
        cap0.Rs2 = resolve_src(q_data[0].Rs2);
        cap1 = q_data[1];
        cap1.Rs1 = resolve_src(q_data[1].Rs1);
        cap1.Rs2 = resolve_src(q_data[1].Rs2);

        // A store needs only its address operand here: LSU latches the
        // request and resolves the pending store data through its own
        // writeback bypass, exactly like the single-issue fast path.
        cap0_ready = q_valid[0] && cap0.Rs1.byp == BypRdy &&
                     (q_data[0].Fu == FuLsu || cap0.Rs2.byp == BypRdy);
        cap1_ready = q_valid[1] &&
                     cap1.Rs1.byp == BypRdy && cap1.Rs2.byp == BypRdy;

        cap0_fu_ok = IXU0_ready;
        cap1_fu_ok = IXU1_ready;

        IXU0_valid = cap0_ready && cap0_fu_ok && !flush;
        IXU0_data  = cap0;
        // Port 1 issues only ALU or MUL work.
        IXU1_valid = cap1_ready && cap1_fu_ok &&
                     (q_data[1].Fu == FuAlu || q_data[1].Fu == FuMul) &&
                     !(q_valid[0] && q_data[0].Fu == FuBju) && !flush;
        IXU1_data  = cap1;

        // A younger instruction issued through port 1 frees that slot on
        // this edge, so accept one replacement without changing the older
        // slot or branch-refill rules.
        BPU_RFU_ready  = !flush &&
                         (!q_valid[0] || !q_valid[1] || IXU1_valid);
        BPU_RFU_ready1 = !flush && !q_valid[0];
        q0_branch      = q_valid[0] && q_data[0].Fu == FuBju;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            q_valid[0] <= 1'b0;
            q_valid[1] <= 1'b0;
        end
        else begin
            // Re-store the re-resolved operands every cycle so a source
            // that becomes ready through the writeback broadcast stays
            // resolved after its producer's broadcast moves on.
            q_data[0].Rs1 <= cap0.Rs1;
            q_data[0].Rs2 <= cap0.Rs2;
            q_data[1].Rs1 <= cap1.Rs1;
            q_data[1].Rs2 <= cap1.Rs2;

            // Drain in program order, then refill the freed slots from the
            // rename stream (port 0 enters the oldest free slot).
            if (IXU0_valid && IXU1_valid) begin
                q_valid[0] <= RFU_BPU_valid0;
                q_data[0]  <= RFU_BPU_data0;
                q_valid[1] <= RFU_BPU_valid1;
                q_data[1]  <= RFU_BPU_data1;
            end
            else if (IXU0_valid) begin
                if (q_valid[1]) begin
                    q_valid[0] <= 1'b1;
                    q_data[0]  <= cap1;
                    q_valid[1] <= RFU_BPU_valid0;
                    q_data[1]  <= RFU_BPU_data0;
                end
                else begin
                    q_valid[0] <= RFU_BPU_valid0;
                    q_data[0]  <= RFU_BPU_data0;
                    q_valid[1] <= RFU_BPU_valid1;
                    q_data[1]  <= RFU_BPU_data1;
                end
            end
            else if (IXU1_valid) begin
                q_valid[1] <= RFU_BPU_valid0;
                q_data[1]  <= RFU_BPU_data0;
            end
            else if (!q_valid[0]) begin
                q_valid[0] <= RFU_BPU_valid0;
                q_data[0]  <= RFU_BPU_data0;
                q_valid[1] <= RFU_BPU_valid1;
                q_data[1]  <= RFU_BPU_data1;
            end
            else if (!q_valid[1]) begin
                q_valid[1] <= RFU_BPU_valid0;
                q_data[1]  <= RFU_BPU_data0;
            end
        end
        if (!rst) begin
            if (flush) begin
                q_valid[0] <= 1'b0;
                q_valid[1] <= 1'b0;
            end
        end
    end

endmodule
