`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module CPU (
    input logic clk,
    input logic rst,

    // BaseRAM physical interface
    output logic      BSE_RAM_valid,
    output addr_sub_t BSE_RAM_addr,
    output logic      BSE_RAM_wen,
    output data_t     BSE_RAM_wdata,
    output strb_t     BSE_RAM_strb,
    input  data_t     BSE_RAM_rdata,

    // ExtRAM physical interface
    output logic      EXT_RAM_valid,
    output addr_sub_t EXT_RAM_addr,
    output logic      EXT_RAM_wen,
    output data_t     EXT_RAM_wdata,
    output strb_t     EXT_RAM_strb,
    input  data_t     EXT_RAM_rdata,

`ifdef SIMU
    output logic commit_valid_bse,
    output Commit_t commit_bse,
    output logic commit_valid_ext,
    output Commit_t commit_ext,
    output logic commit_valid_urt,
    output Commit_t commit_urt,
    output logic commit_valid_nul,
    output Commit_t commit_nul,
    output logic commit_valid_wbu,
    output Commit_t commit_wbu,
`endif

    // UART pins
    output logic Tx,
    input  logic Rx,

    output logic [15:0] leds,
    output logic [7:0]  dpy0,
    output logic [7:0]  dpy1
);

    //==========================================================================
    // IFU <-> ISU, and registered ISU redirect <-> IFU
    //==========================================================================

    logic     ifu_isu_core_valid;
    IFU_ISU_t ifu_isu_core_data;
    logic     ifu_isu_core_ready;
    logic     ifu_isu_valid;
    IFU_ISU_t ifu_isu_data;
    logic     isu_ifu_ready;

    logic    isu_redirect_valid;
    BUS_PC_t isu_redirect_data;
    logic    redirect_valid_q;
    BUS_PC_t redirect_data_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            redirect_valid_q <= 1'b0;
            redirect_data_q  <= '0;
        end
        else begin
            redirect_valid_q <= isu_redirect_valid;
            redirect_data_q  <= isu_redirect_data;
        end
    end

    SKD #(.T(IFU_ISU_t)) u_skd_ifu_isu (
        .clk      (clk),
        .rst      (rst),
        .flu      (redirect_valid_q),
        .in_valid (ifu_isu_core_valid),
        .in_data  (ifu_isu_core_data),
        .in_ready (ifu_isu_core_ready),
        .out_valid(ifu_isu_valid),
        .out_data (ifu_isu_data),
        .out_ready(isu_ifu_ready)
    );

    //==========================================================================
    // IFU memory ports and RAM instances
    //==========================================================================

    logic     ifu_bse_req_valid;
    MEM_req_t ifu_bse_req_data;
    logic     ifu_bse_req_ready;
    logic     bse_ifu_rsp_valid;
    MEM_rsp_t bse_ifu_rsp_data;
    logic     ifu_bse_rsp_ready;

    logic     ifu_ext_req_valid;
    MEM_req_t ifu_ext_req_data;
    logic     ifu_ext_req_ready;
    logic     ext_ifu_rsp_valid;
    MEM_rsp_t ext_ifu_rsp_data;
    logic     ifu_ext_rsp_ready;

    //==========================================================================
    // ISU ALU and MUL paths
    //==========================================================================

    logic   isu_alu_valid;
    GPR_W_t isu_alu_data;
    logic   isu_alu_ready;
    logic   alu_isu_valid;
    GPR_W_t alu_isu_data;
    logic   alu_isu_ready;

    SKD #(.T(GPR_W_t)) u_skd_isu_alu (
        .clk      (clk),
        .rst      (rst),
        .flu      (1'b0),
        .in_valid (isu_alu_valid),
        .in_data  (isu_alu_data),
        .in_ready (isu_alu_ready),
        .out_valid(alu_isu_valid),
        .out_data (alu_isu_data),
        .out_ready(alu_isu_ready)
    );

    logic     isu_mul_valid;
    ISU_MUL_t isu_mul_data;
    logic     isu_mul_ready;
    logic     mul_isu_raw_valid;
    GPR_W_t   mul_isu_raw_data;
    logic     mul_isu_raw_ready;
    logic     mul_isu_valid;
    GPR_W_t   mul_isu_data;
    logic     mul_isu_ready;

    MUL u_mul (
        .clk          (clk),
        .rst          (rst),
        .IDU_MUL_valid(isu_mul_valid),
        .IDU_MUL_data (isu_mul_data),
        .MUL_IDU_ready(isu_mul_ready),
        .MUL_WBU_valid(mul_isu_raw_valid),
        .MUL_WBU_data (mul_isu_raw_data),
        .WBU_MUL_ready(mul_isu_raw_ready)
    );

    SKD #(.T(GPR_W_t)) u_skd_mul_isu (
        .clk      (clk),
        .rst      (rst),
        .flu      (1'b0),
        .in_valid (mul_isu_raw_valid),
        .in_data  (mul_isu_raw_data),
        .in_ready (mul_isu_raw_ready),
        .out_valid(mul_isu_valid),
        .out_data (mul_isu_data),
        .out_ready(mul_isu_ready)
    );

    //==========================================================================
    // ISU <-> BaseRAM
    //==========================================================================

    logic     isu_bse_req_valid;
    MEM_req_t isu_bse_req_data;
    logic     isu_bse_req_ready;
    logic     bse_isu_mem_valid;
    MEM_rsp_t bse_isu_mem_data;
    logic     bse_isu_mem_ready;
    GPR_W_t   bse_isu_raw_data;
    logic     bse_isu_valid;
    GPR_W_t   bse_isu_data;
    logic     isu_bse_ready;

    //==========================================================================
    // ISU <-> ExtRAM
    //==========================================================================

    logic     isu_ext_req_valid;
    MEM_req_t isu_ext_req_data;
    logic     isu_ext_req_ready;
    logic     ext_isu_mem_valid;
    MEM_rsp_t ext_isu_mem_data;
    logic     ext_isu_mem_ready;
    GPR_W_t   ext_isu_raw_data;
    logic     ext_isu_valid;
    GPR_W_t   ext_isu_data;
    logic     isu_ext_ready;

    //==========================================================================
    // ISU <-> UART
    //==========================================================================

    logic     isu_urt_req_valid;
    MEM_req_t isu_urt_req_data;
    logic     isu_urt_req_ready;
    logic     urt_isu_raw_valid;
    GPR_W_t   urt_isu_raw_data;
    logic     urt_isu_raw_ready;
    logic     urt_isu_valid;
    GPR_W_t   urt_isu_data;
    logic     isu_urt_ready;

    // RAM returns a memory response; the ISU writeback input carries the
    // same payload as a GPR writeback record.
    always_comb begin
        bse_isu_raw_data        = '0;
        bse_isu_raw_data.rd     = bse_isu_mem_data.extra;
        bse_isu_raw_data.data   = bse_isu_mem_data.rdata;
        ext_isu_raw_data        = '0;
        ext_isu_raw_data.rd     = ext_isu_mem_data.extra;
        ext_isu_raw_data.data   = ext_isu_mem_data.rdata;
`ifdef SIMU
        bse_isu_raw_data.Commit = bse_isu_mem_data.Commit;
        ext_isu_raw_data.Commit = ext_isu_mem_data.Commit;
`endif
    end

    RAM u_bse_ram (
        .clk          (clk),
        .rst          (rst),
        .RAM_valid    (BSE_RAM_valid),
        .RAM_addr     (BSE_RAM_addr),
        .RAM_wen      (BSE_RAM_wen),
        .RAM_wdata    (BSE_RAM_wdata),
        .RAM_strb     (BSE_RAM_strb),
        .RAM_rdata    (BSE_RAM_rdata),
        .IFU_RAM_valid(ifu_bse_req_valid),
        .IFU_RAM_data (ifu_bse_req_data),
        .RAM_IFU_ready(ifu_bse_req_ready),
        .RAM_IFU_valid(bse_ifu_rsp_valid),
        .RAM_IFU_data (bse_ifu_rsp_data),
        .IFU_RAM_ready(ifu_bse_rsp_ready),
        .ISU_RAM_valid(isu_bse_req_valid),
        .ISU_RAM_data (isu_bse_req_data),
        .RAM_ISU_ready(isu_bse_req_ready),
        .RAM_ISU_valid(bse_isu_mem_valid),
        .RAM_ISU_data (bse_isu_mem_data),
        .ISU_RAM_ready(bse_isu_mem_ready)
    );

    RAM u_ext_ram (
        .clk          (clk),
        .rst          (rst),
        .RAM_valid    (EXT_RAM_valid),
        .RAM_addr     (EXT_RAM_addr),
        .RAM_wen      (EXT_RAM_wen),
        .RAM_wdata    (EXT_RAM_wdata),
        .RAM_strb     (EXT_RAM_strb),
        .RAM_rdata    (EXT_RAM_rdata),
        .IFU_RAM_valid(ifu_ext_req_valid),
        .IFU_RAM_data (ifu_ext_req_data),
        .RAM_IFU_ready(ifu_ext_req_ready),
        .RAM_IFU_valid(ext_ifu_rsp_valid),
        .RAM_IFU_data (ext_ifu_rsp_data),
        .IFU_RAM_ready(ifu_ext_rsp_ready),
        .ISU_RAM_valid(isu_ext_req_valid),
        .ISU_RAM_data (isu_ext_req_data),
        .RAM_ISU_ready(isu_ext_req_ready),
        .RAM_ISU_valid(ext_isu_mem_valid),
        .RAM_ISU_data (ext_isu_mem_data),
        .ISU_RAM_ready(ext_isu_mem_ready)
    );

    SKD #(.T(GPR_W_t)) u_skd_bse_isu (
        .clk      (clk),
        .rst      (rst),
        .flu      (1'b0),
        .in_valid (bse_isu_mem_valid),
        .in_data  (bse_isu_raw_data),
        .in_ready (bse_isu_mem_ready),
        .out_valid(bse_isu_valid),
        .out_data (bse_isu_data),
        .out_ready(isu_bse_ready)
    );

    SKD #(.T(GPR_W_t)) u_skd_ext_isu (
        .clk      (clk),
        .rst      (rst),
        .flu      (1'b0),
        .in_valid (ext_isu_mem_valid),
        .in_data  (ext_isu_raw_data),
        .in_ready (ext_isu_mem_ready),
        .out_valid(ext_isu_valid),
        .out_data (ext_isu_data),
        .out_ready(isu_ext_ready)
    );

    URT u_urt (
        .clk          (clk),
        .rst          (rst),
        .Tx           (Tx),
        .Rx           (Rx),
        .ISU_URT_valid(isu_urt_req_valid),
        .ISU_URT_data (isu_urt_req_data),
        .URT_ISU_ready(isu_urt_req_ready),
        .URT_ISU_valid(urt_isu_raw_valid),
        .URT_ISU_data (urt_isu_raw_data),
        .ISU_URT_ready(urt_isu_raw_ready),
        .leds         (leds),
        .dpy0         (dpy0),
        .dpy1         (dpy1)
    );

    SKD #(.T(GPR_W_t)) u_skd_urt_isu (
        .clk      (clk),
        .rst      (rst),
        .flu      (1'b0),
        .in_valid (urt_isu_raw_valid),
        .in_data  (urt_isu_raw_data),
        .in_ready (urt_isu_raw_ready),
        .out_valid(urt_isu_valid),
        .out_data (urt_isu_data),
        .out_ready(isu_urt_ready)
    );

    IFU u_ifu (
        .clk          (clk),
        .rst          (rst),
        .ISU_IFU_valid(redirect_valid_q),
        .ISU_IFU_data (redirect_data_q),
        .IFU_ISU_valid(ifu_isu_core_valid),
        .IFU_ISU_data (ifu_isu_core_data),
        .ISU_IFU_ready(ifu_isu_core_ready),
        .IFU_BSE_valid(ifu_bse_req_valid),
        .IFU_BSE_data (ifu_bse_req_data),
        .BSE_IFU_ready(ifu_bse_req_ready),
        .BSE_IFU_valid(bse_ifu_rsp_valid),
        .BSE_IFU_data (bse_ifu_rsp_data),
        .IFU_BSE_ready(ifu_bse_rsp_ready),
        .IFU_EXT_valid(ifu_ext_req_valid),
        .IFU_EXT_data (ifu_ext_req_data),
        .EXT_IFU_ready(ifu_ext_req_ready),
        .EXT_IFU_valid(ext_ifu_rsp_valid),
        .EXT_IFU_data (ext_ifu_rsp_data),
        .IFU_EXT_ready(ifu_ext_rsp_ready)
    );

    ISU u_isu (
        .clk          (clk),
        .rst          (rst),
        .IFU_ISU_valid(ifu_isu_valid),
        .IFU_ISU_data (ifu_isu_data),
        .ISU_IFU_ready(isu_ifu_ready),
        .ISU_IFU_valid(isu_redirect_valid),
        .ISU_IFU_data (isu_redirect_data),
        .ISU_SKD_valid(isu_alu_valid),
        .ISU_SKD_data (isu_alu_data),
        .SKD_ISU_ready(isu_alu_ready),
        .SKD_ISU_valid(alu_isu_valid),
        .SKD_ISU_data (alu_isu_data),
        .ISU_SKD_ready(alu_isu_ready),
        .ISU_MUL_valid(isu_mul_valid),
        .ISU_MUL_data (isu_mul_data),
        .MUL_ISU_ready(isu_mul_ready),
        .MUL_ISU_valid(mul_isu_valid),
        .MUL_ISU_data (mul_isu_data),
        .ISU_MUL_ready(mul_isu_ready),
        .ISU_BSE_valid(isu_bse_req_valid),
        .ISU_BSE_data (isu_bse_req_data),
        .BSE_ISU_ready(isu_bse_req_ready),
        .BSE_ISU_valid(bse_isu_valid),
        .BSE_ISU_data (bse_isu_data),
        .ISU_BSE_ready(isu_bse_ready),
        .ISU_EXT_valid(isu_ext_req_valid),
        .ISU_EXT_data (isu_ext_req_data),
        .EXT_ISU_ready(isu_ext_req_ready),
        .EXT_ISU_valid(ext_isu_valid),
        .EXT_ISU_data (ext_isu_data),
        .ISU_EXT_ready(isu_ext_ready),
        .ISU_URT_valid(isu_urt_req_valid),
        .ISU_URT_data (isu_urt_req_data),
        .URT_ISU_ready(isu_urt_req_ready),
        .URT_ISU_valid(urt_isu_valid),
        .URT_ISU_data (urt_isu_data),
        .ISU_URT_ready(isu_urt_ready)
    );

`ifdef SIMU
    // Separate completion wires keep the physical source visible to the
    // checker. RAM/UART reads are reported only through WBU; BSE/EXT/URT
    // therefore represent write handshakes here.
    always_comb begin
        commit_valid_bse = u_isu.shake_LSU && u_isu.FU_BSE &&
                           u_isu.ISU_MEM_data.wen;
        commit_bse       = u_isu.ISU_MEM_data.Commit;
        commit_valid_ext = u_isu.shake_LSU && u_isu.FU_EXT &&
                           u_isu.ISU_MEM_data.wen;
        commit_ext       = u_isu.ISU_MEM_data.Commit;
        commit_valid_urt = u_isu.shake_LSU && u_isu.FU_URT &&
                           u_isu.ISU_MEM_data.wen;
        commit_urt       = u_isu.ISU_MEM_data.Commit;
        commit_valid_nul = u_isu.shake_NUL;
        commit_nul       = u_isu.Commit;
        commit_valid_wbu = u_isu.WBU_valid;
        commit_wbu       = u_isu.WBU_Commit;
    end
`endif

endmodule
