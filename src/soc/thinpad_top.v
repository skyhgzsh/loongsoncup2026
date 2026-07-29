`default_nettype none

// Board wrapper for the isolated minimal multi-cycle CPU.
// The CPU uses one synchronous request at a time; the board SRAM interface is
// treated as an asynchronous ready-now memory from the CPU's point of view.
module thinpad_top(
    input wire clk_50M,
    input wire clk_11M0592,
    input wire clock_btn,
    input wire reset_btn,
    input wire [3:0] touch_btn,
    input wire [31:0] dip_sw,
    output wire [15:0] leds,
    output wire [7:0] dpy0,
    output wire [7:0] dpy1,

    inout wire [31:0] base_ram_data,
    output wire [19:0] base_ram_addr,
    output wire [3:0] base_ram_be_n,
    output wire base_ram_ce_n,
    output wire base_ram_oe_n,
    output wire base_ram_we_n,

    inout wire [31:0] ext_ram_data,
    output wire [19:0] ext_ram_addr,
    output wire [3:0] ext_ram_be_n,
    output wire ext_ram_ce_n,
    output wire ext_ram_oe_n,
    output wire ext_ram_we_n,

    output wire txd,
    input wire rxd,

    output wire [22:0] flash_a,
    inout wire [15:0] flash_d,
    output wire flash_rp_n,
    output wire flash_vpen,
    output wire flash_ce_n,
    output wire flash_oe_n,
    output wire flash_we_n,
    output wire flash_byte_n,

    output wire [2:0] video_red,
    output wire [2:0] video_green,
    output wire [1:0] video_blue,
    output wire video_hsync,
    output wire video_vsync,
    output wire video_clk,
    output wire video_de
);
    wire mem_valid;
    wire mem_wen;
    wire [31:0] mem_addr;
    wire [3:0] mem_strb;
    wire [31:0] mem_wdata;
    wire [31:0] mem_rdata;
    wire mem_ready;
    wire mem_is_ext;
    wire base_ram_wen;
    wire ext_ram_wen;

    wire [31:0] base_ram_rdata;
    wire [31:0] ext_ram_rdata;

    assign mem_is_ext = mem_addr[22];
    assign mem_ready = 1'b1;
    assign mem_rdata = mem_is_ext ? ext_ram_rdata : base_ram_rdata;

    assign base_ram_wen = mem_valid && mem_wen && !mem_is_ext;
    assign ext_ram_wen = mem_valid && mem_wen && mem_is_ext;

    assign base_ram_addr = mem_addr[21:2];
    assign ext_ram_addr = mem_addr[21:2];
    assign base_ram_be_n = ~(mem_valid && !mem_is_ext ? mem_strb : 4'b0000);
    assign ext_ram_be_n = ~(mem_valid && mem_is_ext ? mem_strb : 4'b0000);
    assign base_ram_ce_n = ~(mem_valid && !mem_is_ext);
    assign ext_ram_ce_n = ~(mem_valid && mem_is_ext);
    assign base_ram_oe_n = ~base_ram_wen;
    assign ext_ram_oe_n = ~ext_ram_wen;
    assign base_ram_we_n = ~base_ram_wen;
    assign ext_ram_we_n = ~ext_ram_wen;

    assign base_ram_data = base_ram_wen ? mem_wdata : 32'bz;
    assign ext_ram_data = ext_ram_wen ? mem_wdata : 32'bz;
    assign base_ram_rdata = base_ram_data;
    assign ext_ram_rdata = ext_ram_data;

    MiniCPU u_cpu (
        .clk(clk_50M),
        .rst(reset_btn),
        .mem_valid(mem_valid),
        .mem_wen(mem_wen),
        .mem_addr(mem_addr),
        .mem_strb(mem_strb),
        .mem_wdata(mem_wdata),
        .mem_rdata(mem_rdata),
        .mem_ready(mem_ready),
        .halted(),
        .debug_pc(),
        .commit_valid(),
        .commit_pc()
    );

    // The minimal CPU has no UART, video, flash, or board-button device yet.
    assign txd = 1'b1;
    assign leds = 16'd0;
    assign dpy0 = 8'd0;
    assign dpy1 = 8'd0;
    assign flash_a = 23'd0;
    assign flash_d = 16'bz;
    assign flash_rp_n = 1'b1;
    assign flash_vpen = 1'b1;
    assign flash_ce_n = 1'b1;
    assign flash_oe_n = 1'b1;
    assign flash_we_n = 1'b1;
    assign flash_byte_n = 1'b1;
    assign video_red = 3'd0;
    assign video_green = 3'd0;
    assign video_blue = 2'd0;
    assign video_hsync = 1'b0;
    assign video_vsync = 1'b0;
    assign video_clk = clk_50M;
    assign video_de = 1'b0;

    wire unused_inputs = clk_11M0592 ^ clock_btn ^ touch_btn[0] ^ dip_sw[0] ^ rxd;

endmodule

`default_nettype wire
