`ifndef BUS_SVH
`define BUS_SVH

`include "CFG.svh"
`include "ISA.svh"

package BUS;
    import CFG::*;
    import ISA::*;

    // Memory

    typedef struct packed {
        logic      wen;
        addr_sub_t addr;
        strb_t     strb;
        logic      sign;
        data_t     wdata;
        // extra: destination register index (gpr_t) used by LSU/MEM to write back to the correct register
        gpr_t      extra;
`ifdef SIMU
        Commit_t   Commit;
`endif
    } MEM_req_t;

    typedef struct packed {
        data_t   rdata;
        gpr_t    extra;
`ifdef SIMU
        Commit_t Commit;
`endif
    } MEM_rsp_t;

    // Bus

    typedef struct packed {
        // real_PC: PC_t [22:2] covers only the RAM region (21-bit); see CFG.svh PC_t comments for details.
        PC_t     real_PC;
`ifdef SIMU
        Commit_t Commit;
`endif
    } BUS_PC_t;

    typedef MEM_req_t ICU_MEM_t;

    typedef MEM_rsp_t MEM_ICU_t;

    typedef struct packed {
        PC_t     PC;
        inst_t   inst;
`ifdef SIMU
        Commit_t Commit;
`endif
    } IFU_ISU_t;

    typedef struct packed {
        data_t   src1;
        data_t   src2;
        gpr_t    rd;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_MUL_t;

    typedef struct packed {
        gpr_t    rd;
        data_t   data;
`ifdef SIMU
        Commit_t Commit;
`endif
    } GPR_W_t;

endpackage

`endif  // BUS_SVH
