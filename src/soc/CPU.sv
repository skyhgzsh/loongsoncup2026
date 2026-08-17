`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// CPU: big wrapper around IFU -> RRU -> XIU -> (ALU/WBU | MUL | LSU).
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

`ifdef SIMU
    output logic               commit_valid_bse,
    output Commit_t            commit_bse,
    output logic               commit_valid_ext,
    output Commit_t            commit_ext,
    output logic               commit_valid_urt,
    output Commit_t            commit_urt,
    output logic               commit_valid_nul,
    output Commit_t            commit_nul,
    output logic               commit_valid_wbu,
    output Commit_t            commit_wbu,
    output KonataLane_t        konata_lanes      [0:KONATA_LANE_COUNT-1],
    output logic               konata_flush_valid,
    output logic        [31:0] konata_flush_cntr,
`endif

    output logic txd,
    input  wire  rxd
);

    logic     ifu_rru_valid;
    IFU_RFU_t ifu_rru_data;
    logic     rru_ifu_ready;

    logic     ifu_reg_valid;
    IFU_RFU_t ifu_reg_data;
    logic     ifu_skd_valid;
    IFU_RFU_t ifu_skd_data;

    logic     rru_ixu_valid;
    RFU_XIU_t rru_ixu_data;
    logic     rru_ixu_rs1_ready;
    logic     rru_ixu_rs2_ready;
    logic     ixu_rru_ready;

    logic     xiu_out_valid;
    XIU_OUT_t xiu_out_data;

    logic     rau_reg_valid;
    RAU_RFU_t rau_reg_data;
    logic     rau_skd_valid;
    RAU_RFU_t rau_skd_data;

    logic     rfu_reg_valid;
    RFU_XIU_t rfu_reg_data;
    logic     rfu_skd_valid;
    RFU_XIU_t rfu_skd_data;

    logic     bpu_reg_valid;
    RFU_XIU_t bpu_reg_data;
    logic     bpu_skd_valid;
    RFU_XIU_t bpu_skd_data;

    logic xiu_wbu_reg_valid;
    WBU_t xiu_wbu_reg_data;
    logic xiu_wbu_skd_valid;
    WBU_t xiu_wbu_skd_data;

    logic wbu_done_valid;
    WBU_t wbu_done_data;

    logic wbu_reg_valid;
    WBU_t wbu_reg_data;
    logic wbu_skd_valid;
    WBU_t wbu_skd_data;

    logic     alu_wbu_valid;
    WBU_t     alu_wbu_data;
    logic     wbu_alu_ready;

    logic     mul_xiu_valid;
    XIU_MUL_t mul_xiu_data;
    logic     xiu_mul_ready;
    logic     mul_wbu_valid;
    WBU_t     mul_wbu_data;
    logic     wbu_mul_ready;

    logic     mul_s0_valid;
    XIU_MUL_t mul_s0_data;
    logic     mul_s1_valid;
    logic     mul_s2_valid;
    WBU_t     mul_s2_data;
`ifdef SIMU
    Commit_t  mul_s1_commit;
`endif

    logic     xiu_lsu_valid;
    XIU_LSU_t xiu_lsu_data;
    logic     lsu_xiu_ready;

    logic     rfu_lsu_valid;
    RFU_XIU_t rfu_lsu_data;
    logic     lsu_rfu_ready;
    logic     lsu_wbu_valid;
    WBU_t     lsu_wbu_data;
    logic     wbu_lsu_ready;

    logic     lsu_req_valid;
    XIU_LSU_t lsu_req_data;

`ifdef SIMU
    logic    lsu_commit_valid_bse;
    Commit_t lsu_commit_bse;
    logic    lsu_commit_valid_ext;
    Commit_t lsu_commit_ext;
    logic    lsu_commit_valid_urt;
    Commit_t lsu_commit_urt;

    logic    trace_bse_req_valid;
    Commit_t trace_bse_req_commit;
    logic    trace_bse_rsp_valid;
    Commit_t trace_bse_rsp_commit;
    logic    trace_ext_req_valid;
    Commit_t trace_ext_req_commit;
    logic    trace_ext_rsp_valid;
    Commit_t trace_ext_rsp_commit;
    logic    trace_urt_req_valid;
    Commit_t trace_urt_req_commit;
    logic    trace_urt_rsp_valid;
    Commit_t trace_urt_rsp_commit;
`endif

    logic     ifu_lsu_valid;
    IFU_RAM_t ifu_lsu_data;
    logic     lsu_ifu_ready;
    logic     lsu_ifu_valid;
    RAM_IFU_t lsu_ifu_data;
    logic     ifu_lsu_ready;

    IFU u_IFU (
        .clk,
        .rst,
        .XIU_OUT_valid(xiu_out_valid),
        .XIU_OUT_data (xiu_out_data),
        .IFU_LSU_valid(ifu_lsu_valid),
        .IFU_LSU_data (ifu_lsu_data),
        .LSU_IFU_ready(lsu_ifu_ready),
        .LSU_IFU_valid(lsu_ifu_valid),
        .LSU_IFU_data (lsu_ifu_data),
        .IFU_LSU_ready(ifu_lsu_ready),
        .IFU_RRU_valid(ifu_rru_valid),
        .IFU_RRU_data (ifu_rru_data),
        .RRU_IFU_ready(rru_ifu_ready),
        .ifu_reg_valid(ifu_reg_valid),
        .ifu_reg_data (ifu_reg_data),
        .ifu_skd_valid(ifu_skd_valid),
        .ifu_skd_data (ifu_skd_data)
    );

    RRU u_RRU (
        .clk,
        .rst,
        .IFU_RRU_valid(ifu_rru_valid),
        .IFU_RRU_data (ifu_rru_data),
        .RRU_IFU_ready(rru_ifu_ready),
        .XIU_OUT_valid(xiu_out_valid),
        .XIU_OUT_data (xiu_out_data),
        .ALU_WBU_valid(alu_wbu_valid),
        .ALU_WBU_data (alu_wbu_data),
        .WBU_ALU_ready(wbu_alu_ready),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .WBU_MUL_ready(wbu_mul_ready),
        .LSU_WBU_valid(lsu_wbu_valid),
        .LSU_WBU_data (lsu_wbu_data),
        .WBU_LSU_ready(wbu_lsu_ready),
        .RRU_IXU_valid(rru_ixu_valid),
        .RRU_IXU_data (rru_ixu_data),
        .RRU_IXU_rs1_ready(rru_ixu_rs1_ready),
        .RRU_IXU_rs2_ready(rru_ixu_rs2_ready),
        .IXU_RRU_ready(ixu_rru_ready),
        .RFU_LSU_valid(rfu_lsu_valid),
        .RFU_LSU_data (rfu_lsu_data),
        .LSU_RFU_ready(lsu_rfu_ready),
        .rau_reg_valid(rau_reg_valid),
        .rau_reg_data (rau_reg_data),
        .rau_skd_valid(rau_skd_valid),
        .rau_skd_data (rau_skd_data),
        .rfu_reg_valid(rfu_reg_valid),
        .rfu_reg_data (rfu_reg_data),
        .rfu_skd_valid(rfu_skd_valid),
        .rfu_skd_data (rfu_skd_data),
        .bpu_reg_valid(bpu_reg_valid),
        .bpu_reg_data (bpu_reg_data),
        .bpu_skd_valid(bpu_skd_valid),
        .bpu_skd_data (bpu_skd_data),
        .wbu_reg_valid(wbu_reg_valid),
        .wbu_reg_data (wbu_reg_data),
        .wbu_skd_valid(wbu_skd_valid),
        .wbu_skd_data (wbu_skd_data),
        .wbu_done_valid(wbu_done_valid),
        .wbu_done_data (wbu_done_data)
    );

    XIU u_XIU (
        .clk,
        .rst,
        .RRU_IXU_valid(rru_ixu_valid),
        .RRU_IXU_data (rru_ixu_data),
        .RRU_IXU_rs1_ready(rru_ixu_rs1_ready),
        .RRU_IXU_rs2_ready(rru_ixu_rs2_ready),
        .IXU_RRU_ready(ixu_rru_ready),
        .XIU_WBU_valid(alu_wbu_valid),
        .XIU_WBU_data (alu_wbu_data),
        .WBU_XIU_ready(wbu_alu_ready),
        .XIU_MUL_valid(mul_xiu_valid),
        .XIU_MUL_data (mul_xiu_data),
        .MUL_XIU_ready(xiu_mul_ready),
        .XIU_LSU_valid(xiu_lsu_valid),
        .XIU_LSU_data (xiu_lsu_data),
        .LSU_XIU_ready(lsu_xiu_ready),
        .XIU_OUT_valid(xiu_out_valid),
        .XIU_OUT_data (xiu_out_data),
        .xiu_wbu_reg_valid(xiu_wbu_reg_valid),
        .xiu_wbu_reg_data (xiu_wbu_reg_data),
        .xiu_wbu_skd_valid(xiu_wbu_skd_valid),
        .xiu_wbu_skd_data (xiu_wbu_skd_data)
    );

    MUL u_MUL (
        .clk,
        .rst,
        .MUL_XIU_valid(mul_xiu_valid),
        .MUL_XIU_data (mul_xiu_data),
        .XIU_MUL_ready(xiu_mul_ready),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .WBU_MUL_ready(wbu_mul_ready),
        .mul_s0_valid(mul_s0_valid),
        .mul_s0_data (mul_s0_data),
        .mul_s1_valid(mul_s1_valid),
        .mul_s2_valid(mul_s2_valid),
        .mul_s2_data (mul_s2_data)
`ifdef SIMU,
        .mul_s1_commit(mul_s1_commit)
`endif
    );

    LSU u_LSU (
        .clk,
        .rst,
        .IFU_LSU_valid(ifu_lsu_valid),
        .IFU_LSU_data (ifu_lsu_data),
        .LSU_IFU_ready(lsu_ifu_ready),
        .LSU_IFU_valid(lsu_ifu_valid),
        .LSU_IFU_data (lsu_ifu_data),
        .IFU_LSU_ready(ifu_lsu_ready),
        .XIU_LSU_valid(xiu_lsu_valid),
        .XIU_LSU_data (xiu_lsu_data),
        .LSU_XIU_ready(lsu_xiu_ready),
        .RFU_LSU_valid(rfu_lsu_valid),
        .RFU_LSU_data (rfu_lsu_data),
        .LSU_RFU_ready(lsu_rfu_ready),
        .LSU_WBU_valid(lsu_wbu_valid),
        .LSU_WBU_data (lsu_wbu_data),
        .WBU_LSU_ready(wbu_lsu_ready),
        .ALU_WBU_valid(alu_wbu_valid),
        .ALU_WBU_data (alu_wbu_data),
        .MUL_WBU_valid(mul_wbu_valid),
        .MUL_WBU_data (mul_wbu_data),
        .lsu_req_valid(lsu_req_valid),
        .lsu_req_data (lsu_req_data),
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
`ifdef SIMU,
        .commit_valid_bse (lsu_commit_valid_bse)
      , .commit_bse       (lsu_commit_bse)
      , .commit_valid_ext (lsu_commit_valid_ext)
      , .commit_ext       (lsu_commit_ext)
      , .commit_valid_urt (lsu_commit_valid_urt)
      , .commit_urt       (lsu_commit_urt)
      , .trace_bse_req_valid (trace_bse_req_valid)
      , .trace_bse_req_commit(trace_bse_req_commit)
      , .trace_bse_rsp_valid (trace_bse_rsp_valid)
      , .trace_bse_rsp_commit(trace_bse_rsp_commit)
      , .trace_ext_req_valid (trace_ext_req_valid)
      , .trace_ext_req_commit(trace_ext_req_commit)
      , .trace_ext_rsp_valid (trace_ext_rsp_valid)
      , .trace_ext_rsp_commit(trace_ext_rsp_commit)
      , .trace_urt_req_valid (trace_urt_req_valid)
      , .trace_urt_req_commit(trace_urt_req_commit)
      , .trace_urt_rsp_valid (trace_urt_rsp_valid)
      , .trace_urt_rsp_commit(trace_urt_rsp_commit)
`endif
    );

`ifdef SIMU
    assign commit_valid_bse = lsu_commit_valid_bse;
    assign commit_bse       = lsu_commit_bse;
    assign commit_valid_ext = lsu_commit_valid_ext;
    assign commit_ext       = lsu_commit_ext;
    assign commit_valid_urt = lsu_commit_valid_urt;
    assign commit_urt       = lsu_commit_urt;
    assign commit_valid_nul = 1'b0;
    assign commit_nul       = '0;
    assign commit_valid_wbu = wbu_done_valid;
    assign commit_wbu       = wbu_done_data.Commit;

    integer li;
    always_comb begin : konata_lanes_comb
        for (li = 0; li < KONATA_LANE_COUNT; li = li + 1) begin
            konata_lanes[li].valid  = 1'b0;
            konata_lanes[li].stage  = KonataNone;
            konata_lanes[li].Commit = '0;
        end

        // IFU -> RRU elastic buffer (reg is the IFU slot, skd is its skid).
        konata_lanes[0].valid  = ifu_reg_valid;
        konata_lanes[0].stage  = KonataIFU;
        konata_lanes[0].Commit = ifu_reg_data.Commit;

        konata_lanes[1].valid  = ifu_skd_valid;
        konata_lanes[1].stage  = KonataIFU_SKD;
        konata_lanes[1].Commit = ifu_skd_data.Commit;

        // RAU reg/skd (rename + source read).
        konata_lanes[2].valid  = rau_reg_valid;
        konata_lanes[2].stage  = KonataRAU;
        konata_lanes[2].Commit = rau_reg_data.Commit;

        konata_lanes[3].valid  = rau_skd_valid;
        konata_lanes[3].stage  = KonataRAU_SKD;
        konata_lanes[3].Commit = rau_skd_data.Commit;

        // RFU reg/skd (register file read).
        konata_lanes[4].valid  = rfu_reg_valid;
        konata_lanes[4].stage  = KonataRFU;
        konata_lanes[4].Commit = rfu_reg_data.Commit;

        konata_lanes[5].valid  = rfu_skd_valid;
        konata_lanes[5].stage  = KonataRFU_SKD;
        konata_lanes[5].Commit = rfu_skd_data.Commit;

        // BPU reg/skd (bypass capture toward XIU).
        konata_lanes[6].valid  = bpu_reg_valid;
        konata_lanes[6].stage  = KonataBPU;
        konata_lanes[6].Commit = bpu_reg_data.Commit;

        konata_lanes[7].valid  = bpu_skd_valid;
        konata_lanes[7].stage  = KonataBPU_SKD;
        konata_lanes[7].Commit = bpu_skd_data.Commit;

        // XIU issue slot: the BPU reg is issued combinationally, so the
        // same cycle is visible as the IXU stage.
        konata_lanes[8].valid  = rru_ixu_valid;
        konata_lanes[8].stage  = KonataIXU;
        konata_lanes[8].Commit = rru_ixu_data.Commit;

        // ALU/BJU results held in the XIU two-entry WBU buffer.
        konata_lanes[9].valid  = xiu_wbu_skd_valid;
        konata_lanes[9].stage  = KonataALU_WBU_SKD;
        konata_lanes[9].Commit = xiu_wbu_skd_data.Commit;

        konata_lanes[10].valid  = xiu_wbu_reg_valid;
        konata_lanes[10].stage  = KonataALU_WBU;
        konata_lanes[10].Commit = xiu_wbu_reg_data.Commit;

        // MUL internal stages.
        konata_lanes[11].valid  = mul_s0_valid;
        konata_lanes[11].stage  = KonataMUL0;
        konata_lanes[11].Commit = mul_s0_data.Commit;

        konata_lanes[12].valid  = mul_s1_valid;
        konata_lanes[12].stage  = KonataMUL1;
`ifdef SIMU
        konata_lanes[12].Commit = mul_s1_commit;
`endif

        konata_lanes[13].valid  = mul_s2_valid;
        konata_lanes[13].stage  = KonataMUL_WBU;
        konata_lanes[13].Commit = mul_s2_data.Commit;

        // LSU input request register (cut the BPU->controller path).
        konata_lanes[14].valid  = lsu_req_valid;
        konata_lanes[14].stage  = KonataLSU;
        konata_lanes[14].Commit = lsu_req_data.Commit;

        // BSE request/response slots.
        konata_lanes[15].valid  = trace_bse_req_valid;
        konata_lanes[15].stage  = KonataBSE_REQ;
        konata_lanes[15].Commit = trace_bse_req_commit;

        konata_lanes[16].valid  = trace_bse_rsp_valid;
        konata_lanes[16].stage  = KonataBSE_RSP;
        konata_lanes[16].Commit = trace_bse_rsp_commit;

        // EXT request/response slots.
        konata_lanes[17].valid  = trace_ext_req_valid;
        konata_lanes[17].stage  = KonataEXT_REQ;
        konata_lanes[17].Commit = trace_ext_req_commit;

        konata_lanes[18].valid  = trace_ext_rsp_valid;
        konata_lanes[18].stage  = KonataEXT_RSP;
        konata_lanes[18].Commit = trace_ext_rsp_commit;

        // URT request/response slots.
        konata_lanes[19].valid  = trace_urt_req_valid;
        konata_lanes[19].stage  = KonataURT_REQ;
        konata_lanes[19].Commit = trace_urt_req_commit;

        konata_lanes[20].valid  = trace_urt_rsp_valid;
        konata_lanes[20].stage  = KonataURT_RSP;
        konata_lanes[20].Commit = trace_urt_rsp_commit;

        // RRU WBU elastic buffer (reg is the retire slot, skd its skid).
        konata_lanes[21].valid  = wbu_skd_valid;
        konata_lanes[21].stage  = KonataWBU_SKD;
        konata_lanes[21].Commit = wbu_skd_data.Commit;

        konata_lanes[22].valid  = wbu_reg_valid;
        konata_lanes[22].stage  = KonataWBU;
        konata_lanes[22].Commit = wbu_reg_data.Commit;
    end

    assign konata_flush_valid = xiu_out_valid && xiu_out_data.flush_valid;
    assign konata_flush_cntr  = xiu_out_data.Commit.cntr;
`endif

endmodule
