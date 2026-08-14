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
        PC_t     addr;    // carries the BSE/EXT domain bit [22]
`ifdef SIMU
        Commit_t Commit;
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
        byp_t  byp;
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
        logic        imm_zero;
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
        byp_t old_Fu;

        Fu_t         Fu;
        logic [2:0]  OpSub;
        logic [20:0] imm;
        PC_t         PC;
`ifdef SIMU
        Commit_t     Commit;
`endif
    } RFU_XIU_t;

    //==========================================================================
    // XIU
    //==========================================================================

    typedef struct packed {
        data_t   src1;
        data_t   src2;
        pgr_t    prd;
        pgr_t    old_wd;
`ifdef SIMU
        Commit_t Commit;
`endif
    } XIU_MUL_t;

    typedef struct packed {
        logic [2:0] op;
        strb_t      be_n;
        waddr_t     addr;
        data_t      data;
        Rsrc_t      Rs2;     // store data source; may arrive via LSU bypass
        pgr_t       prd;
        pgr_t       old_wd;
`ifdef SIMU
        Commit_t    Commit;
`endif
    } XIU_LSU_t;

endpackage

`endif  // BUS_SVH
