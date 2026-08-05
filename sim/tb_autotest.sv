`timescale 1ns/1ps

`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

// Local reproduction of the remote auto-test protocol (asm/supervisor/
// .auto_test/test.py):
//   WaitBoot -> RunA (A command writes the 44-byte program) -> RunD
//   (D command readback must equal the program) -> RunG (G command)
//   -> WaitG (0x06/0x07 tokens) -> Verify (ExtRAM fibonacci result).
//
// The 44-byte program is the repository fib loop with the final "b 0"
// replaced by "jirl r0,r1,0" so it returns to the monitor and produces
// the 0x07 token, exactly like the remote stage-3 test expects.
module autotest_tb;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic Rx  = 1'b1;
    logic Tx;

    tri  [31:0] base_ram_data;
    wire [19:0] base_ram_addr;
    wire [ 3:0] base_ram_be_n;
    wire        base_ram_ce_n;
    wire        base_ram_oe_n;
    wire        base_ram_we_n;

    tri  [31:0] ext_ram_data;
    wire [19:0] ext_ram_addr;
    wire [ 3:0] ext_ram_be_n;
    wire        ext_ram_ce_n;
    wire        ext_ram_oe_n;
    wire        ext_ram_we_n;

    CPU dut (
        .clk,
        .rst,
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
        .txd          (Tx),
        .rxd          (Rx)
    );

    sim_board_sram_model u_bse_mem (
        .clk  (clk),
        .data (base_ram_data),
        .addr (base_ram_addr),
        .be_n (base_ram_be_n),
        .ce_n (base_ram_ce_n),
        .oe_n (base_ram_oe_n),
        .we_n (base_ram_we_n)
    );

    sim_board_sram_model u_ext_mem (
        .clk  (clk),
        .data (ext_ram_data),
        .addr (ext_ram_addr),
        .be_n (ext_ram_be_n),
        .ce_n (ext_ram_ce_n),
        .oe_n (ext_ram_oe_n),
        .we_n (ext_ram_we_n)
    );

    always #5 clk = ~clk;

    //========================================================================
    // UART TX capture (SIMU: one bit per clock, sampled at negedge)
    //========================================================================

    logic       tx_frame;
    logic [7:0] tx_byte;
    int unsigned tx_bit;
    logic [7:0] tx_q[$];

    always @(negedge clk) begin
        if (rst) begin
            tx_frame <= 1'b0;
            tx_byte  <= '0;
            tx_bit   <= '0;
        end
        else begin
            if (!tx_frame) begin
                if (!Tx) begin
                    tx_frame <= 1'b1;
                    tx_bit   <= '0;
                    tx_byte  <= '0;
                end
            end
            else if (tx_bit < 8) begin
                tx_byte[tx_bit] <= Tx;
                tx_bit          <= tx_bit + 1;
            end
            else begin
                if (Tx !== 1'b1) begin
                    $fatal(1, "UART TX frame has no stop bit");
                end
                tx_q.push_back(tx_byte);
                tx_frame <= 1'b0;
            end
        end
    end

    //========================================================================
    // UART RX drive (same timing as tb_supervisor.sv)
    //========================================================================

    task automatic send_rx_byte(input logic [7:0] value);
        begin
            while (dut.u_LSU.u_URT.rx_ready !== 1'b0) @(posedge clk);
            @(negedge clk);
            Rx = 1'b0;
            @(posedge clk);
            for (int i = 0; i < 8; i = i + 1) begin
                @(negedge clk);
                Rx = value[i];
                @(posedge clk);
            end
            @(negedge clk);
            Rx = 1'b1;
            @(posedge clk);
            while (dut.u_LSU.u_URT.rx_ready !== 1'b1) @(posedge clk);
            while (dut.u_LSU.u_URT.rx_ready !== 1'b0) @(posedge clk);
        end
    endtask

    //========================================================================
    // Test data: fib loop (40 bytes) + jirl r0,r1,0 return (44 bytes total)
    //========================================================================

    localparam int TEST_LEN = 44;
    localparam logic [31:0] TEST_ADDR = 32'h1c10_0000;

    logic [7:0] test_bin [0:TEST_LEN-1] = '{
        8'h0c, 8'h04, 8'h80, 8'h02,   // addi.w r12,r0,1
        8'h0d, 8'h04, 8'h80, 8'h02,   // addi.w r13,r0,1
        8'h04, 8'h80, 8'h38, 8'h14,   // lu12i.w r4,0x1c400
        8'h85, 8'h80, 8'h80, 8'h02,   // addi.w r5,r4,32
        8'h8e, 8'h35, 8'h10, 8'h00,   // add.w  r14,r12,r13
        8'hac, 8'h01, 8'h80, 8'h02,   // addi.w r12,r13,0
        8'hcd, 8'h01, 8'h80, 8'h02,   // addi.w r13,r14,0
        8'h8e, 8'h00, 8'h80, 8'h29,   // st.w   r14,r4,0
        8'h84, 8'h10, 8'h80, 8'h02,   // addi.w r4,r4,4
        8'h85, 8'hec, 8'hff, 8'h5f,   // bne    r4,r5,-20
        8'h20, 8'h00, 8'h00, 8'h4c    // jirl   r0,r1,0
    };

    function automatic data_t fib_expected(input int index);
        case (index)
            0: fib_expected = 32'd2;
            1: fib_expected = 32'd3;
            2: fib_expected = 32'd5;
            3: fib_expected = 32'd8;
            4: fib_expected = 32'd13;
            5: fib_expected = 32'd21;
            6: fib_expected = 32'd34;
            7: fib_expected = 32'd55;
            default: fib_expected = 'x;
        endcase
    endfunction

    int unsigned elapsed_cycles;
    int unsigned max_cycles = 5_000_000;
    string       bse_mif;
    logic        timeout_flag;

    always @(posedge clk) begin
        if (rst) elapsed_cycles <= '0;
        else elapsed_cycles <= elapsed_cycles + 1;
    end

    task automatic check_timeout(input string stage);
        begin
            if (elapsed_cycles > max_cycles) begin
                $fatal(1, "[FAIL][TIMEOUT] state=%s limit=%0d cycles", stage, max_cycles);
            end
        end
    endtask

    task automatic send_byte(input logic [7:0] value);
        begin
            send_rx_byte(value);
        end
    endtask

    task automatic send_word(input logic [31:0] value);
        begin
            send_rx_byte(value[7:0]);
            send_rx_byte(value[15:8]);
            send_rx_byte(value[23:16]);
            send_rx_byte(value[31:24]);
        end
    endtask

    task automatic wait_tx_count(input int unsigned count, input string stage);
        begin
            while (tx_q.size() < count) begin
                @(posedge clk);
                check_timeout(stage);
            end
        end
    endtask

    task automatic check_readback();
        logic [7:0] expected [0:TEST_LEN-1];
        begin
            wait_tx_count(TEST_LEN, "RunD");
            for (int i = 0; i < TEST_LEN; i = i + 1) begin
                expected[i] = tx_q.pop_front();
            end
            for (int i = 0; i < TEST_LEN; i = i + 1) begin
                if (expected[i] !== test_bin[i]) begin
                    $fatal(1, "D readback[%0d] = %02x, expected %02x",
                           i, expected[i], test_bin[i]);
                end
            end
            $display("[SIM] Program memory content verified (%0d bytes)", TEST_LEN);
        end
    endtask

    task automatic wait_token(input logic [7:0] token, input string stage);
        begin
            while (1) begin
                while (tx_q.size() == 0) begin
                    @(posedge clk);
                    check_timeout(stage);
                end
                if (tx_q.pop_front() == token) break;
            end
        end
    endtask

    task automatic check_result();
        begin
            for (int i = 0; i < 8; i = i + 1) begin
                if (u_ext_mem.mem[i] !== fib_expected(i)) begin
                    $fatal(1, "fib[%0d] = %08x, expected %08x",
                           i, u_ext_mem.mem[i], fib_expected(i));
                end
            end
            $display("[SIM] Data memory content verified (fibonacci result)");
        end
    endtask

    initial begin
        int unsigned addr;
        int unsigned start_cycle;

        u_bse_mem.clear();
        u_ext_mem.clear();

        if (!$value$plusargs("BSE_MIF=%s", bse_mif)) begin
            $fatal(1, "BSE_MIF is required for autotest simulation");
        end
        u_bse_mem.load_memb(bse_mif);
        void'($value$plusargs("CYCLES=%d", max_cycles));

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // WaitBoot
        wait_tx_count(38, "WaitBoot");
        begin
            logic [7:0] boot [0:37];
            logic [7:0] expected_boot [0:37] = '{
                "M","O","N","I","T","O","R"," ",
                "f","o","r"," ","L","o","o","n",
                "g","a","r","c","h","3","2"," ",
                "-"," ","i","n","i","t","i","a",
                "l","i","z","e","d","."
            };
            for (int i = 0; i < 38; i = i + 1) begin
                boot[i] = tx_q.pop_front();
                if (boot[i] !== expected_boot[i]) begin
                    $fatal(1, "boot byte[%0d] = %c, expected %c",
                           i, boot[i], expected_boot[i]);
                end
            end
        end
        $display("[SIM] Monitor initialized");

        // RunA: write the 44-byte program in 4-byte chunks.
        addr = TEST_ADDR;
        for (int i = 0; i < TEST_LEN / 4; i = i + 1) begin
            send_byte("A");
            send_word(addr + 32'(4 * i));
            send_word(32'd4);
            send_byte(test_bin[4 * i + 0]);
            send_byte(test_bin[4 * i + 1]);
            send_byte(test_bin[4 * i + 2]);
            send_byte(test_bin[4 * i + 3]);
        end
        $display("[SIM] User program written (%0d bytes at %08x)", TEST_LEN, TEST_ADDR);

        // RunD: read back and verify the program memory content.
        tx_q.delete();
        send_byte("D");
        send_word(TEST_ADDR);
        send_word(TEST_LEN);
        check_readback();

        // RunG/WaitG: jump, expect 0x06 then 0x07.
        tx_q.delete();
        send_byte("G");
        send_word(TEST_ADDR);
        wait_token(8'h06, "RunG");
        start_cycle = elapsed_cycles;
        $display("[SIM] TIMERSET 0x06 at cycle %0d", start_cycle);
        wait_token(8'h07, "WaitG");
        $display("[SIM] TIMETOKEN 0x07 at cycle %0d (interval %0d cycles)",
                 elapsed_cycles, elapsed_cycles - start_cycle);

        // Verify
        check_result();
        $display("[SIM] AUTO-TEST PASSED");
        @(negedge clk);
        $finish;
    end

endmodule
