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

    addr_dom_t isu_dom;
    logic      ifu_is_ext;
    logic      isu_is_ext;
    logic      isu_is_uart;
    logic      isu_is_base;

    always_comb begin
        isu_dom      = ISU_LSU_data.addr[ADDR_DOM_H:ADDR_DOM_L];
        ifu_is_ext   = IFU_LSU_data.addr[ADDR_SUB_H+1];
        isu_is_ext   = isu_dom == EXT_DOM;
        isu_is_uart  = isu_dom == URT_DOM;
        isu_is_base  = isu_dom == BAS_DOM;
    end

    //=========================================================================
    // Independent BaseRAM and ExtRAM controllers
    //=========================================================================

    logic      bse_ram_valid;
    addr_sub_t bse_ram_addr;
    logic      bse_ram_wen;
    data_t     bse_ram_wdata;
    strb_t     bse_ram_be_n;
    data_t     bse_ram_rdata;

    logic      ext_ram_valid;
    addr_sub_t ext_ram_addr_i;
    logic      ext_ram_wen;
    data_t     ext_ram_wdata;
    strb_t     ext_ram_be_n_i;
    data_t     ext_ram_rdata;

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
    Commit_t urt_trace_store_commit;
`endif

    BSE u_BSE (
        .clk,
        .rst,
          .RAM_valid       (bse_ram_valid),
          .RAM_addr        (bse_ram_addr),
          .RAM_wen         (bse_ram_wen),
          .RAM_wdata       (bse_ram_wdata),
          .RAM_be_n        (bse_ram_be_n),
          .RAM_rdata       (bse_ram_rdata),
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
          .RAM_valid       (ext_ram_valid),
          .RAM_addr        (ext_ram_addr_i),
          .RAM_wen         (ext_ram_wen),
          .RAM_wdata       (ext_ram_wdata),
          .RAM_be_n        (ext_ram_be_n_i),
          .RAM_rdata       (ext_ram_rdata),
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
          .ISU_URT_valid(urt_isu_req_valid),
          .ISU_URT_data (urt_isu_req_data),
          .URT_ISU_ready(urt_isu_req_ready),
          .URT_ISU_valid(urt_isu_rsp_valid),
          .URT_ISU_data (urt_isu_rsp_data),
          .ISU_URT_ready(urt_isu_rsp_ready)
`ifdef SIMU,
          .trace_read_valid  (trace_urt_valid)
        , .trace_read_commit (trace_urt_commit)
        , .trace_store_done  (urt_trace_store_done)
        , .trace_store_commit(urt_trace_store_commit)
`endif
        , .txd
        , .rxd
    );

    assign bse_ram_rdata = base_ram_data;
    assign ext_ram_rdata = ext_ram_data;

    // Active-low board controls are derived independently for each RAM.  A
    // controller releases its data bus whenever it is not writing.
    assign base_ram_addr = bse_ram_addr;
    assign base_ram_be_n = bse_ram_be_n;
    assign base_ram_ce_n = !bse_ram_valid;
    assign base_ram_oe_n = !(bse_ram_valid && !bse_ram_wen);
    assign base_ram_we_n = !(bse_ram_valid && bse_ram_wen);
    assign base_ram_data = bse_ram_valid && bse_ram_wen ? bse_ram_wdata : 'z;

    assign ext_ram_addr = ext_ram_addr_i;
    assign ext_ram_be_n = ext_ram_be_n_i;
    assign ext_ram_ce_n = !ext_ram_valid;
    assign ext_ram_oe_n = !(ext_ram_valid && !ext_ram_wen);
    assign ext_ram_we_n = !(ext_ram_valid && ext_ram_wen);
    assign ext_ram_data = ext_ram_valid && ext_ram_wen ? ext_ram_wdata : 'z;

    // Requests are routed by address domain.  Each controller arbitrates its
    // own IFU/ISU inputs, so BaseRAM and ExtRAM can be active simultaneously.
    always_comb begin
        bse_ifu_req_valid = IFU_LSU_valid && !ifu_is_ext;
        bse_ifu_req_data  = IFU_LSU_data;
        ext_ifu_req_valid = IFU_LSU_valid && ifu_is_ext;
        ext_ifu_req_data  = IFU_LSU_data;

        bse_isu_req_valid = ISU_LSU_valid && isu_is_base;
        bse_isu_req_data  = ISU_LSU_data;
        ext_isu_req_valid = ISU_LSU_valid && isu_is_ext;
        ext_isu_req_data  = ISU_LSU_data;
        urt_isu_req_valid = ISU_LSU_valid && isu_is_uart;
        urt_isu_req_data  = ISU_LSU_data;

        LSU_IFU_ready = ifu_is_ext ? ext_ifu_req_ready : bse_ifu_req_ready;

        if (isu_is_uart) begin
            LSU_ISU_ready = urt_isu_req_ready;
        end
        else if (isu_is_ext) begin
            LSU_ISU_ready = ext_isu_req_ready;
        end
        else if (isu_is_base) begin
            LSU_ISU_ready = bse_isu_req_ready;
        end
        else begin
            // Addresses outside the documented BaseRAM/ExtRAM/UART map are
            // outside this LSU's contract.
            LSU_ISU_ready = 1'b0;
        end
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
            commit_urt       = urt_trace_store_commit;
        end
    end
`endif

    // IFU responses are ordered at this single mux.  A non-selected response
    // keeps valid asserted in its controller until the mux accepts it.
    always_comb begin

        if (bse_ifu_rsp_valid) begin
            LSU_IFU_valid     = 1'b1;
            LSU_IFU_data      = bse_ifu_rsp_data;
            bse_ifu_rsp_ready = IFU_LSU_ready;
            ext_ifu_rsp_ready = 0;
        end
        else if (ext_ifu_rsp_valid) begin
            LSU_IFU_valid     = 1'b1;
            LSU_IFU_data      = ext_ifu_rsp_data;
            bse_ifu_rsp_ready = IFU_LSU_ready;
            ext_ifu_rsp_ready = IFU_LSU_ready;
        end
        else begin
            LSU_IFU_valid     = 1'b0;
            LSU_IFU_data      = ext_ifu_rsp_data;
            bse_ifu_rsp_ready = IFU_LSU_ready;
            ext_ifu_rsp_ready = IFU_LSU_ready;
        end
    end

    // WBU is a single response stream.  The selected source receives ready;
    // all other sources retain their response until a later cycle.
    always_comb begin
        if (bse_isu_rsp_valid) begin
            LSU_WBU_valid     = 1'b1;
            LSU_WBU_data      = bse_isu_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = 1'b0;
            urt_isu_rsp_ready = 1'b0;
        end
        else if (ext_isu_rsp_valid) begin
            LSU_WBU_valid     = 1'b1;
            LSU_WBU_data      = ext_isu_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = WBU_LSU_ready;
            urt_isu_rsp_ready = 1'b0;
        end
        else if (urt_isu_rsp_valid) begin
            LSU_WBU_valid     = 1'b1;
            LSU_WBU_data      = urt_isu_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = WBU_LSU_ready;
            urt_isu_rsp_ready = WBU_LSU_ready;
        end
        else begin
            LSU_WBU_valid     = 1'b0;
            LSU_WBU_data      = urt_isu_rsp_data;
            bse_isu_rsp_ready = WBU_LSU_ready;
            ext_isu_rsp_ready = WBU_LSU_ready;
            urt_isu_rsp_ready = WBU_LSU_ready;
        end
    end

endmodule
