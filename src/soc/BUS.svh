`ifndef BUS_SVH
`define BUS_SVH

`include "CFG.svh"
`include "ISA.svh"

package BUS;
    import CFG::*;
    import ISA::*;

    //==========================================================================
    // IFU
    //==========================================================================

    typedef struct packed {
        PC_t     PCsrc;
        PC_t     PCadd;
`ifdef SIMU
        Commit_t Commit;
`endif
    } BJU_IFU_t;

    typedef struct packed {
        PC_t     addr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } IFU_LSU_t;

    typedef struct packed {
        data_t   data;
`ifdef SIMU
        Commit_t Commit;
`endif
    } LSU_IFU_t;

    typedef struct packed {
        PC_t     PC;
        inst_t   inst;
        gpr_t    rs1;
        gpr_t    rs2;
        gpr_t    rd;
        logic    src2_Rk_Im;
`ifdef SIMU
        Commit_t Commit;
`endif
    } IFU_ISU_t;

    typedef struct packed {
        data_t   data;
        gpr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } WBU_t;

    typedef struct packed {
        data_t   src1;
        data_t   src2;
        gpr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_BJU_t;

    typedef struct packed {
        OpAlu_t  opalu;
        data_t   src1;
        data_t   src2;
        gpr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_ALU_t;

    typedef struct packed {
        data_t   src1;
        data_t   src2;
        gpr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_MUL_t;

    typedef struct packed {
        OpLsu_t  oplsu;
        waddr_t  addr;
        data_t   data;
        gpr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_LSU_t;

    /*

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


*/

endpackage

`endif  // BUS_SVH
