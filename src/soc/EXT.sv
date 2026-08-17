`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// ExtRAM wrapper that keeps the write-through cache and the asynchronous
// SRAM controller in one hierarchy.  The cache<->RAM request/response
// handshakes are therefore local instead of crossing the LSU boundary, and
// the LSU sees a single request port plus the split SRAM/hit response
// streams.
module EXT (
    input logic clk,
    input logic rst,

    input  logic     LSU_CACHE_valid,
    input  XIU_LSU_t LSU_CACHE_data,
    input  XIU_LSU_t LSU_CACHE_PRE_data,
    output logic     CACHE_LSU_ready,

    output logic     CACHE_LSU_valid,
    output WBU_t     CACHE_LSU_data,
    input  logic     LSU_CACHE_ready,

    output logic     CACHE_MEM_valid,
    output WBU_t     CACHE_MEM_data,

    input  logic     IFU_RAM_valid,
    input  IFU_RAM_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output RAM_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

    inout  wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [ 3:0] ext_ram_be_n,
    output wire        ext_ram_ce_n,
    output wire        ext_ram_oe_n,
    output wire        ext_ram_we_n

`ifdef SIMU
    , output logic    trace_isu_valid
    , output logic    trace_store_done
    , output Commit_t trace_commit
    , output logic    trace_rsp_valid
    , output Commit_t trace_rsp_commit
`endif
);

    logic     cache_ram_valid;
    XIU_LSU_t cache_ram_data;
    logic     ram_cache_ready;
    logic     ram_cache_valid;
    WBU_t     ram_cache_data;
    logic     ram_cache_canceled;
    logic     cache_ram_ready;
    logic     cache_ram_cancel;
    waddr_t   cache_ram_cancel_addr;
    logic     cache_ram_cancel_same;

    EXT_CACHE u_EXT_CACHE (
        .clk,
        .rst,
        .LSU_CACHE_valid(LSU_CACHE_valid),
        .LSU_CACHE_data (LSU_CACHE_data),
        .LSU_CACHE_PRE_data(LSU_CACHE_PRE_data),
        .CACHE_LSU_ready(CACHE_LSU_ready),
        .CACHE_LSU_valid(CACHE_LSU_valid),
        .CACHE_LSU_data (CACHE_LSU_data),
        .LSU_CACHE_ready(LSU_CACHE_ready),
        .CACHE_MEM_valid(CACHE_MEM_valid),
        .CACHE_MEM_data (CACHE_MEM_data),
        .CACHE_RAM_valid(cache_ram_valid),
        .CACHE_RAM_data (cache_ram_data),
        .RAM_CACHE_ready(ram_cache_ready),
        .RAM_CACHE_valid(ram_cache_valid),
        .RAM_CACHE_data (ram_cache_data),
        .RAM_CACHE_canceled(ram_cache_canceled),
        .CACHE_RAM_ready(cache_ram_ready),
        .CACHE_RAM_cancel(cache_ram_cancel),
        .CACHE_RAM_cancel_addr(cache_ram_cancel_addr),
        .CACHE_RAM_cancel_same(cache_ram_cancel_same)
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
        .IFU_RAM_ready   (IFU_RAM_ready)
`ifdef SIMU
        , .trace_isu_valid (trace_isu_valid)
        , .trace_store_done(trace_store_done)
        , .trace_commit    (trace_commit)
        , .trace_rsp_valid (trace_rsp_valid)
        , .trace_rsp_commit(trace_rsp_commit)
`endif
        , .XIU_RAM_valid   (cache_ram_valid)
        , .XIU_RAM_data    (cache_ram_data)
        , .RAM_XIU_ready   (ram_cache_ready)
        , .RAM_XIU_valid   (ram_cache_valid)
        , .RAM_XIU_data    (ram_cache_data)
        , .RAM_XIU_canceled(ram_cache_canceled)
        , .XIU_RAM_ready   (cache_ram_ready)
        , .XIU_RAM_cancel  (cache_ram_cancel)
        , .XIU_RAM_cancel_addr(cache_ram_cancel_addr)
        , .XIU_RAM_cancel_same(cache_ram_cancel_same)
    );

endmodule
