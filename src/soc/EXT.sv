`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module EXT (
    input logic clk,
    input logic rst,

    output logic      RAM_valid,
    output addr_sub_t RAM_addr,
    output logic      RAM_wen,
    output data_t     RAM_wdata,
    output strb_t     RAM_be_n,
    input  data_t     RAM_rdata,

    input  logic     IFU_RAM_valid,
    input  IFU_LSU_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output LSU_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

    input  logic     ISU_RAM_valid,
    input  ISU_LSU_t ISU_RAM_data,
    output logic     RAM_ISU_ready,
    output logic     RAM_ISU_valid,
    output WBU_t     RAM_ISU_data,
    input  logic     ISU_RAM_ready
`ifdef SIMU
    , output logic    trace_isu_valid
    , output logic    trace_store_done
    , output Commit_t trace_commit
`endif
);
    RAM u_ram (.*);
endmodule
