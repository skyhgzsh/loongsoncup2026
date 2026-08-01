`include "CFG.svh"
`include "BUS.svh"

import BUS::*;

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

    // UART and board diagnostics are implemented by the internal LSU.
    output wire        txd,
    input  wire        rxd
);

    // Internal LSU stream connections.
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
    logic     isu_lsu_raw_valid;
    ISU_LSU_t isu_lsu_raw_data;
    logic     isu_lsu_raw_ready;
    logic     ISU_LSU_valid;
    ISU_LSU_t ISU_LSU_data;
    logic     LSU_ISU_ready;
    logic     lsu_wbu_raw_valid;
    WBU_t     lsu_wbu_raw_data;
    logic     lsu_wbu_raw_ready;
    logic     lsu_wbu_valid;
    WBU_t     lsu_wbu_data;
    logic     wbu_lsu_ready;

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

    logic     isu_bju_raw_valid;
    ISU_BJU_t isu_bju_raw_data;
    logic     isu_bju_raw_ready;
    logic     isu_bju_valid;
    ISU_BJU_t isu_bju_data;
    logic     bju_isu_ready;
    logic     bju_wbu_raw_valid;
    WBU_t     bju_wbu_raw_data;
    logic     bju_wbu_raw_ready;
    logic     bju_wbu_valid;
    WBU_t     bju_wbu_data;
    logic     wbu_bju_ready;

    logic     isu_alu_raw_valid;
    ISU_ALU_t isu_alu_raw_data;
    logic     isu_alu_raw_ready;
    logic     isu_alu_valid;
    ISU_ALU_t isu_alu_data;
    logic     alu_isu_ready;
    logic     alu_wbu_raw_valid;
    WBU_t     alu_wbu_raw_data;
    logic     alu_wbu_raw_ready;
    logic     alu_wbu_valid;
    WBU_t     alu_wbu_data;
    logic     wbu_alu_ready;

    logic     isu_mul_raw_valid;
    ISU_MUL_t isu_mul_raw_data;
    logic     isu_mul_raw_ready;
    logic     isu_mul_valid;
    ISU_MUL_t isu_mul_data;
    logic     mul_isu_ready;
    logic     mul_wbu_raw_valid;
    WBU_t     mul_wbu_raw_data;
    logic     mul_wbu_raw_ready;
    logic     mul_wbu_valid;
    WBU_t     mul_wbu_data;
    logic     wbu_mul_ready;

    logic wbu_isu_valid;
    WBU_t wbu_isu_data;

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
    );

    // Keep request and response traffic elastic at the LSU boundary.  The
    // buffers also isolate the IFU/ISU combinational readiness paths from
    // the LSU target decoder.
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
    );

    SKD #(.T(ISU_LSU_t)) u_skd_isu_lsu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (isu_lsu_raw_valid),
        .in_data  (isu_lsu_raw_data),
        .in_ready (isu_lsu_raw_ready),
        .out_valid(ISU_LSU_valid),
        .out_data (ISU_LSU_data),
        .out_ready(LSU_ISU_ready)
    );

    SKD #(.T(WBU_t)) u_skd_lsu_wbu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (lsu_wbu_raw_valid),
        .in_data  (lsu_wbu_raw_data),
        .in_ready (lsu_wbu_raw_ready),
        .out_valid(lsu_wbu_valid),
        .out_data (lsu_wbu_data),
        .out_ready(wbu_lsu_ready)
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

    SKD #(.T(ISU_BJU_t)) u_skd_isu_bju (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (isu_bju_raw_valid),
        .in_data  (isu_bju_raw_data),
        .in_ready (isu_bju_raw_ready),
        .out_valid(isu_bju_valid),
        .out_data (isu_bju_data),
        .out_ready(bju_isu_ready)
    );

    BJU u_BJU (
        .ISU_BJU_valid(isu_bju_valid),
        .ISU_BJU_data (isu_bju_data),
        .BJU_ISU_ready(bju_isu_ready),
        .BJU_WBU_valid(bju_wbu_raw_valid),
        .BJU_WBU_data (bju_wbu_raw_data),
        .WBU_BJU_ready(bju_wbu_raw_ready)
    );

    SKD #(.T(WBU_t)) u_skd_bju_wbu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (bju_wbu_raw_valid),
        .in_data  (bju_wbu_raw_data),
        .in_ready (bju_wbu_raw_ready),
        .out_valid(bju_wbu_valid),
        .out_data (bju_wbu_data),
        .out_ready(wbu_bju_ready)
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
    );

    ALU u_ALU (
        .ISU_ALU_valid(isu_alu_valid),
        .ISU_ALU_data (isu_alu_data),
        .ALU_ISU_ready(alu_isu_ready),
        .ALU_WBU_valid(alu_wbu_raw_valid),
        .ALU_WBU_data (alu_wbu_raw_data),
        .WBU_ALU_ready(alu_wbu_raw_ready)
    );

    SKD #(.T(WBU_t)) u_skd_alu_wbu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (alu_wbu_raw_valid),
        .in_data  (alu_wbu_raw_data),
        .in_ready (alu_wbu_raw_ready),
        .out_valid(alu_wbu_valid),
        .out_data (alu_wbu_data),
        .out_ready(wbu_alu_ready)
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
    );

    SKD #(.T(WBU_t)) u_skd_mul_wbu (
        .clk,
        .rst,
        .flu      (1'b0),
        .in_valid (mul_wbu_raw_valid),
        .in_data  (mul_wbu_raw_data),
        .in_ready (mul_wbu_raw_ready),
        .out_valid(mul_wbu_valid),
        .out_data (mul_wbu_data),
        .out_ready(wbu_mul_ready)
    );

    WBU u_WBU (
        .LSU_WBU_valid(lsu_wbu_valid),
        .LSU_WBU_data (lsu_wbu_data),
        .WBU_LSU_ready(wbu_lsu_ready),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .WBU_MUL_ready(wbu_mul_ready),
        .ALU_WBU_valid(alu_wbu_valid),
        .ALU_WBU_data (alu_wbu_data),
        .WBU_ALU_ready(wbu_alu_ready),
        .BJU_WBU_valid(bju_wbu_valid),
        .BJU_WBU_data (bju_wbu_data),
        .WBU_BJU_ready(wbu_bju_ready),
        .WBU_ISU_valid(wbu_isu_valid),
        .WBU_ISU_data (wbu_isu_data)
    );

    LSU u_LSU (
        .clk,
        .rst,
        .IFU_LSU_valid,
        .IFU_LSU_data,
        .LSU_IFU_ready,
        .LSU_IFU_valid(lsu_ifu_raw_valid),
        .LSU_IFU_data (lsu_ifu_raw_data),
        .IFU_LSU_ready(lsu_ifu_raw_ready),
        .ISU_LSU_valid,
        .ISU_LSU_data,
        .LSU_ISU_ready,
        .LSU_WBU_valid(lsu_wbu_raw_valid),
        .LSU_WBU_data (lsu_wbu_raw_data),
        .WBU_LSU_ready(lsu_wbu_raw_ready),
        .base_ram_data,
        .base_ram_addr,
        .base_ram_be_n,
        .base_ram_ce_n,
        .base_ram_oe_n,
        .base_ram_we_n,
        .ext_ram_data,
        .ext_ram_addr,
        .ext_ram_be_n,
        .ext_ram_ce_n,
        .ext_ram_oe_n,
        .ext_ram_we_n,
        .txd,
        .rxd
    );

    ISU u_ISU (
        .clk,
        .rst,
        .IFU_ISU_valid (ifu_isu_valid),
        .IFU_ISU_data  (ifu_isu_data),
        .ISU_IFU_ready (isu_ifu_ready),
        .BJU_IFU_valid (bju_ifu_raw_valid),
        .BJU_IFU_data  (bju_ifu_raw_data),
        .ISU_BJU_valid(isu_bju_raw_valid),
        .ISU_BJU_data (isu_bju_raw_data),
        .BJU_ISU_ready(isu_bju_raw_ready),
        .ISU_ALU_valid(isu_alu_raw_valid),
        .ISU_ALU_data (isu_alu_raw_data),
        .ALU_ISU_ready(isu_alu_raw_ready),
        .ISU_MUL_valid(isu_mul_raw_valid),
        .ISU_MUL_data (isu_mul_raw_data),
        .MUL_ISU_ready(isu_mul_raw_ready),
        .ISU_LSU_valid(isu_lsu_raw_valid),
        .ISU_LSU_data (isu_lsu_raw_data),
        .LSU_ISU_ready(isu_lsu_raw_ready),
        .WBU_ISU_valid(wbu_isu_valid),
        .WBU_ISU_data (wbu_isu_data)
    );

endmodule
