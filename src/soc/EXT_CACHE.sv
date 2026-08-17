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
// Stores always write through and invalidate their L1 word and the
// register-resident L0 line.
module EXT_CACHE (
    input logic clk,
    input logic rst,

    input  logic     LSU_CACHE_valid,
    input  XIU_LSU_t LSU_CACHE_data,
    // One-cycle-ahead request (the LSU issue stream before the slot
    // register).  The BRAM lookup runs on this address so the tag/data are
    // available in the cycle the request occupies the slot, letting L0 be
    // filled on the accept edge instead of one cycle later.
    input  XIU_LSU_t LSU_CACHE_PRE_data,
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
    output logic     CACHE_RAM_cancel_same
);

    // 32 KiB, 16-byte lines, direct-mapped, skewed address map:
    //   index = {addr[16], addr[13:4]}, tag = {addr[24:17], addr[15:14]}.
    // Index, word offset and tag are a permutation of addr[24:2], so no two
    // words alias.  Four word banks expose the complete line on every lookup.
    // This is the original 16 KiB index {a16,a12:4} extended upward by a13;
    // addr[16] still isolates the B array.  The tag is one bit narrower
    // (10 vs 11) to shorten the tag-compare path.
    localparam int LINE_WORDS = 4;
    localparam int CACHE_LINES = 2048;
    localparam int INDEX_W = $clog2(CACHE_LINES);
    localparam int TAG_W = 10;

    typedef logic [INDEX_W-1:0] index_t;
    typedef logic [TAG_W-1:0]   tag_t;
    typedef logic [1:0]         word_t;
    typedef logic [TAG_W:0]     tline_t;  // {valid, tag}

    (* ram_style = "block" *) data_t  dmem [0:LINE_WORDS-1][0:CACHE_LINES-1];
    (* ram_style = "block" *) tline_t tmem [0:LINE_WORDS-1][0:CACHE_LINES-1];

`ifdef SIMU
    initial begin
        for (int bank = 0; bank < LINE_WORDS; bank++) begin
            for (int i = 0; i < CACHE_LINES; i++) begin
                dmem[bank][i] = '0;
                tmem[bank][i] = '0;
            end
        end
    end
`endif

    logic   is_ldw;
    logic   is_ldb;
    logic   is_stw;
    logic   is_stb;
    index_t rd_index;
    tag_t   rd_tag;
    word_t  rd_word;
    index_t pre_index;
    tag_t   pre_tag;
    word_t  pre_word;
    index_t lookup_index_q;

    tline_t tag_q [0:LINE_WORDS-1];
    data_t  dmem_rd [0:LINE_WORDS-1];

    // One 16-byte register line.  An L1 hit fills all four words and their
    // validity bits; any L0 miss or store invalidates the whole line.
    logic [LINE_WORDS-1:0] l0_valid;
    logic l0_line_valid;
    index_t l0_index;
    tag_t l0_tag;
    data_t l0_data [0:LINE_WORDS-1];
    logic l0_hit;
    logic fill_hit;
    logic accept_line_hit;
    logic current_cache_hit;
    logic l0_miss_shake;
    logic l0_fill_same_line;

    logic shake;
    logic store_present;
    logic store_shake;

    // Fresh word load forwarded speculatively; the one-cycle-later lookup
    // decides whether its SRAM request must be retracted/suppressed.
    logic   fresh_q_valid;
    waddr_t fresh_q_addr;
    index_t fresh_q_index;
    tag_t   fresh_q_tag;
    word_t  fresh_q_word;
    logic [1:0] fresh_q_push_idx;
    logic   fresh_q_responded;
    WBU_t   fresh_q_w;
    logic   fresh_l1_hit;

    // One-cycle-delayed store marker: cancels refills aliased by a younger
    // store using register-to-register compares instead of a combinational
    // scan of the whole pending FIFO.
    logic   store_pend_valid;
    index_t store_pend_index;
    word_t  store_pend_word;

    // Hit response FIFO: at most one hit completes per cycle; the capacity
    // gate below keeps the four slots from ever overflowing.
    logic  h_valid [0:3];
    WBU_t  h_w [0:3];
    WBU_t  h_w_nxt [0:3];
    logic  hit_push_valid [0:1];
    WBU_t  hit_push_w [0:1];
    logic  hit_pop;
    logic  hit_push_valid_q [0:1];
    WBU_t  hit_push_w_q [0:1];

    // One entry per forwarded load, in SRAM response order.  `alloc` marks
    // word-load refills; `suppress` marks responses that must be dropped
    // (retracted or not).
    typedef struct packed {
        logic   valid;
        logic   alloc;
        logic   suppress;
        index_t index;
        word_t  word;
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
    word_t  dmem_wword;
    data_t  dmem_wdata;
    logic   tmem_we;
    index_t tmem_waddr;
    word_t  tmem_wword;
    tline_t tmem_wdata;

    logic   cancel_comb;
    waddr_t cancel_addr_comb;
    logic   cancel_q;
    waddr_t cancel_addr_q;

    always_comb begin : hit_comb
        rd_index = {LSU_CACHE_data.addr[16], LSU_CACHE_data.addr[13:4]};
        rd_tag   = {LSU_CACHE_data.addr[ADDR_H:17], LSU_CACHE_data.addr[15:14]};
        rd_word  = LSU_CACHE_data.addr[3:2];

        pre_index = {LSU_CACHE_PRE_data.addr[16], LSU_CACHE_PRE_data.addr[13:4]};
        pre_tag   = {LSU_CACHE_PRE_data.addr[ADDR_H:17], LSU_CACHE_PRE_data.addr[15:14]};
        pre_word  = LSU_CACHE_PRE_data.addr[3:2];

        is_ldw = LSU_CACHE_data.op == LsuLdW;
        is_ldb = LSU_CACHE_data.op == LsuLdB;
        is_stw = LSU_CACHE_data.op == LsuStW;
        is_stb = LSU_CACHE_data.op == LsuStB;

        l0_hit = is_ldw && l0_line_valid && l0_valid[rd_word] &&
                 ~|(l0_index ^ rd_index) && ~|(l0_tag ^ rd_tag);
        // tag_q/dmem_rd belong to lookup_index_q (the pre-read of the
        // request that now occupies the slot), so the same-cycle L1 hit is a
        // register-to-register compare.
        fill_hit = is_ldw && tag_q[rd_word][TAG_W] &&
                   ~|(lookup_index_q ^ rd_index) &&
                   ~|(tag_q[rd_word][TAG_W-1:0] ^ rd_tag);
        accept_line_hit = l0_hit || fill_hit;
        current_cache_hit = is_ldw && accept_line_hit;
    end

    always_comb begin : dec_comb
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
        shake = LSU_CACHE_valid && CACHE_LSU_ready;

        store_present = LSU_CACHE_valid && (is_stw || is_stb);
        store_shake = shake && (is_stw || is_stb);
        l0_miss_shake = shake && (is_ldw || is_ldb) && !l0_hit;
        l0_fill_same_line = is_ldw && fresh_q_valid &&
                            ~|(fresh_q_index ^ rd_index) &&
                            ~|(fresh_q_tag ^ rd_tag);

        // Only the register-resident L0 result suppresses the SRAM request;
        // L1/fill hits stay speculative and are retracted one cycle later.
        CACHE_RAM_valid = LSU_CACHE_valid && h_ok_q && p_ok_q && !l0_hit;
        CACHE_RAM_data  = LSU_CACHE_data;

        ram_shake = RAM_CACHE_valid && CACHE_RAM_ready;

        CACHE_MEM_valid = ram_present;
        CACHE_MEM_data  = RAM_CACHE_data;
        CACHE_LSU_valid = h_valid[0] && !ram_present;
        CACHE_LSU_data  = h_w[0];

        push_now = CACHE_RAM_valid && RAM_CACHE_ready &&
                   (is_ldb || is_ldw);

        cancel_comb = shake && is_ldw && fill_hit;
        cancel_addr_comb = LSU_CACHE_data.addr;

        // Every store writes through and invalidates its cached word.  Both
        // word and byte stores also invalidate the whole L0.
        alloc_pop = ram_shake && pend[0].valid && pend[0].alloc &&
                    !(pend[0].suppress || RAM_CACHE_canceled) &&
                    !store_present &&
                    !(store_pend_valid &&
                      ~|(pend[0].index ^ store_pend_index));

        dmem_we = alloc_pop;
        dmem_waddr = pend[0].index;
        dmem_wword = pend[0].word;
        dmem_wdata = RAM_CACHE_data.wdata;

        tmem_we = store_present || alloc_pop;
        tmem_waddr = store_present ? rd_index : pend[0].index;
        tmem_wword = store_present ? rd_word : pend[0].word;
        tmem_wdata = store_present ? '0 : {1'b1, pend[0].tag};

        // The same-cycle L1/L0 hit already produces the response entry;
        // the old one-cycle-later lane-0 push is no longer needed.
        hit_push_valid[0] = 1'b0;
        hit_push_w[0] = '0;

        hit_push_valid[1] = shake && current_cache_hit;

        hit_push_w[1] = '0;
        hit_push_w[1].wdata = l0_hit ? l0_data[rd_word] :
                                      dmem_rd[rd_word];
        hit_push_w[1].prd    = LSU_CACHE_data.prd;
        hit_push_w[1].old_wd = LSU_CACHE_data.old_wd;
`ifdef SIMU
        hit_push_w[1].Commit      = LSU_CACHE_data.Commit;
        hit_push_w[1].Commit.data = hit_push_w[1].wdata;
`endif
    end

    assign CACHE_LSU_ready = RAM_CACHE_ready && h_ok_q && p_ok_q;

    always_ff @(posedge clk) begin : cancel_ff
        if (rst) begin
            cancel_q <= 1'b0;
        end
        else begin
            cancel_q      <= cancel_comb;
            cancel_addr_q <= cancel_addr_comb;
        end
    end

    assign CACHE_RAM_cancel      = cancel_q;
    assign CACHE_RAM_cancel_addr = cancel_addr_q;
    assign CACHE_RAM_cancel_same = 1'b0;

    always_comb begin : ready_nxt_comb
        for (int i = 0; i < 4; i++) begin
            h_nxt[i] = h_valid[i];
            h_w_nxt[i] = h_w[i];
        end

        if (hit_pop) begin
            h_nxt[0] = h_valid[1];
            h_nxt[1] = h_valid[2];
            h_nxt[2] = h_valid[3];
            h_nxt[3] = 1'b0;
            h_w_nxt[0] = h_w[1];
            h_w_nxt[1] = h_w[2];
            h_w_nxt[2] = h_w[3];
        end

        for (int lane = 0; lane < 2; lane++) begin
            if (hit_push_valid_q[lane]) begin
                if (!h_nxt[0]) begin
                    h_nxt[0] = 1'b1;
                    h_w_nxt[0] = hit_push_w_q[lane];
                end
                else if (!h_nxt[1]) begin
                    h_nxt[1] = 1'b1;
                    h_w_nxt[1] = hit_push_w_q[lane];
                end
                else if (!h_nxt[2]) begin
                    h_nxt[2] = 1'b1;
                    h_w_nxt[2] = hit_push_w_q[lane];
                end
                else begin
                    h_nxt[3] = 1'b1;
                    h_w_nxt[3] = hit_push_w_q[lane];
                end
            end
        end
    end

    always_ff @(posedge clk) begin : ready_ff
        if (rst) begin
            h_ok_q <= 1'b1;
            p_ok_q <= 1'b1;
        end
        else begin
            h_ok_q <= !h_nxt[2];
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
                pend_nxt[0] = {1'b1, is_ldw, fill_hit, rd_index, rd_word, rd_tag};
            end
            else if (!pend_nxt[1].valid) begin
                push_slot = 2'd1;
                pend_nxt[1] = {1'b1, is_ldw, fill_hit, rd_index, rd_word, rd_tag};
            end
            else if (!pend_nxt[2].valid) begin
                push_slot = 2'd2;
                pend_nxt[2] = {1'b1, is_ldw, fill_hit, rd_index, rd_word, rd_tag};
            end
            else begin
                push_slot = 2'd3;
                pend_nxt[3] = {1'b1, is_ldw, fill_hit, rd_index, rd_word, rd_tag};
            end
        end
        // A store aliasing an in-flight refill would put the pre-store value
        // back into the cache; cancel the refill one cycle after the store
        // was accepted (the alloc_pop gate above covers the same-cycle case).
        if (store_pend_valid) begin
            for (int i = 0; i < 4; i++) begin
                if (pend_nxt[i].valid &&
                    ~|(pend_nxt[i].index ^ store_pend_index) &&
                    pend_nxt[i].word == store_pend_word) begin
                    pend_nxt[i].alloc = 1'b0;
                end
            end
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

    always_ff @(posedge clk) begin : fresh_ff
        if (rst) begin
            fresh_q_valid     <= 1'b0;
            fresh_q_responded <= 1'b0;
        end
        else begin
            // The one-cycle-later fresh mechanism is superseded by the
            // same-cycle lookup; keep the registers inert.
            fresh_q_valid     <= 1'b0;
            fresh_q_responded <= 1'b0;
        end
    end

    always_ff @(posedge clk) begin : lookup_idx_ff
        if (rst) lookup_index_q <= '0;
        else     lookup_index_q <= pre_index;
    end

    always_ff @(posedge clk) begin : store_pend_ff
        if (rst) begin
            store_pend_valid <= 1'b0;
        end
        else begin
            store_pend_valid <= store_shake;
            if (store_shake) begin
                store_pend_index <= rd_index;
                store_pend_word  <= rd_word;
            end
        end
    end

    always_ff @(posedge clk) begin : l0_ff
        if (rst) begin
            l0_line_valid <= 1'b0;
            l0_valid <= '0;
        end
        else if (store_shake) begin
            l0_line_valid <= 1'b0;
            l0_valid <= '0;
        end
        else if (shake && is_ldw && tag_q[rd_word][TAG_W]) begin
            // Line tag valid: optimistically fill the register line; the
            // per-word validity still does the full tag compare, so a stale
            // or aliased tag cannot produce a false L0 hit.  Keeping the
            // line-valid enable to the tag-valid bit shortens the critical
            // path out of the BRAM tag output.
            l0_index <= rd_index;
            l0_tag   <= rd_tag;
            for (int bank = 0; bank < LINE_WORDS; bank++) begin
                l0_data[bank]  <= dmem_rd[bank];
                l0_valid[bank] <= tag_q[bank][TAG_W] &&
                                  ~|(tag_q[bank][TAG_W-1:0] ^ rd_tag);
            end
            l0_line_valid <= 1'b1;
        end
        else if (shake && is_ldw && !l0_hit) begin
            l0_line_valid <= 1'b0;
            l0_valid <= '0;
        end
    end

    always_ff @(posedge clk) begin : hit_fifo_ff
        if (rst) begin
            for (int i = 0; i < 4; i++) begin
                h_valid[i] <= 1'b0;
            end
        end
        else begin
            for (int i = 0; i < 4; i++) begin
                h_valid[i] <= h_nxt[i];
                h_w[i] <= h_w_nxt[i];
            end
        end
    end

    always_ff @(posedge clk) begin : hit_push_ff
        if (rst) begin
            for (int lane = 0; lane < 2; lane++) begin
                hit_push_valid_q[lane] <= 1'b0;
            end
        end
        else begin
            for (int lane = 0; lane < 2; lane++) begin
                hit_push_valid_q[lane] <= hit_push_valid[lane];
                hit_push_w_q[lane] <= hit_push_w[lane];
            end
        end
    end

    always_ff @(posedge clk) begin : dmem_ff
        for (int bank = 0; bank < LINE_WORDS; bank++) begin
            if (dmem_we && dmem_wword == word_t'(bank)) begin
                dmem[bank][dmem_waddr] <= dmem_wdata;
            end
            dmem_rd[bank] <= dmem[bank][pre_index];
        end
    end

    always_ff @(posedge clk) begin : tmem_ff
        for (int bank = 0; bank < LINE_WORDS; bank++) begin
            if (tmem_we && tmem_wword == word_t'(bank)) begin
                tmem[bank][tmem_waddr] <= tmem_wdata;
            end
            tag_q[bank] <= tmem[bank][pre_index];
        end
    end

    // Kept in its own process and independent of RAM_CACHE_valid/drop_q,
    // exactly like the original LSU->RAM response-ready wiring.
    always_comb begin : ram_ready_comb
        CACHE_RAM_ready = LSU_CACHE_ready;
    end

endmodule
