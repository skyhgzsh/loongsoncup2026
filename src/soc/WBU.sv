`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module WBU (
    input  logic LSU_WBU_valid,
    input  WBU_t LSU_WBU_data,
    output logic WBU_LSU_ready,

    input  logic MUL_WBU_valid,
    input  WBU_t MUL_WBU_data,
    output logic WBU_MUL_ready,

    input  logic ALU_WBU_valid,
    input  WBU_t ALU_WBU_data,
    output logic WBU_ALU_ready,

    input  logic BJU_WBU_valid,
    input  WBU_t BJU_WBU_data,
    output logic WBU_BJU_ready,

    output logic WBU_ISU_valid,
    output WBU_t WBU_ISU_data
);

    always_comb begin
        WBU_LSU_ready = 1'b1;
        WBU_MUL_ready = !LSU_WBU_valid;
        WBU_ALU_ready = !LSU_WBU_valid && !MUL_WBU_valid;
        WBU_BJU_ready = !LSU_WBU_valid && !MUL_WBU_valid && !ALU_WBU_valid;

        WBU_ISU_valid = 1'b0;
        WBU_ISU_data  = '0;

        if (LSU_WBU_valid) begin
            WBU_ISU_valid = 1'b1;
            WBU_ISU_data  = LSU_WBU_data;
        end
        else if (MUL_WBU_valid) begin
            WBU_ISU_valid = 1'b1;
            WBU_ISU_data  = MUL_WBU_data;
        end
        else if (ALU_WBU_valid) begin
            WBU_ISU_valid = 1'b1;
            WBU_ISU_data  = ALU_WBU_data;
        end
        else if (BJU_WBU_valid) begin
            WBU_ISU_valid = 1'b1;
            WBU_ISU_data  = BJU_WBU_data;
        end
    end

endmodule
