`include "CFG.svh"
`include "BUS.svh"

import BUS::*;
import CFG::*;

module CPU (
    input logic clk,
    input logic rst,

    // BaseRAM physical interface
    inout  wire [31:0] base_ram_data,
    output wire [19:0] base_ram_addr,
    output wire [ 3:0] base_ram_be_n,
    output wire        base_ram_ce_n,
    output wire        base_ram_oe_n,
    output wire        base_ram_we_n,

    // ExtRAM physical interface
    inout  wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [ 3:0] ext_ram_be_n,
    output wire        ext_ram_ce_n,
    output wire        ext_ram_oe_n,
    output wire        ext_ram_we_n,

    // UART and board diagnostics are driven by the direct URT unit.
    output wire        txd,
    input  wire        rxd
`ifdef SIMU
    , output logic     commit_valid_bse
    , output Commit_t  commit_bse
    , output logic     commit_valid_ext
    , output Commit_t  commit_ext
    , output logic     commit_valid_urt
    , output Commit_t  commit_urt
    , output logic     commit_valid_nul
    , output Commit_t  commit_nul
    , output logic     commit_valid_wbu
    , output Commit_t  commit_wbu
    , output KonataLane_t konata_lanes [0:KONATA_LANE_COUNT-1]
    , output logic       konata_flush_valid
    , output logic [31:0] konata_flush_cntr
`endif
);

    // Instruction-memory streams remain separate from the three data units.
    logic     ifu_lsu_raw_valid;
    IFU_LSU_t ifu_lsu_raw_data;
    logic     ifu_lsu_raw_ready;
    logic     IFU_LSU_valid;
    IFU_LSU_t IFU_LSU_data;
    logic     LSU_IFU_ready;
    logic     lsu_ifu_raw_valid;
    LSU_IFU_t lsu_ifu_raw_data;
    logic     lsu_ifu_raw_ready;
    logic     LSU_IFU_valid;
    LSU_IFU_t LSU_IFU_data;
    logic     IFU_LSU_ready;
    logic     isu_bse_raw_valid;
    ISU_LSU_t isu_bse_raw_data;
    logic     isu_bse_raw_ready;
    logic     ISU_BSE_valid;
    ISU_LSU_t ISU_BSE_data;
    logic     BSE_ISU_ready;
    logic     isu_ext_raw_valid;
    ISU_LSU_t isu_ext_raw_data;
    logic     isu_ext_raw_ready;
    logic     ISU_EXT_valid;
    ISU_LSU_t ISU_EXT_data;
    logic     EXT_ISU_ready;
    logic     isu_urt_raw_valid;
    ISU_LSU_t isu_urt_raw_data;
    logic     isu_urt_raw_ready;
    logic     ISU_URT_valid;
    ISU_LSU_t ISU_URT_data;
    logic     URT_ISU_ready;
    logic     lsu_wbu_raw_valid;
    WBU_t     lsu_wbu_raw_data;
    logic     lsu_wbu_raw_ready;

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
    logic     bse_wbu_valid;
    WBU_t     bse_wbu_data;
    logic     bse_wbu_ready;
    logic     ext_wbu_valid;
    WBU_t     ext_wbu_data;
    logic     ext_wbu_ready;
    logic     urt_wbu_valid;
    WBU_t     urt_wbu_data;
    logic     urt_wbu_ready;
    logic     core_wbu_valid;
    WBU_t     core_wbu_data;
    logic     core_wbu_ready;
    logic     bse_ram_valid;
    addr_sub_t bse_ram_addr;
    logic     bse_ram_wen;
    data_t    bse_ram_wdata;
    strb_t    bse_ram_be_n;
    logic     ext_ram_valid;
    addr_sub_t ext_ram_addr_i;
    logic     ext_ram_wen;
    data_t    ext_ram_wdata;
    strb_t    ext_ram_be_n_i;

    logic     ifu_isu_core_valid;
    IFU_ISU_t ifu_isu_core_data;
    logic     ifu_isu_core_ready;
    logic     ifu_isu_valid;
    IFU_ISU_t ifu_isu_data;
    logic     isu_ifu_ready;

    logic     bju_ifu_raw_valid;
    BJU_IFU_t bju_ifu_raw_data;
    logic     bju_ifu_valid;
    BJU_IFU_t bju_ifu_data;

    logic     isu_alu_raw_valid;
    ISU_ALU_t isu_alu_raw_data;
    logic     isu_alu_raw_ready;
    logic     isu_alu_valid;
    ISU_ALU_t isu_alu_data;
    logic     alu_isu_ready;
    logic     alu_wbu_raw_valid;
    WBU_t     alu_wbu_raw_data;
    logic     alu_wbu_raw_ready;
`ifdef SIMU
    logic    alu_trace_valid;
    Commit_t alu_trace_commit;
`endif

    logic     isu_mul_raw_valid;
    ISU_MUL_t isu_mul_raw_data;
    logic     isu_mul_raw_ready;
    logic     isu_mul_valid;
    ISU_MUL_t isu_mul_data;
    logic     mul_isu_ready;
    logic     mul_wbu_raw_valid;
    WBU_t     mul_wbu_raw_data;
    logic     mul_wbu_raw_ready;

    logic wbu_isu_valid;
    WBU_t wbu_isu_data;
    logic wbu_isu_raw_valid;
    WBU_t wbu_isu_raw_data;
    logic wbu_isu_raw_ready;
    logic isu_wbu_ready;

`ifdef SIMU
    logic wbu_isu_skd_valid;
    WBU_t wbu_isu_skd_data;
    logic    lsu_commit_valid_bse;
    Commit_t lsu_commit_bse;
    logic    lsu_commit_valid_ext;
    Commit_t lsu_commit_ext;
    logic    lsu_commit_valid_urt;
    Commit_t lsu_commit_urt;

    logic    trace_bse_valid;
    Commit_t trace_bse_commit;
    logic    trace_ext_valid;
    Commit_t trace_ext_commit;
    logic    trace_urt_valid;
    Commit_t trace_urt_commit;

    logic     ifu_isu_skd_valid;
    IFU_ISU_t ifu_isu_skd_data;
    logic     ifu_lsu_skd_unused_valid;
    IFU_LSU_t ifu_lsu_skd_unused_data;
    logic     lsu_ifu_skd_unused_valid;
    LSU_IFU_t lsu_ifu_skd_unused_data;
    logic     isu_alu_skd_valid;
    ISU_ALU_t isu_alu_skd_data;
    logic     isu_mul_skd_valid;
    ISU_MUL_t isu_mul_skd_data;
    logic     isu_bse_skd_valid;
    ISU_LSU_t isu_bse_skd_data;
    logic     isu_ext_skd_valid;
    ISU_LSU_t isu_ext_skd_data;
    logic     isu_urt_skd_valid;
    ISU_LSU_t isu_urt_skd_data;
    logic    mul_s0_trace_valid;
    Commit_t mul_s0_trace_commit;
    logic    mul_s1_trace_valid;
    Commit_t mul_s1_trace_commit;
`endif

    // Redirect is registered before it reaches IFU.  The same registered
    // valid flushes the IFU-to-ISU skid buffer, discarding the fall-through
    // instruction fetched from the pre-redirect PC.
    always_ff @(posedge clk) begin
        if (rst) begin
            bju_ifu_valid <= 1'b0;
            bju_ifu_data  <= '0;
        end
        else begin
            bju_ifu_valid <= bju_ifu_raw_valid;
            bju_ifu_data  <= bju_ifu_raw_data;
        end
    end

    SKD #(.T(IFU_ISU_t)) u_skd_ifu_isu (
        .clk,
        .rst,
        .flu      (bju_ifu_valid),
        .in_valid (ifu_isu_core_valid),
        .in_data  (ifu_isu_core_data),
        .in_ready (ifu_isu_core_ready),
        .out_valid(ifu_isu_valid),
        .out_data (ifu_isu_data),
        .out_ready(isu_ifu_ready)
`ifdef SIMU
        ,.trace_skd_valid(ifu_isu_skd_valid)
        ,.trace_skd_data (ifu_isu_skd_data)
`endif
    );

    // Keep instruction-memory request and response traffic elastic. The
    // buffers isolate the IFU readiness path from the BSE/EXT selector.
    SKD #(.T(IFU_LSU_t)) u_skd_ifu_lsu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (ifu_lsu_raw_valid),
        .in_data  (ifu_lsu_raw_data),
        .in_ready (ifu_lsu_raw_ready),
        .out_valid(IFU_LSU_valid),
        .out_data (IFU_LSU_data),
        .out_ready(LSU_IFU_ready)
`ifdef SIMU
        ,.trace_skd_valid(ifu_lsu_skd_unused_valid)
        ,.trace_skd_data (ifu_lsu_skd_unused_data)
`endif
    );

    SKD #(.T(LSU_IFU_t)) u_skd_lsu_ifu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (lsu_ifu_raw_valid),
        .in_data  (lsu_ifu_raw_data),
        .in_ready (lsu_ifu_raw_ready),
        .out_valid(LSU_IFU_valid),
        .out_data (LSU_IFU_data),
        .out_ready(IFU_LSU_ready)
`ifdef SIMU
        ,.trace_skd_valid(lsu_ifu_skd_unused_valid)
        ,.trace_skd_data (lsu_ifu_skd_unused_data)
`endif
    );

    SKD #(.T(ISU_LSU_t)) u_skd_isu_bse (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (isu_bse_raw_valid),
        .in_data  (isu_bse_raw_data),
        .in_ready (isu_bse_raw_ready),
        .out_valid(ISU_BSE_valid),
        .out_data (ISU_BSE_data),
        .out_ready(BSE_ISU_ready)
`ifdef SIMU
        ,.trace_skd_valid(isu_bse_skd_valid)
        ,.trace_skd_data (isu_bse_skd_data)
`endif
    );

    SKD #(.T(ISU_LSU_t)) u_skd_isu_ext (
        .clk, .rst, .flu(1'b0),
        .in_valid(isu_ext_raw_valid), .in_data(isu_ext_raw_data),
        .in_ready(isu_ext_raw_ready), .out_valid(ISU_EXT_valid),
        .out_data(ISU_EXT_data), .out_ready(EXT_ISU_ready)
`ifdef SIMU
        ,.trace_skd_valid(isu_ext_skd_valid)
        ,.trace_skd_data (isu_ext_skd_data)
`endif
    );

    SKD #(.T(ISU_LSU_t)) u_skd_isu_urt (
        .clk, .rst, .flu(1'b0),
        .in_valid(isu_urt_raw_valid), .in_data(isu_urt_raw_data),
        .in_ready(isu_urt_raw_ready), .out_valid(ISU_URT_valid),
        .out_data(ISU_URT_data), .out_ready(URT_ISU_ready)
`ifdef SIMU
        ,.trace_skd_valid(isu_urt_skd_valid)
        ,.trace_skd_data (isu_urt_skd_data)
`endif
    );

    IFU u_IFU (
        .clk,
        .rst,
        .BJU_IFU_valid (bju_ifu_valid),
        .BJU_IFU_data  (bju_ifu_data),
        .IFU_ISU_valid (ifu_isu_core_valid),
        .IFU_ISU_data  (ifu_isu_core_data),
        .ISU_IFU_ready (ifu_isu_core_ready),
        .IFU_LSU_valid(ifu_lsu_raw_valid),
        .IFU_LSU_data (ifu_lsu_raw_data),
        .LSU_IFU_ready(ifu_lsu_raw_ready),
        .LSU_IFU_valid,
        .LSU_IFU_data,
        .IFU_LSU_ready
    );

    SKD #(.T(ISU_ALU_t)) u_skd_isu_alu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (isu_alu_raw_valid),
        .in_data  (isu_alu_raw_data),
        .in_ready (isu_alu_raw_ready),
        .out_valid(isu_alu_valid),
        .out_data (isu_alu_data),
        .out_ready(alu_isu_ready)
`ifdef SIMU
        ,.trace_skd_valid(isu_alu_skd_valid)
        ,.trace_skd_data (isu_alu_skd_data)
`endif
    );

    ALU u_ALU (
        .ISU_ALU_valid(isu_alu_valid),
        .ISU_ALU_data (isu_alu_data),
        .ALU_ISU_ready(alu_isu_ready),
        .ALU_WBU_valid(alu_wbu_raw_valid),
        .ALU_WBU_data (alu_wbu_raw_data),
        .WBU_ALU_ready(alu_wbu_raw_ready)
`ifdef SIMU
        ,.trace_valid (alu_trace_valid)
        ,.trace_commit(alu_trace_commit)
`endif
    );

    SKD #(.T(ISU_MUL_t)) u_skd_isu_mul (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (isu_mul_raw_valid),
        .in_data  (isu_mul_raw_data),
        .in_ready (isu_mul_raw_ready),
        .out_valid(isu_mul_valid),
        .out_data (isu_mul_data),
        .out_ready(mul_isu_ready)
`ifdef SIMU
        ,.trace_skd_valid(isu_mul_skd_valid)
        ,.trace_skd_data (isu_mul_skd_data)
`endif
    );

    MUL u_MUL (
        .clk,
        .rst,
        .ISU_MUL_valid(isu_mul_valid),
        .ISU_MUL_data (isu_mul_data),
        .MUL_ISU_ready(mul_isu_ready),
        .MUL_WBU_valid(mul_wbu_raw_valid),
        .MUL_WBU_data (mul_wbu_raw_data),
        .WBU_MUL_ready(mul_wbu_raw_ready)
`ifdef SIMU
        ,.trace_s0_valid (mul_s0_trace_valid)
        ,.trace_s0_commit(mul_s0_trace_commit)
        ,.trace_s1_valid (mul_s1_trace_valid)
        ,.trace_s1_commit(mul_s1_trace_commit)
`endif
    );

    WBU u_WBU (
        // Final priority: (EXT > BSE) > (MUL > ALU > URT).
        .LSU_WBU_valid(lsu_wbu_raw_valid),
        .LSU_WBU_data (lsu_wbu_raw_data),
        .WBU_LSU_ready(lsu_wbu_raw_ready),
        .MUL_WBU_valid(core_wbu_valid),
        .MUL_WBU_data (core_wbu_data),
        .WBU_MUL_ready(core_wbu_ready),
        .ALU_WBU_valid(1'b0),
        .ALU_WBU_data ('0),
        .WBU_ALU_ready(),
        .WBU_ISU_ready(wbu_isu_raw_ready),
        .WBU_ISU_valid(wbu_isu_raw_valid),
        .WBU_ISU_data (wbu_isu_raw_data)
    );

    SKD #(.T(WBU_t)) u_skd_wbu_isu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (wbu_isu_raw_valid),
        .in_data  (wbu_isu_raw_data),
        .in_ready (wbu_isu_raw_ready),
`ifdef SIMU
        .trace_skd_valid(wbu_isu_skd_valid),
        .trace_skd_data (wbu_isu_skd_data),
`endif
        .out_valid(wbu_isu_valid),
        .out_data (wbu_isu_data),
        .out_ready(isu_wbu_ready)
    );

    BSE u_BSE (
        .clk, .rst,
        .RAM_valid(bse_ram_valid), .RAM_addr(bse_ram_addr),
        .RAM_wen(bse_ram_wen), .RAM_wdata(bse_ram_wdata),
        .RAM_be_n(bse_ram_be_n), .RAM_rdata(base_ram_data),
        .IFU_RAM_valid(bse_ifu_req_valid), .IFU_RAM_data(bse_ifu_req_data),
        .RAM_IFU_ready(bse_ifu_req_ready), .RAM_IFU_valid(bse_ifu_rsp_valid),
        .RAM_IFU_data(bse_ifu_rsp_data), .IFU_RAM_ready(bse_ifu_rsp_ready),
        .ISU_RAM_valid(ISU_BSE_valid), .ISU_RAM_data(ISU_BSE_data),
        .RAM_ISU_ready(BSE_ISU_ready), .RAM_ISU_valid(bse_wbu_valid),
        .RAM_ISU_data(bse_wbu_data), .ISU_RAM_ready(bse_wbu_ready)
`ifdef SIMU
        ,.trace_isu_valid(trace_bse_valid), .trace_store_done(lsu_commit_valid_bse),
        .trace_commit(trace_bse_commit)
`endif
    );

    EXT u_EXT (
        .clk, .rst,
        .RAM_valid(ext_ram_valid), .RAM_addr(ext_ram_addr_i),
        .RAM_wen(ext_ram_wen), .RAM_wdata(ext_ram_wdata),
        .RAM_be_n(ext_ram_be_n_i), .RAM_rdata(ext_ram_data),
        .IFU_RAM_valid(ext_ifu_req_valid), .IFU_RAM_data(ext_ifu_req_data),
        .RAM_IFU_ready(ext_ifu_req_ready), .RAM_IFU_valid(ext_ifu_rsp_valid),
        .RAM_IFU_data(ext_ifu_rsp_data), .IFU_RAM_ready(ext_ifu_rsp_ready),
        .ISU_RAM_valid(ISU_EXT_valid), .ISU_RAM_data(ISU_EXT_data),
        .RAM_ISU_ready(EXT_ISU_ready), .RAM_ISU_valid(ext_wbu_valid),
        .RAM_ISU_data(ext_wbu_data), .ISU_RAM_ready(ext_wbu_ready)
`ifdef SIMU
        ,.trace_isu_valid(trace_ext_valid), .trace_store_done(lsu_commit_valid_ext),
        .trace_commit(trace_ext_commit)
`endif
    );

    URT u_URT (
        .clk, .rst, .ISU_URT_valid, .ISU_URT_data,
        .URT_ISU_ready, .URT_WBU_valid(urt_wbu_valid),
        .URT_WBU_data(urt_wbu_data), .WBU_URT_ready(urt_wbu_ready),
        .txd, .rxd
`ifdef SIMU
        ,.trace_isu_valid(trace_urt_valid), .trace_store_done(lsu_commit_valid_urt),
        .trace_commit(trace_urt_commit)
`endif
    );

    always_comb begin
        bse_ifu_req_valid = IFU_LSU_valid && !IFU_LSU_data.addr[ADDR_SUB_H+1];
        bse_ifu_req_data  = IFU_LSU_data;
        ext_ifu_req_valid = IFU_LSU_valid && IFU_LSU_data.addr[ADDR_SUB_H+1];
        ext_ifu_req_data  = IFU_LSU_data;
        LSU_IFU_ready = IFU_LSU_data.addr[ADDR_SUB_H+1] ? ext_ifu_req_ready : bse_ifu_req_ready;

        if (bse_ifu_rsp_valid) begin
            lsu_ifu_raw_valid = 1'b1;
            lsu_ifu_raw_data  = bse_ifu_rsp_data;
            bse_ifu_rsp_ready = lsu_ifu_raw_ready;
            ext_ifu_rsp_ready = 1'b0;
        end else begin
            lsu_ifu_raw_valid = ext_ifu_rsp_valid;
            lsu_ifu_raw_data  = ext_ifu_rsp_data;
            bse_ifu_rsp_ready = lsu_ifu_raw_ready;
            ext_ifu_rsp_ready = lsu_ifu_raw_ready;
        end

        // High group: EXT > BSE.
        lsu_wbu_raw_valid = ext_wbu_valid || bse_wbu_valid;
        lsu_wbu_raw_data  = ext_wbu_valid ? ext_wbu_data : bse_wbu_data;
        ext_wbu_ready = lsu_wbu_raw_ready;
        bse_wbu_ready = lsu_wbu_raw_ready && !ext_wbu_valid;

        // Low group: MUL > ALU > URT.
        core_wbu_valid = mul_wbu_raw_valid || alu_wbu_raw_valid || urt_wbu_valid;
        core_wbu_data  = mul_wbu_raw_valid ? mul_wbu_raw_data :
                         alu_wbu_raw_valid ? alu_wbu_raw_data : urt_wbu_data;
        mul_wbu_raw_ready = core_wbu_ready;
        alu_wbu_raw_ready = core_wbu_ready && !mul_wbu_raw_valid;
        urt_wbu_ready = core_wbu_ready && !mul_wbu_raw_valid && !alu_wbu_raw_valid;

`ifdef SIMU
        lsu_commit_bse = trace_bse_commit;
        lsu_commit_ext = trace_ext_commit;
        lsu_commit_urt = trace_urt_commit;
`endif

    end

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

    ISU u_ISU (
        .clk,
        .rst,
        .IFU_ISU_valid (ifu_isu_valid),
        .IFU_ISU_data  (ifu_isu_data),
        .ISU_IFU_ready (isu_ifu_ready),
        .BJU_IFU_valid (bju_ifu_raw_valid),
        .BJU_IFU_data  (bju_ifu_raw_data),
        .ISU_ALU_valid(isu_alu_raw_valid),
        .ISU_ALU_data (isu_alu_raw_data),
        .ALU_ISU_ready(isu_alu_raw_ready),
        .ISU_MUL_valid(isu_mul_raw_valid),
        .ISU_MUL_data (isu_mul_raw_data),
        .MUL_ISU_ready(isu_mul_raw_ready),
        .ISU_BSE_valid(isu_bse_raw_valid),
        .ISU_BSE_data (isu_bse_raw_data),
        .BSE_ISU_ready(isu_bse_raw_ready),
        .ISU_EXT_valid(isu_ext_raw_valid),
        .ISU_EXT_data (isu_ext_raw_data),
        .EXT_ISU_ready(isu_ext_raw_ready),
        .ISU_URT_valid(isu_urt_raw_valid),
        .ISU_URT_data (isu_urt_raw_data),
        .URT_ISU_ready(isu_urt_raw_ready),
        .WBU_ISU_valid(wbu_isu_valid),
        .WBU_ISU_data (wbu_isu_data),
        .ISU_WBU_ready(isu_wbu_ready)
    );

`ifdef SIMU
    // Keep the source-specific completion stream visible to the supervisor
    // testbench. WBU is the architectural completion point for all responses;
    // BSE, EXT, and URT supply the three write-handshake events separately.
    always_comb begin
        commit_valid_bse = lsu_commit_valid_bse;
        commit_bse       = lsu_commit_bse;
        commit_valid_ext = lsu_commit_valid_ext;
        commit_ext       = lsu_commit_ext;
        commit_valid_urt = lsu_commit_valid_urt;
        commit_urt       = lsu_commit_urt;
        commit_valid_nul = 1'b0;
        commit_nul       = '0;
        commit_valid_wbu = wbu_isu_valid;
        commit_wbu       = wbu_isu_data.Commit;

        konata_flush_valid = bju_ifu_valid;
        konata_flush_cntr  = bju_ifu_data.Commit.cntr;

        for (int i = 0; i < KONATA_LANE_COUNT; i = i + 1) begin
            konata_lanes[i] = '0;
        end

        konata_lanes[0] = '{ifu_isu_core_valid, KonataIFU,
                            ifu_isu_core_data.Commit};
        konata_lanes[1] = '{ifu_isu_skd_valid, KonataSKD_IFU_ISU,
                            ifu_isu_skd_data.Commit};
        konata_lanes[2] = '{ifu_isu_valid, KonataISU,
                            ifu_isu_data.Commit};

        konata_lanes[3] = '{alu_trace_valid, KonataALU,
                            alu_trace_commit};
        konata_lanes[4] = '{isu_alu_skd_valid, KonataSKD_ISU_ALU,
                            isu_alu_skd_data.Commit};
        konata_lanes[5] = '{isu_mul_valid, KonataMUL0,
                            isu_mul_data.Commit};
        konata_lanes[6] = '{isu_mul_skd_valid, KonataSKD_ISU_MUL,
                            isu_mul_skd_data.Commit};
        konata_lanes[7] = '{mul_s0_trace_valid, KonataMUL1,
                            mul_s0_trace_commit};
        konata_lanes[8] = '{mul_s1_trace_valid, KonataMUL2,
                             mul_s1_trace_commit};
        konata_lanes[9] = '{ISU_BSE_valid, KonataBSE,
                            ISU_BSE_data.Commit};
        konata_lanes[10] = '{isu_bse_skd_valid, KonataSKD_ISU_BSE,
                             isu_bse_skd_data.Commit};
        konata_lanes[11] = '{ISU_EXT_valid, KonataEXT,
                             ISU_EXT_data.Commit};
        konata_lanes[12] = '{isu_ext_skd_valid, KonataSKD_ISU_EXT,
                             isu_ext_skd_data.Commit};
        konata_lanes[13] = '{ISU_URT_valid, KonataURT,
                             ISU_URT_data.Commit};
        konata_lanes[14] = '{isu_urt_skd_valid, KonataSKD_ISU_URT,
                             isu_urt_skd_data.Commit};

        // The controller trace keeps an operation in its functional-unit
        // stage while its SRAM transaction is active after the input skid.
        konata_lanes[15] = '{trace_bse_valid, KonataBSE,
                             trace_bse_commit};
        konata_lanes[16] = '{trace_ext_valid, KonataEXT,
                             trace_ext_commit};
        konata_lanes[17] = '{trace_urt_valid, KonataURT,
                             trace_urt_commit};

        konata_lanes[18] = '{alu_wbu_raw_valid, KonataREG_ALU_WBU,
                             alu_wbu_raw_data.Commit};
        konata_lanes[19] = '{mul_wbu_raw_valid, KonataREG_MUL_WBU,
                             mul_wbu_raw_data.Commit};
        konata_lanes[20] = '{bse_wbu_valid, KonataREG_BSE_WBU,
                             bse_wbu_data.Commit};
        konata_lanes[21] = '{ext_wbu_valid, KonataREG_EXT_WBU,
                             ext_wbu_data.Commit};
        konata_lanes[22] = '{urt_wbu_valid, KonataREG_URT_WBU,
                             urt_wbu_data.Commit};
        // WBU's architectural output is distinct from the FU-to-WBU
        // register entries above. Keep it visible as the UW stage.
        konata_lanes[23] = '{wbu_isu_skd_valid, KonataSKD_WBU_ISU,
                             wbu_isu_skd_data.Commit};
        konata_lanes[24] = '{wbu_isu_valid, KonataWBU,
                             wbu_isu_data.Commit};
    end
`endif

endmodule
