`include "CFG.svh"
`include "BUS.svh"
`include "ISA.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// Address-domain router for BaseRAM, ExtRAM and the UART.  BaseRAM and
// ExtRAM have independent controllers; this module only arbitrates their
// shared IFU/WBU response streams.
module LSU (
    input logic clk,
    input logic rst,

    input  logic     IFU_LSU_valid,
    input  IFU_LSU_t IFU_LSU_data,
    output logic     LSU_IFU_ready,

    output logic     LSU_IFU_valid,
    output LSU_IFU_t LSU_IFU_data,
    input  logic     IFU_LSU_ready,

    input  logic     ISU_LSU_valid,
    input  ISU_LSU_t ISU_LSU_data,
    output logic     LSU_ISU_ready,

    output logic LSU_WBU_valid,
    output WBU_t LSU_WBU_data,
    input  logic WBU_LSU_ready,

`ifdef SIMU
    // Physical completion points used by the simulation commit stream.
    // RAM writes complete when the physical SRAM cycle finishes; RAM/UART
    // reads are reported later through LSU_WBU.
    output logic    commit_valid_bse,
    output Commit_t commit_bse,
    output logic    commit_valid_ext,
    output Commit_t commit_ext,
    output logic    commit_valid_urt,
    output Commit_t commit_urt,
    output logic    trace_bse_valid,
    output Commit_t trace_bse_commit,
    output logic    trace_ext_valid,
    output Commit_t trace_ext_commit,
    output logic    trace_urt_valid,
    output Commit_t trace_urt_commit,
    output logic    trace_in_valid,
    output ISU_LSU_t trace_in_data,
    output logic    trace_skd_valid,
    output ISU_LSU_t trace_skd_data,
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
    // ISU->LSU two-entry elastic buffer (inlined from the SKD instance)
    //=========================================================================

    ISU_LSU_t reg_data;
    ISU_LSU_t skid_data;
    logic     reg_valid;
    logic     skid_valid;

    logic lsu_isu_out_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_valid  <= 1'b0;
            skid_valid <= 1'b0;
        end
        else begin
            if (!reg_valid || lsu_isu_out_ready) begin
                reg_valid <= skid_valid ? 1'b1 : ISU_LSU_valid;
                reg_data  <= skid_valid ? skid_data : ISU_LSU_data;
            end

            if (reg_valid && !skid_valid && !lsu_isu_out_ready) begin
                skid_valid <= ISU_LSU_valid;
                skid_data  <= ISU_LSU_data;
            end
            else if ((!reg_valid || lsu_isu_out_ready) && skid_valid) begin
                skid_valid <= 1'b0;
            end
        end
    end

    //=========================================================================
    // Address decode
    //=========================================================================

    addr_dom_t ifu_dom;
    logic      ifu_is_base;
    logic      ifu_is_ext;

    addr_dom_t isu_dom;
    logic      isu_is_base;
    logic      isu_is_ext;
    logic      isu_is_uart;

    always_comb begin
        ifu_dom     = {2'b0, IFU_LSU_data.addr[ADDR_DOM_L]};
        ifu_is_base = ifu_dom == BAS_DOM;
        ifu_is_ext  = ifu_dom == EXT_DOM;

        isu_dom     = reg_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        isu_is_base = isu_dom == BAS_DOM;
        isu_is_ext  = isu_dom == EXT_DOM;
        isu_is_uart = isu_dom == URT_DOM;
    end

    //=========================================================================
    // Independent BaseRAM and ExtRAM controllers
    //=========================================================================

    logic     bse_ifu_req_valid;
    IFU_LSU_t bse_ifu_req_data;
    logic     bse_ifu_req_ready;
    logic     bse_ifu_rsp_valid;
    LSU_IFU_t bse_ifu_rsp_data;
    logic     bse_ifu_rsp_ready;

    logic     ext_ifu_req_valid;
    IFU_LSU_t ext_ifu_req_data;
    logic     ext_ifu_req_ready;
    logic     ext_ifu_rsp_valid;
    LSU_IFU_t ext_ifu_rsp_data;
    logic     ext_ifu_rsp_ready;

    logic     bse_isu_req_valid;
    ISU_LSU_t bse_isu_req_data;
    logic     bse_isu_req_ready;
    logic     bse_isu_rsp_valid;
    WBU_t     bse_isu_rsp_data;
    logic     bse_isu_rsp_ready;

    logic     ext_isu_req_valid;
    ISU_LSU_t ext_isu_req_data;
    logic     ext_isu_req_ready;
    logic     ext_isu_rsp_valid;
    WBU_t     ext_isu_rsp_data;
    logic     ext_isu_rsp_ready;

    logic     urt_isu_req_valid;
    ISU_LSU_t urt_isu_req_data;
    logic     urt_isu_req_ready;
    logic     urt_isu_rsp_valid;
    WBU_t     urt_isu_rsp_data;
    logic     urt_isu_rsp_ready;

`ifdef SIMU
    logic bse_trace_store_done;
    logic ext_trace_store_done;
    logic urt_trace_store_done;
`endif

    BSE u_BSE (
        .clk,
        .rst,
          .base_ram_data   (base_ram_data),
          .base_ram_addr   (base_ram_addr),
          .base_ram_be_n   (base_ram_be_n),
          .base_ram_ce_n   (base_ram_ce_n),
          .base_ram_oe_n   (base_ram_oe_n),
          .base_ram_we_n   (base_ram_we_n),
          .IFU_RAM_valid   (bse_ifu_req_valid),
          .IFU_RAM_data    (bse_ifu_req_data),
          .RAM_IFU_ready   (bse_ifu_req_ready),
          .RAM_IFU_valid   (bse_ifu_rsp_valid),
          .RAM_IFU_data    (bse_ifu_rsp_data),
          .IFU_RAM_ready   (bse_ifu_rsp_ready),
          .ISU_RAM_valid   (bse_isu_req_valid),
          .ISU_RAM_data    (bse_isu_req_data),
          .RAM_ISU_ready   (bse_isu_req_ready),
          .RAM_ISU_valid   (bse_isu_rsp_valid),
          .RAM_ISU_data    (bse_isu_rsp_data),
          .ISU_RAM_ready   (bse_isu_rsp_ready)
`ifdef SIMU,
          .trace_isu_valid (trace_bse_valid)
        , .trace_store_done(bse_trace_store_done)
        , .trace_commit    (trace_bse_commit)
`endif
    );

    EXT u_EXT (
        .clk,
        .rst,
          .ext_ram_data    (ext_ram_data),
          .ext_ram_addr    (ext_ram_addr),
          .ext_ram_be_n    (ext_ram_be_n),
          .ext_ram_ce_n    (ext_ram_ce_n),
          .ext_ram_oe_n    (ext_ram_oe_n),
          .ext_ram_we_n    (ext_ram_we_n),
          .IFU_RAM_valid   (ext_ifu_req_valid),
          .IFU_RAM_data    (ext_ifu_req_data),
          .RAM_IFU_ready   (ext_ifu_req_ready),
          .RAM_IFU_valid   (ext_ifu_rsp_valid),
          .RAM_IFU_data    (ext_ifu_rsp_data),
          .IFU_RAM_ready   (ext_ifu_rsp_ready),
          .ISU_RAM_valid   (ext_isu_req_valid),
          .ISU_RAM_data    (ext_isu_req_data),
          .RAM_ISU_ready   (ext_isu_req_ready),
          .RAM_ISU_valid   (ext_isu_rsp_valid),
          .RAM_ISU_data    (ext_isu_rsp_data),
          .ISU_RAM_ready   (ext_isu_rsp_ready)
`ifdef SIMU,
          .trace_isu_valid (trace_ext_valid)
        , .trace_store_done(ext_trace_store_done)
        , .trace_commit    (trace_ext_commit)
`endif
    );

    URT u_URT (
        .clk,
        .rst,
          .ISU_URT_valid   (urt_isu_req_valid),
          .ISU_URT_data    (urt_isu_req_data),
          .URT_ISU_ready   (urt_isu_req_ready),
          .URT_ISU_valid   (urt_isu_rsp_valid),
          .URT_ISU_data    (urt_isu_rsp_data),
          .ISU_URT_ready   (urt_isu_rsp_ready),
          .txd             (txd),
          .rxd             (rxd)
`ifdef SIMU,
          .trace_isu_valid (trace_urt_valid)
        , .trace_store_done(urt_trace_store_done)
        , .trace_commit    (trace_urt_commit)
`endif
    );

    // Requests are routed by address domain.  Each controller arbitrates its
    // own IFU/ISU inputs, so BaseRAM and ExtRAM can be active simultaneously.
    always_comb begin
        bse_ifu_req_valid = IFU_LSU_valid && ifu_is_base;
        bse_ifu_req_data  = IFU_LSU_data;
        ext_ifu_req_valid = IFU_LSU_valid && ifu_is_ext;
        ext_ifu_req_data  = IFU_LSU_data;
        LSU_IFU_ready     = (ifu_is_base && bse_ifu_req_ready) || (ifu_is_ext && ext_ifu_req_ready);

        bse_isu_req_valid = reg_valid && isu_is_base;
        bse_isu_req_data = reg_data;
        ext_isu_req_valid = reg_valid && isu_is_ext;
        ext_isu_req_data = reg_data;
        urt_isu_req_valid = reg_valid && isu_is_uart;
        urt_isu_req_data = reg_data;
        lsu_isu_out_ready = (isu_is_base && bse_isu_req_ready) || (isu_is_ext && ext_isu_req_ready) ||
            (isu_is_uart && urt_isu_req_ready);
        LSU_ISU_ready = !skid_valid;
    end

`ifdef SIMU
    always_comb begin
        commit_valid_bse = 1'b0;
        commit_bse       = '0;
        commit_valid_ext = 1'b0;
        commit_ext       = '0;
        commit_valid_urt = 1'b0;
        commit_urt       = '0;

        // RAM stores complete at the end of the physical SRAM cycle. Reads
        // retire later through WBU after their response has propagated back.
        if (bse_trace_store_done) begin
            commit_valid_bse = 1'b1;
            commit_bse       = trace_bse_commit;
        end
        if (ext_trace_store_done) begin
            commit_valid_ext = 1'b1;
            commit_ext       = trace_ext_commit;
        end
        if (urt_trace_store_done) begin
            commit_valid_urt = 1'b1;
            commit_urt       = trace_urt_commit;
        end

        trace_in_valid  = reg_valid;
        trace_in_data   = reg_data;
        trace_skd_valid = skid_valid;
        trace_skd_data  = skid_data;
    end
`endif

    // IFU responses are ordered at this single mux.  A non-selected response
    // keeps valid asserted in its controller until the mux accepts it.
    always_comb begin
        LSU_IFU_valid     = bse_ifu_rsp_valid || ext_ifu_rsp_valid;
        LSU_IFU_data      = bse_ifu_rsp_valid ? bse_ifu_rsp_data : ext_ifu_rsp_data;
        bse_ifu_rsp_ready = IFU_LSU_ready;
        ext_ifu_rsp_ready = IFU_LSU_ready && !bse_ifu_rsp_valid;
    end

    // WBU is a single response stream.  The selected source receives ready;
    // all other sources retain their response until a later cycle.
    always_comb begin
        LSU_WBU_valid = bse_isu_rsp_valid || ext_isu_rsp_valid || urt_isu_rsp_valid;
        LSU_WBU_data = bse_isu_rsp_valid ? bse_isu_rsp_data : ext_isu_rsp_valid ? ext_isu_rsp_data : urt_isu_rsp_data;
        bse_isu_rsp_ready = WBU_LSU_ready;
        ext_isu_rsp_ready = WBU_LSU_ready && !bse_isu_rsp_valid;
        urt_isu_rsp_ready = WBU_LSU_ready && !bse_isu_rsp_valid && !ext_isu_rsp_valid;
    end

endmodule
