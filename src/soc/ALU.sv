`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module ALU (
    input  logic     ISU_ALU_valid,
    input  ISU_ALU_t ISU_ALU_data,
    output logic     ALU_ISU_ready,

`ifdef SIMU
    output logic    trace_valid,
    output Commit_t trace_commit,
`endif

    output logic ALU_WBU_valid,
    output WBU_t ALU_WBU_data,
    input  logic WBU_ALU_ready

);

    always_comb begin
        ALU_ISU_ready = WBU_ALU_ready;

        ALU_WBU_valid   = ISU_ALU_valid;
        ALU_WBU_data.gr = ISU_ALU_data.gr;

        unique case (ISU_ALU_data.opalu)
            AluAdd: ALU_WBU_data.data = ISU_ALU_data.src1 + ISU_ALU_data.src2;
            AluSub: ALU_WBU_data.data = ISU_ALU_data.src1 - ISU_ALU_data.src2;
            AluSlt: ALU_WBU_data.data = {{31'b0}, $signed(ISU_ALU_data.src1) < $signed(ISU_ALU_data.src2)};
            AluAnd: ALU_WBU_data.data = ISU_ALU_data.src1 & ISU_ALU_data.src2;
            AluBor: ALU_WBU_data.data = ISU_ALU_data.src1 | ISU_ALU_data.src2;
            AluXor: ALU_WBU_data.data = ISU_ALU_data.src1 ^ ISU_ALU_data.src2;
            AluSll: ALU_WBU_data.data = ISU_ALU_data.src1 << ISU_ALU_data.src2[4:0];
            AluSrl: ALU_WBU_data.data = ISU_ALU_data.src1 >> ISU_ALU_data.src2[4:0];
        endcase

`ifdef SIMU
        ALU_WBU_data.Commit      = ISU_ALU_data.Commit;
        ALU_WBU_data.Commit.data = ALU_WBU_data.data;

        // Expose the result-producing point directly to Konata.  This also
        // covers FuBju instructions because they execute through this ALU.
        trace_valid  = ALU_WBU_valid;
        trace_commit = ALU_WBU_data.Commit;
`endif
    end

endmodule
