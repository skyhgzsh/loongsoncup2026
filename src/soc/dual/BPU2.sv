`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue unit with a four-slot selective issue queue.
//
// q[0] is the older instruction and may issue to port 0 (ALU0/BJU/LSU).
// Port 1 selects the oldest ready ALU/MUL from the younger slots.  Loads,
// stores and branches remain ordered at q[0], and no instruction after a
// queued branch may issue.  Physical-register readiness prevents a selected
// instruction from bypassing an unresolved producer.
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

    logic     q_valid [4];
    RFU_XIU_t q_data  [4];
    logic     q_nvalid[4];
    RFU_XIU_t q_ndata [4];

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

    RFU_XIU_t cap[4];
    logic     cap0_ready;
    logic     select1_valid;
    logic [1:0] select1_idx;
    logic     scan_blocked;
    logic [2:0] occupancy;
    integer fill_idx;

    always_comb begin
        for (int i = 0; i < 4; i++) begin
            cap[i] = q_data[i];
            cap[i].Rs1 = resolve_src(q_data[i].Rs1);
            cap[i].Rs2 = resolve_src(q_data[i].Rs2);
        end

        // A store needs only its address operand here: LSU latches the
        // request and resolves the pending store data through its own
        // writeback bypass, exactly like the single-issue fast path.
        cap0_ready = q_valid[0] && cap[0].Rs1.byp == BypRdy &&
                     (q_data[0].Fu == FuLsu || cap[0].Rs2.byp == BypRdy);

        select1_valid = 1'b0;
        select1_idx   = '0;
        scan_blocked  = q_valid[0] && q_data[0].Fu == FuBju;
        for (int i = 1; i < 4; i++) begin
            if (q_valid[i] && q_data[i].Fu == FuBju) begin
                scan_blocked = 1'b1;
            end
            else if (!scan_blocked && !select1_valid && q_valid[i] &&
                     (q_data[i].Fu == FuAlu || q_data[i].Fu == FuMul) &&
                     cap[i].Rs1.byp == BypRdy &&
                     cap[i].Rs2.byp == BypRdy) begin
                select1_valid = 1'b1;
                select1_idx   = i[1:0];
            end
        end

        IXU0_valid = cap0_ready && IXU0_ready && !flush;
        IXU0_data  = cap[0];
        IXU1_valid = select1_valid && IXU1_ready && !flush;
        IXU1_data  = cap[select1_idx];

        occupancy = {2'b0, q_valid[0]} + {2'b0, q_valid[1]} +
                    {2'b0, q_valid[2]} + {2'b0, q_valid[3]};
        BPU_RFU_ready  = !flush && occupancy < 4 &&
                         !(|{q_valid[0] && q_data[0].Fu == FuBju,
                             q_valid[1] && q_data[1].Fu == FuBju,
                             q_valid[2] && q_data[2].Fu == FuBju,
                             q_valid[3] && q_data[3].Fu == FuBju});
        BPU_RFU_ready1 = BPU_RFU_ready && occupancy < 3;
        q0_branch      = q_valid[0] && q_data[0].Fu == FuBju;
    end

    always_comb begin : queue_nxt_comb
        for (int i = 0; i < 4; i++) begin
            q_nvalid[i] = 1'b0;
            q_ndata[i]  = '0;
        end

        fill_idx = 0;
        for (int i = 0; i < 4; i++) begin
            if (q_valid[i] && !(IXU0_valid && i == 0) &&
                !(IXU1_valid && i == select1_idx)) begin
                q_nvalid[fill_idx] = 1'b1;
                q_ndata[fill_idx]  = cap[i];
                fill_idx = fill_idx + 1;
            end
        end

        if (RFU_BPU_valid0 && fill_idx < 4) begin
            q_nvalid[fill_idx] = 1'b1;
            q_ndata[fill_idx]  = RFU_BPU_data0;
            fill_idx = fill_idx + 1;
        end
        if (RFU_BPU_valid1 && fill_idx < 4) begin
            q_nvalid[fill_idx] = 1'b1;
            q_ndata[fill_idx]  = RFU_BPU_data1;
        end
    end

    always_ff @(posedge clk) begin
        if (rst || flush) begin
            for (int i = 0; i < 4; i++) begin
                q_valid[i] <= 1'b0;
            end
        end
        else begin
            for (int i = 0; i < 4; i++) begin
                q_valid[i] <= q_nvalid[i];
                q_data[i]  <= q_ndata[i];
            end
        end
    end

endmodule
