`default_nettype none

// Board-level SoC top.  CPU owns the complete memory and UART path; this
// wrapper only supplies the generated clock/reset and preserves board pins.
module thinpad_top (
    input  wire        clk_50M,
    input  wire        reset_btn,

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

    assign clk = clk_50M;
    assign rst = reset_btn;

`elsif SIMULATION

    assign clk = clk_50M;
    assign rst = reset_btn;

`else

    // Generate Soc Clock
    wire locked;
    reg  rst_reg;
    clk_boost u_clk_boost (
        .clk_in1 (clk_50M),
        .reset   (reset_btn),
        .clk_out1(clk),
        .locked  (locked)
    );

    // Generate Soc Reset
    assign rst = rst_reg;
    always @(posedge clk) rst_reg <= ~locked;

`endif

    CPU u_CPU (
        .clk(clk),
        .rst(rst),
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
    );

endmodule

`default_nettype wire
