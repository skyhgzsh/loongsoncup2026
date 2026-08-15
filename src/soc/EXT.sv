`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// ExtRAM wrapper around the shared asynchronous-SRAM controller.
module EXT (
    input logic clk,
    input logic rst,

    inout  wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [ 3:0] ext_ram_be_n,
    output wire        ext_ram_ce_n,
    output wire        ext_ram_oe_n,
    output wire        ext_ram_we_n,

    input  logic     IFU_RAM_valid,
    input  IFU_RAM_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output RAM_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
    output logic    trace_rsp_valid,
    output Commit_t trace_rsp_commit,
`endif

    input  logic     XIU_RAM_valid,
    input  XIU_LSU_t XIU_RAM_data,
    output logic     RAM_XIU_ready,
    output logic     RAM_XIU_valid,
    output WBU_t     RAM_XIU_data,
    output logic     RAM_XIU_canceled,
    input  logic     XIU_RAM_ready,

    input  logic     XIU_RAM_cancel,
    input  waddr_t   XIU_RAM_cancel_addr,
    input  logic     XIU_RAM_cancel_same,

    input  logic     XIU_RAM_cancel2,
    input  waddr_t   XIU_RAM_cancel2_addr
);
    RAM u_RAM (
        .clk             (clk),
        .rst             (rst),
        .ram_data        (ext_ram_data),
        .ram_addr        (ext_ram_addr),
        .ram_be_n        (ext_ram_be_n),
        .ram_ce_n        (ext_ram_ce_n),
        .ram_oe_n        (ext_ram_oe_n),
        .ram_we_n        (ext_ram_we_n),
        .IFU_RAM_valid   (IFU_RAM_valid),
        .IFU_RAM_data    (IFU_RAM_data),
        .RAM_IFU_ready   (RAM_IFU_ready),
        .RAM_IFU_valid   (RAM_IFU_valid),
        .RAM_IFU_data    (RAM_IFU_data),
        .IFU_RAM_ready   (IFU_RAM_ready),
`ifdef SIMU
        .trace_isu_valid (trace_isu_valid),
        .trace_store_done(trace_store_done),
        .trace_commit    (trace_commit),
        .trace_rsp_valid (trace_rsp_valid),
        .trace_rsp_commit(trace_rsp_commit),
`endif
        .XIU_RAM_valid   (XIU_RAM_valid),
        .XIU_RAM_data    (XIU_RAM_data),
        .RAM_XIU_ready   (RAM_XIU_ready),
        .RAM_XIU_valid   (RAM_XIU_valid),
        .RAM_XIU_data    (RAM_XIU_data),
        .RAM_XIU_canceled(RAM_XIU_canceled),
        .XIU_RAM_ready   (XIU_RAM_ready),
        .XIU_RAM_cancel  (XIU_RAM_cancel),
        .XIU_RAM_cancel_addr(XIU_RAM_cancel_addr),
        .XIU_RAM_cancel_same(XIU_RAM_cancel_same),
        .XIU_RAM_cancel2 (XIU_RAM_cancel2),
        .XIU_RAM_cancel2_addr(XIU_RAM_cancel2_addr)
    );
endmodule
