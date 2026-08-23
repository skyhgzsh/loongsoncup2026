`ifndef CFG_SVH
`define CFG_SVH

package CFG;

    //==========================================================================
    // Const
    //==========================================================================

    // ISA - Data Widths

    localparam int BYTE_W = 8;
    localparam int DATA_W = 32;

    // ISA - Architecture

    localparam int ARCH_GPR_CNT = 32;

    // ISA - Init

    localparam logic [31:0] INIT_PC = 32'h1C000000;

    // SOC - RAM

    localparam logic [31:0] RAM_SIZE = 32'h00400000;
    localparam int RAM_COUNT = 2;

    localparam logic [31:0] BASE_RAM_START = 32'h1C000000;
    localparam logic [31:0] EXT_RAM_START = 32'h1C400000;

    // SOC - UART

    // UART register offsets (16550-compatible subset):
    //   +0 DATA (R/W), +1 DLH (W, DLAB=1), +2 FCR (W), +3 LCR (R/W), +4 MCR (W), +5 STATUS (R)
    localparam logic [31:0] UART_BASE_ADDR = 32'h1F000000;
    localparam logic [31:0] UART_DATA_OFFS = 32'h00000000;
    localparam logic [31:0] UART_CTRL_OFFS = 32'h00000003;
    localparam logic [31:0] UART_STAT_OFFS = 32'h00000005;

    localparam int UART_BAUD = 115200;

    //==========================================================================
    // Configurable
    //==========================================================================

    // Architecture

    localparam int INST_W = 29;
    localparam int PHY_GPR_CNT = 48;

    // Memory Map

    localparam int ADDR_TOTAL_W = 25;

    // MEM

`ifdef FREQ
    localparam int CLK_FREQ = `FREQ;
`else
    // Keep the no-`FREQ fallback in sync with the committed clk_boost XCI.
    // The isolated build script (build_thinpad_fpga.sh) always overrides this
    // with `FREQ; the standard run_vivado flow does not, so a stale value
    // here silently skews the UART baud divider and RAM cycle count.
    localparam int CLK_FREQ = 175_000_000;
`endif

    // SRAM controller target frequency.

    localparam int RAM_FREQ = 67_000_000;

    //==========================================================================
    // Calculated
    //==========================================================================

    // Widths & Types - Main

    localparam int DATA_H = DATA_W - 1;
    localparam int DATA_L = 0;
    typedef logic [DATA_H:DATA_L] data_t;

    localparam int INST_H = INST_W - 1;
    localparam int INST_L = 0;
    typedef logic [INST_H:INST_L] inst_t;

    localparam int ARCH_GPR_W = $clog2(ARCH_GPR_CNT);
    localparam int ARCH_GPR_H = ARCH_GPR_W - 1;
    localparam int ARCH_GPR_L = 0;
    typedef logic [ARCH_GPR_H:ARCH_GPR_L] agr_t;

    localparam int PHY_GPR_W = $clog2(PHY_GPR_CNT);
    localparam int PHY_GPR_H = PHY_GPR_W - 1;
    localparam int PHY_GPR_L = 0;
    typedef logic [PHY_GPR_H:PHY_GPR_L] pgr_t;

    localparam int FLT_CNT = PHY_GPR_CNT - ARCH_GPR_CNT;
    localparam int FLT_W = $clog2(FLT_CNT);
    localparam int FLT_H = FLT_W - 1;
    localparam int FLT_L = 0;
    typedef logic [FLT_H:FLT_L] flt_t;


    // Widths & Types - Address & PC

    localparam int STRB_W = DATA_W / BYTE_W;
    localparam int STRB_H = STRB_W - 1;
    localparam int STRB_L = 0;
    typedef logic [STRB_H:STRB_L] strb_t;

    localparam int ADDR_H = ADDR_TOTAL_W - 1;
    localparam int ADDR_L = $clog2(STRB_W);
    typedef logic [ADDR_H:ADDR_L] addr_t;
    typedef logic [ADDR_H:0] waddr_t;

    localparam int ADDR_SUB_W = $clog2(RAM_SIZE / $unsigned(STRB_W));
    localparam int ADDR_SUB_L = ADDR_L;
    localparam int ADDR_SUB_H = ADDR_SUB_L + ADDR_SUB_W - 1;
    typedef logic [ADDR_SUB_H:ADDR_SUB_L] addr_sub_t;

    localparam int ADDR_DOM_H = ADDR_H;
    localparam int ADDR_DOM_L = ADDR_SUB_H + 1;
    typedef logic [ADDR_DOM_H:ADDR_DOM_L] addr_dom_t;

    // PC_t covers only BaseRAM + ExtRAM region; cannot represent jumps to UART or other MMIO.
    // Top 9 bits are fixed by pc_ext to 8'h1C, 1'b0
    localparam int PC_H = ADDR_SUB_H + $clog2(RAM_COUNT);  // 2 RAMs
    localparam int PC_L = ADDR_L;
    typedef logic [PC_H:PC_L] PC_t;

    function automatic logic [31:0] pc_ext(PC_t pc);
        // Expand compressed PC_t (21 bits, [22:2]) to 32-bit address. Hard-wired to 0x1C000000 region; bit[23] is always 0.
        return {8'h1C, 1'b0, pc, 2'b0};
    endfunction

    // Memory Map Ranges

    localparam addr_dom_t BSE_DOM = BASE_RAM_START[ADDR_DOM_H:ADDR_DOM_L];
    localparam addr_dom_t EXT_DOM = EXT_RAM_START[ADDR_DOM_H:ADDR_DOM_L];
    localparam addr_dom_t URT_DOM = UART_BASE_ADDR[ADDR_DOM_H:ADDR_DOM_L];

    //==========================================================================
    // Debug
    //==========================================================================

`ifdef SIMU
    typedef struct packed {
        // basic
        logic [31:0] cntr;  // PCU, ICU, redirect
        logic [31:0] PC;    // PCU, ICU, redirect
        logic [31:0] inst;  // ICU
        // exec
        logic [31:0] NPC;   // ICU, redirect
        logic [31:0] addr;  // LSU
        logic [2:0]  len;   // LSU
        logic        wen;   // LSU
        logic        sign;  // LSU
        logic [31:0] data;  // LSU, ALU, MUL, BSE, EXT, URT
        logic [4:0]  rd;    // ISU
    } Commit_t;

    // One sampled instruction location in the simulation-only pipeline trace.
    // Every registered pipeline slot is exposed: each two-entry elastic
    // buffer contributes its reg (the stage itself) and its extra skid slot
    // (*_SKD), and every multi-cycle unit exposes its internal stages.
    //
    // Channel naming: the Konata renderer maps each stage to a short code.
    //   U<stage>  : the stage's own register
    //   R<stage>W : a result held at the writeback boundary of that stage
    //   S<src><dst>: the skid slot between a producer and its consumer
    //
    // lane  stage               module / slot           code
    // ------------------------------------------------------------------
    //  0    KonataIFU           IFU reg                UF
    //  1    KonataIFU_SKD       IFU -> RAU skid        SFR
    //  2    KonataRAU           RAU reg                UR
    //  3    KonataRAU_SKD       RAU -> RFU skid        SRR
    //  4    KonataRFU           RFU reg                URF
    //  5    KonataRFU_SKD       RFU -> BPU skid        SRF
    //  6    KonataBPU           BPU reg                UP
    //  7    KonataBPU_SKD       BPU -> XIU skid        SPX
    //  8    KonataIXU           XIU issue slot         UX
    //  9    KonataALU_WBU_SKD   XIU ALU WBU skid       SAW
    // 10    KonataALU_WBU       XIU ALU WBU reg        RAW
    // 11    KonataMUL0          MUL s0                 UM0
    // 12    KonataMUL1          MUL s1                 UM1
    // 13    KonataMUL_WBU       MUL writeback (s1)     RMW
    // 14    KonataLSU           LSU request reg        UL
    // 15    KonataBSE_REQ       BaseRAM request         UB
    // 16    KonataBSE_RSP       BaseRAM response        RBW
    // 17    KonataEXT_REQ       ExtRAM request          UE
    // 18    KonataEXT_RSP       ExtRAM response         REW
    // 19    KonataURT_REQ       UART request            UU
    // 20    KonataURT_RSP       UART response           RUW
    // 21    KonataWBU_SKD       RRU WBU skid            SWW
    // 22    KonataWBU           RRU WBU reg (retire)    UW
    // (KonataLSU_RSP and KonataMUL2 are kept for source compatibility but
    //  no lane uses them: LSU responses surface through BSE/EXT/URT_RSP,
    //  and the multiply writeback is exposed as KonataMUL_WBU.)
    typedef enum logic [4:0] {
        KonataNone,
        KonataIFU,
        KonataIFU_SKD,
        KonataRAU,
        KonataRAU_SKD,
        KonataRFU,
        KonataRFU_SKD,
        KonataBPU,
        KonataBPU_SKD,
        KonataIXU,
        KonataALU_WBU_SKD,
        KonataALU_WBU,
        KonataMUL0,
        KonataMUL1,
        KonataMUL2,
        KonataMUL_WBU,
        KonataLSU,
        KonataLSU_RSP,
        KonataBSE_REQ,
        KonataBSE_RSP,
        KonataEXT_REQ,
        KonataEXT_RSP,
        KonataURT_REQ,
        KonataURT_RSP,
        KonataWBU_SKD,
        KonataWBU
    } KonataStage_t;

    typedef struct packed {
        logic         valid;
        KonataStage_t stage;
        Commit_t      Commit;
    } KonataLane_t;

    localparam int KONATA_LANE_COUNT = 32;
`endif

endpackage

`endif  // CFG_SVH
