`timescale 1ns/1ps

module rbf_tb;
    localparam int ITEMS = 12;
    typedef logic [15:0] word_t;

    logic        clk;
    logic        rst;
    logic        flu;
    logic        in_valid;
    word_t       in_data;
    logic        in_ready;
    logic        out_valid;
    word_t       out_data;
    logic        out_ready;
    word_t       expected[$];

    RBF #(
        .T    (word_t),
        .ITEMS(ITEMS)
    ) dut (
        .clk,
        .rst,
        .flu,
        .in_valid,
        .in_data,
        .in_ready,
        .out_valid,
        .out_data,
        .out_ready
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (rst || flu) begin
            expected.delete();
        end
        else begin
            if (out_valid && out_ready) begin
                if (expected.size() == 0)
                    $fatal(1, "RBF produced data while the model was empty");
                if (out_data !== expected[0])
                    $fatal(1, "RBF order mismatch: got %04x expected %04x",
                           out_data, expected[0]);
                expected.pop_front();
            end
            if (in_valid && in_ready)
                expected.push_back(in_data);
        end
    end

    task automatic push_word(input word_t value);
        @(negedge clk);
        in_valid = 1'b1;
        in_data  = value;
        do @(posedge clk); while (!in_ready);
        @(negedge clk);
        in_valid = 1'b0;
    endtask

    initial begin
        clk       = 1'b0;
        rst       = 1'b1;
        flu       = 1'b0;
        in_valid  = 1'b0;
        in_data   = '0;
        out_ready = 1'b0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        for (int i = 0; i < ITEMS; i = i + 1)
            push_word(word_t'(i));

        if (in_ready !== 1'b0 || out_valid !== 1'b1)
            $fatal(1, "RBF did not report full after %0d pushes", ITEMS);

        @(negedge clk);
        out_ready = 1'b1;
        repeat (4) @(posedge clk);
        @(negedge clk);
        out_ready = 1'b0;

        // Keep occupancy constant while both pointers wrap. The requested
        // maybe_full policy clears the flag on every simultaneous transfer.
        for (int i = 0; i < 20; i = i + 1) begin
            @(negedge clk);
            in_valid  = 1'b1;
            in_data   = word_t'(32'h100 + i);
            out_ready = 1'b1;
            @(posedge clk);
        end
        @(negedge clk);
        in_valid  = 1'b0;
        out_ready = 1'b0;
        if (dut.maybe_full !== 1'b0)
            $fatal(1, "RBF did not clear maybe_full on simultaneous transfer");

        // Four more pushes fill the remaining slots after both pointers have
        // wrapped. Then drain every entry to verify the wrapped full/empty
        // distinction and the complete FIFO order.
        for (int i = 0; i < 4; i = i + 1)
            push_word(word_t'(32'h200 + i));
        if (in_ready !== 1'b0 || out_valid !== 1'b1)
            $fatal(1, "RBF did not report full after wrapped pushes");

        @(negedge clk);
        out_ready = 1'b1;
        repeat (ITEMS) @(posedge clk);
        @(negedge clk);
        out_ready = 1'b0;
        #1;
        if (expected.size() != 0 || out_valid !== 1'b0 || in_ready !== 1'b1)
            $fatal(1, "RBF did not report empty after wrapped drain");

        push_word(16'h1234);
        push_word(16'h5678);
        flu = 1'b1;
        @(posedge clk);
        @(negedge clk);
        flu = 1'b0;
        #1;
        if (out_valid !== 1'b0 || in_ready !== 1'b1)
            $fatal(1, "RBF flush did not restore the empty state");

        push_word(16'h55aa);
        @(negedge clk);
        out_ready = 1'b1;
        @(posedge clk);
        @(negedge clk);
        out_ready = 1'b0;
        #1;
        if (expected.size() != 0 || out_valid !== 1'b0)
            $fatal(1, "RBF did not return to empty after the final pop");

        $display("[SIM] RBF result passed");
        $finish;
    end

endmodule
