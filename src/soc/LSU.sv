`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Big LSU: address-domain router for BaseRAM, ExtRAM and the UART.
// XIU requests are captured in a one-entry register at the entrance so the
// combinational path from BPU/issue into the memory controllers is cut;
// IFU refill requests still route combinationally.  Each target owns an
// independent controller state machine; this module only arbitrates the
// shared request streams and merges the responses.
module LSU (
    input logic clk,
    input logic rst,

    input  logic     IFU_LSU_valid,
    input  IFU_RAM_t IFU_LSU_data,
    output logic     LSU_IFU_ready,

    output logic     LSU_IFU_valid,
    output RAM_IFU_t LSU_IFU_data,
    input  logic     IFU_LSU_ready,

    input  logic     XIU_LSU_valid,
    input  XIU_LSU_t XIU_LSU_data,
    output logic     LSU_XIU_ready,

    // RFU store fast path: the raw renamed store flows straight to the LSU;
    // the request is assembled here so the address adder and payload muxing
    // stay out of the RRU's execute-critical region.
    input  logic     RFU_LSU_valid,
    input  RFU_XIU_t RFU_LSU_data,
    output logic     LSU_RFU_ready,

    output logic LSU_WBU_valid,
    output WBU_t LSU_WBU_data,
    input  logic WBU_LSU_ready,

    input  logic ALU_WBU_valid,
    input  WBU_t ALU_WBU_data,
    input  logic MUL_WBU_valid,
    input  WBU_t MUL_WBU_data,

    output logic     lsu_req_valid,
    output XIU_LSU_t lsu_req_data,

`ifdef SIMU
    output logic    commit_valid_bse,
    output Commit_t commit_bse,
    output logic    commit_valid_ext,
    output Commit_t commit_ext,
    output logic    commit_valid_urt,
    output Commit_t commit_urt,

    output logic    trace_bse_req_valid,
    output Commit_t trace_bse_req_commit,
    output logic    trace_bse_rsp_valid,
    output Commit_t trace_bse_rsp_commit,

    output logic    trace_ext_req_valid,
    output Commit_t trace_ext_req_commit,
    output logic    trace_ext_rsp_valid,
    output Commit_t trace_ext_rsp_commit,

    output logic    trace_urt_req_valid,
    output Commit_t trace_urt_req_commit,
    output logic    trace_urt_rsp_valid,
    output Commit_t trace_urt_rsp_commit,
`endif

    inout  wire [31:0] base_ram_data,
    output wire [19:0] base_ram_addr,
    output wire [ 3:0] base_ram_be_n,
    output wire        base_ram_ce_n,
    output wire        base_ram_oe_n,
    output wire        base_ram_we_n,

    inout  wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [ 3:0] ext_ram_be_n,
    output wire        ext_ram_ce_n,
    output wire        ext_ram_oe_n,
    output wire        ext_ram_we_n,

    output logic txd,
    input  wire  rxd
);

    //=========================================================================
    // Address decode
    //=========================================================================

    addr_dom_t ifu_dom;
    logic      ifu_is_base;
    logic      ifu_is_ext;

    addr_dom_t xiu_dom;
    logic      xiu_is_base;
    logic      xiu_is_ext;
    logic      xiu_is_uart;

    logic      reg_xiu_req_valid;
    XIU_LSU_t  reg_xiu_req_data;
    (* dont_touch = "true" *) logic reg_xiu_is_base;
    (* dont_touch = "true" *) logic reg_xiu_is_ext;
    (* dont_touch = "true" *) logic reg_xiu_is_uart;
    logic      reg_xiu_req_accept;
    logic      reg_xiu_store;
    logic      reg_store_ready;
    logic      reg_xiu_req_ready_to_mem;
    Rsrc_t     rs2_byp;

    logic     lsu_eff_valid;
    XIU_LSU_t lsu_eff_data;

    // Registered fast-path slot: the renamed store parks here for one cycle
    // while younger ALU/MUL work keeps issuing, then merges into the request
    // slot.  This moves the RFU -> LSU combinational tail (the merge mux and
    // the writeback compare) off the rename read path.
    logic     reg_fast_valid;
    XIU_LSU_t reg_fast_data;
    XIU_LSU_t fast_asm;
    Rsrc_t    fast_rs2_byp;

    // A store's rs2 may arrive after issue: absorb the writeback that
    // produces it (ALU/MUL/LSU) while the request waits in the LSU slot.
    function automatic Rsrc_t lsu_rs2_bypass(input Rsrc_t rs2);
        lsu_rs2_bypass = rs2;
        unique case (rs2.byp)
            BypAlu: begin
                lsu_rs2_bypass.rdata = ALU_WBU_data.wdata;
                lsu_rs2_bypass.byp   = ALU_WBU_valid && ALU_WBU_data.prd == rs2.prs ? BypRdy : rs2.byp;
            end
            BypRdy: begin
                lsu_rs2_bypass.rdata = rs2.rdata;
            end
            BypMul: begin
                lsu_rs2_bypass.rdata = MUL_WBU_data.wdata;
                lsu_rs2_bypass.byp   = MUL_WBU_valid && MUL_WBU_data.prd == rs2.prs ? BypRdy : rs2.byp;
            end
            BypLsu: begin
                lsu_rs2_bypass.rdata = LSU_WBU_data.wdata;
                lsu_rs2_bypass.byp   = LSU_WBU_valid && LSU_WBU_data.prd == rs2.prs ? BypRdy : rs2.byp;
            end
        endcase
    endfunction

    always_comb begin
        // Assemble the RFU fast-path packet (plain field selection).
        fast_asm = '0;
        fast_asm.op     = OpLsu_t'(RFU_LSU_data.OpSub);
        fast_asm.be_n   = RFU_LSU_data.OpSub[1] ? 4'b0000 : ~(4'b0001 << RFU_LSU_data.Rs1.rdata[1:0]);
        fast_asm.addr   = RFU_LSU_data.Rs1.rdata[ADDR_H:0];
        fast_asm.data   = RFU_LSU_data.Rs2.rdata;
        fast_asm.Rs2    = RFU_LSU_data.Rs2;
        fast_asm.prd    = RFU_LSU_data.prd;
        fast_asm.old_wd = RFU_LSU_data.old_wd;
`ifdef SIMU
        fast_asm.Commit      = RFU_LSU_data.Commit;
        fast_asm.Commit.addr = RFU_LSU_data.Rs1.rdata;
        fast_asm.Commit.len  = RFU_LSU_data.OpSub[1] ? 3'd4 : 3'd1;
        fast_asm.Commit.wen  = RFU_LSU_data.OpSub[2];
        fast_asm.Commit.sign = OpLsu_t'(RFU_LSU_data.OpSub) == LsuLdB;
        fast_asm.Commit.data = RFU_LSU_data.Rs2.rdata;
        fast_asm.Commit.rd   = RFU_LSU_data.ard;
`endif

        fast_rs2_byp = lsu_rs2_bypass(fast_asm.Rs2);

        // The fast-path slot and the issue slot are mutually exclusive in
        // practice (the fast path only fires while the BPU slot holds
        // non-memory work), and the registered fast slot wins the merge so
        // a younger XIU load can never overtake the parked store.
        lsu_eff_valid = XIU_LSU_valid || reg_fast_valid;
        lsu_eff_data = '0;
        if (reg_fast_valid) lsu_eff_data = reg_fast_data;
        else                lsu_eff_data = XIU_LSU_data;

        LSU_RFU_ready = !rst && !reg_fast_valid;

        ifu_dom     = {2'b0, IFU_LSU_data.addr[ADDR_DOM_L]};
        ifu_is_base = ifu_dom == BSE_DOM;
        ifu_is_ext  = ifu_dom == EXT_DOM;

        xiu_dom     = lsu_eff_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        xiu_is_base = xiu_dom == BSE_DOM;
        xiu_is_ext  = xiu_dom == EXT_DOM;
        xiu_is_uart = xiu_dom == URT_DOM;

    end

    //=========================================================================
    // Independent BaseRAM and ExtRAM controllers
    //=========================================================================

    logic     bse_ifu_req_valid;
    IFU_RAM_t bse_ifu_req_data;
    logic     bse_ifu_req_ready;
    logic     bse_ifu_rsp_valid;
    RAM_IFU_t bse_ifu_rsp_data;
    logic     bse_ifu_rsp_ready;

    logic     ext_ifu_req_valid;
    IFU_RAM_t ext_ifu_req_data;
    logic     ext_ifu_req_ready;
    logic     ext_ifu_rsp_valid;
    RAM_IFU_t ext_ifu_rsp_data;
    logic     ext_ifu_rsp_ready;

    logic     bse_xiu_req_valid;
    XIU_LSU_t bse_xiu_req_data;
    logic     bse_xiu_req_ready;
    logic     bse_xiu_rsp_valid;
    WBU_t     bse_xiu_rsp_data;
    logic     bse_xiu_rsp_ready;

    logic     ext_xiu_req_valid;
    XIU_LSU_t ext_xiu_req_data;
    logic     ext_xiu_req_ready;
    logic     ext_xiu_rsp_valid;
    WBU_t     ext_xiu_rsp_data;
    logic     ext_mem_rsp_valid;
    WBU_t     ext_mem_rsp_data;
    logic     ext_xiu_rsp_ready;

    logic     ext_cache_req_valid;
    XIU_LSU_t ext_cache_req_data;
    logic     ext_cache_req_ready;
    logic     ext_cache_rsp_valid;
    WBU_t     ext_cache_rsp_data;
    logic     ext_cache_rsp_ready;
    logic     ext_cache_canceled;
    logic     ext_cache_cancel;
    waddr_t   ext_cache_cancel_addr;
    logic     ext_cache_cancel_same;
    logic     ext_cache_cancel2;
    waddr_t   ext_cache_cancel2_addr;

    logic     urt_xiu_req_valid;
    XIU_LSU_t urt_xiu_req_data;
    logic     urt_xiu_req_ready;
    logic     urt_xiu_rsp_valid;
    WBU_t     urt_xiu_rsp_data;
    logic     urt_xiu_rsp_ready;

`ifdef SIMU
    logic    trace_bse_valid;
    logic    trace_bse_store_done;
    Commit_t trace_bse_commit;
    logic    trace_ext_valid;
    logic    trace_ext_store_done;
    Commit_t trace_ext_commit;
    logic    trace_urt_valid;
    logic    trace_urt_store_done;
    Commit_t trace_urt_commit;
`endif

    BSE u_BSE (
        .clk,
        .rst,
        .base_ram_data,
        .base_ram_addr,
        .base_ram_be_n,
        .base_ram_ce_n,
        .base_ram_oe_n,
        .base_ram_we_n,
          .IFU_RAM_valid   (bse_ifu_req_valid),
          .IFU_RAM_data    (bse_ifu_req_data),
          .RAM_IFU_ready   (bse_ifu_req_ready),
          .RAM_IFU_valid   (bse_ifu_rsp_valid),
          .RAM_IFU_data    (bse_ifu_rsp_data),
          .IFU_RAM_ready   (bse_ifu_rsp_ready),
          .XIU_RAM_valid   (bse_xiu_req_valid),
          .XIU_RAM_data    (bse_xiu_req_data),
          .RAM_XIU_ready   (bse_xiu_req_ready),
          .RAM_XIU_valid   (bse_xiu_rsp_valid),
          .RAM_XIU_data    (bse_xiu_rsp_data),
          .XIU_RAM_ready   (bse_xiu_rsp_ready)
`ifdef SIMU,
          .trace_isu_valid (trace_bse_valid)
        , .trace_store_done(trace_bse_store_done)
        , .trace_commit    (trace_bse_commit)
        , .trace_rsp_valid (trace_bse_rsp_valid)
        , .trace_rsp_commit(trace_bse_rsp_commit)
`endif
    );

    EXT u_EXT (
        .clk,
        .rst,
        .ext_ram_data,
        .ext_ram_addr,
        .ext_ram_be_n,
        .ext_ram_ce_n,
        .ext_ram_oe_n,
        .ext_ram_we_n,
          .IFU_RAM_valid   (ext_ifu_req_valid),
          .IFU_RAM_data    (ext_ifu_req_data),
          .RAM_IFU_ready   (ext_ifu_req_ready),
          .RAM_IFU_valid   (ext_ifu_rsp_valid),
          .RAM_IFU_data    (ext_ifu_rsp_data),
          .IFU_RAM_ready   (ext_ifu_rsp_ready),
          .XIU_RAM_valid   (ext_cache_req_valid),
          .XIU_RAM_data    (ext_cache_req_data),
          .RAM_XIU_ready   (ext_cache_req_ready),
          .RAM_XIU_valid   (ext_cache_rsp_valid),
          .RAM_XIU_data    (ext_cache_rsp_data),
          .RAM_XIU_canceled(ext_cache_canceled),
          .XIU_RAM_ready   (ext_cache_rsp_ready),
          .XIU_RAM_cancel  (ext_cache_cancel),
          .XIU_RAM_cancel_addr(ext_cache_cancel_addr),
          .XIU_RAM_cancel_same(ext_cache_cancel_same),
          .XIU_RAM_cancel2 (ext_cache_cancel2),
          .XIU_RAM_cancel2_addr(ext_cache_cancel2_addr)
`ifdef SIMU,
          .trace_isu_valid (trace_ext_valid)
        , .trace_store_done(trace_ext_store_done)
        , .trace_commit    (trace_ext_commit)
        , .trace_rsp_valid (trace_ext_rsp_valid)
        , .trace_rsp_commit(trace_ext_rsp_commit)
`endif
    );

    EXT_CACHE u_EXT_CACHE (
        .clk,
        .rst,
        .LSU_CACHE_valid(ext_xiu_req_valid),
        .LSU_CACHE_data (ext_xiu_req_data),
        .CACHE_LSU_ready(ext_xiu_req_ready),
        .CACHE_LSU_valid(ext_xiu_rsp_valid),
        .CACHE_LSU_data (ext_xiu_rsp_data),
        .LSU_CACHE_ready(ext_xiu_rsp_ready),
        .CACHE_MEM_valid(ext_mem_rsp_valid),
        .CACHE_MEM_data (ext_mem_rsp_data),
        .CACHE_RAM_valid(ext_cache_req_valid),
        .CACHE_RAM_data (ext_cache_req_data),
        .RAM_CACHE_ready(ext_cache_req_ready),
        .RAM_CACHE_valid(ext_cache_rsp_valid),
        .RAM_CACHE_data (ext_cache_rsp_data),
        .RAM_CACHE_canceled(ext_cache_canceled),
        .CACHE_RAM_ready(ext_cache_rsp_ready),
        .CACHE_RAM_cancel(ext_cache_cancel),
        .CACHE_RAM_cancel_addr(ext_cache_cancel_addr),
        .CACHE_RAM_cancel_same(ext_cache_cancel_same),
        .CACHE_RAM_cancel2(ext_cache_cancel2),
        .CACHE_RAM_cancel2_addr(ext_cache_cancel2_addr)
    );

    URT u_URT (
        .clk,
        .rst,
          .XIU_URT_valid   (urt_xiu_req_valid),
          .XIU_URT_data    (urt_xiu_req_data),
          .URT_XIU_ready   (urt_xiu_req_ready),
          .URT_XIU_valid   (urt_xiu_rsp_valid),
          .URT_XIU_data    (urt_xiu_rsp_data),
          .XIU_URT_ready   (urt_xiu_rsp_ready),
        .txd,
        .rxd
`ifdef SIMU,
          .trace_isu_valid (trace_urt_valid)
        , .trace_store_done(trace_urt_store_done)
        , .trace_commit    (trace_urt_commit)
        , .trace_rsp_valid (trace_urt_rsp_valid)
        , .trace_rsp_commit(trace_urt_rsp_commit)
`endif
    );

    // Requests are routed by address domain.  Each controller owns its own
    // state machine and arbitrates its IFU/XIU inputs, so BaseRAM and
    // ExtRAM (and the UART) can be active simultaneously.
    always_comb begin
        bse_ifu_req_valid = IFU_LSU_valid && ifu_is_base;
        bse_ifu_req_data  = IFU_LSU_data;
        ext_ifu_req_valid = IFU_LSU_valid && ifu_is_ext;
        ext_ifu_req_data  = IFU_LSU_data;
        LSU_IFU_ready     = (ifu_is_base && bse_ifu_req_ready) || (ifu_is_ext && ext_ifu_req_ready);

        // Forwarding to the controllers uses only the registered Rs2:
        // no combinational bypass here.  The bypass is applied only as a
        // loopback update of the request slot itself (see always_ff below),
        // so a store reaches BSE/EXT only after its rs2 is already valid.
        reg_xiu_req_ready_to_mem = !reg_xiu_store || reg_store_ready;

        bse_xiu_req_valid = reg_xiu_req_valid && reg_xiu_req_ready_to_mem && reg_xiu_is_base;
        bse_xiu_req_data  = reg_xiu_req_data;
        ext_xiu_req_valid = reg_xiu_req_valid && reg_xiu_req_ready_to_mem && reg_xiu_is_ext;
        ext_xiu_req_data  = reg_xiu_req_data;
        urt_xiu_req_valid = reg_xiu_req_valid && reg_xiu_req_ready_to_mem && reg_xiu_is_uart;
        urt_xiu_req_data  = reg_xiu_req_data;

        reg_xiu_req_accept = reg_xiu_req_valid && reg_xiu_req_ready_to_mem &&
            ((reg_xiu_is_base && bse_xiu_req_ready) || (reg_xiu_is_ext && ext_xiu_req_ready) ||
             (reg_xiu_is_uart && urt_xiu_req_ready));
        LSU_XIU_ready = !rst && !reg_fast_valid &&
            (!reg_xiu_req_valid || reg_xiu_req_accept);
    end

    always_ff @(posedge clk) begin : fast_ff
        if (rst) begin
            reg_fast_valid <= 1'b0;
        end
        else begin
            if (RFU_LSU_valid) begin
                reg_fast_valid <= 1'b1;
            end
            else if (reg_fast_valid && (!reg_xiu_req_valid || reg_xiu_req_accept)) begin
                reg_fast_valid <= 1'b0;
            end

            // Data is captured unconditionally (validity gates consumption),
            // with the writeback bypass applied at this edge so a producer
            // that broadcasts in the same cycle as rename is not lost.
            reg_fast_data      <= fast_asm;
            reg_fast_data.Rs2  <= fast_rs2_byp;
            reg_fast_data.data <= fast_rs2_byp.rdata;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_xiu_req_valid <= 1'b0;
            reg_xiu_req_data  <= '0;
            reg_xiu_is_base   <= 1'b0;
            reg_xiu_is_ext    <= 1'b0;
            reg_xiu_is_uart   <= 1'b0;
            reg_xiu_store     <= 1'b0;
            reg_store_ready   <= 1'b0;
        end
        else if (!reg_xiu_req_valid || reg_xiu_req_accept) begin
            reg_xiu_req_valid <= lsu_eff_valid;
            if (lsu_eff_valid) begin
                reg_xiu_req_data <= lsu_eff_data;
                // Latch the address domain with the request so the
                // registered request's own address bits do not have to be
                // decoded on the LSU-ready/accept path every cycle.
                reg_xiu_is_base <= xiu_is_base;
                reg_xiu_is_ext  <= xiu_is_ext;
                reg_xiu_is_uart <= xiu_is_uart;
                reg_xiu_store   <= lsu_eff_data.op[2];
                // Apply the live writeback bypass at the capture edge, so a
                // store whose data producer fires this same cycle does not
                // miss the latch window on the following cycle.
                rs2_byp              = lsu_rs2_bypass(lsu_eff_data.Rs2);
                reg_xiu_req_data.Rs2 <= rs2_byp;
                reg_xiu_req_data.data <= rs2_byp.rdata;
                reg_store_ready      <= !lsu_eff_data.op[2] || rs2_byp.byp == BypRdy;
            end
            else begin
                reg_xiu_is_base <= 1'b0;
                reg_xiu_is_ext  <= 1'b0;
                reg_xiu_is_uart <= 1'b0;
                reg_xiu_store   <= 1'b0;
                reg_store_ready <= 1'b0;
            end
        end
        else if (reg_xiu_store && reg_xiu_req_data.Rs2.byp != BypRdy) begin
            // Store data still pending.  The LSU slot is single and strictly
            // in-order, so while the store parks here no other request can be
            // in flight: the next combinational response is always this
            // store's load producer, and catching it one cycle before the
            // response buffer saves a cycle on the load->store chain.
            if (reg_xiu_req_data.Rs2.byp == BypLsu && wbu_in_valid) begin
                reg_xiu_req_data.Rs2.byp  <= BypRdy;
                reg_xiu_req_data.Rs2.rdata <= wbu_in_data.wdata;
                reg_xiu_req_data.data      <= wbu_in_data.wdata;
                reg_store_ready            <= 1'b1;
            end
            else begin
                rs2_byp              = lsu_rs2_bypass(reg_xiu_req_data.Rs2);
                reg_xiu_req_data.Rs2 <= rs2_byp;
                reg_xiu_req_data.data <= rs2_byp.rdata;
                reg_store_ready      <= rs2_byp.byp == BypRdy;
            end
        end
    end

    assign lsu_req_valid = reg_xiu_req_valid;
    assign lsu_req_data  = reg_xiu_req_data;

    // Response elastic buffers (reg + skd) on both output streams.  The
    // combinational controller responses are captured here so the BPU Fu
    // bypass and the IFU refill logic see registered data.
    logic     ifu_in_valid;
    RAM_IFU_t ifu_in_data;
    logic     ifu_in_ready;
    logic     reg_ifu_valid;
    RAM_IFU_t reg_ifu_data;
    logic     skd_ifu_valid;
    RAM_IFU_t skd_ifu_data;

    logic wbu_in_valid;
    WBU_t wbu_in_data;
    logic wbu_in_ready;
    logic reg_wbu_valid;
    WBU_t reg_wbu_data;
    logic skd_wbu_valid;
    WBU_t skd_wbu_data;

    logic     ifu_out;
    logic     ifu_in_buf;
    RAM_IFU_t ifu_nxt;
    logic     wbu_out;
    logic     wbu_in_buf;
    WBU_t     wbu_nxt;

    // IFU responses are ordered at this single mux, then captured by the
    // two-entry buffer.  A non-selected response keeps valid asserted in
    // its controller until accepted.
    always_comb begin
        ifu_in_valid      = bse_ifu_rsp_valid || ext_ifu_rsp_valid;
        ifu_in_data       = bse_ifu_rsp_valid ? bse_ifu_rsp_data : ext_ifu_rsp_data;
        ifu_in_ready      = !skd_ifu_valid;
        bse_ifu_rsp_ready = ifu_in_ready;
        ext_ifu_rsp_ready = ifu_in_ready && !bse_ifu_rsp_valid;

        LSU_IFU_valid = reg_ifu_valid;
        LSU_IFU_data  = reg_ifu_data;

        ifu_out    = !reg_ifu_valid || IFU_LSU_ready;
        ifu_in_buf = skd_ifu_valid || (ifu_in_valid && ifu_in_ready);
        ifu_nxt    = skd_ifu_valid ? skd_ifu_data : ifu_in_data;
    end

    always_ff @(posedge clk) begin : ifu_rsp_ff
        if (rst) begin
            reg_ifu_valid <= 1'b0;
            skd_ifu_valid <= 1'b0;
        end
        else begin
            if (ifu_out) begin
                reg_ifu_valid <= ifu_in_buf;
                reg_ifu_data  <= ifu_nxt;
            end

            skd_ifu_valid <= !ifu_out && ifu_in_buf;
            skd_ifu_data  <= ifu_nxt;
        end
    end

    // WBU is a single response stream, captured by another two-entry
    // buffer.  The selected source receives ready; all other sources
    // retain their response until a later cycle.
    always_comb begin
        wbu_in_valid = bse_xiu_rsp_valid || ext_mem_rsp_valid ||
                       ext_xiu_rsp_valid || urt_xiu_rsp_valid;
        wbu_in_data = bse_xiu_rsp_valid ? bse_xiu_rsp_data :
                      ext_mem_rsp_valid ? ext_mem_rsp_data :
                      ext_xiu_rsp_valid ? ext_xiu_rsp_data :
                      urt_xiu_rsp_data;
        wbu_in_ready = !skd_wbu_valid;
        bse_xiu_rsp_ready = wbu_in_ready;
        ext_xiu_rsp_ready = wbu_in_ready && !bse_xiu_rsp_valid;
        urt_xiu_rsp_ready = wbu_in_ready && !bse_xiu_rsp_valid &&
                            !ext_mem_rsp_valid && !ext_xiu_rsp_valid;

        LSU_WBU_valid = reg_wbu_valid;
        LSU_WBU_data  = reg_wbu_data;

        wbu_out    = !reg_wbu_valid || WBU_LSU_ready;
        wbu_in_buf = skd_wbu_valid || (wbu_in_valid && wbu_in_ready);
        // Merge the skid-recirculation select into the three-way source
        // priority mux instead of composing two mux levels.  The response
        // path from the SRAM controllers to this register is dominated by
        // routing, so dropping one LUT level is worth the duplicated select
        // term.
        wbu_nxt = skd_wbu_valid ? skd_wbu_data :
                  bse_xiu_rsp_valid ? bse_xiu_rsp_data :
                  ext_mem_rsp_valid ? ext_mem_rsp_data :
                  ext_xiu_rsp_valid ? ext_xiu_rsp_data :
                  urt_xiu_rsp_valid ? urt_xiu_rsp_data : '0;
    end

    always_ff @(posedge clk) begin : wbu_rsp_ff
        if (rst) begin
            reg_wbu_valid <= 1'b0;
            skd_wbu_valid <= 1'b0;
        end
        else begin
            if (wbu_out) begin
                reg_wbu_valid <= wbu_in_buf;
                reg_wbu_data  <= wbu_nxt;
            end

            skd_wbu_valid <= !wbu_out && wbu_in_buf;
            skd_wbu_data  <= wbu_nxt;
        end
    end

`ifdef SIMU
    always_comb begin
        commit_valid_bse = trace_bse_store_done;
        commit_bse       = trace_bse_commit;
        commit_valid_ext = trace_ext_store_done;
        commit_ext       = trace_ext_commit;
        commit_valid_urt = trace_urt_store_done;
        commit_urt       = trace_urt_commit;

        trace_bse_req_valid  = trace_bse_valid;
        trace_bse_req_commit = trace_bse_commit;

        trace_ext_req_valid  = trace_ext_valid;
        trace_ext_req_commit = trace_ext_commit;

        trace_urt_req_valid  = trace_urt_valid;
        trace_urt_req_commit = trace_urt_commit;
    end
`endif

endmodule
