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
    addr_dom_t reg_xiu_dom;
    logic      reg_xiu_is_base;
    logic      reg_xiu_is_ext;
    logic      reg_xiu_is_uart;
    logic      reg_xiu_req_accept;
    logic      reg_xiu_store;
    logic      reg_xiu_req_ready_to_mem;
    logic      reg_xiu_dom_blocked;
    Rsrc_t     rs2_byp;

    // One-entry store buffer: a store whose write data (rs2) is not ready
    // yet moves here instead of occupying the request slot, so the next
    // load can issue to a different memory domain immediately.  The buffer
    // absorbs the ALU/MUL/LSU writeback that produces rs2 and then presents
    // the store to its controller.  A load in the slot still waits while an
    // older buffered store targets the same domain.
    logic      sb_valid;
    XIU_LSU_t  sb_data;
    addr_dom_t sb_dom;
    logic      sb_is_base;
    logic      sb_is_ext;
    logic      sb_is_uart;
    logic      sb_ready_to_mem;
    logic      sb_accepted;
    logic      sb_capture;
    Rsrc_t     sb_rs2_byp;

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
        ifu_dom     = {2'b0, IFU_LSU_data.addr[ADDR_DOM_L]};
        ifu_is_base = ifu_dom == BSE_DOM;
        ifu_is_ext  = ifu_dom == EXT_DOM;

        xiu_dom     = XIU_LSU_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        xiu_is_base = xiu_dom == BSE_DOM;
        xiu_is_ext  = xiu_dom == EXT_DOM;
        xiu_is_uart = xiu_dom == URT_DOM;

        reg_xiu_dom     = reg_xiu_req_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        reg_xiu_is_base = reg_xiu_dom == BSE_DOM;
        reg_xiu_is_ext  = reg_xiu_dom == EXT_DOM;
        reg_xiu_is_uart = reg_xiu_dom == URT_DOM;

        sb_dom     = sb_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        sb_is_base = sb_dom == BSE_DOM;
        sb_is_ext  = sb_dom == EXT_DOM;
        sb_is_uart = sb_dom == URT_DOM;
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
    logic     ext_xiu_rsp_ready;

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
          .XIU_RAM_valid   (ext_xiu_req_valid),
          .XIU_RAM_data    (ext_xiu_req_data),
          .RAM_XIU_ready   (ext_xiu_req_ready),
          .RAM_XIU_valid   (ext_xiu_rsp_valid),
          .RAM_XIU_data    (ext_xiu_rsp_data),
          .XIU_RAM_ready   (ext_xiu_rsp_ready)
`ifdef SIMU,
          .trace_isu_valid (trace_ext_valid)
        , .trace_store_done(trace_ext_store_done)
        , .trace_commit    (trace_ext_commit)
        , .trace_rsp_valid (trace_ext_rsp_valid)
        , .trace_rsp_commit(trace_ext_rsp_commit)
`endif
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
        logic     xiu_store;
        logic     xiu_rs2_ready;
        logic     slot_to_base;
        logic     slot_to_ext;
        logic     slot_to_urt;
        logic     sb_to_base;
        logic     sb_to_ext;
        logic     sb_to_urt;
        logic     slot_accept;
        logic     sb_accept;

        bse_ifu_req_valid = IFU_LSU_valid && ifu_is_base;
        bse_ifu_req_data  = IFU_LSU_data;
        ext_ifu_req_valid = IFU_LSU_valid && ifu_is_ext;
        ext_ifu_req_data  = IFU_LSU_data;
        LSU_IFU_ready     = (ifu_is_base && bse_ifu_req_ready) || (ifu_is_ext && ext_ifu_req_ready);

        // Forwarding to the controllers uses only the registered Rs2; a
        // store's pending write data is absorbed by a loopback update of the
        // slot or the store buffer (see always_ff below), so a store reaches
        // BSE/EXT only after its rs2 is valid.
        reg_xiu_store = reg_xiu_req_data.op[2];
        reg_xiu_req_ready_to_mem = !reg_xiu_store || reg_xiu_req_data.Rs2.byp == BypRdy;
        // A request in the slot is younger than any buffered store; it must
        // wait while an older store targets the same domain.
        reg_xiu_dom_blocked = sb_valid && sb_dom == reg_xiu_dom;
        reg_xiu_req_ready_to_mem = reg_xiu_req_ready_to_mem && !reg_xiu_dom_blocked;

        sb_ready_to_mem = !sb_valid || sb_data.Rs2.byp == BypRdy;

        slot_to_base = reg_xiu_req_valid && reg_xiu_req_ready_to_mem && reg_xiu_is_base;
        slot_to_ext  = reg_xiu_req_valid && reg_xiu_req_ready_to_mem && reg_xiu_is_ext;
        slot_to_urt  = reg_xiu_req_valid && reg_xiu_req_ready_to_mem && reg_xiu_is_uart;
        sb_to_base   = sb_valid && sb_ready_to_mem && sb_is_base;
        sb_to_ext    = sb_valid && sb_ready_to_mem && sb_is_ext;
        sb_to_urt    = sb_valid && sb_ready_to_mem && sb_is_uart;

        bse_xiu_req_valid = sb_to_base || slot_to_base;
        bse_xiu_req_data  = sb_to_base ? sb_data : reg_xiu_req_data;
        ext_xiu_req_valid = sb_to_ext || slot_to_ext;
        ext_xiu_req_data  = sb_to_ext ? sb_data : reg_xiu_req_data;
        urt_xiu_req_valid = sb_to_urt || slot_to_urt;
        urt_xiu_req_data  = sb_to_urt ? sb_data : reg_xiu_req_data;

        reg_xiu_req_accept = (slot_to_base && bse_xiu_req_ready) ||
            (slot_to_ext && ext_xiu_req_ready) ||
            (slot_to_urt && urt_xiu_req_ready);
        sb_accepted = (sb_to_base && bse_xiu_req_ready) ||
            (sb_to_ext && ext_xiu_req_ready) ||
            (sb_to_urt && urt_xiu_req_ready);

        // Split ready: loads use the request slot, stores whose write data
        // is pending use the store buffer, ready stores use the slot.
        xiu_store      = XIU_LSU_data.op[2];
        xiu_rs2_ready  = XIU_LSU_data.Rs2.byp == BypRdy;
        slot_accept    = !reg_xiu_req_valid || reg_xiu_req_accept;
        sb_accept      = !sb_valid || sb_accepted;
        LSU_XIU_ready  = !rst && (xiu_store ? (xiu_rs2_ready ? slot_accept : sb_accept) :
                                  slot_accept);
        sb_capture     = XIU_LSU_valid && LSU_XIU_ready && xiu_store && !xiu_rs2_ready;
    end

    always_ff @(posedge clk) begin : req_ff
        logic slot_in;

        if (rst) begin
            reg_xiu_req_valid <= 1'b0;
            reg_xiu_req_data  <= '0;
            sb_valid          <= 1'b0;
            sb_data           <= '0;
        end
        else begin
            // A store whose write data is still pending belongs to the
            // buffer, never the request slot.
            slot_in = XIU_LSU_valid &&
                !(XIU_LSU_data.op[2] && XIU_LSU_data.Rs2.byp != BypRdy);
            if (!reg_xiu_req_valid || reg_xiu_req_accept) begin
                reg_xiu_req_valid <= slot_in;
                if (slot_in) begin
                    reg_xiu_req_data <= XIU_LSU_data;
                end
            end
            else if (reg_xiu_store && reg_xiu_req_data.Rs2.byp != BypRdy) begin
                // Store data still pending: latch the matching ALU/MUL/LSU
                // writeback into the request slot so a busy target cannot
                // make us miss the bypass window.
                rs2_byp              = lsu_rs2_bypass(reg_xiu_req_data.Rs2);
                reg_xiu_req_data.Rs2 <= rs2_byp;
                reg_xiu_req_data.data <= rs2_byp.rdata;
            end

            if (sb_valid && sb_data.Rs2.byp != BypRdy) begin
                // Absorb the writeback that produces the buffered store's
                // data; the buffer then presents on the following cycle.
                sb_rs2_byp       = lsu_rs2_bypass(sb_data.Rs2);
                sb_data.Rs2      <= sb_rs2_byp;
                sb_data.data     <= sb_rs2_byp.rdata;
            end
            else if (!sb_valid || sb_accepted) begin
                sb_valid <= sb_capture;
                if (sb_capture) begin
                    sb_data <= XIU_LSU_data;
                end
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
        ifu_in_ready      = !rst && !skd_ifu_valid;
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
        wbu_in_valid = bse_xiu_rsp_valid || ext_xiu_rsp_valid || urt_xiu_rsp_valid;
        wbu_in_data = bse_xiu_rsp_valid ? bse_xiu_rsp_data : ext_xiu_rsp_valid ? ext_xiu_rsp_data : urt_xiu_rsp_data;
        wbu_in_ready = !rst && !skd_wbu_valid;
        bse_xiu_rsp_ready = wbu_in_ready;
        ext_xiu_rsp_ready = wbu_in_ready && !bse_xiu_rsp_valid;
        urt_xiu_rsp_ready = wbu_in_ready && !bse_xiu_rsp_valid && !ext_xiu_rsp_valid;

        LSU_WBU_valid = reg_wbu_valid;
        LSU_WBU_data  = reg_wbu_data;

        wbu_out    = !reg_wbu_valid || WBU_LSU_ready;
        wbu_in_buf = skd_wbu_valid || (wbu_in_valid && wbu_in_ready);
        wbu_nxt    = skd_wbu_valid ? skd_wbu_data : wbu_in_data;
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
