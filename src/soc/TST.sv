`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module TST (
    input logic clk,
    input logic rst,

    input logic     XIU_OUT_valid,
    input XIU_OUT_t XIU_OUT_data,

    output logic     IFU_BSE_valid,
    output IFU_RAM_t IFU_BSE_data,
    input  logic     BSE_IFU_ready,

    output logic     IFU_EXT_valid,
    output IFU_RAM_t IFU_EXT_data,
    input  logic     EXT_IFU_ready,

    input  logic     BSE_IFU_valid,
    input  RAM_IFU_t BSE_IFU_data,
    output logic     IFU_BSE_ready,

    input  logic     EXT_IFU_valid,
    input  RAM_IFU_t EXT_IFU_data,
    output logic     IFU_EXT_ready,

    input  logic WBU_RRU_valid,
    input  WBU_t WBU_RRU_data,
    output logic RRU_WBU_ready,

    output logic     RRU_IXU_valid,
    output RFU_XIU_t RRU_IXU_data,
    input  logic     IXU_RRU_ready
);

    logic     ifu_rru_valid;
    IFU_RFU_t ifu_rru_data;
    logic     rru_ifu_ready;

    IFU u_IFU (
        .clk,
        .rst,
        .XIU_OUT_valid,
        .XIU_OUT_data,
        .IFU_BSE_valid,
        .IFU_BSE_data,
        .BSE_IFU_ready,
        .IFU_EXT_valid,
        .IFU_EXT_data,
        .EXT_IFU_ready,
        .BSE_IFU_valid,
        .BSE_IFU_data,
        .IFU_BSE_ready,
        .EXT_IFU_valid,
        .EXT_IFU_data,
        .IFU_EXT_ready,
        .IFU_RRU_valid(ifu_rru_valid),
        .IFU_RRU_data (ifu_rru_data),
        .RRU_IFU_ready(rru_ifu_ready)
    );

    RRU u_RRU (
        .clk,
        .rst,
        .IFU_RRU_valid(ifu_rru_valid),
        .IFU_RRU_data (ifu_rru_data),
        .RRU_IFU_ready(rru_ifu_ready),
        .XIU_OUT_valid,
        .XIU_OUT_data,
        .WBU_RRU_valid,
        .WBU_RRU_data,
        .RRU_WBU_ready,
        .RRU_IXU_valid,
        .RRU_IXU_data,
        .IXU_RRU_ready
    );

endmodule
