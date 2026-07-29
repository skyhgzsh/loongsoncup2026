`ifdef SIMU
`include "CFG.svh"
import CFG::*;
`endif

module thinpad_top (

    // Clock and Reset
    input clk_50M,
    input reset_btn,

    // Base Ram
    inout  [31:0] base_ram_data,
    output [19:0] base_ram_addr,
    output [ 3:0] base_ram_be_n,
    output        base_ram_ce_n,
    output        base_ram_oe_n,
    output        base_ram_we_n,

    // Ext Ram
    inout  [31:0] ext_ram_data,
    output [19:0] ext_ram_addr,
    output [ 3:0] ext_ram_be_n,
    output        ext_ram_ce_n,
    output        ext_ram_oe_n,
    output        ext_ram_we_n,

    // UART
    output txd,
    input  rxd,

    // UART debug display
    output logic [15:0] leds,
    output logic [7:0]  dpy0,
    output logic [7:0]  dpy1
);

    logic clk;
    logic rst;

`ifdef SIMU
    logic    commit_valid_bse;
    Commit_t commit_bse;
    logic    commit_valid_ext;
    Commit_t commit_ext;
    logic    commit_valid_urt;
    Commit_t commit_urt;
    logic    commit_valid_nul;
    Commit_t commit_nul;
    logic    commit_valid_wbu;
    Commit_t commit_wbu;
`endif

`ifdef SIMU

    assign clk = clk_50M;
    assign rst = reset_btn;

`elsif SIMULATION

    assign clk = clk_50M;
    assign rst = reset_btn;

`else

    // Generate Soc Clock
    logic locked;
    clk_boost u_clk_boost (
        .clk_in1 (clk_50M),
        .reset   (reset_btn),
        .clk_out1(clk),
        .locked  (locked)
    );

    // Generate Soc Reset
    always_ff @(posedge clk) rst <= ~locked;

`endif

    // BaseRAM signals
    logic [31:0] base_ram_rdat;
    logic [31:0] base_ram_wdat;
    logic [ 3:0] base_ram_strb;
    logic        base_ram_wen;
    logic        base_ram_valid;

    assign base_ram_data = base_ram_wen ? base_ram_wdat : 'z;
    assign base_ram_rdat = base_ram_wen ? '0 : base_ram_data;
    assign base_ram_be_n = ~base_ram_strb;
    assign base_ram_ce_n = ~base_ram_valid;
    assign base_ram_oe_n = base_ram_wen;
    assign base_ram_we_n = !base_ram_wen;

    // ExtRAM signals
    logic [31:0] ext_ram_rdat;
    logic [31:0] ext_ram_wdat;
    logic [ 3:0] ext_ram_strb;
    logic        ext_ram_wen;
    logic        ext_ram_valid;

    assign ext_ram_data = ext_ram_wen ? ext_ram_wdat : 'z;
    assign ext_ram_rdat = ext_ram_wen ? '0 : ext_ram_data;
    assign ext_ram_be_n = ~ext_ram_strb;
    assign ext_ram_ce_n = ~ext_ram_valid;
    assign ext_ram_oe_n = ext_ram_wen;
    assign ext_ram_we_n = !ext_ram_wen;

    // CPU instant 
    CPU CPU (
        .clk(clk),
        .rst(rst),

        .BSE_RAM_addr (base_ram_addr),
        .BSE_RAM_valid(base_ram_valid),
        .BSE_RAM_wen  (base_ram_wen),
        .BSE_RAM_wdata(base_ram_wdat),
        .BSE_RAM_strb (base_ram_strb),
        .BSE_RAM_rdata(base_ram_rdat),

        .EXT_RAM_addr (ext_ram_addr),
        .EXT_RAM_valid(ext_ram_valid),
        .EXT_RAM_wen  (ext_ram_wen),
        .EXT_RAM_wdata(ext_ram_wdat),
        .EXT_RAM_strb (ext_ram_strb),
        .EXT_RAM_rdata(ext_ram_rdat),

        .Tx(txd),
        .Rx(rxd),
        .leds(leds),
        .dpy0(dpy0),
        .dpy1(dpy1)
`ifdef SIMU
        , .commit_valid_bse(commit_valid_bse)
        , .commit_bse      (commit_bse)
        , .commit_valid_ext(commit_valid_ext)
        , .commit_ext      (commit_ext)
        , .commit_valid_urt(commit_valid_urt)
        , .commit_urt      (commit_urt)
        , .commit_valid_nul(commit_valid_nul)
        , .commit_nul      (commit_nul)
        , .commit_valid_wbu(commit_valid_wbu)
        , .commit_wbu      (commit_wbu)
`endif
    );

endmodule
