// Two-entry elastic buffer.  flu removes both the visible entry and the
// skid entry, so a redirect cannot leave a stale fetched instruction behind.
module SKD #(
    parameter type T = logic
) (
    input logic clk,
    input logic rst,
    input logic flu,

    input  logic in_valid,
    input  T     in_data,
    output logic in_ready,

`ifdef SIMU
    output logic trace_skd_valid,
    output T     trace_skd_data,
`endif

    output logic out_valid,
    output T     out_data,
    input  logic out_ready

);

    T     reg_data;
    T     skd_data;
    logic reg_valid;
    logic skd_valid;
    logic reg_valid_flu;
    logic skd_valid_flu;

    always_comb begin
        reg_valid_flu = reg_valid && !flu;
        skd_valid_flu = skd_valid && !flu;
        in_ready      = !skd_valid_flu;
        out_valid     = reg_valid_flu;
        out_data      = reg_data;
`ifdef SIMU
        trace_skd_valid = skd_valid_flu;
        trace_skd_data  = skd_data;
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_valid <= 1'b0;
            skd_valid <= 1'b0;
        end
        else begin
            if (!reg_valid_flu || out_ready) begin
                reg_valid <= skd_valid_flu ? skd_valid_flu : in_valid;
                reg_data  <= skd_valid_flu ? skd_data : in_data;
            end

            if (reg_valid_flu && !skd_valid_flu && !out_ready) begin
                skd_valid <= in_valid;
                skd_data  <= in_data;
            end
            else if (((!reg_valid_flu || out_ready) && skd_valid_flu) || flu) begin
                skd_valid <= 1'b0;
            end
        end
    end

endmodule
