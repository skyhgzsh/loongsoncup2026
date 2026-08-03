`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// One independent asynchronous-SRAM controller.  BSE and EXT instantiate
// this controller separately, so their reg_state and response slots are distinct.
// Word accesses are expected to be aligned; byte accesses select one lane.
module BSE (
    input logic clk,
    input logic rst,

    output logic      RAM_valid,
    output addr_sub_t RAM_addr,
    output logic      RAM_wen,
    output data_t     RAM_wdata,
    output strb_t     RAM_be_n,
    input  data_t     RAM_rdata,

    input  logic     IFU_RAM_valid,
    input  IFU_LSU_t IFU_RAM_data,
    output logic     RAM_IFU_ready,
    output logic     RAM_IFU_valid,
    output LSU_IFU_t RAM_IFU_data,
    input  logic     IFU_RAM_ready,

`ifdef SIMU
    output logic    trace_isu_valid,
    output logic    trace_store_done,
    output Commit_t trace_commit,
`endif

    input  logic     ISU_RAM_valid,
    input  ISU_LSU_t ISU_RAM_data,
    output logic     RAM_ISU_ready,
    output logic     RAM_ISU_valid,
    output WBU_t     RAM_ISU_data,
    input  logic     ISU_RAM_ready
);

    typedef enum logic {
        state_idle = 1'b0,
        state_work = 1'b1
    } state_t;

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    state_t    reg_state;
    state_t    tmp_state;
    cyc_t      cyc;
    addr_sub_t req_addr;
    data_t     req_wdata;
    strb_t     req_be_n;
    logic      req_write;
    logic      req_isu;
    logic      req_sign;
    gpr_t      req_gr;

`ifdef SIMU
    Commit_t req_Commit;
`endif

    logic  req_fire;
    logic  req_done;
    logic  rsp_ready;
    logic  rsp_fire;
    logic  rsp_fill;
    logic  rsp_valid;
    logic  rsp_isu;
    logic  rsp_slot_ready;
    data_t rsp_data;
    gpr_t  rsp_gr;
    data_t rsp_fill_data;

`ifdef SIMU
    Commit_t rsp_Commit;
`endif

    always_comb begin
        rsp_ready = rsp_isu ? ISU_RAM_ready : IFU_RAM_ready;
        rsp_fire  = !rst && rsp_valid && rsp_ready;
        rsp_slot_ready = !rsp_valid || rsp_fire;
        rsp_fill  = !rst && reg_state == state_work && req_done && !req_write && rsp_slot_ready;

        tmp_state = reg_state;
        if (reg_state == state_work && req_done && (req_write || rsp_slot_ready))
            tmp_state = state_idle;

        // IFU wins when both request streams target this RAM.  The losing
        // stream sees ready low and therefore retains its transaction.
        RAM_IFU_ready = !rst && tmp_state == state_idle;
        RAM_ISU_ready = !rst && tmp_state == state_idle && !IFU_RAM_valid;

        req_fire = (IFU_RAM_valid && RAM_IFU_ready) || (ISU_RAM_valid && RAM_ISU_ready);

        req_sign = 1;

        RAM_valid = !rst && reg_state == state_work;
        RAM_addr  = req_addr;
        RAM_wen   = req_write;
        RAM_wdata = req_wdata;
        RAM_be_n  = req_be_n;

        RAM_IFU_valid = !rst && rsp_valid && !rsp_isu;
        RAM_ISU_valid = !rst && rsp_valid && rsp_isu;

        unique0 case (req_be_n)
            4'b1110: rsp_fill_data = req_sign ? {{24{RAM_rdata[7]}}, RAM_rdata[7:0]} : {24'b0, RAM_rdata[7:0]};
            4'b1101: rsp_fill_data = req_sign ? {{24{RAM_rdata[15]}}, RAM_rdata[15:8]} : {24'b0, RAM_rdata[15:8]};
            4'b1011: rsp_fill_data = req_sign ? {{24{RAM_rdata[23]}}, RAM_rdata[23:16]} : {24'b0, RAM_rdata[23:16]};
            4'b0111: rsp_fill_data = req_sign ? {{24{RAM_rdata[31]}}, RAM_rdata[31:24]} : {24'b0, RAM_rdata[31:24]};
            default: rsp_fill_data = RAM_rdata;
        endcase

        RAM_IFU_data.data = rsp_data;

        RAM_ISU_data.data = rsp_data;
        RAM_ISU_data.gr   = rsp_gr;
`ifdef SIMU
        RAM_IFU_data.Commit = rsp_Commit;
        RAM_ISU_data.Commit = rsp_Commit;

        trace_isu_valid  = !rst && req_isu && reg_state == state_work;
        trace_store_done = !rst && req_isu && req_write && req_done;
        trace_commit     = req_Commit;
        if (!req_write && reg_state == state_work && req_done) begin
            trace_commit.data = rsp_fill_data;
        end
`endif
    end

    always_comb begin
        // A store has no IFU/WBU response.  A load fills the independent
        // response slot when the SRAM cycle completes; if that slot is still
        // occupied, the request side holds this work item at the done cycle.
        req_done = reg_state == state_work && cyc == cyc_t'(RAM_CYC - 1);
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_state     <= state_idle;
            cyc       <= '0;
            req_addr  <= '0;
            req_wdata <= '0;
            req_be_n  <= 4'b1111;
            req_write <= 1'b0;
            req_isu   <= 1'b0;
            req_gr    <= '0;
            rsp_valid <= 1'b0;
            rsp_isu   <= 1'b0;
            rsp_data  <= '0;
            rsp_gr    <= '0;
`ifdef SIMU
            req_Commit <= '0;
            rsp_Commit <= '0;
`endif
        end
        else begin
            reg_state <= tmp_state;

            if (rsp_fill) begin
                rsp_valid <= 1'b1;
                rsp_isu   <= req_isu;
                rsp_data  <= req_isu ? rsp_fill_data : RAM_rdata;
                rsp_gr    <= req_gr;
`ifdef SIMU
                rsp_Commit      <= req_Commit;
                rsp_Commit.data <= req_isu ? rsp_fill_data : RAM_rdata;
`endif
            end
            else if (rsp_fire) begin
                rsp_valid <= 1'b0;
            end

            unique case (tmp_state)
                state_idle: begin
                    if (req_fire) begin
                        reg_state <= state_work;
                        cyc   <= '0;

                        if (IFU_RAM_valid) begin
                            req_addr  <= IFU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                            req_wdata <= '0;
                            req_be_n  <= 4'b0000;
                            req_write <= 1'b0;
                            req_isu   <= 1'b0;
                            req_gr    <= '0;
`ifdef SIMU
                            req_Commit <= IFU_RAM_data.Commit;
`endif
                        end
                        else begin
                            req_addr <= ISU_RAM_data.addr_sub[ADDR_SUB_H:ADDR_SUB_L];
                            req_write <= ISU_RAM_data.oplsu[2];
                            req_isu <= 1'b1;
                            req_gr <= ISU_RAM_data.gr;
                            req_wdata <= ISU_RAM_data.data << {ISU_RAM_data.addr_sub[ADDR_L-1:0], 3'b0};
                            req_be_n <= ISU_RAM_data.oplsu[1] ? 4'b0000 :
                                ~(4'b0001 << ISU_RAM_data.addr_sub[ADDR_L-1:0]);
`ifdef SIMU
                            req_Commit <= ISU_RAM_data.Commit;
`endif
                        end
                    end
                end

                state_work: begin
                    if (!req_done) begin
                        cyc <= cyc + 1'b1;
                    end
                end
            endcase
        end
    end

endmodule
