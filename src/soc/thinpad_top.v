`default_nettype none

`ifdef SIMU
`include "CFG.svh"
import CFG::*;
`endif

// Board-level SoC top.  CPU owns the complete memory and UART path; this
// wrapper only supplies the generated clock/reset and preserves board pins.
module thinpad_top (
    input wire clk_50M,
    input wire reset_btn,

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

    output wire txd,
    input  wire rxd
);

    wire clk;
    wire rst;

`ifdef SIMU
    logic               commit_valid_bse;
    Commit_t            commit_bse;
    logic               commit_valid_ext;
    Commit_t            commit_ext;
    logic               commit_valid_urt;
    Commit_t            commit_urt;
    logic               commit_valid_nul;
    Commit_t            commit_nul;
    logic               commit_valid_wbu;
    Commit_t            commit_wbu;
    KonataLane_t        konata_lanes       [0:KONATA_LANE_COUNT-1];
    logic               konata_flush_valid;
    logic        [31:0] konata_flush_cntr;
`endif

`ifdef SIMU

    assign clk = clk_50M;
    assign rst = reset_btn;

`elsif SIMULATION

    assign clk = clk_50M;
    assign rst = reset_btn;

`else

    wire locked;
    reg  rst_reg;
    clk_boost u_clk_boost (
        .clk_in1 (clk_50M),
        .reset   (reset_btn),
        .clk_out1(clk),
        .locked  (locked)
    );

    assign rst = rst_reg;
    always @(posedge clk) rst_reg <= ~locked;

`endif

    CPU u_CPU (
        .clk         (clk),
        .rst         (rst),
        .base_ram_data(base_ram_data),
        .base_ram_addr(base_ram_addr),
        .base_ram_be_n(base_ram_be_n),
        .base_ram_ce_n(base_ram_ce_n),
        .base_ram_oe_n(base_ram_oe_n),
        .base_ram_we_n(base_ram_we_n),
        .ext_ram_data(ext_ram_data),
        .ext_ram_addr(ext_ram_addr),
        .ext_ram_be_n(ext_ram_be_n),
        .ext_ram_ce_n(ext_ram_ce_n),
        .ext_ram_oe_n(ext_ram_oe_n),
        .ext_ram_we_n(ext_ram_we_n),
        .txd         (txd),
        .rxd         (rxd)
`ifdef SIMU,
          .commit_valid_bse  (commit_valid_bse)
        , .commit_bse        (commit_bse)
        , .commit_valid_ext  (commit_valid_ext)
        , .commit_ext        (commit_ext)
        , .commit_valid_urt  (commit_valid_urt)
        , .commit_urt        (commit_urt)
        , .commit_valid_nul  (commit_valid_nul)
        , .commit_nul        (commit_nul)
        , .commit_valid_wbu  (commit_valid_wbu)
        , .commit_wbu        (commit_wbu)
        , .konata_lanes      (konata_lanes)
        , .konata_flush_valid(konata_flush_valid)
        , .konata_flush_cntr (konata_flush_cntr)
`endif
    );

endmodule

`default_nettype wire
