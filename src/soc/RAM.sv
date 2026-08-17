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
    output logic     RAM_XIU_canceled,
    input  logic     XIU_RAM_ready,

    // Cancel a not-yet-started XIU request.  The cache uses this to retract
    // a speculative load that turned out to be a hit.  Requests already in
    // the SRAM cycle complete normally and their response is dropped by the
    // requester; a request still sitting in the hold buffer is marked
    // dropped and emits a placeholder response in its original order slot
    // so the requester's response FIFO stays aligned.
    input  logic      XIU_RAM_cancel,
    input  waddr_t    XIU_RAM_cancel_addr,
    // Same-cycle retraction for a load whose hit was already known: no
    // address compare is needed because it targets the request captured this
    // cycle.
    input  logic      XIU_RAM_cancel_same
);

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    logic req_state;
    // "Still working" indicator, registered one edge ahead of the SRAM
    // cycle's last beat so the IOB control registers do not depend on the
    // req_cyc compare.  req_busy is 1 during the early beats of a request
    // and 0 in the final beat and in idle, i.e. it holds exactly the values
    // the old combinational tmp_state presented each cycle.
    logic req_busy;
    cyc_t req_cyc;

    (* iob = "true" *)
    addr_sub_t req_addr;
    //    (* iob = "true" *)
    data_t     req_wdata;
    (* iob = "true" *)
    data_t     rsp_rdata;
    (* iob = "true" *)
    logic      req_ce_n;
    (* iob = "true" *)
    logic      req_oe_n;
    (* iob = "true" *)
    logic      req_we_n;
    //    (* iob = "true" *)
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
        req_busy   = 1'b0;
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
    end

`endif

    logic         req_src;
    OpLsu_t       req_oplsu;
    logic   [1:0] req_shift;
    pgr_t         req_prd;
    pgr_t         req_old_wd;
    logic         req_end;
    // Registered one SRAM cycle before the read data is presented.  The
    // response select signals therefore leave a register on the edge the
    // data arrives instead of being computed from req_cyc, keeping the
    // SRAM-cycle compare off the long controller -> LSU/WBU path.
    logic         rsp_valid_q;
    logic         rsp_valid_q2;
    logic         rsp_src_q;
    logic   [1:0] rsp_shift_q;
    OpLsu_t       rsp_oplsu_q;
    pgr_t         rsp_prd_q;
    pgr_t         rsp_old_wd_q;
`ifdef SIMU
    Commit_t      rsp_Commit_q;
`endif

`ifdef SIMU
    Commit_t req_Commit;
`endif

    logic            ing_RAM_valid;
    OpLsu_t          ing_RAM_oplsu;
    addr_sub_t       ing_RAM_addr;
    data_t           ing_RAM_data;
    logic            ing_RAM_src;
    logic      [1:0] ing_RAM_shift;
    logic      [1:0] ing_RAM_wshift;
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
    data_t    hold_wdata;
    data_t    hold1_wdata;
    logic     hold_pop;
    logic     drop_pop;
    logic     hold_push;
    logic     hold_direct;
    logic     ing_is_hold;
    logic     hold_drop;
    logic     hold1_drop;

    // A canceled hold entry can leave the request FIFO immediately even when
    // an older SRAM response is already armed.  Its placeholder waits here
    // until that older response has been presented or queued.
    logic drop_pending_valid;

    logic RAM_ing_ready;
    logic ing_RAM_shake;

    // Registered IFU refill request.  The instruction cache's refill state
    // used to gate the SRAM arbitration combinationally, which pulled the
    // IFU -> RAM-controller distance onto every req_* setup path.  Parking
    // the request in this register cuts that chain; the arbitration muxes
    // now read a local register, and only the capture hop crosses the chip.
    logic     reg_ifu_valid;
    IFU_RAM_t reg_ifu_data;
    logic     ifu_pop;

    logic req_rsp_valid;

    data_t req_tdata;
    data_t req_odata;

    assign RAM_ing_ready = !req_busy;
    assign RAM_XIU_ready = !hold1_valid;

    always_comb begin
        ifu_pop = reg_ifu_valid && RAM_ing_ready;
        RAM_IFU_ready = !reg_ifu_valid || ifu_pop;

        hold_pop    = !req_busy && !reg_ifu_valid && hold_valid && !hold_drop;
        hold_direct = !req_busy && !reg_ifu_valid && !hold_valid;
        // While an IFU refill is parked or the SRAM cycle is busy, incoming
        // XIU requests queue in the two-entry hold buffer.  Keeping
        // RAM_XIU_ready independent of reg_ifu_valid cuts the IFU->ready->
        // cache->request chain off the controller CE paths.
        hold_push   = !hold1_valid && XIU_RAM_valid && !hold_direct;

        ing_is_hold = hold_valid && !reg_ifu_valid && !hold_drop;

        ing_RAM_valid = reg_ifu_valid || ing_is_hold ||
            (XIU_RAM_valid && !req_busy && !hold_valid);
        ing_RAM_oplsu = reg_ifu_valid ? LsuLdW :
            (ing_is_hold ? OpLsu_t'(hold_data.op) : OpLsu_t'(XIU_RAM_data.op));
        ing_RAM_addr = reg_ifu_valid ? reg_ifu_data.addr[ADDR_SUB_H:ADDR_SUB_L] :
            (ing_is_hold ? hold_data.addr[ADDR_SUB_H:ADDR_SUB_L] :
             XIU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L]);
        ing_RAM_data = ing_is_hold ? hold_wdata : XIU_RAM_data.data;
        ing_RAM_src = !reg_ifu_valid;
        ing_RAM_shift = reg_ifu_valid ? 2'b0 :
            (ing_is_hold ? hold_data.addr[1:0] : XIU_RAM_data.addr[1:0]);
        ing_RAM_wshift = ing_is_hold ? 2'b0 : XIU_RAM_data.addr[1:0];
        ing_RAM_prd = ing_is_hold ? hold_data.prd : XIU_RAM_data.prd;
        ing_RAM_old_wd = ing_is_hold ? hold_data.old_wd : XIU_RAM_data.old_wd;

        req_rsp_valid = req_state && req_cyc >= cyc_t'(RAM_CYC - 1) && !req_oplsu[2];
        req_end       = req_state && req_cyc >= cyc_t'(RAM_CYC - 1);

        // A dropped hold entry emits its placeholder response at the point
        // where it would normally have been dispatched, so response order is
        // preserved.  Skip the cycle a real response also completes to keep
        // the response FIFO to one push per edge.
        drop_pop = !req_busy && !reg_ifu_valid && hold_valid && hold_drop &&
                   !rsp_valid_q && !rsp_valid_q2 && !drop_pending_valid;

        ing_RAM_shake = ing_RAM_valid && RAM_ing_ready;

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

    always_ff @(posedge clk) begin : drop_pending_ff
        if (rst) begin
            drop_pending_valid <= 1'b0;
        end
        else begin
            if (drop_emit) begin
                drop_pending_valid <= 1'b0;
            end
            if (drop_pop && !drop_direct) begin
                drop_pending_valid <= 1'b1;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            req_state  <= 1'b0;
            req_busy   <= 1'b0;
            req_cyc    <= '0;
            rsp_valid_q <= 1'b0;
            rsp_valid_q2 <= 1'b0;
            rsp_src_q    <= 1'b0;
            rsp_shift_q  <= '0;
            rsp_oplsu_q  <= LsuLdW;
            rsp_prd_q    <= '0;
            rsp_old_wd_q <= '0;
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
            unique case (req_busy)
                0: begin  // idle
                    if (ing_RAM_shake) begin
                        req_state  <= 1;
                        req_cyc    <= '0;
                        req_ce_n   <= 0;
                        req_addr   <= ing_RAM_addr;
                        req_wdata  <= ing_RAM_data << {ing_RAM_wshift, 3'b0};
                        req_oe_n   <= ing_RAM_oplsu[2];
                        req_we_n   <= !ing_RAM_oplsu[2];
                        req_be_n   <= reg_ifu_valid ? 4'b0000 :
                                      ((hold_valid && !reg_ifu_valid && !hold_drop)
                                       ? hold_data.be_n : XIU_RAM_data.be_n);
                        req_src    <= ing_RAM_src;
                        req_oplsu  <= ing_RAM_oplsu;
                        req_shift  <= ing_RAM_shift;
                        req_prd    <= ing_RAM_prd;
                        req_old_wd <= ing_RAM_old_wd;
`ifdef SIMU
                        req_Commit <= reg_ifu_valid ? reg_ifu_data.Commit :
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

            // req_busy tracks the controller's early beats: it rises with a
            // dispatch and falls on the edge that enters the final SRAM
            // beat (req_cyc == RAM_CYC - 2 for RAM_CYC >= 2).  This replaces
            // the req_cyc >= RAM_CYC-1 compare that used to sit in the load
            // enable of every IOB control register.
            if (ing_RAM_shake) begin
                req_busy <= 1'b1;
            end
            else begin
                req_busy <= req_busy && (req_cyc != cyc_t'(RAM_CYC - 2));
            end

            // Arm the qualifier one edge before req_cyc reaches RAM_CYC-1.
            // Clear it again in the response cycle itself (req_end) so it is
            // high for exactly one cycle, and drop it whenever a fresh
            // request is dispatched on this edge.  RAM_CYC >= 2 for the
            // supported configurations.
            if (ing_RAM_shake) begin
                rsp_valid_q <= 1'b0;
            end
            else begin
                rsp_valid_q <= req_state && !req_oplsu[2] && !req_end &&
                               req_cyc >= cyc_t'(RAM_CYC - 2);
            end

            // All SRAM read data enters through the IOB rsp_rdata register.
            // The access lasts the full three beats; rsp_rdata latches the
            // bus at the edge that closes the third beat, and the response
            // metadata is registered in the same edge for presentation on
            // the following cycle.
            rsp_rdata <= ram_data;
            rsp_valid_q2 <= rsp_valid_q;
            if (rsp_valid_q) begin
                rsp_src_q    <= req_src;
                rsp_shift_q  <= req_shift;
                rsp_oplsu_q  <= req_oplsu;
                rsp_prd_q    <= req_prd;
                rsp_old_wd_q <= req_old_wd;
`ifdef SIMU
                rsp_Commit_q      <= req_Commit;
                rsp_Commit_q.data <= req_odata;
`endif
            end

        end
    end

    always_ff @(posedge clk) begin : ifu_req_ff
        if (rst) begin
            reg_ifu_valid <= 1'b0;
        end
        else if (IFU_RAM_valid && RAM_IFU_ready) begin
            reg_ifu_valid <= 1'b1;
            reg_ifu_data  <= IFU_RAM_data;
        end
        else if (ifu_pop) begin
            reg_ifu_valid <= 1'b0;
        end
    end

    always_ff @(posedge clk) begin : hold_ff
        if (rst) begin
            hold_valid <= 1'b0;
            hold1_valid <= 1'b0;
            hold_drop  <= 1'b0;
            hold1_drop <= 1'b0;
            hold_wdata  <= '0;
            hold1_wdata <= '0;
        end
        else begin
            if (hold_pop || drop_pop) begin
                if (hold1_valid) begin
                    hold_valid  <= 1'b1;
                    hold_data   <= hold1_data;
                    hold_wdata  <= hold1_wdata;
                    hold_drop   <= hold1_drop;
                    hold1_valid <= hold_push;
                    hold1_drop  <= 1'b0;
                    if (hold_push) begin
                        hold1_data  <= XIU_RAM_data;
                        hold1_wdata <= XIU_RAM_data.data << {XIU_RAM_data.addr[1:0], 3'b0};
                        hold1_drop  <= XIU_RAM_cancel_same && !XIU_RAM_data.op[2];
                    end
                end
                else begin
                    hold_valid  <= hold_push;
                    hold_drop   <= 1'b0;
                    if (hold_push) begin
                        hold_data  <= XIU_RAM_data;
                        hold_wdata <= XIU_RAM_data.data << {XIU_RAM_data.addr[1:0], 3'b0};
                        hold_drop  <= XIU_RAM_cancel_same && !XIU_RAM_data.op[2];
                    end
                    hold1_valid <= 1'b0;
                    hold1_drop  <= 1'b0;
                end
            end
            else if (hold_push) begin
                if (hold_valid) begin
                    hold1_valid <= 1'b1;
                    hold1_data  <= XIU_RAM_data;
                    hold1_wdata <= XIU_RAM_data.data << {XIU_RAM_data.addr[1:0], 3'b0};
                    hold1_drop  <= XIU_RAM_cancel_same && !XIU_RAM_data.op[2];
                end
                else begin
                    hold_valid <= 1'b1;
                    hold_data  <= XIU_RAM_data;
                    hold_wdata <= XIU_RAM_data.data << {XIU_RAM_data.addr[1:0], 3'b0};
                    hold_drop  <= XIU_RAM_cancel_same && !XIU_RAM_data.op[2];
                end
            end

            // Retract a request that is still queued.  A same-cycle cancel
            // already marked the incoming capture above; this catches the
            // one-cycle-later fresh-hit cancel by address match.  When hold0
            // is being dispatched this edge, the match must target the entry
            // moving from hold1 (or nobody), never the one that is leaving.
            if (XIU_RAM_cancel) begin
                if (hold_pop || drop_pop) begin
                    if (hold1_valid && !hold1_data.op[2] &&
                        (~|(hold1_data.addr ^ XIU_RAM_cancel_addr))) begin
                        hold_drop <= 1'b1;
                    end
                end
                else begin
                    if (hold_valid && !hold_data.op[2] &&
                        (~|(hold_data.addr ^ XIU_RAM_cancel_addr))) begin
                        hold_drop <= 1'b1;
                    end
                    if (hold1_valid && !hold1_data.op[2] &&
                        (~|(hold1_data.addr ^ XIU_RAM_cancel_addr))) begin
                        hold1_drop <= 1'b1;
                    end
                end
            end
        end
    end

    data_t        rsp_odata;

    logic RAM_out_valid;
    logic out_RAM_ready;
    logic out_RAM_shake;
    logic comb_consumed;
    logic drop_direct;
    logic drop_emit;
    logic [1:0] push_idx;

    // 4-entry shift-register response FIFO.  The SRAM cycle always completes
    // after RAM_CYC clocks, so the response acceptance no longer sits on the
    // req_end / req_be_n chain; each load response is pushed here and
    // presented oldest-first.  The head is always entry 0, so the
    // presentation path is a plain register read with no select mux.  At
    // most four requests (LSU slot + 2-entry hold + one SRAM cycle) can be
    // outstanding, so four entries never overflow.
    logic [3:0] rsp_valid;
    logic [1:0] f_shift [4];
    logic       f_canceled [4];
    OpLsu_t     f_oplsu [4];
    data_t      f_rdata [4];
    pgr_t       f_prd [4];
    pgr_t       f_old_wd [4];
    logic       f_src [4];
`ifdef SIMU
    Commit_t f_Commit [4];
`endif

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

        if (rsp_valid[0]) begin
            out_src    = f_src[0];
            out_shift  = f_shift[0];
            out_oplsu  = f_oplsu[0];
            out_raw    = f_rdata[0];
            out_prd    = f_prd[0];
            out_old_wd = f_old_wd[0];
`ifdef SIMU
            out_Commit = f_Commit[0];
`endif
        end
        else begin
            out_src    = rsp_src_q;
            out_shift  = rsp_shift_q;
            out_oplsu  = rsp_oplsu_q;
            out_raw    = rsp_rdata;
            out_prd    = rsp_prd_q;
            out_old_wd = rsp_old_wd_q;
`ifdef SIMU
            out_Commit = rsp_Commit_q;
`endif
        end

        RAM_out_valid     = rsp_valid[0] || rsp_valid_q2;
        RAM_IFU_valid     = RAM_out_valid && !out_src;
        RAM_IFU_data.data = out_raw;
`ifdef SIMU
        RAM_IFU_data.Commit = out_Commit;
`endif

        RAM_XIU_valid   = RAM_out_valid && out_src;
        RAM_XIU_canceled = RAM_out_valid && out_src && rsp_valid[0] && f_canceled[0];
        RAM_XIU_data.prd = out_prd;
        RAM_XIU_data.old_wd = out_old_wd;
        // Byte-lane shift and sign extension share one 4-bit select (op,
        // shift), so every result bit collapses to a single 16:1 LUT
        // instead of a shifter followed by an extension mux.
        unique0 case ({out_oplsu[1:0], out_shift})
            4'b1000: rsp_odata = out_raw;
            4'b0000: rsp_odata = {{24{out_raw[7]}},  out_raw[7:0]};
            4'b0001: rsp_odata = {{24{out_raw[15]}}, out_raw[15:8]};
            4'b0010: rsp_odata = {{24{out_raw[23]}}, out_raw[23:16]};
            4'b0011: rsp_odata = {{24{out_raw[31]}}, out_raw[31:24]};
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
        comb_consumed = rsp_valid_q2 && !rsp_valid[0] && out_RAM_ready;

        drop_direct = drop_pop && !rsp_valid_q;
        drop_emit = drop_pending_valid &&
                    !(rsp_valid_q2 && !comb_consumed);

        // The push target: the first empty slot after the eventual pop shift.
        push_idx = !rsp_valid[0] ? 2'd0 :
                   !rsp_valid[1] ? (out_RAM_ready ? 2'd0 : 2'd1) :
                   !rsp_valid[2] ? (out_RAM_ready ? 2'd1 : 2'd2) :
                                   (out_RAM_ready ? 2'd2 : 2'd3);
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            rsp_valid <= '0;
        end
        else begin
            // Pop the head (entry 0) when it was presented and accepted:
            // the remaining entries shift down one slot.
            if (rsp_valid[0] && out_RAM_ready) begin
                rsp_valid[0] <= rsp_valid[1];
                rsp_valid[1] <= rsp_valid[2];
                rsp_valid[2] <= rsp_valid[3];
                rsp_valid[3] <= 1'b0;
                f_shift[0]  <= f_shift[1];
                f_shift[1]  <= f_shift[2];
                f_shift[2]  <= f_shift[3];
                f_canceled[0] <= f_canceled[1];
                f_canceled[1] <= f_canceled[2];
                f_canceled[2] <= f_canceled[3];
                f_oplsu[0]  <= f_oplsu[1];
                f_oplsu[1]  <= f_oplsu[2];
                f_oplsu[2]  <= f_oplsu[3];
                f_rdata[0]  <= f_rdata[1];
                f_rdata[1]  <= f_rdata[2];
                f_rdata[2]  <= f_rdata[3];
                f_prd[0]    <= f_prd[1];
                f_prd[1]    <= f_prd[2];
                f_prd[2]    <= f_prd[3];
                f_old_wd[0] <= f_old_wd[1];
                f_old_wd[1] <= f_old_wd[2];
                f_old_wd[2] <= f_old_wd[3];
                f_src[0]    <= f_src[1];
                f_src[1]    <= f_src[2];
                f_src[2]    <= f_src[3];
`ifdef SIMU
                f_Commit[0] <= f_Commit[1];
                f_Commit[1] <= f_Commit[2];
                f_Commit[2] <= f_Commit[3];
`endif
            end
            // Real responses are always queued before deferred placeholders.
            // A direct placeholder is only possible when no response is armed;
            // otherwise drop_pending_ff holds it until the older response has
            // been consumed or queued.
            if ((rsp_valid_q2 && !comb_consumed) || drop_direct || drop_emit) begin
                rsp_valid[push_idx] <= 1'b1;
                if (drop_direct || drop_emit) begin
                    f_canceled[push_idx] <= 1'b1;
                    f_shift[push_idx]   <= '0;
                    f_oplsu[push_idx]   <= LsuLdW;
                    f_rdata[push_idx]   <= '0;
                    f_prd[push_idx]     <= '0;
                    f_old_wd[push_idx]  <= '0;
                    f_src[push_idx]     <= 1'b1;
`ifdef SIMU
                    f_Commit[push_idx]  <= '0;
`endif
                end
                else begin
                    f_canceled[push_idx] <= 1'b0;
                    f_shift[push_idx]   <= rsp_shift_q;
                    f_oplsu[push_idx]   <= rsp_oplsu_q;
                    f_rdata[push_idx]   <= rsp_rdata;
                    f_prd[push_idx]     <= rsp_prd_q;
                    f_old_wd[push_idx]  <= rsp_old_wd_q;
                    f_src[push_idx]     <= rsp_src_q;
`ifdef SIMU
                    f_Commit[push_idx]      <= rsp_Commit_q;
`endif
                end
            end
        end
    end

endmodule
