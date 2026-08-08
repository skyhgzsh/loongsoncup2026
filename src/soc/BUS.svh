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
        decode_t decode;
`ifdef SIMU
        Commit_t Commit;
`endif
    } IFU_RFU_t;

endpackage

`endif  // BUS_SVH
