`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

module IFU (
    input logic clk,
    input logic rst,

    input logic    ISU_IFU_valid,
    input BUS_PC_t ISU_IFU_data,

    output logic     IFU_ISU_valid,
    output IFU_ISU_t IFU_ISU_data,
    input  logic     ISU_IFU_ready,

    output logic     IFU_BSE_valid,
    output MEM_req_t IFU_BSE_data,
    input  logic     BSE_IFU_ready,

    input  logic     BSE_IFU_valid,
    input  MEM_rsp_t BSE_IFU_data,
    output logic     IFU_BSE_ready,

    output logic     IFU_EXT_valid,
    output MEM_req_t IFU_EXT_data,
    input  logic     EXT_IFU_ready,

    input  logic     EXT_IFU_valid,
    input  MEM_rsp_t EXT_IFU_data,
    output logic     IFU_EXT_ready
);

    //==========================================================================
    // IFU
    //==========================================================================   

    BUS_PC_t reg_IFU_PC;
    BUS_PC_t bju_IFU_PC;
    BUS_PC_t new_IFU_PC;
    BUS_PC_t nxt_IFU_PC;

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_IFU_PC.real_PC <= INIT_PC[PC_H:PC_L];
`ifdef SIMU
            reg_IFU_PC.Commit      <= '0;
            reg_IFU_PC.Commit.PC   <= INIT_PC;
            reg_IFU_PC.Commit.cntr <= '0;
`endif
        end
        else begin
            reg_IFU_PC <= nxt_IFU_PC;
        end
    end

    logic out_shake;

    always_comb begin
        bju_IFU_PC = ISU_IFU_valid ? ISU_IFU_data : reg_IFU_PC;  // if BJU flush, update
        nxt_IFU_PC = out_shake ? new_IFU_PC : bju_IFU_PC;  // if IFU accept, update
    end

    //==========================================================================
    // Configs and Types
    //==========================================================================

    // |23|22|21|20|19|18|17|16|15|14|13|12|11|10|09|08|07|06|05|04|03|02|01|00|
    // |                   TOP                   | TAG |LC|     OFF      |     | for 2x32

    localparam int TOP_L = 10;  // 0x000 ~ 0x3FF
    localparam int TOP_H = PC_H;

    localparam int InstPerLine = 32;
    localparam int OFF_W = $clog2(InstPerLine);
    localparam int OFF_L = PC_L;
    localparam int OFF_H = OFF_L + OFF_W - 1;

    localparam int LinePerCash = 2;
    localparam int IDX_W = $clog2(LinePerCash);
    localparam int IDX_L = OFF_H + 1;
    localparam int IDX_H = IDX_L + IDX_W - 1;

    localparam int InstPerCash = InstPerLine * LinePerCash;

    localparam int TAG_H = TOP_L - 1;
    localparam int TAG_L = IDX_H + ($countones(LinePerCash) == 1 ? 1 : 0);  // overlap IDX of not pow of 2

    localparam int TIP_H = PC_H;
    localparam int TIP_L = IDX_L;

    typedef enum logic {
        RUNNING,
        FILLING
    } state_t;

    //==========================================================================
    // ICU out
    //==========================================================================

    logic [TIP_H:TIP_L] IFU_tip;

    logic [LinePerCash-1:0] IFU_valid;
    logic [    TAG_H:TAG_L] IFU_tag   [LinePerCash];

    (* ram_style = "distributed" *) inst_t IFU_inst[InstPerCash];
`ifdef SIMU
    data_t IFU_rawinst[InstPerCash];
`endif

    logic IFU_hit_top;
    logic IFU_hit_tag;
    logic IFU_hit_set;

    logic IFU_hit;
    logic IFU_mis;

    PC_t   IFU_PC;
    inst_t IFU_out_inst;
    PC_t   IFU_NPC;

    state_t reg_state;

    always_comb begin
        // IFU read

        IFU_PC = bju_IFU_PC.real_PC;

        IFU_hit_top = ~|(IFU_PC[TOP_H:TOP_L] ^ IFU_tip[TOP_H:TOP_L]);
        IFU_hit_tag = ~|(IFU_PC[TAG_H:TAG_L] ^ IFU_tag[IFU_PC[IDX_H:IDX_L]]);
        IFU_hit_set = IFU_valid[IFU_PC[IDX_H:IDX_L]];

        IFU_hit = IFU_hit_top && IFU_hit_tag && IFU_hit_set;
        IFU_mis = !IFU_hit;

        IFU_out_inst = IFU_inst[IFU_PC[IDX_H:OFF_L]];

        // ISU out

        IFU_ISU_valid = !rst && reg_state == RUNNING && IFU_hit;
        out_shake     = IFU_ISU_valid && ISU_IFU_ready;

        IFU_NPC            = pred_NPC(IFU_out_inst, IFU_PC);
        new_IFU_PC.real_PC = IFU_NPC;

        IFU_ISU_data.PC   = IFU_PC;
        IFU_ISU_data.inst = IFU_out_inst;


`ifdef SIMU
        IFU_ISU_data.Commit      = bju_IFU_PC.Commit;
        IFU_ISU_data.Commit.inst = IFU_rawinst[IFU_PC[IDX_H:OFF_L]];
        IFU_ISU_data.Commit.NPC  = pc_ext(IFU_NPC);

        new_IFU_PC.Commit      = '0;
        new_IFU_PC.Commit.cntr = IFU_ISU_data.Commit.cntr + 1;
        new_IFU_PC.Commit.PC   = pc_ext(IFU_NPC);
`endif
    end

    logic     IFU_MEM_valid;
    MEM_req_t IFU_MEM_data;
    logic     MEM_IFU_ready;

    logic     MEM_IFU_valid;
    MEM_rsp_t MEM_IFU_data;
    logic     IFU_MEM_ready;

    logic [OFF_H:OFF_L] reg_req_off;
    logic               reg_req_end;
    logic [OFF_H:OFF_L] reg_rsp_off;
    // logic reg_rsp_end;

    inst_legal_t IFU_in_inst_legal;
    inst_t       IFU_in_inst;

    always_comb begin
        IFU_MEM_valid = !rst && reg_state == FILLING && !reg_req_end;

        IFU_MEM_data      = 'x;
        IFU_MEM_data.addr = {IFU_tip[ADDR_SUB_H:TIP_L], reg_req_off};
        IFU_MEM_data.strb = 4'b1111;
        IFU_MEM_data.wen  = 0;

        IFU_MEM_ready = !rst && reg_state == FILLING;  // && !reg_rsp_end;

        IFU_BSE_valid = IFU_MEM_valid && !IFU_tip[ADDR_DOM_L];
        IFU_EXT_valid = IFU_MEM_valid && IFU_tip[ADDR_DOM_L];
        IFU_BSE_data  = IFU_MEM_data;
        IFU_EXT_data  = IFU_MEM_data;
        MEM_IFU_ready = IFU_tip[ADDR_DOM_L] ? EXT_IFU_ready : BSE_IFU_ready;

        MEM_IFU_valid = IFU_tip[ADDR_DOM_L] ? EXT_IFU_valid : BSE_IFU_valid;
        MEM_IFU_data  = IFU_tip[ADDR_DOM_L] ? EXT_IFU_data : BSE_IFU_data;
        IFU_BSE_ready = IFU_MEM_ready && !IFU_tip[ADDR_DOM_L];
        IFU_EXT_ready = IFU_MEM_ready && IFU_tip[ADDR_DOM_L];

        IFU_in_inst_legal = inst_compress(MEM_IFU_data.rdata, {IFU_tip, reg_rsp_off});

        IFU_in_inst = IFU_in_inst_legal.inst_cmp;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            IFU_valid <= '0;
            reg_state <= RUNNING;
        end
        else begin
            unique case (reg_state)
                RUNNING: begin
                    IFU_tip     <= IFU_PC[TIP_H:TIP_L];
                    reg_req_off <= '0;
                    reg_req_end <= '0;
                    reg_rsp_off <= '0;
                    // reg_RSP_end <= '0;

                    if (IFU_mis) begin
                        reg_state <= FILLING;

                        if (!IFU_hit_top) begin
                            IFU_valid <= '0;
                        end
                    end
                end
                FILLING: begin
                    IFU_valid[IFU_tip[IDX_H:IDX_L]] <= 1'b1;
                    IFU_tag[IFU_tip[IDX_H:IDX_L]]   <= IFU_tip[TAG_H:TAG_L];

                    IFU_inst[{IFU_tip[IDX_H:IDX_L], reg_rsp_off}] <= IFU_in_inst;
`ifdef SIMU
                    IFU_rawinst[{IFU_tip[IDX_H:IDX_L], reg_rsp_off}] <= MEM_IFU_data.rdata;
`endif

                    if (MEM_IFU_ready & !reg_req_end) begin
                        reg_req_off <= reg_req_off + 1;
                        if (&reg_req_off) reg_req_end <= 1;
                    end

                    if (MEM_IFU_valid) begin  // !reg_IFU_RSP_end
                        reg_rsp_off <= reg_rsp_off + 1;
                        if (&reg_rsp_off) reg_state <= RUNNING;
                    end
                end
            endcase
        end
    end

endmodule
