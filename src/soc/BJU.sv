`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;

module BJU (
    input  logic     ISU_BJU_valid,
    input  ISU_BJU_t ISU_BJU_data,
    output logic     BJU_ISU_ready,

    output logic BJU_WBU_valid,
    output WBU_t BJU_WBU_data,
    input  logic WBU_BJU_ready
);

    always_comb begin
        BJU_ISU_ready = WBU_BJU_ready;

        BJU_WBU_valid = ISU_BJU_valid;
        BJU_WBU_data.data = ISU_BJU_data.src1 + ISU_BJU_data.src2;
        BJU_WBU_data.gr   = ISU_BJU_data.gr;
`ifdef SIMU
        BJU_WBU_data.Commit      = ISU_BJU_data.Commit;
        BJU_WBU_data.Commit.data = BJU_WBU_data.data;
`endif
    end

endmodule
