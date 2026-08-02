// Parameterized ring-buffer FIFO with an elastic valid/ready interface.
// The head entry is exposed at out_data; entries after the head are retained
// in order until the consumer accepts the head.
module RBF #(
    parameter type T = logic,
    parameter int  ITEMS = 2
) (
    input logic clk,
    input logic rst,
    input logic flu,

    input  logic in_valid,
    input  T     in_data,
    output logic in_ready,

`ifdef SIMU
    // Index zero is reserved for the visible head. The remaining entries are
    // presented in age order for cycle-accurate pipeline observation.
    output logic trace_skd_valid [0:ITEMS-1],
    output T     trace_skd_data  [0:ITEMS-1],
`endif

    output logic out_valid,
    output T     out_data,
    input  logic out_ready
);

    localparam int PTR_W = (ITEMS <= 1) ? 1 : $clog2(ITEMS);
    typedef logic [PTR_W-1:0] ptr_t;

    T       data_mem [0:ITEMS-1];
    ptr_t   rd_ptr;
    ptr_t   wr_ptr;
    logic   maybe_full;
    logic   full;
    logic   empty;
    logic   push;
    logic   pop;

`ifdef SIMU
    int trace_occupancy;

    function automatic int trace_index(input ptr_t base, input int offset);
        int index;
        begin
            index = int'(base) + offset;
            while (index >= ITEMS)
                index = index - ITEMS;
            trace_index = index;
        end
    endfunction
`endif

    function automatic ptr_t ptr_inc(input ptr_t ptr);
        if (ptr == ptr_t'(ITEMS - 1)) begin
            ptr_inc = '0;
        end
        else begin
            ptr_inc = ptr + 1'b1;
        end
    endfunction

    always_comb begin
        full      = (rd_ptr == wr_ptr) && maybe_full;
        empty     = (rd_ptr == wr_ptr) && !maybe_full;
        out_valid = !rst && !flu && !empty;
        out_data  = data_mem[rd_ptr];
        in_ready  = !rst && !flu && !full;
    end

    always_comb begin
        push = in_valid && in_ready;
        pop  = out_valid && out_ready;
    end

`ifdef SIMU
    always_comb begin
        if (full) begin
            trace_occupancy = ITEMS;
        end
        else if (empty) begin
            trace_occupancy = 0;
        end
        else if (wr_ptr > rd_ptr) begin
            trace_occupancy = int'(wr_ptr) - int'(rd_ptr);
        end
        else begin
            trace_occupancy = ITEMS - int'(rd_ptr) + int'(wr_ptr);
        end

        for (int i = 0; i < ITEMS; i = i + 1) begin
            trace_skd_valid[i] = (i != 0) && (i < trace_occupancy) && !rst && !flu;
            trace_skd_data[i]  = data_mem[trace_index(rd_ptr, i)];
        end
        trace_skd_valid[0] = 1'b0;
        trace_skd_data[0]  = out_data;
    end
`endif

    always_ff @(posedge clk) begin
        if (rst || flu) begin
            rd_ptr     <= '0;
            wr_ptr     <= '0;
            maybe_full <= 1'b0;
        end
        else begin
            if (push) begin
                data_mem[wr_ptr] <= in_data;
                wr_ptr           <= ptr_inc(wr_ptr);
            end
            if (pop) begin
                rd_ptr <= ptr_inc(rd_ptr);
            end

            unique case ({push, pop})
                2'b10: maybe_full <= 1'b1;
                2'b01: maybe_full <= 1'b0;
                2'b11: maybe_full <= 1'b0;
                default: maybe_full <= maybe_full;
            endcase
        end
    end

    initial begin
        if (ITEMS < 1)
            $fatal(1, "RBF ITEMS must be at least one");
    end

endmodule
