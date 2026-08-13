`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Shared asynchronous-SRAM controller used by BaseRAM and ExtRAM.
// BSE and EXT wrap this module separately so their state and response
// slots remain independent.
module RAM (
    input logic clk,
    input logic rst,

    inout  wire [31:0] ram_data,
    output wire [19:0] ram_addr,
    output wire [ 3:0] ram_be_n,
    output wire        ram_ce_n,
    output wire        ram_oe_n,
    output wire        ram_we_n,

    input  logic     IFU_RAM_valid,
    input  IFU_RAM_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output RAM_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
    output logic    trace_rsp_valid,
    output Commit_t trace_rsp_commit,
`endif

    input  logic     XIU_RAM_valid,
    input  XIU_LSU_t XIU_RAM_data,
    output logic     RAM_XIU_ready,
    output logic     RAM_XIU_valid,
    output WBU_t     RAM_XIU_data,
    input  logic     XIU_RAM_ready
);

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    logic req_state;
    logic tmp_state;
    cyc_t req_cyc;

    (* iob = "true" *)
    (* iob = "true" *)
    addr_sub_t req_addr;
    (* iob = "true" *)
    data_t     req_wdata;
    (* iob = "true" *)
    data_t     rsp_rdata;
    (* iob = "true" *)
    logic      req_ce_n;
    (* iob = "true" *)
    logic      req_oe_n;
    (* iob = "true" *)
    logic      req_we_n;
    (* iob = "true" *)
    strb_t     req_be_n;

    assign ram_addr = req_addr;
    assign ram_data = req_we_n ? 'z : req_wdata;
    assign ram_be_n = req_be_n;
    assign ram_ce_n = req_ce_n;
    assign ram_oe_n = req_oe_n;
    assign ram_we_n = req_we_n;

`ifdef SIMU
    // Uninitialized regs default to 0 in some simulators; before the first
    // clock edge that would assert a phantom SRAM write.  Idle here.
    initial begin
        req_state  = 1'b0;
        req_cyc    = '0;
        req_addr   = '0;
        req_wdata  = '0;
        req_ce_n   = 1'b1;
        req_oe_n   = 1'b1;
        req_we_n   = 1'b1;
        req_be_n   = 4'b1111;
        req_src    = 1'b0;
        req_oplsu  = LsuLdW;
        req_shift  = '0;
        req_prd    = '0;
        req_old_wd = '0;
`ifdef SIMU
        req_Commit = '0;
`endif
        rsp_valid  = 1'b0;
        rsp1_valid = 1'b0;
        rsp_shift  = '0;
        rsp_oplsu  = LsuLdW;
        rsp_rdata  = '0;
        rsp_prd    = '0;
        rsp_old_wd = '0;
        rsp_src    = 1'b0;
        rsp1_shift  = '0;
        rsp1_oplsu  = LsuLdW;
        rsp1_rdata  = '0;
        rsp1_prd    = '0;
        rsp1_old_wd = '0;
        rsp1_src    = 1'b0;
`ifdef SIMU
        rsp_Commit = '0;
`endif
    end
`endif

    logic         req_src;
    OpLsu_t       req_oplsu;
    logic   [1:0] req_shift;
    pgr_t         req_prd;
    pgr_t         req_old_wd;
    logic         req_end;

`ifdef SIMU
    Commit_t req_Commit;
`endif

    logic            ing_RAM_valid;
    OpLsu_t          ing_RAM_oplsu;
    addr_sub_t       ing_RAM_addr;
    data_t           ing_RAM_data;
    logic            ing_RAM_src;
    logic      [1:0] ing_RAM_shift;
    pgr_t            ing_RAM_prd;
    pgr_t            ing_RAM_old_wd;

    // One- or two-entry request buffer for XIU requests.  While the SRAM
    // controller is busy, incoming requests are captured here and
    // acknowledged, so the LSU issue slot frees immediately instead of
    // waiting for the controller to become idle.  Entries are written with
    // explicit fixed indices to remain synthesis-safe in Vivado 2019.2.
    logic     hold_valid;
    logic     hold1_valid;
    XIU_LSU_t hold_data;
    XIU_LSU_t hold1_data;
    logic     hold_full;
    logic     hold_pop;
    logic     hold_push;
    logic     hold_direct;
    logic     ing_is_hold;

    logic RAM_ing_ready;
    logic ing_RAM_shake;
    logic rst_done;

    logic req_rsp_valid;
    logic rsp_valid;
    logic rsp1_valid;
    logic rsp_full;

    data_t req_tdata;
    data_t req_odata;

    // A registered "reset complete" flag keeps the high-fanout reset out of
    // the combinational issue/ready logic.  The controllers simply start one
    // cycle after reset deasserts.
    always_ff @(posedge clk) begin : rst_ff
        if (rst) rst_done <= 1'b0;
        else rst_done <= 1'b1;
    end

    always_comb begin
        hold_full   = hold1_valid;
        hold_pop    = !tmp_state && !IFU_RAM_valid && hold_valid;
        hold_direct = !tmp_state && !IFU_RAM_valid && !hold_valid;

        ing_is_hold = hold_valid && !IFU_RAM_valid;

        req_rsp_valid = req_state && req_cyc >= cyc_t'(RAM_CYC - 1) && !req_oplsu[2];
        req_end       = req_state && req_cyc >= cyc_t'(RAM_CYC - 1);

        tmp_state = req_state && !req_end;

        RAM_ing_ready = rst_done && !tmp_state;
        ing_RAM_shake = ing_RAM_valid && RAM_ing_ready;

        // Two response slots always absorb the single outstanding read, so
        // a read only has to wait when both slots are held by responses the
        // consumer has not drained yet.  Stores never produce a response.
        rsp_full = rsp_valid && rsp1_valid;

        RAM_IFU_ready = RAM_ing_ready && !rsp_full;
        RAM_XIU_ready = rst_done && !IFU_RAM_valid && !hold_full &&
            (XIU_RAM_data.op[2] || !rsp_full);
        hold_push = RAM_XIU_ready && XIU_RAM_valid && !hold_direct;

        ing_RAM_valid = (IFU_RAM_valid && !rsp_full) ||
            (ing_is_hold && (hold_data.op[2] || !rsp_full)) ||
            (XIU_RAM_valid && !tmp_state &&
             (XIU_RAM_data.op[2] || !rsp_full));
        ing_RAM_oplsu = IFU_RAM_valid ? LsuLdW :
            (ing_is_hold ? OpLsu_t'(hold_data.op) : OpLsu_t'(XIU_RAM_data.op));
        ing_RAM_addr = IFU_RAM_valid ? IFU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L] :
            (ing_is_hold ? hold_data.addr[ADDR_SUB_H:ADDR_SUB_L] :
             XIU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L]);
        ing_RAM_data = ing_is_hold ? hold_data.data : XIU_RAM_data.data;
        ing_RAM_src = !IFU_RAM_valid;
        ing_RAM_shift = IFU_RAM_valid ? 2'b0 :
            (ing_is_hold ? hold_data.addr[1:0] : XIU_RAM_data.addr[1:0]);
        ing_RAM_prd = ing_is_hold ? hold_data.prd : XIU_RAM_data.prd;
        ing_RAM_old_wd = ing_is_hold ? hold_data.old_wd : XIU_RAM_data.old_wd;

        req_tdata = ram_data >> {req_shift, 3'b0};
        unique0 case (req_oplsu[1:0])
            2'b00:   req_odata = {{24{req_tdata[7]}}, req_tdata[7:0]};
            2'b10:   req_odata = req_tdata;
            default: req_odata = 'x;
        endcase
`ifdef SIMU

        trace_isu_valid  = !rst && req_src && req_state;
        trace_store_done = !rst && req_src && req_oplsu[2] && req_end;
        trace_commit     = req_Commit;
        if (!req_oplsu[2] && req_state && req_cyc >= cyc_t'(RAM_CYC - 1)) begin
            trace_commit.data = req_odata;
        end
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            req_state  <= 1'b0;
            req_cyc    <= '0;
            req_addr   <= '0;
            req_wdata  <= '0;
            req_ce_n   <= 1'b1;
            req_oe_n   <= 1'b1;
            req_we_n   <= 1'b1;
            req_be_n   <= 4'b1111;
            req_src    <= 1'b0;
            req_oplsu  <= LsuLdW;
            req_shift  <= '0;
            req_prd    <= '0;
            req_old_wd <= '0;
`ifdef SIMU
            req_Commit <= '0;
`endif
        end
        else begin
            unique case (tmp_state)
                0: begin  // idle
                    if (ing_RAM_shake) begin
                        req_state  <= 1;
                        req_cyc    <= '0;
                        req_ce_n   <= 0;
                        req_addr   <= ing_RAM_addr;
                        req_wdata  <= ing_RAM_data << {ing_RAM_shift, 3'b0};
                        req_oe_n   <= ing_RAM_oplsu[2];
                        req_we_n   <= !ing_RAM_oplsu[2];
                        req_be_n   <= ing_RAM_oplsu[1] ? 4'b0000 : ~(4'b0001 << ing_RAM_shift);
                        req_src    <= ing_RAM_src;
                        req_oplsu  <= ing_RAM_oplsu;
                        req_shift  <= ing_RAM_shift;
                        req_prd    <= ing_RAM_prd;
                        req_old_wd <= ing_RAM_old_wd;
`ifdef SIMU
                        req_Commit <= IFU_RAM_valid ? IFU_RAM_data.Commit :
                            (ing_is_hold ? hold_data.Commit : XIU_RAM_data.Commit);
`endif
                    end
                    else begin
                        req_state <= 0;
                        req_ce_n  <= 1;
                    end
                end
                1: begin  // work
                    if (req_cyc < cyc_t'(RAM_CYC - 1)) begin
                        req_cyc <= req_cyc + 1;
                    end
                end
            endcase
        end
    end

    always_ff @(posedge clk) begin : hold_ff
        if (rst) begin
            hold_valid <= 1'b0;
            hold1_valid <= 1'b0;
        end
        else begin
            if (hold_pop) begin
                if (hold1_valid) begin
                    hold_valid  <= 1'b1;
                    hold_data   <= hold1_data;
                    hold1_valid <= hold_push;
                    if (hold_push) begin
                        hold1_data <= XIU_RAM_data;
                    end
                end
                else begin
                    hold_valid  <= hold_push;
                    if (hold_push) begin
                        hold_data <= XIU_RAM_data;
                    end
                    hold1_valid <= 1'b0;
                end
            end
            else if (hold_push) begin
                if (hold_valid) begin
                    hold1_valid <= 1'b1;
                    hold1_data  <= XIU_RAM_data;
                end
                else begin
                    hold_valid <= 1'b1;
                    hold_data  <= XIU_RAM_data;
                end
            end
        end
    end

    logic   [1:0] rsp_shift;
    OpLsu_t       rsp_oplsu;
    logic   [1:0] rsp1_shift;
    OpLsu_t       rsp1_oplsu;
    data_t        rsp1_rdata;
    data_t        rsp_tdata;
    data_t        rsp_odata;
    pgr_t         rsp_prd;
    pgr_t         rsp_old_wd;
    logic         rsp_src;
    pgr_t         rsp1_prd;
    pgr_t         rsp1_old_wd;
    logic         rsp1_src;
`ifdef SIMU
    Commit_t rsp_Commit;
    Commit_t rsp1_Commit;
`endif

    logic RAM_out_valid;
    logic out_RAM_ready;
    logic out_RAM_shake;

    // The read response is presented combinationally on the SRAM's last
    // cycle so a ready downstream can consume it one cycle earlier than a
    // captured round trip.  A two-entry elastic buffer (head + tail) holds
    // responses the downstream does not consume immediately.  The single
    // outstanding read and the rsp_full issue gate guarantee the arriving
    // response always fits, so req_end no longer depends on the
    // held-response state and the SRAM control chain stays register-driven.
    always_comb begin
        logic         out_src;
        logic   [1:0] out_shift;
        OpLsu_t       out_oplsu;
        data_t        out_raw;
        pgr_t         out_prd;
        pgr_t         out_old_wd;
`ifdef SIMU
        Commit_t      out_Commit;
`endif

        if (rsp_valid) begin
            out_src    = rsp_src;
            out_shift  = rsp_shift;
            out_oplsu  = rsp_oplsu;
            out_raw    = rsp_rdata;
            out_prd    = rsp_prd;
            out_old_wd = rsp_old_wd;
`ifdef SIMU
            out_Commit = rsp_Commit;
`endif
        end
        else begin
            out_src    = req_src;
            out_shift  = req_shift;
            out_oplsu  = req_oplsu;
            out_raw    = ram_data;
            out_prd    = req_prd;
            out_old_wd = req_old_wd;
`ifdef SIMU
            out_Commit = req_Commit;
            if (!req_oplsu[2]) out_Commit.data = req_odata;
`endif
        end

        RAM_out_valid     = !rst && (rsp_valid || req_rsp_valid);
        RAM_IFU_valid     = RAM_out_valid && !out_src;
        RAM_IFU_data.data = out_raw;
`ifdef SIMU
        RAM_IFU_data.Commit = out_Commit;
`endif

        RAM_XIU_valid   = RAM_out_valid && out_src;
        RAM_XIU_data.prd = out_prd;
        RAM_XIU_data.old_wd = out_old_wd;
        rsp_tdata       = out_raw >> {out_shift, 3'b0};
        unique0 case (out_oplsu[1:0])
            2'b00:   rsp_odata = {{24{rsp_tdata[7]}}, rsp_tdata[7:0]};
            2'b10:   rsp_odata = rsp_tdata;
            default: rsp_odata = 'x;
        endcase
        RAM_XIU_data.wdata = rsp_odata;
`ifdef SIMU
        RAM_XIU_data.Commit = out_Commit;

        trace_rsp_valid  = RAM_out_valid && out_src;
        trace_rsp_commit = out_Commit;
`endif

        out_RAM_ready = out_src ? XIU_RAM_ready : IFU_RAM_ready;
        out_RAM_shake = RAM_out_valid && out_RAM_ready;
    end

    always_ff @(posedge clk) begin : rsp_ff
        logic live_capture;

        if (rst) begin
            rsp_valid  <= 1'b0;
            rsp1_valid <= 1'b0;
        end
        else begin
            // Capture the live response unless the empty buffer presented it
            // combinationally and the downstream consumed it this cycle.
            live_capture = req_rsp_valid && (rsp_valid || !out_RAM_shake);

            if (out_RAM_shake && rsp_valid) begin
                if (rsp1_valid) begin
                    rsp_valid  <= 1'b1;
                    rsp_shift  <= rsp1_shift;
                    rsp_oplsu  <= rsp1_oplsu;
                    rsp_rdata  <= rsp1_rdata;
                    rsp_prd    <= rsp1_prd;
                    rsp_old_wd <= rsp1_old_wd;
                    rsp_src    <= rsp1_src;
`ifdef SIMU
                    rsp_Commit <= rsp1_Commit;
`endif
                    rsp1_valid <= live_capture;
                    if (live_capture) begin
                        rsp1_shift  <= req_shift;
                        rsp1_oplsu  <= req_oplsu;
                        rsp1_rdata  <= ram_data;
                        rsp1_prd    <= req_prd;
                        rsp1_old_wd <= req_old_wd;
                        rsp1_src    <= req_src;
`ifdef SIMU
                        rsp1_Commit      <= req_Commit;
                        rsp1_Commit.data <= req_odata;
`endif
                    end
                end
                else begin
                    rsp_valid <= live_capture;
                    if (live_capture) begin
                        rsp_shift  <= req_shift;
                        rsp_oplsu  <= req_oplsu;
                        rsp_rdata  <= ram_data;
                        rsp_prd    <= req_prd;
                        rsp_old_wd <= req_old_wd;
                        rsp_src    <= req_src;
`ifdef SIMU
                        rsp_Commit      <= req_Commit;
                        rsp_Commit.data <= req_odata;
`endif
                    end
                    rsp1_valid <= 1'b0;
                end
            end
            else if (live_capture) begin
                if (rsp_valid) begin
                    rsp1_valid  <= 1'b1;
                    rsp1_shift  <= req_shift;
                    rsp1_oplsu  <= req_oplsu;
                    rsp1_rdata  <= ram_data;
                    rsp1_prd    <= req_prd;
                    rsp1_old_wd <= req_old_wd;
                    rsp1_src    <= req_src;
`ifdef SIMU
                    rsp1_Commit      <= req_Commit;
                    rsp1_Commit.data <= req_odata;
`endif
                end
                else begin
                    rsp_valid  <= 1'b1;
                    rsp_shift  <= req_shift;
                    rsp_oplsu  <= req_oplsu;
                    rsp_rdata  <= ram_data;
                    rsp_prd    <= req_prd;
                    rsp_old_wd <= req_old_wd;
                    rsp_src    <= req_src;
`ifdef SIMU
                    rsp_Commit      <= req_Commit;
                    rsp_Commit.data <= req_odata;
`endif
                end
            end
        end
    end

endmodule
