`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// One independent asynchronous-SRAM controller.  BSE and EXT instantiate
// this controller separately, so their state and response slots are distinct.
// Word accesses are expected to be aligned; byte accesses select one lane.
module EXT (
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

    input  logic     ISU_RAM_valid,
    input  ISU_LSU_t ISU_RAM_data,
    output logic     RAM_ISU_ready,
    output logic     RAM_ISU_valid,
    output WBU_t     RAM_ISU_data,
    input  logic     ISU_RAM_ready
);

    typedef enum logic [1:0] {
        state_init = 2'b00,
        state_idle = 2'b01,
        state_work = 2'b10,
        state_send = 2'b11
    } state_t;

    typedef struct packed {
        logic         valid;
        logic [21:20] tag;
        data_t        data;
    } DCU_t;

    (* ram_style = "block" *) DCU_t DCU[0:262141];

    logic [19:2] DCU_addr;
    DCU_t        DCU_rdata_buf;
    DCU_t        DCU_rdata;
    logic        DCU_wen;
    DCU_t        DCU_wdata;

    always_ff @(posedge clk) begin
        DCU_rdata     <= DCU_rdata_buf;
        DCU_rdata_buf <= DCU[DCU_addr];
        if (DCU_wen) DCU[DCU_addr] <= DCU_wdata;
    end

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    state_t    state;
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
    logic  rsp_ready;
    logic  DCU_hit;
    data_t rsp_data;

    always_comb begin
        // IFU wins when both request streams target this RAM.  The losing
        // stream sees ready low and therefore retains its transaction.
        RAM_IFU_ready = !rst && state == state_idle;
        RAM_ISU_ready = !rst && state == state_idle && !IFU_RAM_valid;

        req_fire = (IFU_RAM_valid && RAM_IFU_ready) || (ISU_RAM_valid && RAM_ISU_ready);

        RAM_valid = !rst && state == state_work;
        RAM_addr  = req_addr;
        RAM_wen   = req_write;
        RAM_wdata = req_wdata;
        RAM_be_n  = req_be_n;

        RAM_IFU_valid = !rst && state == state_send && !req_isu;
        RAM_ISU_valid = !rst && state == state_send && req_isu;

        rsp_ready = req_isu ? ISU_RAM_ready : IFU_RAM_ready;

        unique0 case (req_be_n)
            4'b1110: rsp_data = req_sign ? {{24{rsp_rdata[7]}}, rsp_rdata[7:0]} : {24'b0, rsp_rdata[7:0]};
            4'b1101: rsp_data = req_sign ? {{24{rsp_rdata[15]}}, rsp_rdata[15:8]} : {24'b0, rsp_rdata[15:8]};
            4'b1011: rsp_data = req_sign ? {{24{rsp_rdata[23]}}, rsp_rdata[23:16]} : {24'b0, rsp_rdata[23:16]};
            4'b0111: rsp_data = req_sign ? {{24{rsp_rdata[31]}}, rsp_rdata[31:24]} : {24'b0, rsp_rdata[31:24]};
            default: rsp_data = rsp_rdata;
        endcase

        RAM_IFU_data      = '0;
        RAM_IFU_data.data = rsp_rdata;

        RAM_ISU_data      = '0;
        RAM_ISU_data.data = rsp_data;
        RAM_ISU_data.gr   = req_gr;
`ifdef SIMU
        RAM_IFU_data.Commit      = req_Commit;
        RAM_IFU_data.Commit.data = rsp_rdata;
        RAM_ISU_data.Commit      = req_Commit;
        RAM_ISU_data.Commit.data = rsp_data;
`endif
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state     <= state_init;
            cyc       <= '0;
            req_addr  <= '0;
            req_wdata <= '0;
            req_be_n  <= 4'b1111;
            rsp_rdata <= '0;
            req_write <= 1'b0;
            req_isu   <= 1'b0;
            req_sign  <= 1'b0;
            req_gr    <= '0;

            DCU_addr  <= '0;
            DCU_wen   <= '1;
            DCU_wdata <= '0;
            DCU_hit   <= '0;
`ifdef SIMU
            req_Commit <= '0;
`endif
        end
        else begin
            unique case (state)
                state_init: begin
                    DCU_addr <= DCU_addr + 1'b1;
                    if (&DCU_addr) begin
                        DCU_wen <= '0;
                        state   <= state_idle;
                    end
                end
                state_idle: begin
                    if (req_fire) begin
                        state <= state_work;
                        cyc   <= '0;

                        if (IFU_RAM_valid) begin
                            req_addr  <= IFU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                            req_wdata <= '0;
                            req_be_n  <= 4'b0000;
                            req_write <= 1'b0;
                            req_isu   <= 1'b0;
                            req_sign  <= 1'b0;
                            req_gr    <= '0;
`ifdef SIMU
                            req_Commit <= IFU_RAM_data.Commit;
`endif
                            DCU_addr        <= IFU_RAM_data.addr[19:2];
                            DCU_wdata.valid <= 1;
                            DCU_wdata.tag   <= IFU_RAM_data.addr[21:20];
                        end
                        else begin
                            req_addr <= ISU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
                            req_write <= ISU_RAM_data.oplsu inside {LsuStB, LsuStW};
                            req_isu <= 1'b1;
                            req_sign <= ISU_RAM_data.oplsu == LsuLdB;
                            req_gr <= ISU_RAM_data.gr;
                            req_wdata <= ISU_RAM_data.data << {ISU_RAM_data.addr[ADDR_L-1:0], 3'b0};
                            req_be_n <= ISU_RAM_data.oplsu inside {LsuLdW, LsuStW} ? 4'b0000 :
                                ~(4'b0001 << ISU_RAM_data.addr[ADDR_L-1:0]);
`ifdef SIMU
                            req_Commit <= ISU_RAM_data.Commit;
`endif
                            DCU_addr        <= ISU_RAM_data.addr[19:2];
                            DCU_wdata.valid <= ISU_RAM_data.oplsu inside {LsuLdW, LsuStW};
                            DCU_wdata.tag   <= ISU_RAM_data.addr[21:20];
                            DCU_wdata.data  <= ISU_RAM_data.data;
                            DCU_wen         <= ISU_RAM_data.oplsu inside {LsuStB, LsuStW};
                            DCU_hit         <= '0;
                        end
                    end
                end

                state_work: begin
                    if (cyc == cyc_t'(RAM_CYC - 1)) begin
                        if (req_write) begin
                            state   <= state_idle;
                            DCU_wen <= 0;
                        end
                        else begin
                            rsp_rdata      <= RAM_rdata;
                            state          <= state_send;
                            DCU_wdata.data <= RAM_rdata;
                            if (!DCU_hit && ~|req_be_n) begin
                                DCU_wen <= 1;
                            end
                        end
                    end
                    else begin
                        if (cyc == 2) begin  // DCU_rdata is valid
                            if (!req_write && DCU_rdata.valid && DCU_rdata.tag == req_addr[21:18]) begin
                                DCU_hit   <= '1;
                                rsp_rdata <= DCU_rdata.data;
                                state     <= state_send;
                            end
                        end
                        cyc     <= cyc + 1'b1;
                        DCU_wen <= 0;
                    end
                end

                state_send: begin
                    DCU_wen <= 0;
                    if (rsp_ready) begin
                        state <= state_idle;
                    end
                end
            endcase
        end
    end

endmodule
