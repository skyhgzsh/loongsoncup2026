module DMY (
    input logic clk,
    input logic rst,

    input  logic a,
    output logic b
);

    logic c;

    always_comb begin
        b = c;
    end

    always_ff @(posedge clk) begin
        if (rst) c <= 0;
        else c <= c^~a;
    end

endmodule
