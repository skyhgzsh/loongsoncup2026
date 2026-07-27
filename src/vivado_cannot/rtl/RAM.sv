`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module RAM (
    input logic clk,
    input logic rst,

    output logic      RAM_valid,
    output addr_sub_t RAM_addr,
    output logic      RAM_wen,
    output data_t     RAM_wdata,
    output strb_t     RAM_strb,
    input  data_t     RAM_rdata,

    input  logic     IFU_RAM_valid,
    input  MEM_req_t IFU_RAM_data,
    output logic     RAM_IFU_ready,

    output logic     RAM_IFU_valid,
    output MEM_rsp_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

    input  logic     ISU_RAM_valid,
    input  MEM_req_t ISU_RAM_data,
    output logic     RAM_ISU_ready,

    output logic     RAM_ISU_valid,
    output MEM_rsp_t RAM_ISU_data,
    input  logic     ISU_RAM_ready
);

    //==========================================================================
    // Local params
    //==========================================================================

    function automatic int max(input int lhs, input int rhs);
        return lhs > rhs ? lhs : rhs;
    endfunction

    // Positive integer ceiling division avoids real-valued elaboration and
    // keeps the configured SRAM latency deterministic across tools.
    localparam int RAM_R_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int RAM_W_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int RAM_C_MAX = max(2, max(RAM_R_CYC, RAM_W_CYC));
    localparam int RAM_CNTR_W = $clog2(RAM_C_MAX);
    localparam int RAM_CNTR_H = RAM_CNTR_W - 1;
    localparam int RAM_CNTR_L = 0;

    typedef logic [RAM_CNTR_H:RAM_CNTR_L] RAM_cntr_t;

    //==========================================================================
    // IO
    //==========================================================================

    logic      req_valid;
    addr_sub_t req_addr;
    logic      req_wen;
    data_t     req_wdata;
    strb_t     req_strb;
    logic      req_sign;
    logic      req_src;  //1 for ISU
    RAM_cntr_t req_cntr;
    gpr_t      req_extra;

    data_t rsp_rdata;

    always_comb begin
        RAM_valid = req_valid;
        RAM_addr  = req_addr;
        RAM_wen   = req_wen;
        RAM_wdata = req_wdata;
        RAM_strb  = req_strb;
        rsp_rdata = RAM_rdata;
    end

    //==========================================================================
    // Out
    //==========================================================================

    logic W_end;
    logic R_end;
    logic R_out;

    logic tmp_valid;
    logic nxt_valid;

    data_t out_data;

`ifdef SIMU
    Commit_t req_Commit;
`endif

    logic     REQ_RAM_valid;
    MEM_req_t REQ_RAM_data;
    logic     RAM_REQ_ready;

    logic     RAM_RSP_valid;
    MEM_rsp_t RAM_RSP_data;
    logic     RSP_RAM_ready;

    always_comb begin
        // Request arbitration and response ready do not depend on the
        // transaction-completion calculations below.  Define them first so
        // no same-block temporary is consumed before it has a value.
        REQ_RAM_valid = IFU_RAM_valid || ISU_RAM_valid;
        REQ_RAM_data  = ISU_RAM_valid ? ISU_RAM_data : IFU_RAM_data;
        RSP_RAM_ready = req_src ? ISU_RAM_ready : IFU_RAM_ready;

        unique0 case (req_strb)
            4'b1111: out_data = rsp_rdata;
            4'b0001: out_data = req_sign ? {{24{rsp_rdata[7]}}, rsp_rdata[7:0]}
                                         : {24'b0, rsp_rdata[7:0]};
            4'b0010: out_data = req_sign ? {{24{rsp_rdata[15]}}, rsp_rdata[15:8]}
                                         : {24'b0, rsp_rdata[15:8]};
            4'b0100: out_data = req_sign ? {{24{rsp_rdata[23]}}, rsp_rdata[23:16]}
                                         : {24'b0, rsp_rdata[23:16]};
            4'b1000: out_data = req_sign ? {{24{rsp_rdata[31]}}, rsp_rdata[31:24]}
                                         : {24'b0, rsp_rdata[31:24]};
            default: out_data = 'x;
        endcase

        RAM_RSP_data.extra = req_extra;
        RAM_RSP_data.rdata = out_data;
`ifdef SIMU
        RAM_RSP_data.Commit      = req_Commit;
        RAM_RSP_data.Commit.data = out_data;
`endif

        W_end = req_valid && req_wen && req_cntr >= RAM_cntr_t'(RAM_W_CYC - 1);
        R_end = req_valid && !req_wen && req_cntr >= RAM_cntr_t'(RAM_R_CYC - 1);
        R_out = R_end && RSP_RAM_ready;

        tmp_valid     = req_valid && !(R_out || W_end);
        RAM_REQ_ready = !tmp_valid;
        nxt_valid     = tmp_valid || REQ_RAM_valid;

        RAM_IFU_ready = !rst && RAM_REQ_ready && ~ISU_RAM_valid;
        RAM_ISU_ready = !rst && RAM_REQ_ready && ISU_RAM_valid;

        RAM_RSP_valid = R_end && req_valid;
        RAM_IFU_valid = !rst && RAM_RSP_valid && !req_src;
        RAM_ISU_valid = !rst && RAM_RSP_valid && req_src;
        RAM_IFU_data  = RAM_RSP_data;
        RAM_ISU_data  = RAM_RSP_data;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            req_valid <= 0;
        end
        else begin
            req_valid <= nxt_valid;

            if (RAM_REQ_ready && REQ_RAM_valid) begin
                req_addr  <= REQ_RAM_data.addr;
                req_strb  <= REQ_RAM_data.strb;
                req_sign  <= REQ_RAM_data.sign;
                req_cntr  <= 0;
                req_extra <= REQ_RAM_data.extra;
                req_src   <= ISU_RAM_valid;
                req_wdata <= REQ_RAM_data.wdata;
                req_wen   <= REQ_RAM_data.wen;
`ifdef SIMU
                req_Commit <= REQ_RAM_data.Commit;
`endif
            end
            else if (req_cntr != '1) begin
                req_cntr <= req_cntr + 1;
            end
        end
    end


endmodule
