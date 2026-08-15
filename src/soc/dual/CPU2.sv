`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue CPU (v2): IFU2 pair fetch -> RAU2 rename -> RFU2 register
// read -> BPU2 two-slot issue -> XIU0 (ALU/BJU/LSU/MUL) + XIU1 (ALU/MUL)
// -> shared MUL and LSU.  Writebacks merge (LSU > MUL > ALU1 > ALU0) into
// a single port for the first integration.
module CPU2 (
    input logic clk,
    input logic rst,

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

    //-----------------------------------------------------------------
    // Front-end / rename / read / issue wiring
    //-----------------------------------------------------------------
    logic     ifu_rru2_valid0;
    IFU_RFU_t ifu_rru2_data0;
    logic     ifu_rru2_valid1;
    IFU_RFU_t ifu_rru2_data1;
    logic     rru2_ifu_ready;
    logic     rru2_ifu_ready1;

    logic     rau_rfu_valid0;
    RAU_RFU_t rau_rfu_data0;
    logic     rau_rfu_valid1;
    RAU_RFU_t rau_rfu_data1;
    logic     rfu_rau_ready0;
    logic     rfu_rau_ready1;

    logic     rfu_bpu_valid0;
    RFU_XIU_t rfu_bpu_data0;
    logic     rfu_bpu_valid1;
    RFU_XIU_t rfu_bpu_data1;
    logic     bpu_rfu_ready;
    logic     bpu_rfu_ready1;
    logic     bpu2_q0_branch;

    logic     ixu0_valid;
    RFU_XIU_t ixu0_data;
    logic     ixu0_ready;
    logic     ixu1_valid;
    RFU_XIU_t ixu1_data;
    logic     ixu1_ready;

    //-----------------------------------------------------------------
    // Execute / writeback
    //-----------------------------------------------------------------
    logic     alu0_wbu_valid;
    WBU_t     alu0_wbu_data;
    logic     wbu_alu0_ready;
    logic     alu1_wbu_valid;
    WBU_t     alu1_wbu_data;
    logic     wbu_alu1_ready;

    logic     mul0_xiu_valid;
    XIU_MUL_t mul0_xiu_data;
    logic     xiu_mul0_ready;
    logic     mul1_xiu_valid;
    XIU_MUL_t mul1_xiu_data;
    logic     xiu_mul1_ready;

    logic     mul_wbu_valid;
    WBU_t     mul_wbu_data;
    logic     xiu_mul_ready;
    logic     wbu_mul_ready;

    logic     xiu0_lsu_valid;
    XIU_LSU_t xiu0_lsu_data;
    logic     lsu_xiu0_ready;
    logic     rfu_lsu_valid;
    RFU_XIU_t rfu_lsu_data;
    logic     lsu_rfu_ready;
    logic     lsu_wbu_valid;
    WBU_t     lsu_wbu_data;
    logic     wbu_lsu_ready;

    logic     ifu_lsu_valid;
    IFU_RAM_t ifu_lsu_data;
    logic     lsu_ifu_ready;
    logic     lsu_ifu_valid;
    RAM_IFU_t lsu_ifu_data;
    logic     ifu_lsu_ready;

    logic     xiu_out_valid;
    XIU_OUT_t xiu_out_data;

    // Flush / branch retire.
    logic flush_bcast;
    logic bju_issued;
    logic flush_req;
    logic branch_retired;
    logic rau_flush_busy;
    logic rau_restore_valid;
    pgr_t rau_restore_prd;

    // Merged writeback (single port for now).
    logic merged_wbu_valid;
    WBU_t merged_wbu_data;
    logic wbu0_ready_any;
    // Serialized view of the two ALU writebacks for LSU's store-data
    // bypass (the single-issue LSU observes one ALU port).
    logic lsu_alu_wbu_valid;
    WBU_t lsu_alu_wbu_data;

    IFU2 u_IFU2 (
        .clk, .rst,
        .XIU_OUT_valid(xiu_out_valid),
        .XIU_OUT_data (xiu_out_data),
        .IFU_LSU_valid(ifu_lsu_valid),
        .IFU_LSU_data (ifu_lsu_data),
        .LSU_IFU_ready(lsu_ifu_ready),
        .LSU_IFU_valid(lsu_ifu_valid),
        .LSU_IFU_data (lsu_ifu_data),
        .IFU_LSU_ready(ifu_lsu_ready),
        .IFU_RRU2_valid0(ifu_rru2_valid0),
        .IFU_RRU2_data0 (ifu_rru2_data0),
        .IFU_RRU2_valid1(ifu_rru2_valid1),
        .IFU_RRU2_data1 (ifu_rru2_data1),
        .RRU2_IFU_ready(rru2_ifu_ready),
        .RRU2_IFU_ready1(rru2_ifu_ready1)
    );

    RAU2 u_RAU2 (
        .clk, .rst,
        .IFU_RRU2_valid0(ifu_rru2_valid0),
        .IFU_RRU2_data0 (ifu_rru2_data0),
        .IFU_RRU2_valid1(ifu_rru2_valid1),
        .IFU_RRU2_data1 (ifu_rru2_data1),
        .RRU2_IFU_ready(rru2_ifu_ready),
        .RRU2_IFU_ready1(rru2_ifu_ready1),
        .RAU_RFU_valid0(rau_rfu_valid0),
        .RAU_RFU_data0 (rau_rfu_data0),
        .RAU_RFU_valid1(rau_rfu_valid1),
        .RAU_RFU_data1 (rau_rfu_data1),
        .RFU_RAU_ready0(rfu_rau_ready0),
        .RFU_RAU_ready1(rfu_rau_ready1),
        .q0_branch(bpu2_q0_branch),
        .WBU_RAU_valid(merged_wbu_valid),
        .WBU_RAU_old(merged_wbu_data.old_wd),
        .flush_req(flush_req),
        .branch_retired(branch_retired),
        .flush_busy(rau_flush_busy),
        .RAU_restore_valid(rau_restore_valid),
        .RAU_restore_prd(rau_restore_prd)
    );

    RFU2 u_RFU2 (
        .clk, .rst,
        .RAU_RFU_valid0(rau_rfu_valid0),
        .RAU_RFU_data0 (rau_rfu_data0),
        .RAU_RFU_valid1(rau_rfu_valid1),
        .RAU_RFU_data1 (rau_rfu_data1),
        .RFU_RAU_ready0(rfu_rau_ready0),
        .RFU_RAU_ready1(rfu_rau_ready1),
        .RFU_BPU_valid0(rfu_bpu_valid0),
        .RFU_BPU_data0 (rfu_bpu_data0),
        .RFU_BPU_valid1(rfu_bpu_valid1),
        .RFU_BPU_data1 (rfu_bpu_data1),
        .BPU_RFU_ready(bpu_rfu_ready),
        .BPU_RFU_ready1(bpu_rfu_ready1),
        .WBU0_valid(merged_wbu_valid),
        .WBU0_data (merged_wbu_data),
        .WBU1_valid(1'b0),
        .WBU1_data ('0),
        .RAU_restore_valid(rau_restore_valid),
        .RAU_restore_prd(rau_restore_prd)
    );

    BPU2 u_BPU2 (
        .clk, .rst,
        .RFU_BPU_valid0(rfu_bpu_valid0),
        .RFU_BPU_data0 (rfu_bpu_data0),
        .RFU_BPU_valid1(rfu_bpu_valid1),
        .RFU_BPU_data1 (rfu_bpu_data1),
        .BPU_RFU_ready(bpu_rfu_ready),
        .BPU_RFU_ready1(bpu_rfu_ready1),
        .q0_branch(bpu2_q0_branch),
        .IXU0_valid(ixu0_valid),
        .IXU0_data (ixu0_data),
        .IXU0_ready(ixu0_ready),
        .IXU1_valid(ixu1_valid),
        .IXU1_data (ixu1_data),
        .IXU1_ready(ixu1_ready),
        .WBU0_valid(alu0_wbu_valid),
        .WBU0_data (alu0_wbu_data),
        .WBU1_valid(alu1_wbu_valid),
        .WBU1_data (alu1_wbu_data),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .LSU_WBU_valid(lsu_wbu_valid),
        .LSU_WBU_data (lsu_wbu_data),
        .flush(flush_bcast)
    );

    XIU u_XIU0 (
        .clk, .rst,
        .RRU_IXU_valid(ixu0_valid),
        .RRU_IXU_data (ixu0_data),
        .IXU_RRU_ready(ixu0_ready),
        .XIU_WBU_valid(alu0_wbu_valid),
        .XIU_WBU_data (alu0_wbu_data),
        .WBU_XIU_ready(wbu_alu0_ready),
        .XIU_MUL_valid(mul0_xiu_valid),
        .XIU_MUL_data (mul0_xiu_data),
        .MUL_XIU_ready(xiu_mul0_ready),
        .XIU_LSU_valid(xiu0_lsu_valid),
        .XIU_LSU_data (xiu0_lsu_data),
        .LSU_XIU_ready(lsu_xiu0_ready),
        .XIU_OUT_valid(xiu_out_valid),
        .XIU_OUT_data (xiu_out_data),
        .xiu_wbu_reg_valid(),
        .xiu_wbu_reg_data (),
        .xiu_wbu_skd_valid(),
        .xiu_wbu_skd_data ()
    );

    XIU1 u_XIU1 (
        .clk, .rst,
        .RRU_IXU_valid(ixu1_valid),
        .RRU_IXU_data (ixu1_data),
        .IXU_RRU_ready(ixu1_ready),
        .XIU_WBU_valid(alu1_wbu_valid),
        .XIU_WBU_data (alu1_wbu_data),
        .WBU_XIU_ready(wbu_alu1_ready),
        .XIU_MUL_valid(mul1_xiu_valid),
        .XIU_MUL_data (mul1_xiu_data),
        .MUL_XIU_ready(xiu_mul1_ready)
    );

    // Shared MUL: port 0 wins when both request the same cycle.
    assign xiu_mul0_ready = xiu_mul_ready;
    assign xiu_mul1_ready = xiu_mul_ready && !mul0_xiu_valid;

    MUL u_MUL (
        .clk, .rst,
        .MUL_XIU_valid(mul0_xiu_valid || mul1_xiu_valid),
        .MUL_XIU_data (mul0_xiu_valid ? mul0_xiu_data : mul1_xiu_data),
        .XIU_MUL_ready(xiu_mul_ready),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .WBU_MUL_ready(wbu_mul_ready),
        .mul_s0_valid(),
        .mul_s0_data (),
        .mul_s1_valid(),
        .mul_s2_valid(),
        .mul_s2_data ()
`ifdef SIMU
        , .mul_s1_commit()
`endif
    );

    LSU u_LSU (
        .clk, .rst,
        .IFU_LSU_valid(ifu_lsu_valid),
        .IFU_LSU_data (ifu_lsu_data),
        .LSU_IFU_ready(lsu_ifu_ready),
        .LSU_IFU_valid(lsu_ifu_valid),
        .LSU_IFU_data (lsu_ifu_data),
        .IFU_LSU_ready(ifu_lsu_ready),
        .XIU_LSU_valid(xiu0_lsu_valid),
        .XIU_LSU_data (xiu0_lsu_data),
        .LSU_XIU_ready(lsu_xiu0_ready),
        .RFU_LSU_valid(rfu_lsu_valid),
        .RFU_LSU_data (rfu_lsu_data),
        .LSU_RFU_ready(lsu_rfu_ready),
        .LSU_WBU_valid(lsu_wbu_valid),
        .LSU_WBU_data (lsu_wbu_data),
        .WBU_LSU_ready(wbu_lsu_ready),
        .ALU_WBU_valid(lsu_alu_wbu_valid),
        .ALU_WBU_data (lsu_alu_wbu_data),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .lsu_req_valid(),
        .lsu_req_data ()
`ifdef SIMU
        , .commit_valid_bse()
        , .commit_bse     ()
        , .commit_valid_ext()
        , .commit_ext     ()
        , .commit_valid_urt()
        , .commit_urt     ()
        , .trace_bse_req_valid()
        , .trace_bse_req_commit()
        , .trace_bse_rsp_valid()
        , .trace_bse_rsp_commit()
        , .trace_ext_req_valid()
        , .trace_ext_req_commit()
        , .trace_ext_rsp_valid()
        , .trace_ext_rsp_commit()
        , .trace_urt_req_valid()
        , .trace_urt_req_commit()
        , .trace_urt_rsp_valid()
        , .trace_urt_rsp_commit()
`endif
        , .base_ram_data(base_ram_data)
        , .base_ram_addr(base_ram_addr)
        , .base_ram_be_n(base_ram_be_n)
        , .base_ram_ce_n(base_ram_ce_n)
        , .base_ram_oe_n(base_ram_oe_n)
        , .base_ram_we_n(base_ram_we_n)
        , .ext_ram_data(ext_ram_data)
        , .ext_ram_addr(ext_ram_addr)
        , .ext_ram_be_n(ext_ram_be_n)
        , .ext_ram_ce_n(ext_ram_ce_n)
        , .ext_ram_oe_n(ext_ram_oe_n)
        , .ext_ram_we_n(ext_ram_we_n)
        , .txd(txd)
        , .rxd(rxd)
    );

    // The store fast path is not wired in this first integration: the BPU2
    // keeps memory ops in slot 0, which issues them through XIU0 normally.
    assign rfu_lsu_valid = 1'b0;
    assign rfu_lsu_data  = '0;

    //-----------------------------------------------------------------
    // Writeback merge: LSU > MUL > ALU1 > ALU0.
    //-----------------------------------------------------------------
    logic wbu0_accept;

    always_comb begin
        merged_wbu_valid = lsu_wbu_valid || mul_wbu_valid ||
                           alu1_wbu_valid || alu0_wbu_valid;
        merged_wbu_data  = lsu_wbu_valid ? lsu_wbu_data :
                           mul_wbu_valid ? mul_wbu_data :
                           alu1_wbu_valid ? alu1_wbu_data :
                           alu0_wbu_data;
        wbu0_accept = wbu0_ready_any;

        wbu_lsu_ready  = wbu0_accept;
        wbu_mul_ready  = wbu0_accept && !lsu_wbu_valid;
        wbu_alu1_ready = wbu0_accept && !lsu_wbu_valid && !mul_wbu_valid;
        wbu_alu0_ready = wbu0_accept && !lsu_wbu_valid && !mul_wbu_valid &&
                         !alu1_wbu_valid;
    end

    // The RFU2 accepts one writeback every cycle (its single port).
    assign wbu0_ready_any = 1'b1;
    assign lsu_alu_wbu_valid = alu0_wbu_valid || alu1_wbu_valid;
    assign lsu_alu_wbu_data  = alu1_wbu_valid ? alu1_wbu_data : alu0_wbu_data;

    //-----------------------------------------------------------------
    // Flush plumbing.
    //-----------------------------------------------------------------
    assign flush_bcast = xiu_out_valid && xiu_out_data.flush_valid;
    assign bju_issued  = xiu_out_valid;
    assign flush_req   = flush_bcast;
    assign branch_retired = bju_issued && !flush_bcast;

endmodule
