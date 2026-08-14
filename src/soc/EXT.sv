`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// ExtRAM controller with a direct-mapped, write-through sector cache.
//
// Each line holds one 16-byte sector (four consecutive words); the line is
// valid bit-by-bit per word, so a partial fill serves the words that have
// actually arrived.  The lookup runs in the same cycle as the speculative
// SRAM access:
//
//   issue edge T    : both the cache planes and the SRAM are addressed
//   T+1             : lookup result; a hit arms the registered abort and the
//                     answer queue, a word-load miss captures its fill slot
//   hit  -> T+2 answer from cache, SRAM read cancelled, port free one cycle
//           early;
//   miss -> the speculative read completes with baseline latency and the
//           response is written back into the sector one cycle later.
//
// A miss therefore has exactly the baseline RAM latency and a store issues
// directly like the RAM controller, so the cache can never make any access
// slower than the cacheless controller.  Word stores write through to the
// SRAM and refresh the line only when their sector is already resident
// (stores never allocate, so a store stream cannot evict a hot row); byte
// accesses bypass the cache and invalidate their word when resident.  The
// fill is dropped rather than replayed whenever a store or byte access is
// active, which keeps the written-back data from ever shadowing a fresher
// SRAM store.
//
// A reset walks every line once to clear the valid planes (the BRAM planes
// have no synchronous reset).  Requests keep flowing at baseline speed while
// the walk runs: the cache simply stays disabled (every load misses, no
// fill, no store refresh) until the walk completes, so the initialization
// never adds latency to any access.  The IFU port is tied off because
// supervisor code lives in BaseRAM and the IFU never fetches ExtRAM.
module EXT (
    input logic clk,
    input logic rst,

    inout  wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [ 3:0] ext_ram_be_n,
    output wire        ext_ram_ce_n,
    output wire        ext_ram_oe_n,
    output wire        ext_ram_we_n,

    input  logic     IFU_RAM_valid,
    input  IFU_RAM_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output RAM_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
    output logic    trace_rsp_valid,
    output Commit_t trace_rsp_commit,
`endif

    input  logic     XIU_RAM_valid,
    input  XIU_LSU_t XIU_RAM_data,
    output logic     RAM_XIU_ready,
    output logic     RAM_XIU_valid,
    output WBU_t     RAM_XIU_data,
    input  logic     XIU_RAM_ready
);

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    //=========================================================================
    // SRAM controller
    //=========================================================================

    logic req_state = 1'b0;
    logic tmp_state;
    cyc_t req_cyc = '0;

    (* iob = "true" *) addr_sub_t req_addr   = '0;
    (* iob = "true" *) data_t     req_wdata  = '0;
    (* iob = "true" *) data_t     rsp_rdata  = '0;
    (* iob = "true" *) logic      req_ce_n   = 1'b1;
    (* iob = "true" *) logic      req_oe_n   = 1'b1;
    (* iob = "true" *) logic      req_we_n   = 1'b1;
    (* iob = "true" *) strb_t     req_be_n   = 4'b1111;

    assign ext_ram_addr = req_addr;
    assign ext_ram_data = req_we_n ? 'z : req_wdata;
    assign ext_ram_be_n = req_be_n;
    assign ext_ram_ce_n = req_ce_n;
    assign ext_ram_oe_n = req_oe_n;
    assign ext_ram_we_n = req_we_n;

    logic         req_src;
    OpLsu_t       req_oplsu;
    logic   [1:0] req_shift;
    pgr_t         req_prd;
    pgr_t         req_old_wd;
    logic         req_end;
`ifdef SIMU
    Commit_t req_Commit;
`endif

    logic            ing_RAM_valid;
    OpLsu_t          ing_RAM_oplsu;
    addr_sub_t       ing_RAM_addr;
    data_t           ing_RAM_data;
    logic            ing_RAM_src;
    logic      [1:0] ing_RAM_shift;
    pgr_t            ing_RAM_prd;
    pgr_t            ing_RAM_old_wd;

    // Two-entry hold queue for XIU requests, matching the baseline RAM
    // controller: a request issues directly while the port is idle (so a
    // cache miss has exactly the baseline latency) and is captured here
    // while the SRAM is busy.
    logic     hold_valid;
    logic     hold1_valid;
    XIU_LSU_t hold_data;
    XIU_LSU_t hold1_data;
    logic     hold_full;
    logic     hold_pop;
    logic     hold_push;
    logic     hold_direct;
    logic     ing_is_hold;

    logic RAM_ing_ready;
    logic ing_RAM_shake;

    logic req_rsp_valid;
    logic rsp_valid;
    logic rsp1_valid;
    logic rsp_full;

    data_t req_tdata;
    data_t req_odata;

    //=========================================================================
    // Load pipe and hit queue
    //=========================================================================

    logic     load_valid;
    logic     load_ldw;
    logic     load_age;
    XIU_LSU_t load_data;
    logic [ADDR_SUB_W-1:0] load_word;

    logic hit;
    logic abort_i;
    logic abort_q;
    logic load_issue;
    logic load_consume;

    //=========================================================================
    // Sector cache planes: one 16-byte sector per line, four valid bits.
    // index = word[IDX_W+1:2], tag = word[19:IDX_W+2], word select word[1:0].
    //=========================================================================

    localparam int WORDS_PER_SECTOR = 4;
    localparam int WSEL_W = 2;
    localparam int IDX_W = 10;
    localparam int TAG_W = 18 - IDX_W;
    localparam int NSECT = 1 << IDX_W;
    typedef logic [IDX_W-1:0] cache_idx_t;
    typedef logic [TAG_W-1:0] cache_tag_t;

    logic                  rd_valid [WORDS_PER_SECTOR-1:0];
    cache_tag_t            rd_tag;
    logic [127:0]          rd_data;
    cache_idx_t            rd_idx;

    generate
    genvar g;
    for (g = 0; g < WORDS_PER_SECTOR; g = g + 1) begin : gen_plane
        (* ram_style = "block" *) logic [31:0] mem [0:NSECT-1];
        always_ff @(posedge clk) begin
            rd_data[g*32 +: 32] <= mem[rd_idx];
        end
        always_ff @(posedge clk) begin
            if (wr_en && wr_wsel == g[WSEL_W-1:0]) mem[wr_idx] <= wr_wdata;
        end
    end

    // Single write port for the valid planes.  BRAM inference rejects two
    // write clauses with different addresses (init_cnt versus wr_idx), so
    // the address and per-plane write enables are muxed here first.
    cache_idx_t            vw_addr;
    logic [WORDS_PER_SECTOR-1:0] vw_en;
    logic [WORDS_PER_SECTOR-1:0] vw_val;
    for (g = 0; g < WORDS_PER_SECTOR; g = g + 1) begin : gen_valid
        (* ram_style = "block" *) logic mem [0:NSECT-1];
        always_ff @(posedge clk) begin
            rd_valid[g] <= mem[rd_idx];
        end
        always_ff @(posedge clk) begin
            if (vw_en[g]) mem[vw_addr] <= vw_val[g];
        end
    end
    endgenerate

    always_comb begin : valid_wport
        integer p;
        vw_en  = '0;
        vw_val = '0;
        if (ext_state == INITING) begin
            // Walk clears one whole sector per cycle.
            vw_addr = init_cnt;
            vw_en   = '1;
        end
        else begin
            vw_addr = wr_idx;
            // The addressed word is written with its value; on an allocation
            // the other three words of the sector are cleared.
            vw_en[wr_wsel]  = wr_valid_en;
            vw_val[wr_wsel] = wr_valid_val;
            for (p = 0; p < WORDS_PER_SECTOR; p = p + 1) begin
                if (wr_clear_en && p[WSEL_W-1:0] != wr_wsel) begin
                    vw_en[p] = 1'b1;
                end
            end
        end
    end

    (* ram_style = "block" *) cache_tag_t c_tag [0:NSECT-1];
    always_ff @(posedge clk) begin
        rd_tag <= c_tag[rd_idx];
    end
    always_ff @(posedge clk) begin
        if (wr_tag_en) c_tag[wr_idx] <= wr_tag;
    end

    // Write port.  One write per cycle: a store or byte access wins and the
    // miss fill is dropped (never replayed), so a delayed fill can never
    // write stale data over a fresher store.
    logic       wr_en;
    cache_idx_t wr_idx;
    logic [WSEL_W-1:0] wr_wsel;
    data_t      wr_wdata;
    logic       wr_tag_en;
    cache_tag_t wr_tag;
    logic       wr_valid_en;
    logic       wr_valid_val;
    logic       wr_clear_en;

    // Registered miss-fill context, captured one cycle after issue when the
    // lookup decides this word load missed.
    logic fill_take;
    logic fill_now;
    logic fill_q;
    cache_idx_t       fill_idx_i;
    logic [WSEL_W-1:0] fill_wsel_i;
    cache_tag_t       fill_tag_i;
    logic             fill_match_i;
    cache_idx_t       fill_idx_q;
    logic [WSEL_W-1:0] fill_wsel_q;
    cache_tag_t       fill_tag_q;
    logic             fill_match_q;
    data_t            fill_rdata_q;

    logic store_active;
    logic store_match;
    logic store_match_q;
    logic store_write;
    logic ldb_inval;
    logic stb_inval;
    logic cache_en;

    logic ram_xiu_rsp_valid;
    WBU_t ram_xiu_rsp_data;

    typedef enum logic { INITING, WORKING } ext_state_t;
    ext_state_t ext_state;
    cache_idx_t init_cnt;

    always_ff @(posedge clk) begin : init_ff
        if (rst) begin
            ext_state <= INITING;
            init_cnt  <= '0;
        end
        else if (ext_state == INITING) begin
            init_cnt  <= init_cnt + 1;
            if (init_cnt == cache_idx_t'(NSECT - 1)) ext_state <= WORKING;
        end
    end

    always_comb begin : sram_comb
        logic working;
        logic channel_ok;
        // Requests flow at baseline speed even while the valid planes are
        // still being initialized: the cache simply stays disabled (every
        // load misses) until the walk completes, so the INITING walk adds no
        // latency to any access.
        working  = 1'b1;
        cache_en = ext_state == WORKING;

        // Direct issue while the port is idle, hold while it is busy: the
        // miss path is exactly the baseline SRAM controller's.
        hold_full   = hold1_valid;
        hold_pop    = !tmp_state && hold_valid;
        hold_direct = !tmp_state && !hold_valid;
        hold_push   = !rst && working && XIU_RAM_valid && !hold_full &&
            !hold_direct;

        req_rsp_valid = req_state && req_cyc >= cyc_t'(RAM_CYC - 1) && !req_oplsu[2];

        RAM_ing_ready = !rst && !tmp_state && working;
        // The response channel must drain before another load starts.  The
        // SRAM read itself is never extended: a miss captures its response
        // into the two-slot FIFO and the next request switches the pins on
        // the response edge, keeping the baseline 3-cycle latency.
        channel_ok = !ram_xiu_rsp_valid || XIU_RAM_ready;
        rsp_full = rsp_valid && rsp1_valid;
        ing_is_hold = hold_valid;

        // A load must not issue while both response slots are held; a store
        // never produces a response.
        ing_RAM_valid = (ing_is_hold && (hold_data.op[2] || !rsp_full)) ||
            (XIU_RAM_valid && !tmp_state && channel_ok &&
             (XIU_RAM_data.op[2] || !rsp_full));
        ing_RAM_oplsu = ing_is_hold ?
            OpLsu_t'(hold_data.op) : OpLsu_t'(XIU_RAM_data.op);
        ing_RAM_addr = ing_is_hold ?
            hold_data.addr[ADDR_SUB_H:ADDR_SUB_L] :
            XIU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
        ing_RAM_data = ing_is_hold ? hold_data.data : XIU_RAM_data.data;
        ing_RAM_src  = 1'b1;
        ing_RAM_shift = ing_is_hold ?
            hold_data.addr[1:0] : XIU_RAM_data.addr[1:0];
        ing_RAM_prd    = ing_is_hold ? hold_data.prd : XIU_RAM_data.prd;
        ing_RAM_old_wd = ing_is_hold ? hold_data.old_wd : XIU_RAM_data.old_wd;

        // While the port is busy a request is absorbed into the hold queue;
        // while it is idle the request issues directly, so the ready must
        // mirror exactly the direct-issue gate (answer channel and response
        // slots) or the request would be dropped.
        RAM_XIU_ready = !rst && working && !hold_full &&
            (tmp_state ||
             (channel_ok && (XIU_RAM_data.op[2] || !rsp_full)));

        req_end = req_state &&
            (req_cyc >= cyc_t'(RAM_CYC - 1) ||
             (abort_q && req_src && !req_oplsu[2]));

        tmp_state = req_state && !req_end;

        ing_RAM_shake = ing_RAM_valid && RAM_ing_ready;
        load_issue    = ing_RAM_shake && !ing_RAM_oplsu[2];

        // IFU never fetches ExtRAM in the supervisor flow: tie the port off
        // so its muxes leave the request timing loop.
        RAM_IFU_ready = 1'b1;
        RAM_IFU_valid = 1'b0;
        RAM_IFU_data  = '0;

        req_tdata = ext_ram_data >> {req_shift, 3'b0};
        unique0 case (req_oplsu[1:0])
            2'b00:   req_odata = {{24{req_tdata[7]}}, req_tdata[7:0]};
            2'b10:   req_odata = req_tdata;
            default: req_odata = 'x;
        endcase
`ifdef SIMU
        trace_isu_valid  = !rst && req_src && req_state;
        trace_store_done = !rst && req_src && req_oplsu[2] && req_end;
        trace_commit     = req_Commit;
        if (!req_oplsu[2] && req_state && req_cyc >= cyc_t'(RAM_CYC - 1)) begin
            trace_commit.data = req_odata;
        end
`endif
    end

    always_ff @(posedge clk) begin : ctl_req_ff
        if (rst) begin
            req_state  <= 1'b0;
            req_cyc    <= '0;
            req_addr   <= '0;
            req_wdata  <= '0;
            req_ce_n   <= 1'b1;
            req_oe_n   <= 1'b1;
            req_we_n   <= 1'b1;
            req_be_n   <= 4'b1111;
            req_src    <= 1'b0;
            req_oplsu  <= LsuLdW;
            req_shift  <= '0;
            req_prd    <= '0;
            req_old_wd <= '0;
`ifdef SIMU
            req_Commit <= '0;
`endif
        end
        else begin
            unique case (tmp_state)
                0: begin
                    if (ing_RAM_shake) begin
                        req_state  <= 1;
                        req_cyc    <= '0;
                        req_ce_n   <= 0;
                        req_addr   <= ing_RAM_addr;
                        req_wdata  <= ing_RAM_data << {ing_RAM_shift, 3'b0};
                        req_oe_n   <= ing_RAM_oplsu[2];
                        req_we_n   <= !ing_RAM_oplsu[2];
                        req_be_n   <= ing_RAM_oplsu[1] ? 4'b0000 : ~(4'b0001 << ing_RAM_shift);
                        req_src    <= ing_RAM_src;
                        req_oplsu  <= ing_RAM_oplsu;
                        req_shift  <= ing_RAM_shift;
                        req_prd    <= ing_RAM_prd;
                        req_old_wd <= ing_RAM_old_wd;
`ifdef SIMU
                        req_Commit <= ing_is_hold ?
                            hold_data.Commit : XIU_RAM_data.Commit;
`endif
                    end
                    else begin
                        req_state <= 0;
                        req_ce_n  <= 1;
                    end
                end
                1: begin
                    if (abort_q && req_src && !req_oplsu[2]) begin
                        req_ce_n <= 1'b1;
                        req_oe_n <= 1'b1;
                    end
                    else if (req_cyc < cyc_t'(RAM_CYC - 1)) begin
                        req_cyc <= req_cyc + 1;
                    end
                end
            endcase
        end
    end

    always_ff @(posedge clk) begin : hold_ff
        if (rst) begin
            hold_valid  <= 1'b0;
            hold1_valid <= 1'b0;
        end
        else begin
            if (hold_pop) begin
                if (hold1_valid) begin
                    hold_valid  <= 1'b1;
                    hold_data   <= hold1_data;
                    hold1_valid <= hold_push;
                    if (hold_push) hold1_data <= XIU_RAM_data;
                end
                else begin
                    hold_valid  <= hold_push;
                    if (hold_push) hold_data <= XIU_RAM_data;
                    hold1_valid <= 1'b0;
                end
            end
            else if (hold_push) begin
                if (hold_valid) begin
                    hold1_valid <= 1'b1;
                    hold1_data  <= XIU_RAM_data;
                end
                else begin
                    hold_valid <= 1'b1;
                    hold_data  <= XIU_RAM_data;
                end
            end
        end
    end

    //=========================================================================
    // Load pipe: accept -> lookup -> hit/miss -> answer
    //=========================================================================

    always_comb begin : cache_comb
        load_word = load_data.addr[ADDR_SUB_H:ADDR_SUB_L];
        load_ldw  = load_valid && load_data.op[1];

        // Decision one cycle after accept, on the planes read that cycle.
        // The comparison is valid only in that one window (load_age == 0):
        // later cycles read the next, still-stalled request's line.
        hit = cache_en && load_valid && load_age == 1'b0 && load_ldw &&
            rd_valid[load_word[1:0]] &&
            rd_tag == load_word[19:IDX_W+2];

        // A word-load miss captures its fill slot now, while the registered
        // plane read still matches the issued request.
        fill_take   = cache_en && load_valid && load_age == 1'b0 &&
            load_ldw && !hit;
        fill_idx_i  = load_word[IDX_W+1:2];
        fill_wsel_i = load_word[1:0];
        fill_tag_i  = load_word[19:IDX_W+2];
        fill_match_i = rd_tag == load_word[19:IDX_W+2];

        // The registered abort reclaims the speculative read one cycle after
        // the decision, so the BRAM read only feeds the response FIFO and
        // the abort register.
        abort_i = hit;

        load_consume = ram_xiu_rsp_valid && XIU_RAM_ready;

        // The answer comes from the shared response FIFO: a hit captures its
        // word into the FIFO head one cycle after the lookup, a miss uses
        // the normal SRAM response capture, and both drain through the same
        // presentation path (no extra answer mux).
        RAM_XIU_valid = ram_xiu_rsp_valid;
        RAM_XIU_data  = ram_xiu_rsp_data;

        // Cache writes, all sourced from the registered SRAM-side fields.
        // The word store refreshes its line only when the sector is already
        // resident (stores never allocate); byte accesses invalidate their
        // word when resident.  The match uses the plane read taken at the
        // request's own issue edge.
        // The store/byte cache update runs on the second SRAM cycle from the
        // match captured on the first, so the tag compare -> write-enable
        // path gets a whole cycle and stays off the SRAM-issue critical
        // path.  req_addr/req_wdata are registered and stable for the whole
        // three-cycle access.
        store_match = rd_tag == req_addr[21:IDX_W+4];
        store_active = req_state && req_src && req_oplsu[2] &&
            req_cyc == cyc_t'(0);
        store_write = cache_en && req_state && req_src && req_oplsu[2] &&
            req_oplsu[1] && req_cyc == cyc_t'(1) && store_match_q;
        ldb_inval   = cache_en && req_state && req_src && !req_oplsu[2] &&
            !req_oplsu[1] && req_cyc == cyc_t'(1) && store_match_q;
        stb_inval   = cache_en && req_state && req_src && req_oplsu[2] &&
            !req_oplsu[1] && req_cyc == cyc_t'(1) && store_match_q;

        // The fill is dropped, never replayed, when a store or byte access
        // is active on the same cycle: dropping only loses a fill, while
        // replaying could write the pre-store value over a fresher store.
        fill_now = cache_en && fill_q &&
            !(store_active || store_write || ldb_inval || stb_inval);

        wr_en        = fill_now || store_write || ldb_inval || stb_inval;
        wr_idx       = fill_now ? fill_idx_q : req_addr[IDX_W+3:4];
        wr_wsel      = fill_now ? fill_wsel_q : req_addr[3:2];
        wr_wdata     = fill_now ? fill_rdata_q : req_wdata;
        wr_tag_en    = fill_now && !fill_match_q;
        wr_tag       = fill_tag_q;
        wr_valid_en  = wr_en;
        wr_valid_val = fill_now ? 1'b1 :
                       (store_write ? 1'b1 : 1'b0);
        wr_clear_en  = fill_now && !fill_match_q;

        // Read the line of the request being issued now (a store row is
        // harmless); the row comes from the staged head register so the
        // read at the issue edge cannot race the FIFO pop.
        rd_idx = ing_RAM_addr[IDX_W+3:4];
    end

    always_ff @(posedge clk) begin : load_ff
        if (rst) begin
            load_valid <= 1'b0;
        end
        else begin
            if (load_issue) begin
                load_valid <= 1'b1;
                load_age   <= 1'b0;
                load_data  <= ing_is_hold ? hold_data : XIU_RAM_data;
            end
            else if (load_consume) begin
                load_valid <= 1'b0;
            end
            else if (load_valid) begin
                load_age <= 1'b1;
            end
        end
    end

    always_ff @(posedge clk) begin : fill_ctx_ff
        if (fill_take) begin
            fill_idx_q   <= fill_idx_i;
            fill_wsel_q  <= fill_wsel_i;
            fill_tag_q   <= fill_tag_i;
            fill_match_q <= fill_match_i;
        end
    end

    always_ff @(posedge clk) begin : abort_ff
        if (rst) abort_q <= 1'b0;
        else abort_q <= abort_i;
    end

    always_ff @(posedge clk) begin : store_match_ff
        if (rst) store_match_q <= 1'b0;
        else if (req_state && req_src && req_cyc == cyc_t'(0))
            store_match_q <= store_match;
    end

    //=========================================================================
    // SRAM read response (only loads produce one)
    //=========================================================================

    logic   [1:0] rsp_shift;
    OpLsu_t       rsp_oplsu;
    logic   [1:0] rsp1_shift;
    OpLsu_t       rsp1_oplsu;
    data_t        rsp1_rdata;
    data_t        rsp_tdata;
    data_t        rsp_odata;
    pgr_t         rsp_prd;
    pgr_t         rsp_old_wd;
    logic         rsp_src;
    pgr_t         rsp1_prd;
    pgr_t         rsp1_old_wd;
    logic         rsp1_src;
`ifdef SIMU
    Commit_t rsp_Commit;
    Commit_t rsp1_Commit;
`endif

    logic RAM_out_valid;
    logic out_RAM_ready;
    logic out_RAM_shake;

    always_comb begin : sram_rsp_comb
        logic         out_src;
        logic   [1:0] out_shift;
        OpLsu_t       out_oplsu;
        data_t        out_raw;
        pgr_t         out_prd;
        pgr_t         out_old_wd;
`ifdef SIMU
        Commit_t      out_Commit;
`endif

        if (rsp_valid) begin
            out_src    = rsp_src;
            out_shift  = rsp_shift;
            out_oplsu  = rsp_oplsu;
            out_raw    = rsp_rdata;
            out_prd    = rsp_prd;
            out_old_wd = rsp_old_wd;
`ifdef SIMU
            out_Commit = rsp_Commit;
`endif
        end
        else begin
            out_src    = req_src;
            out_shift  = req_shift;
            out_oplsu  = req_oplsu;
            out_raw    = ext_ram_data;
            out_prd    = req_prd;
            out_old_wd = req_old_wd;
`ifdef SIMU
            out_Commit = req_Commit;
            if (!req_oplsu[2]) out_Commit.data = req_odata;
`endif
        end

        RAM_out_valid = !rst && (rsp_valid || req_rsp_valid);

        ram_xiu_rsp_valid    = RAM_out_valid && out_src;
        ram_xiu_rsp_data.prd    = out_prd;
        ram_xiu_rsp_data.old_wd = out_old_wd;
        rsp_tdata       = out_raw >> {out_shift, 3'b0};
        unique0 case (out_oplsu[1:0])
            2'b00:   rsp_odata = {{24{rsp_tdata[7]}}, rsp_tdata[7:0]};
            2'b10:   rsp_odata = rsp_tdata;
            default: rsp_odata = 'x;
        endcase
        ram_xiu_rsp_data.wdata = rsp_odata;
`ifdef SIMU
        ram_xiu_rsp_data.Commit = out_Commit;
        trace_rsp_valid  = RAM_out_valid && out_src;
        trace_rsp_commit = out_Commit;
`endif

        out_RAM_ready = XIU_RAM_ready;
        out_RAM_shake = RAM_out_valid && out_RAM_ready;
    end

    always_ff @(posedge clk) begin : sram_rsp_ff
        logic live_capture;

        if (rst) begin
            rsp_valid  <= 1'b0;
            rsp1_valid <= 1'b0;
        end
        else begin
            // A hit captures its word into the FIFO head one cycle after the
            // lookup.  The FIFO is necessarily empty here: a load issues
            // only once the answer channel has drained, and no other load is
            // in flight.
            if (hit) begin
                rsp_valid  <= 1'b1;
                rsp_shift  <= '0;
                rsp_oplsu  <= LsuLdW;
                rsp_rdata  <= rd_data[{load_word[1:0], 5'b0} +: 32];
                rsp_prd    <= load_data.prd;
                rsp_old_wd <= load_data.old_wd;
                rsp_src    <= 1'b1;
`ifdef SIMU
                rsp_Commit      <= load_data.Commit;
                rsp_Commit.data <= rd_data[{load_word[1:0], 5'b0} +: 32];
`endif
            end

            // Capture the live response unless the empty buffer presented it
            // combinationally and the downstream consumed it this cycle.
            live_capture = req_rsp_valid && (rsp_valid || !out_RAM_shake);

            if (out_RAM_shake && rsp_valid) begin
                if (rsp1_valid) begin
                    rsp_valid  <= 1'b1;
                    rsp_shift  <= rsp1_shift;
                    rsp_oplsu  <= rsp1_oplsu;
                    rsp_rdata  <= rsp1_rdata;
                    rsp_prd    <= rsp1_prd;
                    rsp_old_wd <= rsp1_old_wd;
                    rsp_src    <= rsp1_src;
`ifdef SIMU
                    rsp_Commit <= rsp1_Commit;
`endif
                    rsp1_valid <= live_capture;
                    if (live_capture) begin
                        rsp1_shift  <= req_shift;
                        rsp1_oplsu  <= req_oplsu;
                        rsp1_rdata  <= ext_ram_data;
                        rsp1_prd    <= req_prd;
                        rsp1_old_wd <= req_old_wd;
                        rsp1_src    <= req_src;
`ifdef SIMU
                        rsp1_Commit      <= req_Commit;
                        rsp1_Commit.data <= req_odata;
`endif
                    end
                end
                else begin
                    rsp_valid <= live_capture;
                    if (live_capture) begin
                        rsp_shift  <= req_shift;
                        rsp_oplsu  <= req_oplsu;
                        rsp_rdata  <= ext_ram_data;
                        rsp_prd    <= req_prd;
                        rsp_old_wd <= req_old_wd;
                        rsp_src    <= req_src;
`ifdef SIMU
                        rsp_Commit      <= req_Commit;
                        rsp_Commit.data <= req_odata;
`endif
                    end
                    rsp1_valid <= 1'b0;
                end
            end
            else if (live_capture) begin
                if (rsp_valid) begin
                    rsp1_valid  <= 1'b1;
                    rsp1_shift  <= req_shift;
                    rsp1_oplsu  <= req_oplsu;
                    rsp1_rdata  <= ext_ram_data;
                    rsp1_prd    <= req_prd;
                    rsp1_old_wd <= req_old_wd;
                    rsp1_src    <= req_src;
`ifdef SIMU
                    rsp1_Commit      <= req_Commit;
                    rsp1_Commit.data <= req_odata;
`endif
                end
                else begin
                    rsp_valid  <= 1'b1;
                    rsp_shift  <= req_shift;
                    rsp_oplsu  <= req_oplsu;
                    rsp_rdata  <= ext_ram_data;
                    rsp_prd    <= req_prd;
                    rsp_old_wd <= req_old_wd;
                    rsp_src    <= req_src;
`ifdef SIMU
                    rsp_Commit      <= req_Commit;
                    rsp_Commit.data <= req_odata;
`endif
                end
            end

            // Miss-fill capture for the cache planes: the response word and
            // the one-cycle-later write.  The fill is dropped (fill_q never
            // replayed) when a store or byte access is active, so a delayed
            // fill can never shadow a fresher SRAM store.
            fill_q <= cache_en && (req_rsp_valid && load_valid && load_ldw) &&
                !(store_active || store_write || ldb_inval || stb_inval);
            if (fill_now) fill_q <= 1'b0;
            if (store_active || store_write || ldb_inval || stb_inval)
                fill_q <= 1'b0;
            if (req_rsp_valid) fill_rdata_q <= ext_ram_data;
        end
    end

`ifdef SIMU
    always_ff @(posedge clk) begin : sim_rsp_commit_ff
        if (rst) begin
            rsp_Commit  <= '0;
            rsp1_Commit <= '0;
        end
    end
`endif

endmodule
