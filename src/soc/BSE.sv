`include "CFG.svh"
`include "BUS.svh"

import CFG::*;
import BUS::*;
import ISA::*;

// BaseRAM asynchronous-SRAM controller.  The request and response state
// machines are independent per RAM so BaseRAM and ExtRAM never share slots.
module BSE (
    input logic clk,
    input logic rst,

    inout  wire [31:0] base_ram_data,
    output wire [19:0] base_ram_addr,
    output wire [ 3:0] base_ram_be_n,
    output wire        base_ram_ce_n,
    output wire        base_ram_oe_n,
    output wire        base_ram_we_n,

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

    localparam int RAM_CYC = (CLK_FREQ + RAM_FREQ - 1) / RAM_FREQ;
    localparam int CYC_W = (RAM_CYC <= 1) ? 1 : $clog2(RAM_CYC);
    typedef logic [CYC_W-1:0] cyc_t;

    logic req_state;
    logic tmp_state;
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

    assign base_ram_addr = req_addr;
    assign base_ram_data = req_we_n ? 'z : req_wdata;
    assign base_ram_be_n = req_be_n;
    assign base_ram_ce_n = req_ce_n;
    assign base_ram_oe_n = req_oe_n;
    assign base_ram_we_n = req_we_n;

    logic         req_src;
    OpLsu_t       req_oplsu;
    logic   [1:0] req_shift;
    gpr_t         req_gr;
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
    gpr_t            ing_RAM_gr;

    logic RAM_ing_ready;
    logic ing_RAM_shake;

    logic req_rsp_valid;
    logic rsp_req_ready;
    logic req_rsp_shake;

`ifdef SIMU
    data_t req_tdata;
    data_t req_odata;
`endif

    always_comb begin
        ing_RAM_valid = IFU_RAM_valid || ISU_RAM_valid;
        ing_RAM_oplsu = IFU_RAM_valid ? LsuLdW : ISU_RAM_data.oplsu;
        ing_RAM_addr = IFU_RAM_valid ? IFU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L] :
            ISU_RAM_data.addr[ADDR_SUB_H:ADDR_SUB_L];
        ing_RAM_data = ISU_RAM_data.data;
        ing_RAM_src = !IFU_RAM_valid;
        ing_RAM_shift = IFU_RAM_valid ? 0 : ISU_RAM_data.addr[1:0];
        ing_RAM_gr = ISU_RAM_data.gr;

        req_rsp_valid = req_state && req_cyc >= cyc_t'(RAM_CYC - 1) && !req_oplsu[2];
        req_rsp_shake = req_rsp_valid && rsp_req_ready;
        req_end       = req_state && req_cyc >= cyc_t'(RAM_CYC - 1) && (req_oplsu[2] || req_rsp_shake);

        tmp_state = req_state && !req_end;

        RAM_ing_ready = !rst && !tmp_state;
        ing_RAM_shake = ing_RAM_valid && RAM_ing_ready;

        RAM_IFU_ready = RAM_ing_ready;
        RAM_ISU_ready = RAM_ing_ready && !IFU_RAM_valid;

`ifdef SIMU
        req_tdata = base_ram_data >> {req_shift, 3'b0};
        unique0 case (req_oplsu[1:0])
            2'b00:   req_odata = {{24{req_tdata[7]}}, req_tdata[7:0]};
            2'b10:   req_odata = req_tdata;
            default: req_odata = 'x;
        endcase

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
            req_state <= 1'b0;
            req_cyc   <= '0;
            req_addr  <= '0;
            req_wdata <= '0;
            req_ce_n  <= 1'b1;
            req_oe_n  <= 1'b1;
            req_we_n  <= 1'b1;
            req_be_n  <= 4'b1111;
            req_src   <= 1'b0;
            req_oplsu <= LsuLdW;
            req_shift <= '0;
            req_gr    <= '0;
`ifdef SIMU
            req_Commit <= '0;
`endif
        end
        else begin
            unique case (tmp_state)
                0: begin  // idle
                    if (ing_RAM_shake) begin
                        req_state <= 1;
                        req_cyc   <= '0;
                        req_ce_n  <= 0;
                        req_addr  <= ing_RAM_addr;
                        req_wdata <= ing_RAM_data << {ing_RAM_shift, 3'b0};
                        req_oe_n  <= ing_RAM_oplsu[2];
                        req_we_n  <= !ing_RAM_oplsu[2];
                        req_be_n  <= ing_RAM_oplsu[1] ? 4'b0000 : ~(4'b0001 << ing_RAM_shift);
                        req_src   <= ing_RAM_src;
                        req_oplsu <= ing_RAM_oplsu;
                        req_shift <= ing_RAM_shift;
                        req_gr    <= ing_RAM_gr;
`ifdef SIMU
                        req_Commit <= IFU_RAM_valid ? IFU_RAM_data.Commit : ISU_RAM_data.Commit;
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

    logic         rsp_state;
    logic   [1:0] rsp_shift;
    OpLsu_t       rsp_oplsu;
    data_t        rsp_tdata;
    data_t        rsp_odata;
    gpr_t         rsp_gr;
    logic         rsp_src;
`ifdef SIMU
    Commit_t rsp_Commit;
`endif

    logic RAM_out_valid;
    logic out_RAM_ready;
    logic out_RAM_shake;

`ifdef SIMU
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
        req_gr     = '0;
        req_Commit = '0;

        rsp_state  = 1'b0;
        rsp_shift  = '0;
        rsp_oplsu  = LsuLdW;
        rsp_rdata  = '0;
        rsp_gr     = '0;
        rsp_src    = 1'b0;
        rsp_Commit = '0;
    end
`endif

    always_comb begin
        RAM_out_valid     = !rst && rsp_state;
        RAM_IFU_valid     = RAM_out_valid && !rsp_src;
        RAM_IFU_data.data = rsp_rdata;
`ifdef SIMU
        RAM_IFU_data.Commit = rsp_Commit;
`endif

        RAM_ISU_valid   = RAM_out_valid && rsp_src;
        RAM_ISU_data.gr = rsp_gr;
        rsp_tdata       = rsp_rdata >> {rsp_shift, 3'b0};
        unique0 case (rsp_oplsu[1:0])
            2'b00:   rsp_odata = {{24{rsp_tdata[7]}}, rsp_tdata[7:0]};
            2'b10:   rsp_odata = rsp_tdata;
            default: rsp_odata = 'x;
        endcase
        RAM_ISU_data.data = rsp_odata;
`ifdef SIMU
        RAM_ISU_data.Commit = rsp_Commit;
`endif

        rsp_req_ready = !rsp_state;

        out_RAM_ready = rsp_src ? ISU_RAM_ready : IFU_RAM_ready;
        out_RAM_shake = RAM_out_valid && out_RAM_ready;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            rsp_state <= 0;
            rsp_shift <= '0;
            rsp_oplsu <= LsuLdW;
            rsp_rdata <= '0;
            rsp_gr    <= '0;
            rsp_src   <= 1'b0;
        end
        else if (out_RAM_shake) begin
            rsp_state <= 0;
        end
        else if (req_rsp_shake) begin
            rsp_state <= 1;
            rsp_shift <= req_shift;
            rsp_oplsu <= req_oplsu;
            rsp_rdata <= base_ram_data;
            rsp_gr    <= req_gr;
            rsp_src   <= req_src;
        end
    end

`ifdef SIMU
    always_ff @(posedge clk) begin
        if (rst) begin
            rsp_Commit <= '0;
        end
        else if (req_rsp_shake) begin
            rsp_Commit      <= req_Commit;
            rsp_Commit.data <= req_odata;
        end
    end
`endif

endmodule
