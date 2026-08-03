`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// One independent asynchronous-SRAM controller.  BSE and EXT instantiate
// this controller separately, so their reg_state and response slots are distinct.
// Board-facing pins are registered here so the external timing path is flop-to-pin.
// Word accesses are expected to be aligned; byte accesses select one lane.
module EXT (
    input logic clk,
    input logic rst,

    output logic      RAM_valid,
    output addr_sub_t RAM_addr,
    output logic      RAM_wen,
    output data_t     RAM_wdata,
    output strb_t     RAM_be_n,
    output logic      RAM_ce_n,
    output logic      RAM_oe_n,
    output logic      RAM_we_n,
    output logic      RAM_data_oe,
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

    typedef enum logic [1:0] {
        state_idle = 2'b00,
        state_work = 2'b01,
        state_send = 2'b10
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
    data_t     rsp_rdata;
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
    data_t rsp_data;

    always_comb begin
        rsp_ready = req_isu ? ISU_RAM_ready : IFU_RAM_ready;

        tmp_state = reg_state;
        if (reg_state == state_work && req_write && req_done)
            tmp_state = state_idle;
        if (reg_state == state_send && rsp_ready)
            tmp_state = state_idle;

        // IFU wins when both request streams target this RAM.  The losing
        // stream sees ready low and therefore retains its transaction.
        RAM_IFU_ready = !rst && tmp_state == state_idle;
        RAM_ISU_ready = !rst && tmp_state == state_idle && !IFU_RAM_valid;

        req_fire = (IFU_RAM_valid && RAM_IFU_ready) || (ISU_RAM_valid && RAM_ISU_ready);

        req_sign = 1;

        RAM_IFU_valid = !rst && reg_state == state_send && !req_isu;
        RAM_ISU_valid = !rst && reg_state == state_send && req_isu;

        unique0 case (req_be_n)
            4'b1110: rsp_data = req_sign ? {{24{rsp_rdata[7]}}, rsp_rdata[7:0]} : {24'b0, rsp_rdata[7:0]};
            4'b1101: rsp_data = req_sign ? {{24{rsp_rdata[15]}}, rsp_rdata[15:8]} : {24'b0, rsp_rdata[15:8]};
            4'b1011: rsp_data = req_sign ? {{24{rsp_rdata[23]}}, rsp_rdata[23:16]} : {24'b0, rsp_rdata[23:16]};
            4'b0111: rsp_data = req_sign ? {{24{rsp_rdata[31]}}, rsp_rdata[31:24]} : {24'b0, rsp_rdata[31:24]};
            default: rsp_data = rsp_rdata;
        endcase

        RAM_IFU_data.data = rsp_rdata;

        RAM_ISU_data.data = rsp_data;
        RAM_ISU_data.gr   = req_gr;
`ifdef SIMU
        RAM_IFU_data.Commit      = req_Commit;
        RAM_IFU_data.Commit.data = rsp_rdata;
        RAM_ISU_data.Commit      = req_Commit;
        RAM_ISU_data.Commit.data = rsp_data;

        trace_isu_valid  = !rst && req_isu && reg_state != state_idle;
        trace_store_done = !rst && req_isu && req_write && req_done;
        trace_commit     = req_Commit;
        if (!req_write && reg_state == state_send) begin
            trace_commit.data = rsp_data;
        end
`endif
    end

    always_comb begin
        // A write has no response.  A read captures the bus value and holds
        // it in state_send until the selected consumer accepts it.
        req_done = reg_state == state_work && cyc == cyc_t'(RAM_CYC - 1);
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            reg_state     <= state_idle;
            cyc           <= '0;
            req_addr      <= '0;
            req_wdata     <= '0;
            req_be_n      <= 4'b1111;
            rsp_rdata     <= '0;
            req_write     <= 1'b0;
            req_isu       <= 1'b0;
            req_gr        <= '0;
            RAM_valid     <= 1'b0;
            RAM_addr      <= '0;
            RAM_wen       <= 1'b0;
            RAM_wdata     <= '0;
            RAM_be_n      <= 4'b1111;
            RAM_ce_n      <= 1'b1;
            RAM_oe_n      <= 1'b1;
            RAM_we_n      <= 1'b1;
            RAM_data_oe   <= 1'b0;
`ifdef SIMU
            req_Commit <= '0;
`endif
        end
        else begin
            reg_state <= tmp_state;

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
                            RAM_addr  <= IFU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                            RAM_wdata <= '0;
                            RAM_be_n  <= 4'b0000;
                            RAM_wen   <= 1'b0;
                            RAM_valid <= 1'b1;
                            RAM_ce_n  <= 1'b0;
                            RAM_oe_n  <= 1'b0;
                            RAM_we_n  <= 1'b1;
                            RAM_data_oe <= 1'b0;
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
                            RAM_addr  <= ISU_RAM_data.addr_sub[ADDR_SUB_H:ADDR_SUB_L];
                            RAM_wdata <= ISU_RAM_data.data << {ISU_RAM_data.addr_sub[ADDR_L-1:0], 3'b0};
                            RAM_be_n  <= ISU_RAM_data.oplsu[1] ? 4'b0000 :
                                ~(4'b0001 << ISU_RAM_data.addr_sub[ADDR_L-1:0]);
                            RAM_wen   <= ISU_RAM_data.oplsu[2];
                            RAM_valid <= 1'b1;
                            RAM_ce_n  <= 1'b0;
                            RAM_oe_n  <= ISU_RAM_data.oplsu[2] ? 1'b1 : 1'b0;
                            RAM_we_n  <= ISU_RAM_data.oplsu[2] ? 1'b0 : 1'b1;
                            RAM_data_oe <= ISU_RAM_data.oplsu[2];
`ifdef SIMU
                            req_Commit <= ISU_RAM_data.Commit;
`endif
                        end
                    end
                end

                state_work: begin
                    if (req_done && !req_write) begin
                        rsp_rdata <= RAM_rdata;
                        reg_state <= state_send;
                    end
                    else begin
                        cyc <= cyc + 1'b1;
                    end
                end

                state_send: begin
                    // Hold the response until the selected consumer is ready.
                end
            endcase

            if (reg_state == state_work && req_done && !req_fire) begin
                RAM_valid   <= 1'b0;
                RAM_ce_n    <= 1'b1;
                RAM_oe_n    <= 1'b1;
                RAM_we_n    <= 1'b1;
                RAM_data_oe <= 1'b0;
                RAM_wen     <= 1'b0;
            end
        end
    end

endmodule
