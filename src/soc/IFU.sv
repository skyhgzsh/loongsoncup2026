`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module IFU (
    input logic clk,
    input logic rst,

    input logic     BJU_OUT_valid,
    input BJU_OUT_t BJU_OUT_data,

    output logic     IFU_ISU_valid,
    output IFU_ISU_t IFU_ISU_data,
    input  logic     ISU_IFU_ready,

`ifdef SIMU
    // Konata observation points: IFU core output (before the skid) and the
    // elastic buffer's extra skid entry.
    output logic     trace_core_valid,
    output IFU_ISU_t trace_core_data,
    output logic     trace_skd_valid,
    output IFU_ISU_t trace_skd_data,
`endif

    output logic     IFU_LSU_valid,
    output IFU_LSU_t IFU_LSU_data,
    input  logic     LSU_IFU_ready,
    input  logic     LSU_IFU_valid,
    input  LSU_IFU_t LSU_IFU_data,
    output logic     IFU_LSU_ready
);

    // IFU core fetch output feeds the internal two-entry elastic buffer;
    // IFU_ISU_valid/data are the buffer's outputs toward ISU.
    logic     ifu_isu_core_valid;
    IFU_ISU_t ifu_isu_core_data;
    logic     ifu_isu_core_ready;

    // Two-entry elastic buffer state (same behavior as SKD, kept local so
    // the redirect predicate and the buffer control share one module).
    IFU_ISU_t reg_data;
    IFU_ISU_t skd_data;
    logic     reg_valid;
    logic     skd_valid;
    logic     reg_valid_flu;
    logic     skd_valid_flu;

    //==========================================================================
    // Type and Width
    //==========================================================================

    // |23|22|21|20|19|18|17|16|15|14|13|12|11|10|09|08|07|06|05|04|03|02|
    // |                   TOP                   | TAG |I|     OFF       |

    localparam int InstPerLine = 32;
    localparam int OFF_W = $clog2(InstPerLine);
    localparam int OFF_L = PC_L;
    localparam int OFF_H = OFF_L + OFF_W - 1;
    typedef logic [OFF_H:OFF_L] off_t;

    localparam int LinePerCash = 2;
    localparam int IDX_W = $clog2(LinePerCash);
    localparam int IDX_L = OFF_H + 1;
    localparam int IDX_H = IDX_L + IDX_W - 1;
    typedef logic [IDX_H:IDX_L] idx_t;

    localparam int InstPerCash = InstPerLine * LinePerCash;

    localparam int TAG_W = 2;
    localparam int TAG_L = IDX_H + 1;
    localparam int TAG_H = TAG_L - 1 + TAG_W;
    typedef logic [TAG_H:TAG_L] tag_t;

    localparam int TOP_L = TAG_H + 1;
    localparam int TOP_H = PC_H;
    typedef logic [TOP_H:TOP_L] top_t;

    typedef enum logic {
        RUNNING,
        FILLING
    } state_t;

    //==========================================================================
    // Register
    //==========================================================================

    top_t PCU_top;
    tag_t PCU_tag;
    idx_t PCU_idx;
    off_t PCU_off;
`ifdef SIMU
    logic [31:0] PCU_cntr;
`endif

    state_t ICU_state;

    top_t ICU_top;
    tag_t ICU_tag;
    idx_t ICU_idx;
    off_t req_off;
    logic req_end;
    off_t rsp_off;
    // logic rsp_end;

    logic [LinePerCash-1:0] ICU_valid;

    tag_t  ICU_idxtag[LinePerCash-1:0];
    inst_t ICU_inst  [InstPerCash-1:0];
`ifdef SIMU
    data_t ICU_rawinst[InstPerCash-1:0];
`endif

    //==========================================================================
    // ICU
    //==========================================================================

    inst_legal_t inst_comp_out;

    logic hit_top;
    logic hit_idxtag;
    logic hit_valid;
    logic hit;

    inst_t     ICU_inst_out;
    inst_dec_t ICU_inst_dec;

    logic bju_flush;
    assign bju_flush = BJU_OUT_valid && (BJU_OUT_data.jrl_en || (BJU_OUT_data.beq_en && &BJU_OUT_data.beq_src));
    PC_t bju_PC;

    logic out_shake;
    PC_t  nxt_PC;

    always_ff @(posedge clk) begin
        if (ICU_state == FILLING && LSU_IFU_valid && IFU_LSU_ready) begin
            ICU_inst[{ICU_idx, rsp_off}] <= inst_comp_out.inst_cmp;
`ifdef SIMU
            ICU_rawinst[{ICU_idx, rsp_off}] <= LSU_IFU_data.data;
`endif
        end
    end

    //==========================================================================
    // Comb Calc
    //==========================================================================

    always_comb begin
        ifu_isu_core_data = '0;
        IFU_LSU_data      = '0;

        inst_comp_out = inst_compress(LSU_IFU_data.data, {ICU_top, ICU_tag, ICU_idx, rsp_off});

        hit_top    = ~|(PCU_top ^ ICU_top);
        hit_idxtag = PCU_tag == ICU_idxtag[PCU_idx];
        hit_valid  = ICU_valid[PCU_idx];
        hit        = hit_top && hit_idxtag && hit_valid;

        ICU_inst_out = ICU_inst[{PCU_idx, PCU_off}];

        ICU_inst_dec = inst_decode(ICU_inst_out, {PCU_top, PCU_tag, PCU_idx, PCU_off});

        nxt_PC = ICU_inst_dec.NPC;

        bju_PC = BJU_OUT_data.PCsrc + BJU_OUT_data.PCadd;

        ifu_isu_core_valid          = !rst && !bju_flush && ICU_state == RUNNING && hit;
        ifu_isu_core_data.PC        = {PCU_top, PCU_tag, PCU_idx, PCU_off};
        ifu_isu_core_data.rs1       = ICU_inst_dec.rs1;
        ifu_isu_core_data.rs2       = ICU_inst_dec.rs2;
        ifu_isu_core_data.rd        = ICU_inst_dec.rd;
        ifu_isu_core_data.src1_type = ICU_inst_dec.src1_type;
        ifu_isu_core_data.src2_type = ICU_inst_dec.src2_type;
        ifu_isu_core_data.Fu        = ICU_inst_dec.Fu;
        ifu_isu_core_data.OpSub     = ICU_inst_dec.OpSub;
        ifu_isu_core_data.imm       = ICU_inst_dec.imm;
        out_shake                   = ifu_isu_core_valid && ifu_isu_core_ready;

`ifdef SIMU
        // Keep the original 32-bit instruction for difftest/Konata while the
        // compressed instruction remains the execution datapath encoding.
        ifu_isu_core_data.Commit      = '0;
        ifu_isu_core_data.Commit.cntr = PCU_cntr;
        ifu_isu_core_data.Commit.PC   = pc_ext({PCU_top, PCU_tag, PCU_idx, PCU_off});
        ifu_isu_core_data.Commit.inst = ICU_rawinst[{PCU_idx, PCU_off}];
        ifu_isu_core_data.Commit.NPC  = pc_ext(nxt_PC);
        trace_core_valid              = ifu_isu_core_valid;
        trace_core_data               = ifu_isu_core_data;
`endif

        // BJU redirect changes the fetch PC, but does not interrupt an ICU refill.
        IFU_LSU_valid     = !rst && ICU_state == FILLING && !req_end;
        IFU_LSU_data.addr = {ICU_top, ICU_tag, ICU_idx, req_off};

        IFU_LSU_ready = !rst && ICU_state == FILLING;
    end

    always_comb begin
        reg_valid_flu      = reg_valid && !bju_flush;
        skd_valid_flu      = skd_valid && !bju_flush;
        ifu_isu_core_ready = !skd_valid_flu;
        IFU_ISU_valid      = reg_valid_flu;
        IFU_ISU_data       = reg_data;
`ifdef SIMU
        trace_skd_valid = skd_valid_flu;
        trace_skd_data  = skd_data;
`endif
    end

    always_ff @(posedge clk) begin
        if (rst || bju_flush) begin
            reg_valid <= 1'b0;
            skd_valid <= 1'b0;
        end
        else begin
            if (!reg_valid || ISU_IFU_ready) begin
                reg_valid <= skd_valid ? 1'b1 : ifu_isu_core_valid;
                reg_data  <= skd_valid ? skd_data : ifu_isu_core_data;
            end

            if (reg_valid && !skd_valid && !ISU_IFU_ready) begin
                skd_valid <= ifu_isu_core_valid;
                skd_data  <= ifu_isu_core_data;
            end
            else if ((!reg_valid || ISU_IFU_ready) && skd_valid) begin
                skd_valid <= 1'b0;
            end
        end
    end

    //==========================================================================
    // Seq
    //==========================================================================

    always_ff @(posedge clk) begin : pcu_seq
        if (rst) begin
            PCU_top <= INIT_PC[TOP_H:TOP_L];
            PCU_tag <= INIT_PC[TAG_H:TAG_L];
            PCU_idx <= INIT_PC[IDX_H:IDX_L];
            PCU_off <= INIT_PC[OFF_H:OFF_L];
`ifdef SIMU
            PCU_cntr <= '0;
`endif
        end
        else if (bju_flush) begin
            PCU_top <= bju_PC[TOP_H:TOP_L];
            PCU_tag <= bju_PC[TAG_H:TAG_L];
            PCU_idx <= bju_PC[IDX_H:IDX_L];
            PCU_off <= bju_PC[OFF_H:OFF_L];
`ifdef SIMU
            PCU_cntr <= BJU_OUT_data.Commit.cntr;
`endif
        end
        else if (out_shake) begin
            PCU_top <= nxt_PC[TOP_H:TOP_L];
            PCU_tag <= nxt_PC[TAG_H:TAG_L];
            PCU_idx <= nxt_PC[IDX_H:IDX_L];
            PCU_off <= nxt_PC[OFF_H:OFF_L];
`ifdef SIMU
            PCU_cntr <= PCU_cntr + 1'b1;
`endif
        end
    end

    always_ff @(posedge clk) begin : icu_seq
        if (rst) begin
            ICU_state <= RUNNING;
            ICU_valid <= '0;
        end
        else begin
            unique case (ICU_state)
                RUNNING: begin
                    ICU_top <= PCU_top;
                    ICU_tag <= PCU_tag;
                    ICU_idx <= PCU_idx;
                    req_off <= '0;
                    req_end <= 1'b0;
                    rsp_off <= '0;
                    if (!hit && !bju_flush) begin
                        ICU_state <= FILLING;

                        if (!hit_top) begin
                            ICU_valid <= '0;
                        end
                        else begin
                            // A line is not valid while it is being refilled.
                            ICU_valid[PCU_idx] <= 1'b0;
                        end
                    end
                end

                FILLING: begin
                    if (IFU_LSU_valid && LSU_IFU_ready) begin
                        req_off <= req_off + 1'b1;
                        if (&req_off) begin
                            req_end <= 1'b1;
                        end
                    end

                    if (LSU_IFU_valid && IFU_LSU_ready) begin
                        rsp_off <= rsp_off + 1'b1;
                        if (&rsp_off) begin
                            ICU_valid[ICU_idx]  <= 1'b1;
                            ICU_idxtag[ICU_idx] <= ICU_tag;
                            ICU_state           <= RUNNING;
                        end
                    end
                end
            endcase
        end
    end

endmodule
