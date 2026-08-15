`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Write-through, no-write-allocate cache on the LSU -> ExtRAM stream.
//
// Data and tag/valid are block RAMs; the lookup is a synchronous one-cycle
// read that runs continuously on the address held by the LSU slot.
//
// Every load is forwarded to the SRAM controller without waiting for the tag
// (so the tag never sits on the SRAM request path).  One cycle later the
// lookup decides:
//   * miss: the SRAM response is the load's result;
//   * hit: the load is answered from the cache, the SRAM request is retracted
//     while it is still in the controller's hold buffer, and a response that
//     could not be retracted is suppressed.
// A load that waited a cycle before acceptance already knows its hit result
// and is retracted in the same cycle it is forwarded.
//
// Stores always write through.  A waited store updates (word) or invalidates
// (byte) the cached line; a fresh store blindly invalidates its index.
module EXT_CACHE (
    input logic clk,
    input logic rst,

    input  logic     LSU_CACHE_valid,
    input  XIU_LSU_t LSU_CACHE_data,
    output logic     CACHE_LSU_ready,

    output logic     CACHE_LSU_valid,
    output WBU_t     CACHE_LSU_data,
    input  logic     LSU_CACHE_ready,

    // Split presentation of the two response sources so the LSU's writeback
    // merge mux does not have to compose the cache's own 2:1 select first:
    // CACHE_MEM carries the SRAM response, CACHE_LSU carries the hit FIFO
    // head.  The two are mutually exclusive (SRAM wins when both exist).
    output logic     CACHE_MEM_valid,
    output WBU_t     CACHE_MEM_data,

    output logic     CACHE_RAM_valid,
    output XIU_LSU_t CACHE_RAM_data,
    input  logic     RAM_CACHE_ready,

    input  logic     RAM_CACHE_valid,
    input  WBU_t     RAM_CACHE_data,
    input  logic     RAM_CACHE_canceled,
    output logic     CACHE_RAM_ready,

    output logic     CACHE_RAM_cancel,
    output waddr_t   CACHE_RAM_cancel_addr,
    output logic     CACHE_RAM_cancel_same,

    // One-cycle-delayed cancel copy used only by the SRAM controller's
    // early-abort path.  A hit that is still queued in the controller's
    // hold buffer can start its SRAM read one cycle before its cancel
    // arrives; the delayed copy still matches the request one cycle later,
    // so the controller can cut that read short without putting the wide
    // address compare on the dispatch/be_n gating path.
    output logic     CACHE_RAM_cancel2,
    output waddr_t   CACHE_RAM_cancel2_addr
);

    // 16 KiB, word-granularity, direct-mapped, skewed address map:
    //   index = {addr[16], addr[12:2]}, tag = {addr[24:17], addr[15:13]}.
    // Index and tag are a permutation of addr[24:2], so no two words alias.
    // addr[16] isolates the B array (ExtRAM byte 0x10000..0x1ffff), keeping
    // the active B row resident across all 96 j iterations while A/C/C_exp
    // cycle through the other index half.
    localparam int CACHE_WORDS = 4096;
    localparam int INDEX_W = $clog2(CACHE_WORDS);
    localparam int TAG_W = 11;

    typedef logic [INDEX_W-1:0] index_t;
    typedef logic [TAG_W-1:0]   tag_t;
    typedef logic [TAG_W:0]     tline_t;  // {valid, tag}

    (* ram_style = "block" *) data_t  dmem [0:CACHE_WORDS-1];
    (* ram_style = "block" *) tline_t tmem [0:CACHE_WORDS-1];

`ifdef SIMU
    initial begin
        for (int i = 0; i < CACHE_WORDS; i++) begin
            dmem[i] = '0;
            tmem[i] = '0;
        end
    end
`endif

    logic   is_ldw;
    logic   is_ldb;
    logic   is_stw;
    logic   is_stb;
    index_t rd_index;
    tag_t   rd_tag;

    index_t lookup_index;
    logic   lookup_valid;
    logic   shake_q;
    tline_t tag_q;
    data_t  dmem_rd;

    logic waited;
    logic line_hit;
    logic waited_hit;
    logic shake;
    logic store_shake;

    // Fresh word load forwarded speculatively; the one-cycle-later lookup
    // decides whether its SRAM request must be retracted/suppressed.
    logic   fresh_q_valid;
    waddr_t fresh_q_addr;
    index_t fresh_q_index;
    tag_t   fresh_q_tag;
    logic [1:0] fresh_q_push_idx;
    WBU_t   fresh_q_w;
    logic   fresh_hit;

    // One-cycle-delayed store marker: cancels refills aliased by a younger
    // store using register-to-register compares instead of a combinational
    // scan of the whole pending FIFO.
    logic   store_pend_valid;
    index_t store_pend_index;

    // Hit response FIFO: at most one hit completes per cycle; the capacity
    // gate below keeps the four slots from ever overflowing.
    logic  h_valid [0:3];
    WBU_t  h_w [0:3];
    logic  [1:0] h_push_idx;
    logic  hit_push_valid;
    WBU_t  hit_push_w;
    logic  hit_pop;
    logic  hit_push_valid_q;
    WBU_t  hit_push_w_q;

    // One entry per forwarded load, in SRAM response order.  `alloc` marks
    // word-load refills; `suppress` marks responses that must be dropped
    // (retracted or not).
    typedef struct packed {
        logic   valid;
        logic   alloc;
        logic   suppress;
        index_t index;
        tag_t   tag;
    } pend_t;

    pend_t pend [0:3];
    pend_t pend_nxt [0:3];
    // Next-cycle capacity qualifiers.  h_nxt is the hit FIFO state after the
    // current pop/push events; h_ok_q/p_ok_q are registered from it so the
    // ready path out of the cache starts at local registers instead of the
    // raw FIFO valid bits.
    logic [3:0] h_nxt;
    logic       h_ok_q;
    logic       p_ok_q;

    logic [1:0] push_slot;

    logic push_now;
    logic ram_shake;
    logic drop_q;
    logic ram_present;
    logic alloc_pop;

    logic   dmem_we;
    index_t dmem_waddr;
    data_t  dmem_wdata;
    logic   tmem_we;
    index_t tmem_waddr;
    tline_t tmem_wdata;

    // The cancel request is registered once before leaving the cache, so the
    // tag compare -> cancel-register path stays local to the cache while the
    // address compare -> hold_drop path in the RAM controller becomes a
    // register-to-register path with plenty of slack.
    logic   cancel_comb;
    waddr_t cancel_addr_comb;
    logic   cancel_q;
    waddr_t cancel_addr_q;
    logic   cancel2_q;
    waddr_t cancel2_addr_q;

    always_comb begin : dec_comb
        rd_index = {LSU_CACHE_data.addr[16], LSU_CACHE_data.addr[12:2]};
        rd_tag   = {LSU_CACHE_data.addr[ADDR_H:17], LSU_CACHE_data.addr[15:13]};

        is_ldw = LSU_CACHE_data.op == LsuLdW;
        is_ldb = LSU_CACHE_data.op == LsuLdB;
        is_stw = LSU_CACHE_data.op == LsuStW;
        is_stb = LSU_CACHE_data.op == LsuStB;

        waited   = lookup_valid && !shake_q;
        line_hit = tag_q[TAG_W] && (tag_q[TAG_W-1:0] == rd_tag);

        drop_q = pend[0].valid && (pend[0].suppress || RAM_CACHE_canceled);
        ram_present = RAM_CACHE_valid && !drop_q;
        hit_pop = h_valid[0] && !ram_present && LSU_CACHE_ready;

        // Backpressure like the original LSU: stop accepting while a RAM
        // response is blocked by the downstream, or while the hit FIFO has
        // no guaranteed slot for the next hit.
        // Reserve space for both an in-flight registered hit push and the
        // push that a newly accepted request may generate.  The outstanding
        // load count (pend) also bounds RAM's 4-entry response FIFO: keeping
        // it at most three means at most three responses can be pending, so
        // the ready path never needs RAM's cross-module response state.
        // RAM_CACHE_ready already carries the reset gate from the SRAM
        // controller, so no separate !rst term is needed here.
        CACHE_LSU_ready = RAM_CACHE_ready && h_ok_q && p_ok_q;
        shake = LSU_CACHE_valid && CACHE_LSU_ready;

        waited_hit  = shake && is_ldw && waited && line_hit;
        store_shake = shake && (is_stw || is_stb);

        // Tag-free SRAM request path: every request forwards immediately.
        // Present the request to RAM without the RAM-ready round trip: the
        // SRAM controller gates its own capture with hold_full/direct, so
        // hold1_valid no longer has to travel cache->RAM inside the
        // req_be_n enable path.  The local capacity qualifiers still stop
        // presentation before the pend/hit bookkeeping can desynchronize.
        CACHE_RAM_valid = LSU_CACHE_valid && h_ok_q && p_ok_q;
        CACHE_RAM_data  = LSU_CACHE_data;

        ram_shake = RAM_CACHE_valid && CACHE_RAM_ready;

        CACHE_MEM_valid = ram_present;
        CACHE_MEM_data  = RAM_CACHE_data;
        CACHE_LSU_valid = h_valid[0] && !ram_present;
        CACHE_LSU_data  = h_w[0];

        push_now = shake && (is_ldb || is_ldw);
        fresh_hit = fresh_q_valid && tag_q[TAG_W] &&
                    (tag_q[TAG_W-1:0] == fresh_q_tag);

        // Retract the speculative SRAM read of a hit: same cycle for a
        // waited load, one cycle later for a fresh load.
        cancel_comb = fresh_hit;
        cancel_addr_comb = fresh_q_addr;

        alloc_pop = ram_shake && pend[0].valid && pend[0].alloc &&
                    !(pend[0].suppress || RAM_CACHE_canceled) &&
                    !store_shake &&
                    !(store_pend_valid && pend[0].index == store_pend_index);

        dmem_we = alloc_pop;
        dmem_waddr = pend[0].index;
        dmem_wdata = RAM_CACHE_data.wdata;

        tmem_we = store_shake || alloc_pop;
        tmem_waddr = store_shake ? rd_index : pend[0].index;
        tmem_wdata = store_shake ? '0 : {1'b1, pend[0].tag};

        hit_push_valid = waited_hit || fresh_hit;
        hit_push_w = '0;
        hit_push_w.wdata = dmem_rd;
        if (fresh_hit) begin
            hit_push_w.prd    = fresh_q_w.prd;
            hit_push_w.old_wd = fresh_q_w.old_wd;
`ifdef SIMU
            hit_push_w.Commit      = fresh_q_w.Commit;
            hit_push_w.Commit.data = dmem_rd;
`endif
        end
        else begin
            hit_push_w.prd    = LSU_CACHE_data.prd;
            hit_push_w.old_wd = LSU_CACHE_data.old_wd;
`ifdef SIMU
            hit_push_w.Commit      = LSU_CACHE_data.Commit;
            hit_push_w.Commit.data = dmem_rd;
`endif
        end
    end

    always_ff @(posedge clk) begin : cancel_ff
        if (rst) begin
            cancel_q <= 1'b0;
            cancel2_q <= 1'b0;
        end
        else begin
            cancel_q      <= cancel_comb;
            cancel_addr_q <= cancel_addr_comb;
            cancel2_q     <= cancel_q;
            cancel2_addr_q <= cancel_addr_q;
        end
    end

    assign CACHE_RAM_cancel      = cancel_q;
    assign CACHE_RAM_cancel_addr = cancel_addr_q;
    assign CACHE_RAM_cancel_same = waited_hit;
    assign CACHE_RAM_cancel2      = cancel2_q;
    assign CACHE_RAM_cancel2_addr = cancel2_addr_q;

    always_comb begin : hit_push_idx_comb
        if (!h_valid[0]) begin
            h_push_idx = 2'd0;
        end
        else if (!h_valid[1]) begin
            h_push_idx = hit_pop ? 2'd0 : 2'd1;
        end
        else if (!h_valid[2]) begin
            h_push_idx = hit_pop ? 2'd1 : 2'd2;
        end
        else begin
            h_push_idx = hit_pop ? 2'd2 : 2'd3;
        end
    end

    always_comb begin : ready_nxt_comb
        for (int i = 0; i < 4; i++) begin
            h_nxt[i] = h_valid[i];
        end

        if (hit_pop) begin
            h_nxt[0] = h_valid[1];
            h_nxt[1] = h_valid[2];
            h_nxt[2] = h_valid[3];
            h_nxt[3] = 1'b0;
        end

        if (hit_push_valid_q) begin
            h_nxt[h_push_idx] = 1'b1;
        end
    end

    always_ff @(posedge clk) begin : ready_ff
        if (rst) begin
            h_ok_q <= 1'b1;
            p_ok_q <= 1'b1;
        end
        else begin
            h_ok_q <= !(h_nxt[1] && h_nxt[2]);
            p_ok_q <= !(pend_nxt[2].valid && pend_nxt[3].valid);
        end
    end

    always_comb begin : pend_comb
        for (int i = 0; i < 4; i++) begin
            pend_nxt[i] = pend[i];
        end

        if (ram_shake) begin
            pend_nxt[0] = pend[1];
            pend_nxt[1] = pend[2];
            pend_nxt[2] = pend[3];
            pend_nxt[3] = '0;
        end

        push_slot = '0;
        if (push_now) begin
            if (!pend_nxt[0].valid) begin
                push_slot = 2'd0;
                pend_nxt[0] = {1'b1, is_ldw, waited_hit, rd_index, rd_tag};
            end
            else if (!pend_nxt[1].valid) begin
                push_slot = 2'd1;
                pend_nxt[1] = {1'b1, is_ldw, waited_hit, rd_index, rd_tag};
            end
            else if (!pend_nxt[2].valid) begin
                push_slot = 2'd2;
                pend_nxt[2] = {1'b1, is_ldw, waited_hit, rd_index, rd_tag};
            end
            else begin
                push_slot = 2'd3;
                pend_nxt[3] = {1'b1, is_ldw, waited_hit, rd_index, rd_tag};
            end
        end

        // A store aliasing an in-flight refill would put the pre-store value
        // back into the cache; cancel the refill one cycle after the store
        // was accepted (the alloc_pop gate above covers the same-cycle case).
        if (store_pend_valid) begin
            for (int i = 0; i < 4; i++) begin
                if (pend_nxt[i].valid && pend_nxt[i].index == store_pend_index) begin
                    pend_nxt[i].alloc = 1'b0;
                end
            end
        end

        // A fresh speculative read that turned out to be a hit must not
        // present its SRAM response (retracted reads emit a placeholder that
        // is dropped here as well).  Its pend entry is the one just pushed
        // for that load, so the slot is known directly.
        if (fresh_hit) begin
            pend_nxt[ram_shake ? (fresh_q_push_idx - 2'd1) : fresh_q_push_idx].suppress = 1'b1;
        end
    end

    always_ff @(posedge clk) begin : pend_ff
        if (rst) begin
            for (int i = 0; i < 4; i++) begin
                pend[i] <= '0;
            end
        end
        else begin
            for (int i = 0; i < 4; i++) begin
                pend[i] <= pend_nxt[i];
            end
        end
    end

    always_ff @(posedge clk) begin : lookup_ff
        if (rst) begin
            lookup_valid <= 1'b0;
            shake_q      <= 1'b0;
        end
        else begin
            lookup_valid <= LSU_CACHE_valid;
            shake_q      <= shake;
        end
    end

    always_ff @(posedge clk) begin : fresh_ff
        if (rst) begin
            fresh_q_valid <= 1'b0;
        end
        else begin
            fresh_q_valid <= shake && is_ldw && !waited;
            if (shake && is_ldw && !waited) begin
                fresh_q_addr  <= LSU_CACHE_data.addr;
                fresh_q_index <= rd_index;
                fresh_q_tag   <= rd_tag;
                fresh_q_push_idx <= push_slot;
                fresh_q_w     <= '0;
                fresh_q_w.prd    <= LSU_CACHE_data.prd;
                fresh_q_w.old_wd <= LSU_CACHE_data.old_wd;
`ifdef SIMU
                fresh_q_w.Commit <= LSU_CACHE_data.Commit;
`endif
            end
        end
    end

    always_ff @(posedge clk) begin : store_pend_ff
        if (rst) begin
            store_pend_valid <= 1'b0;
        end
        else begin
            store_pend_valid <= store_shake;
            if (store_shake) begin
                store_pend_index <= rd_index;
            end
        end
    end

    always_ff @(posedge clk) begin : hit_fifo_ff
        if (rst) begin
            for (int i = 0; i < 4; i++) begin
                h_valid[i] <= 1'b0;
            end
        end
        else begin
            if (hit_pop) begin
                h_valid[0] <= h_valid[1];
                h_valid[1] <= h_valid[2];
                h_valid[2] <= h_valid[3];
                h_valid[3] <= 1'b0;
                h_w[0] <= h_w[1];
                h_w[1] <= h_w[2];
                h_w[2] <= h_w[3];
            end
            if (hit_push_valid_q) begin
                h_valid[h_push_idx] <= 1'b1;
                h_w[h_push_idx] <= hit_push_w_q;
            end
        end
    end

    always_ff @(posedge clk) begin : hit_push_ff
        if (rst) begin
            hit_push_valid_q <= 1'b0;
        end
        else begin
            hit_push_valid_q <= hit_push_valid;
            hit_push_w_q     <= hit_push_w;
        end
    end

    always_ff @(posedge clk) begin : dmem_ff
        if (dmem_we) begin
            dmem[dmem_waddr] <= dmem_wdata;
        end
        dmem_rd <= dmem[rd_index];
    end

    always_ff @(posedge clk) begin : tmem_ff
        if (tmem_we) begin
            tmem[tmem_waddr] <= tmem_wdata;
        end
        tag_q <= tmem[rd_index];
    end

    // Kept in its own process and independent of RAM_CACHE_valid/drop_q,
    // exactly like the original LSU->RAM response-ready wiring.
    always_comb begin : ram_ready_comb
        CACHE_RAM_ready = LSU_CACHE_ready;
    end

endmodule
