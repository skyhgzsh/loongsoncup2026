`timescale 1ns/1ps

module soc_smoke_tb;
    logic clk_50M = 1'b0;
    logic reset_btn = 1'b1;
    logic rxd = 1'b1;

    tri [31:0] base_ram_data;
    tri [31:0] ext_ram_data;
    wire [19:0] base_ram_addr;
    wire [3:0]  base_ram_be_n;
    wire        base_ram_ce_n;
    wire        base_ram_oe_n;
    wire        base_ram_we_n;
    wire [19:0] ext_ram_addr;
    wire [3:0]  ext_ram_be_n;
    wire        ext_ram_ce_n;
    wire        ext_ram_oe_n;
    wire        ext_ram_we_n;

    logic [31:0] base_mem [0:1023];
    logic [31:0] ext_mem  [0:1023];

    wire [15:0] leds;
    wire [7:0] dpy0;
    wire [7:0] dpy1;
    wire txd;
    wire [22:0] flash_a;
    tri [15:0] flash_d;
    wire flash_rp_n;
    wire flash_vpen;
    wire flash_ce_n;
    wire flash_oe_n;
    wire flash_we_n;
    wire flash_byte_n;
    wire [2:0] video_red;
    wire [2:0] video_green;
    wire [1:0] video_blue;
    wire video_hsync;
    wire video_vsync;
    wire video_clk;
    wire video_de;

    thinpad_top dut (
        .clk_50M,
        .clk_11M0592(1'b0),
        .clock_btn(1'b0),
        .reset_btn,
        .touch_btn('0),
        .dip_sw('0),
        .leds,
        .dpy0,
        .dpy1,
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
        .rxd,
        .flash_a,
        .flash_d,
        .flash_rp_n,
        .flash_vpen,
        .flash_ce_n,
        .flash_oe_n,
        .flash_we_n,
        .flash_byte_n,
        .video_red,
        .video_green,
        .video_blue,
        .video_hsync,
        .video_vsync,
        .video_clk,
        .video_de
    );

    assign base_ram_data = (!base_ram_ce_n && !base_ram_oe_n && base_ram_we_n)
                         ? base_mem[base_ram_addr[9:0]] : 32'bz;
    assign ext_ram_data  = (!ext_ram_ce_n && !ext_ram_oe_n && ext_ram_we_n)
                         ? ext_mem[ext_ram_addr[9:0]] : 32'bz;

    always @(posedge clk_50M) begin
        if (!base_ram_ce_n && !base_ram_we_n) begin
            if (!base_ram_be_n[0]) base_mem[base_ram_addr[9:0]][7:0]   <= base_ram_data[7:0];
            if (!base_ram_be_n[1]) base_mem[base_ram_addr[9:0]][15:8]  <= base_ram_data[15:8];
            if (!base_ram_be_n[2]) base_mem[base_ram_addr[9:0]][23:16] <= base_ram_data[23:16];
            if (!base_ram_be_n[3]) base_mem[base_ram_addr[9:0]][31:24] <= base_ram_data[31:24];
        end
        if (!ext_ram_ce_n && !ext_ram_we_n) begin
            if (!ext_ram_be_n[0]) ext_mem[ext_ram_addr[9:0]][7:0]   <= ext_ram_data[7:0];
            if (!ext_ram_be_n[1]) ext_mem[ext_ram_addr[9:0]][15:8]  <= ext_ram_data[15:8];
            if (!ext_ram_be_n[2]) ext_mem[ext_ram_addr[9:0]][23:16] <= ext_ram_data[23:16];
            if (!ext_ram_be_n[3]) ext_mem[ext_ram_addr[9:0]][31:24] <= ext_ram_data[31:24];
        end
    end

    always #10 clk_50M = ~clk_50M;

    initial begin
        bit passed;

        passed = 1'b0;
        for (int i = 0; i < 1024; i++) begin
            base_mem[i] = 32'h5000_0000;
            ext_mem[i]  = '0;
        end

        base_mem[0] = 32'h1438_8004; // lu12i.w r4, 0x1c400
        base_mem[1] = 32'h0281_6805; // addi.w   r5, r0, 0x5a
        base_mem[2] = 32'h2900_0085; // st.b     r5, r4, 0
        base_mem[3] = 32'h2800_0086; // ld.b     r6, r4, 0
        base_mem[4] = 32'h2900_0486; // st.b     r6, r4, 1
        base_mem[5] = 32'h5000_0000; // b .

        repeat (5) @(posedge clk_50M);
        reset_btn = 1'b0;

        for (int cycle = 0; cycle < 2000; cycle++) begin
            @(posedge clk_50M);
            if (ext_mem[0] === 32'h0000_5a5a) begin
                passed = 1'b1;
                break;
            end
        end

        if (!passed) begin
            $fatal(1, "CPU smoke timeout: ext[0]=%08x r4=%08x r5=%08x r6=%08x",
                   ext_mem[0], dut.u_CPU.u_ISU.reg_GPR[4],
                   dut.u_CPU.u_ISU.reg_GPR[5], dut.u_CPU.u_ISU.reg_GPR[6]);
        end

        $display("[SIM] CPU/LSU/thinpad_top smoke test passed");
        $finish;
    end
endmodule
