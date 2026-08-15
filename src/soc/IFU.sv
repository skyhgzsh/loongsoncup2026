`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module IFU (
    input logic clk,
    input logic rst,

    input logic     XIU_OUT_valid,
    input XIU_OUT_t XIU_OUT_data,

    output logic     IFU_LSU_valid,
    output IFU_RAM_t IFU_LSU_data,
    input  logic     LSU_IFU_ready,

    input  logic     LSU_IFU_valid,
    input  RAM_IFU_t LSU_IFU_data,
    output logic     IFU_LSU_ready,

    output logic     IFU_RRU_valid,
    output IFU_RFU_t IFU_RRU_data,
    input  logic     RRU_IFU_ready,

    output logic     ifu_reg_valid,
    output IFU_RFU_t ifu_reg_data,
    output logic     ifu_skd_valid,
    output IFU_RFU_t ifu_skd_data
);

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
    logic rsp_end;

    logic [LinePerCash-1:0] ICU_valid;

    tag_t  ICU_idxtag[LinePerCash-1:0];
    // Compressed instructions are packed as even/odd pairs so one RAM read
    // can supply both words of an aligned fetch.  The raw SIMU copy stays
    // word-indexed for commit/Konata observation.
    (* ram_style = "distributed" *)logic [57:0] ICU_inst [InstPerCash/2-1:0];

`ifdef SIMU
    data_t ICU_rawinst[InstPerCash-1:0];
`endif

    //==========================================================================
    // RAM req
    //==========================================================================

    logic     IFU_RAM_valid;
    IFU_RAM_t IFU_RAM_data;
    logic     RAM_IFU_ready;
    logic     IFU_RAM_shake;

    always_comb begin : ram_req_comb
        // ICU_state resets to RUNNING, so the FILLING decode is already
        // false during reset; the rst term is redundant and lengthens the
        // reset fanout into the SRAM request cones.
        IFU_RAM_valid     = ICU_state == FILLING && !req_end;
        IFU_RAM_data.addr = {ICU_top, ICU_tag, ICU_idx, req_off};

`ifdef SIMU
        IFU_RAM_data.Commit    = '0;
        IFU_RAM_data.Commit.PC = pc_ext({ICU_top, ICU_tag, ICU_idx, req_off});
`endif

        IFU_LSU_valid = IFU_RAM_valid;
        IFU_LSU_data  = IFU_RAM_data;

        RAM_IFU_ready = LSU_IFU_ready;

        IFU_RAM_shake = IFU_RAM_valid && RAM_IFU_ready;
    end

    always_ff @(posedge clk) begin : ram_req_ff
        unique case (ICU_state)
            RUNNING: begin
                req_off <= '0;
                req_end <= 1'b0;
            end
            FILLING: begin
                if (IFU_RAM_shake) begin
                    req_off <= req_off + 1'b1;
                    if (&req_off) begin
                        req_end <= 1'b1;
                    end
                end
            end
        endcase
    end

    //==========================================================================
    // RAM rsp
    //==========================================================================

    logic     RAM_IFU_valid;
    RAM_IFU_t RAM_IFU_data;
    logic     IFU_RAM_ready;
    logic     RAM_IFU_shake;

    inst_cmp_t inst_cmp;
    inst_t     fill_stage;

    always_comb begin : ram_rsp_comb
        IFU_RAM_ready = ICU_state == FILLING && !rsp_end;

        IFU_LSU_ready = IFU_RAM_ready;

        RAM_IFU_valid = LSU_IFU_valid;
        RAM_IFU_data  = LSU_IFU_data;

        RAM_IFU_shake = RAM_IFU_valid && IFU_RAM_ready;

        inst_cmp = inst_compress(RAM_IFU_data.data, {ICU_top, ICU_tag, ICU_idx, rsp_off});
    end

    always_ff @(posedge clk) begin : ram_rsp_ff
        unique case (ICU_state)
            RUNNING: begin
                rsp_off <= '0;
                rsp_end <= 1'b0;
            end
            FILLING: begin
                // rsp_off wraps to 0 on the final response with rsp_end set;
                // that extra cycle must not re-write word 0 with stale data.
                if (!rsp_end) begin
                    if (rsp_off[OFF_L]) begin
                        ICU_inst[{ICU_idx, rsp_off[OFF_H:OFF_L+1]}] <=
                            {inst_cmp.inst_cmp, fill_stage};
                    end
                    else begin
                        fill_stage <= inst_cmp.inst_cmp;
                    end
                end
`ifdef SIMU
                if (!rsp_end) begin
                    ICU_rawinst[{ICU_idx, rsp_off}] <= RAM_IFU_data.data;
                end
`endif

                if (RAM_IFU_shake) begin
                    rsp_off <= rsp_off + 1'b1;
                    if (&rsp_off) begin
                        rsp_end <= 1'b1;
                    end
                end
            end
        endcase
    end

    //==========================================================================
    // PCU
    //==========================================================================

    logic hit_top;
    logic hit_idxtag;
    logic hit_valid;
    logic hit;

    logic out_shake;
    PC_t  nxt_PC;

    inst_t         ICU_inst_out;
    logic [57:0]   ICU_inst_pair;
    inst_pre_dec_t ICU_inst_dec;

    inst_t         ICU_inst_out1;
    inst_pre_dec_t ICU_inst_dec1;

    logic     res_IFU_RRU_valid;
    IFU_RFU_t res_IFU_RRU_data;
    logic     res_RRU_IFU_ready;

    logic     pref_valid;
    IFU_RFU_t pref_data;
    PC_t      pref_npc;
    logic     can_prefetch;
    logic     pref_take;
    IFU_RFU_t pref_nxt;

    logic flush;

    always_comb begin : icu_comb
        hit_top    = ~|(PCU_top ^ ICU_top);
        hit_idxtag = PCU_tag == ICU_idxtag[PCU_idx];
        hit_valid  = ICU_valid[PCU_idx];
        hit        = hit_top && hit_idxtag && hit_valid;

        ICU_inst_pair = ICU_inst[{PCU_idx, PCU_off[OFF_H:OFF_L+1]}];
        ICU_inst_out = PCU_off[OFF_L] ?
                       ICU_inst_pair[57:29] : ICU_inst_pair[28:0];
        ICU_inst_dec = inst_pre_decode(ICU_inst_out, {PCU_top, PCU_tag, PCU_idx, PCU_off});

        // The pair word after ICU_inst_out is only a valid next instruction
        // on an even fetch whose prediction continues sequentially.
        ICU_inst_out1 = ICU_inst_pair[57:29];
        ICU_inst_dec1 = inst_pre_decode(ICU_inst_out1,
            {PCU_top, PCU_tag, PCU_idx, PCU_off} + PC_t'(1));

        flush = XIU_OUT_valid && XIU_OUT_data.flush_valid;

        nxt_PC                = ICU_inst_dec.NPC;
        if (pref_valid) begin
            res_IFU_RRU_data = pref_data;
            nxt_PC           = pref_npc;
        end
        else begin
            res_IFU_RRU_data.PC   = ICU_inst_dec.PC;
            res_IFU_RRU_data.rs1  = ICU_inst_dec.rs1;
            res_IFU_RRU_data.rs2  = ICU_inst_dec.rs2;
            res_IFU_RRU_data.rd   = ICU_inst_dec.rd;
            res_IFU_RRU_data.inst = ICU_inst_dec.inst;
        end

        res_IFU_RRU_valid = !rst && !flush && ICU_state == RUNNING &&
                            (pref_valid || hit);
        out_shake = res_IFU_RRU_valid && res_RRU_IFU_ready;

`ifdef SIMU
        // Keep the original 32-bit instruction for difftest/Konata while the
        // compressed instruction remains the execution datapath encoding.
        if (!pref_valid) begin
            res_IFU_RRU_data.Commit      = '0;
            res_IFU_RRU_data.Commit.cntr = PCU_cntr;
            res_IFU_RRU_data.Commit.PC   = pc_ext({PCU_top, PCU_tag, PCU_idx, PCU_off});
            res_IFU_RRU_data.Commit.inst = ICU_rawinst[{PCU_idx, PCU_off}];
            res_IFU_RRU_data.Commit.NPC  = pc_ext(nxt_PC);
        end
`endif

    end

    always_comb begin : pref_comb
        can_prefetch = !pref_valid && !PCU_off[OFF_L] && hit && !flush &&
            ICU_state == RUNNING &&
            nxt_PC == {PCU_top, PCU_tag, PCU_idx, PCU_off} + PC_t'(1);
        pref_take = can_prefetch && res_IFU_RRU_valid && res_RRU_IFU_ready;

        pref_nxt = '0;
        pref_nxt.PC   = ICU_inst_dec1.PC;
        pref_nxt.rs1  = ICU_inst_dec1.rs1;
        pref_nxt.rs2  = ICU_inst_dec1.rs2;
        pref_nxt.rd   = ICU_inst_dec1.rd;
        pref_nxt.inst = ICU_inst_dec1.inst;
`ifdef SIMU
        pref_nxt.Commit      = '0;
        pref_nxt.Commit.cntr = PCU_cntr + 1'b1;
        pref_nxt.Commit.PC   = pc_ext({PCU_top, PCU_tag, PCU_idx, PCU_off} + PC_t'(1));
        pref_nxt.Commit.inst = ICU_rawinst[{PCU_idx, PCU_off + 1'b1}];
        pref_nxt.Commit.NPC  = pc_ext(ICU_inst_dec1.NPC);
`endif
    end

    always_ff @(posedge clk) begin : pref_ff
        if (rst || flush) begin
            pref_valid <= 1'b0;
        end
        else if (out_shake && pref_valid) begin
            pref_valid <= 1'b0;
        end
        else if (pref_take) begin
            pref_valid <= 1'b1;
            pref_data  <= pref_nxt;
            pref_npc   <= ICU_inst_dec1.NPC;
        end
    end

    always_ff @(posedge clk) begin : pcu_ff
        if (rst) begin
            PCU_top <= INIT_PC[TOP_H:TOP_L];
            PCU_tag <= INIT_PC[TAG_H:TAG_L];
            PCU_idx <= INIT_PC[IDX_H:IDX_L];
            PCU_off <= INIT_PC[OFF_H:OFF_L];
`ifdef SIMU
            PCU_cntr <= '0;
`endif
        end
        else if (flush) begin
            PCU_top <= XIU_OUT_data.flush_PC[TOP_H:TOP_L];
            PCU_tag <= XIU_OUT_data.flush_PC[TAG_H:TAG_L];
            PCU_idx <= XIU_OUT_data.flush_PC[IDX_H:IDX_L];
            PCU_off <= XIU_OUT_data.flush_PC[OFF_H:OFF_L];
`ifdef SIMU
            PCU_cntr <= XIU_OUT_data.Commit.cntr;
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

    always_ff @(posedge clk) begin : icu_ff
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
                    if (!hit && !flush) begin
                        ICU_state <= FILLING;

                        if (!hit_top) begin
                            ICU_valid <= '0;
                        end
                    end
                end

                FILLING: begin
                    ICU_valid[ICU_idx]  <= 1'b1;
                    ICU_idxtag[ICU_idx] <= ICU_tag;
                    if (rsp_end) begin
                        ICU_state <= RUNNING;
                    end
                end
            endcase
        end
    end


    //==========================================================================
    // SKD
    //==========================================================================

    IFU_RFU_t reg_IFU_RFU;
    logic     reg_IFU_RFU_valid;
    IFU_RFU_t skd_IFU_RFU;
    logic     skd_IFU_RFU_valid;
    logic     IFU_RFU_out;
    logic     IFU_RFU_in;
    IFU_RFU_t IFU_RFU_nxt;

    always_comb begin : ifu_rfu_skd_comb
        res_RRU_IFU_ready = !flush && !skd_IFU_RFU_valid;
        IFU_RRU_valid     = !rst && !flush && reg_IFU_RFU_valid;
        IFU_RRU_data      = reg_IFU_RFU;

        IFU_RFU_out = !reg_IFU_RFU_valid || RRU_IFU_ready;
        IFU_RFU_nxt = skd_IFU_RFU_valid ? skd_IFU_RFU : res_IFU_RRU_data;
        IFU_RFU_in  = skd_IFU_RFU_valid || res_IFU_RRU_valid;
    end

    always_ff @(posedge clk) begin : ifu_rfu_skd_ff
        if (rst || flush) begin
            reg_IFU_RFU_valid <= 1'b0;
            skd_IFU_RFU_valid <= 1'b0;
        end
        else begin
            if (IFU_RFU_out) begin
                reg_IFU_RFU_valid <= IFU_RFU_in;
                reg_IFU_RFU       <= IFU_RFU_nxt;
            end

            skd_IFU_RFU_valid <= !IFU_RFU_out && IFU_RFU_in;
            skd_IFU_RFU       <= IFU_RFU_nxt;
        end
    end

    // Konata observation ports.
    assign ifu_reg_valid = reg_IFU_RFU_valid;
    assign ifu_reg_data  = reg_IFU_RFU;
    assign ifu_skd_valid = skd_IFU_RFU_valid;
    assign ifu_skd_data  = skd_IFU_RFU;

endmodule
