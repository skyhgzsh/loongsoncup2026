`include "CFG.svh"
`include "ISA.svh"
`include "BUS.svh"

import CFG::*;
import ISA::*;
import BUS::*;

// Two-cycle multiply unit.
//   s0: capture the request from XIU
//   s1: three unregistered DSP multiplies + one small adder, all captured
//       at the end of the same cycle; the WBU output is a pure splice of
//       the s1 registers.
// The low 32 bits of the product are:
//   aL*bL + (aL[13:0]*bH + aH*bL[13:0]) << 18
// with aH*bH << 36 dropped.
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

    logic         reg_s1_valid;
    logic [ 17:0] s1_pp0_low;
    logic [ 31:18] s1_pp12;
    pgr_t         s1_prd;
    pgr_t         s1_old_wd;
`ifdef SIMU
    Commit_t s1_Commit;
`endif

    logic        s0_ready;
    logic        s1_ready;
    logic [31:0] s2_sum;

    logic [35:0] pp0_c;
    logic [27:0] pp1_c;
    logic [27:0] pp2_c;

`ifdef SIMU
    assign pp0_c = reg_s0.src1[17:0] * reg_s0.src2[17:0];
    assign pp1_c = reg_s0.src1[13:0] * reg_s0.src2[31:18];
    assign pp2_c = reg_s0.src1[31:18] * reg_s0.src2[13:0];
`else
    wire [47:0] pp0_p;
    wire [47:0] pp1_p;
    wire [47:0] pp2_p;

    // DSP48E1 multiplies two two's-complement operands.  The low 18 bits of
    // bL can therefore not be placed in B directly: when src2[17] is 1 the
    // value would be read as negative.  Multiply by the low 17 bits instead
    // and add the src1<<17 correction back through the C input.
    wire [47:0] pp0_cin = reg_s0.src2[17] ?
        {13'b0, reg_s0.src1[17:0], 17'b0} : 48'b0;

    DSP48E1 #(
        .ACASCREG   (0),
        .AREG       (0),
        .BCASCREG   (0),
        .BREG       (0),
        .CREG       (0),
        .PREG       (0),
        .A_INPUT    ("DIRECT"),
        .B_INPUT    ("DIRECT"),
        .USE_DPORT  ("FALSE"),
        .USE_MULT   ("MULTIPLY")
    ) u_pp0 (
        .CLK         (clk),
        .RSTA        (rst),
        .RSTB        (rst),
        .RSTC        (rst),
        .RSTD        (rst),
        .RSTM        (rst),
        .RSTP        (rst),
        .RSTCTRL     (rst),
        .RSTALUMODE  (rst),
        .RSTALLCARRYIN (rst),
        .RSTINMODE   (rst),
        .CEA1        (1'b1),
        .CEA2        (1'b1),
        .CEB1        (1'b1),
        .CEB2        (1'b1),
        .CEC         (1'b1),
        .CECARRYIN   (1'b0),
        .CEAD        (1'b1),
        .CEALUMODE   (1'b1),
        .CECTRL      (1'b1),
        .CED         (1'b0),
        .CEINMODE    (1'b1),
        .CEM         (1'b1),
        .CEP         (1'b1),
        .A           ({12'b0, reg_s0.src1[17:0]}),
        .B           ({1'b0, reg_s0.src2[16:0]}),
        .C           (pp0_cin),
        .D           (25'b0),
        .INMODE      (5'b0),
        .ALUMODE     (4'b0000),
        .OPMODE      (7'b0001101),
        .CARRYIN     (1'b0),
        .CARRYINSEL  (3'b000),
        .P           (pp0_p)
    );

    DSP48E1 #(
        .ACASCREG   (0),
        .AREG       (0),
        .BCASCREG   (0),
        .BREG       (0),
        .PREG       (0),
        .A_INPUT    ("DIRECT"),
        .B_INPUT    ("DIRECT"),
        .USE_DPORT  ("FALSE"),
        .USE_MULT   ("MULTIPLY")
    ) u_pp1 (
        .CLK         (clk),
        .RSTA        (rst),
        .RSTB        (rst),
        .RSTC        (rst),
        .RSTD        (rst),
        .RSTM        (rst),
        .RSTP        (rst),
        .RSTCTRL     (rst),
        .RSTALUMODE  (rst),
        .RSTALLCARRYIN (rst),
        .RSTINMODE   (rst),
        .CEA1        (1'b1),
        .CEA2        (1'b1),
        .CEB1        (1'b1),
        .CEB2        (1'b1),
        .CEC         (1'b1),
        .CECARRYIN   (1'b0),
        .CEAD        (1'b1),
        .CEALUMODE   (1'b1),
        .CECTRL      (1'b1),
        .CED         (1'b0),
        .CEINMODE    (1'b1),
        .CEM         (1'b1),
        .CEP         (1'b1),
        .A           ({16'b0, reg_s0.src1[13:0]}),
        .B           ({4'b0, reg_s0.src2[31:18]}),
        .C           (48'b0),
        .D           (25'b0),
        .INMODE      (5'b0),
        .ALUMODE     (4'b0000),
        .OPMODE      (7'b0000101),
        .CARRYIN     (1'b0),
        .CARRYINSEL  (3'b000),
        .P           (pp1_p)
    );

    DSP48E1 #(
        .ACASCREG   (0),
        .AREG       (0),
        .BCASCREG   (0),
        .BREG       (0),
        .PREG       (0),
        .A_INPUT    ("DIRECT"),
        .B_INPUT    ("DIRECT"),
        .USE_DPORT  ("FALSE"),
        .USE_MULT   ("MULTIPLY")
    ) u_pp2 (
        .CLK         (clk),
        .RSTA        (rst),
        .RSTB        (rst),
        .RSTC        (rst),
        .RSTD        (rst),
        .RSTM        (rst),
        .RSTP        (rst),
        .RSTCTRL     (rst),
        .RSTALUMODE  (rst),
        .RSTALLCARRYIN (rst),
        .RSTINMODE   (rst),
        .CEA1        (1'b1),
        .CEA2        (1'b1),
        .CEB1        (1'b1),
        .CEB2        (1'b1),
        .CEC         (1'b1),
        .CECARRYIN   (1'b0),
        .CEAD        (1'b1),
        .CEALUMODE   (1'b1),
        .CECTRL      (1'b1),
        .CED         (1'b0),
        .CEINMODE    (1'b1),
        .CEM         (1'b1),
        .CEP         (1'b1),
        .A           ({16'b0, reg_s0.src1[31:18]}),
        .B           ({4'b0, reg_s0.src2[13:0]}),
        .C           (48'b0),
        .D           (25'b0),
        .INMODE      (5'b0),
        .ALUMODE     (4'b0000),
        .OPMODE      (7'b0000101),
        .CARRYIN     (1'b0),
        .CARRYINSEL  (3'b000),
        .P           (pp2_p)
    );

`endif

    always_comb begin : mul_comb
        s2_sum = {s1_pp12, s1_pp0_low};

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
`ifdef SIMU
                    s1_pp0_low <= pp0_c[17:0];
                    s1_pp12    <= 14'(pp0_c[31:18] + pp1_c[13:0] + pp2_c[13:0]);
`else
                    s1_pp0_low <= pp0_p[17:0];
                    s1_pp12    <= 14'(pp0_p[31:18] + pp1_p[13:0] + pp2_p[13:0]);
`endif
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
