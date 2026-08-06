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
        logic    flush_jrl;
        logic    flush_bne;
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
        PC_t         PC;
        gpr_t        rs1;
        gpr_t        rs2;
        gpr_t        rd;
        src1_t       src1_type;
        src2_t       src2_type;
        Fu_t         Fu;
        logic [2:0]  OpSub;
        logic [20:0] imm;
`ifdef SIMU
        Commit_t     Commit;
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
        OpAlu_t  opalu;
        data_t   src1;
        data_t   src2;
        gpr_t    gr;
        gpr_t    rs1;
        gpr_t    rs2;
        // Source operands may be issued before the register file is ready;
        // rs{1,2}_valid=0 means the ALU must bypass the value from the
        // WBU->ISU writeback stream when it matches rs{1,2}.
        logic    rs1_valid;
        logic    rs2_valid;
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

endpackage

`endif  // BUS_SVH
