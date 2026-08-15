`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Dual-issue instruction fetch: delivers an aligned instruction pair
// (port 0 = current PC, port 1 = PC+1) whenever the prediction continues
// sequentially.  The I-cache stores instructions packed as even/odd pairs
// so one distributed-RAM read supplies both words.
module IFU2 (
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

    output logic     IFU_RRU2_valid0,
    output IFU_RFU_t IFU_RRU2_data0,
    output logic     IFU_RRU2_valid1,
    output IFU_RFU_t IFU_RRU2_data1,
    input  logic     RRU2_IFU_ready,
    input  logic     RRU2_IFU_ready1
);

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
    // Packed even/odd instruction pairs.
    (* ram_style = "distributed" *) logic [57:0] ICU_inst [InstPerCash/2-1:0];

`ifdef SIMU
    data_t ICU_rawinst[InstPerCash-1:0];
`endif

    logic     IFU_RAM_valid;
    IFU_RAM_t IFU_RAM_data;
    logic     RAM_IFU_ready;
    logic     IFU_RAM_shake;

    logic     RAM_IFU_valid;
    RAM_IFU_t RAM_IFU_data;
    logic     IFU_RAM_ready;
    logic     RAM_IFU_shake;
    inst_cmp_t inst_cmp;

    always_comb begin : ram_req_comb
        IFU_RAM_valid     = !rst && ICU_state == FILLING && !req_end;
        IFU_RAM_data.addr = {ICU_top, ICU_tag, ICU_idx, req_off};
`ifdef SIMU
        IFU_RAM_data.Commit     = '0;
        IFU_RAM_data.Commit.PC  = pc_ext({ICU_top, ICU_tag, ICU_idx, req_off});
`endif
        IFU_LSU_valid = IFU_RAM_valid;
        IFU_LSU_data  = IFU_RAM_data;
        RAM_IFU_ready = LSU_IFU_ready;
        IFU_RAM_shake = IFU_RAM_valid && RAM_IFU_ready;
    end

    always_comb begin : ram_rsp_comb
        IFU_RAM_ready = !rst && ICU_state == FILLING && !rsp_end;
        IFU_LSU_ready = IFU_RAM_ready;
        RAM_IFU_valid = LSU_IFU_valid;
        RAM_IFU_data  = LSU_IFU_data;
        RAM_IFU_shake = RAM_IFU_valid && IFU_RAM_ready;
        inst_cmp = inst_compress(LSU_IFU_data.data,
                                 {ICU_top, ICU_tag, ICU_idx, rsp_off});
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

    always_ff @(posedge clk) begin : ram_rsp_ff
        if (rst) begin
            rsp_off <= '0;
            rsp_end <= 1'b0;
        end
        else begin
            unique case (ICU_state)
                RUNNING: begin
                    rsp_off <= '0;
                    rsp_end <= 1'b0;
                end
                FILLING: begin
                    if (!rsp_end) begin
                        if (!rsp_off[OFF_L]) begin
                            ICU_inst[{ICU_idx, rsp_off[OFF_H:OFF_L+1]}][28:0]
                                <= inst_cmp;
                        end
                        else begin
                            ICU_inst[{ICU_idx, rsp_off[OFF_H:OFF_L+1]}][57:29]
                                <= inst_cmp;
                        end
`ifdef SIMU
                        ICU_rawinst[{ICU_idx, rsp_off}] <= LSU_IFU_data.data;
`endif
                    end
                    if (RAM_IFU_shake) begin
                        rsp_off <= rsp_off + 1'b1;
                        if (&rsp_off) begin
                            rsp_end <= 1'b1;
                        end
                    end
                end
            endcase
        end
    end

    //-----------------------------------------------------------------
    // PCU
    //-----------------------------------------------------------------
    logic hit_top;
    logic hit_idxtag;
    logic hit_valid;
    logic hit;

    logic out_shake;
    logic out_pair;
    PC_t  nxt_PC;
    PC_t  nxt_pair;
    logic pair_ok;

    logic [57:0]   ICU_inst_pair;
    inst_t         ICU_inst_out;
    inst_t         ICU_inst_out1;
    inst_pre_dec_t ICU_inst_dec;
    inst_pre_dec_t ICU_inst_dec1;

    logic flush;

    always_comb begin : icu_comb
        hit_top    = ~|(PCU_top ^ ICU_top);
        hit_idxtag = PCU_tag == ICU_idxtag[PCU_idx];
        hit_valid  = ICU_valid[PCU_idx];
        hit        = hit_top && hit_idxtag && hit_valid;

        ICU_inst_pair = ICU_inst[{PCU_idx, PCU_off[OFF_H:OFF_L+1]}];
        ICU_inst_out  = PCU_off[OFF_L] ?
                        ICU_inst_pair[57:29] : ICU_inst_pair[28:0];
        ICU_inst_dec  = inst_pre_decode(ICU_inst_out,
                        {PCU_top, PCU_tag, PCU_idx, PCU_off});

        // Port 1 is the odd word of the aligned pair; it is delivered only
        // when the current prediction continues sequentially.
        ICU_inst_out1 = ICU_inst_pair[57:29];
        ICU_inst_dec1 = inst_pre_decode(ICU_inst_out1,
                        {PCU_top, PCU_tag, PCU_idx, PCU_off} + PC_t'(1));

        flush = XIU_OUT_valid && XIU_OUT_data.flush_valid;

        nxt_PC  = ICU_inst_dec.NPC;
        // The pair advance follows the prediction of the last delivered
        // instruction: port 1 may itself be a predicted-taken branch.
        nxt_pair = ICU_inst_dec1.NPC;
        pair_ok = !PCU_off[OFF_L] &&
                  (nxt_PC == {PCU_top, PCU_tag, PCU_idx, PCU_off} + PC_t'(1));

        IFU_RRU2_valid0 = !rst && !flush && ICU_state == RUNNING && hit;
        IFU_RRU2_valid1 = IFU_RRU2_valid0 && pair_ok;

        IFU_RRU2_data0.PC   = ICU_inst_dec.PC;
        IFU_RRU2_data0.rs1  = ICU_inst_dec.rs1;
        IFU_RRU2_data0.rs2  = ICU_inst_dec.rs2;
        IFU_RRU2_data0.rd   = ICU_inst_dec.rd;
        IFU_RRU2_data0.inst = ICU_inst_dec.inst;

        IFU_RRU2_data1.PC   = ICU_inst_dec1.PC;
        IFU_RRU2_data1.rs1  = ICU_inst_dec1.rs1;
        IFU_RRU2_data1.rs2  = ICU_inst_dec1.rs2;
        IFU_RRU2_data1.rd   = ICU_inst_dec1.rd;
        IFU_RRU2_data1.inst = ICU_inst_dec1.inst;

        out_shake = IFU_RRU2_valid0 && RRU2_IFU_ready;
        out_pair  = out_shake && IFU_RRU2_valid1 && RRU2_IFU_ready1;

`ifdef SIMU
        IFU_RRU2_data0.Commit      = '0;
        IFU_RRU2_data0.Commit.cntr = PCU_cntr;
        IFU_RRU2_data0.Commit.PC   = pc_ext({PCU_top, PCU_tag, PCU_idx, PCU_off});
        IFU_RRU2_data0.Commit.inst = ICU_rawinst[{PCU_idx, PCU_off}];
        IFU_RRU2_data0.Commit.NPC  = pc_ext(nxt_PC);

        IFU_RRU2_data1.Commit      = '0;
        IFU_RRU2_data1.Commit.cntr = PCU_cntr + 1'b1;
        IFU_RRU2_data1.Commit.PC   = pc_ext({PCU_top, PCU_tag, PCU_idx, PCU_off} + PC_t'(1));
        IFU_RRU2_data1.Commit.inst = ICU_rawinst[{PCU_idx, PCU_off} + 1'b1];
        IFU_RRU2_data1.Commit.NPC  = pc_ext(ICU_inst_dec1.NPC);
`endif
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
        else if (out_pair) begin
                PCU_top <= nxt_pair[TOP_H:TOP_L];
                PCU_tag <= nxt_pair[TAG_H:TAG_L];
                PCU_idx <= nxt_pair[IDX_H:IDX_L];
                PCU_off <= nxt_pair[OFF_H:OFF_L];
`ifdef SIMU
                PCU_cntr <= PCU_cntr + 2'd2;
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

endmodule
