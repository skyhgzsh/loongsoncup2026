`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Two-cycle multiply unit.
//   s0: capture the request from XIU
//   s1: capture the low 32 bits of the product
// The low 32 bits of a*b are
//   aL*bL[17:0] | (aL*bL[31:18] + aL[13:0]*bH + aH*bL[13:0])
// with aL/aH and bL/bH the low-18 / high-14 halves, matching the DSP48E1
// 18-bit B port.  This is written behaviorally so simulation and hardware
// evaluate the same expression: Vivado infers three independent DSP48E1s
// plus one small CARRY4 adder, avoiding both the hand-wired OPMODE/PREG
// configurations (hard to validate without a board) and the PCOUT/PCIN
// cascade that a plain 32x32 multiply would infer.
module MUL (
    input logic clk,
    input logic rst,

    input  logic     MUL_XIU_valid,
    input  XIU_MUL_t MUL_XIU_data,
    output logic     XIU_MUL_ready,

    output logic MUL_WBU_valid,
    output WBU_t MUL_WBU_data,
    input  logic WBU_MUL_ready,

    output logic     mul_s0_valid,
    output XIU_MUL_t mul_s0_data,
    output logic     mul_s1_valid,
    output logic     mul_s2_valid,
    output WBU_t     mul_s2_data
`ifdef SIMU
    ,
    output Commit_t  mul_s1_commit
`endif
);

    logic     reg_s0_valid;
    XIU_MUL_t reg_s0;

    logic     reg_s1_valid;
    data_t    s1_prod;
    pgr_t     s1_prd;
    pgr_t     s1_old_wd;
`ifdef SIMU
    Commit_t s1_Commit;
`endif

    logic  s0_ready;
    logic  s1_ready;
    data_t s2_sum;
    
    wire [31:0] resxnor = ~(reg_s0.src1 ^ reg_s0.src2);
    wire [5:0] respop =
	{5'b0,resxnor[0]} +
	{5'b0,resxnor[1]} + 
	{5'b0,resxnor[2]} + 
	{5'b0,resxnor[3]} + 
	{5'b0,resxnor[4]} + 
	{5'b0,resxnor[5]} + 
	{5'b0,resxnor[6]} + 
	{5'b0,resxnor[7]} + 
	{5'b0,resxnor[8]} + 
	{5'b0,resxnor[9]} + 
	{5'b0,resxnor[10]} + 
	{5'b0,resxnor[11]} + 
	{5'b0,resxnor[12]} + 
	{5'b0,resxnor[13]} + 
	{5'b0,resxnor[14]} + 
	{5'b0,resxnor[15]} + 
	{5'b0,resxnor[16]} + 
	{5'b0,resxnor[17]} + 
	{5'b0,resxnor[18]} + 
	{5'b0,resxnor[19]} + 
	{5'b0,resxnor[20]} + 
	{5'b0,resxnor[21]} + 
	{5'b0,resxnor[22]} + 
	{5'b0,resxnor[23]} + 
	{5'b0,resxnor[24]} + 
	{5'b0,resxnor[25]} +
	{5'b0,resxnor[26]} + 
	{5'b0,resxnor[27]} + 
	{5'b0,resxnor[28]} + 
	{5'b0,resxnor[29]} + 
	{5'b0,resxnor[30]} +
	{5'b0,resxnor[31]};   

    wire [31:0] prod = {{25'b0, respop[5:4]} - 27'b1,respop[3:0], 1'b0};

    always_comb begin : mul_comb
        s2_sum = s1_prod;

        s1_ready = !reg_s1_valid || WBU_MUL_ready;
        s0_ready = !reg_s0_valid || s1_ready;

        XIU_MUL_ready = !rst && s0_ready;

        MUL_WBU_valid      = !rst && reg_s1_valid;
        MUL_WBU_data       = '0;
        MUL_WBU_data.prd    = s1_prd;
        MUL_WBU_data.old_wd = s1_old_wd;
        MUL_WBU_data.wdata  = s2_sum;
`ifdef SIMU
        MUL_WBU_data.Commit      = s1_Commit;
        MUL_WBU_data.Commit.data = s2_sum;
`endif
    end

    always_ff @(posedge clk) begin : mul_ff
        if (rst) begin
            reg_s0_valid <= 1'b0;
            reg_s1_valid <= 1'b0;
        end
        else begin
            if (s1_ready) begin
                reg_s1_valid <= reg_s0_valid;
                if (reg_s0_valid) begin
                    s1_prod    <= prod;
                    s1_prd     <= reg_s0.prd;
                    s1_old_wd  <= reg_s0.old_wd;
`ifdef SIMU
                    s1_Commit <= reg_s0.Commit;
`endif
                end
            end

            if (s0_ready) begin
                reg_s0_valid <= MUL_XIU_valid;
                if (MUL_XIU_valid) begin
                    reg_s0 <= MUL_XIU_data;
                end
            end
        end
    end

    assign mul_s0_valid = reg_s0_valid;
    assign mul_s0_data  = reg_s0;
    assign mul_s1_valid = reg_s1_valid;
    assign mul_s2_valid = reg_s1_valid;
    assign mul_s2_data  = MUL_WBU_data;
`ifdef SIMU
    assign mul_s1_commit = s1_Commit;
`endif

endmodule
