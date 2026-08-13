`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// ExtRAM controller with a 1 MiB direct-mapped write-through cache.
//
// The controller owns a small state machine: after reset it enters INITING
// and walks every cache row once, clearing the valid bit.  While INITING the
// SRAM pins stay idle (CE/WE/OE high) and the XIU port reports not-ready, so
// no request can reach a half-initialized cache or glitch a write into the
// SRAM before the controller has driven its pins high.  The pin registers
// also carry power-up INIT values so the asynchronous SRAM sees idle
// controls even before the first clock edge.
//
// A word load is accepted only while the SRAM port is idle and no store is
// queued, so its speculative read starts in the same cycle and no
// outstanding-read FIFO is needed.  One cycle later the lookup decides:
//   hit  -> answer from the cache one cycle after that (2-cycle hit) and
//          the speculative read is cancelled by the registered abort, so a
//          hit neither waits for nor occupies the SRAM;
//   miss -> the speculative read simply completes (baseline latency) and
//          the line is filled from the response.
// Word stores write through to the SRAM through the two-entry hold queue
// (which frees the LSU slot immediately) and refresh the cache line from
// the registered request fields on the first cycle of the SRAM access.
// Byte accesses bypass the cache and invalidate their line.
// Only one load is in flight at a time, so a single hit queue and the SRAM
// response are the whole answer path - no pending ages, no abort FIFO, no
// posted write queue.
//
// The IFU port is tied off: the supervisor code lives in BaseRAM and the
// IFU never fetches ExtRAM, which removes the IFU -> req_wdata mux path
// from the critical timing loop.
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

    // Two-entry unified request FIFO.  Every XIU request is captured here
    // as soon as there is space, so the LSU slot frees while the SRAM is
    // busy and a hit load can be issued back to back with its predecessor.
    // Issue order is FIFO order, which keeps a load from overtaking an
    // older store.
    logic     q_valid;
    logic     q1_valid;
    XIU_LSU_t q_data;
    XIU_LSU_t q1_data;
    logic     q_full;
    logic     q_push;
    logic     q_pop;

    // Registered view of the request that will be at the FIFO head next
    // cycle.  The SRAM issue path and the speculative cache read consume
    // this register instead of q_data directly, so Verilator's NBA
    // evaluation order can never make the read at an issue edge observe the
    // post-pop head.
    logic       iss_valid;
    OpLsu_t     iss_oplsu;
    addr_sub_t  iss_addr;
    XIU_LSU_t   iss_data;
    logic [1:0] iss_shift;
    pgr_t       iss_prd;
    pgr_t       iss_old_wd;
`ifdef SIMU
    Commit_t    iss_Commit;
`endif

    logic RAM_ing_ready;
    logic ing_RAM_shake;

    logic req_rsp_valid;
    logic req_rsp_store;
    logic rsp_state;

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
    logic hitq_valid;
    WBU_t hitq_data;

    //=========================================================================
    // Cache planes: 1 MiB, eight sub-caches by word[2:0], 32K rows each.
    //=========================================================================

    localparam int IDX_W = 18;
    localparam int TAG_W = 2;
    localparam int DATA_PLANES = 4;
    localparam int DATA_PW      = 32 / DATA_PLANES;
    typedef logic [IDX_W-1:0] cache_idx_t;
    typedef logic [TAG_W-1:0] cache_tag_t;

    logic [7:0]   rd_valid;
    logic [15:0]  rd_tag;
    logic [255:0] rd_data;
    logic [14:0]  rd_row;

    typedef enum logic { INITING, WORKING } ext_state_t;
    ext_state_t ext_state;
    logic [14:0] init_cnt;

    genvar gen_s;
    genvar gen_d;
    generate
    for (gen_s = 0; gen_s < 8; gen_s = gen_s + 1) begin : gen_sub
        localparam logic [2:0] GEN_S = gen_s[2:0];
        (* ram_style = "block" *) logic c_valid [0:32767];
        (* ram_style = "block" *) logic c_tag0  [0:32767];
        (* ram_style = "block" *) logic c_tag1  [0:32767];

        for (gen_d = 0; gen_d < DATA_PLANES; gen_d = gen_d + 1) begin : gen_plane
            (* ram_style = "block" *) logic [DATA_PW-1:0] c [0:32767];
            always_ff @(posedge clk) begin
                rd_data[gen_s*32 + gen_d*DATA_PW +: DATA_PW] <= c[rd_row];
            end
            always_ff @(posedge clk) begin
                if (wr_en && wr_sel == GEN_S) begin
                    c[wr_row] <= wr_line[gen_d*DATA_PW +: DATA_PW];
                end
            end
        end

        always_ff @(posedge clk) begin
            rd_valid[gen_s] <= c_valid[rd_row];
            rd_tag[gen_s*2 +: 2] <= {c_tag1[rd_row], c_tag0[rd_row]};
        end

        always_ff @(posedge clk) begin
            // One merged write keeps the valid plane a one-write-port BRAM:
            // the INITING walk or a normal cache update, never both.  Two
            // separate if branches would make Vivado reject ram_style and
            // infer the plane as distributed RAM.
            if ((ext_state == INITING) || (wr_en && wr_sel == GEN_S)) begin
                c_valid[(ext_state == INITING) ? init_cnt : wr_row] <=
                    (ext_state == INITING) ? 1'b0 : wr_line[34];
            end
            if (wr_en && wr_sel == GEN_S) begin
                c_tag1[wr_row] <= wr_line[33];
                c_tag0[wr_row] <= wr_line[32];
            end
        end
    end
    endgenerate

    logic        wr_en;
    cache_idx_t  wr_idx;
    logic [2:0]  wr_sel;
    logic [14:0] wr_row;
    logic [34:0] wr_line;

    logic load_issue;
    logic store_direct;
    logic req_is_store;
    logic alloc_post;
    logic store_write;
    logic ldb_inval;
    logic stb_inval;
    logic load_consume;
    data_t alloc_data;

    logic ram_xiu_rsp_valid;
    WBU_t ram_xiu_rsp_data;

    always_comb begin : sram_comb
        logic working;
        logic channel_ok;
        working = ext_state == WORKING;
        req_is_store = XIU_RAM_data.op[2];

        // Every request is captured in FIFO order.  The port is busy only
        // for the in-flight SRAM access; queued requests wait at the head,
        // so a hit load can issue back to back with its predecessor.
        q_full = q1_valid;

        req_rsp_valid = req_state && req_cyc >= cyc_t'(RAM_CYC - 1) && !req_oplsu[2];

        RAM_ing_ready = !rst && !tmp_state && working;
        // Two guards keep the single response channel coherent:
        //  - an unconsumed answer must drain before another load starts
        //    (a fresh hit would overwrite the pending hitq entry);
        //  - while a read response is being captured the pins must stay
        //    pointed at the completing load, so the next request issues one
        //    cycle after the response edge instead of racing the capture.
        // Hits never assert req_rsp_valid, so they keep their 2-cycle pace.
        channel_ok =
            (!hitq_valid || XIU_RAM_ready) &&
            (!ram_xiu_rsp_valid || XIU_RAM_ready) &&
            !req_rsp_valid;
        // A store needs no speculative lookup, so it may issue straight from
        // the XIU input when the queue is empty and the port is idle.  A
        // queued head (iss_valid mirrors q_valid here) is always older and
        // issues first, and the req_rsp_valid term keeps the store from
        // switching the pins while a load response is still being captured.
        store_direct = !rst && working && XIU_RAM_valid && req_is_store &&
            RAM_ing_ready && !q_valid && !req_rsp_valid;
        q_pop = RAM_ing_ready && q_valid && channel_ok;
        q_push = !rst && working && XIU_RAM_valid && !q_full &&
            !store_direct;
        RAM_XIU_ready = !rst && working && (store_direct || !q_full);

        ing_RAM_valid = store_direct || (RAM_ing_ready && iss_valid && channel_ok);
        ing_RAM_oplsu = store_direct ?
            OpLsu_t'(XIU_RAM_data.op) : OpLsu_t'(iss_oplsu);
        ing_RAM_addr = store_direct ?
            XIU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L] : iss_addr;
        ing_RAM_data = store_direct ? XIU_RAM_data.data : iss_data.data;
        ing_RAM_src  = 1'b1;
        ing_RAM_shift = store_direct ? XIU_RAM_data.addr[1:0] : iss_shift;
        ing_RAM_prd    = store_direct ? XIU_RAM_data.prd : iss_prd;
        ing_RAM_old_wd = store_direct ? XIU_RAM_data.old_wd : iss_old_wd;

        req_rsp_store = req_rsp_valid && !rsp_state;
        req_end       = req_state &&
            ((req_cyc >= cyc_t'(RAM_CYC - 1) &&
              (req_oplsu[2] || (req_rsp_valid && !rsp_state))) ||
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
                        req_Commit <= store_direct ?
                            XIU_RAM_data.Commit : iss_Commit;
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

    always_ff @(posedge clk) begin : q_ff
        if (rst) begin
            q_valid  <= 1'b0;
            q1_valid <= 1'b0;
            iss_valid <= 1'b0;
        end
        else begin
            if (q_pop) begin
                if (q1_valid) begin
                    q_valid  <= 1'b1;
                    q_data   <= q1_data;
                    q1_valid <= q_push;
                    if (q_push) q1_data <= XIU_RAM_data;
                end
                else begin
                    q_valid  <= q_push;
                    if (q_push) q_data <= XIU_RAM_data;
                    q1_valid <= 1'b0;
                end
            end
            else if (q_push) begin
                if (q_valid) begin
                    q1_valid <= 1'b1;
                    q1_data  <= XIU_RAM_data;
                end
                else begin
                    q_valid <= 1'b1;
                    q_data  <= XIU_RAM_data;
                end
            end

            // Stage the next head for the SRAM issue path and the
            // speculative cache read.  Read q_valid/q1_valid/q_data/q1_data
            // pre-edge inside this same process, so the staged value can
            // never observe the pop that happens in this cycle.
            if (q_pop) begin
                if (q1_valid) begin
                    iss_valid   <= 1'b1;
                    iss_oplsu   <= OpLsu_t'(q1_data.op);
                    iss_addr    <= q1_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                    iss_data    <= q1_data;
                    iss_shift   <= q1_data.addr[1:0];
                    iss_prd     <= q1_data.prd;
                    iss_old_wd  <= q1_data.old_wd;
`ifdef SIMU
                    iss_Commit  <= q1_data.Commit;
`endif
                end
                else if (q_push) begin
                    iss_valid   <= 1'b1;
                    iss_oplsu   <= OpLsu_t'(XIU_RAM_data.op);
                    iss_addr    <= XIU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                    iss_data    <= XIU_RAM_data;
                    iss_shift   <= XIU_RAM_data.addr[1:0];
                    iss_prd     <= XIU_RAM_data.prd;
                    iss_old_wd  <= XIU_RAM_data.old_wd;
`ifdef SIMU
                    iss_Commit  <= XIU_RAM_data.Commit;
`endif
                end
                else begin
                    iss_valid <= 1'b0;
                end
            end
            else if (q_valid) begin
                iss_valid   <= 1'b1;
                iss_oplsu   <= OpLsu_t'(q_data.op);
                iss_addr    <= q_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                iss_data    <= q_data;
                iss_shift   <= q_data.addr[1:0];
                iss_prd     <= q_data.prd;
                iss_old_wd  <= q_data.old_wd;
`ifdef SIMU
                iss_Commit  <= q_data.Commit;
`endif
            end
            else if (q_push) begin
                iss_valid   <= 1'b1;
                iss_oplsu   <= OpLsu_t'(XIU_RAM_data.op);
                iss_addr    <= XIU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                iss_data    <= XIU_RAM_data;
                iss_shift   <= XIU_RAM_data.addr[1:0];
                iss_prd     <= XIU_RAM_data.prd;
                iss_old_wd  <= XIU_RAM_data.old_wd;
`ifdef SIMU
                iss_Commit  <= XIU_RAM_data.Commit;
`endif
            end
            else begin
                iss_valid <= 1'b0;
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
        hit = load_valid && load_age == 1'b0 && load_ldw &&
            rd_valid[load_word[2:0]] &&
            rd_tag[load_word[2:0]*2 +: 2] == load_word[19:18];

        // The registered abort reclaims the speculative read one cycle after
        // the decision, so the BRAM read only feeds the hitq/abort registers.
        abort_i = hit;

        load_consume = (hitq_valid && XIU_RAM_ready) ||
            (ram_xiu_rsp_valid && XIU_RAM_ready);

        // Answer merge: the SRAM response (miss) and the hit queue never
        // coincide for a single outstanding load.
        RAM_XIU_valid = hitq_valid || ram_xiu_rsp_valid;
        RAM_XIU_data  = hitq_valid ? hitq_data : ram_xiu_rsp_data;

        // Cache writes, all sourced from the registered SRAM-side fields.
        alloc_post = ram_xiu_rsp_valid && load_valid && load_ldw;
        // The response may have been held in rsp_state: use the same raw
        // data the response presents, not the live SRAM pins.
        alloc_data = rsp_state ? rsp_rdata : ext_ram_data;
        store_write = req_state && req_cyc == cyc_t'(0) && req_src &&
            req_oplsu[2] && req_oplsu[1];
        ldb_inval = req_state && req_cyc == cyc_t'(0) && req_src &&
            !req_oplsu[2] && !req_oplsu[1];
        stb_inval = req_state && req_cyc == cyc_t'(0) && req_src &&
            req_oplsu[2] && !req_oplsu[1];

        wr_en   = alloc_post || store_write || ldb_inval || stb_inval;
        wr_idx  = alloc_post ? load_word[IDX_W-1:0] :
                  req_addr[IDX_W-1+ADDR_SUB_L:ADDR_SUB_L];
        wr_line = alloc_post ? {1'b1, load_word[ADDR_SUB_W-1:IDX_W], alloc_data} :
                  (store_write ? {1'b1, req_addr[ADDR_SUB_H:IDX_W+ADDR_SUB_L], req_wdata} :
                                 35'b0);

        // Read the line of the request being issued now (a store row is
        // harmless); the row comes from the staged head register so the
        // read at the issue edge cannot race the FIFO pop.
        rd_row = iss_addr[ADDR_SUB_L+IDX_W-1:ADDR_SUB_L+3];
        wr_sel = wr_idx[2:0];
        wr_row = wr_idx[17:3];
    end

    always_ff @(posedge clk) begin : load_ff
        if (rst) begin
            load_valid <= 1'b0;
        end
        else begin
            if (load_issue) begin
                load_valid <= 1'b1;
                load_age   <= 1'b0;
                load_data  <= iss_data;
            end
            else if (load_consume) begin
                load_valid <= 1'b0;
            end
            else if (load_valid) begin
                load_age <= 1'b1;
            end
        end
    end

    always_ff @(posedge clk) begin : hitq_ff
        if (rst) begin
            hitq_valid <= 1'b0;
        end
        else begin
            if (hitq_valid && XIU_RAM_ready) hitq_valid <= 1'b0;
            if (hit) begin
                hitq_valid       <= 1'b1;
                hitq_data        <= '0;
                hitq_data.prd    <= load_data.prd;
                hitq_data.old_wd <= load_data.old_wd;
                hitq_data.wdata  <= rd_data[load_word[2:0]*32 +: 32];
`ifdef SIMU
                hitq_data.Commit      <= load_data.Commit;
                hitq_data.Commit.data <= rd_data[load_word[2:0]*32 +: 32];
`endif
            end
        end
    end

    always_ff @(posedge clk) begin : abort_ff
        if (rst) abort_q <= 1'b0;
        else abort_q <= abort_i;
    end

    always_ff @(posedge clk) begin : init_ff
        if (rst) begin
            ext_state <= INITING;
            init_cnt  <= 15'h7FFF;
        end
        else if (ext_state == INITING) begin
            if (init_cnt == 15'd0) ext_state <= WORKING;
            else init_cnt <= init_cnt - 15'd1;
        end
    end

    //=========================================================================
    // SRAM read response (only loads produce one)
    //=========================================================================

    logic   [1:0] rsp_shift;
    OpLsu_t       rsp_oplsu;
    data_t        rsp_tdata;
    data_t        rsp_odata;
    pgr_t         rsp_prd;
    pgr_t         rsp_old_wd;
    logic         rsp_src;
`ifdef SIMU
    Commit_t rsp_Commit;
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

        if (rsp_state) begin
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

        RAM_out_valid = !rst && (rsp_state || req_rsp_valid);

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
        if (rst) begin
            rsp_state  <= 0;
            rsp_shift  <= '0;
            rsp_oplsu  <= LsuLdW;
            rsp_rdata  <= '0;
            rsp_prd    <= '0;
            rsp_old_wd <= '0;
            rsp_src    <= 1'b0;
        end
        else if (out_RAM_shake) begin
            rsp_state <= 0;
        end
        else if (req_rsp_store) begin
            rsp_state  <= 1;
            rsp_shift  <= req_shift;
            rsp_oplsu  <= req_oplsu;
            rsp_rdata  <= ext_ram_data;
            rsp_prd    <= req_prd;
            rsp_old_wd <= req_old_wd;
            rsp_src    <= req_src;
        end
    end

`ifdef SIMU
    always_ff @(posedge clk) begin : sim_rsp_commit_ff
        if (rst) begin
            rsp_Commit <= '0;
        end
        else if (req_rsp_store) begin
            rsp_Commit      <= req_Commit;
            rsp_Commit.data <= req_odata;
        end
    end
`endif

endmodule
