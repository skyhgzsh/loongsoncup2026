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
        logic    flush_valid;
        PC_t     flush_PC;
`ifdef SIMU
        Commit_t Commit;
`endif
    } XIU_OUT_t;

    typedef struct packed {
        addr_sub_t addr;
`ifdef SIMU
        Commit_t   Commit;
`endif
    } IFU_RAM_t;

    typedef struct packed {
        data_t   data;
`ifdef SIMU
        Commit_t Commit;
`endif
    } RAM_IFU_t;

    typedef struct packed {
        PC_t     PC;
        agr_t    rs1;
        agr_t    rs2;
        agr_t    rd;
        inst_t   inst;
`ifdef SIMU
        Commit_t Commit;
`endif
    } IFU_RFU_t;

    //==========================================================================
    // RRU
    //==========================================================================

    typedef struct packed {
        pgr_t    prd;
        pgr_t    old_wd;
        data_t   wdata;
`ifdef SIMU
        Commit_t Commit;
`endif
    } WBU_t;

    typedef struct packed {
        pgr_t  prs;
        data_t rdata;
        logic  ready;
        Fu_t   rsrc;
    } Rsrc_t;

    typedef struct packed {
        pgr_t  prs1;
        src1_t src1_type;

        pgr_t  prs2;
        src2_t src2_type;

        agr_t ard;
        pgr_t prd;
        pgr_t old_wd;

        Fu_t         Fu;
        logic [2:0]  OpSub;
        logic [20:0] imm;
        PC_t         PC;
`ifdef SIMU
        Commit_t     Commit;
`endif
    } RAU_RFU_t;

    typedef struct packed {
        Rsrc_t Rs1;
        Rsrc_t Rs2;

        agr_t ard;
        pgr_t prd;
        pgr_t old_wd;
        Fu_t  old_Fu;

        Fu_t         Fu;
        logic [2:0]  OpSub;
        logic [20:0] imm;
        PC_t         PC;
`ifdef SIMU
        Commit_t     Commit;
`endif
    } RFU_XIU_t;

endpackage

`endif  // BUS_SVH
