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
        logic        jrl_en;
        logic        beq_en;
        logic [10:0] beq_src;
        PC_t         PCsrc;
        PC_t         PCadd;
`ifdef SIMU
        Commit_t     Commit;
`endif
    } BJU_OUT_t;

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
        agr_t        rs1;
        agr_t        rs2;
        agr_t        rd;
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
        agr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } WBU_t;

    typedef struct packed {
        OpAlu_t  opalu;
        data_t   src1;
        data_t   src2;
        agr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_ALU_t;

    typedef struct packed {
        data_t   src1;
        data_t   src2;
        agr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_MUL_t;

    typedef struct packed {
        OpLsu_t  oplsu;
        waddr_t  addr;
        data_t   data;
        agr_t    gr;
`ifdef SIMU
        Commit_t Commit;
`endif
    } ISU_LSU_t;

endpackage

`endif  // BUS_SVH
