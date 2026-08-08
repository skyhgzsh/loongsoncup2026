`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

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
    input  IFU_LSU_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output LSU_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
`endif

    input  logic     ISU_RAM_valid,
    input  ISU_LSU_t ISU_RAM_data,
    output logic     RAM_ISU_ready,
    output logic     RAM_ISU_valid,
    output WBU_t     RAM_ISU_data,
    input  logic     ISU_RAM_ready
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
`endif
        .ISU_RAM_valid   (ISU_RAM_valid),
        .ISU_RAM_data    (ISU_RAM_data),
        .RAM_ISU_ready   (RAM_ISU_ready),
        .RAM_ISU_valid   (RAM_ISU_valid),
        .RAM_ISU_data    (RAM_ISU_data),
        .ISU_RAM_ready   (ISU_RAM_ready)
    );
endmodule
