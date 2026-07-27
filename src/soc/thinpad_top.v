// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2024 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2024.1 (lin64) Build 5076996 Wed May 22 18:36:09 MDT 2024
// Date        : Mon Jul 27 17:11:34 2026
// Host        : node029.bosccluster.com running 64-bit Ubuntu 24.04.3 LTS
// Command     : write_verilog -force
//               /nfs/home/hugezhi/personal/preT2026144300010292/fpga/thinpad_top_144.444444MHz_20260727_163737/net/thinpad_top.v
// Design      : thinpad_top
// Purpose     : This is a Verilog netlist of the current design or from a specific cell of the design. The output is an
//               IEEE 1364-2001 compliant Verilog HDL file that contains netlist information obtained from the input
//               design files.
// Device      : xc7a200tfbg676-2
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps


`ifdef SIMULATION

module thinpad_top  (
);

endmodule

`else 

(* CORE_GENERATION_INFO = "clk_boost,clk_wiz_v6_0_14_0_0,{component_name=clk_boost,use_phase_alignment=true,use_min_o_jitter=false,use_max_i_jitter=false,use_dyn_phase_shift=false,use_inclk_switchover=false,use_dyn_reconfig=false,enable_axi=0,feedback_source=FDBK_AUTO,PRIMITIVE=MMCM,num_out_clk=1,clkin1_period=20.000,clkin2_period=10.0,use_power_down=false,use_reset=true,use_locked=true,use_inclk_stopped=false,feedback_type=SINGLE,CLOCK_MGR_TYPE=NA,manual_override=false}" *) 
module clk_boost
   (clk_out1,
    reset,
    locked,
    clk_in1);
  output clk_out1;
  input reset;
  output locked;
  input clk_in1;

  wire clk_in1;
  wire clk_out1;
  wire locked;
  wire reset;

  clk_boost_clk_wiz inst
       (.clk_in1(clk_in1),
        .clk_out1(clk_out1),
        .locked(locked),
        .reset(reset));
endmodule

module clk_boost_clk_wiz
   (clk_out1,
    reset,
    locked,
    clk_in1);
  output clk_out1;
  input reset;
  output locked;
  input clk_in1;

  wire \<const0> ;
  wire \<const1> ;
  wire clk_in1;
  wire clk_in1_clk_boost;
  wire clk_out1;
  wire clk_out1_clk_boost;
  wire clkfbout_buf_clk_boost;
  wire clkfbout_clk_boost;
  wire locked;
  wire reset;

  GND GND
       (.G(\<const0> ));
  VCC VCC
       (.P(\<const1> ));
  (* BOX_TYPE = "PRIMITIVE" *) 
  BUFG clkf_buf
       (.I(clkfbout_clk_boost),
        .O(clkfbout_buf_clk_boost));
  (* BOX_TYPE = "PRIMITIVE" *) 
  (* CAPACITANCE = "DONT_CARE" *) 
  (* IBUF_DELAY_VALUE = "0" *) 
  (* IFD_DELAY_VALUE = "AUTO" *) 
  IBUF #(
    .IOSTANDARD("DEFAULT")) 
    clkin1_ibufg
       (.I(clk_in1),
        .O(clk_in1_clk_boost));
  (* BOX_TYPE = "PRIMITIVE" *) 
  (* PHYS_OPT_MODIFIED = "CLOCK_OPT" *) 
  BUFG clkout1_buf
       (.I(clk_out1_clk_boost),
        .O(clk_out1));
  (* BOX_TYPE = "PRIMITIVE" *) 
  MMCME2_ADV #(
    .BANDWIDTH("OPTIMIZED"),
    .CLKFBOUT_MULT_F(19.500000),
    .CLKFBOUT_PHASE(0.000000),
    .CLKFBOUT_USE_FINE_PS("FALSE"),
    .CLKIN1_PERIOD(20.000000),
    .CLKIN2_PERIOD(0.000000),
    .CLKOUT0_DIVIDE_F(6.750000),
    .CLKOUT0_DUTY_CYCLE(0.500000),
    .CLKOUT0_PHASE(0.000000),
    .CLKOUT0_USE_FINE_PS("FALSE"),
    .CLKOUT1_DIVIDE(1),
    .CLKOUT1_DUTY_CYCLE(0.500000),
    .CLKOUT1_PHASE(0.000000),
    .CLKOUT1_USE_FINE_PS("FALSE"),
    .CLKOUT2_DIVIDE(1),
    .CLKOUT2_DUTY_CYCLE(0.500000),
    .CLKOUT2_PHASE(0.000000),
    .CLKOUT2_USE_FINE_PS("FALSE"),
    .CLKOUT3_DIVIDE(1),
    .CLKOUT3_DUTY_CYCLE(0.500000),
    .CLKOUT3_PHASE(0.000000),
    .CLKOUT3_USE_FINE_PS("FALSE"),
    .CLKOUT4_CASCADE("FALSE"),
    .CLKOUT4_DIVIDE(1),
    .CLKOUT4_DUTY_CYCLE(0.500000),
    .CLKOUT4_PHASE(0.000000),
    .CLKOUT4_USE_FINE_PS("FALSE"),
    .CLKOUT5_DIVIDE(1),
    .CLKOUT5_DUTY_CYCLE(0.500000),
    .CLKOUT5_PHASE(0.000000),
    .CLKOUT5_USE_FINE_PS("FALSE"),
    .CLKOUT6_DIVIDE(1),
    .CLKOUT6_DUTY_CYCLE(0.500000),
    .CLKOUT6_PHASE(0.000000),
    .CLKOUT6_USE_FINE_PS("FALSE"),
    .COMPENSATION("ZHOLD"),
    .DIVCLK_DIVIDE(1),
    .IS_CLKINSEL_INVERTED(1'b0),
    .IS_PSEN_INVERTED(1'b0),
    .IS_PSINCDEC_INVERTED(1'b0),
    .IS_PWRDWN_INVERTED(1'b0),
    .IS_RST_INVERTED(1'b0),
    .REF_JITTER1(0.010000),
    .REF_JITTER2(0.010000),
    .SS_EN("FALSE"),
    .SS_MODE("CENTER_HIGH"),
    .SS_MOD_PERIOD(10000),
    .STARTUP_WAIT("FALSE")) 
    mmcm_adv_inst
       (.CLKFBIN(clkfbout_buf_clk_boost),
        .CLKFBOUT(clkfbout_clk_boost),
        .CLKIN1(clk_in1_clk_boost),
        .CLKIN2(\<const0> ),
        .CLKINSEL(\<const1> ),
        .CLKOUT0(clk_out1_clk_boost),
        .DADDR({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .DCLK(\<const0> ),
        .DEN(\<const0> ),
        .DI({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .DWE(\<const0> ),
        .LOCKED(locked),
        .PSCLK(\<const0> ),
        .PSEN(\<const0> ),
        .PSINCDEC(\<const0> ),
        .PWRDWN(\<const0> ),
        .RST(reset));
endmodule

(* ECO_CHECKSUM = "8d9c4076" *) 
(* STRUCTURAL_NETLIST = "yes" *)
(* \DesignAttr:ENABLE_NOC_NETLIST_VIEW  *) 
(* \DesignAttr:ENABLE_AIE_NETLIST_VIEW  *) 
module thinpad_top
   (clk_50M,
    reset_btn,
    base_ram_data,
    base_ram_addr,
    base_ram_be_n,
    base_ram_ce_n,
    base_ram_oe_n,
    base_ram_we_n,
    ext_ram_data,
    ext_ram_addr,
    ext_ram_be_n,
    ext_ram_ce_n,
    ext_ram_oe_n,
    ext_ram_we_n,
    txd,
    rxd);
  input clk_50M;
  input reset_btn;
  inout [31:0]base_ram_data;
  output [19:0]base_ram_addr;
  output [3:0]base_ram_be_n;
  output base_ram_ce_n;
  output base_ram_oe_n;
  output base_ram_we_n;
  inout [31:0]ext_ram_data;
  output [19:0]ext_ram_addr;
  output [3:0]ext_ram_be_n;
  output ext_ram_ce_n;
  output ext_ram_oe_n;
  output ext_ram_we_n;
  output txd;
  input rxd;

  wire \<const0> ;
  wire \<const1> ;
  wire \Acc[10]_i_1_n_0 ;
  wire \Acc[11]_i_1_n_0 ;
  wire \Acc[3]_i_1_n_0 ;
  wire \Acc[4]_i_1_n_0 ;
  wire \Acc[8]_i_1_n_0 ;
  wire [31:0]\CPU/alu_isu_data[data] ;
  wire [4:0]\CPU/alu_isu_data[rd] ;
  wire \CPU/alu_isu_valid ;
  wire [30:0]\CPU/bse_ifu_rsp_data[rdata] ;
  wire [31:0]\CPU/bse_isu_data[data] ;
  wire [4:0]\CPU/bse_isu_data[rd] ;
  wire [4:0]\CPU/bse_isu_mem_data[extra] ;
  wire [31:31]\CPU/bse_isu_mem_data[rdata] ;
  wire \CPU/bse_isu_mem_valid ;
  wire \CPU/bse_isu_valid ;
  wire [30:0]\CPU/ext_ifu_rsp_data[rdata] ;
  wire [31:0]\CPU/ext_isu_data[data] ;
  wire [4:0]\CPU/ext_isu_data[rd] ;
  wire [4:0]\CPU/ext_isu_mem_data[extra] ;
  wire \CPU/ext_isu_valid ;
  wire [21:2]\CPU/ifu_bse_req_data[addr] ;
  wire [22:2]\CPU/ifu_isu_core_data[PC] ;
  wire [28:0]\CPU/ifu_isu_core_data[inst] ;
  wire \CPU/ifu_isu_core_valid ;
  wire [22:2]\CPU/ifu_isu_data[PC] ;
  wire [28:0]\CPU/ifu_isu_data[inst] ;
  wire \CPU/ifu_isu_data[inst][10]_repN ;
  wire \CPU/ifu_isu_data[inst][11]_repN ;
  wire \CPU/ifu_isu_data[inst][12]_repN ;
  wire \CPU/ifu_isu_data[inst][12]_repN_1 ;
  wire \CPU/ifu_isu_data[inst][13]_repN ;
  wire \CPU/ifu_isu_data[inst][13]_repN_1 ;
  wire \CPU/ifu_isu_data[inst][25]_repN ;
  wire \CPU/ifu_isu_data[inst][5]_repN ;
  wire \CPU/ifu_isu_data[inst][5]_repN_1 ;
  wire \CPU/ifu_isu_data[inst][9]_repN ;
  wire [31:0]\CPU/isu_alu_data[data] ;
  wire \CPU/isu_alu_data[data][0]_repN ;
  wire \CPU/isu_alu_data[data][28]_repN ;
  wire \CPU/isu_alu_data[data][29]_repN ;
  wire \CPU/isu_alu_data[data][4]_repN ;
  wire [21:2]\CPU/isu_bse_req_data[addr] ;
  wire [4:0]\CPU/isu_bse_req_data[extra] ;
  wire \CPU/isu_bse_req_data[extra][0]_repN ;
  wire [3:0]\CPU/isu_bse_req_data[strb] ;
  wire [31:16]\CPU/isu_bse_req_data[wdata] ;
  wire \CPU/isu_bse_req_data[wen] ;
  wire \CPU/isu_bse_req_valid ;
  wire \CPU/isu_ext_req_valid ;
  wire \CPU/isu_ifu_ready ;
  wire \CPU/isu_ifu_ready_repN ;
  wire [31:0]\CPU/isu_mul_data[src1] ;
  wire [31:0]\CPU/isu_mul_data[src2] ;
  wire \CPU/isu_mul_valid ;
  wire [22:2]\CPU/isu_redirect_data[real_PC] ;
  wire \CPU/isu_redirect_valid ;
  wire \CPU/isu_urt_ready ;
  wire [31:0]\CPU/mul_isu_data[data] ;
  wire [4:0]\CPU/mul_isu_data[rd] ;
  wire [31:0]\CPU/mul_isu_raw_data[data] ;
  wire [4:0]\CPU/mul_isu_raw_data[rd] ;
  wire \CPU/mul_isu_valid ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][10] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][11] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][12] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][13] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][14] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][15] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][16] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][17] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][18] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][19] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][20] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][21] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][22] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][2] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][3] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][4] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][5] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][6] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][7] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][8] ;
  wire \CPU/redirect_data_q_reg[real_PC_n_0_][9] ;
  wire \CPU/redirect_valid_q ;
  wire [21:2]\CPU/u_bse_ram/REQ_RAM_data[addr] ;
  wire \CPU/u_bse_ram/RSP_RAM_ready ;
  wire \CPU/u_bse_ram/nxt_valid ;
  wire \CPU/u_bse_ram/req_cntr_reg_n_0_[0] ;
  wire \CPU/u_bse_ram/req_src ;
  wire \CPU/u_bse_ram/req_valid6 ;
  wire \CPU/u_bse_ram/tmp_valid ;
  wire [21:2]\CPU/u_ext_ram/REQ_RAM_data[addr] ;
  wire \CPU/u_ext_ram/RSP_RAM_ready ;
  wire \CPU/u_ext_ram/nxt_valid ;
  wire \CPU/u_ext_ram/req_cntr_reg_n_0_[0] ;
  wire \CPU/u_ext_ram/req_src ;
  wire \CPU/u_ext_ram/req_valid6 ;
  wire \CPU/u_ext_ram/tmp_valid ;
  wire \CPU/u_ifu/IFU_tip ;
  wire [1:0]\CPU/u_ifu/IFU_valid6 ;
  wire [1:0]\CPU/u_ifu/IFU_valid__0 ;
  wire [28:0]\CPU/u_ifu/inst_cmp ;
  wire [22:2]\CPU/u_ifu/nxt_IFU_PC[real_PC] ;
  wire [14:0]\CPU/u_ifu/p_0_in ;
  wire [15:0]\CPU/u_ifu/p_0_in0_out ;
  wire \CPU/u_ifu/p_0_in4_in ;
  wire [4:0]\CPU/u_ifu/p_0_in__0 ;
  wire [4:0]\CPU/u_ifu/p_0_in__1 ;
  wire [20:0]\CPU/u_ifu/reg_IFU_PC_reg[real_PC] ;
  wire \CPU/u_ifu/reg_req_end_reg_n_0 ;
  wire [6:2]\CPU/u_ifu/reg_rsp_off_reg ;
  wire \CPU/u_ifu/reg_state_reg_n_0 ;
  wire [31:0]\CPU/u_isu/Rsrc1_h1 ;
  wire [30:0]\CPU/u_isu/Src1 ;
  wire [31:0]\CPU/u_isu/WBU_data ;
  wire [4:0]\CPU/u_isu/WBU_rd ;
  wire [4:1]\CPU/u_isu/imm ;
  wire \CPU/u_isu/p_0_in2_in ;
  wire \CPU/u_isu/p_0_in3_out ;
  wire [15:0]\CPU/u_isu/p_4_in ;
  wire [31:0]\CPU/u_isu/redirect_flush4 ;
  wire [31:1]\CPU/u_isu/reg_GPR_valid ;
  wire [31:0]\CPU/u_isu/res04_in ;
  wire [31:0]\CPU/u_isu/res05_in ;
  wire \CPU/u_isu/waddr_l_carry ;
  wire [13:0]\CPU/u_mul/C ;
  wire \CPU/u_mul/reg_s0_valid ;
  wire \CPU/u_mul/reg_s1_valid ;
  wire \CPU/u_mul/reg_s2_valid ;
  wire [4:0]\CPU/u_mul/s0_rd ;
  wire \CPU/u_mul/s0_ready ;
  wire \CPU/u_mul/s1_albh_reg_n_106 ;
  wire \CPU/u_mul/s1_albh_reg_n_107 ;
  wire \CPU/u_mul/s1_albh_reg_n_108 ;
  wire \CPU/u_mul/s1_albh_reg_n_109 ;
  wire \CPU/u_mul/s1_albh_reg_n_110 ;
  wire \CPU/u_mul/s1_albh_reg_n_111 ;
  wire \CPU/u_mul/s1_albh_reg_n_112 ;
  wire \CPU/u_mul/s1_albh_reg_n_113 ;
  wire \CPU/u_mul/s1_albh_reg_n_114 ;
  wire \CPU/u_mul/s1_albh_reg_n_115 ;
  wire \CPU/u_mul/s1_albh_reg_n_116 ;
  wire \CPU/u_mul/s1_albh_reg_n_117 ;
  wire \CPU/u_mul/s1_albh_reg_n_118 ;
  wire \CPU/u_mul/s1_albh_reg_n_119 ;
  wire \CPU/u_mul/s1_albh_reg_n_120 ;
  wire \CPU/u_mul/s1_albh_reg_n_121 ;
  wire \CPU/u_mul/s1_albh_reg_n_122 ;
  wire \CPU/u_mul/s1_albh_reg_n_123 ;
  wire \CPU/u_mul/s1_albh_reg_n_124 ;
  wire \CPU/u_mul/s1_albh_reg_n_125 ;
  wire \CPU/u_mul/s1_albh_reg_n_126 ;
  wire \CPU/u_mul/s1_albh_reg_n_127 ;
  wire \CPU/u_mul/s1_albh_reg_n_128 ;
  wire \CPU/u_mul/s1_albh_reg_n_129 ;
  wire \CPU/u_mul/s1_albh_reg_n_130 ;
  wire \CPU/u_mul/s1_albh_reg_n_131 ;
  wire \CPU/u_mul/s1_albh_reg_n_132 ;
  wire \CPU/u_mul/s1_albh_reg_n_133 ;
  wire \CPU/u_mul/s1_albh_reg_n_134 ;
  wire \CPU/u_mul/s1_albh_reg_n_135 ;
  wire \CPU/u_mul/s1_albh_reg_n_136 ;
  wire \CPU/u_mul/s1_albh_reg_n_137 ;
  wire \CPU/u_mul/s1_albh_reg_n_138 ;
  wire \CPU/u_mul/s1_albh_reg_n_139 ;
  wire \CPU/u_mul/s1_albh_reg_n_140 ;
  wire \CPU/u_mul/s1_albh_reg_n_141 ;
  wire \CPU/u_mul/s1_albh_reg_n_142 ;
  wire \CPU/u_mul/s1_albh_reg_n_143 ;
  wire \CPU/u_mul/s1_albh_reg_n_144 ;
  wire \CPU/u_mul/s1_albh_reg_n_145 ;
  wire \CPU/u_mul/s1_albh_reg_n_146 ;
  wire \CPU/u_mul/s1_albh_reg_n_147 ;
  wire \CPU/u_mul/s1_albh_reg_n_148 ;
  wire \CPU/u_mul/s1_albh_reg_n_149 ;
  wire \CPU/u_mul/s1_albh_reg_n_150 ;
  wire \CPU/u_mul/s1_albh_reg_n_151 ;
  wire \CPU/u_mul/s1_albh_reg_n_152 ;
  wire \CPU/u_mul/s1_albh_reg_n_153 ;
  wire \CPU/u_mul/s1_albl_reg_n_100 ;
  wire \CPU/u_mul/s1_albl_reg_n_101 ;
  wire \CPU/u_mul/s1_albl_reg_n_102 ;
  wire \CPU/u_mul/s1_albl_reg_n_103 ;
  wire \CPU/u_mul/s1_albl_reg_n_104 ;
  wire \CPU/u_mul/s1_albl_reg_n_105 ;
  wire \CPU/u_mul/s1_albl_reg_n_88 ;
  wire \CPU/u_mul/s1_albl_reg_n_89 ;
  wire \CPU/u_mul/s1_albl_reg_n_90 ;
  wire \CPU/u_mul/s1_albl_reg_n_91 ;
  wire \CPU/u_mul/s1_albl_reg_n_92 ;
  wire \CPU/u_mul/s1_albl_reg_n_93 ;
  wire \CPU/u_mul/s1_albl_reg_n_94 ;
  wire \CPU/u_mul/s1_albl_reg_n_95 ;
  wire \CPU/u_mul/s1_albl_reg_n_96 ;
  wire \CPU/u_mul/s1_albl_reg_n_97 ;
  wire \CPU/u_mul/s1_albl_reg_n_98 ;
  wire \CPU/u_mul/s1_albl_reg_n_99 ;
  wire [4:0]\CPU/u_mul/s1_rd ;
  wire [13:0]\CPU/u_mul/s2_data0__0 ;
  wire \CPU/u_mul/s2_data0_n_100 ;
  wire \CPU/u_mul/s2_data0_n_101 ;
  wire \CPU/u_mul/s2_data0_n_102 ;
  wire \CPU/u_mul/s2_data0_n_103 ;
  wire \CPU/u_mul/s2_data0_n_104 ;
  wire \CPU/u_mul/s2_data0_n_105 ;
  wire \CPU/u_mul/s2_data0_n_92 ;
  wire \CPU/u_mul/s2_data0_n_93 ;
  wire \CPU/u_mul/s2_data0_n_94 ;
  wire \CPU/u_mul/s2_data0_n_95 ;
  wire \CPU/u_mul/s2_data0_n_96 ;
  wire \CPU/u_mul/s2_data0_n_97 ;
  wire \CPU/u_mul/s2_data0_n_98 ;
  wire \CPU/u_mul/s2_data0_n_99 ;
  wire \CPU/u_mul/s2_data[21]_i_2_n_0 ;
  wire \CPU/u_mul/s2_data[21]_i_3_n_0 ;
  wire \CPU/u_mul/s2_data[21]_i_4_n_0 ;
  wire \CPU/u_mul/s2_data[21]_i_5_n_0 ;
  wire \CPU/u_mul/s2_data[25]_i_2_n_0 ;
  wire \CPU/u_mul/s2_data[25]_i_3_n_0 ;
  wire \CPU/u_mul/s2_data[25]_i_4_n_0 ;
  wire \CPU/u_mul/s2_data[25]_i_5_n_0 ;
  wire \CPU/u_mul/s2_data[29]_i_2_n_0 ;
  wire \CPU/u_mul/s2_data[29]_i_3_n_0 ;
  wire \CPU/u_mul/s2_data[29]_i_4_n_0 ;
  wire \CPU/u_mul/s2_data[29]_i_5_n_0 ;
  wire \CPU/u_mul/s2_data[31]_i_2_n_0 ;
  wire \CPU/u_mul/s2_data[31]_i_3_n_0 ;
  wire \CPU/u_mul/s2_data_reg[21]_i_1_n_0 ;
  wire \CPU/u_mul/s2_data_reg[21]_i_1_n_1 ;
  wire \CPU/u_mul/s2_data_reg[21]_i_1_n_2 ;
  wire \CPU/u_mul/s2_data_reg[21]_i_1_n_3 ;
  wire \CPU/u_mul/s2_data_reg[25]_i_1_n_0 ;
  wire \CPU/u_mul/s2_data_reg[25]_i_1_n_1 ;
  wire \CPU/u_mul/s2_data_reg[25]_i_1_n_2 ;
  wire \CPU/u_mul/s2_data_reg[25]_i_1_n_3 ;
  wire \CPU/u_mul/s2_data_reg[29]_i_1_n_0 ;
  wire \CPU/u_mul/s2_data_reg[29]_i_1_n_1 ;
  wire \CPU/u_mul/s2_data_reg[29]_i_1_n_2 ;
  wire \CPU/u_mul/s2_data_reg[29]_i_1_n_3 ;
  wire \CPU/u_mul/s2_data_reg[31]_i_1_n_3 ;
  wire [31:0]\CPU/u_skd_bse_isu/p_0_in ;
  wire [31:0]\CPU/u_skd_bse_isu/skd_data_reg[data] ;
  wire \CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][0] ;
  wire \CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][1] ;
  wire \CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][2] ;
  wire \CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][3] ;
  wire \CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][4] ;
  wire \CPU/u_skd_bse_isu/skd_valid_reg_n_0 ;
  wire [31:31]\CPU/u_skd_ext_isu/p_0_in ;
  wire [20:0]\CPU/u_skd_ifu_isu/p_0_in ;
  wire \CPU/u_skd_ifu_isu/reg_valid ;
  wire [20:0]\CPU/u_skd_ifu_isu/skd_data_reg[PC] ;
  wire [28:0]\CPU/u_skd_ifu_isu/skd_data_reg[inst] ;
  wire \CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ;
  wire [31:0]\CPU/u_skd_isu_alu/p_0_in ;
  wire [31:0]\CPU/u_skd_isu_alu/skd_data_reg[data] ;
  wire \CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][0] ;
  wire \CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][1] ;
  wire \CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][2] ;
  wire \CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][3] ;
  wire \CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][4] ;
  wire \CPU/u_skd_isu_alu/skd_valid_reg_n_0 ;
  wire [31:0]\CPU/u_skd_mul_isu/p_0_in ;
  wire [31:0]\CPU/u_skd_mul_isu/skd_data_reg[data] ;
  wire \CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][0] ;
  wire \CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][1] ;
  wire \CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][2] ;
  wire \CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][3] ;
  wire \CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][4] ;
  wire \CPU/u_skd_mul_isu/skd_valid_reg_n_0 ;
  wire [7:0]\CPU/u_skd_urt_isu/p_0_in ;
  wire \CPU/u_skd_urt_isu/reg_valid0 ;
  wire [7:0]\CPU/u_skd_urt_isu/skd_data_reg[data] ;
  wire \CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][0] ;
  wire \CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][1] ;
  wire \CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][2] ;
  wire \CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][3] ;
  wire \CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][4] ;
  wire \CPU/u_skd_urt_isu/skd_valid_reg_n_0 ;
  wire [18:1]\CPU/u_urt/Acc ;
  wire [18:0]\CPU/u_urt/Acc__0 ;
  wire [7:0]\CPU/u_urt/RxD_data ;
  wire [19:1]\CPU/u_urt/p_1_in ;
  wire \CPU/u_urt/req_data ;
  wire \CPU/u_urt/req_fire ;
  wire \CPU/u_urt/req_stat ;
  wire [7:0]\CPU/u_urt/req_wbyte ;
  wire \CPU/u_urt/rsp_valid_q_reg_n_0 ;
  wire \CPU/u_urt/rxd_data_ready ;
  wire \CPU/u_urt/tx_data_q ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[0] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[1] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[2] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[3] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[4] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[5] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[6] ;
  wire \CPU/u_urt/tx_data_q_reg_n_0_[7] ;
  wire \CPU/u_urt/tx_on_q_reg_n_0 ;
  wire \CPU/u_urt/tx_start_q ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[10] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[1] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[2] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[3] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[4] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[5] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[6] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[7] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[8] ;
  wire \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[9] ;
  wire \CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[0] ;
  wire \CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[1] ;
  wire \CPU/u_urt/u_async_receiver/OversamplingCnt0 ;
  wire \CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ;
  wire \CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ;
  wire \CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ;
  wire \CPU/u_urt/u_async_receiver/OversamplingTick ;
  wire \CPU/u_urt/u_async_receiver/RxD_bit_reg_n_0 ;
  wire \CPU/u_urt/u_async_receiver/RxD_data0 ;
  wire [3:3]\CPU/u_urt/u_async_receiver/RxD_state_reg ;
  wire \CPU/u_urt/u_async_receiver/RxD_sync_reg_n_0_[0] ;
  wire \CPU/u_urt/u_async_receiver/p_0_in6_out ;
  wire \CPU/u_urt/u_async_receiver/p_0_in8_in ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[0]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[12]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[13]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[14]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[16]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[17]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[18]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[1]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[2]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[3]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[5]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[6]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[7]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_receiver/tickgen/Acc[9]_i_1_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/BitTick ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[10] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[1] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[2] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[3] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[4] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[5] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[6] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[7] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[8] ;
  wire \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[9] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[0] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[1] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[2] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[3] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[4] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[5] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[6] ;
  wire \CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[7] ;
  wire \CPU/u_urt/u_async_transmitter/p_0_in ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[14]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[15]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[7]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_2_n_0 ;
  wire \CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_3_n_0 ;
  wire [7:0]\CPU/urt_isu_data[data] ;
  wire [4:0]\CPU/urt_isu_data[rd] ;
  wire [31:0]\CPU/urt_isu_raw_data[data] ;
  wire [4:0]\CPU/urt_isu_raw_data[rd] ;
  wire \CPU/urt_isu_valid ;
  wire \FSM_onehot_RxD_state[0]_i_1_n_0 ;
  wire \FSM_onehot_RxD_state[10]_i_1_n_0 ;
  wire \FSM_onehot_RxD_state[10]_i_4_n_0 ;
  wire \FSM_onehot_RxD_state[9]_i_1_n_0 ;
  wire \FSM_onehot_TxD_state[0]_i_1_n_0 ;
  wire \FSM_onehot_TxD_state[10]_i_1_n_0 ;
  wire \FSM_onehot_TxD_state[10]_i_2_n_0 ;
  wire \FSM_onehot_TxD_state[9]_i_1_n_0 ;
  wire GND_2;
  wire IFU_inst_reg_0_63_0_2_i_11_n_0;
  wire IFU_inst_reg_0_63_0_2_i_12_n_0;
  wire IFU_inst_reg_0_63_0_2_i_13_n_0;
  wire IFU_inst_reg_0_63_0_2_i_15_n_0;
  wire IFU_inst_reg_0_63_0_2_i_16_n_0;
  wire IFU_inst_reg_0_63_0_2_i_17_n_0;
  wire IFU_inst_reg_0_63_0_2_i_17_n_1;
  wire IFU_inst_reg_0_63_0_2_i_17_n_2;
  wire IFU_inst_reg_0_63_0_2_i_17_n_3;
  wire IFU_inst_reg_0_63_0_2_i_19_n_0;
  wire IFU_inst_reg_0_63_0_2_i_20_n_0;
  wire IFU_inst_reg_0_63_0_2_i_21_n_0;
  wire IFU_inst_reg_0_63_0_2_i_22_n_0;
  wire IFU_inst_reg_0_63_0_2_i_4_n_0;
  wire IFU_inst_reg_0_63_0_2_i_5_n_0;
  wire IFU_inst_reg_0_63_0_2_i_6_n_0;
  wire IFU_inst_reg_0_63_0_2_i_8_n_0;
  wire IFU_inst_reg_0_63_0_2_i_9_n_0;
  wire IFU_inst_reg_0_63_12_14_i_4_n_0;
  wire IFU_inst_reg_0_63_12_14_i_5_n_0;
  wire IFU_inst_reg_0_63_12_14_i_6_n_0;
  wire IFU_inst_reg_0_63_12_14_i_7_n_0;
  wire IFU_inst_reg_0_63_12_14_i_8_n_0;
  wire IFU_inst_reg_0_63_12_14_i_9_n_0;
  wire IFU_inst_reg_0_63_15_17_i_10_n_0;
  wire IFU_inst_reg_0_63_15_17_i_12_n_0;
  wire IFU_inst_reg_0_63_15_17_i_13_n_0;
  wire IFU_inst_reg_0_63_15_17_i_14_n_0;
  wire IFU_inst_reg_0_63_15_17_i_15_n_0;
  wire IFU_inst_reg_0_63_15_17_i_16_n_0;
  wire IFU_inst_reg_0_63_15_17_i_17_n_0;
  wire IFU_inst_reg_0_63_15_17_i_4_n_0;
  wire IFU_inst_reg_0_63_15_17_i_5_n_0;
  wire IFU_inst_reg_0_63_15_17_i_5_n_1;
  wire IFU_inst_reg_0_63_15_17_i_5_n_2;
  wire IFU_inst_reg_0_63_15_17_i_5_n_3;
  wire IFU_inst_reg_0_63_15_17_i_7_n_0;
  wire IFU_inst_reg_0_63_15_17_i_9_n_0;
  wire IFU_inst_reg_0_63_18_20_i_11_n_0;
  wire IFU_inst_reg_0_63_18_20_i_12_n_0;
  wire IFU_inst_reg_0_63_18_20_i_13_n_0;
  wire IFU_inst_reg_0_63_18_20_i_14_n_0;
  wire IFU_inst_reg_0_63_18_20_i_15_n_0;
  wire IFU_inst_reg_0_63_18_20_i_16_n_0;
  wire IFU_inst_reg_0_63_18_20_i_4_n_0;
  wire IFU_inst_reg_0_63_18_20_i_5_n_0;
  wire IFU_inst_reg_0_63_18_20_i_5_n_1;
  wire IFU_inst_reg_0_63_18_20_i_5_n_2;
  wire IFU_inst_reg_0_63_18_20_i_5_n_3;
  wire IFU_inst_reg_0_63_18_20_i_7_n_0;
  wire IFU_inst_reg_0_63_18_20_i_9_n_0;
  wire IFU_inst_reg_0_63_21_23_i_10_n_0;
  wire IFU_inst_reg_0_63_21_23_i_4_n_0;
  wire IFU_inst_reg_0_63_21_23_i_5_n_0;
  wire IFU_inst_reg_0_63_21_23_i_6_n_2;
  wire IFU_inst_reg_0_63_21_23_i_6_n_3;
  wire IFU_inst_reg_0_63_21_23_i_7_n_0;
  wire IFU_inst_reg_0_63_21_23_i_8_n_0;
  wire IFU_inst_reg_0_63_21_23_i_9_n_0;
  wire IFU_inst_reg_0_63_24_26_i_4_n_0;
  wire IFU_inst_reg_0_63_24_26_i_5_n_0;
  wire IFU_inst_reg_0_63_24_26_i_6_n_0;
  wire IFU_inst_reg_0_63_24_26_i_7_n_0;
  wire IFU_inst_reg_0_63_24_26_i_8_n_0;
  wire IFU_inst_reg_0_63_24_26_i_9_n_0;
  wire IFU_inst_reg_0_63_27_28_i_3_n_0;
  wire IFU_inst_reg_0_63_3_5_i_10_n_0;
  wire IFU_inst_reg_0_63_3_5_i_11_n_0;
  wire IFU_inst_reg_0_63_3_5_i_12_n_0;
  wire IFU_inst_reg_0_63_3_5_i_13_n_0;
  wire IFU_inst_reg_0_63_3_5_i_14_n_0;
  wire IFU_inst_reg_0_63_3_5_i_15_n_0;
  wire IFU_inst_reg_0_63_3_5_i_5_n_0;
  wire IFU_inst_reg_0_63_3_5_i_6_n_0;
  wire IFU_inst_reg_0_63_3_5_i_8_n_0;
  wire IFU_inst_reg_0_63_3_5_i_9_n_0;
  wire IFU_inst_reg_0_63_6_8_i_10_n_0;
  wire IFU_inst_reg_0_63_6_8_i_11_n_0;
  wire IFU_inst_reg_0_63_6_8_i_13_n_0;
  wire IFU_inst_reg_0_63_6_8_i_14_n_0;
  wire IFU_inst_reg_0_63_6_8_i_14_n_0_repN;
  wire IFU_inst_reg_0_63_6_8_i_14_n_0_repN_1;
  wire IFU_inst_reg_0_63_6_8_i_15_n_0;
  wire IFU_inst_reg_0_63_6_8_i_15_n_0_repN;
  wire IFU_inst_reg_0_63_6_8_i_15_n_0_repN_1;
  wire IFU_inst_reg_0_63_6_8_i_16_n_0;
  wire IFU_inst_reg_0_63_6_8_i_16_n_0_repN;
  wire IFU_inst_reg_0_63_6_8_i_4_n_0;
  wire IFU_inst_reg_0_63_6_8_i_6_n_0;
  wire IFU_inst_reg_0_63_6_8_i_7_n_0;
  wire IFU_inst_reg_0_63_6_8_i_8_n_0;
  wire IFU_inst_reg_0_63_6_8_i_8_n_0_repN;
  wire IFU_inst_reg_0_63_9_11_i_10_n_0;
  wire IFU_inst_reg_0_63_9_11_i_11_n_0;
  wire IFU_inst_reg_0_63_9_11_i_4_n_0;
  wire IFU_inst_reg_0_63_9_11_i_5_n_0;
  wire IFU_inst_reg_0_63_9_11_i_6_n_0;
  wire IFU_inst_reg_0_63_9_11_i_7_n_0;
  wire IFU_inst_reg_0_63_9_11_i_8_n_0;
  wire IFU_inst_reg_0_63_9_11_i_9_n_0;
  wire \IFU_valid[0]_i_1_n_0 ;
  wire \IFU_valid[1]_i_1_n_0 ;
  wire \IFU_valid[1]_i_2_n_0 ;
  wire \IFU_valid[1]_i_3_n_0 ;
  wire \IFU_valid[1]_i_4_n_0 ;
  wire \IFU_valid[1]_i_5_n_0 ;
  wire \IFU_valid[1]_i_6_n_0 ;
  wire \IFU_valid[1]_i_7_n_0 ;
  wire RxD_bit_i_1_n_0;
  wire RxD_data_ready_i_1_n_0;
  wire RxD_data_ready_i_2_n_0;
  wire \TxD_shift[0]_i_1_n_0 ;
  wire \TxD_shift[1]_i_1_n_0 ;
  wire \TxD_shift[2]_i_1_n_0 ;
  wire \TxD_shift[3]_i_1_n_0 ;
  wire \TxD_shift[4]_i_1_n_0 ;
  wire \TxD_shift[5]_i_1_n_0 ;
  wire \TxD_shift[6]_i_1_n_0 ;
  wire \TxD_shift[7]_i_1_n_0 ;
  wire \TxD_shift[7]_i_2_n_0 ;
  wire VCC_2;
  wire [19:0]base_ram_addr;
  wire [19:0]base_ram_addr_OBUF;
  wire [3:0]base_ram_be_n;
  wire [3:0]base_ram_be_n_OBUF;
  wire base_ram_ce_n;
  wire base_ram_ce_n_OBUF;
  wire [31:0]base_ram_data;
  wire [31:0]base_ram_data_IBUF;
  wire [31:0]base_ram_data_OBUF;
  wire \base_ram_data_TRI[0] ;
  wire base_ram_oe_n;
  wire base_ram_oe_n_OBUF;
  wire base_ram_oe_n_OBUF_repN;
  wire [31:7]base_ram_rdat;
  wire [3:0]base_ram_strb;
  wire base_ram_valid;
  wire base_ram_we_n;
  wire base_ram_we_n_OBUF;
  wire clk;
  (* IBUF_LOW_PWR *) wire clk_50M;
  wire [19:0]ext_ram_addr;
  wire [19:0]ext_ram_addr_OBUF;
  wire [3:0]ext_ram_be_n;
  wire [3:0]ext_ram_be_n_OBUF;
  wire ext_ram_ce_n;
  wire ext_ram_ce_n_OBUF;
  wire [31:0]ext_ram_data;
  wire [31:0]ext_ram_data_IBUF;
  wire [31:0]ext_ram_data_OBUF;
  wire \ext_ram_data_TRI[0] ;
  wire ext_ram_oe_n;
  wire ext_ram_oe_n_OBUF;
  wire ext_ram_oe_n_OBUF_repN;
  wire [31:7]ext_ram_rdat;
  wire [3:0]ext_ram_strb;
  wire ext_ram_valid;
  wire ext_ram_we_n;
  wire ext_ram_we_n_OBUF;
  wire locked;
  wire p_0_in;
  wire \redirect_data_q[real_PC][10]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][11]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][12]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][13]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][13]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][13]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][13]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][13]_i_7_n_0 ;
  wire \redirect_data_q[real_PC][14]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][15]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][16]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][16]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][16]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][16]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][17]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][17]_i_3_n_0 ;
  wire \redirect_data_q[real_PC][18]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][18]_i_3_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_3_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_7_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_8_n_0 ;
  wire \redirect_data_q[real_PC][19]_i_9_n_0 ;
  wire \redirect_data_q[real_PC][20]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][20]_i_3_n_0 ;
  wire \redirect_data_q[real_PC][20]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][21]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][21]_i_3_n_0 ;
  wire \redirect_data_q[real_PC][21]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][21]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][21]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][22]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][22]_i_3_n_0 ;
  wire \redirect_data_q[real_PC][22]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][22]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][22]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][22]_i_7_n_0 ;
  wire \redirect_data_q[real_PC][4]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][5]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][5]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][5]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][5]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][5]_i_7_n_0 ;
  wire \redirect_data_q[real_PC][6]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][7]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][8]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][9]_i_2_n_0 ;
  wire \redirect_data_q[real_PC][9]_i_4_n_0 ;
  wire \redirect_data_q[real_PC][9]_i_5_n_0 ;
  wire \redirect_data_q[real_PC][9]_i_6_n_0 ;
  wire \redirect_data_q[real_PC][9]_i_7_n_0 ;
  wire \redirect_data_q_reg[real_PC][13]_i_3_n_0 ;
  wire \redirect_data_q_reg[real_PC][13]_i_3_n_1 ;
  wire \redirect_data_q_reg[real_PC][13]_i_3_n_2 ;
  wire \redirect_data_q_reg[real_PC][13]_i_3_n_3 ;
  wire \redirect_data_q_reg[real_PC][16]_i_3_n_2 ;
  wire \redirect_data_q_reg[real_PC][16]_i_3_n_3 ;
  wire \redirect_data_q_reg[real_PC][5]_i_3_n_0 ;
  wire \redirect_data_q_reg[real_PC][5]_i_3_n_1 ;
  wire \redirect_data_q_reg[real_PC][5]_i_3_n_2 ;
  wire \redirect_data_q_reg[real_PC][5]_i_3_n_3 ;
  wire \redirect_data_q_reg[real_PC][9]_i_3_n_0 ;
  wire \redirect_data_q_reg[real_PC][9]_i_3_n_1 ;
  wire \redirect_data_q_reg[real_PC][9]_i_3_n_2 ;
  wire \redirect_data_q_reg[real_PC][9]_i_3_n_3 ;
  wire redirect_valid_q_i_10_n_0;
  wire redirect_valid_q_i_11_n_0;
  wire redirect_valid_q_i_12_n_0;
  wire redirect_valid_q_i_13_n_0;
  wire redirect_valid_q_i_14_n_0;
  wire redirect_valid_q_i_15_n_0;
  wire redirect_valid_q_i_16_n_0;
  wire redirect_valid_q_i_17_n_0;
  wire redirect_valid_q_i_18_n_0;
  wire redirect_valid_q_i_19_n_0;
  wire redirect_valid_q_i_2_n_0;
  wire redirect_valid_q_i_3_n_0;
  wire redirect_valid_q_i_4_n_0;
  wire redirect_valid_q_i_5_n_0;
  wire redirect_valid_q_i_6_n_0;
  wire redirect_valid_q_i_7_n_0;
  wire redirect_valid_q_i_8_n_0;
  wire redirect_valid_q_i_9_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_14_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_15_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_16_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_17_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_18_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_19_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_20_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_21_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_22_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_23_n_0;
  wire reg_GPR_reg_r1_0_31_0_5_i_24_n_0;
  wire reg_GPR_reg_r1_0_31_12_17_i_10_n_0;
  wire reg_GPR_reg_r1_0_31_12_17_i_11_n_0;
  wire reg_GPR_reg_r1_0_31_12_17_i_12_n_0;
  wire reg_GPR_reg_r1_0_31_12_17_i_7_n_0;
  wire reg_GPR_reg_r1_0_31_12_17_i_8_n_0;
  wire reg_GPR_reg_r1_0_31_12_17_i_9_n_0;
  wire reg_GPR_reg_r1_0_31_18_23_i_10_n_0;
  wire reg_GPR_reg_r1_0_31_18_23_i_11_n_0;
  wire reg_GPR_reg_r1_0_31_18_23_i_12_n_0;
  wire reg_GPR_reg_r1_0_31_18_23_i_7_n_0;
  wire reg_GPR_reg_r1_0_31_18_23_i_8_n_0;
  wire reg_GPR_reg_r1_0_31_18_23_i_9_n_0;
  wire reg_GPR_reg_r1_0_31_24_29_i_10_n_0;
  wire reg_GPR_reg_r1_0_31_24_29_i_11_n_0;
  wire reg_GPR_reg_r1_0_31_24_29_i_12_n_0;
  wire reg_GPR_reg_r1_0_31_24_29_i_7_n_0;
  wire reg_GPR_reg_r1_0_31_24_29_i_8_n_0;
  wire reg_GPR_reg_r1_0_31_24_29_i_9_n_0;
  wire reg_GPR_reg_r1_0_31_30_31_i_2__0_n_0;
  wire reg_GPR_reg_r1_0_31_30_31_i_2_n_0;
  wire reg_GPR_reg_r1_0_31_6_11_i_10_n_0;
  wire reg_GPR_reg_r1_0_31_6_11_i_11_n_0;
  wire reg_GPR_reg_r1_0_31_6_11_i_12_n_0;
  wire reg_GPR_reg_r1_0_31_6_11_i_7_n_0;
  wire reg_GPR_reg_r1_0_31_6_11_i_8_n_0;
  wire reg_GPR_reg_r1_0_31_6_11_i_9_n_0;
  wire \reg_GPR_valid[10]_i_1_n_0 ;
  wire \reg_GPR_valid[10]_i_2_n_0 ;
  wire \reg_GPR_valid[11]_i_1_n_0 ;
  wire \reg_GPR_valid[11]_i_2_n_0 ;
  wire \reg_GPR_valid[12]_i_1_n_0 ;
  wire \reg_GPR_valid[12]_i_2_n_0 ;
  wire \reg_GPR_valid[13]_i_1_n_0 ;
  wire \reg_GPR_valid[13]_i_2_n_0 ;
  wire \reg_GPR_valid[14]_i_1_n_0 ;
  wire \reg_GPR_valid[14]_i_2_n_0 ;
  wire \reg_GPR_valid[15]_i_1_n_0 ;
  wire \reg_GPR_valid[15]_i_2_n_0 ;
  wire \reg_GPR_valid[16]_i_1_n_0 ;
  wire \reg_GPR_valid[16]_i_2_n_0 ;
  wire \reg_GPR_valid[17]_i_1_n_0 ;
  wire \reg_GPR_valid[17]_i_2_n_0 ;
  wire \reg_GPR_valid[18]_i_1_n_0 ;
  wire \reg_GPR_valid[18]_i_2_n_0 ;
  wire \reg_GPR_valid[19]_i_1_n_0 ;
  wire \reg_GPR_valid[19]_i_2_n_0 ;
  wire \reg_GPR_valid[1]_i_1_n_0 ;
  wire \reg_GPR_valid[1]_i_2_n_0 ;
  wire \reg_GPR_valid[20]_i_1_n_0 ;
  wire \reg_GPR_valid[20]_i_2_n_0 ;
  wire \reg_GPR_valid[20]_i_3_n_0 ;
  wire \reg_GPR_valid[21]_i_1_n_0 ;
  wire \reg_GPR_valid[21]_i_2_n_0 ;
  wire \reg_GPR_valid[22]_i_1_n_0 ;
  wire \reg_GPR_valid[22]_i_2_n_0 ;
  wire \reg_GPR_valid[23]_i_1_n_0 ;
  wire \reg_GPR_valid[23]_i_2_n_0 ;
  wire \reg_GPR_valid[23]_i_3_n_0 ;
  wire \reg_GPR_valid[24]_i_1_n_0 ;
  wire \reg_GPR_valid[24]_i_2_n_0 ;
  wire \reg_GPR_valid[24]_i_3_n_0 ;
  wire \reg_GPR_valid[25]_i_1_n_0 ;
  wire \reg_GPR_valid[25]_i_2_n_0 ;
  wire \reg_GPR_valid[26]_i_1_n_0 ;
  wire \reg_GPR_valid[26]_i_2_n_0 ;
  wire \reg_GPR_valid[27]_i_1_n_0 ;
  wire \reg_GPR_valid[27]_i_2_n_0 ;
  wire \reg_GPR_valid[28]_i_1_n_0 ;
  wire \reg_GPR_valid[28]_i_2_n_0 ;
  wire \reg_GPR_valid[28]_i_3_n_0 ;
  wire \reg_GPR_valid[28]_i_4_n_0 ;
  wire \reg_GPR_valid[28]_i_5_n_0 ;
  wire \reg_GPR_valid[29]_i_1_n_0 ;
  wire \reg_GPR_valid[29]_i_2_n_0 ;
  wire \reg_GPR_valid[29]_i_3_n_0 ;
  wire \reg_GPR_valid[2]_i_1_n_0 ;
  wire \reg_GPR_valid[2]_i_2_n_0 ;
  wire \reg_GPR_valid[30]_i_1_n_0 ;
  wire \reg_GPR_valid[30]_i_2_n_0 ;
  wire \reg_GPR_valid[30]_i_3_n_0 ;
  wire \reg_GPR_valid[30]_i_4_n_0 ;
  wire \reg_GPR_valid[30]_i_5_n_0 ;
  wire \reg_GPR_valid[30]_i_6_n_0 ;
  wire \reg_GPR_valid[30]_i_7_n_0 ;
  wire \reg_GPR_valid[30]_i_8_n_0 ;
  wire \reg_GPR_valid[31]_i_1_n_0 ;
  wire \reg_GPR_valid[31]_i_2_n_0 ;
  wire \reg_GPR_valid[31]_i_3_n_0 ;
  wire \reg_GPR_valid[31]_i_4_n_0 ;
  wire \reg_GPR_valid[31]_i_4_n_0_repN ;
  wire \reg_GPR_valid[31]_i_4_n_0_repN_1 ;
  wire \reg_GPR_valid[31]_i_5_n_0 ;
  wire \reg_GPR_valid[31]_i_6_n_0 ;
  wire \reg_GPR_valid[31]_i_7_n_0 ;
  wire \reg_GPR_valid[3]_i_1_n_0 ;
  wire \reg_GPR_valid[3]_i_2_n_0 ;
  wire \reg_GPR_valid[4]_i_1_n_0 ;
  wire \reg_GPR_valid[4]_i_2_n_0 ;
  wire \reg_GPR_valid[5]_i_1_n_0 ;
  wire \reg_GPR_valid[5]_i_2_n_0 ;
  wire \reg_GPR_valid[6]_i_1_n_0 ;
  wire \reg_GPR_valid[6]_i_2_n_0 ;
  wire \reg_GPR_valid[7]_i_1_n_0 ;
  wire \reg_GPR_valid[7]_i_2_n_0 ;
  wire \reg_GPR_valid[7]_i_3_n_0 ;
  wire \reg_GPR_valid[8]_i_1_n_0 ;
  wire \reg_GPR_valid[8]_i_2_n_0 ;
  wire \reg_GPR_valid[9]_i_1_n_0 ;
  wire \reg_GPR_valid[9]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][10]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][11]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][12]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][13]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][14]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][16]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][17]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][18]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][18]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][19]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][19]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][19]_i_4_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_4_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_5_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_6_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_7_n_0 ;
  wire \reg_IFU_PC[real_PC][20]_i_8_n_0 ;
  wire \reg_IFU_PC[real_PC][21]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][21]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_4_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_5_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_6_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_7_n_0 ;
  wire \reg_IFU_PC[real_PC][22]_i_8_n_0 ;
  wire \reg_IFU_PC[real_PC][3]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][4]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][5]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][5]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][6]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][6]_i_3_n_0 ;
  wire \reg_IFU_PC[real_PC][7]_i_2_n_0 ;
  wire \reg_IFU_PC[real_PC][8]_i_2_n_0 ;
  wire \reg_data[PC][22]_i_1_n_0 ;
  wire \reg_data[data][0]_i_2_n_0 ;
  wire \reg_data[data][12]_i_2_n_0 ;
  wire \reg_data[data][12]_i_3_n_0 ;
  wire \reg_data[data][13]_i_2_n_0 ;
  wire \reg_data[data][13]_i_3_n_0 ;
  wire \reg_data[data][14]_i_2_n_0 ;
  wire \reg_data[data][14]_i_3_n_0 ;
  wire \reg_data[data][15]_i_2_n_0 ;
  wire \reg_data[data][15]_i_3_n_0 ;
  wire \reg_data[data][15]_i_4_n_0 ;
  wire \reg_data[data][15]_i_5_n_0 ;
  wire \reg_data[data][17]_i_2_n_0 ;
  wire \reg_data[data][17]_i_3_n_0 ;
  wire \reg_data[data][18]_i_2_n_0 ;
  wire \reg_data[data][18]_i_3_n_0 ;
  wire \reg_data[data][19]_i_2_n_0 ;
  wire \reg_data[data][19]_i_3_n_0 ;
  wire \reg_data[data][1]_i_2_n_0 ;
  wire \reg_data[data][20]_i_2_n_0 ;
  wire \reg_data[data][20]_i_3_n_0 ;
  wire \reg_data[data][21]_i_2_n_0 ;
  wire \reg_data[data][21]_i_3_n_0 ;
  wire \reg_data[data][22]_i_2_n_0 ;
  wire \reg_data[data][22]_i_3_n_0 ;
  wire \reg_data[data][23]_i_2_n_0 ;
  wire \reg_data[data][23]_i_3_n_0 ;
  wire \reg_data[data][24]_i_2__0_n_0 ;
  wire \reg_data[data][24]_i_3_n_0 ;
  wire \reg_data[data][24]_i_4_n_0 ;
  wire \reg_data[data][25]_i_2__0_n_0 ;
  wire \reg_data[data][25]_i_3_n_0 ;
  wire \reg_data[data][25]_i_4_n_0 ;
  wire \reg_data[data][26]_i_2_n_0 ;
  wire \reg_data[data][26]_i_3_n_0 ;
  wire \reg_data[data][26]_i_4_n_0 ;
  wire \reg_data[data][27]_i_2__0_n_0 ;
  wire \reg_data[data][27]_i_3_n_0 ;
  wire \reg_data[data][27]_i_4_n_0 ;
  wire \reg_data[data][2]_i_2_n_0 ;
  wire \reg_data[data][31]_i_3_n_0 ;
  wire \reg_data[data][3]_i_2_n_0 ;
  wire \reg_data[data][4]_i_2_n_0 ;
  wire \reg_data[data][5]_i_2_n_0 ;
  wire \reg_data[data][6]_i_2_n_0 ;
  wire \reg_data[data][7]_i_3_n_0 ;
  wire \reg_data[inst][0]_i_1_n_0 ;
  wire \reg_data[inst][10]_i_1_n_0 ;
  wire \reg_data[inst][11]_i_1_n_0 ;
  wire \reg_data[inst][12]_i_1_n_0 ;
  wire \reg_data[inst][13]_i_1_n_0 ;
  wire \reg_data[inst][14]_i_1_n_0 ;
  wire \reg_data[inst][15]_i_1_n_0 ;
  wire \reg_data[inst][16]_i_1_n_0 ;
  wire \reg_data[inst][17]_i_1_n_0 ;
  wire \reg_data[inst][18]_i_1_n_0 ;
  wire \reg_data[inst][19]_i_1_n_0 ;
  wire \reg_data[inst][1]_i_1_n_0 ;
  wire \reg_data[inst][20]_i_1_n_0 ;
  wire \reg_data[inst][21]_i_1_n_0 ;
  wire \reg_data[inst][22]_i_1_n_0 ;
  wire \reg_data[inst][23]_i_1_n_0 ;
  wire \reg_data[inst][24]_i_1_n_0 ;
  wire \reg_data[inst][25]_i_1_n_0 ;
  wire \reg_data[inst][26]_i_1_n_0 ;
  wire \reg_data[inst][27]_i_1_n_0 ;
  wire \reg_data[inst][28]_i_1_n_0 ;
  wire \reg_data[inst][2]_i_1_n_0 ;
  wire \reg_data[inst][3]_i_1_n_0 ;
  wire \reg_data[inst][4]_i_1_n_0 ;
  wire \reg_data[inst][5]_i_1_n_0 ;
  wire \reg_data[inst][6]_i_1_n_0 ;
  wire \reg_data[inst][7]_i_1_n_0 ;
  wire \reg_data[inst][8]_i_1_n_0 ;
  wire \reg_data[inst][9]_i_1_n_0 ;
  wire \reg_data[rd][0]_i_1__0_n_0 ;
  wire \reg_data[rd][0]_i_1__1_n_0 ;
  wire \reg_data[rd][0]_i_1__2_n_0 ;
  wire \reg_data[rd][0]_i_1_n_0 ;
  wire \reg_data[rd][1]_i_1__0_n_0 ;
  wire \reg_data[rd][1]_i_1__1_n_0 ;
  wire \reg_data[rd][1]_i_1__2_n_0 ;
  wire \reg_data[rd][1]_i_1_n_0 ;
  wire \reg_data[rd][2]_i_1__0_n_0 ;
  wire \reg_data[rd][2]_i_1__1_n_0 ;
  wire \reg_data[rd][2]_i_1__2_n_0 ;
  wire \reg_data[rd][2]_i_1_n_0 ;
  wire \reg_data[rd][3]_i_1__0_n_0 ;
  wire \reg_data[rd][3]_i_1__1_n_0 ;
  wire \reg_data[rd][3]_i_1__2_n_0 ;
  wire \reg_data[rd][3]_i_1_n_0 ;
  wire \reg_data[rd][4]_i_1__0_n_0 ;
  wire \reg_data[rd][4]_i_1__1_n_0 ;
  wire \reg_data[rd][4]_i_1__2_n_0 ;
  wire \reg_data[rd][4]_i_1__3_n_0 ;
  wire \reg_data[rd][4]_i_1_n_0 ;
  wire \reg_data[rd][4]_i_2__0_n_0 ;
  wire \reg_data[rd][4]_i_2__1_n_0 ;
  wire \reg_data[rd][4]_i_2__2_n_0 ;
  wire \reg_data[rd][4]_i_2_n_0 ;
  wire reg_req_end_i_1_n_0;
  wire reg_req_end_i_2_n_0;
  wire \reg_req_off[6]_i_1_n_0 ;
  wire \reg_req_off[6]_i_3_n_0 ;
  wire \reg_rsp_off[6]_i_1_n_0 ;
  wire \reg_rsp_off[6]_i_3_n_0 ;
  wire \reg_rsp_off[6]_i_4_n_0 ;
  wire reg_s0_valid_i_1_n_0;
  wire reg_s1_valid_i_1_n_0;
  wire reg_s2_valid_i_1_n_0;
  wire reg_state_i_1_n_0;
  wire reg_state_i_2_n_0;
  wire reg_state_i_3_n_0;
  wire reg_state_i_4_n_0;
  wire reg_state_i_5_n_0;
  wire reg_valid_i_1__0_n_0;
  wire reg_valid_i_1__1_n_0;
  wire reg_valid_i_1__2_n_0;
  wire reg_valid_i_1__3_n_0;
  wire reg_valid_i_1__4_n_0;
  wire reg_valid_i_1_n_0;
  wire reg_valid_i_2__2_n_0;
  wire reg_valid_i_2__3_n_0;
  wire reg_valid_i_3_n_0;
  wire reg_valid_i_4_n_0;
  wire reg_valid_i_5_n_0;
  wire reg_valid_i_5_n_0_repN;
  wire reg_valid_i_5_n_0_repN_1;
  wire reg_valid_i_6_n_0;
  wire \req_addr[10]_i_3_n_0 ;
  wire \req_addr[10]_i_4_n_0 ;
  wire \req_addr[10]_i_5_n_0 ;
  wire \req_addr[14]_i_3_n_0 ;
  wire \req_addr[14]_i_4_n_0 ;
  wire \req_addr[14]_i_4_n_0_repN ;
  wire \req_addr[14]_i_5_n_0 ;
  wire \req_addr[14]_i_6_n_0 ;
  wire \req_addr[14]_i_7_n_0 ;
  wire \req_addr[14]_i_8_n_0 ;
  wire \req_addr[18]_i_3_n_0 ;
  wire \req_addr[18]_i_4_n_0 ;
  wire \req_addr[18]_i_5_n_0 ;
  wire \req_addr[18]_i_6_n_0 ;
  wire \req_addr[18]_i_7_n_0 ;
  wire \req_addr[21]_i_3_n_0 ;
  wire \req_addr[21]_i_4_n_0 ;
  wire \req_addr[21]_i_5_n_0 ;
  wire \req_addr[21]_i_6_n_0 ;
  wire \req_addr[3]_i_3_n_0 ;
  wire \req_addr[3]_i_4_n_0 ;
  wire \req_addr[3]_i_5_n_0 ;
  wire \req_addr[3]_i_6_n_0 ;
  wire \req_addr[7]_i_3_n_0 ;
  wire \req_addr[7]_i_4_n_0 ;
  wire \req_addr[7]_i_5_n_0 ;
  wire \req_addr[7]_i_6_n_0 ;
  wire \req_addr_reg[10]_i_2_n_2 ;
  wire \req_addr_reg[10]_i_2_n_3 ;
  wire \req_addr_reg[14]_i_2_n_0 ;
  wire \req_addr_reg[14]_i_2_n_1 ;
  wire \req_addr_reg[14]_i_2_n_2 ;
  wire \req_addr_reg[14]_i_2_n_3 ;
  wire \req_addr_reg[18]_i_2_n_0 ;
  wire \req_addr_reg[18]_i_2_n_1 ;
  wire \req_addr_reg[18]_i_2_n_2 ;
  wire \req_addr_reg[18]_i_2_n_3 ;
  wire \req_addr_reg[21]_i_2_n_2 ;
  wire \req_addr_reg[21]_i_2_n_3 ;
  wire \req_addr_reg[3]_i_2_n_0 ;
  wire \req_addr_reg[3]_i_2_n_1 ;
  wire \req_addr_reg[3]_i_2_n_2 ;
  wire \req_addr_reg[3]_i_2_n_3 ;
  wire \req_addr_reg[3]_i_2_n_6 ;
  wire \req_addr_reg[3]_i_2_n_7 ;
  wire \req_addr_reg[7]_i_2_n_0 ;
  wire \req_addr_reg[7]_i_2_n_1 ;
  wire \req_addr_reg[7]_i_2_n_2 ;
  wire \req_addr_reg[7]_i_2_n_3 ;
  wire \req_cntr[0]_i_1__0_n_0 ;
  wire \req_cntr[0]_i_1_n_0 ;
  wire \req_cntr[1]_i_1__0_n_0 ;
  wire \req_cntr[1]_i_1_n_0 ;
  wire req_src_i_11_n_0;
  wire req_src_i_12_n_0;
  wire req_src_i_13_n_0;
  wire req_src_i_13_n_0_repN;
  wire req_src_i_14_n_0;
  wire req_src_i_15_n_0;
  wire req_src_i_15_n_0_repN;
  wire req_src_i_16_n_0;
  wire req_src_i_17_n_0;
  wire req_src_i_18_n_0;
  wire req_src_i_19_n_0;
  wire req_src_i_1__0_n_0;
  wire req_src_i_1_n_0;
  wire req_src_i_20_n_0;
  wire req_src_i_21_n_0;
  wire req_src_i_22_n_0;
  wire req_src_i_23_n_0;
  wire req_src_i_24_n_0;
  wire req_src_i_25_n_0;
  wire req_src_i_26_n_0;
  wire req_src_i_27_n_0;
  wire req_src_i_28_n_0;
  wire req_src_i_29_n_0;
  wire req_src_i_30_n_0;
  wire req_src_i_31_n_0;
  wire req_src_i_32_n_0;
  wire req_src_i_33_n_0;
  wire req_src_i_34_n_0;
  wire req_src_i_35_n_0;
  wire req_src_i_36_n_0;
  wire req_src_i_37_n_0;
  wire req_src_i_38_n_0;
  wire req_src_i_39_n_0;
  wire req_src_i_40_n_0;
  wire req_src_i_41_n_0;
  wire req_src_i_42_n_0;
  wire req_src_i_43_n_0;
  wire req_src_i_44_n_0;
  wire req_src_i_45_n_0;
  wire req_src_i_46_n_0;
  wire req_src_i_47_n_0;
  wire req_src_i_48_n_0;
  wire req_src_i_49_n_0;
  wire req_src_i_4__0_n_0;
  wire req_src_i_4_n_0;
  wire req_src_i_50_n_0;
  wire req_src_i_50_n_0_retime;
  wire req_src_i_51_n_0;
  wire req_src_i_52_n_0;
  wire req_src_i_53_n_0;
  wire req_src_i_54_n_0;
  wire req_src_i_55_n_0;
  wire req_src_i_56_n_0;
  wire req_src_i_57_n_0;
  wire req_src_i_58_n_0;
  wire req_src_i_59_n_0;
  wire req_src_i_5__0_n_0;
  wire req_src_i_6_n_0;
  wire req_src_i_7_n_0;
  wire req_src_i_8_n_0;
  wire req_src_i_9_n_0;
  wire \req_strb[3]_i_1__0_n_0 ;
  wire \req_strb[3]_i_1_n_0 ;
  wire \req_wdata[0]_i_1__0_n_0 ;
  wire \req_wdata[0]_i_1_n_0 ;
  wire \req_wdata[10]_i_1__0_n_0 ;
  wire \req_wdata[10]_i_1_n_0 ;
  wire \req_wdata[11]_i_1__0_n_0 ;
  wire \req_wdata[11]_i_1_n_0 ;
  wire \req_wdata[12]_i_1__0_n_0 ;
  wire \req_wdata[12]_i_1_n_0 ;
  wire \req_wdata[13]_i_1__0_n_0 ;
  wire \req_wdata[13]_i_1_n_0 ;
  wire \req_wdata[14]_i_1__0_n_0 ;
  wire \req_wdata[14]_i_1_n_0 ;
  wire \req_wdata[15]_i_1__0_n_0 ;
  wire \req_wdata[15]_i_1_n_0 ;
  wire \req_wdata[15]_i_2_n_0 ;
  wire \req_wdata[16]_i_1__0_n_0 ;
  wire \req_wdata[16]_i_1_n_0 ;
  wire \req_wdata[17]_i_1__0_n_0 ;
  wire \req_wdata[17]_i_1_n_0 ;
  wire \req_wdata[18]_i_1__0_n_0 ;
  wire \req_wdata[18]_i_1_n_0 ;
  wire \req_wdata[19]_i_1__0_n_0 ;
  wire \req_wdata[19]_i_1_n_0 ;
  wire \req_wdata[1]_i_1__0_n_0 ;
  wire \req_wdata[1]_i_1_n_0 ;
  wire \req_wdata[20]_i_1__0_n_0 ;
  wire \req_wdata[20]_i_1_n_0 ;
  wire \req_wdata[21]_i_1__0_n_0 ;
  wire \req_wdata[21]_i_1_n_0 ;
  wire \req_wdata[22]_i_1__0_n_0 ;
  wire \req_wdata[22]_i_1_n_0 ;
  wire \req_wdata[23]_i_1__0_n_0 ;
  wire \req_wdata[23]_i_1_n_0 ;
  wire \req_wdata[24]_i_1__0_n_0 ;
  wire \req_wdata[24]_i_1_n_0 ;
  wire \req_wdata[24]_i_3_n_0 ;
  wire \req_wdata[25]_i_1__0_n_0 ;
  wire \req_wdata[25]_i_1_n_0 ;
  wire \req_wdata[25]_i_3_n_0 ;
  wire \req_wdata[26]_i_1__0_n_0 ;
  wire \req_wdata[26]_i_1_n_0 ;
  wire \req_wdata[26]_i_3_n_0 ;
  wire \req_wdata[27]_i_1__0_n_0 ;
  wire \req_wdata[27]_i_1_n_0 ;
  wire \req_wdata[27]_i_3_n_0 ;
  wire \req_wdata[28]_i_1__0_n_0 ;
  wire \req_wdata[28]_i_1_n_0 ;
  wire \req_wdata[28]_i_3_n_0 ;
  wire \req_wdata[29]_i_1__0_n_0 ;
  wire \req_wdata[29]_i_1_n_0 ;
  wire \req_wdata[29]_i_3_n_0 ;
  wire \req_wdata[2]_i_1__0_n_0 ;
  wire \req_wdata[2]_i_1_n_0 ;
  wire \req_wdata[30]_i_1__0_n_0 ;
  wire \req_wdata[30]_i_1_n_0 ;
  wire \req_wdata[30]_i_3_n_0 ;
  wire \req_wdata[31]_i_1__0_n_0 ;
  wire \req_wdata[31]_i_1_n_0 ;
  wire \req_wdata[31]_i_3_n_0 ;
  wire \req_wdata[3]_i_1__0_n_0 ;
  wire \req_wdata[3]_i_1_n_0 ;
  wire \req_wdata[4]_i_1__0_n_0 ;
  wire \req_wdata[4]_i_1_n_0 ;
  wire \req_wdata[5]_i_1__0_n_0 ;
  wire \req_wdata[5]_i_1_n_0 ;
  wire \req_wdata[6]_i_1__0_n_0 ;
  wire \req_wdata[6]_i_1_n_0 ;
  wire \req_wdata[7]_i_1__0_n_0 ;
  wire \req_wdata[7]_i_1_n_0 ;
  wire \req_wdata[8]_i_1__0_n_0 ;
  wire \req_wdata[8]_i_1_n_0 ;
  wire \req_wdata[9]_i_1__0_n_0 ;
  wire \req_wdata[9]_i_1_n_0 ;
  wire req_wen_i_1_n_0;
  wire reset_btn;
  wire reset_btn_IBUF;
  wire \rsp_data_q[data][0]_i_1_n_0 ;
  wire \rsp_data_q[data][0]_i_2_n_0 ;
  wire \rsp_data_q[data][31]_i_1_n_0 ;
  wire \rsp_data_q[data][5]_i_1_n_0 ;
  wire \rsp_data_q[data][5]_i_2_n_0 ;
  wire \rsp_data_q[rd][4]_i_1_n_0 ;
  wire rsp_valid_q_i_1_n_0;
  wire rst;
  wire rxd;
  wire rxd_IBUF;
  wire \s0_rd[4]_i_1_n_0 ;
  wire \s1_rd[4]_i_1_n_0 ;
  wire \s2_rd[4]_i_1_n_0 ;
  wire \skd_data[PC][22]_i_10_n_0 ;
  wire \skd_data[PC][22]_i_11_n_0 ;
  wire \skd_data[PC][22]_i_12_n_0 ;
  wire \skd_data[PC][22]_i_13_n_0 ;
  wire \skd_data[PC][22]_i_14_n_0 ;
  wire \skd_data[PC][22]_i_15_n_0 ;
  wire \skd_data[PC][22]_i_1_n_0 ;
  wire \skd_data[PC][22]_i_4_n_0 ;
  wire \skd_data[PC][22]_i_5_n_0 ;
  wire \skd_data[PC][22]_i_6_n_0 ;
  wire \skd_data[PC][22]_i_7_n_0 ;
  wire \skd_data[PC][22]_i_8_n_0 ;
  wire \skd_data[data][0]_i_2__0_n_0 ;
  wire \skd_data[data][0]_i_2_n_0 ;
  wire \skd_data[data][0]_i_3_n_0 ;
  wire \skd_data[data][0]_i_4_n_0 ;
  wire \skd_data[data][0]_i_5_n_0 ;
  wire \skd_data[data][0]_i_6_n_0 ;
  wire \skd_data[data][0]_i_8_n_0 ;
  wire \skd_data[data][10]_i_10_n_0 ;
  wire \skd_data[data][10]_i_11_n_0 ;
  wire \skd_data[data][10]_i_12_n_0 ;
  wire \skd_data[data][10]_i_2_n_0 ;
  wire \skd_data[data][10]_i_3_n_0 ;
  wire \skd_data[data][10]_i_4_n_0 ;
  wire \skd_data[data][10]_i_5_n_0 ;
  wire \skd_data[data][10]_i_6_n_0 ;
  wire \skd_data[data][10]_i_7_n_0 ;
  wire \skd_data[data][10]_i_9_n_0 ;
  wire \skd_data[data][11]_i_11_n_0 ;
  wire \skd_data[data][11]_i_12_n_0 ;
  wire \skd_data[data][11]_i_13_n_0 ;
  wire \skd_data[data][11]_i_14_n_0 ;
  wire \skd_data[data][11]_i_15_n_0 ;
  wire \skd_data[data][11]_i_17_n_0 ;
  wire \skd_data[data][11]_i_18_n_0 ;
  wire \skd_data[data][11]_i_19_n_0 ;
  wire \skd_data[data][11]_i_20_n_0 ;
  wire \skd_data[data][11]_i_21_n_0 ;
  wire \skd_data[data][11]_i_22_n_0 ;
  wire \skd_data[data][11]_i_23_n_0 ;
  wire \skd_data[data][11]_i_24_n_0 ;
  wire \skd_data[data][11]_i_25_n_0 ;
  wire \skd_data[data][11]_i_26_n_0 ;
  wire \skd_data[data][11]_i_27_n_0 ;
  wire \skd_data[data][11]_i_28_n_0 ;
  wire \skd_data[data][11]_i_29_n_0 ;
  wire \skd_data[data][11]_i_2_n_0 ;
  wire \skd_data[data][11]_i_30_n_0 ;
  wire \skd_data[data][11]_i_3_n_0 ;
  wire \skd_data[data][11]_i_4_n_0 ;
  wire \skd_data[data][11]_i_5_n_0 ;
  wire \skd_data[data][11]_i_6_n_0 ;
  wire \skd_data[data][11]_i_7_n_0 ;
  wire \skd_data[data][11]_i_8_n_0 ;
  wire \skd_data[data][12]_i_10_n_0 ;
  wire \skd_data[data][12]_i_11_n_0 ;
  wire \skd_data[data][12]_i_2_n_0 ;
  wire \skd_data[data][12]_i_3_n_0 ;
  wire \skd_data[data][12]_i_4_n_0 ;
  wire \skd_data[data][12]_i_5_n_0 ;
  wire \skd_data[data][12]_i_6_n_0 ;
  wire \skd_data[data][12]_i_7_n_0 ;
  wire \skd_data[data][12]_i_9_n_0 ;
  wire \skd_data[data][13]_i_10_n_0 ;
  wire \skd_data[data][13]_i_2_n_0 ;
  wire \skd_data[data][13]_i_3_n_0 ;
  wire \skd_data[data][13]_i_4_n_0 ;
  wire \skd_data[data][13]_i_5_n_0 ;
  wire \skd_data[data][13]_i_6_n_0 ;
  wire \skd_data[data][13]_i_7_n_0 ;
  wire \skd_data[data][13]_i_8_n_0 ;
  wire \skd_data[data][13]_i_9_n_0 ;
  wire \skd_data[data][14]_i_10_n_0 ;
  wire \skd_data[data][14]_i_11_n_0 ;
  wire \skd_data[data][14]_i_12_n_0 ;
  wire \skd_data[data][14]_i_2_n_0 ;
  wire \skd_data[data][14]_i_3_n_0 ;
  wire \skd_data[data][14]_i_4_n_0 ;
  wire \skd_data[data][14]_i_5_n_0 ;
  wire \skd_data[data][14]_i_6_n_0 ;
  wire \skd_data[data][14]_i_7_n_0 ;
  wire \skd_data[data][14]_i_8_n_0 ;
  wire \skd_data[data][14]_i_9_n_0 ;
  wire \skd_data[data][15]_i_11_n_0 ;
  wire \skd_data[data][15]_i_12_n_0 ;
  wire \skd_data[data][15]_i_13_n_0 ;
  wire \skd_data[data][15]_i_14_n_0 ;
  wire \skd_data[data][15]_i_15_n_0 ;
  wire \skd_data[data][15]_i_16_n_0 ;
  wire \skd_data[data][15]_i_17_n_0 ;
  wire \skd_data[data][15]_i_18_n_0 ;
  wire \skd_data[data][15]_i_19_n_0 ;
  wire \skd_data[data][15]_i_20_n_0 ;
  wire \skd_data[data][15]_i_21_n_0 ;
  wire \skd_data[data][15]_i_24_n_0 ;
  wire \skd_data[data][15]_i_25_n_0 ;
  wire \skd_data[data][15]_i_26_n_0 ;
  wire \skd_data[data][15]_i_27_n_0 ;
  wire \skd_data[data][15]_i_28_n_0 ;
  wire \skd_data[data][15]_i_29_n_0 ;
  wire \skd_data[data][15]_i_2_n_0 ;
  wire \skd_data[data][15]_i_30_n_0 ;
  wire \skd_data[data][15]_i_3_n_0 ;
  wire \skd_data[data][15]_i_4_n_0 ;
  wire \skd_data[data][15]_i_5_n_0 ;
  wire \skd_data[data][15]_i_6_n_0 ;
  wire \skd_data[data][15]_i_7_n_0 ;
  wire \skd_data[data][15]_i_9_n_0 ;
  wire \skd_data[data][16]_i_10_n_0 ;
  wire \skd_data[data][16]_i_11_n_0 ;
  wire \skd_data[data][16]_i_12_n_0 ;
  wire \skd_data[data][16]_i_13_n_0 ;
  wire \skd_data[data][16]_i_14_n_0 ;
  wire \skd_data[data][16]_i_15_n_0 ;
  wire \skd_data[data][16]_i_16_n_0 ;
  wire \skd_data[data][16]_i_2_n_0 ;
  wire \skd_data[data][16]_i_3_n_0 ;
  wire \skd_data[data][16]_i_4_n_0 ;
  wire \skd_data[data][16]_i_5_n_0 ;
  wire \skd_data[data][16]_i_6_n_0 ;
  wire \skd_data[data][16]_i_7_n_0 ;
  wire \skd_data[data][16]_i_8_n_0 ;
  wire \skd_data[data][16]_i_9_n_0 ;
  wire \skd_data[data][17]_i_10_n_0 ;
  wire \skd_data[data][17]_i_11_n_0 ;
  wire \skd_data[data][17]_i_12_n_0 ;
  wire \skd_data[data][17]_i_13_n_0 ;
  wire \skd_data[data][17]_i_14_n_0 ;
  wire \skd_data[data][17]_i_2_n_0 ;
  wire \skd_data[data][17]_i_3_n_0 ;
  wire \skd_data[data][17]_i_4_n_0 ;
  wire \skd_data[data][17]_i_5_n_0 ;
  wire \skd_data[data][17]_i_6_n_0 ;
  wire \skd_data[data][17]_i_7_n_0 ;
  wire \skd_data[data][17]_i_8_n_0 ;
  wire \skd_data[data][17]_i_9_n_0 ;
  wire \skd_data[data][18]_i_10_n_0 ;
  wire \skd_data[data][18]_i_11_n_0 ;
  wire \skd_data[data][18]_i_2_n_0 ;
  wire \skd_data[data][18]_i_3_n_0 ;
  wire \skd_data[data][18]_i_4_n_0 ;
  wire \skd_data[data][18]_i_5_n_0 ;
  wire \skd_data[data][18]_i_6_n_0 ;
  wire \skd_data[data][18]_i_7_n_0 ;
  wire \skd_data[data][18]_i_8_n_0 ;
  wire \skd_data[data][18]_i_9_n_0 ;
  wire \skd_data[data][19]_i_11_n_0 ;
  wire \skd_data[data][19]_i_12_n_0 ;
  wire \skd_data[data][19]_i_13_n_0 ;
  wire \skd_data[data][19]_i_14_n_0 ;
  wire \skd_data[data][19]_i_15_n_0 ;
  wire \skd_data[data][19]_i_16_n_0 ;
  wire \skd_data[data][19]_i_17_n_0 ;
  wire \skd_data[data][19]_i_18_n_0 ;
  wire \skd_data[data][19]_i_19_n_0 ;
  wire \skd_data[data][19]_i_20_n_0 ;
  wire \skd_data[data][19]_i_22_n_0 ;
  wire \skd_data[data][19]_i_23_n_0 ;
  wire \skd_data[data][19]_i_24_n_0 ;
  wire \skd_data[data][19]_i_25_n_0 ;
  wire \skd_data[data][19]_i_26_n_0 ;
  wire \skd_data[data][19]_i_2_n_0 ;
  wire \skd_data[data][19]_i_3_n_0 ;
  wire \skd_data[data][19]_i_4_n_0 ;
  wire \skd_data[data][19]_i_5_n_0 ;
  wire \skd_data[data][19]_i_6_n_0 ;
  wire \skd_data[data][19]_i_7_n_0 ;
  wire \skd_data[data][19]_i_9_n_0 ;
  wire \skd_data[data][1]_i_2__0_n_0 ;
  wire \skd_data[data][1]_i_2_n_0 ;
  wire \skd_data[data][1]_i_2_n_0_repN ;
  wire \skd_data[data][1]_i_3_n_0 ;
  wire \skd_data[data][1]_i_4_n_0 ;
  wire \skd_data[data][1]_i_5_n_0 ;
  wire \skd_data[data][1]_i_6_n_0 ;
  wire \skd_data[data][1]_i_8_n_0 ;
  wire \skd_data[data][20]_i_10_n_0 ;
  wire \skd_data[data][20]_i_11_n_0 ;
  wire \skd_data[data][20]_i_12_n_0 ;
  wire \skd_data[data][20]_i_2_n_0 ;
  wire \skd_data[data][20]_i_3_n_0 ;
  wire \skd_data[data][20]_i_4_n_0 ;
  wire \skd_data[data][20]_i_5_n_0 ;
  wire \skd_data[data][20]_i_6_n_0 ;
  wire \skd_data[data][20]_i_7_n_0 ;
  wire \skd_data[data][20]_i_8_n_0 ;
  wire \skd_data[data][20]_i_9_n_0 ;
  wire \skd_data[data][21]_i_10_n_0 ;
  wire \skd_data[data][21]_i_2_n_0 ;
  wire \skd_data[data][21]_i_3_n_0 ;
  wire \skd_data[data][21]_i_4_n_0 ;
  wire \skd_data[data][21]_i_5_n_0 ;
  wire \skd_data[data][21]_i_6_n_0 ;
  wire \skd_data[data][21]_i_7_n_0 ;
  wire \skd_data[data][21]_i_9_n_0 ;
  wire \skd_data[data][22]_i_10_n_0 ;
  wire \skd_data[data][22]_i_2_n_0 ;
  wire \skd_data[data][22]_i_3_n_0 ;
  wire \skd_data[data][22]_i_4_n_0 ;
  wire \skd_data[data][22]_i_5_n_0 ;
  wire \skd_data[data][22]_i_6_n_0 ;
  wire \skd_data[data][22]_i_7_n_0 ;
  wire \skd_data[data][22]_i_8_n_0 ;
  wire \skd_data[data][22]_i_9_n_0 ;
  wire \skd_data[data][23]_i_11_n_0 ;
  wire \skd_data[data][23]_i_12_n_0 ;
  wire \skd_data[data][23]_i_13_n_0 ;
  wire \skd_data[data][23]_i_14_n_0 ;
  wire \skd_data[data][23]_i_15_n_0 ;
  wire \skd_data[data][23]_i_16_n_0 ;
  wire \skd_data[data][23]_i_17_n_0 ;
  wire \skd_data[data][23]_i_18_n_0 ;
  wire \skd_data[data][23]_i_19_n_0 ;
  wire \skd_data[data][23]_i_20_n_0 ;
  wire \skd_data[data][23]_i_21_n_0 ;
  wire \skd_data[data][23]_i_22_n_0 ;
  wire \skd_data[data][23]_i_23_n_0 ;
  wire \skd_data[data][23]_i_24_n_0 ;
  wire \skd_data[data][23]_i_25_n_0 ;
  wire \skd_data[data][23]_i_26_n_0 ;
  wire \skd_data[data][23]_i_27_n_0 ;
  wire \skd_data[data][23]_i_2_n_0 ;
  wire \skd_data[data][23]_i_3_n_0 ;
  wire \skd_data[data][23]_i_4_n_0 ;
  wire \skd_data[data][23]_i_5_n_0 ;
  wire \skd_data[data][23]_i_6_n_0 ;
  wire \skd_data[data][23]_i_7_n_0 ;
  wire \skd_data[data][24]_i_10_n_0 ;
  wire \skd_data[data][24]_i_11_n_0 ;
  wire \skd_data[data][24]_i_2_n_0 ;
  wire \skd_data[data][24]_i_3_n_0 ;
  wire \skd_data[data][24]_i_4_n_0 ;
  wire \skd_data[data][24]_i_5_n_0 ;
  wire \skd_data[data][24]_i_6_n_0 ;
  wire \skd_data[data][24]_i_7_n_0 ;
  wire \skd_data[data][24]_i_9_n_0 ;
  wire \skd_data[data][25]_i_10_n_0 ;
  wire \skd_data[data][25]_i_2_n_0 ;
  wire \skd_data[data][25]_i_3_n_0 ;
  wire \skd_data[data][25]_i_4_n_0 ;
  wire \skd_data[data][25]_i_5_n_0 ;
  wire \skd_data[data][25]_i_6_n_0 ;
  wire \skd_data[data][25]_i_7_n_0 ;
  wire \skd_data[data][25]_i_9_n_0 ;
  wire \skd_data[data][26]_i_10_n_0 ;
  wire \skd_data[data][26]_i_2_n_0 ;
  wire \skd_data[data][26]_i_3_n_0 ;
  wire \skd_data[data][26]_i_4_n_0 ;
  wire \skd_data[data][26]_i_5_n_0 ;
  wire \skd_data[data][26]_i_6_n_0 ;
  wire \skd_data[data][26]_i_7_n_0 ;
  wire \skd_data[data][26]_i_8_n_0 ;
  wire \skd_data[data][26]_i_9_n_0 ;
  wire \skd_data[data][27]_i_11_n_0 ;
  wire \skd_data[data][27]_i_12_n_0 ;
  wire \skd_data[data][27]_i_15_n_0 ;
  wire \skd_data[data][27]_i_16_n_0 ;
  wire \skd_data[data][27]_i_17_n_0 ;
  wire \skd_data[data][27]_i_18_n_0 ;
  wire \skd_data[data][27]_i_19_n_0 ;
  wire \skd_data[data][27]_i_20_n_0 ;
  wire \skd_data[data][27]_i_21_n_0 ;
  wire \skd_data[data][27]_i_22_n_0 ;
  wire \skd_data[data][27]_i_23_n_0 ;
  wire \skd_data[data][27]_i_24_n_0 ;
  wire \skd_data[data][27]_i_25_n_0 ;
  wire \skd_data[data][27]_i_26_n_0 ;
  wire \skd_data[data][27]_i_2_n_0 ;
  wire \skd_data[data][27]_i_3_n_0 ;
  wire \skd_data[data][27]_i_4_n_0 ;
  wire \skd_data[data][27]_i_5_n_0 ;
  wire \skd_data[data][27]_i_6_n_0 ;
  wire \skd_data[data][27]_i_7_n_0 ;
  wire \skd_data[data][27]_i_8_n_0 ;
  wire \skd_data[data][28]_i_2_n_0 ;
  wire \skd_data[data][28]_i_3_n_0 ;
  wire \skd_data[data][28]_i_4_n_0 ;
  wire \skd_data[data][28]_i_5_n_0 ;
  wire \skd_data[data][28]_i_6_n_0 ;
  wire \skd_data[data][28]_i_7_n_0 ;
  wire \skd_data[data][28]_i_8_n_0 ;
  wire \skd_data[data][28]_i_9_n_0 ;
  wire \skd_data[data][29]_i_2_n_0 ;
  wire \skd_data[data][29]_i_3_n_0 ;
  wire \skd_data[data][29]_i_4_n_0 ;
  wire \skd_data[data][29]_i_5_n_0 ;
  wire \skd_data[data][29]_i_6_n_0 ;
  wire \skd_data[data][29]_i_7_n_0 ;
  wire \skd_data[data][29]_i_9_n_0 ;
  wire \skd_data[data][2]_i_10_n_0 ;
  wire \skd_data[data][2]_i_2__0_n_0 ;
  wire \skd_data[data][2]_i_2_n_0 ;
  wire \skd_data[data][2]_i_3_n_0 ;
  wire \skd_data[data][2]_i_4_n_0 ;
  wire \skd_data[data][2]_i_5_n_0 ;
  wire \skd_data[data][2]_i_6_n_0 ;
  wire \skd_data[data][2]_i_7_n_0 ;
  wire \skd_data[data][2]_i_9_n_0 ;
  wire \skd_data[data][30]_i_10_n_0 ;
  wire \skd_data[data][30]_i_11_n_0 ;
  wire \skd_data[data][30]_i_13_n_0 ;
  wire \skd_data[data][30]_i_15_n_0 ;
  wire \skd_data[data][30]_i_16_n_0 ;
  wire \skd_data[data][30]_i_17_n_0 ;
  wire \skd_data[data][30]_i_18_n_0 ;
  wire \skd_data[data][30]_i_2_n_0 ;
  wire \skd_data[data][30]_i_3_n_0 ;
  wire \skd_data[data][30]_i_4_n_0 ;
  wire \skd_data[data][30]_i_5_n_0 ;
  wire \skd_data[data][30]_i_6_n_0 ;
  wire \skd_data[data][30]_i_7_n_0 ;
  wire \skd_data[data][30]_i_8_n_0 ;
  wire \skd_data[data][30]_i_9_n_0 ;
  wire \skd_data[data][31]_i_10_n_0 ;
  wire \skd_data[data][31]_i_11_n_0 ;
  wire \skd_data[data][31]_i_12_n_0 ;
  wire \skd_data[data][31]_i_13_n_0 ;
  wire \skd_data[data][31]_i_13_n_0_repN ;
  wire \skd_data[data][31]_i_14_n_0 ;
  wire \skd_data[data][31]_i_15_n_0 ;
  wire \skd_data[data][31]_i_17_n_0 ;
  wire \skd_data[data][31]_i_19_n_0 ;
  wire \skd_data[data][31]_i_20_n_0 ;
  wire \skd_data[data][31]_i_21_n_0 ;
  wire \skd_data[data][31]_i_22_n_0 ;
  wire \skd_data[data][31]_i_23_n_0 ;
  wire \skd_data[data][31]_i_24_n_0 ;
  wire \skd_data[data][31]_i_25_n_0 ;
  wire \skd_data[data][31]_i_26_n_0 ;
  wire \skd_data[data][31]_i_27_n_0 ;
  wire \skd_data[data][31]_i_28_n_0 ;
  wire \skd_data[data][31]_i_29_n_0 ;
  wire \skd_data[data][31]_i_2_n_0 ;
  wire \skd_data[data][31]_i_30_n_0 ;
  wire \skd_data[data][31]_i_31_n_0 ;
  wire \skd_data[data][31]_i_32_n_0 ;
  wire \skd_data[data][31]_i_33_n_0 ;
  wire \skd_data[data][31]_i_34_n_0 ;
  wire \skd_data[data][31]_i_35_n_0 ;
  wire \skd_data[data][31]_i_36_n_0 ;
  wire \skd_data[data][31]_i_37_n_0 ;
  wire \skd_data[data][31]_i_39_n_0 ;
  wire \skd_data[data][31]_i_3__0_n_0 ;
  wire \skd_data[data][31]_i_3_n_0 ;
  wire \skd_data[data][31]_i_40_n_0 ;
  wire \skd_data[data][31]_i_41_n_0 ;
  wire \skd_data[data][31]_i_42_n_0 ;
  wire \skd_data[data][31]_i_4_n_0 ;
  wire \skd_data[data][31]_i_6_n_0 ;
  wire \skd_data[data][31]_i_7_n_0 ;
  wire \skd_data[data][31]_i_8_n_0 ;
  wire \skd_data[data][31]_i_9_n_0 ;
  wire \skd_data[data][3]_i_11_n_0 ;
  wire \skd_data[data][3]_i_13_n_0 ;
  wire \skd_data[data][3]_i_14_n_0 ;
  wire \skd_data[data][3]_i_15_n_0 ;
  wire \skd_data[data][3]_i_16_n_0 ;
  wire \skd_data[data][3]_i_17_n_0 ;
  wire \skd_data[data][3]_i_18_n_0 ;
  wire \skd_data[data][3]_i_19_n_0 ;
  wire \skd_data[data][3]_i_20_n_0 ;
  wire \skd_data[data][3]_i_21_n_0 ;
  wire \skd_data[data][3]_i_22_n_0 ;
  wire \skd_data[data][3]_i_23_n_0 ;
  wire \skd_data[data][3]_i_24_n_0 ;
  wire \skd_data[data][3]_i_25_n_0 ;
  wire \skd_data[data][3]_i_26_n_0 ;
  wire \skd_data[data][3]_i_27_n_0 ;
  wire \skd_data[data][3]_i_28_n_0 ;
  wire \skd_data[data][3]_i_2__0_n_0 ;
  wire \skd_data[data][3]_i_2_n_0 ;
  wire \skd_data[data][3]_i_3_n_0 ;
  wire \skd_data[data][3]_i_4_n_0 ;
  wire \skd_data[data][3]_i_5_n_0 ;
  wire \skd_data[data][3]_i_6_n_0 ;
  wire \skd_data[data][3]_i_7_n_0 ;
  wire \skd_data[data][4]_i_2__0_n_0 ;
  wire \skd_data[data][4]_i_2_n_0 ;
  wire \skd_data[data][4]_i_3_n_0 ;
  wire \skd_data[data][4]_i_4_n_0 ;
  wire \skd_data[data][4]_i_5_n_0 ;
  wire \skd_data[data][4]_i_6_n_0 ;
  wire \skd_data[data][4]_i_7_n_0 ;
  wire \skd_data[data][4]_i_9_n_0 ;
  wire \skd_data[data][5]_i_2__0_n_0 ;
  wire \skd_data[data][5]_i_2_n_0 ;
  wire \skd_data[data][5]_i_3_n_0 ;
  wire \skd_data[data][5]_i_4_n_0 ;
  wire \skd_data[data][5]_i_5_n_0 ;
  wire \skd_data[data][5]_i_6_n_0 ;
  wire \skd_data[data][5]_i_7_n_0 ;
  wire \skd_data[data][5]_i_9_n_0 ;
  wire \skd_data[data][6]_i_2__0_n_0 ;
  wire \skd_data[data][6]_i_2_n_0 ;
  wire \skd_data[data][6]_i_3_n_0 ;
  wire \skd_data[data][6]_i_4_n_0 ;
  wire \skd_data[data][6]_i_5_n_0 ;
  wire \skd_data[data][6]_i_6_n_0 ;
  wire \skd_data[data][6]_i_7_n_0 ;
  wire \skd_data[data][6]_i_9_n_0 ;
  wire \skd_data[data][7]_i_11_n_0 ;
  wire \skd_data[data][7]_i_12_n_0 ;
  wire \skd_data[data][7]_i_13_n_0 ;
  wire \skd_data[data][7]_i_14_n_0 ;
  wire \skd_data[data][7]_i_15_n_0 ;
  wire \skd_data[data][7]_i_16_n_0 ;
  wire \skd_data[data][7]_i_17_n_0 ;
  wire \skd_data[data][7]_i_18_n_0 ;
  wire \skd_data[data][7]_i_19_n_0 ;
  wire \skd_data[data][7]_i_20_n_0 ;
  wire \skd_data[data][7]_i_21_n_0 ;
  wire \skd_data[data][7]_i_22_n_0 ;
  wire \skd_data[data][7]_i_23_n_0 ;
  wire \skd_data[data][7]_i_24_n_0 ;
  wire \skd_data[data][7]_i_25_n_0 ;
  wire \skd_data[data][7]_i_26_n_0 ;
  wire \skd_data[data][7]_i_27_n_0 ;
  wire \skd_data[data][7]_i_28_n_0 ;
  wire \skd_data[data][7]_i_2_n_0 ;
  wire \skd_data[data][7]_i_3__0_n_0 ;
  wire \skd_data[data][7]_i_3_n_0 ;
  wire \skd_data[data][7]_i_4_n_0 ;
  wire \skd_data[data][7]_i_5_n_0 ;
  wire \skd_data[data][7]_i_6_n_0 ;
  wire \skd_data[data][7]_i_7_n_0 ;
  wire \skd_data[data][8]_i_10_n_0 ;
  wire \skd_data[data][8]_i_2_n_0 ;
  wire \skd_data[data][8]_i_3_n_0 ;
  wire \skd_data[data][8]_i_4_n_0 ;
  wire \skd_data[data][8]_i_5_n_0 ;
  wire \skd_data[data][8]_i_6_n_0 ;
  wire \skd_data[data][8]_i_7_n_0 ;
  wire \skd_data[data][8]_i_9_n_0 ;
  wire \skd_data[data][9]_i_10_n_0 ;
  wire \skd_data[data][9]_i_2_n_0 ;
  wire \skd_data[data][9]_i_3_n_0 ;
  wire \skd_data[data][9]_i_4_n_0 ;
  wire \skd_data[data][9]_i_5_n_0 ;
  wire \skd_data[data][9]_i_6_n_0 ;
  wire \skd_data[data][9]_i_7_n_0 ;
  wire \skd_data[data][9]_i_9_n_0 ;
  wire \skd_data[rd][1]_i_2_n_0 ;
  wire \skd_data[rd][1]_i_3_n_0 ;
  wire \skd_data[rd][1]_i_3_n_0_retime ;
  wire \skd_data[rd][1]_i_4_n_0 ;
  wire \skd_data[rd][1]_i_4_n_0_retime ;
  wire \skd_data[rd][1]_i_5_n_0 ;
  wire \skd_data[rd][1]_i_5_n_0_repN ;
  wire \skd_data[rd][4]_i_1__0_n_0 ;
  wire \skd_data[rd][4]_i_1__1_n_0 ;
  wire \skd_data[rd][4]_i_1__2_n_0 ;
  wire \skd_data[rd][4]_i_1_n_0 ;
  wire \skd_data[rd][4]_i_3_n_0 ;
  wire \skd_data[rd][4]_i_4_n_0 ;
  wire \skd_data[rd][4]_i_5_n_0 ;
  wire \skd_data[rd][4]_i_6_n_0 ;
  wire \skd_data_reg[data][11]_i_10_n_0 ;
  wire \skd_data_reg[data][11]_i_10_n_1 ;
  wire \skd_data_reg[data][11]_i_10_n_2 ;
  wire \skd_data_reg[data][11]_i_10_n_3 ;
  wire \skd_data_reg[data][11]_i_9_n_0 ;
  wire \skd_data_reg[data][11]_i_9_n_1 ;
  wire \skd_data_reg[data][11]_i_9_n_2 ;
  wire \skd_data_reg[data][11]_i_9_n_3 ;
  wire \skd_data_reg[data][15]_i_10_n_0 ;
  wire \skd_data_reg[data][15]_i_10_n_1 ;
  wire \skd_data_reg[data][15]_i_10_n_2 ;
  wire \skd_data_reg[data][15]_i_10_n_3 ;
  wire \skd_data_reg[data][15]_i_8_n_0 ;
  wire \skd_data_reg[data][15]_i_8_n_1 ;
  wire \skd_data_reg[data][15]_i_8_n_2 ;
  wire \skd_data_reg[data][15]_i_8_n_3 ;
  wire \skd_data_reg[data][19]_i_10_n_0 ;
  wire \skd_data_reg[data][19]_i_10_n_1 ;
  wire \skd_data_reg[data][19]_i_10_n_2 ;
  wire \skd_data_reg[data][19]_i_10_n_3 ;
  wire \skd_data_reg[data][19]_i_8_n_0 ;
  wire \skd_data_reg[data][19]_i_8_n_1 ;
  wire \skd_data_reg[data][19]_i_8_n_2 ;
  wire \skd_data_reg[data][19]_i_8_n_3 ;
  wire \skd_data_reg[data][23]_i_10_n_0 ;
  wire \skd_data_reg[data][23]_i_10_n_1 ;
  wire \skd_data_reg[data][23]_i_10_n_2 ;
  wire \skd_data_reg[data][23]_i_10_n_3 ;
  wire \skd_data_reg[data][23]_i_9_n_0 ;
  wire \skd_data_reg[data][23]_i_9_n_1 ;
  wire \skd_data_reg[data][23]_i_9_n_2 ;
  wire \skd_data_reg[data][23]_i_9_n_3 ;
  wire \skd_data_reg[data][27]_i_10_n_0 ;
  wire \skd_data_reg[data][27]_i_10_n_1 ;
  wire \skd_data_reg[data][27]_i_10_n_2 ;
  wire \skd_data_reg[data][27]_i_10_n_3 ;
  wire \skd_data_reg[data][27]_i_9_n_0 ;
  wire \skd_data_reg[data][27]_i_9_n_1 ;
  wire \skd_data_reg[data][27]_i_9_n_2 ;
  wire \skd_data_reg[data][27]_i_9_n_3 ;
  wire \skd_data_reg[data][31]_i_16_n_1 ;
  wire \skd_data_reg[data][31]_i_16_n_2 ;
  wire \skd_data_reg[data][31]_i_16_n_3 ;
  wire \skd_data_reg[data][31]_i_18_n_1 ;
  wire \skd_data_reg[data][31]_i_18_n_2 ;
  wire \skd_data_reg[data][31]_i_18_n_3 ;
  wire \skd_data_reg[data][3]_i_10_n_0 ;
  wire \skd_data_reg[data][3]_i_10_n_1 ;
  wire \skd_data_reg[data][3]_i_10_n_2 ;
  wire \skd_data_reg[data][3]_i_10_n_3 ;
  wire \skd_data_reg[data][3]_i_9_n_0 ;
  wire \skd_data_reg[data][3]_i_9_n_1 ;
  wire \skd_data_reg[data][3]_i_9_n_2 ;
  wire \skd_data_reg[data][3]_i_9_n_3 ;
  wire \skd_data_reg[data][7]_i_10_n_0 ;
  wire \skd_data_reg[data][7]_i_10_n_1 ;
  wire \skd_data_reg[data][7]_i_10_n_2 ;
  wire \skd_data_reg[data][7]_i_10_n_3 ;
  wire \skd_data_reg[data][7]_i_9_n_0 ;
  wire \skd_data_reg[data][7]_i_9_n_1 ;
  wire \skd_data_reg[data][7]_i_9_n_2 ;
  wire \skd_data_reg[data][7]_i_9_n_3 ;
  wire skd_valid_i_1__0_n_0;
  wire skd_valid_i_1__1_n_0;
  wire skd_valid_i_1__2_n_0;
  wire skd_valid_i_1__3_n_0;
  wire skd_valid_i_1_n_0;
  wire \tx_data_q[0]_i_2_n_0 ;
  wire \tx_data_q[1]_i_2_n_0 ;
  wire \tx_data_q[2]_i_2_n_0 ;
  wire \tx_data_q[3]_i_2_n_0 ;
  wire \tx_data_q[4]_i_2_n_0 ;
  wire \tx_data_q[5]_i_2_n_0 ;
  wire \tx_data_q[6]_i_2_n_0 ;
  wire \tx_data_q[7]_i_5_n_0 ;
  wire \tx_data_q[7]_i_6_n_0 ;
  wire \tx_data_q[7]_i_7_n_0 ;
  wire \tx_data_q[7]_i_8_n_0 ;
  wire tx_on_q_i_1_n_0;
  wire tx_on_q_i_2_n_0;
  wire tx_start_q_i_1_n_0;
  wire txd;
  wire txd_OBUF;
  wire txd_OBUF_inst_i_2_n_0;
  wire txd_OBUF_inst_i_3_n_0;
  wire \u_async_receiver/Filter_cnt[0]_i_1_n_0 ;
  wire \u_async_receiver/Filter_cnt[1]_i_1_n_0 ;
  wire \u_async_receiver/OversamplingCnt[0]_i_1_n_0 ;
  wire \u_async_receiver/OversamplingCnt[1]_i_1_n_0 ;
  wire \u_async_receiver/OversamplingCnt[2]_i_1_n_0 ;
  wire \u_async_receiver/RxD_sync[1]_i_1_n_0 ;
  wire [3:0]NLW_IFU_inst_reg_0_63_21_23_i_6_CO_UNCONNECTED;
  wire [3:0]\NLW_redirect_data_q_reg[real_PC][16]_i_3_CO_UNCONNECTED ;
  wire [3:0]\NLW_req_addr_reg[10]_i_2_CO_UNCONNECTED ;

  LUT6 #(
    .INIT(64'hFF800000007FFFFF)) 
    \Acc[10]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [6]),
        .I1(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc__0 [7]),
        .I3(\CPU/u_urt/Acc__0 [8]),
        .I4(\CPU/u_urt/Acc__0 [9]),
        .I5(\CPU/u_urt/Acc__0 [10]),
        .O(\Acc[10]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair144" *) 
  LUT2 #(
    .INIT(4'h9)) 
    \Acc[11]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc__0 [11]),
        .O(\Acc[11]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair96" *) 
  LUT3 #(
    .INIT(8'h78)) 
    \Acc[3]_i_1 
       (.I0(\CPU/u_urt/Acc [2]),
        .I1(\CPU/u_urt/Acc [1]),
        .I2(\CPU/u_urt/Acc [3]),
        .O(\Acc[3]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair71" *) 
  LUT5 #(
    .INIT(32'h80007FFF)) 
    \Acc[4]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [2]),
        .I1(\CPU/u_urt/Acc__0 [0]),
        .I2(\CPU/u_urt/Acc__0 [1]),
        .I3(\CPU/u_urt/Acc__0 [3]),
        .I4(\CPU/u_urt/Acc__0 [4]),
        .O(\Acc[4]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair51" *) 
  LUT4 #(
    .INIT(16'h807F)) 
    \Acc[8]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [6]),
        .I1(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc__0 [7]),
        .I3(\CPU/u_urt/Acc__0 [8]),
        .O(\Acc[8]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][10] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [10]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][10] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][11] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [11]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][11] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][12] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [12]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][12] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][13] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [13]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][13] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][14] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [14]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][14] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][15] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [15]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][15] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][16] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [16]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][16] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][17] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [17]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][17] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][18] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [18]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][18] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][19] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [19]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][19] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][20] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [20]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][20] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][21] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [21]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][21] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][22] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [22]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][22] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][2] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [2]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][2] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][3] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [3]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][3] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][4] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [4]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][4] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][5] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [5]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][5] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][6] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [6]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][6] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][7] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [7]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][7] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][8] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [8]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][8] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_data_q_reg[real_PC][9] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_data[real_PC] [9]),
        .Q(\CPU/redirect_data_q_reg[real_PC_n_0_][9] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/redirect_valid_q_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/isu_redirect_valid ),
        .Q(\CPU/redirect_valid_q ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[10] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [10]),
        .Q(base_ram_addr_OBUF[8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[11] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [11]),
        .Q(base_ram_addr_OBUF[9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[12] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [12]),
        .Q(base_ram_addr_OBUF[10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[13] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [13]),
        .Q(base_ram_addr_OBUF[11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[14] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [14]),
        .Q(base_ram_addr_OBUF[12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[15] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [15]),
        .Q(base_ram_addr_OBUF[13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[16] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [16]),
        .Q(base_ram_addr_OBUF[14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[17] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [17]),
        .Q(base_ram_addr_OBUF[15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[18] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [18]),
        .Q(base_ram_addr_OBUF[16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[19] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [19]),
        .Q(base_ram_addr_OBUF[17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[20] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [20]),
        .Q(base_ram_addr_OBUF[18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[21] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [21]),
        .Q(base_ram_addr_OBUF[19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[2] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [2]),
        .Q(base_ram_addr_OBUF[0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[3] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [3]),
        .Q(base_ram_addr_OBUF[1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[4] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [4]),
        .Q(base_ram_addr_OBUF[2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[5] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [5]),
        .Q(base_ram_addr_OBUF[3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[6] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [6]),
        .Q(base_ram_addr_OBUF[4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[7] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [7]),
        .Q(base_ram_addr_OBUF[5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[8] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [8]),
        .Q(base_ram_addr_OBUF[6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_addr_reg[9] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/u_bse_ram/REQ_RAM_data[addr] [9]),
        .Q(base_ram_addr_OBUF[7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_cntr_reg[0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\req_cntr[0]_i_1_n_0 ),
        .Q(\CPU/u_bse_ram/req_cntr_reg_n_0_[0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_cntr_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\req_cntr[1]_i_1_n_0 ),
        .Q(\CPU/u_bse_ram/req_valid6 ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_extra_reg[0] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[extra] [0]),
        .Q(\CPU/bse_isu_mem_data[extra] [0]),
        .R(\req_strb[3]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_extra_reg[1] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[extra] [1]),
        .Q(\CPU/bse_isu_mem_data[extra] [1]),
        .R(\req_strb[3]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_extra_reg[2] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[extra] [2]),
        .Q(\CPU/bse_isu_mem_data[extra] [2]),
        .R(\req_strb[3]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_extra_reg[3] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[extra] [3]),
        .Q(\CPU/bse_isu_mem_data[extra] [3]),
        .R(\req_strb[3]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_extra_reg[4] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[extra] [4]),
        .Q(\CPU/bse_isu_mem_data[extra] [4]),
        .R(\req_strb[3]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_src_reg 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_valid ),
        .Q(\CPU/u_bse_ram/req_src ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_bse_ram/req_strb_reg[0] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[strb] [0]),
        .Q(base_ram_strb[0]),
        .S(\req_strb[3]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_bse_ram/req_strb_reg[1] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[strb] [1]),
        .Q(base_ram_strb[1]),
        .S(\req_strb[3]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_bse_ram/req_strb_reg[2] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[strb] [2]),
        .Q(base_ram_strb[2]),
        .S(\req_strb[3]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_bse_ram/req_strb_reg[3] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\CPU/isu_bse_req_data[strb] [3]),
        .Q(base_ram_strb[3]),
        .S(\req_strb[3]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_bse_ram/nxt_valid ),
        .Q(base_ram_valid),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[0] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[0]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[10] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[10]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[11] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[11]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[12] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[12]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[13] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[13]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[14] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[14]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[15] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[15]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[16] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[16]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[17] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[17]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[18] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[18]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[19] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[19]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[1] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[1]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[20] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[20]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[21] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[21]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[22] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[22]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[23] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[23]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[24] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[24]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[25] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[25]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[26] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[26]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[27] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[27]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[28] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[28]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[29] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[29]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[2] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[2]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[30] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[30]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[31] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[31]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[3] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[3]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[4] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[4]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[5] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[5]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[6] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[6]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[7] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[7]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[8] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[8]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_bse_ram/req_wdata_reg[9] 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(\req_wdata[9]_i_1__0_n_0 ),
        .Q(base_ram_data_OBUF[9]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_bse_ram/req_wen_reg 
       (.C(clk),
        .CE(req_src_i_1_n_0),
        .D(req_wen_i_1_n_0),
        .Q(\base_ram_data_TRI[0] ),
        .S(\req_strb[3]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[10] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [10]),
        .Q(ext_ram_addr_OBUF[8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[11] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [11]),
        .Q(ext_ram_addr_OBUF[9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[12] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [12]),
        .Q(ext_ram_addr_OBUF[10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[13] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [13]),
        .Q(ext_ram_addr_OBUF[11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[14] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [14]),
        .Q(ext_ram_addr_OBUF[12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[15] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [15]),
        .Q(ext_ram_addr_OBUF[13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[16] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [16]),
        .Q(ext_ram_addr_OBUF[14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[17] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [17]),
        .Q(ext_ram_addr_OBUF[15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[18] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [18]),
        .Q(ext_ram_addr_OBUF[16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[19] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [19]),
        .Q(ext_ram_addr_OBUF[17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[20] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [20]),
        .Q(ext_ram_addr_OBUF[18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[21] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [21]),
        .Q(ext_ram_addr_OBUF[19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[2] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [2]),
        .Q(ext_ram_addr_OBUF[0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[3] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [3]),
        .Q(ext_ram_addr_OBUF[1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[4] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [4]),
        .Q(ext_ram_addr_OBUF[2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[5] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [5]),
        .Q(ext_ram_addr_OBUF[3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[6] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [6]),
        .Q(ext_ram_addr_OBUF[4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[7] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [7]),
        .Q(ext_ram_addr_OBUF[5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[8] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [8]),
        .Q(ext_ram_addr_OBUF[6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_addr_reg[9] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/u_ext_ram/REQ_RAM_data[addr] [9]),
        .Q(ext_ram_addr_OBUF[7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_cntr_reg[0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\req_cntr[0]_i_1__0_n_0 ),
        .Q(\CPU/u_ext_ram/req_cntr_reg_n_0_[0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_cntr_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\req_cntr[1]_i_1__0_n_0 ),
        .Q(\CPU/u_ext_ram/req_valid6 ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_extra_reg[0] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[extra] [0]),
        .Q(\CPU/ext_isu_mem_data[extra] [0]),
        .R(\req_strb[3]_i_1__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_extra_reg[1] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[extra] [1]),
        .Q(\CPU/ext_isu_mem_data[extra] [1]),
        .R(\req_strb[3]_i_1__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_extra_reg[2] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[extra] [2]),
        .Q(\CPU/ext_isu_mem_data[extra] [2]),
        .R(\req_strb[3]_i_1__0_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_extra_reg[3] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[extra] [3]),
        .Q(\CPU/ext_isu_mem_data[extra] [3]),
        .R(\req_strb[3]_i_1__0_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_extra_reg[4] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[extra] [4]),
        .Q(\CPU/ext_isu_mem_data[extra] [4]),
        .R(\req_strb[3]_i_1__0_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_src_reg 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_ext_req_valid ),
        .Q(\CPU/u_ext_ram/req_src ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_ext_ram/req_strb_reg[0] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[strb] [0]),
        .Q(ext_ram_strb[0]),
        .S(\req_strb[3]_i_1__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_ext_ram/req_strb_reg[1] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[strb] [1]),
        .Q(ext_ram_strb[1]),
        .S(\req_strb[3]_i_1__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_ext_ram/req_strb_reg[2] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[strb] [2]),
        .Q(ext_ram_strb[2]),
        .S(\req_strb[3]_i_1__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_ext_ram/req_strb_reg[3] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\CPU/isu_bse_req_data[strb] [3]),
        .Q(ext_ram_strb[3]),
        .S(\req_strb[3]_i_1__0_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ext_ram/nxt_valid ),
        .Q(ext_ram_valid),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[0] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[0]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[10] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[10]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[11] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[11]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[12] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[12]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[13] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[13]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[14] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[14]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[15] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[15]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[16] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[16]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[17] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[17]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[18] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[18]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[19] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[19]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[1] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[1]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[20] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[20]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[21] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[21]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[22] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[22]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[23] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[23]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[24] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[24]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[25] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[25]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[26] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[26]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[27] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[27]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[28] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[28]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[29] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[29]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[2] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[2]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[30] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[30]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[31] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[31]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[3] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[3]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[4] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[4]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[5] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[5]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[6] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[6]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[7] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[7]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[8] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[8]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ext_ram/req_wdata_reg[9] 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(\req_wdata[9]_i_1_n_0 ),
        .Q(ext_ram_data_OBUF[9]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_ext_ram/req_wen_reg 
       (.C(clk),
        .CE(req_src_i_1__0_n_0),
        .D(req_wen_i_1_n_0),
        .Q(\ext_ram_data_TRI[0] ),
        .S(\req_strb[3]_i_1__0_n_0 ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_0_2" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "0" *) 
  (* ram_slice_end = "2" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_0_2 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [0]),
        .DIB(\CPU/u_ifu/inst_cmp [1]),
        .DIC(\CPU/u_ifu/inst_cmp [2]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [0]),
        .DOB(\CPU/ifu_isu_core_data[inst] [1]),
        .DOC(\CPU/ifu_isu_core_data[inst] [2]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_12_14" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "12" *) 
  (* ram_slice_end = "14" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_12_14 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [12]),
        .DIB(\CPU/u_ifu/inst_cmp [13]),
        .DIC(\CPU/u_ifu/inst_cmp [14]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [12]),
        .DOB(\CPU/ifu_isu_core_data[inst] [13]),
        .DOC(\CPU/ifu_isu_core_data[inst] [14]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_15_17" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "15" *) 
  (* ram_slice_end = "17" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_15_17 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [15]),
        .DIB(\CPU/u_ifu/inst_cmp [16]),
        .DIC(\CPU/u_ifu/inst_cmp [17]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [15]),
        .DOB(\CPU/ifu_isu_core_data[inst] [16]),
        .DOC(\CPU/ifu_isu_core_data[inst] [17]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_18_20" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "18" *) 
  (* ram_slice_end = "20" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_18_20 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [18]),
        .DIB(\CPU/u_ifu/inst_cmp [19]),
        .DIC(\CPU/u_ifu/inst_cmp [20]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [18]),
        .DOB(\CPU/ifu_isu_core_data[inst] [19]),
        .DOC(\CPU/ifu_isu_core_data[inst] [20]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_21_23" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "21" *) 
  (* ram_slice_end = "23" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_21_23 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [21]),
        .DIB(\CPU/u_ifu/inst_cmp [22]),
        .DIC(\CPU/u_ifu/inst_cmp [23]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [21]),
        .DOB(\CPU/ifu_isu_core_data[inst] [22]),
        .DOC(\CPU/ifu_isu_core_data[inst] [23]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_24_26" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "24" *) 
  (* ram_slice_end = "26" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_24_26 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [24]),
        .DIB(\CPU/u_ifu/inst_cmp [25]),
        .DIC(\CPU/u_ifu/inst_cmp [26]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [24]),
        .DOB(\CPU/ifu_isu_core_data[inst] [25]),
        .DOC(\CPU/ifu_isu_core_data[inst] [26]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_27_28" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "27" *) 
  (* ram_slice_end = "28" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_27_28 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [27]),
        .DIB(\CPU/u_ifu/inst_cmp [28]),
        .DIC(\<const0> ),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [27]),
        .DOB(\CPU/ifu_isu_core_data[inst] [28]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_3_5" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "3" *) 
  (* ram_slice_end = "5" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_3_5 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [3]),
        .DIB(\CPU/u_ifu/inst_cmp [4]),
        .DIC(\CPU/u_ifu/inst_cmp [5]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [3]),
        .DOB(\CPU/ifu_isu_core_data[inst] [4]),
        .DOC(\CPU/ifu_isu_core_data[inst] [5]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_6_8" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "6" *) 
  (* ram_slice_end = "8" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_6_8 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [6]),
        .DIB(\CPU/u_ifu/inst_cmp [7]),
        .DIC(\CPU/u_ifu/inst_cmp [8]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [6]),
        .DOB(\CPU/ifu_isu_core_data[inst] [7]),
        .DOC(\CPU/ifu_isu_core_data[inst] [8]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "1856" *) 
  (* RTL_RAM_NAME = "IFU_inst_reg_0_63_9_11" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "63" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "9" *) 
  (* ram_slice_end = "11" *) 
  RAM64M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_ifu/IFU_inst_reg_0_63_9_11 
       (.ADDRA(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRB(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRC(\CPU/ifu_isu_core_data[PC] [7:2]),
        .ADDRD({\CPU/ifu_bse_req_data[addr] [7],\CPU/u_ifu/reg_rsp_off_reg }),
        .DIA(\CPU/u_ifu/inst_cmp [9]),
        .DIB(\CPU/u_ifu/inst_cmp [10]),
        .DIC(\CPU/u_ifu/inst_cmp [11]),
        .DID(\<const0> ),
        .DOA(\CPU/ifu_isu_core_data[inst] [9]),
        .DOB(\CPU/ifu_isu_core_data[inst] [10]),
        .DOC(\CPU/ifu_isu_core_data[inst] [11]),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* RTL_RAM_BITS = "4" *) 
  (* RTL_RAM_NAME = "IFU_tag_reg" *) 
  (* RTL_RAM_TYPE = "RAM_TDP" *) 
  (* XILINX_LEGACY_PRIM = "RAM16X1D" *) 
  (* XILINX_TRANSFORM_PINMAP = "GND:DPRA4,A4" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "1" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "0" *) 
  (* ram_slice_end = "0" *) 
  RAM32X1D #(
    .INIT(32'h00000000)) 
    \CPU/u_ifu/IFU_tag_reg_0_1_0_0 
       (.A0(\CPU/ifu_bse_req_data[addr] [7]),
        .A1(\<const0> ),
        .A2(\<const0> ),
        .A3(\<const0> ),
        .A4(GND_2),
        .D(\CPU/ifu_bse_req_data[addr] [8]),
        .DPO(\CPU/u_ifu/IFU_valid6 [0]),
        .DPRA0(\CPU/ifu_isu_core_data[PC] [7]),
        .DPRA1(\<const0> ),
        .DPRA2(\<const0> ),
        .DPRA3(\<const0> ),
        .DPRA4(GND_2),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  (* RTL_RAM_BITS = "4" *) 
  (* RTL_RAM_NAME = "IFU_tag_reg" *) 
  (* RTL_RAM_TYPE = "RAM_TDP" *) 
  (* XILINX_LEGACY_PRIM = "RAM16X1D" *) 
  (* XILINX_TRANSFORM_PINMAP = "GND:DPRA4,A4" *) 
  (* ram_addr_begin = "0" *) 
  (* ram_addr_end = "1" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "1" *) 
  (* ram_slice_end = "1" *) 
  RAM32X1D #(
    .INIT(32'h00000000)) 
    \CPU/u_ifu/IFU_tag_reg_0_1_1_1 
       (.A0(\CPU/ifu_bse_req_data[addr] [7]),
        .A1(\<const0> ),
        .A2(\<const0> ),
        .A3(\<const0> ),
        .A4(GND_2),
        .D(\CPU/ifu_bse_req_data[addr] [9]),
        .DPO(\CPU/u_ifu/IFU_valid6 [1]),
        .DPRA0(\CPU/ifu_isu_core_data[PC] [7]),
        .DPRA1(\<const0> ),
        .DPRA2(\<const0> ),
        .DPRA3(\<const0> ),
        .DPRA4(GND_2),
        .WCLK(clk),
        .WE(IFU_inst_reg_0_63_0_2_i_4_n_0));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[10] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [10]),
        .Q(\CPU/ifu_bse_req_data[addr] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[11] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [11]),
        .Q(\CPU/ifu_bse_req_data[addr] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[12] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [12]),
        .Q(\CPU/ifu_bse_req_data[addr] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[13] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [13]),
        .Q(\CPU/ifu_bse_req_data[addr] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[14] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [14]),
        .Q(\CPU/ifu_bse_req_data[addr] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[15] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [15]),
        .Q(\CPU/ifu_bse_req_data[addr] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[16] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [16]),
        .Q(\CPU/ifu_bse_req_data[addr] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[17] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [17]),
        .Q(\CPU/ifu_bse_req_data[addr] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[18] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [18]),
        .Q(\CPU/ifu_bse_req_data[addr] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[19] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [19]),
        .Q(\CPU/ifu_bse_req_data[addr] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[20] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [20]),
        .Q(\CPU/ifu_bse_req_data[addr] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[21] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [21]),
        .Q(\CPU/ifu_bse_req_data[addr] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[22] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [22]),
        .Q(\CPU/u_ifu/p_0_in4_in ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[7] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [7]),
        .Q(\CPU/ifu_bse_req_data[addr] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[8] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [8]),
        .Q(\CPU/ifu_bse_req_data[addr] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_tip_reg[9] 
       (.C(clk),
        .CE(\CPU/u_ifu/IFU_tip ),
        .D(\CPU/ifu_isu_core_data[PC] [9]),
        .Q(\CPU/ifu_bse_req_data[addr] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_valid_reg[0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\IFU_valid[0]_i_1_n_0 ),
        .Q(\CPU/u_ifu/IFU_valid__0 [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/IFU_valid_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\IFU_valid[1]_i_1_n_0 ),
        .Q(\CPU/u_ifu/IFU_valid__0 [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][10] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [10]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [8]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][11] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [11]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [9]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][12] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [12]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [10]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][13] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [13]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [11]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][14] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [14]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [12]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][15] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [15]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [13]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][16] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [16]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [14]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][17] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [17]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [15]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][18] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [18]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [16]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][19] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [19]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [17]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][20] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [20]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [18]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][21] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [21]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [19]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][22] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [22]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [20]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][2] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [2]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [0]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][3] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [3]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [1]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][4] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [4]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [2]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][5] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [5]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [3]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][6] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [6]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [4]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][7] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [7]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [5]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][8] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [8]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [6]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_IFU_PC_reg[real_PC][9] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_ifu/nxt_IFU_PC[real_PC] [9]),
        .Q(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [7]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_req_end_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_req_end_i_1_n_0),
        .Q(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_req_off_reg[2] 
       (.C(clk),
        .CE(\reg_req_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__1 [0]),
        .Q(\CPU/ifu_bse_req_data[addr] [2]),
        .R(\CPU/u_ifu/IFU_tip ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_req_off_reg[3] 
       (.C(clk),
        .CE(\reg_req_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__1 [1]),
        .Q(\CPU/ifu_bse_req_data[addr] [3]),
        .R(\CPU/u_ifu/IFU_tip ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_req_off_reg[4] 
       (.C(clk),
        .CE(\reg_req_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__1 [2]),
        .Q(\CPU/ifu_bse_req_data[addr] [4]),
        .R(\CPU/u_ifu/IFU_tip ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_req_off_reg[5] 
       (.C(clk),
        .CE(\reg_req_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__1 [3]),
        .Q(\CPU/ifu_bse_req_data[addr] [5]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_req_off_reg[6] 
       (.C(clk),
        .CE(\reg_req_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__1 [4]),
        .Q(\CPU/ifu_bse_req_data[addr] [6]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_rsp_off_reg[2] 
       (.C(clk),
        .CE(\reg_rsp_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__0 [0]),
        .Q(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_rsp_off_reg[3] 
       (.C(clk),
        .CE(\reg_rsp_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__0 [1]),
        .Q(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_rsp_off_reg[4] 
       (.C(clk),
        .CE(\reg_rsp_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__0 [2]),
        .Q(\CPU/u_ifu/reg_rsp_off_reg [4]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_rsp_off_reg[5] 
       (.C(clk),
        .CE(\reg_rsp_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__0 [3]),
        .Q(\CPU/u_ifu/reg_rsp_off_reg [5]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_rsp_off_reg[6] 
       (.C(clk),
        .CE(\reg_rsp_off[6]_i_1_n_0 ),
        .D(\CPU/u_ifu/p_0_in__0 [4]),
        .Q(\CPU/u_ifu/reg_rsp_off_reg [6]),
        .R(\CPU/u_ifu/IFU_tip ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_ifu/reg_state_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_state_i_1_n_0),
        .Q(\CPU/u_ifu/reg_state_reg_n_0 ),
        .R(rst));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r1_0_31_0_5" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "0" *) 
  (* ram_slice_end = "5" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_0_5 
       (.ADDRA({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRB({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRC({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [1:0]),
        .DIB(\CPU/u_isu/WBU_data [3:2]),
        .DIC(\CPU/u_isu/WBU_data [5:4]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/Rsrc1_h1 [1:0]),
        .DOB(\CPU/u_isu/Rsrc1_h1 [3:2]),
        .DOC(\CPU/u_isu/Rsrc1_h1 [5:4]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r1_0_31_12_17" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "12" *) 
  (* ram_slice_end = "17" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_12_17 
       (.ADDRA({\CPU/ifu_isu_data[inst] [9:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRB({\CPU/ifu_isu_data[inst] [9:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRC({\CPU/ifu_isu_data[inst] [9:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [13:12]),
        .DIB(\CPU/u_isu/WBU_data [15:14]),
        .DIC(\CPU/u_isu/WBU_data [17:16]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/Rsrc1_h1 [13:12]),
        .DOB(\CPU/u_isu/Rsrc1_h1 [15:14]),
        .DOC(\CPU/u_isu/Rsrc1_h1 [17:16]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r1_0_31_18_23" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "18" *) 
  (* ram_slice_end = "23" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_18_23 
       (.ADDRA({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRB({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRC({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [19:18]),
        .DIB(\CPU/u_isu/WBU_data [21:20]),
        .DIC(\CPU/u_isu/WBU_data [23:22]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/Rsrc1_h1 [19:18]),
        .DOB(\CPU/u_isu/Rsrc1_h1 [21:20]),
        .DOC(\CPU/u_isu/Rsrc1_h1 [23:22]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r1_0_31_24_29" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "24" *) 
  (* ram_slice_end = "29" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_24_29 
       (.ADDRA({\CPU/ifu_isu_data[inst] [9:6],\CPU/ifu_isu_data[inst][5]_repN }),
        .ADDRB({\CPU/ifu_isu_data[inst] [9:6],\CPU/ifu_isu_data[inst][5]_repN }),
        .ADDRC({\CPU/ifu_isu_data[inst] [9:6],\CPU/ifu_isu_data[inst][5]_repN }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [25:24]),
        .DIB(\CPU/u_isu/WBU_data [27:26]),
        .DIC(\CPU/u_isu/WBU_data [29:28]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/Rsrc1_h1 [25:24]),
        .DOB(\CPU/u_isu/Rsrc1_h1 [27:26]),
        .DOC(\CPU/u_isu/Rsrc1_h1 [29:28]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "CPU/u_isu/reg_GPR_reg_r1_0_31_30_31" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "30" *) 
  (* ram_slice_end = "31" *) 
  RAM32X1D #(
    .INIT(32'h00000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_30_31 
       (.A0(\CPU/u_isu/WBU_rd [0]),
        .A1(\CPU/u_isu/WBU_rd [1]),
        .A2(\CPU/u_isu/WBU_rd [2]),
        .A3(\CPU/u_isu/WBU_rd [3]),
        .A4(\CPU/u_isu/WBU_rd [4]),
        .D(\CPU/u_isu/WBU_data [30]),
        .DPO(\CPU/u_isu/Rsrc1_h1 [30]),
        .DPRA0(\CPU/ifu_isu_data[inst] [5]),
        .DPRA1(\CPU/ifu_isu_data[inst] [6]),
        .DPRA2(\CPU/ifu_isu_data[inst] [7]),
        .DPRA3(\CPU/ifu_isu_data[inst] [8]),
        .DPRA4(\CPU/ifu_isu_data[inst] [9]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "CPU/u_isu/reg_GPR_reg_r1_0_31_30_31" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "30" *) 
  (* ram_slice_end = "31" *) 
  RAM32X1D #(
    .INIT(32'h00000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_30_31__0 
       (.A0(\CPU/u_isu/WBU_rd [0]),
        .A1(\CPU/u_isu/WBU_rd [1]),
        .A2(\CPU/u_isu/WBU_rd [2]),
        .A3(\CPU/u_isu/WBU_rd [3]),
        .A4(\CPU/u_isu/WBU_rd [4]),
        .D(\CPU/u_isu/WBU_data [31]),
        .DPO(\CPU/u_isu/Rsrc1_h1 [31]),
        .DPRA0(\CPU/ifu_isu_data[inst] [5]),
        .DPRA1(\CPU/ifu_isu_data[inst] [6]),
        .DPRA2(\CPU/ifu_isu_data[inst] [7]),
        .DPRA3(\CPU/ifu_isu_data[inst] [8]),
        .DPRA4(\CPU/ifu_isu_data[inst] [9]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r1_0_31_6_11" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "6" *) 
  (* ram_slice_end = "11" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r1_0_31_6_11 
       (.ADDRA({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRB({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRC({\CPU/ifu_isu_data[inst][9]_repN ,\CPU/ifu_isu_data[inst] [8:6],\CPU/ifu_isu_data[inst][5]_repN_1 }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [7:6]),
        .DIB(\CPU/u_isu/WBU_data [9:8]),
        .DIC(\CPU/u_isu/WBU_data [11:10]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/Rsrc1_h1 [7:6]),
        .DOB(\CPU/u_isu/Rsrc1_h1 [9:8]),
        .DOC(\CPU/u_isu/Rsrc1_h1 [11:10]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r2_0_31_0_5" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "0" *) 
  (* ram_slice_end = "5" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_0_5 
       (.ADDRA({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN ,\CPU/ifu_isu_data[inst][12]_repN_1 ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRB({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN ,\CPU/ifu_isu_data[inst][12]_repN_1 ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRC({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN ,\CPU/ifu_isu_data[inst][12]_repN_1 ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [1:0]),
        .DIB(\CPU/u_isu/WBU_data [3:2]),
        .DIC(\CPU/u_isu/WBU_data [5:4]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/redirect_flush4 [1:0]),
        .DOB(\CPU/u_isu/redirect_flush4 [3:2]),
        .DOC(\CPU/u_isu/redirect_flush4 [5:4]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r2_0_31_12_17" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "12" *) 
  (* ram_slice_end = "17" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_12_17 
       (.ADDRA({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN_1 ,\CPU/ifu_isu_data[inst][12]_repN ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRB({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN_1 ,\CPU/ifu_isu_data[inst][12]_repN ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRC({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN_1 ,\CPU/ifu_isu_data[inst][12]_repN ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [13:12]),
        .DIB(\CPU/u_isu/WBU_data [15:14]),
        .DIC(\CPU/u_isu/WBU_data [17:16]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/redirect_flush4 [13:12]),
        .DOB(\CPU/u_isu/redirect_flush4 [15:14]),
        .DOC(\CPU/u_isu/redirect_flush4 [17:16]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r2_0_31_18_23" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "18" *) 
  (* ram_slice_end = "23" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_18_23 
       (.ADDRA(\CPU/ifu_isu_data[inst] [14:10]),
        .ADDRB(\CPU/ifu_isu_data[inst] [14:10]),
        .ADDRC(\CPU/ifu_isu_data[inst] [14:10]),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [19:18]),
        .DIB(\CPU/u_isu/WBU_data [21:20]),
        .DIC(\CPU/u_isu/WBU_data [23:22]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/redirect_flush4 [19:18]),
        .DOB(\CPU/u_isu/redirect_flush4 [21:20]),
        .DOC(\CPU/u_isu/redirect_flush4 [23:22]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r2_0_31_24_29" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "24" *) 
  (* ram_slice_end = "29" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_24_29 
       (.ADDRA(\CPU/ifu_isu_data[inst] [14:10]),
        .ADDRB(\CPU/ifu_isu_data[inst] [14:10]),
        .ADDRC(\CPU/ifu_isu_data[inst] [14:10]),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [25:24]),
        .DIB(\CPU/u_isu/WBU_data [27:26]),
        .DIC(\CPU/u_isu/WBU_data [29:28]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/redirect_flush4 [25:24]),
        .DOB(\CPU/u_isu/redirect_flush4 [27:26]),
        .DOC(\CPU/u_isu/redirect_flush4 [29:28]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "CPU/u_isu/reg_GPR_reg_r2_0_31_30_31" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "30" *) 
  (* ram_slice_end = "31" *) 
  RAM32X1D #(
    .INIT(32'h00000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_30_31 
       (.A0(\CPU/u_isu/WBU_rd [0]),
        .A1(\CPU/u_isu/WBU_rd [1]),
        .A2(\CPU/u_isu/WBU_rd [2]),
        .A3(\CPU/u_isu/WBU_rd [3]),
        .A4(\CPU/u_isu/WBU_rd [4]),
        .D(\CPU/u_isu/WBU_data [30]),
        .DPO(\CPU/u_isu/redirect_flush4 [30]),
        .DPRA0(\CPU/ifu_isu_data[inst] [10]),
        .DPRA1(\CPU/ifu_isu_data[inst] [11]),
        .DPRA2(\CPU/ifu_isu_data[inst] [12]),
        .DPRA3(\CPU/ifu_isu_data[inst] [13]),
        .DPRA4(\CPU/ifu_isu_data[inst] [14]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "CPU/u_isu/reg_GPR_reg_r2_0_31_30_31" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "30" *) 
  (* ram_slice_end = "31" *) 
  RAM32X1D #(
    .INIT(32'h00000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_30_31__0 
       (.A0(\CPU/u_isu/WBU_rd [0]),
        .A1(\CPU/u_isu/WBU_rd [1]),
        .A2(\CPU/u_isu/WBU_rd [2]),
        .A3(\CPU/u_isu/WBU_rd [3]),
        .A4(\CPU/u_isu/WBU_rd [4]),
        .D(\CPU/u_isu/WBU_data [31]),
        .DPO(\CPU/u_isu/redirect_flush4 [31]),
        .DPRA0(\CPU/ifu_isu_data[inst] [10]),
        .DPRA1(\CPU/ifu_isu_data[inst] [11]),
        .DPRA2(\CPU/ifu_isu_data[inst] [12]),
        .DPRA3(\CPU/ifu_isu_data[inst] [13]),
        .DPRA4(\CPU/ifu_isu_data[inst] [14]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  (* METHODOLOGY_DRC_VIOS = "" *) 
  (* RTL_RAM_BITS = "992" *) 
  (* RTL_RAM_NAME = "reg_GPR_reg_r2_0_31_6_11" *) 
  (* RTL_RAM_TYPE = "RAM_SDP" *) 
  (* ram_addr_begin = "1" *) 
  (* ram_addr_end = "31" *) 
  (* ram_offset = "0" *) 
  (* ram_slice_begin = "6" *) 
  (* ram_slice_end = "11" *) 
  RAM32M #(
    .INIT_A(64'h0000000000000000),
    .INIT_B(64'h0000000000000000),
    .INIT_C(64'h0000000000000000),
    .INIT_D(64'h0000000000000000)) 
    \CPU/u_isu/reg_GPR_reg_r2_0_31_6_11 
       (.ADDRA({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN ,\CPU/ifu_isu_data[inst][12]_repN_1 ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRB({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN ,\CPU/ifu_isu_data[inst][12]_repN_1 ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRC({\CPU/ifu_isu_data[inst] [14],\CPU/ifu_isu_data[inst][13]_repN ,\CPU/ifu_isu_data[inst][12]_repN_1 ,\CPU/ifu_isu_data[inst][11]_repN ,\CPU/ifu_isu_data[inst][10]_repN }),
        .ADDRD(\CPU/u_isu/WBU_rd ),
        .DIA(\CPU/u_isu/WBU_data [7:6]),
        .DIB(\CPU/u_isu/WBU_data [9:8]),
        .DIC(\CPU/u_isu/WBU_data [11:10]),
        .DID({\<const0> ,\<const0> }),
        .DOA(\CPU/u_isu/redirect_flush4 [7:6]),
        .DOB(\CPU/u_isu/redirect_flush4 [9:8]),
        .DOC(\CPU/u_isu/redirect_flush4 [11:10]),
        .WCLK(clk),
        .WE(\CPU/u_isu/p_0_in3_out ));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[10] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[10]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [10]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[11] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[11]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [11]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[12] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[12]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [12]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[13] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[13]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [13]),
        .S(rst));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[14] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[14]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [14]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[15] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[15]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [15]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[16] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[16]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [16]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[17] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[17]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [17]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[18] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[18]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [18]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[19] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[19]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [19]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[1]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [1]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[20] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[20]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [20]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[21] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[21]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [21]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[22] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[22]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [22]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[23] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[23]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [23]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[24] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[24]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [24]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[25] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[25]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [25]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[26] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[26]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [26]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[27] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[27]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [27]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[28] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[28]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [28]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[29] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[29]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [29]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[2] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[2]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [2]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[30] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[30]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [30]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[31] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[31]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [31]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[3] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[3]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [3]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[4] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[4]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [4]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[5] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[5]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [5]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[6] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[6]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [6]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[7] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[7]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [7]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[8] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[8]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [8]),
        .S(rst));
  FDSE #(
    .INIT(1'b1)) 
    \CPU/u_isu/reg_GPR_valid_reg[9] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\reg_GPR_valid[9]_i_1_n_0 ),
        .Q(\CPU/u_isu/reg_GPR_valid [9]),
        .S(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/reg_s0_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_s0_valid_i_1_n_0),
        .Q(\CPU/u_mul/reg_s0_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/reg_s1_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_s1_valid_i_1_n_0),
        .Q(\CPU/u_mul/reg_s1_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/reg_s2_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_s2_valid_i_1_n_0),
        .Q(\CPU/u_mul/reg_s2_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s0_rd_reg[0] 
       (.C(clk),
        .CE(\s0_rd[4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [0]),
        .Q(\CPU/u_mul/s0_rd [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s0_rd_reg[1] 
       (.C(clk),
        .CE(\s0_rd[4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [1]),
        .Q(\CPU/u_mul/s0_rd [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s0_rd_reg[2] 
       (.C(clk),
        .CE(\s0_rd[4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [2]),
        .Q(\CPU/u_mul/s0_rd [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s0_rd_reg[3] 
       (.C(clk),
        .CE(\s0_rd[4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [3]),
        .Q(\CPU/u_mul/s0_rd [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s0_rd_reg[4] 
       (.C(clk),
        .CE(\s0_rd[4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [4]),
        .Q(\CPU/u_mul/s0_rd [4]),
        .R(\<const0> ));
  DSP48E1 #(
    .ACASCREG(1),
    .ADREG(1),
    .ALUMODEREG(0),
    .AREG(1),
    .AUTORESET_PATDET("NO_RESET"),
    .A_INPUT("DIRECT"),
    .BCASCREG(1),
    .BREG(1),
    .B_INPUT("DIRECT"),
    .CARRYINREG(0),
    .CARRYINSELREG(0),
    .CREG(0),
    .DREG(1),
    .INMODEREG(0),
    .MASK(48'h3FFFFFFFFFFF),
    .MREG(0),
    .OPMODEREG(0),
    .PATTERN(48'h000000000000),
    .PREG(1),
    .SEL_MASK("MASK"),
    .SEL_PATTERN("PATTERN"),
    .USE_DPORT("FALSE"),
    .USE_MULT("MULTIPLY"),
    .USE_PATTERN_DETECT("NO_PATDET"),
    .USE_SIMD("ONE48")) 
    \CPU/u_mul/s1_albh_reg 
       (.A({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\CPU/isu_mul_data[src1] [13:0]}),
        .ACIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .ALUMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .B({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\CPU/isu_mul_data[src2] [31:18]}),
        .BCIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .C({VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2}),
        .CARRYCASCIN(\<const0> ),
        .CARRYIN(\<const0> ),
        .CARRYINSEL({\<const0> ,\<const0> ,\<const0> }),
        .CEA1(\<const0> ),
        .CEA2(\s0_rd[4]_i_1_n_0 ),
        .CEAD(\<const0> ),
        .CEALUMODE(\<const0> ),
        .CEB1(\<const0> ),
        .CEB2(\s0_rd[4]_i_1_n_0 ),
        .CEC(\<const0> ),
        .CECARRYIN(\<const0> ),
        .CECTRL(\<const0> ),
        .CED(\<const0> ),
        .CEINMODE(\<const0> ),
        .CEM(\<const0> ),
        .CEP(\s1_rd[4]_i_1_n_0 ),
        .CLK(clk),
        .D({GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2}),
        .INMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .MULTSIGNIN(\<const0> ),
        .OPMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const1> ,\<const0> ,\<const1> }),
        .PCIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .PCOUT({\CPU/u_mul/s1_albh_reg_n_106 ,\CPU/u_mul/s1_albh_reg_n_107 ,\CPU/u_mul/s1_albh_reg_n_108 ,\CPU/u_mul/s1_albh_reg_n_109 ,\CPU/u_mul/s1_albh_reg_n_110 ,\CPU/u_mul/s1_albh_reg_n_111 ,\CPU/u_mul/s1_albh_reg_n_112 ,\CPU/u_mul/s1_albh_reg_n_113 ,\CPU/u_mul/s1_albh_reg_n_114 ,\CPU/u_mul/s1_albh_reg_n_115 ,\CPU/u_mul/s1_albh_reg_n_116 ,\CPU/u_mul/s1_albh_reg_n_117 ,\CPU/u_mul/s1_albh_reg_n_118 ,\CPU/u_mul/s1_albh_reg_n_119 ,\CPU/u_mul/s1_albh_reg_n_120 ,\CPU/u_mul/s1_albh_reg_n_121 ,\CPU/u_mul/s1_albh_reg_n_122 ,\CPU/u_mul/s1_albh_reg_n_123 ,\CPU/u_mul/s1_albh_reg_n_124 ,\CPU/u_mul/s1_albh_reg_n_125 ,\CPU/u_mul/s1_albh_reg_n_126 ,\CPU/u_mul/s1_albh_reg_n_127 ,\CPU/u_mul/s1_albh_reg_n_128 ,\CPU/u_mul/s1_albh_reg_n_129 ,\CPU/u_mul/s1_albh_reg_n_130 ,\CPU/u_mul/s1_albh_reg_n_131 ,\CPU/u_mul/s1_albh_reg_n_132 ,\CPU/u_mul/s1_albh_reg_n_133 ,\CPU/u_mul/s1_albh_reg_n_134 ,\CPU/u_mul/s1_albh_reg_n_135 ,\CPU/u_mul/s1_albh_reg_n_136 ,\CPU/u_mul/s1_albh_reg_n_137 ,\CPU/u_mul/s1_albh_reg_n_138 ,\CPU/u_mul/s1_albh_reg_n_139 ,\CPU/u_mul/s1_albh_reg_n_140 ,\CPU/u_mul/s1_albh_reg_n_141 ,\CPU/u_mul/s1_albh_reg_n_142 ,\CPU/u_mul/s1_albh_reg_n_143 ,\CPU/u_mul/s1_albh_reg_n_144 ,\CPU/u_mul/s1_albh_reg_n_145 ,\CPU/u_mul/s1_albh_reg_n_146 ,\CPU/u_mul/s1_albh_reg_n_147 ,\CPU/u_mul/s1_albh_reg_n_148 ,\CPU/u_mul/s1_albh_reg_n_149 ,\CPU/u_mul/s1_albh_reg_n_150 ,\CPU/u_mul/s1_albh_reg_n_151 ,\CPU/u_mul/s1_albh_reg_n_152 ,\CPU/u_mul/s1_albh_reg_n_153 }),
        .RSTA(\<const0> ),
        .RSTALLCARRYIN(\<const0> ),
        .RSTALUMODE(\<const0> ),
        .RSTB(\<const0> ),
        .RSTC(\<const0> ),
        .RSTCTRL(\<const0> ),
        .RSTD(\<const0> ),
        .RSTINMODE(\<const0> ),
        .RSTM(\<const0> ),
        .RSTP(\<const0> ));
  DSP48E1 #(
    .ACASCREG(1),
    .ADREG(1),
    .ALUMODEREG(0),
    .AREG(1),
    .AUTORESET_PATDET("NO_RESET"),
    .A_INPUT("DIRECT"),
    .BCASCREG(1),
    .BREG(1),
    .B_INPUT("DIRECT"),
    .CARRYINREG(0),
    .CARRYINSELREG(0),
    .CREG(1),
    .DREG(1),
    .INMODEREG(0),
    .MASK(48'h3FFFFFFFFFFF),
    .MREG(0),
    .OPMODEREG(1),
    .PATTERN(48'h000000000000),
    .PREG(1),
    .SEL_MASK("MASK"),
    .SEL_PATTERN("PATTERN"),
    .USE_DPORT("FALSE"),
    .USE_MULT("MULTIPLY"),
    .USE_PATTERN_DETECT("NO_PATDET"),
    .USE_SIMD("ONE48")) 
    \CPU/u_mul/s1_albl_reg 
       (.A({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\CPU/isu_mul_data[src1] [17:0]}),
        .ACIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .ALUMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .B({\<const0> ,\CPU/isu_mul_data[src2] [16:0]}),
        .BCIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .C({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\CPU/isu_mul_data[src1] [14:0],\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .CARRYCASCIN(\<const0> ),
        .CARRYIN(\<const0> ),
        .CARRYINSEL({\<const0> ,\<const0> ,\<const0> }),
        .CEA1(\<const0> ),
        .CEA2(\s0_rd[4]_i_1_n_0 ),
        .CEAD(\<const0> ),
        .CEALUMODE(\<const0> ),
        .CEB1(\<const0> ),
        .CEB2(\s0_rd[4]_i_1_n_0 ),
        .CEC(\s0_rd[4]_i_1_n_0 ),
        .CECARRYIN(\<const0> ),
        .CECTRL(\s0_rd[4]_i_1_n_0 ),
        .CED(\<const0> ),
        .CEINMODE(\<const0> ),
        .CEM(\<const0> ),
        .CEP(\s1_rd[4]_i_1_n_0 ),
        .CLK(clk),
        .D({GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2}),
        .INMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .MULTSIGNIN(\<const0> ),
        .OPMODE({\<const0> ,\CPU/isu_mul_data[src2] [17],\CPU/isu_mul_data[src2] [17],\<const0> ,\<const1> ,\<const0> ,\<const1> }),
        .P({\CPU/u_mul/C ,\CPU/u_mul/s1_albl_reg_n_88 ,\CPU/u_mul/s1_albl_reg_n_89 ,\CPU/u_mul/s1_albl_reg_n_90 ,\CPU/u_mul/s1_albl_reg_n_91 ,\CPU/u_mul/s1_albl_reg_n_92 ,\CPU/u_mul/s1_albl_reg_n_93 ,\CPU/u_mul/s1_albl_reg_n_94 ,\CPU/u_mul/s1_albl_reg_n_95 ,\CPU/u_mul/s1_albl_reg_n_96 ,\CPU/u_mul/s1_albl_reg_n_97 ,\CPU/u_mul/s1_albl_reg_n_98 ,\CPU/u_mul/s1_albl_reg_n_99 ,\CPU/u_mul/s1_albl_reg_n_100 ,\CPU/u_mul/s1_albl_reg_n_101 ,\CPU/u_mul/s1_albl_reg_n_102 ,\CPU/u_mul/s1_albl_reg_n_103 ,\CPU/u_mul/s1_albl_reg_n_104 ,\CPU/u_mul/s1_albl_reg_n_105 }),
        .PCIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .RSTA(\<const0> ),
        .RSTALLCARRYIN(\<const0> ),
        .RSTALUMODE(\<const0> ),
        .RSTB(\<const0> ),
        .RSTC(\<const0> ),
        .RSTCTRL(\<const0> ),
        .RSTD(\<const0> ),
        .RSTINMODE(\<const0> ),
        .RSTM(\<const0> ),
        .RSTP(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s1_rd_reg[0] 
       (.C(clk),
        .CE(\s1_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s0_rd [0]),
        .Q(\CPU/u_mul/s1_rd [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s1_rd_reg[1] 
       (.C(clk),
        .CE(\s1_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s0_rd [1]),
        .Q(\CPU/u_mul/s1_rd [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s1_rd_reg[2] 
       (.C(clk),
        .CE(\s1_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s0_rd [2]),
        .Q(\CPU/u_mul/s1_rd [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s1_rd_reg[3] 
       (.C(clk),
        .CE(\s1_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s0_rd [3]),
        .Q(\CPU/u_mul/s1_rd [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s1_rd_reg[4] 
       (.C(clk),
        .CE(\s1_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s0_rd [4]),
        .Q(\CPU/u_mul/s1_rd [4]),
        .R(\<const0> ));
  DSP48E1 #(
    .ACASCREG(1),
    .ADREG(1),
    .ALUMODEREG(0),
    .AREG(1),
    .AUTORESET_PATDET("NO_RESET"),
    .A_INPUT("DIRECT"),
    .BCASCREG(1),
    .BREG(1),
    .B_INPUT("DIRECT"),
    .CARRYINREG(0),
    .CARRYINSELREG(0),
    .CREG(1),
    .DREG(1),
    .INMODEREG(0),
    .MASK(48'h3FFFFFFFFFFF),
    .MREG(1),
    .OPMODEREG(0),
    .PATTERN(48'h000000000000),
    .PREG(0),
    .SEL_MASK("MASK"),
    .SEL_PATTERN("PATTERN"),
    .USE_DPORT("FALSE"),
    .USE_MULT("MULTIPLY"),
    .USE_PATTERN_DETECT("NO_PATDET"),
    .USE_SIMD("ONE48")) 
    \CPU/u_mul/s2_data0 
       (.A({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\CPU/isu_mul_data[src1] [31:18]}),
        .ACIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .ALUMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .B({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\CPU/isu_mul_data[src2] [13:0]}),
        .BCIN({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .C({VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2,VCC_2}),
        .CARRYCASCIN(\<const0> ),
        .CARRYIN(\<const0> ),
        .CARRYINSEL({\<const0> ,\<const0> ,\<const0> }),
        .CEA1(\<const0> ),
        .CEA2(\s0_rd[4]_i_1_n_0 ),
        .CEAD(\<const0> ),
        .CEALUMODE(\<const0> ),
        .CEB1(\<const0> ),
        .CEB2(\s0_rd[4]_i_1_n_0 ),
        .CEC(\<const0> ),
        .CECARRYIN(\<const0> ),
        .CECTRL(\<const0> ),
        .CED(\<const0> ),
        .CEINMODE(\<const0> ),
        .CEM(\s1_rd[4]_i_1_n_0 ),
        .CEP(\<const0> ),
        .CLK(clk),
        .D({GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2,GND_2}),
        .INMODE({\<const0> ,\<const0> ,\<const0> ,\<const0> ,\<const0> }),
        .MULTSIGNIN(\<const0> ),
        .OPMODE({\<const0> ,\<const0> ,\<const1> ,\<const0> ,\<const1> ,\<const0> ,\<const1> }),
        .P({\CPU/u_mul/s2_data0_n_92 ,\CPU/u_mul/s2_data0_n_93 ,\CPU/u_mul/s2_data0_n_94 ,\CPU/u_mul/s2_data0_n_95 ,\CPU/u_mul/s2_data0_n_96 ,\CPU/u_mul/s2_data0_n_97 ,\CPU/u_mul/s2_data0_n_98 ,\CPU/u_mul/s2_data0_n_99 ,\CPU/u_mul/s2_data0_n_100 ,\CPU/u_mul/s2_data0_n_101 ,\CPU/u_mul/s2_data0_n_102 ,\CPU/u_mul/s2_data0_n_103 ,\CPU/u_mul/s2_data0_n_104 ,\CPU/u_mul/s2_data0_n_105 }),
        .PCIN({\CPU/u_mul/s1_albh_reg_n_106 ,\CPU/u_mul/s1_albh_reg_n_107 ,\CPU/u_mul/s1_albh_reg_n_108 ,\CPU/u_mul/s1_albh_reg_n_109 ,\CPU/u_mul/s1_albh_reg_n_110 ,\CPU/u_mul/s1_albh_reg_n_111 ,\CPU/u_mul/s1_albh_reg_n_112 ,\CPU/u_mul/s1_albh_reg_n_113 ,\CPU/u_mul/s1_albh_reg_n_114 ,\CPU/u_mul/s1_albh_reg_n_115 ,\CPU/u_mul/s1_albh_reg_n_116 ,\CPU/u_mul/s1_albh_reg_n_117 ,\CPU/u_mul/s1_albh_reg_n_118 ,\CPU/u_mul/s1_albh_reg_n_119 ,\CPU/u_mul/s1_albh_reg_n_120 ,\CPU/u_mul/s1_albh_reg_n_121 ,\CPU/u_mul/s1_albh_reg_n_122 ,\CPU/u_mul/s1_albh_reg_n_123 ,\CPU/u_mul/s1_albh_reg_n_124 ,\CPU/u_mul/s1_albh_reg_n_125 ,\CPU/u_mul/s1_albh_reg_n_126 ,\CPU/u_mul/s1_albh_reg_n_127 ,\CPU/u_mul/s1_albh_reg_n_128 ,\CPU/u_mul/s1_albh_reg_n_129 ,\CPU/u_mul/s1_albh_reg_n_130 ,\CPU/u_mul/s1_albh_reg_n_131 ,\CPU/u_mul/s1_albh_reg_n_132 ,\CPU/u_mul/s1_albh_reg_n_133 ,\CPU/u_mul/s1_albh_reg_n_134 ,\CPU/u_mul/s1_albh_reg_n_135 ,\CPU/u_mul/s1_albh_reg_n_136 ,\CPU/u_mul/s1_albh_reg_n_137 ,\CPU/u_mul/s1_albh_reg_n_138 ,\CPU/u_mul/s1_albh_reg_n_139 ,\CPU/u_mul/s1_albh_reg_n_140 ,\CPU/u_mul/s1_albh_reg_n_141 ,\CPU/u_mul/s1_albh_reg_n_142 ,\CPU/u_mul/s1_albh_reg_n_143 ,\CPU/u_mul/s1_albh_reg_n_144 ,\CPU/u_mul/s1_albh_reg_n_145 ,\CPU/u_mul/s1_albh_reg_n_146 ,\CPU/u_mul/s1_albh_reg_n_147 ,\CPU/u_mul/s1_albh_reg_n_148 ,\CPU/u_mul/s1_albh_reg_n_149 ,\CPU/u_mul/s1_albh_reg_n_150 ,\CPU/u_mul/s1_albh_reg_n_151 ,\CPU/u_mul/s1_albh_reg_n_152 ,\CPU/u_mul/s1_albh_reg_n_153 }),
        .RSTA(\<const0> ),
        .RSTALLCARRYIN(\<const0> ),
        .RSTALUMODE(\<const0> ),
        .RSTB(\<const0> ),
        .RSTC(\<const0> ),
        .RSTCTRL(\<const0> ),
        .RSTD(\<const0> ),
        .RSTINMODE(\<const0> ),
        .RSTM(\<const0> ),
        .RSTP(\<const0> ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[21]_i_2 
       (.I0(\CPU/u_mul/C [3]),
        .I1(\CPU/u_mul/s2_data0_n_102 ),
        .O(\CPU/u_mul/s2_data[21]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[21]_i_3 
       (.I0(\CPU/u_mul/C [2]),
        .I1(\CPU/u_mul/s2_data0_n_103 ),
        .O(\CPU/u_mul/s2_data[21]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[21]_i_4 
       (.I0(\CPU/u_mul/C [1]),
        .I1(\CPU/u_mul/s2_data0_n_104 ),
        .O(\CPU/u_mul/s2_data[21]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[21]_i_5 
       (.I0(\CPU/u_mul/C [0]),
        .I1(\CPU/u_mul/s2_data0_n_105 ),
        .O(\CPU/u_mul/s2_data[21]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[25]_i_2 
       (.I0(\CPU/u_mul/C [7]),
        .I1(\CPU/u_mul/s2_data0_n_98 ),
        .O(\CPU/u_mul/s2_data[25]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[25]_i_3 
       (.I0(\CPU/u_mul/C [6]),
        .I1(\CPU/u_mul/s2_data0_n_99 ),
        .O(\CPU/u_mul/s2_data[25]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[25]_i_4 
       (.I0(\CPU/u_mul/C [5]),
        .I1(\CPU/u_mul/s2_data0_n_100 ),
        .O(\CPU/u_mul/s2_data[25]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[25]_i_5 
       (.I0(\CPU/u_mul/C [4]),
        .I1(\CPU/u_mul/s2_data0_n_101 ),
        .O(\CPU/u_mul/s2_data[25]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[29]_i_2 
       (.I0(\CPU/u_mul/C [11]),
        .I1(\CPU/u_mul/s2_data0_n_94 ),
        .O(\CPU/u_mul/s2_data[29]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[29]_i_3 
       (.I0(\CPU/u_mul/C [10]),
        .I1(\CPU/u_mul/s2_data0_n_95 ),
        .O(\CPU/u_mul/s2_data[29]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[29]_i_4 
       (.I0(\CPU/u_mul/C [9]),
        .I1(\CPU/u_mul/s2_data0_n_96 ),
        .O(\CPU/u_mul/s2_data[29]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[29]_i_5 
       (.I0(\CPU/u_mul/C [8]),
        .I1(\CPU/u_mul/s2_data0_n_97 ),
        .O(\CPU/u_mul/s2_data[29]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[31]_i_2 
       (.I0(\CPU/u_mul/C [13]),
        .I1(\CPU/u_mul/s2_data0_n_92 ),
        .O(\CPU/u_mul/s2_data[31]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_mul/s2_data[31]_i_3 
       (.I0(\CPU/u_mul/C [12]),
        .I1(\CPU/u_mul/s2_data0_n_93 ),
        .O(\CPU/u_mul/s2_data[31]_i_3_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[0] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_105 ),
        .Q(\CPU/mul_isu_raw_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[10] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_95 ),
        .Q(\CPU/mul_isu_raw_data[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[11] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_94 ),
        .Q(\CPU/mul_isu_raw_data[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[12] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_93 ),
        .Q(\CPU/mul_isu_raw_data[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[13] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_92 ),
        .Q(\CPU/mul_isu_raw_data[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[14] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_91 ),
        .Q(\CPU/mul_isu_raw_data[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[15] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_90 ),
        .Q(\CPU/mul_isu_raw_data[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[16] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_89 ),
        .Q(\CPU/mul_isu_raw_data[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[17] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_88 ),
        .Q(\CPU/mul_isu_raw_data[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[18] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [0]),
        .Q(\CPU/mul_isu_raw_data[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[19] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [1]),
        .Q(\CPU/mul_isu_raw_data[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[1] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_104 ),
        .Q(\CPU/mul_isu_raw_data[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[20] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [2]),
        .Q(\CPU/mul_isu_raw_data[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[21] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [3]),
        .Q(\CPU/mul_isu_raw_data[data] [21]),
        .R(\<const0> ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \CPU/u_mul/s2_data_reg[21]_i_1 
       (.CI(\<const0> ),
        .CO({\CPU/u_mul/s2_data_reg[21]_i_1_n_0 ,\CPU/u_mul/s2_data_reg[21]_i_1_n_1 ,\CPU/u_mul/s2_data_reg[21]_i_1_n_2 ,\CPU/u_mul/s2_data_reg[21]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/u_mul/C [3:0]),
        .O(\CPU/u_mul/s2_data0__0 [3:0]),
        .S({\CPU/u_mul/s2_data[21]_i_2_n_0 ,\CPU/u_mul/s2_data[21]_i_3_n_0 ,\CPU/u_mul/s2_data[21]_i_4_n_0 ,\CPU/u_mul/s2_data[21]_i_5_n_0 }));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[22] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [4]),
        .Q(\CPU/mul_isu_raw_data[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[23] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [5]),
        .Q(\CPU/mul_isu_raw_data[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[24] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [6]),
        .Q(\CPU/mul_isu_raw_data[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[25] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [7]),
        .Q(\CPU/mul_isu_raw_data[data] [25]),
        .R(\<const0> ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \CPU/u_mul/s2_data_reg[25]_i_1 
       (.CI(\CPU/u_mul/s2_data_reg[21]_i_1_n_0 ),
        .CO({\CPU/u_mul/s2_data_reg[25]_i_1_n_0 ,\CPU/u_mul/s2_data_reg[25]_i_1_n_1 ,\CPU/u_mul/s2_data_reg[25]_i_1_n_2 ,\CPU/u_mul/s2_data_reg[25]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/u_mul/C [7:4]),
        .O(\CPU/u_mul/s2_data0__0 [7:4]),
        .S({\CPU/u_mul/s2_data[25]_i_2_n_0 ,\CPU/u_mul/s2_data[25]_i_3_n_0 ,\CPU/u_mul/s2_data[25]_i_4_n_0 ,\CPU/u_mul/s2_data[25]_i_5_n_0 }));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[26] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [8]),
        .Q(\CPU/mul_isu_raw_data[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[27] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [9]),
        .Q(\CPU/mul_isu_raw_data[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[28] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [10]),
        .Q(\CPU/mul_isu_raw_data[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[29] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [11]),
        .Q(\CPU/mul_isu_raw_data[data] [29]),
        .R(\<const0> ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \CPU/u_mul/s2_data_reg[29]_i_1 
       (.CI(\CPU/u_mul/s2_data_reg[25]_i_1_n_0 ),
        .CO({\CPU/u_mul/s2_data_reg[29]_i_1_n_0 ,\CPU/u_mul/s2_data_reg[29]_i_1_n_1 ,\CPU/u_mul/s2_data_reg[29]_i_1_n_2 ,\CPU/u_mul/s2_data_reg[29]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/u_mul/C [11:8]),
        .O(\CPU/u_mul/s2_data0__0 [11:8]),
        .S({\CPU/u_mul/s2_data[29]_i_2_n_0 ,\CPU/u_mul/s2_data[29]_i_3_n_0 ,\CPU/u_mul/s2_data[29]_i_4_n_0 ,\CPU/u_mul/s2_data[29]_i_5_n_0 }));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[2] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_103 ),
        .Q(\CPU/mul_isu_raw_data[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[30] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [12]),
        .Q(\CPU/mul_isu_raw_data[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[31] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s2_data0__0 [13]),
        .Q(\CPU/mul_isu_raw_data[data] [31]),
        .R(\<const0> ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \CPU/u_mul/s2_data_reg[31]_i_1 
       (.CI(\CPU/u_mul/s2_data_reg[29]_i_1_n_0 ),
        .CO(\CPU/u_mul/s2_data_reg[31]_i_1_n_3 ),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\<const0> ,\<const0> ,\CPU/u_mul/C [12]}),
        .O(\CPU/u_mul/s2_data0__0 [13:12]),
        .S({\<const0> ,\<const0> ,\CPU/u_mul/s2_data[31]_i_2_n_0 ,\CPU/u_mul/s2_data[31]_i_3_n_0 }));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[3] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_102 ),
        .Q(\CPU/mul_isu_raw_data[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[4] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_101 ),
        .Q(\CPU/mul_isu_raw_data[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[5] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_100 ),
        .Q(\CPU/mul_isu_raw_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[6] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_99 ),
        .Q(\CPU/mul_isu_raw_data[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[7] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_98 ),
        .Q(\CPU/mul_isu_raw_data[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[8] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_97 ),
        .Q(\CPU/mul_isu_raw_data[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_data_reg[9] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_albl_reg_n_96 ),
        .Q(\CPU/mul_isu_raw_data[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_rd_reg[0] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_rd [0]),
        .Q(\CPU/mul_isu_raw_data[rd] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_rd_reg[1] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_rd [1]),
        .Q(\CPU/mul_isu_raw_data[rd] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_rd_reg[2] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_rd [2]),
        .Q(\CPU/mul_isu_raw_data[rd] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_rd_reg[3] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_rd [3]),
        .Q(\CPU/mul_isu_raw_data[rd] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_mul/s2_rd_reg[4] 
       (.C(clk),
        .CE(\s2_rd[4]_i_1_n_0 ),
        .D(\CPU/u_mul/s1_rd [4]),
        .Q(\CPU/mul_isu_raw_data[rd] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [0]),
        .Q(\CPU/bse_isu_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][10] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [10]),
        .Q(\CPU/bse_isu_data[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][11] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [11]),
        .Q(\CPU/bse_isu_data[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][12] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [12]),
        .Q(\CPU/bse_isu_data[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][13] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [13]),
        .Q(\CPU/bse_isu_data[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][14] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [14]),
        .Q(\CPU/bse_isu_data[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][15] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [15]),
        .Q(\CPU/bse_isu_data[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][16] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [16]),
        .Q(\CPU/bse_isu_data[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][17] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [17]),
        .Q(\CPU/bse_isu_data[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][18] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [18]),
        .Q(\CPU/bse_isu_data[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][19] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [19]),
        .Q(\CPU/bse_isu_data[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [1]),
        .Q(\CPU/bse_isu_data[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][20] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [20]),
        .Q(\CPU/bse_isu_data[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][21] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [21]),
        .Q(\CPU/bse_isu_data[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][22] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [22]),
        .Q(\CPU/bse_isu_data[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][23] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [23]),
        .Q(\CPU/bse_isu_data[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][24] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [24]),
        .Q(\CPU/bse_isu_data[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][25] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [25]),
        .Q(\CPU/bse_isu_data[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][26] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [26]),
        .Q(\CPU/bse_isu_data[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][27] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [27]),
        .Q(\CPU/bse_isu_data[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][28] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [28]),
        .Q(\CPU/bse_isu_data[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][29] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [29]),
        .Q(\CPU/bse_isu_data[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [2]),
        .Q(\CPU/bse_isu_data[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][30] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [30]),
        .Q(\CPU/bse_isu_data[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][31] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [31]),
        .Q(\CPU/bse_isu_data[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [3]),
        .Q(\CPU/bse_isu_data[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [4]),
        .Q(\CPU/bse_isu_data[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][5] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [5]),
        .Q(\CPU/bse_isu_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][6] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [6]),
        .Q(\CPU/bse_isu_data[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][7] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [7]),
        .Q(\CPU/bse_isu_data[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][8] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [8]),
        .Q(\CPU/bse_isu_data[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[data][9] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/u_skd_bse_isu/p_0_in [9]),
        .Q(\CPU/bse_isu_data[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[rd][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\reg_data[rd][0]_i_1__1_n_0 ),
        .Q(\CPU/bse_isu_data[rd] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[rd][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\reg_data[rd][1]_i_1__1_n_0 ),
        .Q(\CPU/bse_isu_data[rd] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[rd][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\reg_data[rd][2]_i_1__1_n_0 ),
        .Q(\CPU/bse_isu_data[rd] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[rd][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\reg_data[rd][3]_i_1__1_n_0 ),
        .Q(\CPU/bse_isu_data[rd] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_data_reg[rd][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__1_n_0 ),
        .D(\reg_data[rd][4]_i_2__1_n_0 ),
        .Q(\CPU/bse_isu_data[rd] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/reg_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_valid_i_1__2_n_0),
        .Q(\CPU/bse_isu_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [0]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][10] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [10]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][11] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [11]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][12] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [12]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][13] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [13]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][14] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [14]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][15] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [15]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][16] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [16]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][17] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [17]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][18] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [18]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][19] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [19]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [1]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][20] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [20]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][21] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [21]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][22] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [22]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][23] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [23]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][24] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [24]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][25] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [25]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][26] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [26]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][27] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [27]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][28] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [28]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][29] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [29]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [2]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][30] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [30]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][31] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_isu_mem_data[rdata] ),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [3]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [4]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][5] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [5]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][6] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [6]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][7] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [7]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][8] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [8]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[data][9] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_ifu_rsp_data[rdata] [9]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[rd][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_isu_mem_data[extra] [0]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[rd][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_isu_mem_data[extra] [1]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[rd][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_isu_mem_data[extra] [2]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][2] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[rd][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_isu_mem_data[extra] [3]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][3] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_data_reg[rd][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__1_n_0 ),
        .D(\CPU/bse_isu_mem_data[extra] [4]),
        .Q(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][4] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_bse_isu/skd_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(skd_valid_i_1__2_n_0),
        .Q(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [0]),
        .Q(\CPU/ext_isu_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][10] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [10]),
        .Q(\CPU/ext_isu_data[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][11] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [11]),
        .Q(\CPU/ext_isu_data[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][12] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [12]),
        .Q(\CPU/ext_isu_data[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][13] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [13]),
        .Q(\CPU/ext_isu_data[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][14] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [14]),
        .Q(\CPU/ext_isu_data[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][15] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [15]),
        .Q(\CPU/ext_isu_data[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][16] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [16]),
        .Q(\CPU/ext_isu_data[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][17] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [17]),
        .Q(\CPU/ext_isu_data[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][18] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [18]),
        .Q(\CPU/ext_isu_data[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][19] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [19]),
        .Q(\CPU/ext_isu_data[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [1]),
        .Q(\CPU/ext_isu_data[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][20] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [20]),
        .Q(\CPU/ext_isu_data[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][21] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [21]),
        .Q(\CPU/ext_isu_data[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][22] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [22]),
        .Q(\CPU/ext_isu_data[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][23] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [23]),
        .Q(\CPU/ext_isu_data[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][24] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [24]),
        .Q(\CPU/ext_isu_data[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][25] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [25]),
        .Q(\CPU/ext_isu_data[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][26] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [26]),
        .Q(\CPU/ext_isu_data[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][27] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [27]),
        .Q(\CPU/ext_isu_data[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][28] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [28]),
        .Q(\CPU/ext_isu_data[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][29] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [29]),
        .Q(\CPU/ext_isu_data[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [2]),
        .Q(\CPU/ext_isu_data[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][30] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [30]),
        .Q(\CPU/ext_isu_data[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][31] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/u_skd_ext_isu/p_0_in ),
        .Q(\CPU/ext_isu_data[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [3]),
        .Q(\CPU/ext_isu_data[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [4]),
        .Q(\CPU/ext_isu_data[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][5] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [5]),
        .Q(\CPU/ext_isu_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][6] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [6]),
        .Q(\CPU/ext_isu_data[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][7] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [7]),
        .Q(\CPU/ext_isu_data[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][8] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [8]),
        .Q(\CPU/ext_isu_data[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[data][9] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_ifu_rsp_data[rdata] [9]),
        .Q(\CPU/ext_isu_data[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[rd][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_isu_mem_data[extra] [0]),
        .Q(\CPU/ext_isu_data[rd] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[rd][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_isu_mem_data[extra] [1]),
        .Q(\CPU/ext_isu_data[rd] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[rd][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_isu_mem_data[extra] [2]),
        .Q(\CPU/ext_isu_data[rd] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[rd][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_isu_mem_data[extra] [3]),
        .Q(\CPU/ext_isu_data[rd] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_data_reg[rd][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__3_n_0 ),
        .D(\CPU/ext_isu_mem_data[extra] [4]),
        .Q(\CPU/ext_isu_data[rd] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ext_isu/reg_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_valid_i_1__4_n_0),
        .Q(\CPU/ext_isu_valid ),
        .R(rst));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][10] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [8]),
        .Q(\CPU/ifu_isu_data[PC] [10]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][11] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [9]),
        .Q(\CPU/ifu_isu_data[PC] [11]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][12] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [10]),
        .Q(\CPU/ifu_isu_data[PC] [12]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][13] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [11]),
        .Q(\CPU/ifu_isu_data[PC] [13]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][14] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [12]),
        .Q(\CPU/ifu_isu_data[PC] [14]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][15] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [13]),
        .Q(\CPU/ifu_isu_data[PC] [15]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][16] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [14]),
        .Q(\CPU/ifu_isu_data[PC] [16]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][17] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [15]),
        .Q(\CPU/ifu_isu_data[PC] [17]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][18] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [16]),
        .Q(\CPU/ifu_isu_data[PC] [18]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][19] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [17]),
        .Q(\CPU/ifu_isu_data[PC] [19]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][20] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [18]),
        .Q(\CPU/ifu_isu_data[PC] [20]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][21] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [19]),
        .Q(\CPU/ifu_isu_data[PC] [21]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][22] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [20]),
        .Q(\CPU/ifu_isu_data[PC] [22]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][2] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [0]),
        .Q(\CPU/ifu_isu_data[PC] [2]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][3] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [1]),
        .Q(\CPU/ifu_isu_data[PC] [3]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][4] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [2]),
        .Q(\CPU/ifu_isu_data[PC] [4]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][5] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [3]),
        .Q(\CPU/ifu_isu_data[PC] [5]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][6] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [4]),
        .Q(\CPU/ifu_isu_data[PC] [6]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][7] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [5]),
        .Q(\CPU/ifu_isu_data[PC] [7]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][8] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [6]),
        .Q(\CPU/ifu_isu_data[PC] [8]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[PC][9] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\CPU/u_skd_ifu_isu/p_0_in [7]),
        .Q(\CPU/ifu_isu_data[PC] [9]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][0] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][0]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [0]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][10] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][10]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [10]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][10]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT CRITICAL_CELL_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][10]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][10]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][10]_repN ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][11] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][11]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [11]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][11]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT CRITICAL_CELL_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][11]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][11]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][11]_repN ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][12] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][12]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [12]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][12]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][12]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][12]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][12]_repN ),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][12]_replica" *) 
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][12]_replica_1 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][12]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][12]_repN_1 ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][13] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][13]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [13]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][13]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][13]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][13]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][13]_repN ),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][13]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][13]_replica_1 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][13]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][13]_repN_1 ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][14] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][14]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [14]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][15] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][15]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [15]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][16] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][16]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [16]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][17] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][17]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [17]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][18] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][18]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [18]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][19] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][19]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [19]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][1] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][1]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [1]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][20] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][20]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [20]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][21] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][21]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [21]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][22] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][22]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [22]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][23] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][23]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [23]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][24] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][24]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [24]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][25] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][25]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [25]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][25]" *) 
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][25]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][25]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][25]_repN ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][26] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][26]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [26]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][27] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][27]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [27]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][28] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][28]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [28]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][2] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][2]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [2]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][3] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][3]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [3]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][4] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][4]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [4]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][5] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][5]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [5]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][5]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][5]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][5]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][5]_repN ),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][5]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][5]_replica_1 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][5]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][5]_repN_1 ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][6] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][6]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [6]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][7] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][7]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [7]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][8] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][8]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [8]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][9] 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][9]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst] [9]),
        .R(\<const0> ));
  (* ORIG_CELL_NAME = "CPU/u_skd_ifu_isu/reg_data_reg[inst][9]" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT CRITICAL_CELL_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_data_reg[inst][9]_replica 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\reg_data[inst][9]_i_1_n_0 ),
        .Q(\CPU/ifu_isu_data[inst][9]_repN ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/reg_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_valid_i_1_n_0),
        .Q(\CPU/u_skd_ifu_isu/reg_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][10] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [10]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][11] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [11]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [9]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][12] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [12]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [10]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][13] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [13]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [11]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][14] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [14]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][15] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [15]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [13]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][16] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [16]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][17] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [17]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [15]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][18] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [18]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [16]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][19] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [19]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [17]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][20] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [20]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][21] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [21]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][22] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [22]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][2] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [2]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][3] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [3]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][4] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [4]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][5] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [5]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][6] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [6]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [4]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][7] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [7]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [5]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][8] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [8]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[PC][9] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[PC] [9]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][0] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [0]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][10] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [10]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [10]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][11] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [11]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [11]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][12] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [12]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][13] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [13]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][14] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [14]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][15] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [15]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [15]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][16] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [16]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][17] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [17]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][18] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [18]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [18]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][19] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [19]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [19]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][1] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [1]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [1]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][20] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [20]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][21] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [21]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [21]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][22] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [22]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][23] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [23]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [23]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][24] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [24]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][25] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [25]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [25]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][26] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [26]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][27] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [27]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][28] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [28]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][2] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [2]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [2]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][3] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [3]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][4] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [4]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [4]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][5] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [5]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [5]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][6] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [6]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [6]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][7] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [7]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [7]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][8] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [8]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [8]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_data_reg[inst][9] 
       (.C(clk),
        .CE(\skd_data[PC][22]_i_1_n_0 ),
        .D(\CPU/ifu_isu_core_data[inst] [9]),
        .Q(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_ifu_isu/skd_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(skd_valid_i_1_n_0),
        .Q(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [0]),
        .Q(\CPU/alu_isu_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][10] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [10]),
        .Q(\CPU/alu_isu_data[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][11] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [11]),
        .Q(\CPU/alu_isu_data[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][12] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [12]),
        .Q(\CPU/alu_isu_data[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][13] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [13]),
        .Q(\CPU/alu_isu_data[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][14] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [14]),
        .Q(\CPU/alu_isu_data[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][15] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [15]),
        .Q(\CPU/alu_isu_data[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][16] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [16]),
        .Q(\CPU/alu_isu_data[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][17] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [17]),
        .Q(\CPU/alu_isu_data[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][18] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [18]),
        .Q(\CPU/alu_isu_data[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][19] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [19]),
        .Q(\CPU/alu_isu_data[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [1]),
        .Q(\CPU/alu_isu_data[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][20] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [20]),
        .Q(\CPU/alu_isu_data[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][21] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [21]),
        .Q(\CPU/alu_isu_data[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][22] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [22]),
        .Q(\CPU/alu_isu_data[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][23] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [23]),
        .Q(\CPU/alu_isu_data[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][24] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [24]),
        .Q(\CPU/alu_isu_data[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][25] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [25]),
        .Q(\CPU/alu_isu_data[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][26] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [26]),
        .Q(\CPU/alu_isu_data[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][27] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [27]),
        .Q(\CPU/alu_isu_data[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][28] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [28]),
        .Q(\CPU/alu_isu_data[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][29] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [29]),
        .Q(\CPU/alu_isu_data[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [2]),
        .Q(\CPU/alu_isu_data[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][30] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [30]),
        .Q(\CPU/alu_isu_data[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][31] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [31]),
        .Q(\CPU/alu_isu_data[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [3]),
        .Q(\CPU/alu_isu_data[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [4]),
        .Q(\CPU/alu_isu_data[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][5] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [5]),
        .Q(\CPU/alu_isu_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][6] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [6]),
        .Q(\CPU/alu_isu_data[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][7] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [7]),
        .Q(\CPU/alu_isu_data[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][8] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [8]),
        .Q(\CPU/alu_isu_data[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[data][9] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\CPU/u_skd_isu_alu/p_0_in [9]),
        .Q(\CPU/alu_isu_data[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[rd][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\reg_data[rd][0]_i_1_n_0 ),
        .Q(\CPU/alu_isu_data[rd] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[rd][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\reg_data[rd][1]_i_1_n_0 ),
        .Q(\CPU/alu_isu_data[rd] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[rd][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\reg_data[rd][2]_i_1_n_0 ),
        .Q(\CPU/alu_isu_data[rd] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[rd][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\reg_data[rd][3]_i_1_n_0 ),
        .Q(\CPU/alu_isu_data[rd] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_data_reg[rd][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1_n_0 ),
        .D(\reg_data[rd][4]_i_2_n_0 ),
        .Q(\CPU/alu_isu_data[rd] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/reg_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_valid_i_1__0_n_0),
        .Q(\CPU/alu_isu_valid ),
        .R(rst));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [0]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][10] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [10]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][11] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [11]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][12] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [12]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][13] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [13]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][14] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [14]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][15] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [15]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [15]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][16] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [16]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][17] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [17]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][18] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [18]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][19] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [19]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [1]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][20] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [20]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][21] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [21]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][22] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [22]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][23] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [23]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][24] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [24]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][25] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [25]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][26] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [26]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][27] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [27]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][28] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [28]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][29] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [29]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [2]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [2]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][30] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [30]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [30]),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][31] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [31]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [3]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [4]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][5] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [5]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][6] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [6]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][7] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [7]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][8] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [8]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[data][9] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_alu_data[data] [9]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[rd][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [0]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[rd][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [1]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[rd][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [2]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][2] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[rd][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [3]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][3] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_data_reg[rd][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [4]),
        .Q(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][4] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_isu_alu/skd_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(skd_valid_i_1__0_n_0),
        .Q(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [0]),
        .Q(\CPU/mul_isu_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][10] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [10]),
        .Q(\CPU/mul_isu_data[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][11] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [11]),
        .Q(\CPU/mul_isu_data[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][12] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [12]),
        .Q(\CPU/mul_isu_data[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][13] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [13]),
        .Q(\CPU/mul_isu_data[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][14] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [14]),
        .Q(\CPU/mul_isu_data[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][15] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [15]),
        .Q(\CPU/mul_isu_data[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][16] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [16]),
        .Q(\CPU/mul_isu_data[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][17] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [17]),
        .Q(\CPU/mul_isu_data[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][18] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [18]),
        .Q(\CPU/mul_isu_data[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][19] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [19]),
        .Q(\CPU/mul_isu_data[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [1]),
        .Q(\CPU/mul_isu_data[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][20] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [20]),
        .Q(\CPU/mul_isu_data[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][21] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [21]),
        .Q(\CPU/mul_isu_data[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][22] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [22]),
        .Q(\CPU/mul_isu_data[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][23] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [23]),
        .Q(\CPU/mul_isu_data[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][24] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [24]),
        .Q(\CPU/mul_isu_data[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][25] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [25]),
        .Q(\CPU/mul_isu_data[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][26] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [26]),
        .Q(\CPU/mul_isu_data[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][27] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [27]),
        .Q(\CPU/mul_isu_data[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][28] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [28]),
        .Q(\CPU/mul_isu_data[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][29] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [29]),
        .Q(\CPU/mul_isu_data[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [2]),
        .Q(\CPU/mul_isu_data[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][30] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [30]),
        .Q(\CPU/mul_isu_data[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][31] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [31]),
        .Q(\CPU/mul_isu_data[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [3]),
        .Q(\CPU/mul_isu_data[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [4]),
        .Q(\CPU/mul_isu_data[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][5] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [5]),
        .Q(\CPU/mul_isu_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][6] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [6]),
        .Q(\CPU/mul_isu_data[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][7] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [7]),
        .Q(\CPU/mul_isu_data[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][8] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [8]),
        .Q(\CPU/mul_isu_data[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[data][9] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/u_skd_mul_isu/p_0_in [9]),
        .Q(\CPU/mul_isu_data[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[rd][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\reg_data[rd][0]_i_1__0_n_0 ),
        .Q(\CPU/mul_isu_data[rd] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[rd][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\reg_data[rd][1]_i_1__0_n_0 ),
        .Q(\CPU/mul_isu_data[rd] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[rd][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\reg_data[rd][2]_i_1__0_n_0 ),
        .Q(\CPU/mul_isu_data[rd] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[rd][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\reg_data[rd][3]_i_1__0_n_0 ),
        .Q(\CPU/mul_isu_data[rd] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_data_reg[rd][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__0_n_0 ),
        .D(\reg_data[rd][4]_i_2__0_n_0 ),
        .Q(\CPU/mul_isu_data[rd] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/reg_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_valid_i_1__1_n_0),
        .Q(\CPU/mul_isu_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [0]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][10] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [10]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][11] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [11]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][12] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [12]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][13] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [13]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][14] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [14]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][15] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [15]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][16] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [16]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][17] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [17]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][18] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [18]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][19] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [19]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [19]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [1]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][20] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [20]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [20]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][21] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [21]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [21]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][22] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [22]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [22]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][23] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [23]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [23]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][24] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [24]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [24]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][25] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [25]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [25]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][26] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [26]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [26]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][27] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [27]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [27]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][28] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [28]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [28]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][29] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [29]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [29]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [2]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][30] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [30]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [30]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][31] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [31]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [31]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [3]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [4]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][5] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [5]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][6] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [6]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][7] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [7]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][8] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [8]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[data][9] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[data] [9]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[data] [9]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[rd][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[rd] [0]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[rd][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[rd] [1]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[rd][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[rd] [2]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][2] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[rd][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[rd] [3]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][3] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_data_reg[rd][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__0_n_0 ),
        .D(\CPU/mul_isu_raw_data[rd] [4]),
        .Q(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][4] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_mul_isu/skd_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(skd_valid_i_1__1_n_0),
        .Q(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [0]),
        .Q(\CPU/urt_isu_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [1]),
        .Q(\CPU/urt_isu_data[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [2]),
        .Q(\CPU/urt_isu_data[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [3]),
        .Q(\CPU/urt_isu_data[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [4]),
        .Q(\CPU/urt_isu_data[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][5] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [5]),
        .Q(\CPU/urt_isu_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][6] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [6]),
        .Q(\CPU/urt_isu_data[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[data][7] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/u_skd_urt_isu/p_0_in [7]),
        .Q(\CPU/urt_isu_data[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[rd][0] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\reg_data[rd][0]_i_1__2_n_0 ),
        .Q(\CPU/urt_isu_data[rd] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[rd][1] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\reg_data[rd][1]_i_1__2_n_0 ),
        .Q(\CPU/urt_isu_data[rd] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[rd][2] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\reg_data[rd][2]_i_1__2_n_0 ),
        .Q(\CPU/urt_isu_data[rd] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[rd][3] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\reg_data[rd][3]_i_1__2_n_0 ),
        .Q(\CPU/urt_isu_data[rd] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_data_reg[rd][4] 
       (.C(clk),
        .CE(\reg_data[rd][4]_i_1__2_n_0 ),
        .D(\reg_data[rd][4]_i_2__2_n_0 ),
        .Q(\CPU/urt_isu_data[rd] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/reg_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(reg_valid_i_1__3_n_0),
        .Q(\CPU/urt_isu_valid ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [0]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [1]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [2]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [3]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [4]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][5] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [5]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][6] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [6]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[data][7] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[data] [31]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[data] [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[rd][0] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[rd] [0]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[rd][1] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[rd] [1]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[rd][2] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[rd] [2]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][2] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[rd][3] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[rd] [3]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][3] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_data_reg[rd][4] 
       (.C(clk),
        .CE(\skd_data[rd][4]_i_1__2_n_0 ),
        .D(\CPU/urt_isu_raw_data[rd] [4]),
        .Q(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][4] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_skd_urt_isu/skd_valid_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(skd_valid_i_1__3_n_0),
        .Q(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\rsp_data_q[data][0]_i_1_n_0 ),
        .Q(\CPU/urt_isu_raw_data[data] [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][1] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/u_urt/RxD_data [1]),
        .Q(\CPU/urt_isu_raw_data[data] [1]),
        .R(\rsp_data_q[data][31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][2] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/u_urt/RxD_data [2]),
        .Q(\CPU/urt_isu_raw_data[data] [2]),
        .R(\rsp_data_q[data][31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][31] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/u_urt/RxD_data [7]),
        .Q(\CPU/urt_isu_raw_data[data] [31]),
        .R(\rsp_data_q[data][31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][3] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/u_urt/RxD_data [3]),
        .Q(\CPU/urt_isu_raw_data[data] [3]),
        .R(\rsp_data_q[data][31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][4] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/u_urt/RxD_data [4]),
        .Q(\CPU/urt_isu_raw_data[data] [4]),
        .R(\rsp_data_q[data][31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][5] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\rsp_data_q[data][5]_i_1_n_0 ),
        .Q(\CPU/urt_isu_raw_data[data] [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[data][6] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/u_urt/RxD_data [6]),
        .Q(\CPU/urt_isu_raw_data[data] [6]),
        .R(\rsp_data_q[data][31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[rd][0] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [0]),
        .Q(\CPU/urt_isu_raw_data[rd] [0]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[rd][1] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [1]),
        .Q(\CPU/urt_isu_raw_data[rd] [1]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[rd][2] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [2]),
        .Q(\CPU/urt_isu_raw_data[rd] [2]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[rd][3] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [3]),
        .Q(\CPU/urt_isu_raw_data[rd] [3]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_data_q_reg[rd][4] 
       (.C(clk),
        .CE(\rsp_data_q[rd][4]_i_1_n_0 ),
        .D(\CPU/isu_bse_req_data[extra] [4]),
        .Q(\CPU/urt_isu_raw_data[rd] [4]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/rsp_valid_q_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(rsp_valid_q_i_1_n_0),
        .Q(\CPU/u_urt/rsp_valid_q_reg_n_0 ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[0] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [0]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[0] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[1] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [1]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[1] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[2] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [2]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[2] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[3] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [3]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[3] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[4] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [4]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[4] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[5] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [5]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[5] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[6] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [6]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[6] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_data_q_reg[7] 
       (.C(clk),
        .CE(\CPU/u_urt/tx_data_q ),
        .D(\CPU/u_urt/req_wbyte [7]),
        .Q(\CPU/u_urt/tx_data_q_reg_n_0_[7] ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_on_q_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(tx_on_q_i_1_n_0),
        .Q(\CPU/u_urt/tx_on_q_reg_n_0 ),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/tx_start_q_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(tx_start_q_i_1_n_0),
        .Q(\CPU/u_urt/tx_start_q ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[0] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\FSM_onehot_RxD_state[0]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/OversamplingCnt0 ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[10] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[9] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[10] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[1] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/OversamplingCnt0 ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[1] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[2] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[1] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[2] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[3] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[2] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[3] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[4] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[3] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[4] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[5] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[4] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[5] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[6] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[5] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[6] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[7] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[6] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[7] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[8] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[7] ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[8] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00010000000,iSTATE0:10000000000,iSTATE1:00000100000,iSTATE2:00001000000,iSTATE3:00000010000,iSTATE4:00000000010,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg[9] 
       (.C(clk),
        .CE(\FSM_onehot_RxD_state[10]_i_1_n_0 ),
        .D(\FSM_onehot_RxD_state[9]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[9] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_receiver/Filter_cnt_reg[0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\u_async_receiver/Filter_cnt[0]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_receiver/Filter_cnt_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\u_async_receiver/Filter_cnt[1]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/OversamplingCnt_reg[0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\u_async_receiver/OversamplingCnt[0]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/OversamplingCnt_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\u_async_receiver/OversamplingCnt[1]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/OversamplingCnt_reg[2] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\u_async_receiver/OversamplingCnt[2]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_receiver/RxD_bit_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(RxD_bit_i_1_n_0),
        .Q(\CPU/u_urt/u_async_receiver/RxD_bit_reg_n_0 ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_ready_reg 
       (.C(clk),
        .CE(\<const1> ),
        .D(RxD_data_ready_i_1_n_0),
        .Q(\CPU/u_urt/rxd_data_ready ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[0] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [1]),
        .Q(\CPU/u_urt/RxD_data [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[1] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [2]),
        .Q(\CPU/u_urt/RxD_data [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[2] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [3]),
        .Q(\CPU/u_urt/RxD_data [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[3] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [4]),
        .Q(\CPU/u_urt/RxD_data [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[4] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [5]),
        .Q(\CPU/u_urt/RxD_data [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[5] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [6]),
        .Q(\CPU/u_urt/RxD_data [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[6] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/RxD_data [7]),
        .Q(\CPU/u_urt/RxD_data [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/RxD_data_reg[7] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/RxD_data0 ),
        .D(\CPU/u_urt/u_async_receiver/RxD_bit_reg_n_0 ),
        .Q(\CPU/u_urt/RxD_data [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_receiver/RxD_sync_reg[0] 
       (.C(clk),
        .CE(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .D(rxd_IBUF),
        .Q(\CPU/u_urt/u_async_receiver/RxD_sync_reg_n_0_[0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_receiver/RxD_sync_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\u_async_receiver/RxD_sync[1]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/p_0_in8_in ),
        .R(\<const0> ));
  LUT1 #(
    .INIT(2'h1)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[0]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [0]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[0]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hA888888888888888)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2 
       (.I0(\CPU/u_urt/Acc__0 [5]),
        .I1(\CPU/u_urt/Acc__0 [4]),
        .I2(\CPU/u_urt/Acc__0 [3]),
        .I3(\CPU/u_urt/Acc__0 [1]),
        .I4(\CPU/u_urt/Acc__0 [0]),
        .I5(\CPU/u_urt/Acc__0 [2]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair144" *) 
  LUT3 #(
    .INIT(8'h1E)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[12]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [11]),
        .I1(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc__0 [12]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[12]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair48" *) 
  LUT4 #(
    .INIT(16'h1FE0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[13]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc__0 [11]),
        .I2(\CPU/u_urt/Acc__0 [12]),
        .I3(\CPU/u_urt/Acc__0 [13]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[13]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair48" *) 
  LUT5 #(
    .INIT(32'h57FFA800)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[14]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [12]),
        .I1(\CPU/u_urt/Acc__0 [11]),
        .I2(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ),
        .I3(\CPU/u_urt/Acc__0 [13]),
        .I4(\CPU/u_urt/Acc__0 [14]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[14]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h57FFFFFFA8000000)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [13]),
        .I1(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc__0 [11]),
        .I3(\CPU/u_urt/Acc__0 [12]),
        .I4(\CPU/u_urt/Acc__0 [14]),
        .I5(\CPU/u_urt/Acc__0 [15]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFF800000)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2 
       (.I0(\CPU/u_urt/Acc__0 [6]),
        .I1(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc__0 [7]),
        .I3(\CPU/u_urt/Acc__0 [8]),
        .I4(\CPU/u_urt/Acc__0 [9]),
        .I5(\CPU/u_urt/Acc__0 [10]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair143" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[16]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc__0 [16]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[16]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair143" *) 
  LUT3 #(
    .INIT(8'h78)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[17]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc__0 [16]),
        .I2(\CPU/u_urt/Acc__0 [17]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[17]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair93" *) 
  LUT4 #(
    .INIT(16'h7F80)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[18]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [16]),
        .I1(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc__0 [17]),
        .I3(\CPU/u_urt/Acc__0 [18]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[18]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair93" *) 
  LUT4 #(
    .INIT(16'h8000)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [18]),
        .I1(\CPU/u_urt/Acc__0 [16]),
        .I2(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2_n_0 ),
        .I3(\CPU/u_urt/Acc__0 [17]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h8880000000000000)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2 
       (.I0(\CPU/u_urt/Acc__0 [15]),
        .I1(\CPU/u_urt/Acc__0 [13]),
        .I2(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_2_n_0 ),
        .I3(\CPU/u_urt/Acc__0 [11]),
        .I4(\CPU/u_urt/Acc__0 [12]),
        .I5(\CPU/u_urt/Acc__0 [14]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair166" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[1]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [0]),
        .I1(\CPU/u_urt/Acc__0 [1]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[1]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair166" *) 
  LUT3 #(
    .INIT(8'h78)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[2]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [0]),
        .I1(\CPU/u_urt/Acc__0 [1]),
        .I2(\CPU/u_urt/Acc__0 [2]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[2]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair71" *) 
  LUT4 #(
    .INIT(16'h7F80)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[3]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [1]),
        .I1(\CPU/u_urt/Acc__0 [0]),
        .I2(\CPU/u_urt/Acc__0 [2]),
        .I3(\CPU/u_urt/Acc__0 [3]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[3]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h15555555EAAAAAAA)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[5]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [4]),
        .I1(\CPU/u_urt/Acc__0 [3]),
        .I2(\CPU/u_urt/Acc__0 [1]),
        .I3(\CPU/u_urt/Acc__0 [0]),
        .I4(\CPU/u_urt/Acc__0 [2]),
        .I5(\CPU/u_urt/Acc__0 [5]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[5]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair145" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[6]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc__0 [6]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[6]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair145" *) 
  LUT3 #(
    .INIT(8'h78)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[7]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc__0 [6]),
        .I2(\CPU/u_urt/Acc__0 [7]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[7]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair51" *) 
  LUT5 #(
    .INIT(32'h1555EAAA)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc[9]_i_1 
       (.I0(\CPU/u_urt/Acc__0 [8]),
        .I1(\CPU/u_urt/Acc__0 [7]),
        .I2(\CPU/u_urt/u_async_receiver/tickgen/Acc[10]_i_2_n_0 ),
        .I3(\CPU/u_urt/Acc__0 [6]),
        .I4(\CPU/u_urt/Acc__0 [9]),
        .O(\CPU/u_urt/u_async_receiver/tickgen/Acc[9]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[0] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[0]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [0]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[10] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\Acc[10]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [10]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[11] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\Acc[11]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [11]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[12] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[12]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [12]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[13] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[13]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [13]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[14] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[14]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [14]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[15] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[15]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [15]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[16] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[16]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [16]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[17] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[17]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [17]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[18] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[18]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [18]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[19] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[19]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[1]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [1]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[2] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[2]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [2]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[3] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[3]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [3]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[4] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\Acc[4]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [4]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[5] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[5]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [5]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[6] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[6]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [6]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[7] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[7]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [7]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[8] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\Acc[8]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [8]),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_receiver/tickgen/Acc_reg[9] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/u_async_receiver/tickgen/Acc[9]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc__0 [9]),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b1)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[0] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\FSM_onehot_TxD_state[0]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[10] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[9] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[10] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[1] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[1] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[2] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[1] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[2] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[3] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[2] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[3] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[4] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[3] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[4] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[5] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[4] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[5] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[6] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[5] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[6] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[7] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[6] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[7] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[8] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[7] ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[8] ),
        .R(\<const0> ));
  (* FSM_ENCODED_STATES = "iSTATE:00000000010,iSTATE0:00010000000,iSTATE1:10000000000,iSTATE2:00000100000,iSTATE3:00001000000,iSTATE4:00000010000,iSTATE5:00000000001,iSTATE6:00000001000,iSTATE7:00000000100,iSTATE8:01000000000,iSTATE9:00100000000" *) 
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg[9] 
       (.C(clk),
        .CE(\FSM_onehot_TxD_state[10]_i_1_n_0 ),
        .D(\FSM_onehot_TxD_state[9]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[9] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[0] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[0]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[0] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[1] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[1]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[1] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[2] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[2]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[2] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[3] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[3]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[3] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[4] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[4]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[4] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[5] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[5]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[5] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[6] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[6]_i_1_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[6] ),
        .R(\<const0> ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/TxD_shift_reg[7] 
       (.C(clk),
        .CE(\TxD_shift[7]_i_1_n_0 ),
        .D(\TxD_shift[7]_i_2_n_0 ),
        .Q(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[7] ),
        .R(\<const0> ));
  (* SOFT_HLUTNM = "soft_lutpair92" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[10]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc [10]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [10]));
  (* SOFT_HLUTNM = "soft_lutpair42" *) 
  LUT4 #(
    .INIT(16'hF858)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[11]_i_1 
       (.I0(\CPU/u_urt/Acc [10]),
        .I1(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc [11]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [11]));
  (* SOFT_HLUTNM = "soft_lutpair42" *) 
  LUT5 #(
    .INIT(32'hFF807780)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[12]_i_1 
       (.I0(\CPU/u_urt/Acc [10]),
        .I1(\CPU/u_urt/Acc [11]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I3(\CPU/u_urt/Acc [12]),
        .I4(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [12]));
  LUT6 #(
    .INIT(64'hFFFF80007F7F8000)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[13]_i_1 
       (.I0(\CPU/u_urt/Acc [11]),
        .I1(\CPU/u_urt/Acc [10]),
        .I2(\CPU/u_urt/Acc [12]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I4(\CPU/u_urt/Acc [13]),
        .I5(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [13]));
  (* SOFT_HLUTNM = "soft_lutpair92" *) 
  LUT4 #(
    .INIT(16'hF2C2)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[14]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/u_async_transmitter/tickgen/Acc[14]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc [14]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [14]));
  LUT4 #(
    .INIT(16'h7FFF)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[14]_i_2 
       (.I0(\CPU/u_urt/Acc [12]),
        .I1(\CPU/u_urt/Acc [10]),
        .I2(\CPU/u_urt/Acc [11]),
        .I3(\CPU/u_urt/Acc [13]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[14]_i_2_n_0 ));
  LUT4 #(
    .INIT(16'hF2C2)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[15]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/u_async_transmitter/tickgen/Acc[15]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc [15]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [15]));
  LUT5 #(
    .INIT(32'h7FFFFFFF)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[15]_i_2 
       (.I0(\CPU/u_urt/Acc [13]),
        .I1(\CPU/u_urt/Acc [11]),
        .I2(\CPU/u_urt/Acc [10]),
        .I3(\CPU/u_urt/Acc [12]),
        .I4(\CPU/u_urt/Acc [14]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[15]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair43" *) 
  LUT4 #(
    .INIT(16'hF2C2)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[16]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3_n_0 ),
        .I2(\CPU/u_urt/Acc [16]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [16]));
  (* SOFT_HLUTNM = "soft_lutpair43" *) 
  LUT5 #(
    .INIT(32'hFF08F308)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[17]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc [16]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3_n_0 ),
        .I3(\CPU/u_urt/Acc [17]),
        .I4(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [17]));
  LUT6 #(
    .INIT(64'hFFFF0800F3FF0800)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc [17]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3_n_0 ),
        .I3(\CPU/u_urt/Acc [16]),
        .I4(\CPU/u_urt/Acc [18]),
        .I5(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ),
        .O(\CPU/u_urt/p_1_in [18]));
  LUT4 #(
    .INIT(16'h10FF)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2 
       (.I0(\CPU/u_urt/Acc [7]),
        .I1(\CPU/u_urt/Acc [8]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_2_n_0 ),
        .I3(\CPU/u_urt/Acc [9]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[18]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h00800000)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_1 
       (.I0(\CPU/u_urt/Acc [18]),
        .I1(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ),
        .I2(\CPU/u_urt/Acc [17]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3_n_0 ),
        .I4(\CPU/u_urt/Acc [16]),
        .O(\CPU/u_urt/p_1_in [19]));
  LUT5 #(
    .INIT(32'hFEEE0000)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2 
       (.I0(\CPU/u_urt/Acc [7]),
        .I1(\CPU/u_urt/Acc [8]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_3_n_0 ),
        .I3(\CPU/u_urt/Acc [6]),
        .I4(\CPU/u_urt/Acc [9]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h7FFFFFFFFFFFFFFF)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3 
       (.I0(\CPU/u_urt/Acc [14]),
        .I1(\CPU/u_urt/Acc [12]),
        .I2(\CPU/u_urt/Acc [10]),
        .I3(\CPU/u_urt/Acc [11]),
        .I4(\CPU/u_urt/Acc [13]),
        .I5(\CPU/u_urt/Acc [15]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[19]_i_3_n_0 ));
  LUT1 #(
    .INIT(2'h1)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[1]_i_1 
       (.I0(\CPU/u_urt/Acc [1]),
        .O(\CPU/u_urt/p_1_in [1]));
  LUT2 #(
    .INIT(4'h6)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[2]_i_1 
       (.I0(\CPU/u_urt/Acc [1]),
        .I1(\CPU/u_urt/Acc [2]),
        .O(\CPU/u_urt/p_1_in [2]));
  (* SOFT_HLUTNM = "soft_lutpair96" *) 
  LUT4 #(
    .INIT(16'h7F80)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[4]_i_1 
       (.I0(\CPU/u_urt/Acc [3]),
        .I1(\CPU/u_urt/Acc [1]),
        .I2(\CPU/u_urt/Acc [2]),
        .I3(\CPU/u_urt/Acc [4]),
        .O(\CPU/u_urt/p_1_in [4]));
  LUT5 #(
    .INIT(32'h80007FFF)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[5]_i_1 
       (.I0(\CPU/u_urt/Acc [4]),
        .I1(\CPU/u_urt/Acc [2]),
        .I2(\CPU/u_urt/Acc [1]),
        .I3(\CPU/u_urt/Acc [3]),
        .I4(\CPU/u_urt/Acc [5]),
        .O(\CPU/u_urt/p_1_in [5]));
  LUT6 #(
    .INIT(64'h555555556AAAAAAA)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[6]_i_1 
       (.I0(\CPU/u_urt/Acc [6]),
        .I1(\CPU/u_urt/Acc [3]),
        .I2(\CPU/u_urt/Acc [4]),
        .I3(\CPU/u_urt/Acc [1]),
        .I4(\CPU/u_urt/Acc [2]),
        .I5(\CPU/u_urt/Acc [5]),
        .O(\CPU/u_urt/p_1_in [6]));
  LUT6 #(
    .INIT(64'hA999999955555555)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[7]_i_1 
       (.I0(\CPU/u_urt/Acc [7]),
        .I1(\CPU/u_urt/Acc [5]),
        .I2(\CPU/u_urt/Acc [3]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[7]_i_2_n_0 ),
        .I4(\CPU/u_urt/Acc [4]),
        .I5(\CPU/u_urt/Acc [6]),
        .O(\CPU/u_urt/p_1_in [7]));
  LUT2 #(
    .INIT(4'h8)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[7]_i_2 
       (.I0(\CPU/u_urt/Acc [1]),
        .I1(\CPU/u_urt/Acc [2]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[7]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hFC22CC22)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[8]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc [7]),
        .I2(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_3_n_0 ),
        .I3(\CPU/u_urt/Acc [8]),
        .I4(\CPU/u_urt/Acc [6]),
        .O(\CPU/u_urt/p_1_in [8]));
  LUT6 #(
    .INIT(64'h333333333333B888)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_2_n_0 ),
        .I1(\CPU/u_urt/Acc [9]),
        .I2(\CPU/u_urt/Acc [6]),
        .I3(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_3_n_0 ),
        .I4(\CPU/u_urt/Acc [8]),
        .I5(\CPU/u_urt/Acc [7]),
        .O(\CPU/u_urt/p_1_in [9]));
  LUT6 #(
    .INIT(64'h15555555FFFFFFFF)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_2 
       (.I0(\CPU/u_urt/Acc [5]),
        .I1(\CPU/u_urt/Acc [3]),
        .I2(\CPU/u_urt/Acc [1]),
        .I3(\CPU/u_urt/Acc [2]),
        .I4(\CPU/u_urt/Acc [4]),
        .I5(\CPU/u_urt/Acc [6]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hFFFF8000)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_3 
       (.I0(\CPU/u_urt/Acc [3]),
        .I1(\CPU/u_urt/Acc [4]),
        .I2(\CPU/u_urt/Acc [1]),
        .I3(\CPU/u_urt/Acc [2]),
        .I4(\CPU/u_urt/Acc [5]),
        .O(\CPU/u_urt/u_async_transmitter/tickgen/Acc[9]_i_3_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[10] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [10]),
        .Q(\CPU/u_urt/Acc [10]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[11] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [11]),
        .Q(\CPU/u_urt/Acc [11]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[12] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [12]),
        .Q(\CPU/u_urt/Acc [12]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[13] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [13]),
        .Q(\CPU/u_urt/Acc [13]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[14] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [14]),
        .Q(\CPU/u_urt/Acc [14]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[15] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [15]),
        .Q(\CPU/u_urt/Acc [15]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[16] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [16]),
        .Q(\CPU/u_urt/Acc [16]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[17] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [17]),
        .Q(\CPU/u_urt/Acc [17]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[18] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [18]),
        .Q(\CPU/u_urt/Acc [18]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[19] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [19]),
        .Q(\CPU/u_urt/u_async_transmitter/BitTick ),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDSE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[1] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [1]),
        .Q(\CPU/u_urt/Acc [1]),
        .S(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[2] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [2]),
        .Q(\CPU/u_urt/Acc [2]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[3] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\Acc[3]_i_1_n_0 ),
        .Q(\CPU/u_urt/Acc [3]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[4] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [4]),
        .Q(\CPU/u_urt/Acc [4]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDSE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[5] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [5]),
        .Q(\CPU/u_urt/Acc [5]),
        .S(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[6] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [6]),
        .Q(\CPU/u_urt/Acc [6]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDSE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[7] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [7]),
        .Q(\CPU/u_urt/Acc [7]),
        .S(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDSE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[8] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [8]),
        .Q(\CPU/u_urt/Acc [8]),
        .S(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  FDRE #(
    .INIT(1'b0)) 
    \CPU/u_urt/u_async_transmitter/tickgen/Acc_reg[9] 
       (.C(clk),
        .CE(\<const1> ),
        .D(\CPU/u_urt/p_1_in [9]),
        .Q(\CPU/u_urt/Acc [9]),
        .R(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ));
  LUT6 #(
    .INIT(64'hFFFFFFFFF7FF0000)) 
    \FSM_onehot_RxD_state[0]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I4(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[8] ),
        .I5(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[10] ),
        .O(\FSM_onehot_RxD_state[0]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFEEFE00F000F0)) 
    \FSM_onehot_RxD_state[10]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/RxD_state_reg ),
        .I1(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[10] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt0 ),
        .I3(\CPU/u_urt/u_async_receiver/RxD_bit_reg_n_0 ),
        .I4(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[1] ),
        .I5(\CPU/u_urt/u_async_receiver/p_0_in6_out ),
        .O(\FSM_onehot_RxD_state[10]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    \FSM_onehot_RxD_state[10]_i_2 
       (.I0(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[5] ),
        .I1(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[4] ),
        .I2(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[3] ),
        .I3(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[2] ),
        .I4(\FSM_onehot_RxD_state[10]_i_4_n_0 ),
        .O(\CPU/u_urt/u_async_receiver/RxD_state_reg ));
  LUT4 #(
    .INIT(16'h0800)) 
    \FSM_onehot_RxD_state[10]_i_3 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .O(\CPU/u_urt/u_async_receiver/p_0_in6_out ));
  LUT4 #(
    .INIT(16'hFFFE)) 
    \FSM_onehot_RxD_state[10]_i_4 
       (.I0(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[6] ),
        .I1(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[7] ),
        .I2(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[9] ),
        .I3(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[8] ),
        .O(\FSM_onehot_RxD_state[10]_i_4_n_0 ));
  LUT5 #(
    .INIT(32'h08000000)) 
    \FSM_onehot_RxD_state[9]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[8] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I4(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .O(\FSM_onehot_RxD_state[9]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair167" *) 
  LUT3 #(
    .INIT(8'hF4)) 
    \FSM_onehot_TxD_state[0]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/BitTick ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[8] ),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[10] ),
        .O(\FSM_onehot_TxD_state[0]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFEEEF000F000)) 
    \FSM_onehot_TxD_state[10]_i_1 
       (.I0(\FSM_onehot_TxD_state[10]_i_2_n_0 ),
        .I1(txd_OBUF_inst_i_3_n_0),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I3(\CPU/u_urt/tx_start_q ),
        .I4(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[10] ),
        .I5(\CPU/u_urt/u_async_transmitter/BitTick ),
        .O(\FSM_onehot_TxD_state[10]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    \FSM_onehot_TxD_state[10]_i_2 
       (.I0(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[8] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[9] ),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[7] ),
        .I3(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[6] ),
        .I4(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[1] ),
        .O(\FSM_onehot_TxD_state[10]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair167" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \FSM_onehot_TxD_state[9]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[8] ),
        .I1(\CPU/u_urt/u_async_transmitter/BitTick ),
        .O(\FSM_onehot_TxD_state[9]_i_1_n_0 ));
  GND GND
       (.G(\<const0> ));
  GND GND_1
       (.G(GND_2));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    IFU_inst_reg_0_63_0_2_i_1
       (.I0(IFU_inst_reg_0_63_0_2_i_5_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I2(\CPU/u_ifu/p_0_in [0]),
        .I3(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .O(\CPU/u_ifu/inst_cmp [0]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_10
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [11]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [11]),
        .O(\CPU/u_ifu/p_0_in [1]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_11
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [1]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [1]),
        .O(IFU_inst_reg_0_63_0_2_i_11_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_12
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [28]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [28]),
        .O(IFU_inst_reg_0_63_0_2_i_12_n_0));
  LUT3 #(
    .INIT(8'h80)) 
    IFU_inst_reg_0_63_0_2_i_13
       (.I0(\CPU/u_ifu/p_0_in0_out [1]),
        .I1(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_0_2_i_13_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_14
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [12]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [12]),
        .O(\CPU/u_ifu/p_0_in [2]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_15
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [2]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [2]),
        .O(IFU_inst_reg_0_63_0_2_i_15_n_0));
  LUT3 #(
    .INIT(8'h80)) 
    IFU_inst_reg_0_63_0_2_i_16
       (.I0(\CPU/u_ifu/p_0_in0_out [2]),
        .I1(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_0_2_i_16_n_0));
  CARRY4 IFU_inst_reg_0_63_0_2_i_17
       (.CI(\<const0> ),
        .CO({IFU_inst_reg_0_63_0_2_i_17_n_0,IFU_inst_reg_0_63_0_2_i_17_n_1,IFU_inst_reg_0_63_0_2_i_17_n_2,IFU_inst_reg_0_63_0_2_i_17_n_3}),
        .CYINIT(\<const0> ),
        .DI(\CPU/u_ifu/reg_rsp_off_reg [5:2]),
        .O(\CPU/u_ifu/p_0_in0_out [3:0]),
        .S({IFU_inst_reg_0_63_0_2_i_19_n_0,IFU_inst_reg_0_63_0_2_i_20_n_0,IFU_inst_reg_0_63_0_2_i_21_n_0,IFU_inst_reg_0_63_0_2_i_22_n_0}));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_18
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [24]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [24]),
        .O(\CPU/u_ifu/p_0_in [14]));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_0_2_i_19
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [5]),
        .I1(\CPU/u_ifu/p_0_in [3]),
        .O(IFU_inst_reg_0_63_0_2_i_19_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFF00B8F0B8)) 
    IFU_inst_reg_0_63_0_2_i_2
       (.I0(\CPU/u_ifu/p_0_in [1]),
        .I1(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_13_n_0),
        .O(\CPU/u_ifu/inst_cmp [1]));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_0_2_i_20
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [4]),
        .I1(\CPU/u_ifu/p_0_in [2]),
        .O(IFU_inst_reg_0_63_0_2_i_20_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_0_2_i_21
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .I1(\CPU/u_ifu/p_0_in [1]),
        .O(IFU_inst_reg_0_63_0_2_i_21_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_0_2_i_22
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .I1(\CPU/u_ifu/p_0_in [0]),
        .O(IFU_inst_reg_0_63_0_2_i_22_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFF00B8F0B8)) 
    IFU_inst_reg_0_63_0_2_i_3
       (.I0(\CPU/u_ifu/p_0_in [2]),
        .I1(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_16_n_0),
        .O(\CPU/u_ifu/inst_cmp [2]));
  LUT2 #(
    .INIT(4'h2)) 
    IFU_inst_reg_0_63_0_2_i_4
       (.I0(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I1(rst),
        .O(IFU_inst_reg_0_63_0_2_i_4_n_0));
  LUT5 #(
    .INIT(32'hAFCFA0C0)) 
    IFU_inst_reg_0_63_0_2_i_5
       (.I0(\CPU/u_ifu/p_0_in0_out [0]),
        .I1(IFU_inst_reg_0_63_27_28_i_3_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .O(IFU_inst_reg_0_63_0_2_i_5_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_6
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [30]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [30]),
        .O(IFU_inst_reg_0_63_0_2_i_6_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_7
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [10]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [10]),
        .O(\CPU/u_ifu/p_0_in [0]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h8)) 
    IFU_inst_reg_0_63_0_2_i_8
       (.I0(\CPU/u_ifu/p_0_in [14]),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .O(IFU_inst_reg_0_63_0_2_i_8_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_0_2_i_9
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [0]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [0]),
        .O(IFU_inst_reg_0_63_0_2_i_9_n_0));
  LUT4 #(
    .INIT(16'h00AE)) 
    IFU_inst_reg_0_63_12_14_i_1
       (.I0(IFU_inst_reg_0_63_12_14_i_4_n_0),
        .I1(\CPU/u_ifu/p_0_in [2]),
        .I2(IFU_inst_reg_0_63_9_11_i_8_n_0),
        .I3(IFU_inst_reg_0_63_12_14_i_5_n_0),
        .O(\CPU/u_ifu/inst_cmp [12]));
  LUT5 #(
    .INIT(32'hBBBB8B88)) 
    IFU_inst_reg_0_63_12_14_i_2
       (.I0(IFU_inst_reg_0_63_12_14_i_6_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I2(IFU_inst_reg_0_63_9_11_i_8_n_0),
        .I3(\CPU/u_ifu/p_0_in [3]),
        .I4(IFU_inst_reg_0_63_12_14_i_7_n_0),
        .O(\CPU/u_ifu/inst_cmp [13]));
  LUT5 #(
    .INIT(32'hBBBB8B88)) 
    IFU_inst_reg_0_63_12_14_i_3
       (.I0(IFU_inst_reg_0_63_12_14_i_8_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I2(IFU_inst_reg_0_63_9_11_i_8_n_0),
        .I3(\CPU/u_ifu/p_0_in [4]),
        .I4(IFU_inst_reg_0_63_12_14_i_9_n_0),
        .O(\CPU/u_ifu/inst_cmp [14]));
  LUT6 #(
    .INIT(64'hFFFFFFFFFF202020)) 
    IFU_inst_reg_0_63_12_14_i_4
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_10_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .O(IFU_inst_reg_0_63_12_14_i_4_n_0));
  LUT6 #(
    .INIT(64'h0300CF0047004700)) 
    IFU_inst_reg_0_63_12_14_i_5
       (.I0(\CPU/u_ifu/p_0_in0_out [2]),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [2]),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_12_14_i_5_n_0));
  LUT5 #(
    .INIT(32'hB8FCB830)) 
    IFU_inst_reg_0_63_12_14_i_6
       (.I0(IFU_inst_reg_0_63_3_5_i_5_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [3]),
        .I3(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I4(\CPU/u_ifu/p_0_in0_out [3]),
        .O(IFU_inst_reg_0_63_12_14_i_6_n_0));
  LUT5 #(
    .INIT(32'hFF202020)) 
    IFU_inst_reg_0_63_12_14_i_7
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_13_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_5_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .O(IFU_inst_reg_0_63_12_14_i_7_n_0));
  LUT5 #(
    .INIT(32'hB8FCB830)) 
    IFU_inst_reg_0_63_12_14_i_8
       (.I0(IFU_inst_reg_0_63_3_5_i_8_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [4]),
        .I3(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I4(\CPU/u_ifu/p_0_in0_out [4]),
        .O(IFU_inst_reg_0_63_12_14_i_8_n_0));
  LUT5 #(
    .INIT(32'hFF202020)) 
    IFU_inst_reg_0_63_12_14_i_9
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I2(IFU_inst_reg_0_63_9_11_i_6_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_8_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .O(IFU_inst_reg_0_63_12_14_i_9_n_0));
  LUT5 #(
    .INIT(32'hCFAAC0AA)) 
    IFU_inst_reg_0_63_15_17_i_1
       (.I0(IFU_inst_reg_0_63_15_17_i_4_n_0),
        .I1(\CPU/u_ifu/p_0_in0_out [5]),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(\CPU/u_ifu/p_0_in [5]),
        .O(\CPU/u_ifu/inst_cmp [15]));
  LUT5 #(
    .INIT(32'h003AFF3A)) 
    IFU_inst_reg_0_63_15_17_i_10
       (.I0(IFU_inst_reg_0_63_15_17_i_17_n_0),
        .I1(\CPU/u_ifu/p_0_in [7]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I4(\CPU/u_ifu/p_0_in [2]),
        .O(IFU_inst_reg_0_63_15_17_i_10_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_15_17_i_11
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [17]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [17]),
        .O(\CPU/u_ifu/p_0_in [7]));
  LUT4 #(
    .INIT(16'h5554)) 
    IFU_inst_reg_0_63_15_17_i_12
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(\CPU/u_ifu/p_0_in [12]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(\CPU/u_ifu/p_0_in [10]),
        .O(IFU_inst_reg_0_63_15_17_i_12_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_15_17_i_13
       (.I0(\CPU/ifu_bse_req_data[addr] [9]),
        .I1(\CPU/u_ifu/p_0_in [7]),
        .O(IFU_inst_reg_0_63_15_17_i_13_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_15_17_i_14
       (.I0(\CPU/ifu_bse_req_data[addr] [8]),
        .I1(\CPU/u_ifu/p_0_in [6]),
        .O(IFU_inst_reg_0_63_15_17_i_14_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_15_17_i_15
       (.I0(\CPU/ifu_bse_req_data[addr] [7]),
        .I1(\CPU/u_ifu/p_0_in [5]),
        .O(IFU_inst_reg_0_63_15_17_i_15_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_15_17_i_16
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [6]),
        .I1(\CPU/u_ifu/p_0_in [4]),
        .O(IFU_inst_reg_0_63_15_17_i_16_n_0));
  LUT6 #(
    .INIT(64'h0000FFFFDFDDFFDD)) 
    IFU_inst_reg_0_63_15_17_i_17
       (.I0(\CPU/u_ifu/p_0_in [10]),
        .I1(\CPU/u_ifu/p_0_in [9]),
        .I2(\CPU/u_ifu/p_0_in [5]),
        .I3(\CPU/u_ifu/p_0_in [6]),
        .I4(\CPU/u_ifu/p_0_in [8]),
        .I5(\CPU/u_ifu/p_0_in [12]),
        .O(IFU_inst_reg_0_63_15_17_i_17_n_0));
  LUT6 #(
    .INIT(64'hFFFF44F44CFC4CFC)) 
    IFU_inst_reg_0_63_15_17_i_2
       (.I0(IFU_inst_reg_0_63_15_17_i_7_n_0),
        .I1(\CPU/u_ifu/p_0_in [6]),
        .I2(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I3(IFU_inst_reg_0_63_15_17_i_9_n_0),
        .I4(\CPU/u_ifu/p_0_in0_out [6]),
        .I5(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .O(\CPU/u_ifu/inst_cmp [16]));
  LUT5 #(
    .INIT(32'hD5D5CFC0)) 
    IFU_inst_reg_0_63_15_17_i_3
       (.I0(IFU_inst_reg_0_63_15_17_i_10_n_0),
        .I1(\CPU/u_ifu/p_0_in0_out [7]),
        .I2(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I3(\CPU/u_ifu/p_0_in [7]),
        .I4(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .O(\CPU/u_ifu/inst_cmp [17]));
  LUT6 #(
    .INIT(64'hFFFF008FFF880088)) 
    IFU_inst_reg_0_63_15_17_i_4
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(\CPU/u_ifu/p_0_in [0]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I4(\CPU/u_ifu/p_0_in [5]),
        .I5(IFU_inst_reg_0_63_15_17_i_12_n_0),
        .O(IFU_inst_reg_0_63_15_17_i_4_n_0));
  CARRY4 IFU_inst_reg_0_63_15_17_i_5
       (.CI(IFU_inst_reg_0_63_0_2_i_17_n_0),
        .CO({IFU_inst_reg_0_63_15_17_i_5_n_0,IFU_inst_reg_0_63_15_17_i_5_n_1,IFU_inst_reg_0_63_15_17_i_5_n_2,IFU_inst_reg_0_63_15_17_i_5_n_3}),
        .CYINIT(\<const0> ),
        .DI({\CPU/ifu_bse_req_data[addr] [9:7],\CPU/u_ifu/reg_rsp_off_reg [6]}),
        .O(\CPU/u_ifu/p_0_in0_out [7:4]),
        .S({IFU_inst_reg_0_63_15_17_i_13_n_0,IFU_inst_reg_0_63_15_17_i_14_n_0,IFU_inst_reg_0_63_15_17_i_15_n_0,IFU_inst_reg_0_63_15_17_i_16_n_0}));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_15_17_i_6
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [15]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [15]),
        .O(\CPU/u_ifu/p_0_in [5]));
  LUT2 #(
    .INIT(4'hB)) 
    IFU_inst_reg_0_63_15_17_i_7
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .O(IFU_inst_reg_0_63_15_17_i_7_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_15_17_i_8
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [16]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [16]),
        .O(\CPU/u_ifu/p_0_in [6]));
  LUT5 #(
    .INIT(32'h5555FCFF)) 
    IFU_inst_reg_0_63_15_17_i_9
       (.I0(\CPU/u_ifu/p_0_in [1]),
        .I1(\CPU/u_ifu/p_0_in [12]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(\CPU/u_ifu/p_0_in [10]),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .O(IFU_inst_reg_0_63_15_17_i_9_n_0));
  LUT5 #(
    .INIT(32'hD5D5CFC0)) 
    IFU_inst_reg_0_63_18_20_i_1
       (.I0(IFU_inst_reg_0_63_18_20_i_4_n_0),
        .I1(\CPU/u_ifu/p_0_in0_out [8]),
        .I2(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I3(\CPU/u_ifu/p_0_in [8]),
        .I4(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .O(\CPU/u_ifu/inst_cmp [18]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_18_20_i_10
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [20]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [20]),
        .O(\CPU/u_ifu/p_0_in [10]));
  LUT5 #(
    .INIT(32'h0000FDDF)) 
    IFU_inst_reg_0_63_18_20_i_11
       (.I0(\CPU/u_ifu/p_0_in [10]),
        .I1(\CPU/u_ifu/p_0_in [9]),
        .I2(\CPU/u_ifu/p_0_in [8]),
        .I3(\CPU/u_ifu/p_0_in [6]),
        .I4(\CPU/u_ifu/p_0_in [12]),
        .O(IFU_inst_reg_0_63_18_20_i_11_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_18_20_i_12
       (.I0(\CPU/ifu_bse_req_data[addr] [13]),
        .I1(\CPU/u_ifu/p_0_in [11]),
        .O(IFU_inst_reg_0_63_18_20_i_12_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_18_20_i_13
       (.I0(\CPU/ifu_bse_req_data[addr] [12]),
        .I1(\CPU/u_ifu/p_0_in [10]),
        .O(IFU_inst_reg_0_63_18_20_i_13_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_18_20_i_14
       (.I0(\CPU/ifu_bse_req_data[addr] [11]),
        .I1(\CPU/u_ifu/p_0_in [9]),
        .O(IFU_inst_reg_0_63_18_20_i_14_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_18_20_i_15
       (.I0(\CPU/ifu_bse_req_data[addr] [10]),
        .I1(\CPU/u_ifu/p_0_in [8]),
        .O(IFU_inst_reg_0_63_18_20_i_15_n_0));
  LUT6 #(
    .INIT(64'hFFF2FFF0FFF0FFF0)) 
    IFU_inst_reg_0_63_18_20_i_16
       (.I0(\CPU/u_ifu/p_0_in [10]),
        .I1(\CPU/u_ifu/p_0_in [9]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(\CPU/u_ifu/p_0_in [12]),
        .I4(\CPU/u_ifu/p_0_in [8]),
        .I5(\CPU/u_ifu/p_0_in [6]),
        .O(IFU_inst_reg_0_63_18_20_i_16_n_0));
  LUT5 #(
    .INIT(32'hCFAAC0AA)) 
    IFU_inst_reg_0_63_18_20_i_2
       (.I0(IFU_inst_reg_0_63_18_20_i_7_n_0),
        .I1(\CPU/u_ifu/p_0_in0_out [9]),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(\CPU/u_ifu/p_0_in [9]),
        .O(\CPU/u_ifu/inst_cmp [19]));
  LUT6 #(
    .INIT(64'hF5FCFDFC550CDDCC)) 
    IFU_inst_reg_0_63_18_20_i_3
       (.I0(IFU_inst_reg_0_63_18_20_i_9_n_0),
        .I1(\CPU/u_ifu/p_0_in [10]),
        .I2(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I3(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I4(IFU_inst_reg_0_63_15_17_i_7_n_0),
        .I5(\CPU/u_ifu/p_0_in0_out [10]),
        .O(\CPU/u_ifu/inst_cmp [20]));
  LUT5 #(
    .INIT(32'h003AFF3A)) 
    IFU_inst_reg_0_63_18_20_i_4
       (.I0(IFU_inst_reg_0_63_18_20_i_11_n_0),
        .I1(\CPU/u_ifu/p_0_in [8]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I4(\CPU/u_ifu/p_0_in [3]),
        .O(IFU_inst_reg_0_63_18_20_i_4_n_0));
  CARRY4 IFU_inst_reg_0_63_18_20_i_5
       (.CI(IFU_inst_reg_0_63_15_17_i_5_n_0),
        .CO({IFU_inst_reg_0_63_18_20_i_5_n_0,IFU_inst_reg_0_63_18_20_i_5_n_1,IFU_inst_reg_0_63_18_20_i_5_n_2,IFU_inst_reg_0_63_18_20_i_5_n_3}),
        .CYINIT(\<const0> ),
        .DI(\CPU/ifu_bse_req_data[addr] [13:10]),
        .O(\CPU/u_ifu/p_0_in0_out [11:8]),
        .S({IFU_inst_reg_0_63_18_20_i_12_n_0,IFU_inst_reg_0_63_18_20_i_13_n_0,IFU_inst_reg_0_63_18_20_i_14_n_0,IFU_inst_reg_0_63_18_20_i_15_n_0}));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_18_20_i_6
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [18]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [18]),
        .O(\CPU/u_ifu/p_0_in [8]));
  LUT6 #(
    .INIT(64'hFFF0FFCC00F00044)) 
    IFU_inst_reg_0_63_18_20_i_7
       (.I0(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I1(IFU_inst_reg_0_63_18_20_i_16_n_0),
        .I2(\CPU/u_ifu/p_0_in [4]),
        .I3(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I5(\CPU/u_ifu/p_0_in [9]),
        .O(IFU_inst_reg_0_63_18_20_i_7_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_18_20_i_8
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [19]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [19]),
        .O(\CPU/u_ifu/p_0_in [9]));
  LUT6 #(
    .INIT(64'h7777774777777777)) 
    IFU_inst_reg_0_63_18_20_i_9
       (.I0(\CPU/u_ifu/p_0_in [5]),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [10]),
        .I3(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I4(\CPU/u_ifu/p_0_in [12]),
        .I5(\CPU/u_ifu/p_0_in [9]),
        .O(IFU_inst_reg_0_63_18_20_i_9_n_0));
  LUT6 #(
    .INIT(64'hF5FCFDFC550CDDCC)) 
    IFU_inst_reg_0_63_21_23_i_1
       (.I0(IFU_inst_reg_0_63_21_23_i_4_n_0),
        .I1(\CPU/u_ifu/p_0_in [11]),
        .I2(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I3(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I4(IFU_inst_reg_0_63_15_17_i_7_n_0),
        .I5(\CPU/u_ifu/p_0_in0_out [11]),
        .O(\CPU/u_ifu/inst_cmp [21]));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_21_23_i_10
       (.I0(\CPU/ifu_bse_req_data[addr] [14]),
        .I1(\CPU/u_ifu/p_0_in [12]),
        .O(IFU_inst_reg_0_63_21_23_i_10_n_0));
  LUT5 #(
    .INIT(32'hCFAAC0AA)) 
    IFU_inst_reg_0_63_21_23_i_2
       (.I0(IFU_inst_reg_0_63_21_23_i_5_n_0),
        .I1(\CPU/u_ifu/p_0_in0_out [12]),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(\CPU/u_ifu/p_0_in [12]),
        .O(\CPU/u_ifu/inst_cmp [22]));
  LUT6 #(
    .INIT(64'hF444F444F4FFF444)) 
    IFU_inst_reg_0_63_21_23_i_3
       (.I0(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I1(IFU_inst_reg_0_63_21_23_i_7_n_0),
        .I2(\CPU/u_ifu/p_0_in0_out [13]),
        .I3(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I4(\CPU/u_ifu/p_0_in [13]),
        .I5(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .O(\CPU/u_ifu/inst_cmp [23]));
  LUT6 #(
    .INIT(64'h7777774777777777)) 
    IFU_inst_reg_0_63_21_23_i_4
       (.I0(\CPU/u_ifu/p_0_in [6]),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [10]),
        .I3(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I4(\CPU/u_ifu/p_0_in [12]),
        .I5(\CPU/u_ifu/p_0_in [9]),
        .O(IFU_inst_reg_0_63_21_23_i_4_n_0));
  LUT6 #(
    .INIT(64'h00000000AAAA3F00)) 
    IFU_inst_reg_0_63_21_23_i_5
       (.I0(\CPU/u_ifu/p_0_in [7]),
        .I1(\CPU/u_ifu/p_0_in [13]),
        .I2(\CPU/u_ifu/p_0_in [14]),
        .I3(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I5(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .O(IFU_inst_reg_0_63_21_23_i_5_n_0));
  CARRY4 IFU_inst_reg_0_63_21_23_i_6
       (.CI(IFU_inst_reg_0_63_18_20_i_5_n_0),
        .CO({\CPU/u_ifu/p_0_in0_out [15],NLW_IFU_inst_reg_0_63_21_23_i_6_CO_UNCONNECTED[2],IFU_inst_reg_0_63_21_23_i_6_n_2,IFU_inst_reg_0_63_21_23_i_6_n_3}),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\CPU/ifu_bse_req_data[addr] [16:14]}),
        .O(\CPU/u_ifu/p_0_in0_out [14:12]),
        .S({\<const1> ,IFU_inst_reg_0_63_21_23_i_8_n_0,IFU_inst_reg_0_63_21_23_i_9_n_0,IFU_inst_reg_0_63_21_23_i_10_n_0}));
  LUT6 #(
    .INIT(64'h0A030A000A000A00)) 
    IFU_inst_reg_0_63_21_23_i_7
       (.I0(\CPU/u_ifu/p_0_in [8]),
        .I1(\CPU/u_ifu/p_0_in [13]),
        .I2(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I4(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I5(\CPU/u_ifu/p_0_in [14]),
        .O(IFU_inst_reg_0_63_21_23_i_7_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_21_23_i_8
       (.I0(\CPU/ifu_bse_req_data[addr] [16]),
        .I1(\CPU/u_ifu/p_0_in [14]),
        .O(IFU_inst_reg_0_63_21_23_i_8_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    IFU_inst_reg_0_63_21_23_i_9
       (.I0(\CPU/ifu_bse_req_data[addr] [15]),
        .I1(\CPU/u_ifu/p_0_in [13]),
        .O(IFU_inst_reg_0_63_21_23_i_9_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFF0F020F00)) 
    IFU_inst_reg_0_63_24_26_i_1
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I4(\CPU/u_ifu/p_0_in [9]),
        .I5(IFU_inst_reg_0_63_24_26_i_5_n_0),
        .O(\CPU/u_ifu/inst_cmp [24]));
  LUT6 #(
    .INIT(64'h660F990F0F0F000F)) 
    IFU_inst_reg_0_63_24_26_i_2
       (.I0(\CPU/u_ifu/p_0_in0_out [15]),
        .I1(IFU_inst_reg_0_63_24_26_i_6_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .O(\CPU/u_ifu/inst_cmp [25]));
  LUT5 #(
    .INIT(32'hBFBBAAAA)) 
    IFU_inst_reg_0_63_24_26_i_3
       (.I0(IFU_inst_reg_0_63_24_26_i_8_n_0),
        .I1(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I2(\CPU/u_ifu/p_0_in0_out [15]),
        .I3(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I4(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .O(\CPU/u_ifu/inst_cmp [26]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_24_26_i_4
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [29]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [29]),
        .O(IFU_inst_reg_0_63_24_26_i_4_n_0));
  LUT6 #(
    .INIT(64'hF0FF8888F0008888)) 
    IFU_inst_reg_0_63_24_26_i_5
       (.I0(\CPU/u_ifu/p_0_in [13]),
        .I1(IFU_inst_reg_0_63_24_26_i_9_n_0),
        .I2(\CPU/u_ifu/p_0_in0_out [14]),
        .I3(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I5(\CPU/u_ifu/p_0_in [14]),
        .O(IFU_inst_reg_0_63_24_26_i_5_n_0));
  LUT2 #(
    .INIT(4'hB)) 
    IFU_inst_reg_0_63_24_26_i_6
       (.I0(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I1(\CPU/ifu_bse_req_data[addr] [17]),
        .O(IFU_inst_reg_0_63_24_26_i_6_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_24_26_i_7
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [25]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [25]),
        .O(IFU_inst_reg_0_63_24_26_i_7_n_0));
  LUT5 #(
    .INIT(32'hAAAA0002)) 
    IFU_inst_reg_0_63_24_26_i_8
       (.I0(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I1(\CPU/u_ifu/p_0_in [10]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(\CPU/u_ifu/p_0_in [12]),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .O(IFU_inst_reg_0_63_24_26_i_8_n_0));
  LUT4 #(
    .INIT(16'h1000)) 
    IFU_inst_reg_0_63_24_26_i_9
       (.I0(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(\CPU/u_ifu/p_0_in [14]),
        .O(IFU_inst_reg_0_63_24_26_i_9_n_0));
  LUT5 #(
    .INIT(32'h8CCCBCCC)) 
    IFU_inst_reg_0_63_27_28_i_1
       (.I0(IFU_inst_reg_0_63_27_28_i_3_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I4(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .O(\CPU/u_ifu/inst_cmp [27]));
  LUT3 #(
    .INIT(8'hEA)) 
    IFU_inst_reg_0_63_27_28_i_2
       (.I0(IFU_inst_reg_0_63_24_26_i_8_n_0),
        .I1(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(\CPU/u_ifu/inst_cmp [28]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_27_28_i_3
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [26]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [26]),
        .O(IFU_inst_reg_0_63_27_28_i_3_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hFFFFFFFF00B8F0B8)) 
    IFU_inst_reg_0_63_3_5_i_1
       (.I0(\CPU/u_ifu/p_0_in [3]),
        .I1(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_5_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_6_n_0),
        .O(\CPU/u_ifu/inst_cmp [3]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'hE)) 
    IFU_inst_reg_0_63_3_5_i_10
       (.I0(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_8_n_0),
        .O(IFU_inst_reg_0_63_3_5_i_10_n_0));
  LUT3 #(
    .INIT(8'h80)) 
    IFU_inst_reg_0_63_3_5_i_11
       (.I0(\CPU/u_ifu/p_0_in [10]),
        .I1(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .O(IFU_inst_reg_0_63_3_5_i_11_n_0));
  LUT5 #(
    .INIT(32'hE81717E8)) 
    IFU_inst_reg_0_63_3_5_i_12
       (.I0(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I1(\CPU/u_ifu/p_0_in0_out [15]),
        .I2(\CPU/ifu_bse_req_data[addr] [17]),
        .I3(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .I4(\CPU/ifu_bse_req_data[addr] [18]),
        .O(IFU_inst_reg_0_63_3_5_i_12_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_3_5_i_13
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [5]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [5]),
        .O(IFU_inst_reg_0_63_3_5_i_13_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_3_5_i_14
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [27]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [27]),
        .O(IFU_inst_reg_0_63_3_5_i_14_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h8)) 
    IFU_inst_reg_0_63_3_5_i_15
       (.I0(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .O(IFU_inst_reg_0_63_3_5_i_15_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFF00B8F0B8)) 
    IFU_inst_reg_0_63_3_5_i_2
       (.I0(\CPU/u_ifu/p_0_in [4]),
        .I1(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_8_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_9_n_0),
        .O(\CPU/u_ifu/inst_cmp [4]));
  LUT6 #(
    .INIT(64'hFFCCFDFCDDCCDDCC)) 
    IFU_inst_reg_0_63_3_5_i_3
       (.I0(IFU_inst_reg_0_63_3_5_i_10_n_0),
        .I1(IFU_inst_reg_0_63_3_5_i_11_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_12_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_13_n_0),
        .I4(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .O(\CPU/u_ifu/inst_cmp [5]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_3_5_i_4
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [13]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [13]),
        .O(\CPU/u_ifu/p_0_in [3]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_3_5_i_5
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [3]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [3]),
        .O(IFU_inst_reg_0_63_3_5_i_5_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'h80)) 
    IFU_inst_reg_0_63_3_5_i_6
       (.I0(\CPU/u_ifu/p_0_in0_out [3]),
        .I1(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_3_5_i_6_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_3_5_i_7
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [14]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [14]),
        .O(\CPU/u_ifu/p_0_in [4]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_3_5_i_8
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [4]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [4]),
        .O(IFU_inst_reg_0_63_3_5_i_8_n_0));
  LUT3 #(
    .INIT(8'h80)) 
    IFU_inst_reg_0_63_3_5_i_9
       (.I0(\CPU/u_ifu/p_0_in0_out [4]),
        .I1(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_3_5_i_9_n_0));
  LUT6 #(
    .INIT(64'hEAAAEAAAFFFFEAAA)) 
    IFU_inst_reg_0_63_6_8_i_1
       (.I0(IFU_inst_reg_0_63_6_8_i_4_n_0),
        .I1(\CPU/u_ifu/p_0_in [11]),
        .I2(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I4(IFU_inst_reg_0_63_6_8_i_7_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_10_n_0),
        .O(\CPU/u_ifu/inst_cmp [6]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_6_8_i_10
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [7]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [7]),
        .O(IFU_inst_reg_0_63_6_8_i_10_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hC084C0C0C0848484)) 
    IFU_inst_reg_0_63_6_8_i_11_comp_1
       (.I0(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I1(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_16_n_0),
        .I3(IFU_inst_reg_0_63_6_8_i_14_n_0),
        .I4(IFU_inst_reg_0_63_6_8_i_15_n_0_repN),
        .I5(IFU_inst_reg_0_63_6_8_i_15_n_0_repN_1),
        .O(IFU_inst_reg_0_63_6_8_i_11_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_6_8_i_12
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [23]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [23]),
        .O(\CPU/u_ifu/p_0_in [13]));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_6_8_i_13
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [8]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [8]),
        .O(IFU_inst_reg_0_63_6_8_i_13_n_0));
  LUT5 #(
    .INIT(32'hFFE8E800)) 
    IFU_inst_reg_0_63_6_8_i_14
       (.I0(\CPU/ifu_bse_req_data[addr] [17]),
        .I1(\CPU/u_ifu/p_0_in0_out [15]),
        .I2(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I3(\CPU/ifu_bse_req_data[addr] [18]),
        .I4(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_14_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hFEA8FAA0EA80AA00)) 
    IFU_inst_reg_0_63_6_8_i_14_comp
       (.I0(\CPU/ifu_bse_req_data[addr] [19]),
        .I1(\CPU/ifu_bse_req_data[addr] [17]),
        .I2(\CPU/ifu_bse_req_data[addr] [18]),
        .I3(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .I4(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_14_n_0_repN));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h3322CC883020C080)) 
    IFU_inst_reg_0_63_6_8_i_14_comp_1
       (.I0(\CPU/ifu_bse_req_data[addr] [19]),
        .I1(\CPU/ifu_bse_req_data[addr] [17]),
        .I2(\CPU/ifu_bse_req_data[addr] [18]),
        .I3(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .I4(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_14_n_0_repN_1));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT4 #(
    .INIT(16'h1428)) 
    IFU_inst_reg_0_63_6_8_i_15_comp
       (.I0(\CPU/ifu_bse_req_data[addr] [19]),
        .I1(\CPU/ifu_bse_req_data[addr] [20]),
        .I2(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_15_n_0_repN));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT3 #(
    .INIT(8'hE8)) 
    IFU_inst_reg_0_63_6_8_i_15_comp_1
       (.I0(\CPU/ifu_bse_req_data[addr] [19]),
        .I1(\CPU/ifu_bse_req_data[addr] [20]),
        .I2(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_15_n_0_repN_1));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT3 #(
    .INIT(8'hEC)) 
    IFU_inst_reg_0_63_6_8_i_15_comp_2
       (.I0(\CPU/u_ifu/p_0_in0_out [15]),
        .I1(IFU_inst_reg_0_63_6_8_i_14_n_0_repN),
        .I2(IFU_inst_reg_0_63_6_8_i_14_n_0_repN_1),
        .O(IFU_inst_reg_0_63_6_8_i_15_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT3 #(
    .INIT(8'hB1)) 
    IFU_inst_reg_0_63_6_8_i_16_comp
       (.I0(\CPU/u_ifu/p_0_in4_in ),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [4]),
        .I2(\CPU/ext_ifu_rsp_data[rdata] [4]),
        .O(IFU_inst_reg_0_63_6_8_i_16_n_0_repN));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT4 #(
    .INIT(16'hF099)) 
    IFU_inst_reg_0_63_6_8_i_16_comp_1
       (.I0(\CPU/ifu_bse_req_data[addr] [21]),
        .I1(IFU_inst_reg_0_63_3_5_i_5_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_13_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_16_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hFF44FF44CFC4C4CF)) 
    IFU_inst_reg_0_63_6_8_i_2_comp
       (.I0(IFU_inst_reg_0_63_3_5_i_10_n_0),
        .I1(IFU_inst_reg_0_63_6_8_i_10_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I3(IFU_inst_reg_0_63_6_8_i_8_n_0),
        .I4(IFU_inst_reg_0_63_6_8_i_15_n_0),
        .I5(IFU_inst_reg_0_63_6_8_i_8_n_0_repN),
        .O(\CPU/u_ifu/inst_cmp [7]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hEAAAEAAAFFFFEAAA)) 
    IFU_inst_reg_0_63_6_8_i_3
       (.I0(IFU_inst_reg_0_63_6_8_i_11_n_0),
        .I1(\CPU/u_ifu/p_0_in [13]),
        .I2(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I4(IFU_inst_reg_0_63_6_8_i_13_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_10_n_0),
        .O(\CPU/u_ifu/inst_cmp [8]));
  LUT6 #(
    .INIT(64'hFF00969600000000)) 
    IFU_inst_reg_0_63_6_8_i_4
       (.I0(IFU_inst_reg_0_63_6_8_i_14_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .I2(\CPU/ifu_bse_req_data[addr] [19]),
        .I3(IFU_inst_reg_0_63_6_8_i_7_n_0),
        .I4(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_4_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_6_8_i_5
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [21]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [21]),
        .O(\CPU/u_ifu/p_0_in [11]));
  LUT2 #(
    .INIT(4'h1)) 
    IFU_inst_reg_0_63_6_8_i_6
       (.I0(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_6_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_6_8_i_7
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [6]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [6]),
        .O(IFU_inst_reg_0_63_6_8_i_7_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT4 #(
    .INIT(16'h80FF)) 
    IFU_inst_reg_0_63_6_8_i_8_comp
       (.I0(\CPU/u_ifu/p_0_in [12]),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I3(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_8_n_0_repN));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hEAAAD555C000C000)) 
    IFU_inst_reg_0_63_6_8_i_8_comp_1
       (.I0(\CPU/ifu_bse_req_data[addr] [20]),
        .I1(\CPU/u_ifu/p_0_in [12]),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .O(IFU_inst_reg_0_63_6_8_i_8_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_6_8_i_9
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [22]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [22]),
        .O(\CPU/u_ifu/p_0_in [12]));
  LUT6 #(
    .INIT(64'hFFA8FF20FFFFFF20)) 
    IFU_inst_reg_0_63_9_11_i_1
       (.I0(IFU_inst_reg_0_63_3_5_i_15_n_0),
        .I1(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .I2(IFU_inst_reg_0_63_9_11_i_4_n_0),
        .I3(IFU_inst_reg_0_63_9_11_i_5_n_0),
        .I4(IFU_inst_reg_0_63_9_11_i_6_n_0),
        .I5(IFU_inst_reg_0_63_3_5_i_10_n_0),
        .O(\CPU/u_ifu/inst_cmp [9]));
  LUT5 #(
    .INIT(32'hFC0CACAC)) 
    IFU_inst_reg_0_63_9_11_i_10
       (.I0(\CPU/u_ifu/p_0_in0_out [1]),
        .I1(\CPU/u_ifu/p_0_in [1]),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .I4(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_9_11_i_10_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hFF202020)) 
    IFU_inst_reg_0_63_9_11_i_11
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I2(IFU_inst_reg_0_63_6_8_i_7_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_11_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .O(IFU_inst_reg_0_63_9_11_i_11_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'h00AE)) 
    IFU_inst_reg_0_63_9_11_i_2
       (.I0(IFU_inst_reg_0_63_9_11_i_7_n_0),
        .I1(\CPU/u_ifu/p_0_in [0]),
        .I2(IFU_inst_reg_0_63_9_11_i_8_n_0),
        .I3(IFU_inst_reg_0_63_9_11_i_9_n_0),
        .O(\CPU/u_ifu/inst_cmp [10]));
  LUT5 #(
    .INIT(32'hBBBB8B88)) 
    IFU_inst_reg_0_63_9_11_i_3
       (.I0(IFU_inst_reg_0_63_9_11_i_10_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I2(IFU_inst_reg_0_63_9_11_i_8_n_0),
        .I3(\CPU/u_ifu/p_0_in [1]),
        .I4(IFU_inst_reg_0_63_9_11_i_11_n_0),
        .O(\CPU/u_ifu/inst_cmp [11]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hFAE8E8A00517175F)) 
    IFU_inst_reg_0_63_9_11_i_4_comp
       (.I0(\CPU/ifu_bse_req_data[addr] [21]),
        .I1(\CPU/ifu_bse_req_data[addr] [20]),
        .I2(IFU_inst_reg_0_63_3_5_i_5_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_15_n_0),
        .I4(IFU_inst_reg_0_63_6_8_i_15_n_0),
        .I5(IFU_inst_reg_0_63_6_8_i_16_n_0_repN),
        .O(IFU_inst_reg_0_63_9_11_i_4_n_0));
  LUT3 #(
    .INIT(8'h80)) 
    IFU_inst_reg_0_63_9_11_i_5
       (.I0(\CPU/u_ifu/p_0_in [14]),
        .I1(IFU_inst_reg_0_63_6_8_i_6_n_0),
        .I2(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .O(IFU_inst_reg_0_63_9_11_i_5_n_0));
  LUT3 #(
    .INIT(8'hB8)) 
    IFU_inst_reg_0_63_9_11_i_6
       (.I0(\CPU/ext_ifu_rsp_data[rdata] [9]),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(\CPU/bse_ifu_rsp_data[rdata] [9]),
        .O(IFU_inst_reg_0_63_9_11_i_6_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hFFFFFFFFFF202020)) 
    IFU_inst_reg_0_63_9_11_i_7
       (.I0(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I1(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .I2(IFU_inst_reg_0_63_3_5_i_13_n_0),
        .I3(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I4(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .I5(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .O(IFU_inst_reg_0_63_9_11_i_7_n_0));
  LUT6 #(
    .INIT(64'hAAAAAAAAEEEEEEEF)) 
    IFU_inst_reg_0_63_9_11_i_8
       (.I0(IFU_inst_reg_0_63_0_2_i_8_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [12]),
        .I3(IFU_inst_reg_0_63_24_26_i_7_n_0),
        .I4(\CPU/u_ifu/p_0_in [10]),
        .I5(IFU_inst_reg_0_63_24_26_i_4_n_0),
        .O(IFU_inst_reg_0_63_9_11_i_8_n_0));
  LUT6 #(
    .INIT(64'h470047000300CF00)) 
    IFU_inst_reg_0_63_9_11_i_9
       (.I0(IFU_inst_reg_0_63_0_2_i_9_n_0),
        .I1(IFU_inst_reg_0_63_0_2_i_12_n_0),
        .I2(\CPU/u_ifu/p_0_in [0]),
        .I3(IFU_inst_reg_0_63_0_2_i_6_n_0),
        .I4(\CPU/u_ifu/p_0_in0_out [0]),
        .I5(IFU_inst_reg_0_63_3_5_i_14_n_0),
        .O(IFU_inst_reg_0_63_9_11_i_9_n_0));
  LUT2 #(
    .INIT(4'h1)) 
    \IFU_tip[22]_i_1 
       (.I0(rst),
        .I1(\CPU/u_ifu/reg_state_reg_n_0 ),
        .O(\CPU/u_ifu/IFU_tip ));
  LUT5 #(
    .INIT(32'h54005450)) 
    \IFU_valid[0]_i_1 
       (.I0(rst),
        .I1(\IFU_valid[1]_i_2_n_0 ),
        .I2(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I3(\CPU/u_ifu/IFU_valid__0 [0]),
        .I4(\CPU/ifu_bse_req_data[addr] [7]),
        .O(\IFU_valid[0]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h54505400)) 
    \IFU_valid[1]_i_1 
       (.I0(rst),
        .I1(\IFU_valid[1]_i_2_n_0 ),
        .I2(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I3(\CPU/u_ifu/IFU_valid__0 [1]),
        .I4(\CPU/ifu_bse_req_data[addr] [7]),
        .O(\IFU_valid[1]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h2002000000002002)) 
    \IFU_valid[1]_i_2 
       (.I0(\IFU_valid[1]_i_3_n_0 ),
        .I1(\IFU_valid[1]_i_4_n_0 ),
        .I2(\CPU/ifu_isu_core_data[PC] [12]),
        .I3(\CPU/ifu_bse_req_data[addr] [12]),
        .I4(\CPU/ifu_isu_core_data[PC] [13]),
        .I5(\CPU/ifu_bse_req_data[addr] [13]),
        .O(\IFU_valid[1]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h0000000090090000)) 
    \IFU_valid[1]_i_3 
       (.I0(\CPU/ifu_isu_core_data[PC] [17]),
        .I1(\CPU/ifu_bse_req_data[addr] [17]),
        .I2(\CPU/ifu_isu_core_data[PC] [18]),
        .I3(\CPU/ifu_bse_req_data[addr] [18]),
        .I4(\IFU_valid[1]_i_5_n_0 ),
        .I5(\IFU_valid[1]_i_6_n_0 ),
        .O(\IFU_valid[1]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h6FF6FFFFFFFF6FF6)) 
    \IFU_valid[1]_i_4 
       (.I0(\CPU/ifu_isu_core_data[PC] [14]),
        .I1(\CPU/ifu_bse_req_data[addr] [14]),
        .I2(\CPU/ifu_bse_req_data[addr] [10]),
        .I3(\CPU/ifu_isu_core_data[PC] [10]),
        .I4(\CPU/ifu_bse_req_data[addr] [11]),
        .I5(\CPU/ifu_isu_core_data[PC] [11]),
        .O(\IFU_valid[1]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h9099900009000999)) 
    \IFU_valid[1]_i_5 
       (.I0(\CPU/ifu_isu_core_data[PC] [15]),
        .I1(\CPU/ifu_bse_req_data[addr] [15]),
        .I2(\CPU/redirect_data_q_reg[real_PC_n_0_][16] ),
        .I3(\CPU/redirect_valid_q ),
        .I4(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [14]),
        .I5(\CPU/ifu_bse_req_data[addr] [16]),
        .O(\IFU_valid[1]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hBEFFFFBE)) 
    \IFU_valid[1]_i_6 
       (.I0(\IFU_valid[1]_i_7_n_0 ),
        .I1(\CPU/ifu_bse_req_data[addr] [19]),
        .I2(\CPU/ifu_isu_core_data[PC] [19]),
        .I3(\CPU/ifu_bse_req_data[addr] [20]),
        .I4(\CPU/ifu_isu_core_data[PC] [20]),
        .O(\IFU_valid[1]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h6F666FFFF6FFF666)) 
    \IFU_valid[1]_i_7 
       (.I0(\CPU/ifu_isu_core_data[PC] [21]),
        .I1(\CPU/ifu_bse_req_data[addr] [21]),
        .I2(\CPU/redirect_data_q_reg[real_PC_n_0_][22] ),
        .I3(\CPU/redirect_valid_q ),
        .I4(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [20]),
        .I5(\CPU/u_ifu/p_0_in4_in ),
        .O(\IFU_valid[1]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'hFD80)) 
    RxD_bit_i_1
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I1(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[1] ),
        .I2(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[0] ),
        .I3(\CPU/u_urt/u_async_receiver/RxD_bit_reg_n_0 ),
        .O(RxD_bit_i_1_n_0));
  LUT5 #(
    .INIT(32'h20000000)) 
    \RxD_data[7]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .I4(\CPU/u_urt/u_async_receiver/RxD_state_reg ),
        .O(\CPU/u_urt/u_async_receiver/RxD_data0 ));
  LUT5 #(
    .INIT(32'h003F002A)) 
    RxD_data_ready_i_1
       (.I0(RxD_data_ready_i_2_n_0),
        .I1(\CPU/u_urt/req_data ),
        .I2(\rsp_data_q[rd][4]_i_1_n_0 ),
        .I3(rst),
        .I4(\CPU/u_urt/rxd_data_ready ),
        .O(RxD_data_ready_i_1_n_0));
  LUT6 #(
    .INIT(64'h0080000000000000)) 
    RxD_data_ready_i_2
       (.I0(\CPU/u_urt/u_async_receiver/FSM_onehot_RxD_state_reg_n_0_[10] ),
        .I1(\CPU/u_urt/u_async_receiver/RxD_bit_reg_n_0 ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .I4(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I5(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .O(RxD_data_ready_i_2_n_0));
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[0]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[0] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[1] ),
        .O(\TxD_shift[0]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[1]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[1] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[2] ),
        .O(\TxD_shift[1]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[2]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[2] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[3] ),
        .O(\TxD_shift[2]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[3]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[3] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[4] ),
        .O(\TxD_shift[3]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[4]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[4] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[5] ),
        .O(\TxD_shift[4]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[5]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[5] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[6] ),
        .O(\TxD_shift[5]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair99" *) 
  LUT4 #(
    .INIT(16'hBF80)) 
    \TxD_shift[6]_i_1 
       (.I0(\CPU/u_urt/tx_data_q_reg_n_0_[6] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[7] ),
        .O(\TxD_shift[6]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hF888)) 
    \TxD_shift[7]_i_1 
       (.I0(\CPU/u_urt/u_async_transmitter/BitTick ),
        .I1(\CPU/u_urt/u_async_transmitter/p_0_in ),
        .I2(\CPU/u_urt/tx_start_q ),
        .I3(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .O(\TxD_shift[7]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair99" *) 
  LUT3 #(
    .INIT(8'h80)) 
    \TxD_shift[7]_i_2 
       (.I0(\CPU/u_urt/tx_start_q ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I2(\CPU/u_urt/tx_data_q_reg_n_0_[7] ),
        .O(\TxD_shift[7]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    \TxD_shift[7]_i_3 
       (.I0(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[5] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[4] ),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[3] ),
        .I3(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[2] ),
        .I4(txd_OBUF_inst_i_2_n_0),
        .O(\CPU/u_urt/u_async_transmitter/p_0_in ));
  VCC VCC
       (.P(\<const1> ));
  VCC VCC_1
       (.P(VCC_2));
  OBUF \base_ram_addr_OBUF[0]_inst 
       (.I(base_ram_addr_OBUF[0]),
        .O(base_ram_addr[0]));
  OBUF \base_ram_addr_OBUF[10]_inst 
       (.I(base_ram_addr_OBUF[10]),
        .O(base_ram_addr[10]));
  OBUF \base_ram_addr_OBUF[11]_inst 
       (.I(base_ram_addr_OBUF[11]),
        .O(base_ram_addr[11]));
  OBUF \base_ram_addr_OBUF[12]_inst 
       (.I(base_ram_addr_OBUF[12]),
        .O(base_ram_addr[12]));
  OBUF \base_ram_addr_OBUF[13]_inst 
       (.I(base_ram_addr_OBUF[13]),
        .O(base_ram_addr[13]));
  OBUF \base_ram_addr_OBUF[14]_inst 
       (.I(base_ram_addr_OBUF[14]),
        .O(base_ram_addr[14]));
  OBUF \base_ram_addr_OBUF[15]_inst 
       (.I(base_ram_addr_OBUF[15]),
        .O(base_ram_addr[15]));
  OBUF \base_ram_addr_OBUF[16]_inst 
       (.I(base_ram_addr_OBUF[16]),
        .O(base_ram_addr[16]));
  OBUF \base_ram_addr_OBUF[17]_inst 
       (.I(base_ram_addr_OBUF[17]),
        .O(base_ram_addr[17]));
  OBUF \base_ram_addr_OBUF[18]_inst 
       (.I(base_ram_addr_OBUF[18]),
        .O(base_ram_addr[18]));
  OBUF \base_ram_addr_OBUF[19]_inst 
       (.I(base_ram_addr_OBUF[19]),
        .O(base_ram_addr[19]));
  OBUF \base_ram_addr_OBUF[1]_inst 
       (.I(base_ram_addr_OBUF[1]),
        .O(base_ram_addr[1]));
  OBUF \base_ram_addr_OBUF[2]_inst 
       (.I(base_ram_addr_OBUF[2]),
        .O(base_ram_addr[2]));
  OBUF \base_ram_addr_OBUF[3]_inst 
       (.I(base_ram_addr_OBUF[3]),
        .O(base_ram_addr[3]));
  OBUF \base_ram_addr_OBUF[4]_inst 
       (.I(base_ram_addr_OBUF[4]),
        .O(base_ram_addr[4]));
  OBUF \base_ram_addr_OBUF[5]_inst 
       (.I(base_ram_addr_OBUF[5]),
        .O(base_ram_addr[5]));
  OBUF \base_ram_addr_OBUF[6]_inst 
       (.I(base_ram_addr_OBUF[6]),
        .O(base_ram_addr[6]));
  OBUF \base_ram_addr_OBUF[7]_inst 
       (.I(base_ram_addr_OBUF[7]),
        .O(base_ram_addr[7]));
  OBUF \base_ram_addr_OBUF[8]_inst 
       (.I(base_ram_addr_OBUF[8]),
        .O(base_ram_addr[8]));
  OBUF \base_ram_addr_OBUF[9]_inst 
       (.I(base_ram_addr_OBUF[9]),
        .O(base_ram_addr[9]));
  OBUF \base_ram_be_n_OBUF[0]_inst 
       (.I(base_ram_be_n_OBUF[0]),
        .O(base_ram_be_n[0]));
  LUT1 #(
    .INIT(2'h1)) 
    \base_ram_be_n_OBUF[0]_inst_i_1 
       (.I0(base_ram_strb[0]),
        .O(base_ram_be_n_OBUF[0]));
  OBUF \base_ram_be_n_OBUF[1]_inst 
       (.I(base_ram_be_n_OBUF[1]),
        .O(base_ram_be_n[1]));
  LUT1 #(
    .INIT(2'h1)) 
    \base_ram_be_n_OBUF[1]_inst_i_1 
       (.I0(base_ram_strb[1]),
        .O(base_ram_be_n_OBUF[1]));
  OBUF \base_ram_be_n_OBUF[2]_inst 
       (.I(base_ram_be_n_OBUF[2]),
        .O(base_ram_be_n[2]));
  LUT1 #(
    .INIT(2'h1)) 
    \base_ram_be_n_OBUF[2]_inst_i_1 
       (.I0(base_ram_strb[2]),
        .O(base_ram_be_n_OBUF[2]));
  OBUF \base_ram_be_n_OBUF[3]_inst 
       (.I(base_ram_be_n_OBUF[3]),
        .O(base_ram_be_n[3]));
  LUT1 #(
    .INIT(2'h1)) 
    \base_ram_be_n_OBUF[3]_inst_i_1 
       (.I0(base_ram_strb[3]),
        .O(base_ram_be_n_OBUF[3]));
  OBUF base_ram_ce_n_OBUF_inst
       (.I(base_ram_ce_n_OBUF),
        .O(base_ram_ce_n));
  LUT1 #(
    .INIT(2'h1)) 
    base_ram_ce_n_OBUF_inst_i_1
       (.I0(base_ram_valid),
        .O(base_ram_ce_n_OBUF));
  IOBUF \base_ram_data_IOBUF[0]_inst 
       (.I(base_ram_data_OBUF[0]),
        .IO(base_ram_data[0]),
        .O(base_ram_data_IBUF[0]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[10]_inst 
       (.I(base_ram_data_OBUF[10]),
        .IO(base_ram_data[10]),
        .O(base_ram_data_IBUF[10]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[11]_inst 
       (.I(base_ram_data_OBUF[11]),
        .IO(base_ram_data[11]),
        .O(base_ram_data_IBUF[11]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[12]_inst 
       (.I(base_ram_data_OBUF[12]),
        .IO(base_ram_data[12]),
        .O(base_ram_data_IBUF[12]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[13]_inst 
       (.I(base_ram_data_OBUF[13]),
        .IO(base_ram_data[13]),
        .O(base_ram_data_IBUF[13]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[14]_inst 
       (.I(base_ram_data_OBUF[14]),
        .IO(base_ram_data[14]),
        .O(base_ram_data_IBUF[14]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[15]_inst 
       (.I(base_ram_data_OBUF[15]),
        .IO(base_ram_data[15]),
        .O(base_ram_data_IBUF[15]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[16]_inst 
       (.I(base_ram_data_OBUF[16]),
        .IO(base_ram_data[16]),
        .O(base_ram_data_IBUF[16]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[17]_inst 
       (.I(base_ram_data_OBUF[17]),
        .IO(base_ram_data[17]),
        .O(base_ram_data_IBUF[17]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[18]_inst 
       (.I(base_ram_data_OBUF[18]),
        .IO(base_ram_data[18]),
        .O(base_ram_data_IBUF[18]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[19]_inst 
       (.I(base_ram_data_OBUF[19]),
        .IO(base_ram_data[19]),
        .O(base_ram_data_IBUF[19]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[1]_inst 
       (.I(base_ram_data_OBUF[1]),
        .IO(base_ram_data[1]),
        .O(base_ram_data_IBUF[1]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[20]_inst 
       (.I(base_ram_data_OBUF[20]),
        .IO(base_ram_data[20]),
        .O(base_ram_data_IBUF[20]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[21]_inst 
       (.I(base_ram_data_OBUF[21]),
        .IO(base_ram_data[21]),
        .O(base_ram_data_IBUF[21]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[22]_inst 
       (.I(base_ram_data_OBUF[22]),
        .IO(base_ram_data[22]),
        .O(base_ram_data_IBUF[22]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[23]_inst 
       (.I(base_ram_data_OBUF[23]),
        .IO(base_ram_data[23]),
        .O(base_ram_data_IBUF[23]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[24]_inst 
       (.I(base_ram_data_OBUF[24]),
        .IO(base_ram_data[24]),
        .O(base_ram_data_IBUF[24]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[25]_inst 
       (.I(base_ram_data_OBUF[25]),
        .IO(base_ram_data[25]),
        .O(base_ram_data_IBUF[25]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[26]_inst 
       (.I(base_ram_data_OBUF[26]),
        .IO(base_ram_data[26]),
        .O(base_ram_data_IBUF[26]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[27]_inst 
       (.I(base_ram_data_OBUF[27]),
        .IO(base_ram_data[27]),
        .O(base_ram_data_IBUF[27]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[28]_inst 
       (.I(base_ram_data_OBUF[28]),
        .IO(base_ram_data[28]),
        .O(base_ram_data_IBUF[28]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[29]_inst 
       (.I(base_ram_data_OBUF[29]),
        .IO(base_ram_data[29]),
        .O(base_ram_data_IBUF[29]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[2]_inst 
       (.I(base_ram_data_OBUF[2]),
        .IO(base_ram_data[2]),
        .O(base_ram_data_IBUF[2]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[30]_inst 
       (.I(base_ram_data_OBUF[30]),
        .IO(base_ram_data[30]),
        .O(base_ram_data_IBUF[30]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[31]_inst 
       (.I(base_ram_data_OBUF[31]),
        .IO(base_ram_data[31]),
        .O(base_ram_data_IBUF[31]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[3]_inst 
       (.I(base_ram_data_OBUF[3]),
        .IO(base_ram_data[3]),
        .O(base_ram_data_IBUF[3]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[4]_inst 
       (.I(base_ram_data_OBUF[4]),
        .IO(base_ram_data[4]),
        .O(base_ram_data_IBUF[4]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[5]_inst 
       (.I(base_ram_data_OBUF[5]),
        .IO(base_ram_data[5]),
        .O(base_ram_data_IBUF[5]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[6]_inst 
       (.I(base_ram_data_OBUF[6]),
        .IO(base_ram_data[6]),
        .O(base_ram_data_IBUF[6]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[7]_inst 
       (.I(base_ram_data_OBUF[7]),
        .IO(base_ram_data[7]),
        .O(base_ram_data_IBUF[7]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[8]_inst 
       (.I(base_ram_data_OBUF[8]),
        .IO(base_ram_data[8]),
        .O(base_ram_data_IBUF[8]),
        .T(\base_ram_data_TRI[0] ));
  IOBUF \base_ram_data_IOBUF[9]_inst 
       (.I(base_ram_data_OBUF[9]),
        .IO(base_ram_data[9]),
        .O(base_ram_data_IBUF[9]),
        .T(\base_ram_data_TRI[0] ));
  OBUF base_ram_oe_n_OBUF_inst
       (.I(base_ram_oe_n_OBUF),
        .O(base_ram_oe_n));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT1 #(
    .INIT(2'h1)) 
    base_ram_oe_n_OBUF_inst_i_1
       (.I0(\base_ram_data_TRI[0] ),
        .O(base_ram_oe_n_OBUF));
  (* ORIG_CELL_NAME = "base_ram_oe_n_OBUF_inst_i_1" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  LUT1 #(
    .INIT(2'h1)) 
    base_ram_oe_n_OBUF_inst_i_1_replica
       (.I0(\base_ram_data_TRI[0] ),
        .O(base_ram_oe_n_OBUF_repN));
  OBUF base_ram_we_n_OBUF_inst
       (.I(base_ram_we_n_OBUF),
        .O(base_ram_we_n));
  LUT1 #(
    .INIT(2'h1)) 
    base_ram_we_n_OBUF_inst_i_1
       (.I0(base_ram_oe_n_OBUF),
        .O(base_ram_we_n_OBUF));
  OBUF \ext_ram_addr_OBUF[0]_inst 
       (.I(ext_ram_addr_OBUF[0]),
        .O(ext_ram_addr[0]));
  OBUF \ext_ram_addr_OBUF[10]_inst 
       (.I(ext_ram_addr_OBUF[10]),
        .O(ext_ram_addr[10]));
  OBUF \ext_ram_addr_OBUF[11]_inst 
       (.I(ext_ram_addr_OBUF[11]),
        .O(ext_ram_addr[11]));
  OBUF \ext_ram_addr_OBUF[12]_inst 
       (.I(ext_ram_addr_OBUF[12]),
        .O(ext_ram_addr[12]));
  OBUF \ext_ram_addr_OBUF[13]_inst 
       (.I(ext_ram_addr_OBUF[13]),
        .O(ext_ram_addr[13]));
  OBUF \ext_ram_addr_OBUF[14]_inst 
       (.I(ext_ram_addr_OBUF[14]),
        .O(ext_ram_addr[14]));
  OBUF \ext_ram_addr_OBUF[15]_inst 
       (.I(ext_ram_addr_OBUF[15]),
        .O(ext_ram_addr[15]));
  OBUF \ext_ram_addr_OBUF[16]_inst 
       (.I(ext_ram_addr_OBUF[16]),
        .O(ext_ram_addr[16]));
  OBUF \ext_ram_addr_OBUF[17]_inst 
       (.I(ext_ram_addr_OBUF[17]),
        .O(ext_ram_addr[17]));
  OBUF \ext_ram_addr_OBUF[18]_inst 
       (.I(ext_ram_addr_OBUF[18]),
        .O(ext_ram_addr[18]));
  OBUF \ext_ram_addr_OBUF[19]_inst 
       (.I(ext_ram_addr_OBUF[19]),
        .O(ext_ram_addr[19]));
  OBUF \ext_ram_addr_OBUF[1]_inst 
       (.I(ext_ram_addr_OBUF[1]),
        .O(ext_ram_addr[1]));
  OBUF \ext_ram_addr_OBUF[2]_inst 
       (.I(ext_ram_addr_OBUF[2]),
        .O(ext_ram_addr[2]));
  OBUF \ext_ram_addr_OBUF[3]_inst 
       (.I(ext_ram_addr_OBUF[3]),
        .O(ext_ram_addr[3]));
  OBUF \ext_ram_addr_OBUF[4]_inst 
       (.I(ext_ram_addr_OBUF[4]),
        .O(ext_ram_addr[4]));
  OBUF \ext_ram_addr_OBUF[5]_inst 
       (.I(ext_ram_addr_OBUF[5]),
        .O(ext_ram_addr[5]));
  OBUF \ext_ram_addr_OBUF[6]_inst 
       (.I(ext_ram_addr_OBUF[6]),
        .O(ext_ram_addr[6]));
  OBUF \ext_ram_addr_OBUF[7]_inst 
       (.I(ext_ram_addr_OBUF[7]),
        .O(ext_ram_addr[7]));
  OBUF \ext_ram_addr_OBUF[8]_inst 
       (.I(ext_ram_addr_OBUF[8]),
        .O(ext_ram_addr[8]));
  OBUF \ext_ram_addr_OBUF[9]_inst 
       (.I(ext_ram_addr_OBUF[9]),
        .O(ext_ram_addr[9]));
  OBUF \ext_ram_be_n_OBUF[0]_inst 
       (.I(ext_ram_be_n_OBUF[0]),
        .O(ext_ram_be_n[0]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT1 #(
    .INIT(2'h1)) 
    \ext_ram_be_n_OBUF[0]_inst_i_1 
       (.I0(ext_ram_strb[0]),
        .O(ext_ram_be_n_OBUF[0]));
  OBUF \ext_ram_be_n_OBUF[1]_inst 
       (.I(ext_ram_be_n_OBUF[1]),
        .O(ext_ram_be_n[1]));
  LUT1 #(
    .INIT(2'h1)) 
    \ext_ram_be_n_OBUF[1]_inst_i_1 
       (.I0(ext_ram_strb[1]),
        .O(ext_ram_be_n_OBUF[1]));
  OBUF \ext_ram_be_n_OBUF[2]_inst 
       (.I(ext_ram_be_n_OBUF[2]),
        .O(ext_ram_be_n[2]));
  LUT1 #(
    .INIT(2'h1)) 
    \ext_ram_be_n_OBUF[2]_inst_i_1 
       (.I0(ext_ram_strb[2]),
        .O(ext_ram_be_n_OBUF[2]));
  OBUF \ext_ram_be_n_OBUF[3]_inst 
       (.I(ext_ram_be_n_OBUF[3]),
        .O(ext_ram_be_n[3]));
  LUT1 #(
    .INIT(2'h1)) 
    \ext_ram_be_n_OBUF[3]_inst_i_1 
       (.I0(ext_ram_strb[3]),
        .O(ext_ram_be_n_OBUF[3]));
  OBUF ext_ram_ce_n_OBUF_inst
       (.I(ext_ram_ce_n_OBUF),
        .O(ext_ram_ce_n));
  LUT1 #(
    .INIT(2'h1)) 
    ext_ram_ce_n_OBUF_inst_i_1
       (.I0(ext_ram_valid),
        .O(ext_ram_ce_n_OBUF));
  IOBUF \ext_ram_data_IOBUF[0]_inst 
       (.I(ext_ram_data_OBUF[0]),
        .IO(ext_ram_data[0]),
        .O(ext_ram_data_IBUF[0]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[10]_inst 
       (.I(ext_ram_data_OBUF[10]),
        .IO(ext_ram_data[10]),
        .O(ext_ram_data_IBUF[10]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[11]_inst 
       (.I(ext_ram_data_OBUF[11]),
        .IO(ext_ram_data[11]),
        .O(ext_ram_data_IBUF[11]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[12]_inst 
       (.I(ext_ram_data_OBUF[12]),
        .IO(ext_ram_data[12]),
        .O(ext_ram_data_IBUF[12]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[13]_inst 
       (.I(ext_ram_data_OBUF[13]),
        .IO(ext_ram_data[13]),
        .O(ext_ram_data_IBUF[13]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[14]_inst 
       (.I(ext_ram_data_OBUF[14]),
        .IO(ext_ram_data[14]),
        .O(ext_ram_data_IBUF[14]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[15]_inst 
       (.I(ext_ram_data_OBUF[15]),
        .IO(ext_ram_data[15]),
        .O(ext_ram_data_IBUF[15]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[16]_inst 
       (.I(ext_ram_data_OBUF[16]),
        .IO(ext_ram_data[16]),
        .O(ext_ram_data_IBUF[16]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[17]_inst 
       (.I(ext_ram_data_OBUF[17]),
        .IO(ext_ram_data[17]),
        .O(ext_ram_data_IBUF[17]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[18]_inst 
       (.I(ext_ram_data_OBUF[18]),
        .IO(ext_ram_data[18]),
        .O(ext_ram_data_IBUF[18]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[19]_inst 
       (.I(ext_ram_data_OBUF[19]),
        .IO(ext_ram_data[19]),
        .O(ext_ram_data_IBUF[19]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[1]_inst 
       (.I(ext_ram_data_OBUF[1]),
        .IO(ext_ram_data[1]),
        .O(ext_ram_data_IBUF[1]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[20]_inst 
       (.I(ext_ram_data_OBUF[20]),
        .IO(ext_ram_data[20]),
        .O(ext_ram_data_IBUF[20]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[21]_inst 
       (.I(ext_ram_data_OBUF[21]),
        .IO(ext_ram_data[21]),
        .O(ext_ram_data_IBUF[21]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[22]_inst 
       (.I(ext_ram_data_OBUF[22]),
        .IO(ext_ram_data[22]),
        .O(ext_ram_data_IBUF[22]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[23]_inst 
       (.I(ext_ram_data_OBUF[23]),
        .IO(ext_ram_data[23]),
        .O(ext_ram_data_IBUF[23]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[24]_inst 
       (.I(ext_ram_data_OBUF[24]),
        .IO(ext_ram_data[24]),
        .O(ext_ram_data_IBUF[24]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[25]_inst 
       (.I(ext_ram_data_OBUF[25]),
        .IO(ext_ram_data[25]),
        .O(ext_ram_data_IBUF[25]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[26]_inst 
       (.I(ext_ram_data_OBUF[26]),
        .IO(ext_ram_data[26]),
        .O(ext_ram_data_IBUF[26]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[27]_inst 
       (.I(ext_ram_data_OBUF[27]),
        .IO(ext_ram_data[27]),
        .O(ext_ram_data_IBUF[27]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[28]_inst 
       (.I(ext_ram_data_OBUF[28]),
        .IO(ext_ram_data[28]),
        .O(ext_ram_data_IBUF[28]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[29]_inst 
       (.I(ext_ram_data_OBUF[29]),
        .IO(ext_ram_data[29]),
        .O(ext_ram_data_IBUF[29]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[2]_inst 
       (.I(ext_ram_data_OBUF[2]),
        .IO(ext_ram_data[2]),
        .O(ext_ram_data_IBUF[2]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[30]_inst 
       (.I(ext_ram_data_OBUF[30]),
        .IO(ext_ram_data[30]),
        .O(ext_ram_data_IBUF[30]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[31]_inst 
       (.I(ext_ram_data_OBUF[31]),
        .IO(ext_ram_data[31]),
        .O(ext_ram_data_IBUF[31]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[3]_inst 
       (.I(ext_ram_data_OBUF[3]),
        .IO(ext_ram_data[3]),
        .O(ext_ram_data_IBUF[3]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[4]_inst 
       (.I(ext_ram_data_OBUF[4]),
        .IO(ext_ram_data[4]),
        .O(ext_ram_data_IBUF[4]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[5]_inst 
       (.I(ext_ram_data_OBUF[5]),
        .IO(ext_ram_data[5]),
        .O(ext_ram_data_IBUF[5]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[6]_inst 
       (.I(ext_ram_data_OBUF[6]),
        .IO(ext_ram_data[6]),
        .O(ext_ram_data_IBUF[6]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[7]_inst 
       (.I(ext_ram_data_OBUF[7]),
        .IO(ext_ram_data[7]),
        .O(ext_ram_data_IBUF[7]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[8]_inst 
       (.I(ext_ram_data_OBUF[8]),
        .IO(ext_ram_data[8]),
        .O(ext_ram_data_IBUF[8]),
        .T(\ext_ram_data_TRI[0] ));
  IOBUF \ext_ram_data_IOBUF[9]_inst 
       (.I(ext_ram_data_OBUF[9]),
        .IO(ext_ram_data[9]),
        .O(ext_ram_data_IBUF[9]),
        .T(\ext_ram_data_TRI[0] ));
  OBUF ext_ram_oe_n_OBUF_inst
       (.I(ext_ram_oe_n_OBUF),
        .O(ext_ram_oe_n));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT1 #(
    .INIT(2'h1)) 
    ext_ram_oe_n_OBUF_inst_i_1
       (.I0(\ext_ram_data_TRI[0] ),
        .O(ext_ram_oe_n_OBUF));
  (* ORIG_CELL_NAME = "ext_ram_oe_n_OBUF_inst_i_1" *) 
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  LUT1 #(
    .INIT(2'h1)) 
    ext_ram_oe_n_OBUF_inst_i_1_replica
       (.I0(\ext_ram_data_TRI[0] ),
        .O(ext_ram_oe_n_OBUF_repN));
  OBUF ext_ram_we_n_OBUF_inst
       (.I(ext_ram_we_n_OBUF),
        .O(ext_ram_we_n));
  LUT1 #(
    .INIT(2'h1)) 
    ext_ram_we_n_OBUF_inst_i_1
       (.I0(ext_ram_oe_n_OBUF),
        .O(ext_ram_we_n_OBUF));
  LUT6 #(
    .INIT(64'h99F0FF9999F00099)) 
    \redirect_data_q[real_PC][10]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [10]),
        .I1(\redirect_data_q[real_PC][10]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [8]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [18]),
        .O(\CPU/isu_redirect_data[real_PC] [10]));
  LUT3 #(
    .INIT(8'h7F)) 
    \redirect_data_q[real_PC][10]_i_2 
       (.I0(\redirect_data_q[real_PC][8]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [8]),
        .I2(\CPU/ifu_isu_data[PC] [9]),
        .O(\redirect_data_q[real_PC][10]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][11]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [11]),
        .I1(\redirect_data_q[real_PC][11]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [9]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [19]),
        .O(\CPU/isu_redirect_data[real_PC] [11]));
  LUT4 #(
    .INIT(16'h8000)) 
    \redirect_data_q[real_PC][11]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [10]),
        .I1(\CPU/ifu_isu_data[PC] [9]),
        .I2(\CPU/ifu_isu_data[PC] [8]),
        .I3(\redirect_data_q[real_PC][8]_i_2_n_0 ),
        .O(\redirect_data_q[real_PC][11]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][12]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [12]),
        .I1(\redirect_data_q[real_PC][12]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [10]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [20]),
        .O(\CPU/isu_redirect_data[real_PC] [12]));
  LUT5 #(
    .INIT(32'h80000000)) 
    \redirect_data_q[real_PC][12]_i_2 
       (.I0(\redirect_data_q[real_PC][8]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [8]),
        .I2(\CPU/ifu_isu_data[PC] [9]),
        .I3(\CPU/ifu_isu_data[PC] [10]),
        .I4(\CPU/ifu_isu_data[PC] [11]),
        .O(\redirect_data_q[real_PC][12]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][13]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [13]),
        .I1(\redirect_data_q[real_PC][13]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [11]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [21]),
        .O(\CPU/isu_redirect_data[real_PC] [13]));
  LUT6 #(
    .INIT(64'h8000000000000000)) 
    \redirect_data_q[real_PC][13]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [11]),
        .I1(\CPU/ifu_isu_data[PC] [10]),
        .I2(\CPU/ifu_isu_data[PC] [9]),
        .I3(\CPU/ifu_isu_data[PC] [8]),
        .I4(\redirect_data_q[real_PC][8]_i_2_n_0 ),
        .I5(\CPU/ifu_isu_data[PC] [12]),
        .O(\redirect_data_q[real_PC][13]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][13]_i_4 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [13]),
        .I2(\CPU/ifu_isu_data[inst] [21]),
        .O(\redirect_data_q[real_PC][13]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][13]_i_5 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [12]),
        .I2(\CPU/ifu_isu_data[inst] [20]),
        .O(\redirect_data_q[real_PC][13]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][13]_i_6 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [11]),
        .I2(\CPU/ifu_isu_data[inst] [19]),
        .O(\redirect_data_q[real_PC][13]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][13]_i_7 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [10]),
        .I2(\CPU/ifu_isu_data[inst] [18]),
        .O(\redirect_data_q[real_PC][13]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][14]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [14]),
        .I1(\redirect_data_q[real_PC][14]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [22]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\CPU/u_isu/p_4_in [12]),
        .O(\CPU/isu_redirect_data[real_PC] [14]));
  LUT6 #(
    .INIT(64'h2000000000000000)) 
    \redirect_data_q[real_PC][14]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [12]),
        .I1(\redirect_data_q[real_PC][9]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_data[PC] [9]),
        .I3(\CPU/ifu_isu_data[PC] [10]),
        .I4(\CPU/ifu_isu_data[PC] [11]),
        .I5(\CPU/ifu_isu_data[PC] [13]),
        .O(\redirect_data_q[real_PC][14]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h6FF660F66F066006)) 
    \redirect_data_q[real_PC][15]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [15]),
        .I1(\redirect_data_q[real_PC][15]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [23]),
        .I5(\CPU/u_isu/p_4_in [13]),
        .O(\CPU/isu_redirect_data[real_PC] [15]));
  LUT3 #(
    .INIT(8'h80)) 
    \redirect_data_q[real_PC][15]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [13]),
        .I1(\redirect_data_q[real_PC][13]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_data[PC] [14]),
        .O(\redirect_data_q[real_PC][15]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h5CF55C05)) 
    \redirect_data_q[real_PC][16]_i_1 
       (.I0(\redirect_data_q[real_PC][16]_i_2_n_0 ),
        .I1(\CPU/u_isu/p_4_in [14]),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [24]),
        .O(\CPU/isu_redirect_data[real_PC] [16]));
  LUT5 #(
    .INIT(32'h95555555)) 
    \redirect_data_q[real_PC][16]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [16]),
        .I1(\CPU/ifu_isu_data[PC] [15]),
        .I2(\CPU/ifu_isu_data[PC] [13]),
        .I3(\redirect_data_q[real_PC][13]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_data[PC] [14]),
        .O(\redirect_data_q[real_PC][16]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hD2)) 
    \redirect_data_q[real_PC][16]_i_4 
       (.I0(\CPU/u_isu/Rsrc1_h1 [16]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [24]),
        .O(\redirect_data_q[real_PC][16]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][16]_i_5 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [15]),
        .I2(\CPU/ifu_isu_data[inst] [23]),
        .O(\redirect_data_q[real_PC][16]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][16]_i_6 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [14]),
        .I2(\CPU/ifu_isu_data[inst] [22]),
        .O(\redirect_data_q[real_PC][16]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFF9009)) 
    \redirect_data_q[real_PC][17]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [17]),
        .I1(\redirect_data_q[real_PC][19]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\redirect_data_q[real_PC][17]_i_2_n_0 ),
        .I5(\redirect_data_q[real_PC][17]_i_3_n_0 ),
        .O(\CPU/isu_redirect_data[real_PC] [17]));
  LUT6 #(
    .INIT(64'h0440044040040440)) 
    \redirect_data_q[real_PC][17]_i_2 
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\CPU/u_isu/p_4_in [15]),
        .I4(\CPU/u_isu/Rsrc1_h1 [17]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(\redirect_data_q[real_PC][17]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h00560000)) 
    \redirect_data_q[real_PC][17]_i_3 
       (.I0(\CPU/ifu_isu_data[PC] [17]),
        .I1(\CPU/ifu_isu_data[inst] [25]),
        .I2(\CPU/ifu_isu_data[inst] [26]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .O(\redirect_data_q[real_PC][17]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFB400)) 
    \redirect_data_q[real_PC][18]_i_1 
       (.I0(\redirect_data_q[real_PC][19]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [17]),
        .I2(\CPU/ifu_isu_data[PC] [18]),
        .I3(\redirect_data_q[real_PC][19]_i_3_n_0 ),
        .I4(\redirect_data_q[real_PC][18]_i_2_n_0 ),
        .I5(\redirect_data_q[real_PC][18]_i_3_n_0 ),
        .O(\CPU/isu_redirect_data[real_PC] [18]));
  LUT6 #(
    .INIT(64'h0000A56A00000000)) 
    \redirect_data_q[real_PC][18]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [18]),
        .I1(\CPU/ifu_isu_data[inst] [25]),
        .I2(\CPU/ifu_isu_data[PC] [17]),
        .I3(\CPU/ifu_isu_data[inst] [26]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [28]),
        .O(\redirect_data_q[real_PC][18]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h08A8020808A20808)) 
    \redirect_data_q[real_PC][18]_i_3 
       (.I0(\redirect_data_q[real_PC][19]_i_7_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [18]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/p_4_in [15]),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .I5(\CPU/u_isu/Rsrc1_h1 [17]),
        .O(\redirect_data_q[real_PC][18]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFF9CCC0000)) 
    \redirect_data_q[real_PC][19]_i_1 
       (.I0(\redirect_data_q[real_PC][19]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [19]),
        .I2(\CPU/ifu_isu_data[PC] [17]),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\redirect_data_q[real_PC][19]_i_3_n_0 ),
        .I5(\redirect_data_q[real_PC][19]_i_4_n_0 ),
        .O(\CPU/isu_redirect_data[real_PC] [19]));
  LUT6 #(
    .INIT(64'hEFFFFFFFFFFFFFFF)) 
    \redirect_data_q[real_PC][19]_i_2 
       (.I0(\redirect_data_q[real_PC][9]_i_2_n_0 ),
        .I1(\redirect_data_q[real_PC][19]_i_5_n_0 ),
        .I2(\CPU/ifu_isu_data[PC] [13]),
        .I3(\CPU/ifu_isu_data[PC] [14]),
        .I4(\CPU/ifu_isu_data[PC] [15]),
        .I5(\CPU/ifu_isu_data[PC] [16]),
        .O(\redirect_data_q[real_PC][19]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h9)) 
    \redirect_data_q[real_PC][19]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .O(\redirect_data_q[real_PC][19]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFF59A60000)) 
    \redirect_data_q[real_PC][19]_i_4 
       (.I0(\redirect_data_q[real_PC][19]_i_6_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [25]),
        .I2(\CPU/u_isu/p_4_in [15]),
        .I3(\CPU/isu_mul_data[src1] [19]),
        .I4(\redirect_data_q[real_PC][19]_i_7_n_0 ),
        .I5(\redirect_data_q[real_PC][19]_i_8_n_0 ),
        .O(\redirect_data_q[real_PC][19]_i_4_n_0 ));
  LUT4 #(
    .INIT(16'h7FFF)) 
    \redirect_data_q[real_PC][19]_i_5 
       (.I0(\CPU/ifu_isu_data[PC] [11]),
        .I1(\CPU/ifu_isu_data[PC] [12]),
        .I2(\CPU/ifu_isu_data[PC] [9]),
        .I3(\CPU/ifu_isu_data[PC] [10]),
        .O(\redirect_data_q[real_PC][19]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'h05400400)) 
    \redirect_data_q[real_PC][19]_i_6 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [17]),
        .I2(\CPU/u_isu/p_4_in [15]),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(\redirect_data_q[real_PC][19]_i_6_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \redirect_data_q[real_PC][19]_i_7 
       (.I0(\CPU/ifu_isu_data[inst] [27]),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .O(\redirect_data_q[real_PC][19]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h8888882228888888)) 
    \redirect_data_q[real_PC][19]_i_8 
       (.I0(\redirect_data_q[real_PC][19]_i_9_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [19]),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\CPU/ifu_isu_data[PC] [17]),
        .I5(\CPU/ifu_isu_data[inst] [26]),
        .O(\redirect_data_q[real_PC][19]_i_8_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \redirect_data_q[real_PC][19]_i_9 
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .O(\redirect_data_q[real_PC][19]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'h41714D7D)) 
    \redirect_data_q[real_PC][20]_i_1 
       (.I0(\redirect_data_q[real_PC][20]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\redirect_data_q[real_PC][20]_i_3_n_0 ),
        .I4(\redirect_data_q[real_PC][20]_i_4_n_0 ),
        .O(\CPU/isu_redirect_data[real_PC] [20]));
  LUT5 #(
    .INIT(32'h63333333)) 
    \redirect_data_q[real_PC][20]_i_2 
       (.I0(\redirect_data_q[real_PC][19]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [20]),
        .I2(\CPU/ifu_isu_data[PC] [19]),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\CPU/ifu_isu_data[PC] [17]),
        .O(\redirect_data_q[real_PC][20]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h40020002BFFDFFFD)) 
    \redirect_data_q[real_PC][20]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [26]),
        .I1(\CPU/ifu_isu_data[PC] [19]),
        .I2(\CPU/ifu_isu_data[PC] [18]),
        .I3(\CPU/ifu_isu_data[PC] [17]),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .I5(\CPU/ifu_isu_data[PC] [20]),
        .O(\redirect_data_q[real_PC][20]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA6AAAA9AAAAA)) 
    \redirect_data_q[real_PC][20]_i_4 
       (.I0(\skd_data[data][20]_i_7_n_0 ),
        .I1(\CPU/isu_mul_data[src1] [19]),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\CPU/u_isu/p_4_in [15]),
        .I4(\skd_data[data][18]_i_7_n_0 ),
        .I5(\CPU/isu_mul_data[src1] [17]),
        .O(\redirect_data_q[real_PC][20]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h4D7D417141714D7D)) 
    \redirect_data_q[real_PC][21]_i_1 
       (.I0(\redirect_data_q[real_PC][21]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\redirect_data_q[real_PC][21]_i_3_n_0 ),
        .I4(\redirect_data_q[real_PC][21]_i_4_n_0 ),
        .I5(\redirect_data_q[real_PC][21]_i_5_n_0 ),
        .O(\CPU/isu_redirect_data[real_PC] [21]));
  LUT6 #(
    .INIT(64'h6333333333333333)) 
    \redirect_data_q[real_PC][21]_i_2 
       (.I0(\redirect_data_q[real_PC][19]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [21]),
        .I2(\CPU/ifu_isu_data[PC] [20]),
        .I3(\CPU/ifu_isu_data[PC] [17]),
        .I4(\CPU/ifu_isu_data[PC] [18]),
        .I5(\CPU/ifu_isu_data[PC] [19]),
        .O(\redirect_data_q[real_PC][21]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hB8887477)) 
    \redirect_data_q[real_PC][21]_i_3 
       (.I0(\redirect_data_q[real_PC][22]_i_6_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [26]),
        .I2(\redirect_data_q[real_PC][21]_i_6_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/ifu_isu_data[PC] [21]),
        .O(\redirect_data_q[real_PC][21]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h54555555555555D5)) 
    \redirect_data_q[real_PC][21]_i_4 
       (.I0(\skd_data[data][20]_i_7_n_0 ),
        .I1(\skd_data[data][18]_i_7_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\CPU/u_isu/p_4_in [15]),
        .I4(\CPU/isu_mul_data[src1] [17]),
        .I5(\CPU/isu_mul_data[src1] [19]),
        .O(\redirect_data_q[real_PC][21]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hED)) 
    \redirect_data_q[real_PC][21]_i_5 
       (.I0(\CPU/u_isu/Rsrc1_h1 [20]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [21]),
        .O(\redirect_data_q[real_PC][21]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'h95555555)) 
    \redirect_data_q[real_PC][21]_i_6 
       (.I0(\CPU/ifu_isu_data[PC] [21]),
        .I1(\CPU/ifu_isu_data[PC] [20]),
        .I2(\CPU/ifu_isu_data[PC] [17]),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\CPU/ifu_isu_data[PC] [19]),
        .O(\redirect_data_q[real_PC][21]_i_6_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAEBE)) 
    \redirect_data_q[real_PC][22]_i_1 
       (.I0(\redirect_data_q[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\redirect_data_q[real_PC][22]_i_3_n_0 ),
        .I4(\redirect_data_q[real_PC][22]_i_4_n_0 ),
        .O(\CPU/isu_redirect_data[real_PC] [22]));
  LUT5 #(
    .INIT(32'h99090009)) 
    \redirect_data_q[real_PC][22]_i_2 
       (.I0(\CPU/ifu_isu_data[inst] [27]),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\redirect_data_q[real_PC][22]_i_5_n_0 ),
        .I3(\redirect_data_q[real_PC][19]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_data[PC] [22]),
        .O(\redirect_data_q[real_PC][22]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h4F404040BFB0BFBF)) 
    \redirect_data_q[real_PC][22]_i_3 
       (.I0(\CPU/ifu_isu_data[PC] [21]),
        .I1(\redirect_data_q[real_PC][22]_i_6_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [26]),
        .I3(\redirect_data_q[real_PC][22]_i_5_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .I5(\CPU/ifu_isu_data[PC] [22]),
        .O(\redirect_data_q[real_PC][22]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h09050606F9F5F5F5)) 
    \redirect_data_q[real_PC][22]_i_4 
       (.I0(\CPU/u_isu/Rsrc1_h1 [22]),
        .I1(\CPU/u_isu/Rsrc1_h1 [20]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\redirect_data_q[real_PC][22]_i_7_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [21]),
        .I5(\redirect_data_q[real_PC][21]_i_4_n_0 ),
        .O(\redirect_data_q[real_PC][22]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h9555555555555555)) 
    \redirect_data_q[real_PC][22]_i_5 
       (.I0(\CPU/ifu_isu_data[PC] [22]),
        .I1(\CPU/ifu_isu_data[PC] [21]),
        .I2(\CPU/ifu_isu_data[PC] [19]),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\CPU/ifu_isu_data[PC] [17]),
        .I5(\CPU/ifu_isu_data[PC] [20]),
        .O(\redirect_data_q[real_PC][22]_i_5_n_0 ));
  LUT4 #(
    .INIT(16'h0001)) 
    \redirect_data_q[real_PC][22]_i_6 
       (.I0(\CPU/ifu_isu_data[PC] [19]),
        .I1(\CPU/ifu_isu_data[PC] [18]),
        .I2(\CPU/ifu_isu_data[PC] [17]),
        .I3(\CPU/ifu_isu_data[PC] [20]),
        .O(\redirect_data_q[real_PC][22]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h0000200000000000)) 
    \redirect_data_q[real_PC][22]_i_7 
       (.I0(\CPU/u_isu/Rsrc1_h1 [19]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [17]),
        .I3(\CPU/u_isu/p_4_in [15]),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .I5(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(\redirect_data_q[real_PC][22]_i_7_n_0 ));
  LUT5 #(
    .INIT(32'h5CF55C05)) 
    \redirect_data_q[real_PC][2]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [2]),
        .I1(\CPU/u_isu/p_4_in [0]),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [0]),
        .O(\CPU/isu_redirect_data[real_PC] [2]));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][3]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [3]),
        .I1(\CPU/ifu_isu_data[PC] [2]),
        .I2(\CPU/u_isu/p_4_in [1]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [1]),
        .O(\CPU/isu_redirect_data[real_PC] [3]));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][4]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [4]),
        .I1(\redirect_data_q[real_PC][4]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [2]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [2]),
        .O(\CPU/isu_redirect_data[real_PC] [4]));
  LUT2 #(
    .INIT(4'h8)) 
    \redirect_data_q[real_PC][4]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [3]),
        .I1(\CPU/ifu_isu_data[PC] [2]),
        .O(\redirect_data_q[real_PC][4]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][5]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [5]),
        .I1(\redirect_data_q[real_PC][5]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [3]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [3]),
        .O(\CPU/isu_redirect_data[real_PC] [5]));
  LUT3 #(
    .INIT(8'h80)) 
    \redirect_data_q[real_PC][5]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [2]),
        .I1(\CPU/ifu_isu_data[PC] [3]),
        .I2(\CPU/ifu_isu_data[PC] [4]),
        .O(\redirect_data_q[real_PC][5]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][5]_i_4 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [5]),
        .I2(\CPU/ifu_isu_data[inst] [13]),
        .O(\redirect_data_q[real_PC][5]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][5]_i_5 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [4]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .O(\redirect_data_q[real_PC][5]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][5]_i_6 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [3]),
        .I2(\CPU/ifu_isu_data[inst] [11]),
        .O(\redirect_data_q[real_PC][5]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][5]_i_7 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [2]),
        .I2(\CPU/ifu_isu_data[inst] [10]),
        .O(\redirect_data_q[real_PC][5]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][6]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [6]),
        .I1(\redirect_data_q[real_PC][6]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [4]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\CPU/isu_redirect_data[real_PC] [6]));
  LUT4 #(
    .INIT(16'h8000)) 
    \redirect_data_q[real_PC][6]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [4]),
        .I1(\CPU/ifu_isu_data[PC] [3]),
        .I2(\CPU/ifu_isu_data[PC] [2]),
        .I3(\CPU/ifu_isu_data[PC] [5]),
        .O(\redirect_data_q[real_PC][6]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][7]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [7]),
        .I1(\redirect_data_q[real_PC][7]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [5]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [15]),
        .O(\CPU/isu_redirect_data[real_PC] [7]));
  LUT5 #(
    .INIT(32'h80000000)) 
    \redirect_data_q[real_PC][7]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [5]),
        .I1(\CPU/ifu_isu_data[PC] [2]),
        .I2(\CPU/ifu_isu_data[PC] [3]),
        .I3(\CPU/ifu_isu_data[PC] [4]),
        .I4(\CPU/ifu_isu_data[PC] [6]),
        .O(\redirect_data_q[real_PC][7]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h66F0FF6666F00066)) 
    \redirect_data_q[real_PC][8]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [8]),
        .I1(\redirect_data_q[real_PC][8]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [6]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [16]),
        .O(\CPU/isu_redirect_data[real_PC] [8]));
  LUT6 #(
    .INIT(64'h8000000000000000)) 
    \redirect_data_q[real_PC][8]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [6]),
        .I1(\CPU/ifu_isu_data[PC] [4]),
        .I2(\CPU/ifu_isu_data[PC] [3]),
        .I3(\CPU/ifu_isu_data[PC] [2]),
        .I4(\CPU/ifu_isu_data[PC] [5]),
        .I5(\CPU/ifu_isu_data[PC] [7]),
        .O(\redirect_data_q[real_PC][8]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h99F0FF9999F00099)) 
    \redirect_data_q[real_PC][9]_i_1 
       (.I0(\CPU/ifu_isu_data[PC] [9]),
        .I1(\redirect_data_q[real_PC][9]_i_2_n_0 ),
        .I2(\CPU/u_isu/p_4_in [7]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\CPU/ifu_isu_data[inst] [17]),
        .O(\CPU/isu_redirect_data[real_PC] [9]));
  LUT2 #(
    .INIT(4'h7)) 
    \redirect_data_q[real_PC][9]_i_2 
       (.I0(\CPU/ifu_isu_data[PC] [8]),
        .I1(\redirect_data_q[real_PC][8]_i_2_n_0 ),
        .O(\redirect_data_q[real_PC][9]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][9]_i_4 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [9]),
        .I2(\CPU/ifu_isu_data[inst] [17]),
        .O(\redirect_data_q[real_PC][9]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][9]_i_5 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [8]),
        .I2(\CPU/ifu_isu_data[inst] [16]),
        .O(\redirect_data_q[real_PC][9]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][9]_i_6 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [7]),
        .I2(\CPU/ifu_isu_data[inst] [15]),
        .O(\redirect_data_q[real_PC][9]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hB4)) 
    \redirect_data_q[real_PC][9]_i_7 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [6]),
        .I2(\CPU/ifu_isu_data[inst] [14]),
        .O(\redirect_data_q[real_PC][9]_i_7_n_0 ));
  CARRY4 \redirect_data_q_reg[real_PC][13]_i_3 
       (.CI(\redirect_data_q_reg[real_PC][9]_i_3_n_0 ),
        .CO({\redirect_data_q_reg[real_PC][13]_i_3_n_0 ,\redirect_data_q_reg[real_PC][13]_i_3_n_1 ,\redirect_data_q_reg[real_PC][13]_i_3_n_2 ,\redirect_data_q_reg[real_PC][13]_i_3_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/isu_mul_data[src1] [13:10]),
        .O(\CPU/u_isu/p_4_in [11:8]),
        .S({\redirect_data_q[real_PC][13]_i_4_n_0 ,\redirect_data_q[real_PC][13]_i_5_n_0 ,\redirect_data_q[real_PC][13]_i_6_n_0 ,\redirect_data_q[real_PC][13]_i_7_n_0 }));
  CARRY4 \redirect_data_q_reg[real_PC][16]_i_3 
       (.CI(\redirect_data_q_reg[real_PC][13]_i_3_n_0 ),
        .CO({\CPU/u_isu/p_4_in [15],\NLW_redirect_data_q_reg[real_PC][16]_i_3_CO_UNCONNECTED [2],\redirect_data_q_reg[real_PC][16]_i_3_n_2 ,\redirect_data_q_reg[real_PC][16]_i_3_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\CPU/ifu_isu_data[inst] [24],\CPU/isu_mul_data[src1] [15:14]}),
        .O(\CPU/u_isu/p_4_in [14:12]),
        .S({\<const1> ,\redirect_data_q[real_PC][16]_i_4_n_0 ,\redirect_data_q[real_PC][16]_i_5_n_0 ,\redirect_data_q[real_PC][16]_i_6_n_0 }));
  CARRY4 \redirect_data_q_reg[real_PC][5]_i_3 
       (.CI(\<const0> ),
        .CO({\redirect_data_q_reg[real_PC][5]_i_3_n_0 ,\redirect_data_q_reg[real_PC][5]_i_3_n_1 ,\redirect_data_q_reg[real_PC][5]_i_3_n_2 ,\redirect_data_q_reg[real_PC][5]_i_3_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/isu_mul_data[src1] [5:2]),
        .O(\CPU/u_isu/p_4_in [3:0]),
        .S({\redirect_data_q[real_PC][5]_i_4_n_0 ,\redirect_data_q[real_PC][5]_i_5_n_0 ,\redirect_data_q[real_PC][5]_i_6_n_0 ,\redirect_data_q[real_PC][5]_i_7_n_0 }));
  CARRY4 \redirect_data_q_reg[real_PC][9]_i_3 
       (.CI(\redirect_data_q_reg[real_PC][5]_i_3_n_0 ),
        .CO({\redirect_data_q_reg[real_PC][9]_i_3_n_0 ,\redirect_data_q_reg[real_PC][9]_i_3_n_1 ,\redirect_data_q_reg[real_PC][9]_i_3_n_2 ,\redirect_data_q_reg[real_PC][9]_i_3_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/isu_mul_data[src1] [9:6]),
        .O(\CPU/u_isu/p_4_in [7:4]),
        .S({\redirect_data_q[real_PC][9]_i_4_n_0 ,\redirect_data_q[real_PC][9]_i_5_n_0 ,\redirect_data_q[real_PC][9]_i_6_n_0 ,\redirect_data_q[real_PC][9]_i_7_n_0 }));
  LUT6 #(
    .INIT(64'h002088A8002000A8)) 
    redirect_valid_q_i_1
       (.I0(\CPU/isu_ifu_ready ),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [26]),
        .I4(redirect_valid_q_i_2_n_0),
        .I5(\CPU/ifu_isu_data[inst] [25]),
        .O(\CPU/isu_redirect_valid ));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_10
       (.I0(\CPU/u_isu/redirect_flush4 [24]),
        .I1(\CPU/u_isu/Rsrc1_h1 [24]),
        .I2(\CPU/u_isu/redirect_flush4 [25]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [25]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_10_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_11
       (.I0(\CPU/u_isu/redirect_flush4 [30]),
        .I1(\CPU/u_isu/Rsrc1_h1 [30]),
        .I2(\CPU/u_isu/redirect_flush4 [31]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [31]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_11_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_12
       (.I0(\CPU/u_isu/redirect_flush4 [28]),
        .I1(\CPU/u_isu/Rsrc1_h1 [28]),
        .I2(\CPU/u_isu/redirect_flush4 [29]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [29]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_12_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFFED77FF65)) 
    redirect_valid_q_i_13
       (.I0(\skd_data[data][18]_i_7_n_0 ),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [18]),
        .I3(\CPU/isu_mul_data[src1] [19]),
        .I4(\CPU/u_isu/redirect_flush4 [19]),
        .I5(redirect_valid_q_i_18_n_0),
        .O(redirect_valid_q_i_13_n_0));
  LUT6 #(
    .INIT(64'hFEFBBFBFFFFFBEBB)) 
    redirect_valid_q_i_14
       (.I0(redirect_valid_q_i_19_n_0),
        .I1(\skd_data[data][20]_i_7_n_0 ),
        .I2(\req_wdata[15]_i_2_n_0 ),
        .I3(\CPU/u_isu/redirect_flush4 [20]),
        .I4(\CPU/isu_mul_data[src1] [21]),
        .I5(\CPU/u_isu/redirect_flush4 [21]),
        .O(redirect_valid_q_i_14_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_15
       (.I0(\CPU/u_isu/redirect_flush4 [1]),
        .I1(\CPU/u_isu/Rsrc1_h1 [1]),
        .I2(\CPU/u_isu/redirect_flush4 [0]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [0]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_15_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_16
       (.I0(\CPU/u_isu/redirect_flush4 [15]),
        .I1(\CPU/u_isu/Rsrc1_h1 [15]),
        .I2(\CPU/u_isu/redirect_flush4 [14]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [14]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_16_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_17
       (.I0(\CPU/u_isu/redirect_flush4 [9]),
        .I1(\CPU/u_isu/Rsrc1_h1 [9]),
        .I2(\CPU/u_isu/redirect_flush4 [8]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [8]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_17_n_0));
  LUT6 #(
    .INIT(64'h00FAFF6F00FACCF6)) 
    redirect_valid_q_i_18
       (.I0(\CPU/u_isu/redirect_flush4 [17]),
        .I1(\CPU/u_isu/Rsrc1_h1 [17]),
        .I2(\CPU/u_isu/redirect_flush4 [16]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\CPU/u_isu/Rsrc1_h1 [16]),
        .O(redirect_valid_q_i_18_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_19
       (.I0(\CPU/u_isu/redirect_flush4 [22]),
        .I1(\CPU/u_isu/Rsrc1_h1 [22]),
        .I2(\CPU/u_isu/redirect_flush4 [23]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [23]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_19_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFFFE)) 
    redirect_valid_q_i_2
       (.I0(redirect_valid_q_i_3_n_0),
        .I1(redirect_valid_q_i_4_n_0),
        .I2(redirect_valid_q_i_5_n_0),
        .I3(redirect_valid_q_i_6_n_0),
        .I4(redirect_valid_q_i_7_n_0),
        .I5(redirect_valid_q_i_8_n_0),
        .O(redirect_valid_q_i_2_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFFFE)) 
    redirect_valid_q_i_3
       (.I0(redirect_valid_q_i_9_n_0),
        .I1(redirect_valid_q_i_10_n_0),
        .I2(redirect_valid_q_i_11_n_0),
        .I3(redirect_valid_q_i_12_n_0),
        .I4(redirect_valid_q_i_13_n_0),
        .I5(redirect_valid_q_i_14_n_0),
        .O(redirect_valid_q_i_3_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_4
       (.I0(\CPU/u_isu/redirect_flush4 [6]),
        .I1(\CPU/u_isu/Rsrc1_h1 [6]),
        .I2(\CPU/u_isu/redirect_flush4 [7]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [7]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_4_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_5
       (.I0(\CPU/u_isu/redirect_flush4 [4]),
        .I1(\CPU/u_isu/Rsrc1_h1 [4]),
        .I2(\CPU/u_isu/redirect_flush4 [5]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [5]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_5_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFFDEBBFF9A)) 
    redirect_valid_q_i_6
       (.I0(\CPU/isu_mul_data[src1] [3]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [3]),
        .I3(\CPU/isu_mul_data[src1] [2]),
        .I4(\CPU/u_isu/redirect_flush4 [2]),
        .I5(redirect_valid_q_i_15_n_0),
        .O(redirect_valid_q_i_6_n_0));
  LUT6 #(
    .INIT(64'hFBFEEFEFFFFFEBEE)) 
    redirect_valid_q_i_7
       (.I0(redirect_valid_q_i_16_n_0),
        .I1(\CPU/isu_mul_data[src1] [13]),
        .I2(\req_wdata[15]_i_2_n_0 ),
        .I3(\CPU/u_isu/redirect_flush4 [13]),
        .I4(\CPU/isu_mul_data[src1] [12]),
        .I5(\CPU/u_isu/redirect_flush4 [12]),
        .O(redirect_valid_q_i_7_n_0));
  LUT6 #(
    .INIT(64'hFBFEEFEFFFFFEBEE)) 
    redirect_valid_q_i_8
       (.I0(redirect_valid_q_i_17_n_0),
        .I1(\CPU/isu_mul_data[src1] [11]),
        .I2(\req_wdata[15]_i_2_n_0 ),
        .I3(\CPU/u_isu/redirect_flush4 [11]),
        .I4(\CPU/isu_mul_data[src1] [10]),
        .I5(\CPU/u_isu/redirect_flush4 [10]),
        .O(redirect_valid_q_i_8_n_0));
  LUT6 #(
    .INIT(64'h00FA00FAFF6FCCF6)) 
    redirect_valid_q_i_9
       (.I0(\CPU/u_isu/redirect_flush4 [26]),
        .I1(\CPU/u_isu/Rsrc1_h1 [26]),
        .I2(\CPU/u_isu/redirect_flush4 [27]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [27]),
        .I5(\skd_data[data][31]_i_14_n_0 ),
        .O(redirect_valid_q_i_9_n_0));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    reg_GPR_reg_r1_0_31_0_5_i_1
       (.I0(\CPU/u_isu/p_0_in2_in ),
        .I1(\CPU/u_isu/WBU_rd [2]),
        .I2(\CPU/u_isu/WBU_rd [4]),
        .I3(\CPU/u_isu/WBU_rd [0]),
        .I4(\CPU/u_isu/WBU_rd [1]),
        .I5(\CPU/u_isu/WBU_rd [3]),
        .O(\CPU/u_isu/p_0_in3_out ));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_10
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_22_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[rd] [2]),
        .I4(\CPU/bse_isu_data[rd] [2]),
        .O(\CPU/u_isu/WBU_rd [2]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_11
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_23_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[rd] [1]),
        .I4(\CPU/bse_isu_data[rd] [1]),
        .O(\CPU/u_isu/WBU_rd [1]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_12
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_24_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[rd] [0]),
        .I4(\CPU/bse_isu_data[rd] [0]),
        .O(\CPU/u_isu/WBU_rd [0]));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    reg_GPR_reg_r1_0_31_0_5_i_13
       (.I0(\CPU/mul_isu_valid ),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/bse_isu_valid ),
        .I3(\CPU/ext_isu_valid ),
        .I4(\CPU/urt_isu_valid ),
        .O(\CPU/u_isu/p_0_in2_in ));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_14
       (.I0(\CPU/alu_isu_data[data] [1]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [1]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [1]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_14_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_15
       (.I0(\CPU/alu_isu_data[data] [0]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [0]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [0]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_15_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_16
       (.I0(\CPU/alu_isu_data[data] [3]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [3]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [3]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_16_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_17
       (.I0(\CPU/alu_isu_data[data] [2]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [2]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [2]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_17_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_18
       (.I0(\CPU/alu_isu_data[data] [5]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [5]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [5]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_18_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_19
       (.I0(\CPU/alu_isu_data[data] [4]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [4]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [4]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_19_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_2
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_14_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [1]),
        .I4(\CPU/bse_isu_data[data] [1]),
        .O(\CPU/u_isu/WBU_data [1]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_20
       (.I0(\CPU/alu_isu_data[rd] [4]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[rd] [4]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[rd] [4]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_20_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_21
       (.I0(\CPU/alu_isu_data[rd] [3]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[rd] [3]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[rd] [3]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_21_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_22
       (.I0(\CPU/alu_isu_data[rd] [2]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[rd] [2]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[rd] [2]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_22_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_23
       (.I0(\CPU/alu_isu_data[rd] [1]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[rd] [1]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[rd] [1]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_23_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_0_5_i_24
       (.I0(\CPU/alu_isu_data[rd] [0]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[rd] [0]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[rd] [0]),
        .O(reg_GPR_reg_r1_0_31_0_5_i_24_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_3
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_15_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [0]),
        .I4(\CPU/bse_isu_data[data] [0]),
        .O(\CPU/u_isu/WBU_data [0]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_4
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_16_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [3]),
        .I4(\CPU/bse_isu_data[data] [3]),
        .O(\CPU/u_isu/WBU_data [3]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_5
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_17_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [2]),
        .I4(\CPU/bse_isu_data[data] [2]),
        .O(\CPU/u_isu/WBU_data [2]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_6
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_18_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [5]),
        .I4(\CPU/bse_isu_data[data] [5]),
        .O(\CPU/u_isu/WBU_data [5]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_7
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_19_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [4]),
        .I4(\CPU/bse_isu_data[data] [4]),
        .O(\CPU/u_isu/WBU_data [4]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_8
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_20_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[rd] [4]),
        .I4(\CPU/bse_isu_data[rd] [4]),
        .O(\CPU/u_isu/WBU_rd [4]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_0_5_i_9
       (.I0(reg_GPR_reg_r1_0_31_0_5_i_21_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[rd] [3]),
        .I4(\CPU/bse_isu_data[rd] [3]),
        .O(\CPU/u_isu/WBU_rd [3]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_12_17_i_1
       (.I0(reg_GPR_reg_r1_0_31_12_17_i_7_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [13]),
        .I4(\CPU/bse_isu_data[data] [13]),
        .O(\CPU/u_isu/WBU_data [13]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_12_17_i_10
       (.I0(\CPU/alu_isu_data[data] [14]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [14]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_12_17_i_10_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_12_17_i_11
       (.I0(\CPU/alu_isu_data[data] [17]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [17]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_12_17_i_11_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_12_17_i_12
       (.I0(\CPU/alu_isu_data[data] [16]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [16]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_12_17_i_12_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_12_17_i_2
       (.I0(reg_GPR_reg_r1_0_31_12_17_i_8_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [12]),
        .I4(\CPU/bse_isu_data[data] [12]),
        .O(\CPU/u_isu/WBU_data [12]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_12_17_i_3
       (.I0(reg_GPR_reg_r1_0_31_12_17_i_9_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [15]),
        .I4(\CPU/bse_isu_data[data] [15]),
        .O(\CPU/u_isu/WBU_data [15]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_12_17_i_4
       (.I0(reg_GPR_reg_r1_0_31_12_17_i_10_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [14]),
        .I4(\CPU/bse_isu_data[data] [14]),
        .O(\CPU/u_isu/WBU_data [14]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_12_17_i_5
       (.I0(reg_GPR_reg_r1_0_31_12_17_i_11_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [17]),
        .I4(\CPU/bse_isu_data[data] [17]),
        .O(\CPU/u_isu/WBU_data [17]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_12_17_i_6
       (.I0(reg_GPR_reg_r1_0_31_12_17_i_12_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [16]),
        .I4(\CPU/bse_isu_data[data] [16]),
        .O(\CPU/u_isu/WBU_data [16]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_12_17_i_7
       (.I0(\CPU/alu_isu_data[data] [13]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [13]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_12_17_i_7_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_12_17_i_8
       (.I0(\CPU/alu_isu_data[data] [12]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [12]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_12_17_i_8_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_12_17_i_9
       (.I0(\CPU/alu_isu_data[data] [15]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [15]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_12_17_i_9_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_18_23_i_1
       (.I0(reg_GPR_reg_r1_0_31_18_23_i_7_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [19]),
        .I4(\CPU/bse_isu_data[data] [19]),
        .O(\CPU/u_isu/WBU_data [19]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_18_23_i_10
       (.I0(\CPU/alu_isu_data[data] [20]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [20]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_18_23_i_10_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_18_23_i_11
       (.I0(\CPU/alu_isu_data[data] [23]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [23]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_18_23_i_11_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_18_23_i_12
       (.I0(\CPU/alu_isu_data[data] [22]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [22]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_18_23_i_12_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_18_23_i_2
       (.I0(reg_GPR_reg_r1_0_31_18_23_i_8_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [18]),
        .I4(\CPU/bse_isu_data[data] [18]),
        .O(\CPU/u_isu/WBU_data [18]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_18_23_i_3
       (.I0(reg_GPR_reg_r1_0_31_18_23_i_9_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [21]),
        .I4(\CPU/bse_isu_data[data] [21]),
        .O(\CPU/u_isu/WBU_data [21]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_18_23_i_4
       (.I0(reg_GPR_reg_r1_0_31_18_23_i_10_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [20]),
        .I4(\CPU/bse_isu_data[data] [20]),
        .O(\CPU/u_isu/WBU_data [20]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_18_23_i_5
       (.I0(reg_GPR_reg_r1_0_31_18_23_i_11_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [23]),
        .I4(\CPU/bse_isu_data[data] [23]),
        .O(\CPU/u_isu/WBU_data [23]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_18_23_i_6
       (.I0(reg_GPR_reg_r1_0_31_18_23_i_12_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [22]),
        .I4(\CPU/bse_isu_data[data] [22]),
        .O(\CPU/u_isu/WBU_data [22]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_18_23_i_7
       (.I0(\CPU/alu_isu_data[data] [19]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [19]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_18_23_i_7_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_18_23_i_8
       (.I0(\CPU/alu_isu_data[data] [18]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [18]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_18_23_i_8_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_18_23_i_9
       (.I0(\CPU/alu_isu_data[data] [21]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [21]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_18_23_i_9_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_24_29_i_1
       (.I0(reg_GPR_reg_r1_0_31_24_29_i_7_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [25]),
        .I4(\CPU/bse_isu_data[data] [25]),
        .O(\CPU/u_isu/WBU_data [25]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_24_29_i_10
       (.I0(\CPU/alu_isu_data[data] [26]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [26]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_24_29_i_10_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_24_29_i_11
       (.I0(\CPU/alu_isu_data[data] [29]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [29]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_24_29_i_11_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_24_29_i_12
       (.I0(\CPU/alu_isu_data[data] [28]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [28]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_24_29_i_12_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_24_29_i_2
       (.I0(reg_GPR_reg_r1_0_31_24_29_i_8_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [24]),
        .I4(\CPU/bse_isu_data[data] [24]),
        .O(\CPU/u_isu/WBU_data [24]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_24_29_i_3
       (.I0(reg_GPR_reg_r1_0_31_24_29_i_9_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [27]),
        .I4(\CPU/bse_isu_data[data] [27]),
        .O(\CPU/u_isu/WBU_data [27]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_24_29_i_4
       (.I0(reg_GPR_reg_r1_0_31_24_29_i_10_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [26]),
        .I4(\CPU/bse_isu_data[data] [26]),
        .O(\CPU/u_isu/WBU_data [26]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_24_29_i_5
       (.I0(reg_GPR_reg_r1_0_31_24_29_i_11_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [29]),
        .I4(\CPU/bse_isu_data[data] [29]),
        .O(\CPU/u_isu/WBU_data [29]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_24_29_i_6
       (.I0(reg_GPR_reg_r1_0_31_24_29_i_12_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [28]),
        .I4(\CPU/bse_isu_data[data] [28]),
        .O(\CPU/u_isu/WBU_data [28]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_24_29_i_7
       (.I0(\CPU/alu_isu_data[data] [25]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [25]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_24_29_i_7_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_24_29_i_8
       (.I0(\CPU/alu_isu_data[data] [24]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [24]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_24_29_i_8_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_24_29_i_9
       (.I0(\CPU/alu_isu_data[data] [27]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [27]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_24_29_i_9_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_30_31_i_1
       (.I0(reg_GPR_reg_r1_0_31_30_31_i_2__0_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [30]),
        .I4(\CPU/bse_isu_data[data] [30]),
        .O(\CPU/u_isu/WBU_data [30]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_30_31_i_1__0
       (.I0(reg_GPR_reg_r1_0_31_30_31_i_2_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [31]),
        .I4(\CPU/bse_isu_data[data] [31]),
        .O(\CPU/u_isu/WBU_data [31]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_30_31_i_2
       (.I0(\CPU/alu_isu_data[data] [31]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [31]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_30_31_i_2_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_30_31_i_2__0
       (.I0(\CPU/alu_isu_data[data] [30]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [30]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_30_31_i_2__0_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_6_11_i_1
       (.I0(reg_GPR_reg_r1_0_31_6_11_i_7_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [7]),
        .I4(\CPU/bse_isu_data[data] [7]),
        .O(\CPU/u_isu/WBU_data [7]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_6_11_i_10
       (.I0(\CPU/alu_isu_data[data] [8]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [8]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_6_11_i_10_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_6_11_i_11
       (.I0(\CPU/alu_isu_data[data] [11]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [11]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_6_11_i_11_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_6_11_i_12
       (.I0(\CPU/alu_isu_data[data] [10]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [10]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_6_11_i_12_n_0));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_6_11_i_2
       (.I0(reg_GPR_reg_r1_0_31_6_11_i_8_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [6]),
        .I4(\CPU/bse_isu_data[data] [6]),
        .O(\CPU/u_isu/WBU_data [6]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_6_11_i_3
       (.I0(reg_GPR_reg_r1_0_31_6_11_i_9_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [9]),
        .I4(\CPU/bse_isu_data[data] [9]),
        .O(\CPU/u_isu/WBU_data [9]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_6_11_i_4
       (.I0(reg_GPR_reg_r1_0_31_6_11_i_10_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [8]),
        .I4(\CPU/bse_isu_data[data] [8]),
        .O(\CPU/u_isu/WBU_data [8]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_6_11_i_5
       (.I0(reg_GPR_reg_r1_0_31_6_11_i_11_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [11]),
        .I4(\CPU/bse_isu_data[data] [11]),
        .O(\CPU/u_isu/WBU_data [11]));
  LUT5 #(
    .INIT(32'hFE0EF202)) 
    reg_GPR_reg_r1_0_31_6_11_i_6
       (.I0(reg_GPR_reg_r1_0_31_6_11_i_12_n_0),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/ext_isu_data[data] [10]),
        .I4(\CPU/bse_isu_data[data] [10]),
        .O(\CPU/u_isu/WBU_data [10]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_6_11_i_7
       (.I0(\CPU/alu_isu_data[data] [7]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [7]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_6_11_i_7_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_6_11_i_8
       (.I0(\CPU/alu_isu_data[data] [6]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [6]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [6]),
        .O(reg_GPR_reg_r1_0_31_6_11_i_8_n_0));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    reg_GPR_reg_r1_0_31_6_11_i_9
       (.I0(\CPU/alu_isu_data[data] [9]),
        .I1(\CPU/alu_isu_valid ),
        .I2(\CPU/mul_isu_data[data] [9]),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/urt_isu_data[data] [7]),
        .O(reg_GPR_reg_r1_0_31_6_11_i_9_n_0));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA8AAAA)) 
    \reg_GPR_valid[10]_i_1 
       (.I0(\reg_GPR_valid[10]_i_2_n_0 ),
        .I1(\reg_GPR_valid[30]_i_2_n_0 ),
        .I2(\reg_GPR_valid[30]_i_3_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [2]),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[10]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAAAA)) 
    \reg_GPR_valid[10]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [10]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [3]),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\reg_GPR_valid[30]_i_6_n_0 ),
        .O(\reg_GPR_valid[10]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA8AAAA)) 
    \reg_GPR_valid[11]_i_1 
       (.I0(\reg_GPR_valid[11]_i_2_n_0 ),
        .I1(\reg_GPR_valid[31]_i_3_n_0 ),
        .I2(\reg_GPR_valid[31]_i_4_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [2]),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[11]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAAAA)) 
    \reg_GPR_valid[11]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [11]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [3]),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\reg_GPR_valid[31]_i_5_n_0 ),
        .O(\reg_GPR_valid[11]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAA2AAAAAA)) 
    \reg_GPR_valid[12]_i_1 
       (.I0(\reg_GPR_valid[12]_i_2_n_0 ),
        .I1(\reg_GPR_valid[28]_i_3_n_0 ),
        .I2(\reg_GPR_valid[28]_i_4_n_0 ),
        .I3(\CPU/isu_ifu_ready ),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[12]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hBAAAAAAA)) 
    \reg_GPR_valid[12]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [12]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [3]),
        .I3(\reg_GPR_valid[28]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [2]),
        .O(\reg_GPR_valid[12]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA2AAAA)) 
    \reg_GPR_valid[13]_i_1 
       (.I0(\reg_GPR_valid[13]_i_2_n_0 ),
        .I1(\CPU/isu_bse_req_data[extra] [2]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\reg_GPR_valid[31]_i_4_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[13]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hBAAAAAAA)) 
    \reg_GPR_valid[13]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [13]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [3]),
        .I3(\reg_GPR_valid[29]_i_3_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [2]),
        .O(\reg_GPR_valid[13]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h00000000FFFFFDFF)) 
    \reg_GPR_valid[14]_i_1 
       (.I0(\CPU/isu_bse_req_data[extra] [2]),
        .I1(\reg_GPR_valid[30]_i_2_n_0 ),
        .I2(\reg_GPR_valid[30]_i_3_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [3]),
        .I4(\CPU/ifu_isu_data[inst] [4]),
        .I5(\reg_GPR_valid[14]_i_2_n_0 ),
        .O(\reg_GPR_valid[14]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h0000FF7F)) 
    \reg_GPR_valid[14]_i_2 
       (.I0(\CPU/u_isu/WBU_rd [3]),
        .I1(\reg_GPR_valid[30]_i_6_n_0 ),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\CPU/u_isu/WBU_rd [4]),
        .I4(\CPU/u_isu/reg_GPR_valid [14]),
        .O(\reg_GPR_valid[14]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA2AAAA)) 
    \reg_GPR_valid[15]_i_1 
       (.I0(\reg_GPR_valid[15]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [2]),
        .I2(\reg_GPR_valid[31]_i_3_n_0 ),
        .I3(\reg_GPR_valid[31]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[15]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hBAAAAAAA)) 
    \reg_GPR_valid[15]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [15]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[31]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[15]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hEEEEEEEEEE0EEEEE)) 
    \reg_GPR_valid[16]_i_1 
       (.I0(\reg_GPR_valid[16]_i_2_n_0 ),
        .I1(\CPU/u_isu/reg_GPR_valid [16]),
        .I2(\CPU/isu_ifu_ready ),
        .I3(\CPU/isu_bse_req_data[extra] [3]),
        .I4(\CPU/isu_bse_req_data[extra] [4]),
        .I5(\reg_GPR_valid[24]_i_3_n_0 ),
        .O(\reg_GPR_valid[16]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000100000)) 
    \reg_GPR_valid[16]_i_2 
       (.I0(\CPU/u_isu/WBU_rd [2]),
        .I1(\CPU/u_isu/WBU_rd [0]),
        .I2(\CPU/u_isu/p_0_in2_in ),
        .I3(\CPU/u_isu/WBU_rd [1]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .I5(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[16]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAA8AAAAAAAA)) 
    \reg_GPR_valid[17]_i_1 
       (.I0(\reg_GPR_valid[17]_i_2_n_0 ),
        .I1(\CPU/isu_bse_req_data[extra] [3]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\reg_GPR_valid[31]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[extra] [2]),
        .I5(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[17]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAAAA)) 
    \reg_GPR_valid[17]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [17]),
        .I1(\CPU/u_isu/WBU_rd [2]),
        .I2(\reg_GPR_valid[29]_i_3_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[17]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA8AAAA)) 
    \reg_GPR_valid[18]_i_1 
       (.I0(\reg_GPR_valid[18]_i_2_n_0 ),
        .I1(\reg_GPR_valid[23]_i_3_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [2]),
        .I3(\reg_GPR_valid[28]_i_4_n_0 ),
        .I4(\CPU/isu_ifu_ready ),
        .I5(\reg_GPR_valid[30]_i_2_n_0 ),
        .O(\reg_GPR_valid[18]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAAAA)) 
    \reg_GPR_valid[18]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [18]),
        .I1(\CPU/u_isu/WBU_rd [2]),
        .I2(\reg_GPR_valid[30]_i_6_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[18]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA8AAAA)) 
    \reg_GPR_valid[19]_i_1 
       (.I0(\reg_GPR_valid[19]_i_2_n_0 ),
        .I1(\reg_GPR_valid[23]_i_3_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [2]),
        .I3(\reg_GPR_valid[30]_i_3_n_0 ),
        .I4(\CPU/isu_bse_req_data[extra] [0]),
        .I5(\reg_GPR_valid[31]_i_3_n_0 ),
        .O(\reg_GPR_valid[19]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAAAA)) 
    \reg_GPR_valid[19]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [19]),
        .I1(\CPU/u_isu/WBU_rd [2]),
        .I2(\reg_GPR_valid[31]_i_5_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[19]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    \reg_GPR_valid[1]_i_1 
       (.I0(\reg_GPR_valid[1]_i_2_n_0 ),
        .I1(\CPU/isu_bse_req_data[extra] [3]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\reg_GPR_valid[31]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[extra] [2]),
        .I5(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[1]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAAABAA)) 
    \reg_GPR_valid[1]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [1]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[29]_i_3_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[1]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h8AAAAAAA)) 
    \reg_GPR_valid[20]_i_1 
       (.I0(\reg_GPR_valid[20]_i_2_n_0 ),
        .I1(\reg_GPR_valid[23]_i_3_n_0 ),
        .I2(\CPU/isu_ifu_ready ),
        .I3(\CPU/isu_bse_req_data[extra] [2]),
        .I4(\reg_GPR_valid[20]_i_3_n_0 ),
        .O(\reg_GPR_valid[20]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAEAAAAA)) 
    \reg_GPR_valid[20]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [20]),
        .I1(\reg_GPR_valid[28]_i_5_n_0 ),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[20]_i_2_n_0 ));
  LUT4 #(
    .INIT(16'h0C5D)) 
    \reg_GPR_valid[20]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [1]),
        .I1(\skd_data[rd][4]_i_4_n_0 ),
        .I2(\skd_data[rd][4]_i_3_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [0]),
        .O(\reg_GPR_valid[20]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAA8AAAAAAAAA)) 
    \reg_GPR_valid[21]_i_1 
       (.I0(\reg_GPR_valid[21]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [3]),
        .I2(\CPU/isu_bse_req_data[extra] [2]),
        .I3(\CPU/isu_bse_req_data[extra] [1]),
        .I4(\reg_GPR_valid[31]_i_4_n_0 ),
        .I5(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[21]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAEAAAAA)) 
    \reg_GPR_valid[21]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [21]),
        .I1(\reg_GPR_valid[29]_i_3_n_0 ),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[21]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAA8AAAAAAAAA)) 
    \reg_GPR_valid[22]_i_1 
       (.I0(\reg_GPR_valid[22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [3]),
        .I2(\CPU/isu_bse_req_data[extra] [2]),
        .I3(\reg_GPR_valid[30]_i_2_n_0 ),
        .I4(\reg_GPR_valid[30]_i_3_n_0 ),
        .I5(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[22]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAEAAAAA)) 
    \reg_GPR_valid[22]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [22]),
        .I1(\reg_GPR_valid[30]_i_6_n_0 ),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[22]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA8AAAAAAAAAA)) 
    \reg_GPR_valid[23]_i_1 
       (.I0(\reg_GPR_valid[23]_i_2_n_0 ),
        .I1(\reg_GPR_valid[23]_i_3_n_0 ),
        .I2(\reg_GPR_valid[30]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[extra] [0]),
        .I4(\reg_GPR_valid[31]_i_3_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [2]),
        .O(\reg_GPR_valid[23]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAEAAAAA)) 
    \reg_GPR_valid[23]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [23]),
        .I1(\CPU/u_isu/WBU_rd [2]),
        .I2(\reg_GPR_valid[31]_i_5_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [3]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[23]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'hB)) 
    \reg_GPR_valid[23]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [3]),
        .I1(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[23]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'h8AAAAAAA)) 
    \reg_GPR_valid[24]_i_1 
       (.I0(\reg_GPR_valid[24]_i_2_n_0 ),
        .I1(\reg_GPR_valid[24]_i_3_n_0 ),
        .I2(\CPU/isu_ifu_ready ),
        .I3(\CPU/isu_bse_req_data[extra] [3]),
        .I4(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[24]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAEAAAAAA)) 
    \reg_GPR_valid[24]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [24]),
        .I1(\CPU/u_isu/WBU_rd [3]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[28]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[24]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hF0FFE0EE)) 
    \reg_GPR_valid[24]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [2]),
        .I1(\CPU/ifu_isu_data[inst] [0]),
        .I2(\skd_data[rd][4]_i_3_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [1]),
        .O(\reg_GPR_valid[24]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h00000000FFFDFFFF)) 
    \reg_GPR_valid[25]_i_1 
       (.I0(\CPU/isu_bse_req_data[extra] [4]),
        .I1(\CPU/isu_bse_req_data[extra] [1]),
        .I2(\reg_GPR_valid[31]_i_4_n_0 ),
        .I3(\CPU/isu_bse_req_data[extra] [2]),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\reg_GPR_valid[25]_i_2_n_0 ),
        .O(\reg_GPR_valid[25]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h0000DFFF)) 
    \reg_GPR_valid[25]_i_2 
       (.I0(\CPU/u_isu/WBU_rd [3]),
        .I1(\CPU/u_isu/WBU_rd [2]),
        .I2(\reg_GPR_valid[29]_i_3_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [4]),
        .I4(\CPU/u_isu/reg_GPR_valid [25]),
        .O(\reg_GPR_valid[25]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAA8AAAAAAAAAAAA)) 
    \reg_GPR_valid[26]_i_1 
       (.I0(\reg_GPR_valid[26]_i_2_n_0 ),
        .I1(\reg_GPR_valid[30]_i_2_n_0 ),
        .I2(\reg_GPR_valid[30]_i_3_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [2]),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[26]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAEAAAAAA)) 
    \reg_GPR_valid[26]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [26]),
        .I1(\CPU/u_isu/WBU_rd [3]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[30]_i_6_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[26]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAA8AAAAAAAAAAAA)) 
    \reg_GPR_valid[27]_i_1 
       (.I0(\reg_GPR_valid[27]_i_2_n_0 ),
        .I1(\reg_GPR_valid[31]_i_3_n_0 ),
        .I2(\reg_GPR_valid[31]_i_4_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [2]),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[27]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAEAAAAAA)) 
    \reg_GPR_valid[27]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [27]),
        .I1(\CPU/u_isu/WBU_rd [3]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[31]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[27]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hA2AAAAAAAAAAAAAA)) 
    \reg_GPR_valid[28]_i_1 
       (.I0(\reg_GPR_valid[28]_i_2_n_0 ),
        .I1(\reg_GPR_valid[28]_i_3_n_0 ),
        .I2(\reg_GPR_valid[28]_i_4_n_0 ),
        .I3(\CPU/isu_ifu_ready ),
        .I4(\CPU/isu_bse_req_data[extra] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[28]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hEAAAAAAA)) 
    \reg_GPR_valid[28]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [28]),
        .I1(\CPU/u_isu/WBU_rd [3]),
        .I2(\reg_GPR_valid[28]_i_5_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[28]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h11010000)) 
    \reg_GPR_valid[28]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [0]),
        .I1(\CPU/ifu_isu_data[inst] [1]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[rd][4]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [2]),
        .O(\reg_GPR_valid[28]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hFF00FF00FF00FF01)) 
    \reg_GPR_valid[28]_i_4 
       (.I0(\CPU/ifu_isu_data[inst] [3]),
        .I1(\CPU/ifu_isu_data[inst] [4]),
        .I2(\CPU/ifu_isu_data[inst] [1]),
        .I3(req_src_i_6_n_0),
        .I4(\CPU/ifu_isu_data[inst] [0]),
        .I5(\CPU/ifu_isu_data[inst] [2]),
        .O(\reg_GPR_valid[28]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h0000000055555455)) 
    \reg_GPR_valid[28]_i_5 
       (.I0(\CPU/u_isu/WBU_rd [0]),
        .I1(\CPU/mul_isu_valid ),
        .I2(\CPU/alu_isu_valid ),
        .I3(reg_valid_i_2__2_n_0),
        .I4(\CPU/urt_isu_valid ),
        .I5(\CPU/u_isu/WBU_rd [1]),
        .O(\reg_GPR_valid[28]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hAAA2AAAAAAAAAAAA)) 
    \reg_GPR_valid[29]_i_1 
       (.I0(\reg_GPR_valid[29]_i_2_n_0 ),
        .I1(\CPU/isu_bse_req_data[extra] [2]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\reg_GPR_valid[31]_i_4_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [3]),
        .I5(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[29]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hEAAAAAAA)) 
    \reg_GPR_valid[29]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [29]),
        .I1(\CPU/u_isu/WBU_rd [3]),
        .I2(\reg_GPR_valid[29]_i_3_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\CPU/u_isu/WBU_rd [4]),
        .O(\reg_GPR_valid[29]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h00000000AAAAA8AA)) 
    \reg_GPR_valid[29]_i_3 
       (.I0(\CPU/u_isu/WBU_rd [0]),
        .I1(\CPU/mul_isu_valid ),
        .I2(\CPU/alu_isu_valid ),
        .I3(reg_valid_i_2__2_n_0),
        .I4(\CPU/urt_isu_valid ),
        .I5(\CPU/u_isu/WBU_rd [1]),
        .O(\reg_GPR_valid[29]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA8AAAAAAAAAA)) 
    \reg_GPR_valid[2]_i_1 
       (.I0(\reg_GPR_valid[2]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [2]),
        .I2(\reg_GPR_valid[28]_i_4_n_0 ),
        .I3(\CPU/isu_ifu_ready ),
        .I4(\reg_GPR_valid[30]_i_2_n_0 ),
        .I5(\reg_GPR_valid[7]_i_3_n_0 ),
        .O(\reg_GPR_valid[2]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAAABAA)) 
    \reg_GPR_valid[2]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [2]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[30]_i_6_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[2]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h00000000FFF7FFFF)) 
    \reg_GPR_valid[30]_i_1 
       (.I0(\CPU/ifu_isu_data[inst] [4]),
        .I1(\CPU/isu_bse_req_data[extra] [2]),
        .I2(\reg_GPR_valid[30]_i_2_n_0 ),
        .I3(\reg_GPR_valid[30]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [3]),
        .I5(\reg_GPR_valid[30]_i_4_n_0 ),
        .O(\reg_GPR_valid[30]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hBBFB)) 
    \reg_GPR_valid[30]_i_2 
       (.I0(\CPU/ifu_isu_data[inst] [0]),
        .I1(\CPU/ifu_isu_data[inst] [1]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[rd][4]_i_3_n_0 ),
        .O(\reg_GPR_valid[30]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAEFF)) 
    \reg_GPR_valid[30]_i_3 
       (.I0(\reg_GPR_valid[28]_i_4_n_0 ),
        .I1(\reg_GPR_valid[30]_i_5_n_0 ),
        .I2(\skd_data[PC][22]_i_6_n_0 ),
        .I3(\skd_data[PC][22]_i_7_n_0 ),
        .I4(\skd_data[PC][22]_i_5_n_0 ),
        .I5(\skd_data[PC][22]_i_4_n_0 ),
        .O(\reg_GPR_valid[30]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'h00007FFF)) 
    \reg_GPR_valid[30]_i_4 
       (.I0(\CPU/u_isu/WBU_rd [3]),
        .I1(\reg_GPR_valid[30]_i_6_n_0 ),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\CPU/u_isu/WBU_rd [4]),
        .I4(\CPU/u_isu/reg_GPR_valid [30]),
        .O(\reg_GPR_valid[30]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFFBF)) 
    \reg_GPR_valid[30]_i_5 
       (.I0(req_src_i_4_n_0),
        .I1(\reg_GPR_valid[30]_i_7_n_0 ),
        .I2(reg_valid_i_6_n_0),
        .I3(rst),
        .I4(req_src_i_9_n_0),
        .I5(\CPU/u_bse_ram/tmp_valid ),
        .O(\reg_GPR_valid[30]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h2222222222202222)) 
    \reg_GPR_valid[30]_i_6 
       (.I0(\CPU/u_isu/WBU_rd [1]),
        .I1(\CPU/u_isu/WBU_rd [0]),
        .I2(\CPU/mul_isu_valid ),
        .I3(\CPU/alu_isu_valid ),
        .I4(reg_valid_i_2__2_n_0),
        .I5(\CPU/urt_isu_valid ),
        .O(\reg_GPR_valid[30]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hBBBBBABBAABBBAAA)) 
    \reg_GPR_valid[30]_i_7 
       (.I0(\reg_GPR_valid[30]_i_8_n_0 ),
        .I1(req_src_i_14_n_0),
        .I2(req_src_i_13_n_0_repN),
        .I3(\CPU/isu_bse_req_data[extra] [4]),
        .I4(\skd_data[PC][22]_i_15_n_0 ),
        .I5(req_src_i_12_n_0),
        .O(\reg_GPR_valid[30]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h00000000A8AA08A0)) 
    \reg_GPR_valid[30]_i_8 
       (.I0(req_src_i_6_n_0),
        .I1(req_src_i_18_n_0),
        .I2(req_src_i_17_n_0),
        .I3(\CPU/ifu_isu_data[inst] [14]),
        .I4(req_src_i_16_n_0),
        .I5(req_src_i_15_n_0),
        .O(\reg_GPR_valid[30]_i_8_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hCCCCCCCC8888888C)) 
    \reg_GPR_valid[31]_i_1_comp 
       (.I0(\reg_GPR_valid[28]_i_4_n_0 ),
        .I1(\reg_GPR_valid[31]_i_2_n_0 ),
        .I2(\skd_data[PC][22]_i_5_n_0 ),
        .I3(\skd_data[PC][22]_i_4_n_0 ),
        .I4(\reg_GPR_valid[31]_i_6_n_0 ),
        .I5(\reg_GPR_valid[31]_i_4_n_0_repN ),
        .O(\reg_GPR_valid[31]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hEAAAAAAA)) 
    \reg_GPR_valid[31]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [31]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[31]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[31]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF2F200A2FFFFFFFF)) 
    \reg_GPR_valid[31]_i_3 
       (.I0(\skd_data[rd][1]_i_5_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [15]),
        .I2(\skd_data[rd][1]_i_4_n_0 ),
        .I3(\skd_data[rd][1]_i_3_n_0 ),
        .I4(\skd_data[rd][1]_i_2_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [1]),
        .O(\reg_GPR_valid[31]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hFF01FFFF)) 
    \reg_GPR_valid[31]_i_4 
       (.I0(\skd_data[PC][22]_i_4_n_0 ),
        .I1(\skd_data[PC][22]_i_5_n_0 ),
        .I2(\reg_GPR_valid[31]_i_6_n_0 ),
        .I3(\reg_GPR_valid[28]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[extra] [0]),
        .O(\reg_GPR_valid[31]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT5 #(
    .INIT(32'hF7FFFFFF)) 
    \reg_GPR_valid[31]_i_4_comp 
       (.I0(\CPU/ifu_isu_data[inst] [2]),
        .I1(\CPU/ifu_isu_data[inst] [4]),
        .I2(\reg_GPR_valid[31]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[extra] [3]),
        .I4(\CPU/isu_bse_req_data[extra] [0]),
        .O(\reg_GPR_valid[31]_i_4_n_0_repN ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT5 #(
    .INIT(32'hFFEFFFFF)) 
    \reg_GPR_valid[31]_i_4_comp_1 
       (.I0(\CPU/isu_bse_req_data[extra] [4]),
        .I1(\CPU/isu_bse_req_data[extra] [1]),
        .I2(\CPU/isu_bse_req_data[extra] [3]),
        .I3(\CPU/isu_bse_req_data[extra] [2]),
        .I4(\CPU/isu_bse_req_data[extra] [0]),
        .O(\reg_GPR_valid[31]_i_4_n_0_repN_1 ));
  LUT6 #(
    .INIT(64'hAAAAA8AA00000000)) 
    \reg_GPR_valid[31]_i_5 
       (.I0(\CPU/u_isu/WBU_rd [0]),
        .I1(\CPU/mul_isu_valid ),
        .I2(\CPU/alu_isu_valid ),
        .I3(reg_valid_i_2__2_n_0),
        .I4(\CPU/urt_isu_valid ),
        .I5(\CPU/u_isu/WBU_rd [1]),
        .O(\reg_GPR_valid[31]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h88888A88AAAAAAAA)) 
    \reg_GPR_valid[31]_i_6 
       (.I0(\skd_data[PC][22]_i_7_n_0 ),
        .I1(\reg_GPR_valid[31]_i_7_n_0 ),
        .I2(\tx_data_q[7]_i_7_n_0 ),
        .I3(\skd_data[PC][22]_i_11_n_0 ),
        .I4(rst),
        .I5(\reg_GPR_valid[30]_i_5_n_0 ),
        .O(\reg_GPR_valid[31]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000000040)) 
    \reg_GPR_valid[31]_i_7 
       (.I0(req_src_i_4_n_0),
        .I1(\reg_GPR_valid[30]_i_7_n_0 ),
        .I2(reg_valid_i_6_n_0),
        .I3(rst),
        .I4(\CPU/u_ext_ram/tmp_valid ),
        .I5(req_src_i_4__0_n_0),
        .O(\reg_GPR_valid[31]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA8AAAAAAAAAA)) 
    \reg_GPR_valid[3]_i_1 
       (.I0(\reg_GPR_valid[3]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [2]),
        .I2(\reg_GPR_valid[30]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[extra] [0]),
        .I4(\reg_GPR_valid[31]_i_3_n_0 ),
        .I5(\reg_GPR_valid[7]_i_3_n_0 ),
        .O(\reg_GPR_valid[3]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAAABAA)) 
    \reg_GPR_valid[3]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [3]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[31]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[3]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAA2AAAAAAAAAAAA)) 
    \reg_GPR_valid[4]_i_1 
       (.I0(\reg_GPR_valid[4]_i_2_n_0 ),
        .I1(\CPU/isu_ifu_ready ),
        .I2(\CPU/isu_bse_req_data[extra] [3]),
        .I3(\CPU/isu_bse_req_data[extra] [4]),
        .I4(\CPU/isu_bse_req_data[extra] [2]),
        .I5(\reg_GPR_valid[20]_i_3_n_0 ),
        .O(\reg_GPR_valid[4]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAABAAA)) 
    \reg_GPR_valid[4]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [4]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\reg_GPR_valid[28]_i_5_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[4]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAA8A)) 
    \reg_GPR_valid[5]_i_1 
       (.I0(\reg_GPR_valid[5]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [3]),
        .I2(\CPU/isu_bse_req_data[extra] [2]),
        .I3(\CPU/isu_bse_req_data[extra] [1]),
        .I4(\reg_GPR_valid[31]_i_4_n_0 ),
        .I5(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[5]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAABAAA)) 
    \reg_GPR_valid[5]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [5]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\reg_GPR_valid[29]_i_3_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[5]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAA8A)) 
    \reg_GPR_valid[6]_i_1 
       (.I0(\reg_GPR_valid[6]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [3]),
        .I2(\CPU/isu_bse_req_data[extra] [2]),
        .I3(\reg_GPR_valid[30]_i_2_n_0 ),
        .I4(\reg_GPR_valid[30]_i_3_n_0 ),
        .I5(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_GPR_valid[6]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAABAAA)) 
    \reg_GPR_valid[6]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [6]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\reg_GPR_valid[30]_i_6_n_0 ),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[6]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAA8AAAAAAAAAAAAA)) 
    \reg_GPR_valid[7]_i_1 
       (.I0(\reg_GPR_valid[7]_i_2_n_0 ),
        .I1(\reg_GPR_valid[30]_i_3_n_0 ),
        .I2(\CPU/isu_bse_req_data[extra] [0]),
        .I3(\reg_GPR_valid[31]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [2]),
        .I5(\reg_GPR_valid[7]_i_3_n_0 ),
        .O(\reg_GPR_valid[7]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAABAAA)) 
    \reg_GPR_valid[7]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [7]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [2]),
        .I3(\reg_GPR_valid[31]_i_5_n_0 ),
        .I4(\CPU/u_isu/WBU_rd [3]),
        .O(\reg_GPR_valid[7]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h1)) 
    \reg_GPR_valid[7]_i_3 
       (.I0(\CPU/isu_bse_req_data[extra] [4]),
        .I1(\CPU/isu_bse_req_data[extra] [3]),
        .O(\reg_GPR_valid[7]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hAAAA8AAA)) 
    \reg_GPR_valid[8]_i_1 
       (.I0(\reg_GPR_valid[8]_i_2_n_0 ),
        .I1(\reg_GPR_valid[24]_i_3_n_0 ),
        .I2(\CPU/isu_ifu_ready ),
        .I3(\CPU/isu_bse_req_data[extra] [3]),
        .I4(\CPU/ifu_isu_data[inst] [4]),
        .O(\reg_GPR_valid[8]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAABAAAAA)) 
    \reg_GPR_valid[8]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [8]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [3]),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\reg_GPR_valid[28]_i_5_n_0 ),
        .O(\reg_GPR_valid[8]_i_2_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h3333333322222223)) 
    \reg_GPR_valid[9]_i_1_comp 
       (.I0(\reg_GPR_valid[28]_i_4_n_0 ),
        .I1(\reg_GPR_valid[9]_i_2_n_0 ),
        .I2(\skd_data[PC][22]_i_5_n_0 ),
        .I3(\skd_data[PC][22]_i_4_n_0 ),
        .I4(\reg_GPR_valid[31]_i_6_n_0 ),
        .I5(\reg_GPR_valid[31]_i_4_n_0_repN_1 ),
        .O(\reg_GPR_valid[9]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h55455555)) 
    \reg_GPR_valid[9]_i_2 
       (.I0(\CPU/u_isu/reg_GPR_valid [9]),
        .I1(\CPU/u_isu/WBU_rd [4]),
        .I2(\CPU/u_isu/WBU_rd [3]),
        .I3(\CPU/u_isu/WBU_rd [2]),
        .I4(\reg_GPR_valid[29]_i_3_n_0 ),
        .O(\reg_GPR_valid[9]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hC9CCDDDDC9CC8888)) 
    \reg_IFU_PC[real_PC][10]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [10]),
        .I2(\reg_IFU_PC[real_PC][10]_i_2_n_0 ),
        .I3(\CPU/ifu_isu_core_data[PC] [9]),
        .I4(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I5(\CPU/ifu_isu_core_data[inst] [18]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [10]));
  LUT4 #(
    .INIT(16'h1DFF)) 
    \reg_IFU_PC[real_PC][10]_i_2 
       (.I0(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [6]),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/redirect_data_q_reg[real_PC_n_0_][8] ),
        .I3(\reg_IFU_PC[real_PC][8]_i_2_n_0 ),
        .O(\reg_IFU_PC[real_PC][10]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h9CDD9C88)) 
    \reg_IFU_PC[real_PC][11]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [11]),
        .I2(\reg_IFU_PC[real_PC][11]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [19]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [11]));
  LUT6 #(
    .INIT(64'h00000000B8308800)) 
    \reg_IFU_PC[real_PC][11]_i_2 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][9] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [7]),
        .I3(\CPU/redirect_data_q_reg[real_PC_n_0_][10] ),
        .I4(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [8]),
        .I5(\reg_IFU_PC[real_PC][10]_i_2_n_0 ),
        .O(\reg_IFU_PC[real_PC][11]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h9CDD9C88)) 
    \reg_IFU_PC[real_PC][12]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [12]),
        .I2(\reg_IFU_PC[real_PC][12]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [20]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [12]));
  LUT6 #(
    .INIT(64'h00E2000000000000)) 
    \reg_IFU_PC[real_PC][12]_i_2 
       (.I0(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [9]),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/redirect_data_q_reg[real_PC_n_0_][11] ),
        .I3(\reg_IFU_PC[real_PC][10]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[PC] [10]),
        .I5(\CPU/ifu_isu_core_data[PC] [9]),
        .O(\reg_IFU_PC[real_PC][12]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h9CDD9C88)) 
    \reg_IFU_PC[real_PC][13]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [13]),
        .I2(\reg_IFU_PC[real_PC][13]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [21]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [13]));
  LUT6 #(
    .INIT(64'hC000A0A0C0000000)) 
    \reg_IFU_PC[real_PC][13]_i_2 
       (.I0(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [10]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][12] ),
        .I2(\reg_IFU_PC[real_PC][11]_i_2_n_0 ),
        .I3(\CPU/redirect_data_q_reg[real_PC_n_0_][11] ),
        .I4(\CPU/redirect_valid_q ),
        .I5(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [9]),
        .O(\reg_IFU_PC[real_PC][13]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h9CDD9C88)) 
    \reg_IFU_PC[real_PC][14]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [14]),
        .I2(\reg_IFU_PC[real_PC][14]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [22]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [14]));
  LUT6 #(
    .INIT(64'hC000A0A0C0000000)) 
    \reg_IFU_PC[real_PC][14]_i_2 
       (.I0(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [11]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][13] ),
        .I2(\reg_IFU_PC[real_PC][12]_i_2_n_0 ),
        .I3(\CPU/redirect_data_q_reg[real_PC_n_0_][12] ),
        .I4(\CPU/redirect_valid_q ),
        .I5(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [10]),
        .O(\reg_IFU_PC[real_PC][14]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h9CDD9C88)) 
    \reg_IFU_PC[real_PC][15]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [15]),
        .I2(\reg_IFU_PC[real_PC][16]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [23]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [15]));
  LUT6 #(
    .INIT(64'h9CCCDDDD9CCC8888)) 
    \reg_IFU_PC[real_PC][16]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [16]),
        .I2(\reg_IFU_PC[real_PC][16]_i_2_n_0 ),
        .I3(\CPU/ifu_isu_core_data[PC] [15]),
        .I4(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I5(\CPU/ifu_isu_core_data[inst] [24]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [16]));
  LUT6 #(
    .INIT(64'hC000A0A0C0000000)) 
    \reg_IFU_PC[real_PC][16]_i_2 
       (.I0(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [12]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][14] ),
        .I2(\reg_IFU_PC[real_PC][13]_i_2_n_0 ),
        .I3(\CPU/redirect_data_q_reg[real_PC_n_0_][13] ),
        .I4(\CPU/redirect_valid_q ),
        .I5(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [11]),
        .O(\reg_IFU_PC[real_PC][16]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \reg_IFU_PC[real_PC][17]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][17] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [15]),
        .I3(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I4(\reg_IFU_PC[real_PC][17]_i_2_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [17]));
  LUT6 #(
    .INIT(64'h5F9959999099A999)) 
    \reg_IFU_PC[real_PC][17]_i_2 
       (.I0(\CPU/ifu_isu_core_data[PC] [17]),
        .I1(\reg_IFU_PC[real_PC][20]_i_3_n_0 ),
        .I2(\CPU/ifu_isu_core_data[inst] [28]),
        .I3(\CPU/ifu_isu_core_data[inst] [27]),
        .I4(\CPU/ifu_isu_core_data[inst] [26]),
        .I5(\CPU/ifu_isu_core_data[inst] [25]),
        .O(\reg_IFU_PC[real_PC][17]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hB8FFB8FFB8FFB800)) 
    \reg_IFU_PC[real_PC][18]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][18] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [16]),
        .I3(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I4(\reg_IFU_PC[real_PC][18]_i_2_n_0 ),
        .I5(\reg_IFU_PC[real_PC][18]_i_3_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [18]));
  LUT6 #(
    .INIT(64'h8008008808800000)) 
    \reg_IFU_PC[real_PC][18]_i_2 
       (.I0(\CPU/ifu_isu_core_data[inst] [28]),
        .I1(\CPU/ifu_isu_core_data[inst] [27]),
        .I2(\CPU/ifu_isu_core_data[PC] [17]),
        .I3(\CPU/ifu_isu_core_data[inst] [26]),
        .I4(\CPU/ifu_isu_core_data[inst] [25]),
        .I5(\CPU/ifu_isu_core_data[PC] [18]),
        .O(\reg_IFU_PC[real_PC][18]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF88888F8F8F88888)) 
    \reg_IFU_PC[real_PC][18]_i_3 
       (.I0(\reg_IFU_PC[real_PC][19]_i_4_n_0 ),
        .I1(\CPU/ifu_isu_core_data[inst] [5]),
        .I2(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_core_data[PC] [18]),
        .I5(\CPU/ifu_isu_core_data[PC] [17]),
        .O(\reg_IFU_PC[real_PC][18]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hBBBBBBB8BBB8BBB8)) 
    \reg_IFU_PC[real_PC][19]_i_1 
       (.I0(\CPU/ifu_isu_core_data[PC] [19]),
        .I1(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I2(\reg_IFU_PC[real_PC][19]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][19]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [6]),
        .I5(\reg_IFU_PC[real_PC][19]_i_4_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [19]));
  LUT6 #(
    .INIT(64'hA8022A80A802AA00)) 
    \reg_IFU_PC[real_PC][19]_i_2 
       (.I0(\reg_IFU_PC[real_PC][22]_i_4_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [18]),
        .I2(\CPU/ifu_isu_core_data[PC] [17]),
        .I3(\CPU/ifu_isu_core_data[PC] [19]),
        .I4(\CPU/ifu_isu_core_data[inst] [26]),
        .I5(\CPU/ifu_isu_core_data[inst] [25]),
        .O(\reg_IFU_PC[real_PC][19]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hF0780000)) 
    \reg_IFU_PC[real_PC][19]_i_3 
       (.I0(\CPU/ifu_isu_core_data[PC] [18]),
        .I1(\CPU/ifu_isu_core_data[PC] [17]),
        .I2(\CPU/ifu_isu_core_data[PC] [19]),
        .I3(\reg_IFU_PC[real_PC][20]_i_3_n_0 ),
        .I4(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .O(\reg_IFU_PC[real_PC][19]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'h08)) 
    \reg_IFU_PC[real_PC][19]_i_4 
       (.I0(\CPU/ifu_isu_core_data[inst] [26]),
        .I1(\CPU/ifu_isu_core_data[inst] [27]),
        .I2(\CPU/ifu_isu_core_data[inst] [28]),
        .O(\reg_IFU_PC[real_PC][19]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hFF55FF55EA04EE00)) 
    \reg_IFU_PC[real_PC][20]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I2(\reg_IFU_PC[real_PC][20]_i_3_n_0 ),
        .I3(\CPU/ifu_isu_core_data[PC] [20]),
        .I4(\reg_IFU_PC[real_PC][20]_i_4_n_0 ),
        .I5(\reg_IFU_PC[real_PC][20]_i_5_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [20]));
  LUT4 #(
    .INIT(16'h37B7)) 
    \reg_IFU_PC[real_PC][20]_i_2 
       (.I0(\CPU/ifu_isu_core_data[inst] [28]),
        .I1(\CPU/ifu_isu_core_data[inst] [27]),
        .I2(\CPU/ifu_isu_core_data[inst] [26]),
        .I3(\CPU/ifu_isu_core_data[inst] [25]),
        .O(\reg_IFU_PC[real_PC][20]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFBFFFFFFF)) 
    \reg_IFU_PC[real_PC][20]_i_3 
       (.I0(\reg_IFU_PC[real_PC][20]_i_6_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [12]),
        .I2(\CPU/ifu_isu_core_data[PC] [13]),
        .I3(\CPU/ifu_isu_core_data[PC] [11]),
        .I4(\CPU/ifu_isu_core_data[PC] [10]),
        .I5(\reg_IFU_PC[real_PC][20]_i_7_n_0 ),
        .O(\reg_IFU_PC[real_PC][20]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h8A800A0080800000)) 
    \reg_IFU_PC[real_PC][20]_i_4 
       (.I0(\CPU/ifu_isu_core_data[PC] [19]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][17] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [15]),
        .I4(\CPU/redirect_data_q_reg[real_PC_n_0_][18] ),
        .I5(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [16]),
        .O(\reg_IFU_PC[real_PC][20]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h30330000AA000000)) 
    \reg_IFU_PC[real_PC][20]_i_5 
       (.I0(\CPU/ifu_isu_core_data[inst] [7]),
        .I1(\reg_IFU_PC[real_PC][20]_i_8_n_0 ),
        .I2(\CPU/ifu_isu_core_data[inst] [25]),
        .I3(\CPU/ifu_isu_core_data[inst] [26]),
        .I4(\CPU/ifu_isu_core_data[inst] [27]),
        .I5(\CPU/ifu_isu_core_data[inst] [28]),
        .O(\reg_IFU_PC[real_PC][20]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h757FFFFFFFFFFFFF)) 
    \reg_IFU_PC[real_PC][20]_i_6 
       (.I0(\CPU/ifu_isu_core_data[PC] [15]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][16] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [14]),
        .I4(\CPU/ifu_isu_core_data[PC] [7]),
        .I5(\CPU/ifu_isu_core_data[PC] [8]),
        .O(\reg_IFU_PC[real_PC][20]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h7FFFFFFFFFFFFFFF)) 
    \reg_IFU_PC[real_PC][20]_i_7 
       (.I0(\CPU/ifu_isu_core_data[PC] [14]),
        .I1(\CPU/ifu_isu_core_data[PC] [9]),
        .I2(\reg_IFU_PC[real_PC][5]_i_2_n_0 ),
        .I3(\CPU/ifu_isu_core_data[PC] [5]),
        .I4(\CPU/ifu_isu_core_data[PC] [4]),
        .I5(\CPU/ifu_isu_core_data[PC] [6]),
        .O(\reg_IFU_PC[real_PC][20]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h2D0F0F0F0F0F0FC3)) 
    \reg_IFU_PC[real_PC][20]_i_8 
       (.I0(\CPU/ifu_isu_core_data[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [26]),
        .I2(\CPU/ifu_isu_core_data[PC] [20]),
        .I3(\CPU/ifu_isu_core_data[PC] [18]),
        .I4(\CPU/ifu_isu_core_data[PC] [17]),
        .I5(\CPU/ifu_isu_core_data[PC] [19]),
        .O(\reg_IFU_PC[real_PC][20]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hB8FFB8FFB8FFB800)) 
    \reg_IFU_PC[real_PC][21]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][21] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [19]),
        .I3(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I4(\reg_IFU_PC[real_PC][21]_i_2_n_0 ),
        .I5(\reg_IFU_PC[real_PC][21]_i_3_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [21]));
  LUT6 #(
    .INIT(64'h00AA8A2020AAAA00)) 
    \reg_IFU_PC[real_PC][21]_i_2 
       (.I0(\reg_IFU_PC[real_PC][22]_i_4_n_0 ),
        .I1(\CPU/ifu_isu_core_data[inst] [26]),
        .I2(\CPU/ifu_isu_core_data[inst] [25]),
        .I3(\CPU/ifu_isu_core_data[PC] [21]),
        .I4(\reg_IFU_PC[real_PC][22]_i_7_n_0 ),
        .I5(\reg_IFU_PC[real_PC][22]_i_6_n_0 ),
        .O(\reg_IFU_PC[real_PC][21]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF88888F8F8F88888)) 
    \reg_IFU_PC[real_PC][21]_i_3 
       (.I0(\reg_IFU_PC[real_PC][19]_i_4_n_0 ),
        .I1(\CPU/ifu_isu_core_data[inst] [8]),
        .I2(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_core_data[PC] [21]),
        .I5(\reg_IFU_PC[real_PC][22]_i_6_n_0 ),
        .O(\reg_IFU_PC[real_PC][21]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hBBBB8B88)) 
    \reg_IFU_PC[real_PC][22]_i_1 
       (.I0(\CPU/ifu_isu_core_data[PC] [22]),
        .I1(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I2(\reg_IFU_PC[real_PC][22]_i_3_n_0 ),
        .I3(\reg_IFU_PC[real_PC][22]_i_4_n_0 ),
        .I4(\reg_IFU_PC[real_PC][22]_i_5_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [22]));
  LUT3 #(
    .INIT(8'h4F)) 
    \reg_IFU_PC[real_PC][22]_i_2 
       (.I0(\CPU/redirect_valid_q ),
        .I1(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/ifu_isu_core_valid ),
        .O(\reg_IFU_PC[real_PC][22]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h0CF30CF3A053CCF3)) 
    \reg_IFU_PC[real_PC][22]_i_3 
       (.I0(\reg_IFU_PC[real_PC][22]_i_6_n_0 ),
        .I1(\reg_IFU_PC[real_PC][22]_i_7_n_0 ),
        .I2(\CPU/ifu_isu_core_data[PC] [21]),
        .I3(\CPU/ifu_isu_core_data[PC] [22]),
        .I4(\CPU/ifu_isu_core_data[inst] [25]),
        .I5(\CPU/ifu_isu_core_data[inst] [26]),
        .O(\reg_IFU_PC[real_PC][22]_i_3_n_0 ));
  LUT4 #(
    .INIT(16'hB000)) 
    \reg_IFU_PC[real_PC][22]_i_4 
       (.I0(\CPU/ifu_isu_core_data[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [26]),
        .I2(\CPU/ifu_isu_core_data[inst] [27]),
        .I3(\CPU/ifu_isu_core_data[inst] [28]),
        .O(\reg_IFU_PC[real_PC][22]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hF888F8F8F8888888)) 
    \reg_IFU_PC[real_PC][22]_i_5 
       (.I0(\reg_IFU_PC[real_PC][19]_i_4_n_0 ),
        .I1(\CPU/ifu_isu_core_data[inst] [9]),
        .I2(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I3(\CPU/ifu_isu_core_data[PC] [22]),
        .I4(\reg_IFU_PC[real_PC][20]_i_3_n_0 ),
        .I5(\reg_IFU_PC[real_PC][22]_i_8_n_0 ),
        .O(\reg_IFU_PC[real_PC][22]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hA808000000000000)) 
    \reg_IFU_PC[real_PC][22]_i_6 
       (.I0(\CPU/ifu_isu_core_data[PC] [20]),
        .I1(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [16]),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/redirect_data_q_reg[real_PC_n_0_][18] ),
        .I4(\CPU/ifu_isu_core_data[PC] [17]),
        .I5(\CPU/ifu_isu_core_data[PC] [19]),
        .O(\reg_IFU_PC[real_PC][22]_i_6_n_0 ));
  LUT5 #(
    .INIT(32'h00000004)) 
    \reg_IFU_PC[real_PC][22]_i_7 
       (.I0(\CPU/ifu_isu_core_data[PC] [19]),
        .I1(\CPU/ifu_isu_core_data[inst] [26]),
        .I2(\CPU/ifu_isu_core_data[PC] [17]),
        .I3(\CPU/ifu_isu_core_data[PC] [18]),
        .I4(\CPU/ifu_isu_core_data[PC] [20]),
        .O(\reg_IFU_PC[real_PC][22]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h6AAAAAAAAAAAAAAA)) 
    \reg_IFU_PC[real_PC][22]_i_8 
       (.I0(\CPU/ifu_isu_core_data[PC] [22]),
        .I1(\CPU/ifu_isu_core_data[PC] [20]),
        .I2(\CPU/ifu_isu_core_data[PC] [18]),
        .I3(\CPU/ifu_isu_core_data[PC] [17]),
        .I4(\CPU/ifu_isu_core_data[PC] [19]),
        .I5(\CPU/ifu_isu_core_data[PC] [21]),
        .O(\reg_IFU_PC[real_PC][22]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hDDDDD888D899D899)) 
    \reg_IFU_PC[real_PC][2]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [2]),
        .I2(\CPU/ifu_isu_core_data[inst] [0]),
        .I3(\reg_IFU_PC[real_PC][22]_i_4_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [10]),
        .I5(\reg_IFU_PC[real_PC][19]_i_4_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [2]));
  LUT5 #(
    .INIT(32'hDDDD9C88)) 
    \reg_IFU_PC[real_PC][3]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [3]),
        .I2(\CPU/ifu_isu_core_data[PC] [2]),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\reg_IFU_PC[real_PC][3]_i_2_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [3]));
  LUT6 #(
    .INIT(64'h8C00F0008C000000)) 
    \reg_IFU_PC[real_PC][3]_i_2 
       (.I0(\CPU/ifu_isu_core_data[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [1]),
        .I2(\CPU/ifu_isu_core_data[inst] [26]),
        .I3(\CPU/ifu_isu_core_data[inst] [27]),
        .I4(\CPU/ifu_isu_core_data[inst] [28]),
        .I5(\CPU/ifu_isu_core_data[inst] [11]),
        .O(\reg_IFU_PC[real_PC][3]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hDDDDDDDD9CCC8888)) 
    \reg_IFU_PC[real_PC][4]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [4]),
        .I2(\CPU/ifu_isu_core_data[PC] [2]),
        .I3(\CPU/ifu_isu_core_data[PC] [3]),
        .I4(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I5(\reg_IFU_PC[real_PC][4]_i_2_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [4]));
  LUT6 #(
    .INIT(64'h8C00F0008C000000)) 
    \reg_IFU_PC[real_PC][4]_i_2 
       (.I0(\CPU/ifu_isu_core_data[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [2]),
        .I2(\CPU/ifu_isu_core_data[inst] [26]),
        .I3(\CPU/ifu_isu_core_data[inst] [27]),
        .I4(\CPU/ifu_isu_core_data[inst] [28]),
        .I5(\CPU/ifu_isu_core_data[inst] [12]),
        .O(\reg_IFU_PC[real_PC][4]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hDDDDDDDD9CCC8888)) 
    \reg_IFU_PC[real_PC][5]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [5]),
        .I2(\reg_IFU_PC[real_PC][5]_i_2_n_0 ),
        .I3(\CPU/ifu_isu_core_data[PC] [4]),
        .I4(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I5(\reg_IFU_PC[real_PC][5]_i_3_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [5]));
  LUT5 #(
    .INIT(32'hCCA000A0)) 
    \reg_IFU_PC[real_PC][5]_i_2 
       (.I0(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [1]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][3] ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [0]),
        .I3(\CPU/redirect_valid_q ),
        .I4(\CPU/redirect_data_q_reg[real_PC_n_0_][2] ),
        .O(\reg_IFU_PC[real_PC][5]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h8C00F0008C000000)) 
    \reg_IFU_PC[real_PC][5]_i_3 
       (.I0(\CPU/ifu_isu_core_data[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [3]),
        .I2(\CPU/ifu_isu_core_data[inst] [26]),
        .I3(\CPU/ifu_isu_core_data[inst] [27]),
        .I4(\CPU/ifu_isu_core_data[inst] [28]),
        .I5(\CPU/ifu_isu_core_data[inst] [13]),
        .O(\reg_IFU_PC[real_PC][5]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hF5F5A4E0)) 
    \reg_IFU_PC[real_PC][6]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_core_data[PC] [6]),
        .I3(\reg_IFU_PC[real_PC][6]_i_2_n_0 ),
        .I4(\reg_IFU_PC[real_PC][6]_i_3_n_0 ),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [6]));
  LUT6 #(
    .INIT(64'hA808000000000000)) 
    \reg_IFU_PC[real_PC][6]_i_2 
       (.I0(\CPU/ifu_isu_core_data[PC] [5]),
        .I1(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [1]),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/redirect_data_q_reg[real_PC_n_0_][3] ),
        .I4(\CPU/ifu_isu_core_data[PC] [2]),
        .I5(\CPU/ifu_isu_core_data[PC] [4]),
        .O(\reg_IFU_PC[real_PC][6]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h8C00F0008C000000)) 
    \reg_IFU_PC[real_PC][6]_i_3 
       (.I0(\CPU/ifu_isu_core_data[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [4]),
        .I2(\CPU/ifu_isu_core_data[inst] [26]),
        .I3(\CPU/ifu_isu_core_data[inst] [27]),
        .I4(\CPU/ifu_isu_core_data[inst] [28]),
        .I5(\CPU/ifu_isu_core_data[inst] [14]),
        .O(\reg_IFU_PC[real_PC][6]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hE1F5E1A0)) 
    \reg_IFU_PC[real_PC][7]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\reg_IFU_PC[real_PC][7]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_core_data[PC] [7]),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [15]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [7]));
  LUT5 #(
    .INIT(32'h7FFFFFFF)) 
    \reg_IFU_PC[real_PC][7]_i_2 
       (.I0(\CPU/ifu_isu_core_data[PC] [6]),
        .I1(\CPU/ifu_isu_core_data[PC] [4]),
        .I2(\CPU/ifu_isu_core_data[PC] [2]),
        .I3(\CPU/ifu_isu_core_data[PC] [3]),
        .I4(\CPU/ifu_isu_core_data[PC] [5]),
        .O(\reg_IFU_PC[real_PC][7]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h9CDD9C88)) 
    \reg_IFU_PC[real_PC][8]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\CPU/ifu_isu_core_data[PC] [8]),
        .I2(\reg_IFU_PC[real_PC][8]_i_2_n_0 ),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [16]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [8]));
  LUT6 #(
    .INIT(64'h8000000000000000)) 
    \reg_IFU_PC[real_PC][8]_i_2 
       (.I0(\CPU/ifu_isu_core_data[PC] [7]),
        .I1(\CPU/ifu_isu_core_data[PC] [5]),
        .I2(\CPU/ifu_isu_core_data[PC] [3]),
        .I3(\CPU/ifu_isu_core_data[PC] [2]),
        .I4(\CPU/ifu_isu_core_data[PC] [4]),
        .I5(\CPU/ifu_isu_core_data[PC] [6]),
        .O(\reg_IFU_PC[real_PC][8]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hE1F5E1A0)) 
    \reg_IFU_PC[real_PC][9]_i_1 
       (.I0(\reg_IFU_PC[real_PC][22]_i_2_n_0 ),
        .I1(\reg_IFU_PC[real_PC][10]_i_2_n_0 ),
        .I2(\CPU/ifu_isu_core_data[PC] [9]),
        .I3(\reg_IFU_PC[real_PC][20]_i_2_n_0 ),
        .I4(\CPU/ifu_isu_core_data[inst] [17]),
        .O(\CPU/u_ifu/nxt_IFU_PC[real_PC] [9]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][10]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [8]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][10] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [8]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [8]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][11]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [9]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][11] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [9]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [9]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][12]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [10]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][12] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [10]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [10]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][13]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [11]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][13] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [11]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [11]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][14]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [12]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][14] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [12]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [12]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][15]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [13]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][15] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [13]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [13]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][16]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [14]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][16] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [14]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [14]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][17]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [15]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][17] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [15]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [15]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][18]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [16]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][18] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [16]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [16]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][19]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [17]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][19] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [17]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [17]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][20]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [18]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][20] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [18]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [18]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][21]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [19]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][21] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [19]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [19]));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT4 #(
    .INIT(16'h00FD)) 
    \reg_data[PC][22]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/reg_valid ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/isu_ifu_ready ),
        .I3(rst),
        .O(\reg_data[PC][22]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][22]_i_2 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [20]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][22] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [20]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [20]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][2]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [0]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][2] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [0]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [0]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][3]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [1]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][3] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [1]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [1]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][4]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [2]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][4] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [2]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [2]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][5]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [3]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][5] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [3]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [3]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][6]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [4]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][6] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [4]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [4]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][7]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [5]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][7] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [5]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [5]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][8]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [6]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][8] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [6]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [6]));
  LUT5 #(
    .INIT(32'hCACACFC0)) 
    \reg_data[PC][9]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[PC] [7]),
        .I1(\CPU/redirect_data_q_reg[real_PC_n_0_][9] ),
        .I2(\CPU/redirect_valid_q ),
        .I3(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [7]),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_ifu_isu/p_0_in [7]));
  (* SOFT_HLUTNM = "soft_lutpair102" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][0]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [0]),
        .I1(\CPU/isu_alu_data[data][0]_repN ),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [0]));
  (* SOFT_HLUTNM = "soft_lutpair148" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][0]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [0]),
        .I1(\CPU/mul_isu_raw_data[data] [0]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [0]));
  (* SOFT_HLUTNM = "soft_lutpair139" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][0]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [0]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [0]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [0]));
  (* SOFT_HLUTNM = "soft_lutpair170" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][0]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [0]),
        .I1(\CPU/urt_isu_raw_data[data] [0]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [0]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][0]_i_1__3 
       (.I0(ext_ram_data_IBUF[0]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[24]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][0]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [0]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][0]_i_2 
       (.I0(ext_ram_data_IBUF[0]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[16]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[8]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][0]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][10]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [10]),
        .I1(\CPU/isu_alu_data[data] [10]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [10]));
  (* SOFT_HLUTNM = "soft_lutpair153" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][10]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [10]),
        .I1(\CPU/mul_isu_raw_data[data] [10]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [10]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][10]_i_1__1 
       (.I0(ext_ram_rdat[10]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [10]));
  (* SOFT_HLUTNM = "soft_lutpair128" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][10]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [10]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [10]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [10]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][10]_i_2 
       (.I0(ext_ram_data_IBUF[10]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[10]));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][11]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [11]),
        .I1(\CPU/isu_alu_data[data] [11]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [11]));
  (* SOFT_HLUTNM = "soft_lutpair154" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][11]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [11]),
        .I1(\CPU/mul_isu_raw_data[data] [11]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [11]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][11]_i_1__1 
       (.I0(ext_ram_rdat[11]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [11]));
  (* SOFT_HLUTNM = "soft_lutpair128" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][11]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [11]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [11]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [11]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][11]_i_2 
       (.I0(ext_ram_data_IBUF[11]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[11]));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][12]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [12]),
        .I1(\reg_data[data][12]_i_2_n_0 ),
        .I2(\skd_data[data][12]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][12]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [12]));
  (* SOFT_HLUTNM = "soft_lutpair154" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][12]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [12]),
        .I1(\CPU/mul_isu_raw_data[data] [12]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [12]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][12]_i_1__1 
       (.I0(ext_ram_rdat[12]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [12]));
  (* SOFT_HLUTNM = "soft_lutpair129" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][12]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [12]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [12]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [12]));
  LUT6 #(
    .INIT(64'h000002A2AAAA02A2)) 
    \reg_data[data][12]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][13]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][12]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\reg_data[data][12]_i_3_n_0 ),
        .O(\reg_data[data][12]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][12]_i_2__0 
       (.I0(ext_ram_data_IBUF[12]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[12]));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \reg_data[data][12]_i_3 
       (.I0(\skd_data[data][13]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][15]_i_11_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][12]_i_5_n_0 ),
        .O(\reg_data[data][12]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][13]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [13]),
        .I1(\reg_data[data][13]_i_2_n_0 ),
        .I2(\skd_data[data][13]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][13]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [13]));
  (* SOFT_HLUTNM = "soft_lutpair155" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][13]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [13]),
        .I1(\CPU/mul_isu_raw_data[data] [13]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [13]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][13]_i_1__1 
       (.I0(ext_ram_rdat[13]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [13]));
  (* SOFT_HLUTNM = "soft_lutpair129" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][13]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [13]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [13]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [13]));
  LUT6 #(
    .INIT(64'h000002A2AAAA02A2)) 
    \reg_data[data][13]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][14]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][13]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\reg_data[data][13]_i_3_n_0 ),
        .O(\reg_data[data][13]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][13]_i_2__0 
       (.I0(ext_ram_data_IBUF[13]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[13]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \reg_data[data][13]_i_3 
       (.I0(\skd_data[data][14]_i_9_n_0 ),
        .I1(\skd_data[data][14]_i_10_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][13]_i_9_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .I5(\skd_data[data][15]_i_11_n_0 ),
        .O(\reg_data[data][13]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][14]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [14]),
        .I1(\reg_data[data][14]_i_2_n_0 ),
        .I2(\skd_data[data][14]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][14]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [14]));
  (* SOFT_HLUTNM = "soft_lutpair155" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][14]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [14]),
        .I1(\CPU/mul_isu_raw_data[data] [14]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [14]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][14]_i_1__1 
       (.I0(ext_ram_rdat[14]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [14]));
  (* SOFT_HLUTNM = "soft_lutpair130" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][14]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [14]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [14]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [14]));
  LUT6 #(
    .INIT(64'h000002A2AAAA02A2)) 
    \reg_data[data][14]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][15]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][14]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\reg_data[data][14]_i_3_n_0 ),
        .O(\reg_data[data][14]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][14]_i_2__0 
       (.I0(ext_ram_data_IBUF[14]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[14]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \reg_data[data][14]_i_3 
       (.I0(\skd_data[data][15]_i_11_n_0 ),
        .I1(\skd_data[data][15]_i_12_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][14]_i_9_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .I5(\skd_data[data][14]_i_10_n_0 ),
        .O(\reg_data[data][14]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hAAAACFC0)) 
    \reg_data[data][15]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [15]),
        .I1(\reg_data[data][15]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wen] ),
        .I3(\skd_data[data][15]_i_4_n_0 ),
        .I4(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [15]));
  (* SOFT_HLUTNM = "soft_lutpair156" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][15]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [15]),
        .I1(\CPU/mul_isu_raw_data[data] [15]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [15]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][15]_i_1__1 
       (.I0(ext_ram_rdat[15]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [15]));
  (* SOFT_HLUTNM = "soft_lutpair130" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][15]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [15]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [15]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [15]));
  LUT6 #(
    .INIT(64'hBBB8FFFFBBB80000)) 
    \reg_data[data][15]_i_2 
       (.I0(\reg_data[data][15]_i_3_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .I2(\reg_data[data][15]_i_4_n_0 ),
        .I3(\reg_data[data][15]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_3__0_n_0 ),
        .I5(\skd_data[data][15]_i_3_n_0 ),
        .O(\reg_data[data][15]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][15]_i_2__0 
       (.I0(ext_ram_data_IBUF[15]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[15]));
  LUT5 #(
    .INIT(32'h5555303F)) 
    \reg_data[data][15]_i_3 
       (.I0(\skd_data[data][16]_i_6_n_0 ),
        .I1(\skd_data[data][15]_i_11_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][15]_i_12_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .O(\reg_data[data][15]_i_3_n_0 ));
  LUT4 #(
    .INIT(16'h02A2)) 
    \reg_data[data][15]_i_4 
       (.I0(\skd_data[data][31]_i_9_n_0 ),
        .I1(\skd_data[data][15]_i_14_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][15]_i_13_n_0 ),
        .O(\reg_data[data][15]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h1)) 
    \reg_data[data][15]_i_5 
       (.I0(\skd_data[data][31]_i_9_n_0 ),
        .I1(\skd_data[data][16]_i_5_n_0 ),
        .O(\reg_data[data][15]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][16]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [16]),
        .I1(\CPU/isu_alu_data[data] [16]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [16]));
  (* SOFT_HLUTNM = "soft_lutpair156" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][16]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [16]),
        .I1(\CPU/mul_isu_raw_data[data] [16]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [16]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][16]_i_1__1 
       (.I0(ext_ram_rdat[16]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [16]));
  (* SOFT_HLUTNM = "soft_lutpair131" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][16]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [16]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [16]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [16]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][16]_i_2 
       (.I0(ext_ram_data_IBUF[16]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[16]));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][17]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [17]),
        .I1(\reg_data[data][17]_i_2_n_0 ),
        .I2(\skd_data[data][17]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][17]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [17]));
  (* SOFT_HLUTNM = "soft_lutpair157" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][17]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [17]),
        .I1(\CPU/mul_isu_raw_data[data] [17]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [17]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][17]_i_1__1 
       (.I0(ext_ram_rdat[17]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [17]));
  (* SOFT_HLUTNM = "soft_lutpair131" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][17]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [17]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [17]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [17]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][17]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][17]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][17]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][18]_i_5_n_0 ),
        .O(\reg_data[data][17]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][17]_i_2__0 
       (.I0(ext_ram_data_IBUF[17]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[17]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    \reg_data[data][17]_i_3 
       (.I0(\skd_data[data][17]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][20]_i_11_n_0 ),
        .I3(\skd_data[data][30]_i_7_n_0 ),
        .I4(\skd_data[data][18]_i_11_n_0 ),
        .O(\reg_data[data][17]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][18]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [18]),
        .I1(\reg_data[data][18]_i_2_n_0 ),
        .I2(\skd_data[data][18]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][18]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [18]));
  (* SOFT_HLUTNM = "soft_lutpair157" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][18]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [18]),
        .I1(\CPU/mul_isu_raw_data[data] [18]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [18]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][18]_i_1__1 
       (.I0(ext_ram_rdat[18]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [18]));
  (* SOFT_HLUTNM = "soft_lutpair132" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][18]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [18]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [18]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [18]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][18]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][18]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][18]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][19]_i_5_n_0 ),
        .O(\reg_data[data][18]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][18]_i_2__0 
       (.I0(ext_ram_data_IBUF[18]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[18]));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \reg_data[data][18]_i_3 
       (.I0(\skd_data[data][20]_i_11_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][18]_i_11_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][19]_i_6_n_0 ),
        .O(\reg_data[data][18]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][19]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [19]),
        .I1(\reg_data[data][19]_i_2_n_0 ),
        .I2(\skd_data[data][19]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][19]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [19]));
  (* SOFT_HLUTNM = "soft_lutpair158" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][19]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [19]),
        .I1(\CPU/mul_isu_raw_data[data] [19]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [19]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][19]_i_1__1 
       (.I0(ext_ram_rdat[19]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [19]));
  (* SOFT_HLUTNM = "soft_lutpair132" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][19]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [19]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [19]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [19]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][19]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][19]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][19]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][20]_i_5_n_0 ),
        .O(\reg_data[data][19]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][19]_i_2__0 
       (.I0(ext_ram_data_IBUF[19]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[19]));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][19]_i_3 
       (.I0(\skd_data[data][19]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][20]_i_6_n_0 ),
        .O(\reg_data[data][19]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  (* SOFT_HLUTNM = "soft_lutpair102" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][1]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [1]),
        .I1(\CPU/isu_alu_data[data] [1]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [1]));
  (* SOFT_HLUTNM = "soft_lutpair149" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][1]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [1]),
        .I1(\CPU/mul_isu_raw_data[data] [1]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [1]));
  (* SOFT_HLUTNM = "soft_lutpair140" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][1]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [1]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [1]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [1]));
  (* SOFT_HLUTNM = "soft_lutpair171" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][1]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [1]),
        .I1(\CPU/urt_isu_raw_data[data] [1]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [1]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][1]_i_1__3 
       (.I0(ext_ram_data_IBUF[1]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[25]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][1]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [1]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][1]_i_2 
       (.I0(ext_ram_data_IBUF[1]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[17]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[9]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][1]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][20]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [20]),
        .I1(\reg_data[data][20]_i_2_n_0 ),
        .I2(\skd_data[data][20]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][20]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [20]));
  (* SOFT_HLUTNM = "soft_lutpair158" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][20]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [20]),
        .I1(\CPU/mul_isu_raw_data[data] [20]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [20]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][20]_i_1__1 
       (.I0(ext_ram_rdat[20]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [20]));
  (* SOFT_HLUTNM = "soft_lutpair133" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][20]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [20]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [20]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [20]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][20]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][20]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][20]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][21]_i_5_n_0 ),
        .O(\reg_data[data][20]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][20]_i_2__0 
       (.I0(ext_ram_data_IBUF[20]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[20]));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][20]_i_3 
       (.I0(\skd_data[data][20]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][21]_i_6_n_0 ),
        .O(\reg_data[data][20]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][21]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [21]),
        .I1(\reg_data[data][21]_i_2_n_0 ),
        .I2(\skd_data[data][21]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][21]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [21]));
  (* SOFT_HLUTNM = "soft_lutpair159" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][21]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [21]),
        .I1(\CPU/mul_isu_raw_data[data] [21]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [21]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][21]_i_1__1 
       (.I0(ext_ram_rdat[21]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [21]));
  (* SOFT_HLUTNM = "soft_lutpair133" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][21]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [21]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [21]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [21]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][21]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][21]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][21]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][22]_i_5_n_0 ),
        .O(\reg_data[data][21]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][21]_i_2__0 
       (.I0(ext_ram_data_IBUF[21]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[21]));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][21]_i_3 
       (.I0(\skd_data[data][21]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][22]_i_6_n_0 ),
        .O(\reg_data[data][21]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][22]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [22]),
        .I1(\reg_data[data][22]_i_2_n_0 ),
        .I2(\skd_data[data][22]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][22]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [22]));
  (* SOFT_HLUTNM = "soft_lutpair159" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][22]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [22]),
        .I1(\CPU/mul_isu_raw_data[data] [22]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [22]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][22]_i_1__1 
       (.I0(ext_ram_rdat[22]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [22]));
  (* SOFT_HLUTNM = "soft_lutpair134" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][22]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [22]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [22]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [22]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][22]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][22]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][22]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][23]_i_5_n_0 ),
        .O(\reg_data[data][22]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][22]_i_2__0 
       (.I0(ext_ram_data_IBUF[22]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[22]));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][22]_i_3 
       (.I0(\skd_data[data][22]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][23]_i_6_n_0 ),
        .O(\reg_data[data][22]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][23]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [23]),
        .I1(\reg_data[data][23]_i_2_n_0 ),
        .I2(\skd_data[data][23]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][23]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [23]));
  (* SOFT_HLUTNM = "soft_lutpair160" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][23]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [23]),
        .I1(\CPU/mul_isu_raw_data[data] [23]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [23]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][23]_i_1__1 
       (.I0(ext_ram_rdat[23]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [23]));
  (* SOFT_HLUTNM = "soft_lutpair134" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][23]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [23]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [23]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [23]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][23]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][23]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][23]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][24]_i_6_n_0 ),
        .O(\reg_data[data][23]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][23]_i_2__0 
       (.I0(ext_ram_data_IBUF[23]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[23]));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][23]_i_3 
       (.I0(\skd_data[data][23]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][24]_i_7_n_0 ),
        .O(\reg_data[data][23]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAACFFFCF00)) 
    \reg_data[data][24]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [24]),
        .I1(\reg_data[data][24]_i_2__0_n_0 ),
        .I2(\reg_data[data][24]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][24]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [24]));
  (* SOFT_HLUTNM = "soft_lutpair160" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][24]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [24]),
        .I1(\CPU/mul_isu_raw_data[data] [24]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [24]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][24]_i_1__1 
       (.I0(ext_ram_rdat[24]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [24]));
  (* SOFT_HLUTNM = "soft_lutpair135" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][24]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [24]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [24]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [24]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][24]_i_2 
       (.I0(ext_ram_data_IBUF[24]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[24]));
  LUT6 #(
    .INIT(64'h5555001055450010)) 
    \reg_data[data][24]_i_2__0 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [24]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\skd_data[data][24]_i_5_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\reg_data[data][24]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hEEE222E2FFFFFFFF)) 
    \reg_data[data][24]_i_3 
       (.I0(\reg_data[data][24]_i_4_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .I2(\skd_data[data][24]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][25]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\reg_data[data][24]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][24]_i_4 
       (.I0(\skd_data[data][24]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][25]_i_7_n_0 ),
        .O(\reg_data[data][24]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAACFFFCF00)) 
    \reg_data[data][25]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [25]),
        .I1(\reg_data[data][25]_i_2__0_n_0 ),
        .I2(\reg_data[data][25]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][25]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [25]));
  (* SOFT_HLUTNM = "soft_lutpair161" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][25]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [25]),
        .I1(\CPU/mul_isu_raw_data[data] [25]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [25]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][25]_i_1__1 
       (.I0(ext_ram_rdat[25]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [25]));
  (* SOFT_HLUTNM = "soft_lutpair135" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][25]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [25]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [25]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [25]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][25]_i_2 
       (.I0(ext_ram_data_IBUF[25]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[25]));
  LUT6 #(
    .INIT(64'h5555001055450010)) 
    \reg_data[data][25]_i_2__0 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [25]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\skd_data[data][25]_i_5_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\reg_data[data][25]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hEEE222E2FFFFFFFF)) 
    \reg_data[data][25]_i_3 
       (.I0(\reg_data[data][25]_i_4_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .I2(\skd_data[data][25]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][26]_i_5_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\reg_data[data][25]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][25]_i_4 
       (.I0(\skd_data[data][25]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][26]_i_6_n_0 ),
        .O(\reg_data[data][25]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAFCFFFC00)) 
    \reg_data[data][26]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [26]),
        .I1(\reg_data[data][26]_i_2_n_0 ),
        .I2(\reg_data[data][26]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][26]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [26]));
  (* SOFT_HLUTNM = "soft_lutpair161" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][26]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [26]),
        .I1(\CPU/mul_isu_raw_data[data] [26]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [26]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][26]_i_1__1 
       (.I0(ext_ram_rdat[26]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [26]));
  (* SOFT_HLUTNM = "soft_lutpair136" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][26]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [26]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [26]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [26]));
  LUT6 #(
    .INIT(64'h020202A2A2A202A2)) 
    \reg_data[data][26]_i_2 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\reg_data[data][26]_i_4_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][26]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][27]_i_6_n_0 ),
        .O(\reg_data[data][26]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][26]_i_2__0 
       (.I0(ext_ram_data_IBUF[26]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[26]));
  LUT6 #(
    .INIT(64'h5555550400515504)) 
    \reg_data[data][26]_i_3 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [26]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\skd_data[data][26]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\reg_data[data][26]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][26]_i_4 
       (.I0(\skd_data[data][26]_i_6_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][27]_i_7_n_0 ),
        .O(\reg_data[data][26]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAACFFFCF00)) 
    \reg_data[data][27]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [27]),
        .I1(\reg_data[data][27]_i_2__0_n_0 ),
        .I2(\reg_data[data][27]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][27]_i_4_n_0 ),
        .I5(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [27]));
  (* SOFT_HLUTNM = "soft_lutpair162" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][27]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [27]),
        .I1(\CPU/mul_isu_raw_data[data] [27]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [27]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][27]_i_1__1 
       (.I0(ext_ram_rdat[27]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [27]));
  (* SOFT_HLUTNM = "soft_lutpair136" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][27]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [27]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [27]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [27]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][27]_i_2 
       (.I0(ext_ram_data_IBUF[27]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[27]));
  LUT6 #(
    .INIT(64'h5555550400515504)) 
    \reg_data[data][27]_i_2__0 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [27]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\skd_data[data][27]_i_5_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\reg_data[data][27]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hEEE222E2FFFFFFFF)) 
    \reg_data[data][27]_i_3 
       (.I0(\reg_data[data][27]_i_4_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .I2(\skd_data[data][27]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][28]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\reg_data[data][27]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[data][27]_i_4 
       (.I0(\skd_data[data][27]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][28]_i_5_n_0 ),
        .O(\reg_data[data][27]_i_4_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair162" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][28]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [28]),
        .I1(\CPU/mul_isu_raw_data[data] [28]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [28]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][28]_i_1__1 
       (.I0(ext_ram_rdat[28]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [28]));
  (* SOFT_HLUTNM = "soft_lutpair137" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][28]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [28]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [28]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [28]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hFFAAFFAA54541010)) 
    \reg_data[data][28]_i_1_comp 
       (.I0(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][28]_i_3_n_0 ),
        .I3(\skd_data[data][28]_i_4_n_0 ),
        .I4(\skd_data[data][28]_i_2_n_0 ),
        .I5(\CPU/isu_alu_data[data][28]_repN ),
        .O(\CPU/u_skd_isu_alu/p_0_in [28]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][28]_i_2 
       (.I0(ext_ram_data_IBUF[28]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[28]));
  (* SOFT_HLUTNM = "soft_lutpair163" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][29]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [29]),
        .I1(\CPU/mul_isu_raw_data[data] [29]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [29]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][29]_i_1__1 
       (.I0(ext_ram_rdat[29]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [29]));
  (* SOFT_HLUTNM = "soft_lutpair137" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][29]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [29]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [29]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [29]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hFFAAFFAA54541010)) 
    \reg_data[data][29]_i_1_comp 
       (.I0(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][29]_i_3_n_0 ),
        .I3(\skd_data[data][29]_i_4_n_0 ),
        .I4(\skd_data[data][29]_i_2_n_0 ),
        .I5(\CPU/isu_alu_data[data][29]_repN ),
        .O(\CPU/u_skd_isu_alu/p_0_in [29]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][29]_i_2 
       (.I0(ext_ram_data_IBUF[29]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[29]));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][2]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [2]),
        .I1(\CPU/isu_alu_data[data] [2]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [2]));
  (* SOFT_HLUTNM = "soft_lutpair149" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][2]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [2]),
        .I1(\CPU/mul_isu_raw_data[data] [2]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [2]));
  (* SOFT_HLUTNM = "soft_lutpair140" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][2]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [2]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [2]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [2]));
  (* SOFT_HLUTNM = "soft_lutpair171" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][2]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [2]),
        .I1(\CPU/urt_isu_raw_data[data] [2]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [2]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][2]_i_1__3 
       (.I0(ext_ram_data_IBUF[2]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[26]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][2]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [2]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][2]_i_2 
       (.I0(ext_ram_data_IBUF[2]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[18]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[10]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][2]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][30]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [30]),
        .I1(\CPU/isu_alu_data[data] [30]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [30]));
  (* SOFT_HLUTNM = "soft_lutpair163" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][30]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [30]),
        .I1(\CPU/mul_isu_raw_data[data] [30]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [30]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][30]_i_1__1 
       (.I0(ext_ram_rdat[30]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [30]));
  (* SOFT_HLUTNM = "soft_lutpair138" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][30]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [30]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [30]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [30]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][30]_i_2 
       (.I0(ext_ram_data_IBUF[30]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[30]));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][31]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [31]),
        .I1(\CPU/isu_alu_data[data] [31]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [31]));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][31]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [31]),
        .I1(\CPU/mul_isu_raw_data[data] [31]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [31]));
  (* SOFT_HLUTNM = "soft_lutpair138" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][31]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [31]),
        .I1(\CPU/bse_isu_mem_data[rdata] ),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [31]));
  LUT5 #(
    .INIT(32'hE0FFE000)) 
    \reg_data[data][31]_i_1__2 
       (.I0(ext_ram_strb[2]),
        .I1(\CPU/u_ext_ram/req_src ),
        .I2(ext_ram_rdat[31]),
        .I3(ext_ram_strb[3]),
        .I4(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/u_skd_ext_isu/p_0_in ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][31]_i_2 
       (.I0(ext_ram_data_IBUF[31]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[31]));
  LUT6 #(
    .INIT(64'hB8BB0000B8880000)) 
    \reg_data[data][31]_i_3 
       (.I0(ext_ram_rdat[23]),
        .I1(ext_ram_strb[2]),
        .I2(ext_ram_rdat[15]),
        .I3(ext_ram_strb[1]),
        .I4(\CPU/u_ext_ram/req_src ),
        .I5(ext_ram_rdat[7]),
        .O(\reg_data[data][31]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][3]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [3]),
        .I1(\CPU/isu_alu_data[data] [3]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [3]));
  (* SOFT_HLUTNM = "soft_lutpair150" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][3]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [3]),
        .I1(\CPU/mul_isu_raw_data[data] [3]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [3]));
  (* SOFT_HLUTNM = "soft_lutpair141" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][3]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [3]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [3]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [3]));
  (* SOFT_HLUTNM = "soft_lutpair172" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][3]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [3]),
        .I1(\CPU/urt_isu_raw_data[data] [3]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [3]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][3]_i_1__3 
       (.I0(ext_ram_data_IBUF[3]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[27]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][3]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [3]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][3]_i_2 
       (.I0(ext_ram_data_IBUF[3]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[19]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[11]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][3]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair150" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][4]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [4]),
        .I1(\CPU/mul_isu_raw_data[data] [4]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [4]));
  (* SOFT_HLUTNM = "soft_lutpair141" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][4]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [4]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [4]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [4]));
  (* SOFT_HLUTNM = "soft_lutpair172" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][4]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [4]),
        .I1(\CPU/urt_isu_raw_data[data] [4]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [4]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][4]_i_1__3 
       (.I0(ext_ram_data_IBUF[4]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[28]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][4]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [4]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hFFAAFFAA54541010)) 
    \reg_data[data][4]_i_1_comp 
       (.I0(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][4]_i_3_n_0 ),
        .I3(\skd_data[data][4]_i_4_n_0 ),
        .I4(\skd_data[data][4]_i_2_n_0 ),
        .I5(\CPU/isu_alu_data[data][4]_repN ),
        .O(\CPU/u_skd_isu_alu/p_0_in [4]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][4]_i_2 
       (.I0(ext_ram_data_IBUF[4]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[20]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[12]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][4]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][5]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [5]),
        .I1(\CPU/isu_alu_data[data] [5]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [5]));
  (* SOFT_HLUTNM = "soft_lutpair151" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][5]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [5]),
        .I1(\CPU/mul_isu_raw_data[data] [5]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [5]));
  (* SOFT_HLUTNM = "soft_lutpair142" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][5]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [5]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [5]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [5]));
  (* SOFT_HLUTNM = "soft_lutpair173" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][5]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [5]),
        .I1(\CPU/urt_isu_raw_data[data] [5]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [5]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][5]_i_1__3 
       (.I0(ext_ram_data_IBUF[5]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[29]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][5]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [5]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][5]_i_2 
       (.I0(ext_ram_data_IBUF[5]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[21]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[13]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][5]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][6]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [6]),
        .I1(\CPU/isu_alu_data[data] [6]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [6]));
  (* SOFT_HLUTNM = "soft_lutpair151" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][6]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [6]),
        .I1(\CPU/mul_isu_raw_data[data] [6]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [6]));
  (* SOFT_HLUTNM = "soft_lutpair142" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][6]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [6]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [6]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [6]));
  (* SOFT_HLUTNM = "soft_lutpair173" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][6]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [6]),
        .I1(\CPU/urt_isu_raw_data[data] [6]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [6]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \reg_data[data][6]_i_1__3 
       (.I0(ext_ram_data_IBUF[6]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_strb[2]),
        .I3(ext_ram_rdat[30]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][6]_i_2_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [6]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \reg_data[data][6]_i_2 
       (.I0(ext_ram_data_IBUF[6]),
        .I1(ext_ram_oe_n_OBUF),
        .I2(ext_ram_rdat[22]),
        .I3(ext_ram_strb[2]),
        .I4(ext_ram_rdat[14]),
        .I5(ext_ram_strb[1]),
        .O(\reg_data[data][6]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][7]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [7]),
        .I1(\CPU/isu_alu_data[data] [7]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [7]));
  (* SOFT_HLUTNM = "soft_lutpair152" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][7]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [7]),
        .I1(\CPU/mul_isu_raw_data[data] [7]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [7]));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \reg_data[data][7]_i_1__1 
       (.I0(ext_ram_rdat[7]),
        .I1(ext_ram_strb[2]),
        .I2(ext_ram_rdat[31]),
        .I3(ext_ram_strb[3]),
        .I4(\reg_data[data][7]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [7]));
  (* SOFT_HLUTNM = "soft_lutpair139" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][7]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [7]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [7]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [7]));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][7]_i_1__3 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[data] [7]),
        .I1(\CPU/urt_isu_raw_data[data] [31]),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_urt_isu/p_0_in [7]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][7]_i_2 
       (.I0(ext_ram_data_IBUF[7]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[7]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    \reg_data[data][7]_i_3 
       (.I0(ext_ram_rdat[23]),
        .I1(ext_ram_strb[2]),
        .I2(ext_ram_rdat[15]),
        .I3(ext_ram_strb[1]),
        .I4(ext_ram_rdat[7]),
        .O(\reg_data[data][7]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][8]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [8]),
        .I1(\CPU/isu_alu_data[data] [8]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [8]));
  (* SOFT_HLUTNM = "soft_lutpair152" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][8]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [8]),
        .I1(\CPU/mul_isu_raw_data[data] [8]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [8]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][8]_i_1__1 
       (.I0(ext_ram_rdat[8]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [8]));
  (* SOFT_HLUTNM = "soft_lutpair127" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][8]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [8]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [8]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [8]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][8]_i_2 
       (.I0(ext_ram_data_IBUF[8]),
        .I1(ext_ram_oe_n_OBUF),
        .O(ext_ram_rdat[8]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][9]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [9]),
        .I1(\CPU/isu_alu_data[data] [9]),
        .I2(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_isu_alu/p_0_in [9]));
  (* SOFT_HLUTNM = "soft_lutpair153" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][9]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[data] [9]),
        .I1(\CPU/mul_isu_raw_data[data] [9]),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_mul_isu/p_0_in [9]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \reg_data[data][9]_i_1__1 
       (.I0(ext_ram_rdat[9]),
        .I1(ext_ram_strb[2]),
        .I2(\CPU/u_ext_ram/req_src ),
        .I3(ext_ram_rdat[31]),
        .I4(ext_ram_strb[3]),
        .I5(\reg_data[data][31]_i_3_n_0 ),
        .O(\CPU/ext_ifu_rsp_data[rdata] [9]));
  (* SOFT_HLUTNM = "soft_lutpair127" *) 
  LUT3 #(
    .INIT(8'hAC)) 
    \reg_data[data][9]_i_1__2 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[data] [9]),
        .I1(\CPU/bse_ifu_rsp_data[rdata] [9]),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .O(\CPU/u_skd_bse_isu/p_0_in [9]));
  LUT2 #(
    .INIT(4'h2)) 
    \reg_data[data][9]_i_2 
       (.I0(ext_ram_data_IBUF[9]),
        .I1(ext_ram_oe_n_OBUF_repN),
        .O(ext_ram_rdat[9]));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][0]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [0]),
        .I1(\CPU/ifu_isu_core_data[inst] [0]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][0]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][10]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [10]),
        .I1(\CPU/ifu_isu_core_data[inst] [10]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][10]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][11]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [11]),
        .I1(\CPU/ifu_isu_core_data[inst] [11]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][11]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][12]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [12]),
        .I1(\CPU/ifu_isu_core_data[inst] [12]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][12]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][13]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [13]),
        .I1(\CPU/ifu_isu_core_data[inst] [13]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][13]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][14]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [14]),
        .I1(\CPU/ifu_isu_core_data[inst] [14]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][14]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][15]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [15]),
        .I1(\CPU/ifu_isu_core_data[inst] [15]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][15]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][16]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [16]),
        .I1(\CPU/ifu_isu_core_data[inst] [16]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][16]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][17]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [17]),
        .I1(\CPU/ifu_isu_core_data[inst] [17]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][17]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][18]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [18]),
        .I1(\CPU/ifu_isu_core_data[inst] [18]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][18]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][19]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [19]),
        .I1(\CPU/ifu_isu_core_data[inst] [19]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][19]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][1]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [1]),
        .I1(\CPU/ifu_isu_core_data[inst] [1]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][1]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][20]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [20]),
        .I1(\CPU/ifu_isu_core_data[inst] [20]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][20]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][21]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [21]),
        .I1(\CPU/ifu_isu_core_data[inst] [21]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][21]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][22]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [22]),
        .I1(\CPU/ifu_isu_core_data[inst] [22]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][22]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][23]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [23]),
        .I1(\CPU/ifu_isu_core_data[inst] [23]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][23]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][24]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [24]),
        .I1(\CPU/ifu_isu_core_data[inst] [24]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][24]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][25]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [25]),
        .I1(\CPU/ifu_isu_core_data[inst] [25]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][25]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][26]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [26]),
        .I1(\CPU/ifu_isu_core_data[inst] [26]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][26]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][27]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [27]),
        .I1(\CPU/ifu_isu_core_data[inst] [27]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][27]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][28]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [28]),
        .I1(\CPU/ifu_isu_core_data[inst] [28]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][28]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][2]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [2]),
        .I1(\CPU/ifu_isu_core_data[inst] [2]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][2]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][3]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [3]),
        .I1(\CPU/ifu_isu_core_data[inst] [3]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][3]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][4]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [4]),
        .I1(\CPU/ifu_isu_core_data[inst] [4]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][4]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][5]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [5]),
        .I1(\CPU/ifu_isu_core_data[inst] [5]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][5]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][6]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [6]),
        .I1(\CPU/ifu_isu_core_data[inst] [6]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][6]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][7]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [7]),
        .I1(\CPU/ifu_isu_core_data[inst] [7]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][7]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][8]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [8]),
        .I1(\CPU/ifu_isu_core_data[inst] [8]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][8]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hCCAC)) 
    \reg_data[inst][9]_i_1 
       (.I0(\CPU/u_skd_ifu_isu/skd_data_reg[inst] [9]),
        .I1(\CPU/ifu_isu_core_data[inst] [9]),
        .I2(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/redirect_valid_q ),
        .O(\reg_data[inst][9]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair126" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][0]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][0] ),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[extra] [0]),
        .O(\reg_data[rd][0]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair146" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][0]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][0] ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/mul_isu_raw_data[rd] [0]),
        .O(\reg_data[rd][0]_i_1__0_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair164" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][0]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][0] ),
        .I1(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/bse_isu_mem_data[extra] [0]),
        .O(\reg_data[rd][0]_i_1__1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair168" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][0]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][0] ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/urt_isu_raw_data[rd] [0]),
        .O(\reg_data[rd][0]_i_1__2_n_0 ));
  LUT5 #(
    .INIT(32'hB8B888B8)) 
    \reg_data[rd][1]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][1] ),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [1]),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\skd_data[rd][4]_i_3_n_0 ),
        .O(\reg_data[rd][1]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair146" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][1]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][1] ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/mul_isu_raw_data[rd] [1]),
        .O(\reg_data[rd][1]_i_1__0_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair164" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][1]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][1] ),
        .I1(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/bse_isu_mem_data[extra] [1]),
        .O(\reg_data[rd][1]_i_1__1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair168" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][1]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][1] ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/urt_isu_raw_data[rd] [1]),
        .O(\reg_data[rd][1]_i_1__2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair125" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][2]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][2] ),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[extra] [2]),
        .O(\reg_data[rd][2]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair147" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][2]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][2] ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/mul_isu_raw_data[rd] [2]),
        .O(\reg_data[rd][2]_i_1__0_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair165" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][2]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][2] ),
        .I1(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/bse_isu_mem_data[extra] [2]),
        .O(\reg_data[rd][2]_i_1__1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair169" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][2]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][2] ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/urt_isu_raw_data[rd] [2]),
        .O(\reg_data[rd][2]_i_1__2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair125" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][3]_i_1 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][3] ),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[extra] [3]),
        .O(\reg_data[rd][3]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair147" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][3]_i_1__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][3] ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/mul_isu_raw_data[rd] [3]),
        .O(\reg_data[rd][3]_i_1__0_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair165" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][3]_i_1__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][3] ),
        .I1(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/bse_isu_mem_data[extra] [3]),
        .O(\reg_data[rd][3]_i_1__1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair169" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][3]_i_1__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][3] ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/urt_isu_raw_data[rd] [3]),
        .O(\reg_data[rd][3]_i_1__2_n_0 ));
  LUT4 #(
    .INIT(16'h0057)) 
    \reg_data[rd][4]_i_1 
       (.I0(\CPU/alu_isu_valid ),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(rst),
        .O(\reg_data[rd][4]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00005557)) 
    \reg_data[rd][4]_i_1__0 
       (.I0(\CPU/mul_isu_valid ),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/alu_isu_valid ),
        .I4(rst),
        .O(\reg_data[rd][4]_i_1__0_n_0 ));
  LUT3 #(
    .INIT(8'h07)) 
    \reg_data[rd][4]_i_1__1 
       (.I0(\CPU/bse_isu_valid ),
        .I1(\CPU/ext_isu_valid ),
        .I2(rst),
        .O(\reg_data[rd][4]_i_1__1_n_0 ));
  LUT6 #(
    .INIT(64'h0000000055555557)) 
    \reg_data[rd][4]_i_1__2 
       (.I0(\CPU/urt_isu_valid ),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/alu_isu_valid ),
        .I5(rst),
        .O(\reg_data[rd][4]_i_1__2_n_0 ));
  LUT1 #(
    .INIT(2'h1)) 
    \reg_data[rd][4]_i_1__3 
       (.I0(rst),
        .O(\reg_data[rd][4]_i_1__3_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair126" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][4]_i_2 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[rd_n_0_][4] ),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[extra] [4]),
        .O(\reg_data[rd][4]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair148" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][4]_i_2__0 
       (.I0(\CPU/u_skd_mul_isu/skd_data_reg[rd_n_0_][4] ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/mul_isu_raw_data[rd] [4]),
        .O(\reg_data[rd][4]_i_2__0_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][4]_i_2__1 
       (.I0(\CPU/u_skd_bse_isu/skd_data_reg[rd_n_0_][4] ),
        .I1(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/bse_isu_mem_data[extra] [4]),
        .O(\reg_data[rd][4]_i_2__1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair170" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \reg_data[rd][4]_i_2__2 
       (.I0(\CPU/u_skd_urt_isu/skd_data_reg[rd_n_0_][4] ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/urt_isu_raw_data[rd] [4]),
        .O(\reg_data[rd][4]_i_2__2_n_0 ));
  LUT6 #(
    .INIT(64'hEAAAEAAAEAAA0000)) 
    reg_req_end_i_1
       (.I0(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I1(\reg_req_off[6]_i_1_n_0 ),
        .I2(reg_req_end_i_2_n_0),
        .I3(\CPU/ifu_bse_req_data[addr] [6]),
        .I4(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I5(rst),
        .O(reg_req_end_i_1_n_0));
  LUT4 #(
    .INIT(16'h8000)) 
    reg_req_end_i_2
       (.I0(\CPU/ifu_bse_req_data[addr] [5]),
        .I1(\CPU/ifu_bse_req_data[addr] [2]),
        .I2(\CPU/ifu_bse_req_data[addr] [3]),
        .I3(\CPU/ifu_bse_req_data[addr] [4]),
        .O(reg_req_end_i_2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair185" *) 
  LUT1 #(
    .INIT(2'h1)) 
    \reg_req_off[2]_i_1 
       (.I0(\CPU/ifu_bse_req_data[addr] [2]),
        .O(\CPU/u_ifu/p_0_in__1 [0]));
  (* SOFT_HLUTNM = "soft_lutpair185" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \reg_req_off[3]_i_1 
       (.I0(\CPU/ifu_bse_req_data[addr] [2]),
        .I1(\CPU/ifu_bse_req_data[addr] [3]),
        .O(\CPU/u_ifu/p_0_in__1 [1]));
  (* SOFT_HLUTNM = "soft_lutpair101" *) 
  LUT3 #(
    .INIT(8'h6A)) 
    \reg_req_off[4]_i_1 
       (.I0(\CPU/ifu_bse_req_data[addr] [4]),
        .I1(\CPU/ifu_bse_req_data[addr] [3]),
        .I2(\CPU/ifu_bse_req_data[addr] [2]),
        .O(\CPU/u_ifu/p_0_in__1 [2]));
  (* SOFT_HLUTNM = "soft_lutpair101" *) 
  LUT4 #(
    .INIT(16'h6AAA)) 
    \reg_req_off[5]_i_1 
       (.I0(\CPU/ifu_bse_req_data[addr] [5]),
        .I1(\CPU/ifu_bse_req_data[addr] [2]),
        .I2(\CPU/ifu_bse_req_data[addr] [3]),
        .I3(\CPU/ifu_bse_req_data[addr] [4]),
        .O(\CPU/u_ifu/p_0_in__1 [3]));
  LUT6 #(
    .INIT(64'h0A0A0A0A0A0A0A0B)) 
    \reg_req_off[6]_i_1 
       (.I0(\reg_req_off[6]_i_3_n_0 ),
        .I1(\CPU/isu_bse_req_valid ),
        .I2(rst),
        .I3(\CPU/u_bse_ram/tmp_valid ),
        .I4(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I5(\CPU/u_ifu/p_0_in4_in ),
        .O(\reg_req_off[6]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h6AAAAAAA)) 
    \reg_req_off[6]_i_2 
       (.I0(\CPU/ifu_bse_req_data[addr] [6]),
        .I1(\CPU/ifu_bse_req_data[addr] [4]),
        .I2(\CPU/ifu_bse_req_data[addr] [3]),
        .I3(\CPU/ifu_bse_req_data[addr] [2]),
        .I4(\CPU/ifu_bse_req_data[addr] [5]),
        .O(\CPU/u_ifu/p_0_in__1 [4]));
  LUT5 #(
    .INIT(32'h00010000)) 
    \reg_req_off[6]_i_3 
       (.I0(\CPU/isu_ext_req_valid ),
        .I1(rst),
        .I2(\CPU/u_ext_ram/tmp_valid ),
        .I3(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I4(\CPU/u_ifu/p_0_in4_in ),
        .O(\reg_req_off[6]_i_3_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair184" *) 
  LUT1 #(
    .INIT(2'h1)) 
    \reg_rsp_off[2]_i_1 
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .O(\CPU/u_ifu/p_0_in__0 [0]));
  (* SOFT_HLUTNM = "soft_lutpair184" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \reg_rsp_off[3]_i_1 
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .I1(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .O(\CPU/u_ifu/p_0_in__0 [1]));
  (* SOFT_HLUTNM = "soft_lutpair100" *) 
  LUT3 #(
    .INIT(8'h6A)) 
    \reg_rsp_off[4]_i_1 
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [4]),
        .I1(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .I2(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .O(\CPU/u_ifu/p_0_in__0 [2]));
  (* SOFT_HLUTNM = "soft_lutpair100" *) 
  LUT4 #(
    .INIT(16'h6AAA)) 
    \reg_rsp_off[5]_i_1 
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [5]),
        .I1(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .I2(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .I3(\CPU/u_ifu/reg_rsp_off_reg [4]),
        .O(\CPU/u_ifu/p_0_in__0 [3]));
  LUT6 #(
    .INIT(64'h0000000004F40404)) 
    \reg_rsp_off[6]_i_1 
       (.I0(\CPU/u_bse_ram/req_src ),
        .I1(\reg_rsp_off[6]_i_3_n_0 ),
        .I2(\CPU/u_ifu/p_0_in4_in ),
        .I3(\CPU/u_ext_ram/req_src ),
        .I4(\reg_rsp_off[6]_i_4_n_0 ),
        .I5(rst),
        .O(\reg_rsp_off[6]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h6AAAAAAA)) 
    \reg_rsp_off[6]_i_2 
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [6]),
        .I1(\CPU/u_ifu/reg_rsp_off_reg [4]),
        .I2(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .I3(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .I4(\CPU/u_ifu/reg_rsp_off_reg [5]),
        .O(\CPU/u_ifu/p_0_in__0 [4]));
  LUT4 #(
    .INIT(16'h0020)) 
    \reg_rsp_off[6]_i_3 
       (.I0(base_ram_valid),
        .I1(base_ram_oe_n_OBUF),
        .I2(\CPU/u_bse_ram/req_valid6 ),
        .I3(rst),
        .O(\reg_rsp_off[6]_i_3_n_0 ));
  LUT4 #(
    .INIT(16'h0020)) 
    \reg_rsp_off[6]_i_4 
       (.I0(ext_ram_valid),
        .I1(ext_ram_oe_n_OBUF),
        .I2(\CPU/u_ext_ram/req_valid6 ),
        .I3(rst),
        .O(\reg_rsp_off[6]_i_4_n_0 ));
  LUT5 #(
    .INIT(32'hEAAAAAAA)) 
    reg_s0_valid_i_1
       (.I0(\CPU/isu_mul_valid ),
        .I1(\CPU/u_mul/reg_s1_valid ),
        .I2(\CPU/u_mul/reg_s2_valid ),
        .I3(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I4(\CPU/u_mul/reg_s0_valid ),
        .O(reg_s0_valid_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair95" *) 
  LUT4 #(
    .INIT(16'hEAAA)) 
    reg_s1_valid_i_1
       (.I0(\CPU/u_mul/reg_s0_valid ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/u_mul/reg_s2_valid ),
        .I3(\CPU/u_mul/reg_s1_valid ),
        .O(reg_s1_valid_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair95" *) 
  LUT3 #(
    .INIT(8'hEA)) 
    reg_s2_valid_i_1
       (.I0(\CPU/u_mul/reg_s1_valid ),
        .I1(\CPU/u_mul/reg_s2_valid ),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .O(reg_s2_valid_i_1_n_0));
  LUT5 #(
    .INIT(32'h2EEEEEEE)) 
    reg_state_i_1
       (.I0(reg_state_i_2_n_0),
        .I1(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I2(reg_state_i_3_n_0),
        .I3(\CPU/u_ifu/reg_rsp_off_reg [6]),
        .I4(reg_state_i_4_n_0),
        .O(reg_state_i_1_n_0));
  LUT6 #(
    .INIT(64'hBBBEEEBEFFFFFFFF)) 
    reg_state_i_2
       (.I0(reg_state_i_5_n_0),
        .I1(\CPU/u_ifu/IFU_valid6 [1]),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [7]),
        .I3(\CPU/redirect_valid_q ),
        .I4(\CPU/redirect_data_q_reg[real_PC_n_0_][9] ),
        .I5(\IFU_valid[1]_i_2_n_0 ),
        .O(reg_state_i_2_n_0));
  LUT5 #(
    .INIT(32'h20202F20)) 
    reg_state_i_3
       (.I0(\reg_rsp_off[6]_i_4_n_0 ),
        .I1(\CPU/u_ext_ram/req_src ),
        .I2(\CPU/u_ifu/p_0_in4_in ),
        .I3(\reg_rsp_off[6]_i_3_n_0 ),
        .I4(\CPU/u_bse_ram/req_src ),
        .O(reg_state_i_3_n_0));
  LUT4 #(
    .INIT(16'h8000)) 
    reg_state_i_4
       (.I0(\CPU/u_ifu/reg_rsp_off_reg [5]),
        .I1(\CPU/u_ifu/reg_rsp_off_reg [3]),
        .I2(\CPU/u_ifu/reg_rsp_off_reg [2]),
        .I3(\CPU/u_ifu/reg_rsp_off_reg [4]),
        .O(reg_state_i_4_n_0));
  LUT5 #(
    .INIT(32'h666FFF6F)) 
    reg_state_i_5
       (.I0(\CPU/ifu_isu_core_data[PC] [8]),
        .I1(\CPU/u_ifu/IFU_valid6 [0]),
        .I2(\CPU/u_ifu/IFU_valid__0 [0]),
        .I3(\CPU/ifu_isu_core_data[PC] [7]),
        .I4(\CPU/u_ifu/IFU_valid__0 [1]),
        .O(reg_state_i_5_n_0));
  LUT5 #(
    .INIT(32'hCCEFCCEE)) 
    reg_valid_i_1
       (.I0(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I1(\CPU/ifu_isu_core_valid ),
        .I2(\CPU/isu_ifu_ready ),
        .I3(\CPU/redirect_valid_q ),
        .I4(\CPU/u_skd_ifu_isu/reg_valid ),
        .O(reg_valid_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair15" *) 
  LUT5 #(
    .INIT(32'hFFFBBBBB)) 
    reg_valid_i_1__0
       (.I0(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I1(reg_valid_i_2__3_n_0),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/bse_isu_valid ),
        .I4(\CPU/alu_isu_valid ),
        .O(reg_valid_i_1__0_n_0));
  (* SOFT_HLUTNM = "soft_lutpair46" *) 
  LUT5 #(
    .INIT(32'hFEFFEEEE)) 
    reg_valid_i_1__1
       (.I0(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I1(\CPU/u_mul/reg_s2_valid ),
        .I2(\CPU/alu_isu_valid ),
        .I3(reg_valid_i_2__2_n_0),
        .I4(\CPU/mul_isu_valid ),
        .O(reg_valid_i_1__1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair91" *) 
  LUT4 #(
    .INIT(16'hFEEE)) 
    reg_valid_i_1__2
       (.I0(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I1(\CPU/bse_isu_mem_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/bse_isu_valid ),
        .O(reg_valid_i_1__2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair94" *) 
  LUT4 #(
    .INIT(16'hEFE0)) 
    reg_valid_i_1__3
       (.I0(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I1(\CPU/u_urt/rsp_valid_q_reg_n_0 ),
        .I2(\CPU/u_skd_urt_isu/reg_valid0 ),
        .I3(\CPU/urt_isu_valid ),
        .O(reg_valid_i_1__3_n_0));
  LUT5 #(
    .INIT(32'h04000000)) 
    reg_valid_i_1__4
       (.I0(rst),
        .I1(\CPU/u_ext_ram/req_valid6 ),
        .I2(ext_ram_oe_n_OBUF),
        .I3(ext_ram_valid),
        .I4(\CPU/u_ext_ram/req_src ),
        .O(reg_valid_i_1__4_n_0));
  LUT5 #(
    .INIT(32'h04000000)) 
    reg_valid_i_2
       (.I0(rst),
        .I1(\CPU/u_bse_ram/req_valid6 ),
        .I2(base_ram_oe_n_OBUF),
        .I3(base_ram_valid),
        .I4(\CPU/u_bse_ram/req_src ),
        .O(\CPU/bse_isu_mem_valid ));
  LUT6 #(
    .INIT(64'h00000001FFFFFFFF)) 
    reg_valid_i_2__0
       (.I0(\CPU/alu_isu_valid ),
        .I1(\CPU/mul_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/bse_isu_valid ),
        .I4(rst),
        .I5(\CPU/urt_isu_valid ),
        .O(\CPU/u_skd_urt_isu/reg_valid0 ));
  LUT3 #(
    .INIT(8'h01)) 
    reg_valid_i_2__1
       (.I0(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I1(rst),
        .I2(reg_state_i_2_n_0),
        .O(\CPU/ifu_isu_core_valid ));
  LUT2 #(
    .INIT(4'h1)) 
    reg_valid_i_2__2
       (.I0(\CPU/bse_isu_valid ),
        .I1(\CPU/ext_isu_valid ),
        .O(reg_valid_i_2__2_n_0));
  LUT4 #(
    .INIT(16'hFEFF)) 
    reg_valid_i_2__3
       (.I0(reg_valid_i_3_n_0),
        .I1(reg_valid_i_4_n_0),
        .I2(\reg_GPR_valid[28]_i_4_n_0 ),
        .I3(reg_valid_i_5_n_0),
        .O(reg_valid_i_2__3_n_0));
  LUT5 #(
    .INIT(32'h11111000)) 
    reg_valid_i_3
       (.I0(\CPU/ifu_isu_data[inst] [27]),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\CPU/ifu_isu_data[inst] [20]),
        .I3(\skd_data[rd][1]_i_5_n_0_repN ),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .O(reg_valid_i_3_n_0));
  LUT5 #(
    .INIT(32'h000E000A)) 
    reg_valid_i_4
       (.I0(\CPU/ifu_isu_data[inst] [26]),
        .I1(\CPU/ifu_isu_data[inst] [21]),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\skd_data[rd][1]_i_5_n_0 ),
        .O(reg_valid_i_4_n_0));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h0000000022F20000)) 
    reg_valid_i_5
       (.I0(\skd_data[PC][22]_i_13_n_0 ),
        .I1(\skd_data[PC][22]_i_12_n_0 ),
        .I2(req_src_i_6_n_0),
        .I3(req_src_i_7_n_0),
        .I4(reg_valid_i_6_n_0),
        .I5(rst),
        .O(reg_valid_i_5_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT5 #(
    .INIT(32'h30030001)) 
    reg_valid_i_5_comp
       (.I0(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I1(rst),
        .I2(reg_valid_i_3_n_0),
        .I3(reg_valid_i_4_n_0),
        .I4(\reg_GPR_valid[28]_i_4_n_0 ),
        .O(reg_valid_i_5_n_0_repN));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT4 #(
    .INIT(16'h0400)) 
    reg_valid_i_5_comp_1
       (.I0(rst),
        .I1(\CPU/u_mul/s0_ready ),
        .I2(\skd_data[PC][22]_i_10_n_0 ),
        .I3(reg_valid_i_6_n_0),
        .O(reg_valid_i_5_n_0_repN_1));
  LUT2 #(
    .INIT(4'h2)) 
    reg_valid_i_6
       (.I0(\CPU/u_skd_ifu_isu/reg_valid ),
        .I1(\CPU/redirect_valid_q ),
        .O(reg_valid_i_6_n_0));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[10]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [10]),
        .I1(\CPU/ifu_bse_req_data[addr] [10]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [10]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[10]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [10]),
        .I1(\CPU/ifu_bse_req_data[addr] [10]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [10]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAA9A)) 
    \req_addr[10]_i_3 
       (.I0(\CPU/isu_mul_data[src1] [10]),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [20]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[10]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA9AAAA)) 
    \req_addr[10]_i_4 
       (.I0(\CPU/isu_mul_data[src1] [9]),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [19]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[10]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAA9AAAA)) 
    \req_addr[10]_i_5 
       (.I0(\CPU/isu_mul_data[src1] [8]),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [18]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[10]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[11]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [11]),
        .I1(\CPU/ifu_bse_req_data[addr] [11]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [11]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[11]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [11]),
        .I1(\CPU/ifu_bse_req_data[addr] [11]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [11]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[12]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [12]),
        .I1(\CPU/ifu_bse_req_data[addr] [12]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [12]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[12]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [12]),
        .I1(\CPU/ifu_bse_req_data[addr] [12]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [12]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[13]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [13]),
        .I1(\CPU/ifu_bse_req_data[addr] [13]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [13]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[13]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [13]),
        .I1(\CPU/ifu_bse_req_data[addr] [13]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [13]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[14]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [14]),
        .I1(\CPU/ifu_bse_req_data[addr] [14]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [14]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[14]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [14]),
        .I1(\CPU/ifu_bse_req_data[addr] [14]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [14]));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFFEF)) 
    \req_addr[14]_i_3 
       (.I0(\CPU/u_isu/waddr_l_carry ),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [21]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[14]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000000100)) 
    \req_addr[14]_i_4 
       (.I0(\skd_data[rd][1]_i_5_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [21]),
        .I4(\skd_data[data][10]_i_12_n_0 ),
        .I5(\CPU/u_isu/waddr_l_carry ),
        .O(\req_addr[14]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h2200220022002202)) 
    \req_addr[14]_i_4_comp 
       (.I0(\CPU/ifu_isu_data[inst] [21]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/u_isu/Rsrc1_h1 [13]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [15]),
        .I5(\CPU/u_isu/Rsrc1_h1 [14]),
        .O(\req_addr[14]_i_4_n_0_repN ));
  LUT3 #(
    .INIT(8'hED)) 
    \req_addr[14]_i_5 
       (.I0(\CPU/u_isu/Rsrc1_h1 [13]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [14]),
        .O(\req_addr[14]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'h9A)) 
    \req_addr[14]_i_6 
       (.I0(\req_addr[14]_i_4_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [13]),
        .O(\req_addr[14]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'h9A)) 
    \req_addr[14]_i_7 
       (.I0(\req_addr[14]_i_4_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [12]),
        .O(\req_addr[14]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h4BB4)) 
    \req_addr[14]_i_8 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [11]),
        .I2(\skd_data[data][11]_i_15_n_0 ),
        .I3(\CPU/u_isu/waddr_l_carry ),
        .O(\req_addr[14]_i_8_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[15]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [15]),
        .I1(\CPU/ifu_bse_req_data[addr] [15]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [15]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[15]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [15]),
        .I1(\CPU/ifu_bse_req_data[addr] [15]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [15]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[16]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [16]),
        .I1(\CPU/ifu_bse_req_data[addr] [16]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [16]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[16]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [16]),
        .I1(\CPU/ifu_bse_req_data[addr] [16]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [16]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[17]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [17]),
        .I1(\CPU/ifu_bse_req_data[addr] [17]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [17]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[17]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [17]),
        .I1(\CPU/ifu_bse_req_data[addr] [17]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [17]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[18]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [18]),
        .I1(\CPU/ifu_bse_req_data[addr] [18]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [18]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[18]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [18]),
        .I1(\CPU/ifu_bse_req_data[addr] [18]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [18]));
  LUT6 #(
    .INIT(64'h00000001FFFFFFFF)) 
    \req_addr[18]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [9]),
        .I1(\CPU/ifu_isu_data[inst] [5]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [7]),
        .I4(\CPU/ifu_isu_data[inst] [8]),
        .I5(\CPU/u_isu/Rsrc1_h1 [17]),
        .O(\req_addr[18]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hF9)) 
    \req_addr[18]_i_4 
       (.I0(\CPU/u_isu/Rsrc1_h1 [17]),
        .I1(\CPU/u_isu/Rsrc1_h1 [18]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .O(\req_addr[18]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hED)) 
    \req_addr[18]_i_5 
       (.I0(\CPU/u_isu/Rsrc1_h1 [16]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [17]),
        .O(\req_addr[18]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hF9)) 
    \req_addr[18]_i_6 
       (.I0(\CPU/u_isu/Rsrc1_h1 [15]),
        .I1(\CPU/u_isu/Rsrc1_h1 [16]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .O(\req_addr[18]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hED)) 
    \req_addr[18]_i_7 
       (.I0(\CPU/u_isu/Rsrc1_h1 [14]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [15]),
        .O(\req_addr[18]_i_7_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[19]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [19]),
        .I1(\CPU/ifu_bse_req_data[addr] [19]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [19]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[19]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [19]),
        .I1(\CPU/ifu_bse_req_data[addr] [19]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [19]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[20]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [20]),
        .I1(\CPU/ifu_bse_req_data[addr] [20]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [20]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[20]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [20]),
        .I1(\CPU/ifu_bse_req_data[addr] [20]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [20]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[21]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [21]),
        .I1(\CPU/ifu_bse_req_data[addr] [21]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [21]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[21]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [21]),
        .I1(\CPU/ifu_bse_req_data[addr] [21]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [21]));
  LUT6 #(
    .INIT(64'h00000001FFFFFFFF)) 
    \req_addr[21]_i_3 
       (.I0(\CPU/ifu_isu_data[inst] [9]),
        .I1(\CPU/ifu_isu_data[inst] [5]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [7]),
        .I4(\CPU/ifu_isu_data[inst] [8]),
        .I5(\CPU/u_isu/Rsrc1_h1 [19]),
        .O(\req_addr[21]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'hED)) 
    \req_addr[21]_i_4 
       (.I0(\CPU/u_isu/Rsrc1_h1 [20]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [21]),
        .O(\req_addr[21]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hF9)) 
    \req_addr[21]_i_5 
       (.I0(\CPU/u_isu/Rsrc1_h1 [19]),
        .I1(\CPU/u_isu/Rsrc1_h1 [20]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .O(\req_addr[21]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hED)) 
    \req_addr[21]_i_6 
       (.I0(\CPU/u_isu/Rsrc1_h1 [18]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [19]),
        .O(\req_addr[21]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[2]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [2]),
        .I1(\CPU/ifu_bse_req_data[addr] [2]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [2]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[2]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [2]),
        .I1(\CPU/ifu_bse_req_data[addr] [2]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [2]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[3]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [3]),
        .I1(\CPU/ifu_bse_req_data[addr] [3]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [3]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[3]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [3]),
        .I1(\CPU/ifu_bse_req_data[addr] [3]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [3]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAA656A)) 
    \req_addr[3]_i_3 
       (.I0(\CPU/isu_mul_data[src1] [3]),
        .I1(\CPU/ifu_isu_data[inst] [13]),
        .I2(\skd_data[rd][4]_i_5_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [3]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\req_addr[3]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAA55566656)) 
    \req_addr[3]_i_4 
       (.I0(\CPU/isu_mul_data[src1] [2]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [2]),
        .I3(\skd_data[rd][4]_i_5_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [12]),
        .I5(\CPU/ifu_isu_data[inst] [28]),
        .O(\req_addr[3]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hA9AAA9A9A9AAAAAA)) 
    \req_addr[3]_i_5 
       (.I0(\CPU/isu_mul_data[src1] [1]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\skd_data[data][30]_i_17_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\skd_data[rd][4]_i_5_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [1]),
        .O(\req_addr[3]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h666A6A6AAA6A6A6A)) 
    \req_addr[3]_i_6 
       (.I0(\CPU/isu_mul_data[src1] [0]),
        .I1(req_src_i_11_n_0),
        .I2(\CPU/ifu_isu_data[inst] [10]),
        .I3(\CPU/ifu_isu_data[inst] [24]),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .I5(\CPU/ifu_isu_data[inst] [0]),
        .O(\req_addr[3]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[4]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [4]),
        .I1(\CPU/ifu_bse_req_data[addr] [4]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [4]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[4]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [4]),
        .I1(\CPU/ifu_bse_req_data[addr] [4]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [4]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[5]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [5]),
        .I1(\CPU/ifu_bse_req_data[addr] [5]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [5]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[5]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [5]),
        .I1(\CPU/ifu_bse_req_data[addr] [5]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [5]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[6]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [6]),
        .I1(\CPU/ifu_bse_req_data[addr] [6]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [6]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[6]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [6]),
        .I1(\CPU/ifu_bse_req_data[addr] [6]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [6]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[7]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [7]),
        .I1(\CPU/ifu_bse_req_data[addr] [7]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [7]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[7]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [7]),
        .I1(\CPU/ifu_bse_req_data[addr] [7]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [7]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAA9A)) 
    \req_addr[7]_i_3 
       (.I0(\CPU/isu_mul_data[src1] [7]),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [17]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[7]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAA9A)) 
    \req_addr[7]_i_4 
       (.I0(\CPU/isu_mul_data[src1] [6]),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [16]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[7]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAA9A)) 
    \req_addr[7]_i_5 
       (.I0(\CPU/isu_mul_data[src1] [5]),
        .I1(\skd_data[data][10]_i_12_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [15]),
        .I3(\CPU/ifu_isu_data[inst] [27]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\req_addr[7]_i_5_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAA656A)) 
    \req_addr[7]_i_6 
       (.I0(\CPU/isu_mul_data[src1] [4]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\skd_data[rd][4]_i_5_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [4]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\req_addr[7]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[8]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [8]),
        .I1(\CPU/ifu_bse_req_data[addr] [8]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [8]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[8]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [8]),
        .I1(\CPU/ifu_bse_req_data[addr] [8]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [8]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[9]_i_1 
       (.I0(\CPU/isu_bse_req_data[addr] [9]),
        .I1(\CPU/ifu_bse_req_data[addr] [9]),
        .I2(\CPU/isu_bse_req_valid ),
        .O(\CPU/u_bse_ram/REQ_RAM_data[addr] [9]));
  LUT3 #(
    .INIT(8'hAC)) 
    \req_addr[9]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[addr] [9]),
        .I1(\CPU/ifu_bse_req_data[addr] [9]),
        .I2(\CPU/isu_ext_req_valid ),
        .O(\CPU/u_ext_ram/REQ_RAM_data[addr] [9]));
  CARRY4 \req_addr_reg[10]_i_2 
       (.CI(\req_addr_reg[7]_i_2_n_0 ),
        .CO({\CPU/u_isu/waddr_l_carry ,\NLW_req_addr_reg[10]_i_2_CO_UNCONNECTED [2],\req_addr_reg[10]_i_2_n_2 ,\req_addr_reg[10]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\CPU/isu_mul_data[src1] [10:8]}),
        .O(\CPU/isu_bse_req_data[addr] [10:8]),
        .S({\<const1> ,\req_addr[10]_i_3_n_0 ,\req_addr[10]_i_4_n_0 ,\req_addr[10]_i_5_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \req_addr_reg[14]_i_2 
       (.CI(\<const0> ),
        .CO({\req_addr_reg[14]_i_2_n_0 ,\req_addr_reg[14]_i_2_n_1 ,\req_addr_reg[14]_i_2_n_2 ,\req_addr_reg[14]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\CPU/isu_mul_data[src1] [13],\req_addr[14]_i_3_n_0 ,\req_addr[14]_i_4_n_0 ,\CPU/isu_mul_data[src1] [11]}),
        .O(\CPU/isu_bse_req_data[addr] [14:11]),
        .S({\req_addr[14]_i_5_n_0 ,\req_addr[14]_i_6_n_0 ,\req_addr[14]_i_7_n_0 ,\req_addr[14]_i_8_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \req_addr_reg[18]_i_2 
       (.CI(\req_addr_reg[14]_i_2_n_0 ),
        .CO({\req_addr_reg[18]_i_2_n_0 ,\req_addr_reg[18]_i_2_n_1 ,\req_addr_reg[18]_i_2_n_2 ,\req_addr_reg[18]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\CPU/isu_mul_data[src1] [17],\req_addr[18]_i_3_n_0 ,\CPU/isu_mul_data[src1] [15:14]}),
        .O(\CPU/isu_bse_req_data[addr] [18:15]),
        .S({\req_addr[18]_i_4_n_0 ,\req_addr[18]_i_5_n_0 ,\req_addr[18]_i_6_n_0 ,\req_addr[18]_i_7_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \req_addr_reg[21]_i_2 
       (.CI(\req_addr_reg[18]_i_2_n_0 ),
        .CO({\req_addr_reg[21]_i_2_n_2 ,\req_addr_reg[21]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\<const0> ,\CPU/isu_mul_data[src1] [19],\req_addr[21]_i_3_n_0 }),
        .O(\CPU/isu_bse_req_data[addr] [21:19]),
        .S({\<const0> ,\req_addr[21]_i_4_n_0 ,\req_addr[21]_i_5_n_0 ,\req_addr[21]_i_6_n_0 }));
  CARRY4 \req_addr_reg[3]_i_2 
       (.CI(\<const0> ),
        .CO({\req_addr_reg[3]_i_2_n_0 ,\req_addr_reg[3]_i_2_n_1 ,\req_addr_reg[3]_i_2_n_2 ,\req_addr_reg[3]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/isu_mul_data[src1] [3:0]),
        .O({\CPU/isu_bse_req_data[addr] [3:2],\req_addr_reg[3]_i_2_n_6 ,\req_addr_reg[3]_i_2_n_7 }),
        .S({\req_addr[3]_i_3_n_0 ,\req_addr[3]_i_4_n_0 ,\req_addr[3]_i_5_n_0 ,\req_addr[3]_i_6_n_0 }));
  CARRY4 \req_addr_reg[7]_i_2 
       (.CI(\req_addr_reg[3]_i_2_n_0 ),
        .CO({\req_addr_reg[7]_i_2_n_0 ,\req_addr_reg[7]_i_2_n_1 ,\req_addr_reg[7]_i_2_n_2 ,\req_addr_reg[7]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI(\CPU/isu_mul_data[src1] [7:4]),
        .O(\CPU/isu_bse_req_data[addr] [7:4]),
        .S({\req_addr[7]_i_3_n_0 ,\req_addr[7]_i_4_n_0 ,\req_addr[7]_i_5_n_0 ,\req_addr[7]_i_6_n_0 }));
  (* SOFT_HLUTNM = "soft_lutpair72" *) 
  LUT4 #(
    .INIT(16'h00AD)) 
    \req_cntr[0]_i_1 
       (.I0(\CPU/u_bse_ram/req_cntr_reg_n_0_[0] ),
        .I1(\CPU/u_bse_ram/req_valid6 ),
        .I2(rst),
        .I3(req_src_i_1_n_0),
        .O(\req_cntr[0]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair73" *) 
  LUT4 #(
    .INIT(16'h00AD)) 
    \req_cntr[0]_i_1__0 
       (.I0(\CPU/u_ext_ram/req_cntr_reg_n_0_[0] ),
        .I1(\CPU/u_ext_ram/req_valid6 ),
        .I2(rst),
        .I3(req_src_i_1__0_n_0),
        .O(\req_cntr[0]_i_1__0_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair72" *) 
  LUT4 #(
    .INIT(16'h00F4)) 
    \req_cntr[1]_i_1 
       (.I0(rst),
        .I1(\CPU/u_bse_ram/req_cntr_reg_n_0_[0] ),
        .I2(\CPU/u_bse_ram/req_valid6 ),
        .I3(req_src_i_1_n_0),
        .O(\req_cntr[1]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair73" *) 
  LUT4 #(
    .INIT(16'h00F4)) 
    \req_cntr[1]_i_1__0 
       (.I0(rst),
        .I1(\CPU/u_ext_ram/req_cntr_reg_n_0_[0] ),
        .I2(\CPU/u_ext_ram/req_valid6 ),
        .I3(req_src_i_1__0_n_0),
        .O(\req_cntr[1]_i_1__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT6 #(
    .INIT(64'h0000000055550004)) 
    req_src_i_1
       (.I0(\CPU/u_bse_ram/tmp_valid ),
        .I1(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I2(\CPU/u_ifu/p_0_in4_in ),
        .I3(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .I5(rst),
        .O(req_src_i_1_n_0));
  LUT5 #(
    .INIT(32'h44444744)) 
    req_src_i_10
       (.I0(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I1(\CPU/u_bse_ram/req_src ),
        .I2(rst),
        .I3(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I4(\CPU/u_ifu/p_0_in4_in ),
        .O(\CPU/u_bse_ram/RSP_RAM_ready ));
  LUT2 #(
    .INIT(4'h1)) 
    req_src_i_11
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .O(req_src_i_11_n_0));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h505F505F30303F3F)) 
    req_src_i_12
       (.I0(req_src_i_21_n_0),
        .I1(req_src_i_22_n_0),
        .I2(req_src_i_23_n_0),
        .I3(req_src_i_24_n_0),
        .I4(req_src_i_25_n_0),
        .I5(req_src_i_26_n_0),
        .O(req_src_i_12_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    req_src_i_13
       (.I0(req_src_i_27_n_0),
        .I1(req_src_i_28_n_0),
        .I2(req_src_i_23_n_0),
        .I3(req_src_i_29_n_0),
        .I4(req_src_i_26_n_0),
        .I5(req_src_i_30_n_0),
        .O(req_src_i_13_n_0));
  (* ORIG_CELL_NAME = "req_src_i_13" *) 
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    req_src_i_13_replica
       (.I0(req_src_i_27_n_0),
        .I1(req_src_i_28_n_0),
        .I2(req_src_i_23_n_0),
        .I3(req_src_i_29_n_0),
        .I4(req_src_i_26_n_0),
        .I5(req_src_i_30_n_0),
        .O(req_src_i_13_n_0_repN));
  LUT6 #(
    .INIT(64'hFFF0FF00F2F0F2F0)) 
    req_src_i_14
       (.I0(\redirect_data_q[real_PC][19]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [26]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(req_src_i_15_n_0),
        .I4(req_src_i_31_n_0),
        .I5(\skd_data[rd][4]_i_3_n_0 ),
        .O(req_src_i_14_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT PIN_SWAP" *) 
  LUT4 #(
    .INIT(16'h407C)) 
    req_src_i_15
       (.I0(req_src_i_32_n_0),
        .I1(req_src_i_33_n_0),
        .I2(\CPU/ifu_isu_data[inst] [9]),
        .I3(req_src_i_34_n_0),
        .O(req_src_i_15_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT4 #(
    .INIT(16'hFF02)) 
    req_src_i_15_comp
       (.I0(\CPU/ifu_isu_data[inst] [27]),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\CPU/ifu_isu_data[inst] [26]),
        .I3(\skd_data[rd][4]_i_3_n_0 ),
        .O(req_src_i_15_n_0_repN));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    req_src_i_16
       (.I0(req_src_i_35_n_0),
        .I1(req_src_i_36_n_0),
        .I2(req_src_i_37_n_0),
        .I3(req_src_i_38_n_0),
        .I4(req_src_i_39_n_0),
        .I5(req_src_i_40_n_0),
        .O(req_src_i_16_n_0));
  LUT4 #(
    .INIT(16'h0001)) 
    req_src_i_17
       (.I0(\CPU/ifu_isu_data[inst] [12]),
        .I1(\CPU/ifu_isu_data[inst] [11]),
        .I2(\CPU/ifu_isu_data[inst] [10]),
        .I3(\CPU/ifu_isu_data[inst] [13]),
        .O(req_src_i_17_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    req_src_i_18
       (.I0(req_src_i_41_n_0),
        .I1(req_src_i_42_n_0),
        .I2(req_src_i_37_n_0),
        .I3(req_src_i_43_n_0),
        .I4(req_src_i_39_n_0),
        .I5(req_src_i_44_n_0),
        .O(req_src_i_18_n_0));
  LUT6 #(
    .INIT(64'h5555555555515555)) 
    req_src_i_19
       (.I0(\CPU/isu_mul_data[src1] [23]),
        .I1(\CPU/isu_mul_data[src1] [11]),
        .I2(req_src_i_45_n_0),
        .I3(req_src_i_46_n_0),
        .I4(\CPU/u_isu/waddr_l_carry ),
        .I5(\skd_data[data][11]_i_15_n_0 ),
        .O(req_src_i_19_n_0));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT6 #(
    .INIT(64'h0000000055550040)) 
    req_src_i_1__0
       (.I0(\CPU/u_ext_ram/tmp_valid ),
        .I1(\CPU/u_ifu/reg_state_reg_n_0 ),
        .I2(\CPU/u_ifu/p_0_in4_in ),
        .I3(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .I5(rst),
        .O(req_src_i_1__0_n_0));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT RESTRUCT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h0000000000004454)) 
    req_src_i_2
       (.I0(req_src_i_4_n_0),
        .I1(req_src_i_5__0_n_0),
        .I2(req_src_i_6_n_0),
        .I3(req_src_i_7_n_0),
        .I4(req_src_i_8_n_0),
        .I5(req_src_i_4__0_n_0),
        .O(\CPU/isu_ext_req_valid ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h0000000001000000)) 
    req_src_i_20_comp_1
       (.I0(\skd_data[data][10]_i_12_n_0 ),
        .I1(\skd_data[rd][1]_i_5_n_0 ),
        .I2(\CPU/u_isu/waddr_l_carry ),
        .I3(\req_addr[14]_i_4_n_0_repN ),
        .I4(req_src_i_47_n_0),
        .I5(req_src_i_59_n_0),
        .O(req_src_i_20_n_0));
  LUT6 #(
    .INIT(64'h0530F530053FF53F)) 
    req_src_i_21
       (.I0(\CPU/u_isu/reg_GPR_valid [5]),
        .I1(\CPU/u_isu/reg_GPR_valid [6]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [7]),
        .I5(\CPU/u_isu/reg_GPR_valid [8]),
        .O(req_src_i_21_n_0));
  LUT6 #(
    .INIT(64'h0530F530053FF53F)) 
    req_src_i_22
       (.I0(\CPU/u_isu/reg_GPR_valid [1]),
        .I1(\CPU/u_isu/reg_GPR_valid [2]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [3]),
        .I5(\CPU/u_isu/reg_GPR_valid [4]),
        .O(req_src_i_22_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h01010001FEFE00FE)) 
    req_src_i_23
       (.I0(\CPU/ifu_isu_data[inst] [1]),
        .I1(\CPU/ifu_isu_data[inst] [0]),
        .I2(\CPU/ifu_isu_data[inst] [2]),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\skd_data[rd][4]_i_3_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [3]),
        .O(req_src_i_23_n_0));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h0530F530053FF53F)) 
    req_src_i_24
       (.I0(\CPU/u_isu/reg_GPR_valid [13]),
        .I1(\CPU/u_isu/reg_GPR_valid [14]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [15]),
        .I5(\CPU/u_isu/reg_GPR_valid [16]),
        .O(req_src_i_24_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h0350F350035FF35F)) 
    req_src_i_25
       (.I0(\CPU/u_isu/reg_GPR_valid [10]),
        .I1(\CPU/u_isu/reg_GPR_valid [9]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [11]),
        .I5(\CPU/u_isu/reg_GPR_valid [12]),
        .O(req_src_i_25_n_0));
  LUT5 #(
    .INIT(32'hAFAA9F99)) 
    req_src_i_26
       (.I0(\CPU/ifu_isu_data[inst] [2]),
        .I1(\CPU/ifu_isu_data[inst] [0]),
        .I2(\skd_data[rd][4]_i_3_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [1]),
        .O(req_src_i_26_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_27
       (.I0(\CPU/u_isu/reg_GPR_valid [21]),
        .I1(\CPU/u_isu/reg_GPR_valid [22]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [23]),
        .I5(\CPU/u_isu/reg_GPR_valid [24]),
        .O(req_src_i_27_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_28
       (.I0(\CPU/u_isu/reg_GPR_valid [17]),
        .I1(\CPU/u_isu/reg_GPR_valid [18]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [19]),
        .I5(\CPU/u_isu/reg_GPR_valid [20]),
        .O(req_src_i_28_n_0));
  LUT6 #(
    .INIT(64'hFFFAFFCF000A00C0)) 
    req_src_i_29
       (.I0(\CPU/u_isu/reg_GPR_valid [29]),
        .I1(\CPU/u_isu/reg_GPR_valid [30]),
        .I2(\CPU/ifu_isu_data[inst] [1]),
        .I3(req_src_i_6_n_0),
        .I4(\CPU/ifu_isu_data[inst] [0]),
        .I5(\CPU/u_isu/reg_GPR_valid [31]),
        .O(req_src_i_29_n_0));
  LUT6 #(
    .INIT(64'h0000000000004454)) 
    req_src_i_2__0
       (.I0(req_src_i_4_n_0),
        .I1(req_src_i_5__0_n_0),
        .I2(req_src_i_6_n_0),
        .I3(req_src_i_7_n_0),
        .I4(req_src_i_8_n_0),
        .I5(req_src_i_9_n_0),
        .O(\CPU/isu_bse_req_valid ));
  LUT4 #(
    .INIT(16'h0A2A)) 
    req_src_i_3
       (.I0(base_ram_valid),
        .I1(base_ram_oe_n_OBUF),
        .I2(\CPU/u_bse_ram/req_valid6 ),
        .I3(\CPU/u_bse_ram/RSP_RAM_ready ),
        .O(\CPU/u_bse_ram/tmp_valid ));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_30
       (.I0(\CPU/u_isu/reg_GPR_valid [25]),
        .I1(\CPU/u_isu/reg_GPR_valid [26]),
        .I2(\CPU/isu_bse_req_data[extra] [1]),
        .I3(\CPU/isu_bse_req_data[extra][0]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [27]),
        .I5(\CPU/u_isu/reg_GPR_valid [28]),
        .O(req_src_i_30_n_0));
  LUT4 #(
    .INIT(16'h10D3)) 
    req_src_i_31
       (.I0(req_src_i_18_n_0),
        .I1(req_src_i_17_n_0),
        .I2(\CPU/ifu_isu_data[inst] [14]),
        .I3(req_src_i_16_n_0),
        .O(req_src_i_31_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    req_src_i_32
       (.I0(req_src_i_48_n_0),
        .I1(req_src_i_49_n_0),
        .I2(req_src_i_50_n_0),
        .I3(req_src_i_51_n_0),
        .I4(req_src_i_52_n_0),
        .I5(req_src_i_53_n_0),
        .O(req_src_i_32_n_0));
  LUT4 #(
    .INIT(16'hFFFE)) 
    req_src_i_33
       (.I0(\CPU/ifu_isu_data[inst] [8]),
        .I1(\CPU/ifu_isu_data[inst] [7]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .O(req_src_i_33_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    req_src_i_34
       (.I0(req_src_i_54_n_0),
        .I1(req_src_i_55_n_0),
        .I2(req_src_i_50_n_0),
        .I3(req_src_i_56_n_0),
        .I4(req_src_i_52_n_0),
        .I5(req_src_i_57_n_0),
        .O(req_src_i_34_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_35
       (.I0(\CPU/u_isu/reg_GPR_valid [5]),
        .I1(\CPU/u_isu/reg_GPR_valid [6]),
        .I2(\CPU/ifu_isu_data[inst][11]_repN ),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .I4(\CPU/u_isu/reg_GPR_valid [7]),
        .I5(\CPU/u_isu/reg_GPR_valid [8]),
        .O(req_src_i_35_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_36
       (.I0(\CPU/u_isu/reg_GPR_valid [1]),
        .I1(\CPU/u_isu/reg_GPR_valid [2]),
        .I2(\CPU/ifu_isu_data[inst] [11]),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .I4(\CPU/u_isu/reg_GPR_valid [3]),
        .I5(\CPU/u_isu/reg_GPR_valid [4]),
        .O(req_src_i_36_n_0));
  LUT4 #(
    .INIT(16'h5556)) 
    req_src_i_37
       (.I0(\CPU/ifu_isu_data[inst][13]_repN ),
        .I1(\CPU/ifu_isu_data[inst][12]_repN_1 ),
        .I2(\CPU/ifu_isu_data[inst][11]_repN ),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .O(req_src_i_37_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_38
       (.I0(\CPU/u_isu/reg_GPR_valid [13]),
        .I1(\CPU/u_isu/reg_GPR_valid [14]),
        .I2(\CPU/ifu_isu_data[inst] [11]),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .I4(\CPU/u_isu/reg_GPR_valid [15]),
        .I5(\CPU/u_isu/reg_GPR_valid [16]),
        .O(req_src_i_38_n_0));
  LUT3 #(
    .INIT(8'hA9)) 
    req_src_i_39
       (.I0(\CPU/ifu_isu_data[inst][12]_repN ),
        .I1(\CPU/ifu_isu_data[inst] [10]),
        .I2(\CPU/ifu_isu_data[inst] [11]),
        .O(req_src_i_39_n_0));
  LUT4 #(
    .INIT(16'h0A2A)) 
    req_src_i_3__0
       (.I0(ext_ram_valid),
        .I1(ext_ram_oe_n_OBUF),
        .I2(\CPU/u_ext_ram/req_valid6 ),
        .I3(\CPU/u_ext_ram/RSP_RAM_ready ),
        .O(\CPU/u_ext_ram/tmp_valid ));
  LUT6 #(
    .INIT(64'hEECFEFCFFFFFFFFF)) 
    req_src_i_4
       (.I0(\CPU/ifu_isu_data[inst] [21]),
        .I1(\CPU/ifu_isu_data[inst] [26]),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\skd_data[rd][1]_i_5_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [20]),
        .I5(req_src_i_11_n_0),
        .O(req_src_i_4_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_40
       (.I0(\CPU/u_isu/reg_GPR_valid [9]),
        .I1(\CPU/u_isu/reg_GPR_valid [10]),
        .I2(\CPU/ifu_isu_data[inst] [11]),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .I4(\CPU/u_isu/reg_GPR_valid [11]),
        .I5(\CPU/u_isu/reg_GPR_valid [12]),
        .O(req_src_i_40_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_41
       (.I0(\CPU/u_isu/reg_GPR_valid [21]),
        .I1(\CPU/u_isu/reg_GPR_valid [22]),
        .I2(\CPU/ifu_isu_data[inst][11]_repN ),
        .I3(\CPU/ifu_isu_data[inst][10]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [23]),
        .I5(\CPU/u_isu/reg_GPR_valid [24]),
        .O(req_src_i_41_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_42
       (.I0(\CPU/u_isu/reg_GPR_valid [17]),
        .I1(\CPU/u_isu/reg_GPR_valid [18]),
        .I2(\CPU/ifu_isu_data[inst][11]_repN ),
        .I3(\CPU/ifu_isu_data[inst][10]_repN ),
        .I4(\CPU/u_isu/reg_GPR_valid [19]),
        .I5(\CPU/u_isu/reg_GPR_valid [20]),
        .O(req_src_i_42_n_0));
  LUT5 #(
    .INIT(32'hFACF0AC0)) 
    req_src_i_43
       (.I0(\CPU/u_isu/reg_GPR_valid [29]),
        .I1(\CPU/u_isu/reg_GPR_valid [30]),
        .I2(\CPU/ifu_isu_data[inst][11]_repN ),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .I4(\CPU/u_isu/reg_GPR_valid [31]),
        .O(req_src_i_43_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_44
       (.I0(\CPU/u_isu/reg_GPR_valid [25]),
        .I1(\CPU/u_isu/reg_GPR_valid [26]),
        .I2(\CPU/ifu_isu_data[inst] [11]),
        .I3(\CPU/ifu_isu_data[inst] [10]),
        .I4(\CPU/u_isu/reg_GPR_valid [27]),
        .I5(\CPU/u_isu/reg_GPR_valid [28]),
        .O(req_src_i_44_n_0));
  LUT6 #(
    .INIT(64'hBFFFFFFFFFFFFFFF)) 
    req_src_i_45
       (.I0(req_src_i_58_n_0),
        .I1(\CPU/u_isu/Rsrc1_h1 [13]),
        .I2(\CPU/u_isu/Rsrc1_h1 [19]),
        .I3(\CPU/u_isu/Rsrc1_h1 [14]),
        .I4(\CPU/u_isu/Rsrc1_h1 [12]),
        .I5(\CPU/u_isu/Rsrc1_h1 [15]),
        .O(req_src_i_45_n_0));
  LUT5 #(
    .INIT(32'hFF7FFFFF)) 
    req_src_i_46
       (.I0(\CPU/u_isu/Rsrc1_h1 [21]),
        .I1(\CPU/u_isu/Rsrc1_h1 [20]),
        .I2(\CPU/u_isu/Rsrc1_h1 [17]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(req_src_i_46_n_0));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h5050505050505051)) 
    req_src_i_47_comp
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/u_isu/Rsrc1_h1 [11]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [19]),
        .I4(\CPU/u_isu/Rsrc1_h1 [16]),
        .I5(\CPU/u_isu/Rsrc1_h1 [12]),
        .O(req_src_i_47_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hFACF0AC0)) 
    req_src_i_48
       (.I0(\CPU/u_isu/reg_GPR_valid [29]),
        .I1(\CPU/u_isu/reg_GPR_valid [30]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [31]),
        .O(req_src_i_48_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_49
       (.I0(\CPU/u_isu/reg_GPR_valid [25]),
        .I1(\CPU/u_isu/reg_GPR_valid [26]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [27]),
        .I5(\CPU/u_isu/reg_GPR_valid [28]),
        .O(req_src_i_49_n_0));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT RESTRUCT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hF0F0FFFFF0F0EEF0)) 
    req_src_i_4__0
       (.I0(\CPU/u_isu/Rsrc1_h1 [23]),
        .I1(req_src_i_20_n_0),
        .I2(req_src_i_19_n_0),
        .I3(\CPU/u_isu/Rsrc1_h1 [22]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\CPU/u_isu/Rsrc1_h1 [24]),
        .O(req_src_i_4__0_n_0));
  LUT4 #(
    .INIT(16'hAEAA)) 
    req_src_i_5
       (.I0(\CPU/u_ext_ram/req_src ),
        .I1(\CPU/u_ifu/p_0_in4_in ),
        .I2(rst),
        .I3(\CPU/u_ifu/reg_state_reg_n_0 ),
        .O(\CPU/u_ext_ram/RSP_RAM_ready ));
  LUT4 #(
    .INIT(16'hAAA9)) 
    req_src_i_50
       (.I0(\reg_data[inst][8]_i_1_n_0 ),
        .I1(\reg_data[inst][7]_i_1_n_0 ),
        .I2(\reg_data[inst][6]_i_1_n_0 ),
        .I3(\reg_data[inst][5]_i_1_n_0 ),
        .O(req_src_i_50_n_0_retime));
  FDSE #(
    .INIT(1'b1)) 
    req_src_i_50_retimeF
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(req_src_i_50_n_0_retime),
        .Q(req_src_i_50_n_0),
        .S(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_51
       (.I0(\CPU/u_isu/reg_GPR_valid [21]),
        .I1(\CPU/u_isu/reg_GPR_valid [22]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [23]),
        .I5(\CPU/u_isu/reg_GPR_valid [24]),
        .O(req_src_i_51_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hA9)) 
    req_src_i_52
       (.I0(\CPU/ifu_isu_data[inst] [7]),
        .I1(\CPU/ifu_isu_data[inst] [5]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .O(req_src_i_52_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_53
       (.I0(\CPU/u_isu/reg_GPR_valid [17]),
        .I1(\CPU/u_isu/reg_GPR_valid [18]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [19]),
        .I5(\CPU/u_isu/reg_GPR_valid [20]),
        .O(req_src_i_53_n_0));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_54
       (.I0(\CPU/u_isu/reg_GPR_valid [13]),
        .I1(\CPU/u_isu/reg_GPR_valid [14]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [15]),
        .I5(\CPU/u_isu/reg_GPR_valid [16]),
        .O(req_src_i_54_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_55
       (.I0(\CPU/u_isu/reg_GPR_valid [9]),
        .I1(\CPU/u_isu/reg_GPR_valid [10]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst][5]_repN_1 ),
        .I4(\CPU/u_isu/reg_GPR_valid [11]),
        .I5(\CPU/u_isu/reg_GPR_valid [12]),
        .O(req_src_i_55_n_0));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_56
       (.I0(\CPU/u_isu/reg_GPR_valid [5]),
        .I1(\CPU/u_isu/reg_GPR_valid [6]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [7]),
        .I5(\CPU/u_isu/reg_GPR_valid [8]),
        .O(req_src_i_56_n_0));
  LUT6 #(
    .INIT(64'hFACF0ACFFAC00AC0)) 
    req_src_i_57
       (.I0(\CPU/u_isu/reg_GPR_valid [1]),
        .I1(\CPU/u_isu/reg_GPR_valid [2]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/u_isu/reg_GPR_valid [3]),
        .I5(\CPU/u_isu/reg_GPR_valid [4]),
        .O(req_src_i_57_n_0));
  LUT6 #(
    .INIT(64'h00000001FFFFFFFF)) 
    req_src_i_58
       (.I0(\CPU/ifu_isu_data[inst] [8]),
        .I1(\CPU/ifu_isu_data[inst] [7]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/ifu_isu_data[inst] [9]),
        .I5(\CPU/u_isu/Rsrc1_h1 [16]),
        .O(req_src_i_58_n_0));
  LUT5 #(
    .INIT(32'h00FF00FE)) 
    req_src_i_59
       (.I0(\CPU/u_isu/Rsrc1_h1 [21]),
        .I1(\CPU/u_isu/Rsrc1_h1 [20]),
        .I2(\CPU/u_isu/Rsrc1_h1 [17]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(req_src_i_59_n_0));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h00000000FEAB02AB)) 
    req_src_i_5__0
       (.I0(req_src_i_12_n_0),
        .I1(\CPU/isu_bse_req_data[extra] [3]),
        .I2(\reg_GPR_valid[24]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[extra] [4]),
        .I4(req_src_i_13_n_0_repN),
        .I5(req_src_i_14_n_0),
        .O(req_src_i_5__0_n_0));
  LUT6 #(
    .INIT(64'h0BFBBBFB0AFA0AFA)) 
    req_src_i_6
       (.I0(\skd_data[rd][4]_i_6_n_0 ),
        .I1(\skd_data[rd][1]_i_3_n_0 ),
        .I2(req_src_i_11_n_0),
        .I3(\skd_data[rd][4]_i_5_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [15]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(req_src_i_6_n_0));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT5 #(
    .INIT(32'hBAABBAFB)) 
    req_src_i_7
       (.I0(req_src_i_15_n_0),
        .I1(req_src_i_16_n_0),
        .I2(\CPU/ifu_isu_data[inst] [14]),
        .I3(req_src_i_17_n_0),
        .I4(req_src_i_18_n_0),
        .O(req_src_i_7_n_0));
  LUT3 #(
    .INIT(8'hEF)) 
    req_src_i_8
       (.I0(rst),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_skd_ifu_isu/reg_valid ),
        .O(req_src_i_8_n_0));
  LUT6 #(
    .INIT(64'h553D55CD553D55FD)) 
    req_src_i_9
       (.I0(req_src_i_19_n_0),
        .I1(\CPU/u_isu/Rsrc1_h1 [24]),
        .I2(\CPU/u_isu/Rsrc1_h1 [22]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [23]),
        .I5(req_src_i_20_n_0),
        .O(req_src_i_9_n_0));
  LUT3 #(
    .INIT(8'hAB)) 
    \req_strb[0]_i_1 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\req_addr_reg[3]_i_2_n_7 ),
        .O(\CPU/isu_bse_req_data[strb] [0]));
  LUT3 #(
    .INIT(8'hBA)) 
    \req_strb[1]_i_1 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\req_addr_reg[3]_i_2_n_7 ),
        .O(\CPU/isu_bse_req_data[strb] [1]));
  LUT3 #(
    .INIT(8'hBA)) 
    \req_strb[2]_i_1 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .O(\CPU/isu_bse_req_data[strb] [2]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \req_strb[3]_i_1 
       (.I0(req_src_i_1_n_0),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_strb[3]_i_1_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \req_strb[3]_i_1__0 
       (.I0(req_src_i_1__0_n_0),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_strb[3]_i_1__0_n_0 ));
  LUT3 #(
    .INIT(8'hF8)) 
    \req_strb[3]_i_2 
       (.I0(\req_addr_reg[3]_i_2_n_6 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\CPU/isu_bse_req_data[strb] [3]));
  LUT5 #(
    .INIT(32'hEEEFEEEE)) 
    req_valid_i_1
       (.I0(\CPU/u_bse_ram/tmp_valid ),
        .I1(\CPU/isu_bse_req_valid ),
        .I2(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I3(\CPU/u_ifu/p_0_in4_in ),
        .I4(\CPU/u_ifu/reg_state_reg_n_0 ),
        .O(\CPU/u_bse_ram/nxt_valid ));
  LUT5 #(
    .INIT(32'hEFEEEEEE)) 
    req_valid_i_1__0
       (.I0(\CPU/u_ext_ram/tmp_valid ),
        .I1(\CPU/isu_ext_req_valid ),
        .I2(\CPU/u_ifu/reg_req_end_reg_n_0 ),
        .I3(\CPU/u_ifu/p_0_in4_in ),
        .I4(\CPU/u_ifu/reg_state_reg_n_0 ),
        .O(\CPU/u_ext_ram/nxt_valid ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[0]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [0]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[0]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[0]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [0]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[0]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[10]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [2]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [10]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[10]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[10]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [2]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [10]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[10]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[11]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [3]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [11]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[11]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[11]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [3]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [11]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[11]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[12]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [4]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [12]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[12]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[12]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [4]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [12]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[12]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[13]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [5]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [13]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[13]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[13]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [5]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [13]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[13]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[14]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [6]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [14]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[14]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[14]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [6]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [14]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[14]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[15]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [7]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [15]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[15]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[15]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [7]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [15]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[15]_i_1__0_n_0 ));
  LUT5 #(
    .INIT(32'h00000001)) 
    \req_wdata[15]_i_2 
       (.I0(\CPU/ifu_isu_data[inst][13]_repN ),
        .I1(\CPU/ifu_isu_data[inst][10]_repN ),
        .I2(\CPU/ifu_isu_data[inst][11]_repN ),
        .I3(\CPU/ifu_isu_data[inst] [12]),
        .I4(\CPU/ifu_isu_data[inst] [14]),
        .O(\req_wdata[15]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[16]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [16]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[16]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[16]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [16]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[16]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h000000000AFC0A0C)) 
    \req_wdata[16]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [0]),
        .I1(\CPU/u_isu/redirect_flush4 [16]),
        .I2(\req_addr_reg[3]_i_2_n_7 ),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [8]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [16]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[17]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [17]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[17]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[17]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [17]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[17]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[17]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [9]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [1]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [17]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [17]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[18]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [18]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[18]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[18]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [18]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[18]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[18]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [10]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [2]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [18]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [18]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[19]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [19]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[19]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[19]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [19]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[19]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[19]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [11]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [3]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [19]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [19]));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[1]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [1]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[1]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[1]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [1]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[1]_i_1__0_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[20]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [20]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[20]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[20]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [20]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[20]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[20]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [12]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [4]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [20]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [20]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[21]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [21]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[21]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[21]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [21]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[21]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[21]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [13]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [5]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [21]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [21]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[22]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [22]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[22]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[22]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [22]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[22]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[22]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [14]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [6]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [22]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [22]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[23]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [23]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[23]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[23]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [23]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[23]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0000000030BB3088)) 
    \req_wdata[23]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [15]),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [7]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [23]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [23]));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[24]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [24]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[24]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[24]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [24]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[24]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h4444444474777444)) 
    \req_wdata[24]_i_2 
       (.I0(\req_wdata[24]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [8]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [24]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [24]));
  LUT4 #(
    .INIT(16'hF4F7)) 
    \req_wdata[24]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [0]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\req_wdata[15]_i_2_n_0 ),
        .I3(\CPU/u_isu/redirect_flush4 [16]),
        .O(\req_wdata[24]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[25]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [25]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[25]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[25]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [25]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[25]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[25]_i_2 
       (.I0(\req_wdata[25]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [9]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [25]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [25]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[25]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [1]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [17]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[25]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[26]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [26]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[26]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[26]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [26]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[26]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[26]_i_2 
       (.I0(\req_wdata[26]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [10]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [26]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [26]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[26]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [2]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [18]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[26]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[27]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [27]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[27]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[27]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [27]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[27]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[27]_i_2 
       (.I0(\req_wdata[27]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [11]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [27]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [27]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[27]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [3]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [19]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[27]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[28]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [28]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[28]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[28]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [28]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[28]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[28]_i_2 
       (.I0(\req_wdata[28]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [12]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [28]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [28]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[28]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [4]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [20]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[28]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[29]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [29]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[29]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[29]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [29]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[29]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[29]_i_2 
       (.I0(\req_wdata[29]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [13]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [29]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [29]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[29]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [5]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [21]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[29]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[2]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [2]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[2]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[2]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [2]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[2]_i_1__0_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[30]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [30]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[30]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[30]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [30]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[30]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[30]_i_2 
       (.I0(\req_wdata[30]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [14]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [30]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [30]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[30]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [6]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [22]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[30]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[31]_i_1 
       (.I0(\CPU/isu_bse_req_data[wdata] [31]),
        .I1(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[31]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \req_wdata[31]_i_1__0 
       (.I0(\CPU/isu_bse_req_data[wdata] [31]),
        .I1(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[31]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h88888888B8BBB888)) 
    \req_wdata[31]_i_2 
       (.I0(\req_wdata[31]_i_3_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_7 ),
        .I2(\CPU/u_isu/redirect_flush4 [15]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\CPU/u_isu/redirect_flush4 [31]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[wdata] [31]));
  LUT4 #(
    .INIT(16'h00B8)) 
    \req_wdata[31]_i_3 
       (.I0(\CPU/u_isu/redirect_flush4 [7]),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [23]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .O(\req_wdata[31]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[3]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [3]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[3]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[3]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [3]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[3]_i_1__0_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[4]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [4]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[4]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[4]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [4]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[4]_i_1__0_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[5]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [5]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[5]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[5]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [5]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[5]_i_1__0_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[6]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [6]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[6]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[6]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [6]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[6]_i_1__0_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[7]_i_1 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [7]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[7]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \req_wdata[7]_i_1__0 
       (.I0(\req_addr_reg[3]_i_2_n_7 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/u_isu/redirect_flush4 [7]),
        .I3(\req_wdata[15]_i_2_n_0 ),
        .I4(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[7]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[8]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [0]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [8]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[8]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[8]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [0]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [8]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[8]_i_1__0_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[9]_i_1 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [1]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [9]),
        .I5(\CPU/isu_ext_req_valid ),
        .O(\req_wdata[9]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0405040000000000)) 
    \req_wdata[9]_i_1__0 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [1]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\CPU/u_isu/redirect_flush4 [9]),
        .I5(\CPU/isu_bse_req_valid ),
        .O(\req_wdata[9]_i_1__0_n_0 ));
  LUT1 #(
    .INIT(2'h1)) 
    req_wen_i_1
       (.I0(\CPU/isu_bse_req_data[wen] ),
        .O(req_wen_i_1_n_0));
  IBUF reset_btn_IBUF_inst
       (.I(reset_btn),
        .O(reset_btn_IBUF));
  LUT4 #(
    .INIT(16'hABA8)) 
    \rsp_data_q[data][0]_i_1 
       (.I0(\rsp_data_q[data][0]_i_2_n_0 ),
        .I1(rst),
        .I2(\rsp_data_q[rd][4]_i_1_n_0 ),
        .I3(\CPU/urt_isu_raw_data[data] [0]),
        .O(\rsp_data_q[data][0]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h0A0A0C00)) 
    \rsp_data_q[data][0]_i_2 
       (.I0(\CPU/u_urt/RxD_data [0]),
        .I1(\CPU/u_urt/req_stat ),
        .I2(rst),
        .I3(\CPU/u_urt/rxd_data_ready ),
        .I4(\CPU/u_urt/req_data ),
        .O(\rsp_data_q[data][0]_i_2_n_0 ));
  LUT3 #(
    .INIT(8'hCE)) 
    \rsp_data_q[data][31]_i_1 
       (.I0(\rsp_data_q[rd][4]_i_1_n_0 ),
        .I1(rst),
        .I2(\CPU/u_urt/req_data ),
        .O(\rsp_data_q[data][31]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hF0F8F0FFF0F8F000)) 
    \rsp_data_q[data][5]_i_1 
       (.I0(\CPU/u_urt/RxD_data [5]),
        .I1(\CPU/u_urt/req_data ),
        .I2(\rsp_data_q[data][5]_i_2_n_0 ),
        .I3(rst),
        .I4(\rsp_data_q[rd][4]_i_1_n_0 ),
        .I5(\CPU/urt_isu_raw_data[data] [5]),
        .O(\rsp_data_q[data][5]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0000100000000000)) 
    \rsp_data_q[data][5]_i_2 
       (.I0(\CPU/u_urt/req_data ),
        .I1(\CPU/u_urt/tx_start_q ),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[0] ),
        .I3(\CPU/u_urt/tx_on_q_reg_n_0 ),
        .I4(rst),
        .I5(\CPU/u_urt/req_stat ),
        .O(\rsp_data_q[data][5]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h00000200)) 
    \rsp_data_q[data][5]_i_3 
       (.I0(\CPU/isu_bse_req_data[addr] [2]),
        .I1(\CPU/isu_bse_req_data[addr] [3]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\CPU/u_urt/req_stat ));
  LUT2 #(
    .INIT(4'h2)) 
    \rsp_data_q[rd][4]_i_1 
       (.I0(\CPU/u_urt/req_fire ),
        .I1(\CPU/isu_bse_req_data[wen] ),
        .O(\rsp_data_q[rd][4]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'h5540)) 
    rsp_valid_q_i_1
       (.I0(rst),
        .I1(\CPU/u_urt/rsp_valid_q_reg_n_0 ),
        .I2(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I3(\rsp_data_q[rd][4]_i_1_n_0 ),
        .O(rsp_valid_q_i_1_n_0));
  LUT1 #(
    .INIT(2'h1)) 
    rst_i_1
       (.I0(locked),
        .O(p_0_in));
  FDRE #(
    .INIT(1'b0)) 
    rst_reg
       (.C(clk),
        .CE(\<const1> ),
        .D(p_0_in),
        .Q(rst),
        .R(\<const0> ));
  IBUF rxd_IBUF_inst
       (.I(rxd),
        .O(rxd_IBUF));
  LUT6 #(
    .INIT(64'h000000002AAAAAAA)) 
    \s0_rd[4]_i_1 
       (.I0(\CPU/isu_mul_valid ),
        .I1(\CPU/u_mul/reg_s1_valid ),
        .I2(\CPU/u_mul/reg_s2_valid ),
        .I3(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I4(\CPU/u_mul/reg_s0_valid ),
        .I5(rst),
        .O(\s0_rd[4]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h4040400040004000)) 
    \s0_rd[4]_i_2 
       (.I0(\reg_GPR_valid[28]_i_4_n_0 ),
        .I1(reg_valid_i_5_n_0),
        .I2(reg_valid_i_4_n_0),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\skd_data[rd][1]_i_5_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [20]),
        .O(\CPU/isu_mul_valid ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_1
       (.I0(\CPU/u_isu/redirect_flush4 [31]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [31]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_10
       (.I0(\CPU/u_isu/redirect_flush4 [22]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [22]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_11
       (.I0(\CPU/u_isu/redirect_flush4 [21]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [21]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_12
       (.I0(\CPU/u_isu/redirect_flush4 [20]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [20]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_13
       (.I0(\CPU/u_isu/redirect_flush4 [19]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [19]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_14
       (.I0(\CPU/u_isu/redirect_flush4 [18]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [18]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_2
       (.I0(\CPU/u_isu/redirect_flush4 [30]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [30]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_3
       (.I0(\CPU/u_isu/redirect_flush4 [29]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [29]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_4
       (.I0(\CPU/u_isu/redirect_flush4 [28]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [28]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_5
       (.I0(\CPU/u_isu/redirect_flush4 [27]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [27]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_6
       (.I0(\CPU/u_isu/redirect_flush4 [26]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [26]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_7
       (.I0(\CPU/u_isu/redirect_flush4 [25]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [25]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_8
       (.I0(\CPU/u_isu/redirect_flush4 [24]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [24]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albh_reg_i_9
       (.I0(\CPU/u_isu/redirect_flush4 [23]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [23]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_1
       (.I0(\CPU/u_isu/redirect_flush4 [16]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [16]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_10
       (.I0(\CPU/u_isu/redirect_flush4 [7]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [7]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_11
       (.I0(\CPU/u_isu/redirect_flush4 [6]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [6]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_12
       (.I0(\CPU/u_isu/redirect_flush4 [5]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [5]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_13
       (.I0(\CPU/u_isu/redirect_flush4 [4]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [4]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_14
       (.I0(\CPU/u_isu/redirect_flush4 [3]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [3]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_15
       (.I0(\CPU/u_isu/redirect_flush4 [2]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [2]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_16
       (.I0(\CPU/u_isu/redirect_flush4 [1]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [1]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_17
       (.I0(\CPU/u_isu/redirect_flush4 [0]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [0]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_18
       (.I0(\CPU/u_isu/Rsrc1_h1 [17]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [17]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_19
       (.I0(\CPU/u_isu/Rsrc1_h1 [16]),
        .I1(\CPU/ifu_isu_data[inst] [9]),
        .I2(\CPU/ifu_isu_data[inst] [5]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [7]),
        .I5(\CPU/ifu_isu_data[inst] [8]),
        .O(\CPU/isu_mul_data[src1] [16]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_2
       (.I0(\CPU/u_isu/redirect_flush4 [15]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [15]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_20
       (.I0(\CPU/u_isu/Rsrc1_h1 [15]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [15]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_21
       (.I0(\CPU/u_isu/Rsrc1_h1 [14]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [14]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_22
       (.I0(\CPU/u_isu/Rsrc1_h1 [13]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [13]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_23
       (.I0(\CPU/u_isu/Rsrc1_h1 [12]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [12]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_24
       (.I0(\CPU/u_isu/Rsrc1_h1 [11]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [11]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_25
       (.I0(\CPU/u_isu/Rsrc1_h1 [10]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [10]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_26
       (.I0(\CPU/u_isu/Rsrc1_h1 [9]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [9]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_27
       (.I0(\CPU/u_isu/Rsrc1_h1 [8]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [8]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_28
       (.I0(\CPU/u_isu/Rsrc1_h1 [7]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [7]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_29
       (.I0(\CPU/u_isu/Rsrc1_h1 [6]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [6]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_3
       (.I0(\CPU/u_isu/redirect_flush4 [14]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [14]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_30
       (.I0(\CPU/u_isu/Rsrc1_h1 [5]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [5]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_31
       (.I0(\CPU/u_isu/Rsrc1_h1 [4]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [4]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_32
       (.I0(\CPU/u_isu/Rsrc1_h1 [3]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [3]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_33
       (.I0(\CPU/u_isu/Rsrc1_h1 [2]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [2]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_34
       (.I0(\CPU/u_isu/Rsrc1_h1 [1]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [1]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_35
       (.I0(\CPU/u_isu/Rsrc1_h1 [0]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [0]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_36
       (.I0(\CPU/u_isu/redirect_flush4 [17]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [17]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_4
       (.I0(\CPU/u_isu/redirect_flush4 [13]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [13]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_5
       (.I0(\CPU/u_isu/redirect_flush4 [12]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [12]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_6
       (.I0(\CPU/u_isu/redirect_flush4 [11]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [11]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_7
       (.I0(\CPU/u_isu/redirect_flush4 [10]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [10]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_8
       (.I0(\CPU/u_isu/redirect_flush4 [9]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [9]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s1_albl_reg_i_9
       (.I0(\CPU/u_isu/redirect_flush4 [8]),
        .I1(\CPU/ifu_isu_data[inst] [14]),
        .I2(\CPU/ifu_isu_data[inst] [12]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/isu_mul_data[src2] [8]));
  LUT5 #(
    .INIT(32'h00002AAA)) 
    \s1_rd[4]_i_1 
       (.I0(\CPU/u_mul/reg_s0_valid ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/u_mul/reg_s2_valid ),
        .I3(\CPU/u_mul/reg_s1_valid ),
        .I4(rst),
        .O(\s1_rd[4]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_1
       (.I0(\CPU/u_isu/Rsrc1_h1 [31]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [31]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_10
       (.I0(\CPU/u_isu/Rsrc1_h1 [22]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [22]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_11
       (.I0(\CPU/u_isu/Rsrc1_h1 [21]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [21]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_12
       (.I0(\CPU/u_isu/Rsrc1_h1 [20]),
        .I1(\CPU/ifu_isu_data[inst] [9]),
        .I2(\CPU/ifu_isu_data[inst] [5]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [7]),
        .I5(\CPU/ifu_isu_data[inst] [8]),
        .O(\CPU/isu_mul_data[src1] [20]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_13
       (.I0(\CPU/u_isu/Rsrc1_h1 [19]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [19]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_14
       (.I0(\CPU/u_isu/Rsrc1_h1 [18]),
        .I1(\CPU/ifu_isu_data[inst] [9]),
        .I2(\CPU/ifu_isu_data[inst] [5]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [7]),
        .I5(\CPU/ifu_isu_data[inst] [8]),
        .O(\CPU/isu_mul_data[src1] [18]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_2
       (.I0(\CPU/u_isu/Rsrc1_h1 [30]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [30]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_3
       (.I0(\CPU/u_isu/Rsrc1_h1 [29]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [29]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_4
       (.I0(\CPU/u_isu/Rsrc1_h1 [28]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [28]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_5
       (.I0(\CPU/u_isu/Rsrc1_h1 [27]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [27]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_6
       (.I0(\CPU/u_isu/Rsrc1_h1 [26]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [26]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_7
       (.I0(\CPU/u_isu/Rsrc1_h1 [25]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [25]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_8
       (.I0(\CPU/u_isu/Rsrc1_h1 [24]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [24]));
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    s2_data0_i_9
       (.I0(\CPU/u_isu/Rsrc1_h1 [23]),
        .I1(\CPU/ifu_isu_data[inst] [8]),
        .I2(\CPU/ifu_isu_data[inst] [7]),
        .I3(\CPU/ifu_isu_data[inst] [6]),
        .I4(\CPU/ifu_isu_data[inst] [5]),
        .I5(\CPU/ifu_isu_data[inst] [9]),
        .O(\CPU/isu_mul_data[src1] [23]));
  LUT4 #(
    .INIT(16'h002A)) 
    \s2_rd[4]_i_1 
       (.I0(\CPU/u_mul/reg_s1_valid ),
        .I1(\CPU/u_mul/reg_s2_valid ),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I3(rst),
        .O(\s2_rd[4]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][10]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][10] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [8]),
        .O(\CPU/ifu_isu_core_data[PC] [10]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][11]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][11] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [9]),
        .O(\CPU/ifu_isu_core_data[PC] [11]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][12]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][12] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [10]),
        .O(\CPU/ifu_isu_core_data[PC] [12]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][13]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][13] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [11]),
        .O(\CPU/ifu_isu_core_data[PC] [13]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][14]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][14] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [12]),
        .O(\CPU/ifu_isu_core_data[PC] [14]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][15]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][15] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [13]),
        .O(\CPU/ifu_isu_core_data[PC] [15]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][16]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][16] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [14]),
        .O(\CPU/ifu_isu_core_data[PC] [16]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][17]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][17] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [15]),
        .O(\CPU/ifu_isu_core_data[PC] [17]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][18]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][18] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [16]),
        .O(\CPU/ifu_isu_core_data[PC] [18]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][19]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][19] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [17]),
        .O(\CPU/ifu_isu_core_data[PC] [19]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][20]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][20] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [18]),
        .O(\CPU/ifu_isu_core_data[PC] [20]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][21]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][21] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [19]),
        .O(\CPU/ifu_isu_core_data[PC] [21]));
  LUT6 #(
    .INIT(64'h13FF13FF1FFFFFFF)) 
    \skd_data[PC][22]_i_10 
       (.I0(\CPU/ifu_isu_data[inst] [20]),
        .I1(\CPU/ifu_isu_data[inst] [25]),
        .I2(\skd_data[rd][1]_i_5_n_0 ),
        .I3(req_src_i_11_n_0),
        .I4(\CPU/ifu_isu_data[inst] [21]),
        .I5(\CPU/ifu_isu_data[inst] [26]),
        .O(\skd_data[PC][22]_i_10_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFBFF)) 
    \skd_data[PC][22]_i_11 
       (.I0(\tx_data_q[7]_i_8_n_0 ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(req_src_i_4_n_0),
        .I3(\reg_GPR_valid[30]_i_7_n_0 ),
        .I4(req_src_i_8_n_0),
        .I5(\tx_data_q[7]_i_7_n_0 ),
        .O(\skd_data[PC][22]_i_11_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hD0D0D0D0D0FFD0D0)) 
    \skd_data[PC][22]_i_12 
       (.I0(\skd_data[rd][4]_i_3_n_0 ),
        .I1(req_src_i_7_n_0),
        .I2(\skd_data[PC][22]_i_14_n_0 ),
        .I3(req_src_i_13_n_0),
        .I4(\CPU/isu_bse_req_data[extra] [4]),
        .I5(\skd_data[PC][22]_i_15_n_0 ),
        .O(\skd_data[PC][22]_i_12_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT RESTRUCT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT4 #(
    .INIT(16'hFEAB)) 
    \skd_data[PC][22]_i_13 
       (.I0(req_src_i_12_n_0),
        .I1(\CPU/isu_bse_req_data[extra] [3]),
        .I2(\reg_GPR_valid[24]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[extra] [4]),
        .O(\skd_data[PC][22]_i_13_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hF0F8F6FEF0F0F0F0)) 
    \skd_data[PC][22]_i_14_comp 
       (.I0(\CPU/ifu_isu_data[inst] [9]),
        .I1(req_src_i_33_n_0),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(req_src_i_32_n_0),
        .I4(req_src_i_34_n_0),
        .I5(req_src_i_15_n_0_repN),
        .O(\skd_data[PC][22]_i_14_n_0 ));
  LUT6 #(
    .INIT(64'h00F000F000F011F1)) 
    \skd_data[PC][22]_i_15 
       (.I0(\CPU/ifu_isu_data[inst] [3]),
        .I1(\CPU/ifu_isu_data[inst] [1]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[rd][4]_i_3_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [0]),
        .I5(\CPU/ifu_isu_data[inst] [2]),
        .O(\skd_data[PC][22]_i_15_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h000F00DF00000000)) 
    \skd_data[PC][22]_i_1_comp 
       (.I0(\skd_data[PC][22]_i_8_n_0 ),
        .I1(req_src_i_9_n_0),
        .I2(\skd_data[PC][22]_i_7_n_0 ),
        .I3(\skd_data[PC][22]_i_4_n_0 ),
        .I4(\skd_data[PC][22]_i_6_n_0 ),
        .I5(\CPU/isu_ifu_ready_repN ),
        .O(\skd_data[PC][22]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][22]_i_2 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][22] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [20]),
        .O(\CPU/ifu_isu_core_data[PC] [22]));
  (* PHYS_OPT_MODIFIED = "REWIRE CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hFEEEFFEEFEEEFEEE)) 
    \skd_data[PC][22]_i_3 
       (.I0(\skd_data[PC][22]_i_4_n_0 ),
        .I1(\skd_data[PC][22]_i_5_n_0 ),
        .I2(\skd_data[PC][22]_i_6_n_0 ),
        .I3(\skd_data[PC][22]_i_7_n_0 ),
        .I4(req_src_i_9_n_0),
        .I5(\skd_data[PC][22]_i_8_n_0 ),
        .O(\CPU/isu_ifu_ready ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT5 #(
    .INIT(32'h00000002)) 
    \skd_data[PC][22]_i_3_comp 
       (.I0(\CPU/u_skd_ifu_isu/reg_valid ),
        .I1(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .I2(rst),
        .I3(\CPU/redirect_valid_q ),
        .I4(\skd_data[PC][22]_i_5_n_0 ),
        .O(\CPU/isu_ifu_ready_repN ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h0808AA0800000000)) 
    \skd_data[PC][22]_i_4_comp 
       (.I0(reg_valid_i_6_n_0),
        .I1(req_src_i_6_n_0),
        .I2(req_src_i_7_n_0),
        .I3(\skd_data[PC][22]_i_13_n_0 ),
        .I4(\skd_data[PC][22]_i_12_n_0 ),
        .I5(reg_valid_i_5_n_0_repN),
        .O(\skd_data[PC][22]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h0404550400000000)) 
    \skd_data[PC][22]_i_5_comp 
       (.I0(\reg_GPR_valid[28]_i_4_n_0 ),
        .I1(req_src_i_6_n_0),
        .I2(req_src_i_7_n_0),
        .I3(\skd_data[PC][22]_i_13_n_0 ),
        .I4(\skd_data[PC][22]_i_12_n_0 ),
        .I5(reg_valid_i_5_n_0_repN_1),
        .O(\skd_data[PC][22]_i_5_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT RESTRUCT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h0000000010FF1010)) 
    \skd_data[PC][22]_i_6 
       (.I0(req_src_i_4__0_n_0),
        .I1(\CPU/u_ext_ram/tmp_valid ),
        .I2(\CPU/isu_ext_req_valid ),
        .I3(\tx_data_q[7]_i_7_n_0 ),
        .I4(\skd_data[PC][22]_i_11_n_0 ),
        .I5(rst),
        .O(\skd_data[PC][22]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h0000000010551010)) 
    \skd_data[PC][22]_i_7 
       (.I0(req_src_i_8_n_0),
        .I1(req_src_i_7_n_0),
        .I2(req_src_i_6_n_0),
        .I3(\skd_data[PC][22]_i_12_n_0 ),
        .I4(\skd_data[PC][22]_i_13_n_0 ),
        .I5(req_src_i_4_n_0),
        .O(\skd_data[PC][22]_i_7_n_0 ));
  LUT2 #(
    .INIT(4'h1)) 
    \skd_data[PC][22]_i_8 
       (.I0(rst),
        .I1(\CPU/u_bse_ram/tmp_valid ),
        .O(\skd_data[PC][22]_i_8_n_0 ));
  LUT4 #(
    .INIT(16'h7FFF)) 
    \skd_data[PC][22]_i_9 
       (.I0(\CPU/u_mul/reg_s1_valid ),
        .I1(\CPU/u_mul/reg_s2_valid ),
        .I2(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I3(\CPU/u_mul/reg_s0_valid ),
        .O(\CPU/u_mul/s0_ready ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][2]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][2] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [0]),
        .O(\CPU/ifu_isu_core_data[PC] [2]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][3]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][3] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [1]),
        .O(\CPU/ifu_isu_core_data[PC] [3]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][4]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][4] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [2]),
        .O(\CPU/ifu_isu_core_data[PC] [4]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][5]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][5] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [3]),
        .O(\CPU/ifu_isu_core_data[PC] [5]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][6]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][6] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [4]),
        .O(\CPU/ifu_isu_core_data[PC] [6]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][7]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][7] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [5]),
        .O(\CPU/ifu_isu_core_data[PC] [7]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][8]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][8] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [6]),
        .O(\CPU/ifu_isu_core_data[PC] [8]));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[PC][9]_i_1 
       (.I0(\CPU/redirect_data_q_reg[real_PC_n_0_][9] ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_ifu/reg_IFU_PC_reg[real_PC] [7]),
        .O(\CPU/ifu_isu_core_data[PC] [9]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT5 #(
    .INIT(32'h474700FF)) 
    \skd_data[data][0]_i_1 
       (.I0(\skd_data[data][0]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][0]_i_3_n_0 ),
        .I3(\skd_data[data][0]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[wen] ),
        .O(\CPU/isu_alu_data[data] [0]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][0]_i_1__0 
       (.I0(base_ram_data_IBUF[0]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[24]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][0]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [0]));
  (* ORIG_CELL_NAME = "skd_data[data][0]_i_1" *) 
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP RESTRUCT_OPT" *) 
  LUT5 #(
    .INIT(32'h474700FF)) 
    \skd_data[data][0]_i_1_replica 
       (.I0(\skd_data[data][0]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][0]_i_3_n_0 ),
        .I3(\skd_data[data][0]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[wen] ),
        .O(\CPU/isu_alu_data[data][0]_repN ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hEFE0FFFFEFE0F0F0)) 
    \skd_data[data][0]_i_2 
       (.I0(\skd_data[data][0]_i_5_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][0]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][1]_i_5_n_0 ),
        .O(\skd_data[data][0]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][0]_i_2__0 
       (.I0(base_ram_data_IBUF[0]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[16]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[8]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][0]_i_2__0_n_0 ));
  LUT5 #(
    .INIT(32'hFFCF0010)) 
    \skd_data[data][0]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [0]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .O(\skd_data[data][0]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'h5F50F0305F50FF3F)) 
    \skd_data[data][0]_i_4 
       (.I0(\CPU/u_isu/res04_in [0]),
        .I1(\CPU/u_isu/Src1 [0]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [0]),
        .O(\skd_data[data][0]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFEFF)) 
    \skd_data[data][0]_i_5 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [0]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][0]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][0]_i_6 
       (.I0(\skd_data[data][6]_i_9_n_0 ),
        .I1(\skd_data[data][2]_i_9_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][4]_i_9_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][0]_i_8_n_0 ),
        .O(\skd_data[data][0]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][0]_i_7 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [0]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [0]));
  LUT6 #(
    .INIT(64'h5F5030305F503F3F)) 
    \skd_data[data][0]_i_8 
       (.I0(\CPU/u_isu/Src1 [24]),
        .I1(\CPU/u_isu/Src1 [8]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][16]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [0]),
        .O(\skd_data[data][0]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][10]_i_1 
       (.I0(base_ram_rdat[10]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [10]));
  LUT5 #(
    .INIT(32'hFFAAF033)) 
    \skd_data[data][10]_i_10 
       (.I0(\skd_data[data][18]_i_9_n_0 ),
        .I1(\CPU/u_isu/Src1 [10]),
        .I2(\skd_data[data][26]_i_8_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][10]_i_10_n_0 ));
  LUT3 #(
    .INIT(8'h01)) 
    \skd_data[data][10]_i_11 
       (.I0(\CPU/ifu_isu_data[inst] [27]),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\skd_data[rd][1]_i_5_n_0_repN ),
        .O(\skd_data[data][10]_i_11_n_0 ));
  LUT3 #(
    .INIT(8'h40)) 
    \skd_data[data][10]_i_12 
       (.I0(\CPU/ifu_isu_data[inst] [25]),
        .I1(\CPU/ifu_isu_data[inst] [24]),
        .I2(\CPU/ifu_isu_data[inst] [23]),
        .O(\skd_data[data][10]_i_12_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][10]_i_1__0 
       (.I0(\skd_data[data][10]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][10]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][10]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [10]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][10]_i_2 
       (.I0(\skd_data[data][11]_i_5_n_0 ),
        .I1(\skd_data[data][10]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][10]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][11]_i_6_n_0 ),
        .O(\skd_data[data][10]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][10]_i_2__0 
       (.I0(base_ram_data_IBUF[10]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[10]));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][10]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [10]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [10]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][10]_i_7_n_0 ),
        .O(\skd_data[data][10]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][10]_i_4 
       (.I0(\CPU/u_isu/Src1 [10]),
        .I1(\CPU/u_isu/res04_in [10]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][10]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [10]),
        .O(\skd_data[data][10]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hA3)) 
    \skd_data[data][10]_i_5 
       (.I0(\skd_data[data][10]_i_9_n_0 ),
        .I1(\skd_data[data][12]_i_9_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][10]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h505F505F30303F3F)) 
    \skd_data[data][10]_i_6 
       (.I0(\skd_data[data][16]_i_12_n_0 ),
        .I1(\skd_data[data][12]_i_11_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][12]_i_10_n_0 ),
        .I4(\skd_data[data][10]_i_10_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][10]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h202020202F202020)) 
    \skd_data[data][10]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [10]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][10]_i_11_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [20]),
        .I5(\skd_data[data][10]_i_12_n_0 ),
        .O(\skd_data[data][10]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][10]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [10]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [10]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [10]));
  LUT5 #(
    .INIT(32'h00000B08)) 
    \skd_data[data][10]_i_9 
       (.I0(\CPU/u_isu/Src1 [3]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [7]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][10]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][11]_i_1 
       (.I0(base_ram_rdat[11]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [11]));
  LUT6 #(
    .INIT(64'h00000A0A0000CFC0)) 
    \skd_data[data][11]_i_11 
       (.I0(\CPU/u_isu/Src1 [4]),
        .I1(\CPU/u_isu/Src1 [0]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [8]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hFF550FCC)) 
    \skd_data[data][11]_i_12 
       (.I0(\CPU/u_isu/Src1 [21]),
        .I1(\skd_data[data][13]_i_8_n_0 ),
        .I2(\CPU/u_isu/Src1 [29]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_12_n_0 ));
  LUT5 #(
    .INIT(32'hF5F50CFC)) 
    \skd_data[data][11]_i_13 
       (.I0(\CPU/u_isu/Src1 [23]),
        .I1(\skd_data[data][15]_i_9_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_17_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_13_n_0 ));
  LUT5 #(
    .INIT(32'hFAFACFC0)) 
    \skd_data[data][11]_i_14 
       (.I0(\skd_data[data][19]_i_9_n_0 ),
        .I1(\skd_data[data][27]_i_8_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][11]_i_8_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_14_n_0 ));
  LUT6 #(
    .INIT(64'h00000000F7000000)) 
    \skd_data[data][11]_i_15 
       (.I0(\CPU/ifu_isu_data[inst] [23]),
        .I1(\CPU/ifu_isu_data[inst] [24]),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\CPU/ifu_isu_data[inst] [21]),
        .I4(req_src_i_11_n_0),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\skd_data[data][11]_i_15_n_0 ));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][11]_i_16 
       (.I0(\CPU/u_isu/Rsrc1_h1 [11]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [11]),
        .O(\CPU/u_isu/Src1 [11]));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][11]_i_17 
       (.I0(\CPU/ifu_isu_data[PC] [10]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [10]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_17_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][11]_i_18 
       (.I0(\CPU/ifu_isu_data[PC] [9]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [9]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_18_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][11]_i_19 
       (.I0(\CPU/ifu_isu_data[PC] [8]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [8]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][11]_i_1__0 
       (.I0(\skd_data[data][11]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][11]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][11]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [11]));
  LUT6 #(
    .INIT(64'h5F50C0C05F50CFCF)) 
    \skd_data[data][11]_i_2 
       (.I0(\skd_data[data][12]_i_5_n_0 ),
        .I1(\skd_data[data][11]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][11]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][12]_i_6_n_0 ),
        .O(\skd_data[data][11]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h959A9595)) 
    \skd_data[data][11]_i_20 
       (.I0(\skd_data[data][11]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [11]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [11]),
        .O(\skd_data[data][11]_i_20_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][11]_i_21 
       (.I0(\skd_data[data][10]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [10]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [10]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_21_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][11]_i_22 
       (.I0(\skd_data[data][9]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [9]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [9]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_22_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][11]_i_23 
       (.I0(\skd_data[data][8]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [8]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [8]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_23_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][11]_i_24 
       (.I0(\CPU/ifu_isu_data[PC] [10]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [10]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_24_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][11]_i_25 
       (.I0(\CPU/ifu_isu_data[PC] [9]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [9]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_25_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][11]_i_26 
       (.I0(\CPU/ifu_isu_data[PC] [8]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [8]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][11]_i_26_n_0 ));
  LUT5 #(
    .INIT(32'h0DFDF202)) 
    \skd_data[data][11]_i_27 
       (.I0(\CPU/u_isu/Rsrc1_h1 [11]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [11]),
        .I4(\skd_data[data][11]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_27_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][11]_i_28 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [10]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [10]),
        .I4(\skd_data[data][10]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_28_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][11]_i_29 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [9]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [9]),
        .I4(\skd_data[data][9]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_29_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][11]_i_2__0 
       (.I0(base_ram_data_IBUF[11]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[11]));
  LUT6 #(
    .INIT(64'hFFFF74778B888B88)) 
    \skd_data[data][11]_i_3 
       (.I0(\CPU/ifu_isu_data[PC] [11]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [11]),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\skd_data[data][11]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][11]_i_30 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [8]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [8]),
        .I4(\skd_data[data][8]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_30_n_0 ));
  LUT6 #(
    .INIT(64'hCFC05F0FCFC05000)) 
    \skd_data[data][11]_i_4 
       (.I0(\skd_data[data][11]_i_8_n_0 ),
        .I1(\CPU/u_isu/res04_in [11]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][11]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [11]),
        .O(\skd_data[data][11]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hA3)) 
    \skd_data[data][11]_i_5 
       (.I0(\skd_data[data][11]_i_11_n_0 ),
        .I1(\skd_data[data][13]_i_9_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h505F505F30303F3F)) 
    \skd_data[data][11]_i_6 
       (.I0(\skd_data[data][17]_i_14_n_0 ),
        .I1(\skd_data[data][11]_i_12_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][11]_i_13_n_0 ),
        .I4(\skd_data[data][11]_i_14_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][11]_i_6_n_0 ));
  LUT4 #(
    .INIT(16'h2F20)) 
    \skd_data[data][11]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [11]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][11]_i_15_n_0 ),
        .O(\skd_data[data][11]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][11]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [11]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [11]),
        .O(\skd_data[data][11]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][12]_i_1 
       (.I0(base_ram_rdat[12]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [12]));
  LUT5 #(
    .INIT(32'hFFAA0FCC)) 
    \skd_data[data][12]_i_10 
       (.I0(\skd_data[data][22]_i_8_n_0 ),
        .I1(\skd_data[data][14]_i_8_n_0 ),
        .I2(\CPU/u_isu/Src1 [30]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][12]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hFFAAF033)) 
    \skd_data[data][12]_i_11 
       (.I0(\skd_data[data][20]_i_9_n_0 ),
        .I1(\CPU/u_isu/Src1 [12]),
        .I2(\skd_data[data][28]_i_8_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][12]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][12]_i_1__0 
       (.I0(\skd_data[data][12]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][12]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][12]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [12]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][12]_i_2 
       (.I0(\skd_data[data][13]_i_5_n_0 ),
        .I1(\skd_data[data][12]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][12]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][13]_i_6_n_0 ),
        .O(\skd_data[data][12]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][12]_i_2__0 
       (.I0(base_ram_data_IBUF[12]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[12]));
  LUT6 #(
    .INIT(64'h00000000EEE333E3)) 
    \skd_data[data][12]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][12]_i_7_n_0 ),
        .I2(\CPU/isu_mul_data[src1] [12]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\CPU/ifu_isu_data[PC] [12]),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][12]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0FCFA0AF00C0)) 
    \skd_data[data][12]_i_4 
       (.I0(\CPU/u_isu/res04_in [12]),
        .I1(\CPU/u_isu/Src1 [12]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][12]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [12]),
        .O(\skd_data[data][12]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][12]_i_5 
       (.I0(\skd_data[data][12]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][14]_i_9_n_0 ),
        .O(\skd_data[data][12]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][12]_i_6 
       (.I0(\skd_data[data][16]_i_10_n_0 ),
        .I1(\skd_data[data][12]_i_10_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][16]_i_12_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][12]_i_11_n_0 ),
        .O(\skd_data[data][12]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][12]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [12]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [10]),
        .O(\skd_data[data][12]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT PIN_SWAP" *) 
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][12]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [12]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [12]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [12]));
  LUT6 #(
    .INIT(64'hFFFFF5F5FFFF303F)) 
    \skd_data[data][12]_i_9 
       (.I0(\CPU/u_isu/Src1 [5]),
        .I1(\CPU/u_isu/Src1 [1]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [9]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][12]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][13]_i_1 
       (.I0(base_ram_rdat[13]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [13]));
  LUT6 #(
    .INIT(64'hCEFEFFFFCEFE0000)) 
    \skd_data[data][13]_i_10 
       (.I0(\skd_data[data][17]_i_8_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [25]),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][11]_i_12_n_0 ),
        .O(\skd_data[data][13]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][13]_i_1__0 
       (.I0(\skd_data[data][13]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][13]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][13]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [13]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][13]_i_2 
       (.I0(\skd_data[data][14]_i_5_n_0 ),
        .I1(\skd_data[data][13]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][13]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][14]_i_6_n_0 ),
        .O(\skd_data[data][13]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][13]_i_2__0 
       (.I0(base_ram_data_IBUF[13]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[13]));
  LUT6 #(
    .INIT(64'h00000000FC0CABFB)) 
    \skd_data[data][13]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/isu_mul_data[src1] [13]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [13]),
        .I4(\skd_data[data][13]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][13]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][13]_i_4 
       (.I0(\CPU/u_isu/res04_in [13]),
        .I1(\skd_data[data][13]_i_8_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][13]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [13]),
        .O(\skd_data[data][13]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][13]_i_5 
       (.I0(\skd_data[data][13]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][15]_i_11_n_0 ),
        .O(\skd_data[data][13]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][13]_i_6 
       (.I0(\skd_data[data][15]_i_14_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][13]_i_10_n_0 ),
        .O(\skd_data[data][13]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][13]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [13]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [11]),
        .O(\skd_data[data][13]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][13]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [13]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [13]),
        .O(\skd_data[data][13]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFF5F5FFFF303F)) 
    \skd_data[data][13]_i_9 
       (.I0(\CPU/u_isu/Src1 [6]),
        .I1(\CPU/u_isu/Src1 [2]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [10]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][13]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][14]_i_1 
       (.I0(base_ram_rdat[14]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [14]));
  LUT6 #(
    .INIT(64'hFF47FFFFFF470000)) 
    \skd_data[data][14]_i_10 
       (.I0(\CPU/u_isu/Src1 [1]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [9]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][16]_i_14_n_0 ),
        .O(\skd_data[data][14]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'hBB88BBB8BBBBBBB8)) 
    \skd_data[data][14]_i_11 
       (.I0(\skd_data[data][16]_i_11_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][16]_i_8_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [24]),
        .O(\skd_data[data][14]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'hFECEFFFFFECE0000)) 
    \skd_data[data][14]_i_12 
       (.I0(\skd_data[data][18]_i_9_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][26]_i_8_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][12]_i_10_n_0 ),
        .O(\skd_data[data][14]_i_12_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][14]_i_1__0 
       (.I0(\skd_data[data][14]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][14]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][14]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [14]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][14]_i_2 
       (.I0(\skd_data[data][15]_i_5_n_0 ),
        .I1(\skd_data[data][14]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][14]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][15]_i_6_n_0 ),
        .O(\skd_data[data][14]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][14]_i_2__0 
       (.I0(base_ram_data_IBUF[14]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[14]));
  LUT6 #(
    .INIT(64'h00000000FC0CABFB)) 
    \skd_data[data][14]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/isu_mul_data[src1] [14]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [14]),
        .I4(\skd_data[data][14]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][14]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][14]_i_4 
       (.I0(\CPU/u_isu/res04_in [14]),
        .I1(\skd_data[data][14]_i_8_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][14]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [14]),
        .O(\skd_data[data][14]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][14]_i_5 
       (.I0(\skd_data[data][14]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][14]_i_10_n_0 ),
        .O(\skd_data[data][14]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][14]_i_6 
       (.I0(\skd_data[data][14]_i_11_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][14]_i_12_n_0 ),
        .O(\skd_data[data][14]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][14]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [14]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [12]),
        .O(\skd_data[data][14]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][14]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [14]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [14]),
        .O(\skd_data[data][14]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hFCFCCEFEFFFFCEFE)) 
    \skd_data[data][14]_i_9 
       (.I0(\skd_data[data][11]_i_8_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [3]),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [7]),
        .O(\skd_data[data][14]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][15]_i_1 
       (.I0(base_ram_rdat[15]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [15]));
  LUT6 #(
    .INIT(64'hBBBBBBBB8B888BBB)) 
    \skd_data[data][15]_i_11 
       (.I0(\skd_data[data][15]_i_30_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [4]),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [12]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][15]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'hFF47FFFFFF470000)) 
    \skd_data[data][15]_i_12 
       (.I0(\CPU/u_isu/Src1 [2]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [10]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][17]_i_10_n_0 ),
        .O(\skd_data[data][15]_i_12_n_0 ));
  LUT6 #(
    .INIT(64'hABFBFFFFABFB0000)) 
    \skd_data[data][15]_i_13 
       (.I0(\skd_data[data][4]_i_7_n_0 ),
        .I1(\CPU/u_isu/Src1 [21]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [29]),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][17]_i_14_n_0 ),
        .O(\skd_data[data][15]_i_13_n_0 ));
  LUT6 #(
    .INIT(64'hFECEFFFFFECE0000)) 
    \skd_data[data][15]_i_14 
       (.I0(\skd_data[data][19]_i_9_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][27]_i_8_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][11]_i_13_n_0 ),
        .O(\skd_data[data][15]_i_14_n_0 ));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][15]_i_15 
       (.I0(\CPU/u_isu/Rsrc1_h1 [15]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [15]),
        .O(\skd_data[data][15]_i_15_n_0 ));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][15]_i_16 
       (.I0(\CPU/u_isu/Rsrc1_h1 [14]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [14]),
        .O(\skd_data[data][15]_i_16_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][15]_i_17 
       (.I0(\CPU/ifu_isu_data[PC] [12]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [12]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][15]_i_17_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][15]_i_18 
       (.I0(\skd_data[data][15]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [15]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [15]),
        .O(\skd_data[data][15]_i_18_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][15]_i_19 
       (.I0(\skd_data[data][14]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [14]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [14]),
        .O(\skd_data[data][15]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][15]_i_1__0 
       (.I0(\skd_data[data][15]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][15]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][15]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [15]));
  LUT6 #(
    .INIT(64'h505F505F30303F3F)) 
    \skd_data[data][15]_i_2 
       (.I0(\skd_data[data][16]_i_6_n_0 ),
        .I1(\skd_data[data][15]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][15]_i_6_n_0 ),
        .I4(\skd_data[data][16]_i_5_n_0 ),
        .I5(\skd_data[data][31]_i_9_n_0 ),
        .O(\skd_data[data][15]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][15]_i_20 
       (.I0(\skd_data[data][13]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [13]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [13]),
        .O(\skd_data[data][15]_i_20_n_0 ));
  LUT5 #(
    .INIT(32'h6A6A656A)) 
    \skd_data[data][15]_i_21 
       (.I0(\skd_data[data][12]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [12]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [12]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][15]_i_21_n_0 ));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][15]_i_22 
       (.I0(\CPU/u_isu/Rsrc1_h1 [15]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [15]),
        .O(\CPU/u_isu/Src1 [15]));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][15]_i_23 
       (.I0(\CPU/u_isu/Rsrc1_h1 [14]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [14]),
        .O(\CPU/u_isu/Src1 [14]));
  LUT6 #(
    .INIT(64'h00F800F8FFF800F8)) 
    \skd_data[data][15]_i_24 
       (.I0(\CPU/ifu_isu_data[inst] [11]),
        .I1(\skd_data[data][30]_i_17_n_0 ),
        .I2(\skd_data[data][30]_i_16_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/u_isu/redirect_flush4 [13]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\skd_data[data][15]_i_24_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][15]_i_25 
       (.I0(\CPU/ifu_isu_data[PC] [12]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [12]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][15]_i_25_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][15]_i_26 
       (.I0(\CPU/u_isu/Rsrc1_h1 [15]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [15]),
        .I4(\skd_data[data][15]_i_7_n_0 ),
        .O(\skd_data[data][15]_i_26_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][15]_i_27 
       (.I0(\CPU/u_isu/Rsrc1_h1 [14]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [14]),
        .I4(\skd_data[data][14]_i_7_n_0 ),
        .O(\skd_data[data][15]_i_27_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][15]_i_28 
       (.I0(\CPU/u_isu/Rsrc1_h1 [13]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [13]),
        .I4(\skd_data[data][13]_i_7_n_0 ),
        .O(\skd_data[data][15]_i_28_n_0 ));
  LUT5 #(
    .INIT(32'hF4040BFB)) 
    \skd_data[data][15]_i_29 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [12]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [12]),
        .I4(\skd_data[data][12]_i_7_n_0 ),
        .O(\skd_data[data][15]_i_29_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][15]_i_2__0 
       (.I0(base_ram_data_IBUF[15]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[15]));
  LUT6 #(
    .INIT(64'hFF5D555DAA595559)) 
    \skd_data[data][15]_i_3 
       (.I0(\skd_data[data][15]_i_7_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [15]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\CPU/ifu_isu_data[PC] [15]),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][15]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFB00FBFF)) 
    \skd_data[data][15]_i_30 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [0]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [8]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][15]_i_30_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][15]_i_4 
       (.I0(\CPU/u_isu/res04_in [15]),
        .I1(\skd_data[data][15]_i_9_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][15]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [15]),
        .O(\skd_data[data][15]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][15]_i_5 
       (.I0(\skd_data[data][15]_i_11_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][15]_i_12_n_0 ),
        .O(\skd_data[data][15]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][15]_i_6 
       (.I0(\skd_data[data][15]_i_13_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][15]_i_14_n_0 ),
        .O(\skd_data[data][15]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][15]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [15]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [13]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\skd_data[data][15]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][15]_i_9 
       (.I0(\CPU/ifu_isu_data[PC] [15]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [15]),
        .O(\skd_data[data][15]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][16]_i_1 
       (.I0(base_ram_rdat[16]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [16]));
  LUT6 #(
    .INIT(64'hCEFECECECEFECEFE)) 
    \skd_data[data][16]_i_10 
       (.I0(\skd_data[data][18]_i_9_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\CPU/u_isu/Rsrc1_h1 [26]),
        .O(\skd_data[data][16]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'hCEFECECECEFECEFE)) 
    \skd_data[data][16]_i_11 
       (.I0(\skd_data[data][20]_i_9_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\CPU/u_isu/Rsrc1_h1 [28]),
        .O(\skd_data[data][16]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'hFEFEFEFEFECEFEFE)) 
    \skd_data[data][16]_i_12 
       (.I0(\skd_data[data][16]_i_8_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [24]),
        .I5(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][16]_i_12_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFB00FBFF)) 
    \skd_data[data][16]_i_13 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [1]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [9]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][16]_i_13_n_0 ));
  LUT6 #(
    .INIT(64'hF4F4F4F7F7F7F4F7)) 
    \skd_data[data][16]_i_14 
       (.I0(\CPU/u_isu/Src1 [5]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/isu_mul_data[src1] [13]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .I5(\CPU/ifu_isu_data[PC] [13]),
        .O(\skd_data[data][16]_i_14_n_0 ));
  LUT6 #(
    .INIT(64'h0B0B0B0808080B08)) 
    \skd_data[data][16]_i_15 
       (.I0(\CPU/u_isu/Src1 [3]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/isu_mul_data[src1] [11]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .I5(\CPU/ifu_isu_data[PC] [11]),
        .O(\skd_data[data][16]_i_15_n_0 ));
  LUT6 #(
    .INIT(64'hF4F4F4F7F7F7F4F7)) 
    \skd_data[data][16]_i_16 
       (.I0(\CPU/u_isu/Src1 [7]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/isu_mul_data[src1] [15]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .I5(\CPU/ifu_isu_data[PC] [15]),
        .O(\skd_data[data][16]_i_16_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][16]_i_1__0 
       (.I0(\skd_data[data][16]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][16]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][16]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [16]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'h0F000FFF55335533)) 
    \skd_data[data][16]_i_2 
       (.I0(\skd_data[data][16]_i_5_n_0 ),
        .I1(\skd_data[data][17]_i_6_n_0 ),
        .I2(\skd_data[data][17]_i_5_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][16]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][16]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][16]_i_2__0 
       (.I0(base_ram_data_IBUF[16]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[16]));
  LUT6 #(
    .INIT(64'hFF5D555DAA595559)) 
    \skd_data[data][16]_i_3 
       (.I0(\skd_data[data][16]_i_7_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [16]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\CPU/ifu_isu_data[PC] [16]),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][16]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][16]_i_4 
       (.I0(\CPU/u_isu/res04_in [16]),
        .I1(\skd_data[data][16]_i_8_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][16]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [16]),
        .O(\skd_data[data][16]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][16]_i_5 
       (.I0(\skd_data[data][16]_i_9_n_0 ),
        .I1(\skd_data[data][16]_i_10_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][16]_i_11_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][16]_i_12_n_0 ),
        .O(\skd_data[data][16]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hA0AFA0AFCFCFC0C0)) 
    \skd_data[data][16]_i_6 
       (.I0(\skd_data[data][16]_i_13_n_0 ),
        .I1(\skd_data[data][16]_i_14_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][16]_i_15_n_0 ),
        .I4(\skd_data[data][16]_i_16_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][16]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][16]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [16]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [14]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\skd_data[data][16]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][16]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [16]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [16]),
        .O(\skd_data[data][16]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hFEFEFEFEFECEFEFE)) 
    \skd_data[data][16]_i_9 
       (.I0(\skd_data[data][22]_i_8_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [30]),
        .I5(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][16]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][17]_i_1 
       (.I0(base_ram_rdat[17]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [17]));
  LUT6 #(
    .INIT(64'hF4F4F4F7F7F7F4F7)) 
    \skd_data[data][17]_i_10 
       (.I0(\CPU/u_isu/Src1 [6]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/isu_mul_data[src1] [14]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .I5(\CPU/ifu_isu_data[PC] [14]),
        .O(\skd_data[data][17]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFF1D001DFF)) 
    \skd_data[data][17]_i_11 
       (.I0(\CPU/isu_mul_data[src1] [4]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/ifu_isu_data[PC] [4]),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [12]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][17]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hCFCF7744)) 
    \skd_data[data][17]_i_12 
       (.I0(\CPU/u_isu/Src1 [8]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [0]),
        .I3(\skd_data[data][16]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][17]_i_12_n_0 ));
  LUT6 #(
    .INIT(64'hFBFBFBFBFBABFBFB)) 
    \skd_data[data][17]_i_13 
       (.I0(\skd_data[data][4]_i_7_n_0 ),
        .I1(\CPU/u_isu/Src1 [21]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [29]),
        .I5(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][17]_i_13_n_0 ));
  LUT6 #(
    .INIT(64'hFEFEFEFEFECEFEFE)) 
    \skd_data[data][17]_i_14 
       (.I0(\skd_data[data][17]_i_8_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [25]),
        .I5(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][17]_i_14_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][17]_i_1__0 
       (.I0(\skd_data[data][17]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][17]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][17]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [17]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][17]_i_2 
       (.I0(\skd_data[data][18]_i_5_n_0 ),
        .I1(\skd_data[data][17]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][17]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][18]_i_6_n_0 ),
        .O(\skd_data[data][17]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][17]_i_2__0 
       (.I0(base_ram_data_IBUF[17]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[17]));
  LUT6 #(
    .INIT(64'h00000000FC0CABFB)) 
    \skd_data[data][17]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/isu_mul_data[src1] [17]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [17]),
        .I4(\skd_data[data][17]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][17]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][17]_i_4 
       (.I0(\CPU/u_isu/res04_in [17]),
        .I1(\skd_data[data][17]_i_8_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][17]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [17]),
        .O(\skd_data[data][17]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][17]_i_5 
       (.I0(\skd_data[data][17]_i_9_n_0 ),
        .I1(\skd_data[data][17]_i_10_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][17]_i_11_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][17]_i_12_n_0 ),
        .O(\skd_data[data][17]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    \skd_data[data][17]_i_6 
       (.I0(\skd_data[data][19]_i_12_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][17]_i_13_n_0 ),
        .I3(\skd_data[data][2]_i_7_n_0 ),
        .I4(\skd_data[data][17]_i_14_n_0 ),
        .O(\skd_data[data][17]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][17]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [17]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [15]),
        .O(\skd_data[data][17]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][17]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [17]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [17]),
        .O(\skd_data[data][17]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFF1D001DFF)) 
    \skd_data[data][17]_i_9 
       (.I0(\CPU/isu_mul_data[src1] [2]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/ifu_isu_data[PC] [2]),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [10]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][17]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][18]_i_1 
       (.I0(base_ram_rdat[18]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [18]));
  LUT6 #(
    .INIT(64'hF7F4F7F4FFFF0000)) 
    \skd_data[data][18]_i_10 
       (.I0(\CPU/u_isu/Src1 [3]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][11]_i_8_n_0 ),
        .I4(\skd_data[data][16]_i_16_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][18]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'hCEFEFFFFCEFE0000)) 
    \skd_data[data][18]_i_11 
       (.I0(\skd_data[data][22]_i_8_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [30]),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][16]_i_10_n_0 ),
        .O(\skd_data[data][18]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][18]_i_1__0 
       (.I0(\skd_data[data][18]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][18]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][18]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [18]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][18]_i_2 
       (.I0(\skd_data[data][19]_i_5_n_0 ),
        .I1(\skd_data[data][18]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][18]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][19]_i_6_n_0 ),
        .O(\skd_data[data][18]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][18]_i_2__0 
       (.I0(base_ram_data_IBUF[18]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[18]));
  LUT6 #(
    .INIT(64'h00000000F303AEFE)) 
    \skd_data[data][18]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][18]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\skd_data[data][18]_i_8_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][18]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][18]_i_4 
       (.I0(\CPU/u_isu/res04_in [18]),
        .I1(\skd_data[data][18]_i_9_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][18]_i_8_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [18]),
        .O(\skd_data[data][18]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][18]_i_5 
       (.I0(\skd_data[data][18]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][20]_i_10_n_0 ),
        .O(\skd_data[data][18]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][18]_i_6 
       (.I0(\skd_data[data][20]_i_11_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][18]_i_11_n_0 ),
        .O(\skd_data[data][18]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h00000001FFFFFFFF)) 
    \skd_data[data][18]_i_7 
       (.I0(\CPU/ifu_isu_data[inst] [8]),
        .I1(\CPU/ifu_isu_data[inst] [7]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/ifu_isu_data[inst] [9]),
        .I5(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(\skd_data[data][18]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][18]_i_8 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [18]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [16]),
        .O(\skd_data[data][18]_i_8_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][18]_i_9 
       (.I0(\CPU/ifu_isu_data[PC] [18]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(\skd_data[data][18]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][19]_i_1 
       (.I0(base_ram_rdat[19]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [19]));
  LUT6 #(
    .INIT(64'hFF47FFFFFF470000)) 
    \skd_data[data][19]_i_11 
       (.I0(\CPU/u_isu/Src1 [4]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [12]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][17]_i_12_n_0 ),
        .O(\skd_data[data][19]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'hBBBBBBB8BB88BBB8)) 
    \skd_data[data][19]_i_12 
       (.I0(\skd_data[data][19]_i_26_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][19]_i_9_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\skd_data[data][27]_i_8_n_0 ),
        .O(\skd_data[data][19]_i_12_n_0 ));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][19]_i_13 
       (.I0(\CPU/u_isu/Rsrc1_h1 [16]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [16]),
        .O(\skd_data[data][19]_i_13_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][19]_i_14 
       (.I0(\skd_data[data][19]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [19]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [19]),
        .O(\skd_data[data][19]_i_14_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][19]_i_15 
       (.I0(\skd_data[data][18]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [18]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [18]),
        .O(\skd_data[data][19]_i_15_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][19]_i_16 
       (.I0(\skd_data[data][17]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [17]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [17]),
        .O(\skd_data[data][19]_i_16_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][19]_i_17 
       (.I0(\skd_data[data][16]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [16]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [16]),
        .O(\skd_data[data][19]_i_17_n_0 ));
  LUT6 #(
    .INIT(64'h00F800F8FFF800F8)) 
    \skd_data[data][19]_i_18 
       (.I0(\skd_data[data][30]_i_17_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [17]),
        .I2(\skd_data[data][30]_i_16_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/u_isu/redirect_flush4 [19]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\skd_data[data][19]_i_18_n_0 ));
  LUT6 #(
    .INIT(64'h00F800F8FFF800F8)) 
    \skd_data[data][19]_i_19 
       (.I0(\CPU/ifu_isu_data[inst] [16]),
        .I1(\skd_data[data][30]_i_17_n_0 ),
        .I2(\skd_data[data][30]_i_16_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/u_isu/redirect_flush4 [18]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\skd_data[data][19]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][19]_i_1__0 
       (.I0(\skd_data[data][19]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][19]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][19]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [19]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][19]_i_2 
       (.I0(\skd_data[data][20]_i_5_n_0 ),
        .I1(\skd_data[data][19]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][19]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][20]_i_6_n_0 ),
        .O(\skd_data[data][19]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h00F800F8FFF800F8)) 
    \skd_data[data][19]_i_20 
       (.I0(\CPU/ifu_isu_data[inst] [15]),
        .I1(\skd_data[data][30]_i_17_n_0 ),
        .I2(\skd_data[data][30]_i_16_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/u_isu/redirect_flush4 [17]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\skd_data[data][19]_i_20_n_0 ));
  LUT4 #(
    .INIT(16'hF202)) 
    \skd_data[data][19]_i_21 
       (.I0(\CPU/u_isu/Rsrc1_h1 [16]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [16]),
        .O(\CPU/u_isu/Src1 [16]));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][19]_i_22 
       (.I0(\CPU/u_isu/Rsrc1_h1 [19]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [19]),
        .I4(\skd_data[data][19]_i_7_n_0 ),
        .O(\skd_data[data][19]_i_22_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][19]_i_23 
       (.I0(\CPU/u_isu/Rsrc1_h1 [18]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [18]),
        .I4(\skd_data[data][18]_i_8_n_0 ),
        .O(\skd_data[data][19]_i_23_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][19]_i_24 
       (.I0(\CPU/u_isu/Rsrc1_h1 [17]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [17]),
        .I4(\skd_data[data][17]_i_7_n_0 ),
        .O(\skd_data[data][19]_i_24_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][19]_i_25 
       (.I0(\CPU/u_isu/Rsrc1_h1 [16]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [16]),
        .I4(\skd_data[data][16]_i_7_n_0 ),
        .O(\skd_data[data][19]_i_25_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFF4F7)) 
    \skd_data[data][19]_i_26 
       (.I0(\CPU/u_isu/Rsrc1_h1 [31]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [23]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][19]_i_26_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][19]_i_2__0 
       (.I0(base_ram_data_IBUF[19]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[19]));
  LUT6 #(
    .INIT(64'h00000000FC0CABFB)) 
    \skd_data[data][19]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/isu_mul_data[src1] [19]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [19]),
        .I4(\skd_data[data][19]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][19]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][19]_i_4 
       (.I0(\CPU/u_isu/res04_in [19]),
        .I1(\skd_data[data][19]_i_9_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][19]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [19]),
        .O(\skd_data[data][19]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][19]_i_5 
       (.I0(\skd_data[data][19]_i_11_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][21]_i_9_n_0 ),
        .O(\skd_data[data][19]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][19]_i_6 
       (.I0(\skd_data[data][21]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][19]_i_12_n_0 ),
        .O(\skd_data[data][19]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][19]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [19]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [17]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\skd_data[data][19]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][19]_i_9 
       (.I0(\CPU/ifu_isu_data[PC] [19]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [19]),
        .O(\skd_data[data][19]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][1]_i_1__0 
       (.I0(base_ram_data_IBUF[1]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[25]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][1]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [1]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h44EE44EE444EEE4E)) 
    \skd_data[data][1]_i_1_comp 
       (.I0(\CPU/isu_bse_req_data[wen] ),
        .I1(\skd_data[data][1]_i_4_n_0 ),
        .I2(\skd_data[data][2]_i_5_n_0 ),
        .I3(\skd_data[data][1]_i_2_n_0 ),
        .I4(\skd_data[data][1]_i_5_n_0 ),
        .I5(\skd_data[data][1]_i_2_n_0_repN ),
        .O(\CPU/isu_alu_data[data] [1]));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][1]_i_2__0 
       (.I0(base_ram_data_IBUF[1]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[17]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[9]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][1]_i_2__0_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT2 #(
    .INIT(4'hD)) 
    \skd_data[data][1]_i_2_comp 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][1]_i_2_n_0_repN ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hA8FD88DD287D085D)) 
    \skd_data[data][1]_i_2_comp_1 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][31]_i_9_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][1]_i_3_n_0 ),
        .I4(\skd_data[data][1]_i_6_n_0 ),
        .I5(\skd_data[data][2]_i_6_n_0 ),
        .O(\skd_data[data][1]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hCCCCCBCC)) 
    \skd_data[data][1]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [1]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][1]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][1]_i_4 
       (.I0(\CPU/u_isu/Src1 [1]),
        .I1(\CPU/u_isu/res04_in [1]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][30]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [1]),
        .O(\skd_data[data][1]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][1]_i_5 
       (.I0(\skd_data[data][7]_i_12_n_0 ),
        .I1(\skd_data[data][3]_i_11_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][5]_i_9_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][1]_i_8_n_0 ),
        .O(\skd_data[data][1]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFFEF)) 
    \skd_data[data][1]_i_6 
       (.I0(\skd_data[data][30]_i_7_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [0]),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][1]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][1]_i_7 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [1]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [1]));
  LUT6 #(
    .INIT(64'h5F5030305F503F3F)) 
    \skd_data[data][1]_i_8 
       (.I0(\CPU/u_isu/Src1 [25]),
        .I1(\CPU/u_isu/Src1 [9]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][17]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [1]),
        .O(\skd_data[data][1]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][20]_i_1 
       (.I0(base_ram_rdat[20]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [20]));
  LUT6 #(
    .INIT(64'hF7F4FFFFF7F40000)) 
    \skd_data[data][20]_i_10 
       (.I0(\CPU/u_isu/Src1 [5]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][13]_i_8_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][20]_i_12_n_0 ),
        .O(\skd_data[data][20]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFF74FFCCFF74)) 
    \skd_data[data][20]_i_11 
       (.I0(\CPU/u_isu/Src1 [24]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][20]_i_9_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\skd_data[data][28]_i_8_n_0 ),
        .O(\skd_data[data][20]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hCFCF7744)) 
    \skd_data[data][20]_i_12 
       (.I0(\CPU/u_isu/Src1 [9]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [1]),
        .I3(\skd_data[data][17]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][20]_i_12_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][20]_i_1__0 
       (.I0(\skd_data[data][20]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][20]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][20]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [20]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][20]_i_2 
       (.I0(\skd_data[data][21]_i_5_n_0 ),
        .I1(\skd_data[data][20]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][20]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][21]_i_6_n_0 ),
        .O(\skd_data[data][20]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][20]_i_2__0 
       (.I0(base_ram_data_IBUF[20]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[20]));
  LUT6 #(
    .INIT(64'h00000000F303AEFE)) 
    \skd_data[data][20]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][20]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [20]),
        .I4(\skd_data[data][20]_i_8_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][20]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][20]_i_4 
       (.I0(\CPU/u_isu/res04_in [20]),
        .I1(\skd_data[data][20]_i_9_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][20]_i_8_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [20]),
        .O(\skd_data[data][20]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][20]_i_5 
       (.I0(\skd_data[data][20]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][22]_i_9_n_0 ),
        .O(\skd_data[data][20]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][20]_i_6 
       (.I0(\skd_data[data][22]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][20]_i_11_n_0 ),
        .O(\skd_data[data][20]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h00000001FFFFFFFF)) 
    \skd_data[data][20]_i_7 
       (.I0(\CPU/ifu_isu_data[inst] [8]),
        .I1(\CPU/ifu_isu_data[inst] [7]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [5]),
        .I4(\CPU/ifu_isu_data[inst] [9]),
        .I5(\CPU/u_isu/Rsrc1_h1 [20]),
        .O(\skd_data[data][20]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][20]_i_8 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [20]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [18]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\skd_data[data][20]_i_8_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'h7477)) 
    \skd_data[data][20]_i_9 
       (.I0(\CPU/ifu_isu_data[PC] [20]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [20]),
        .O(\skd_data[data][20]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][21]_i_1 
       (.I0(base_ram_rdat[21]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [21]));
  LUT6 #(
    .INIT(64'hFCFCF4F7FFFFF4F7)) 
    \skd_data[data][21]_i_10 
       (.I0(\CPU/u_isu/Src1 [25]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [21]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [29]),
        .O(\skd_data[data][21]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][21]_i_1__0 
       (.I0(\skd_data[data][21]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][21]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][21]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [21]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][21]_i_2 
       (.I0(\skd_data[data][22]_i_5_n_0 ),
        .I1(\skd_data[data][21]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][21]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][22]_i_6_n_0 ),
        .O(\skd_data[data][21]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][21]_i_2__0 
       (.I0(base_ram_data_IBUF[21]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[21]));
  LUT4 #(
    .INIT(16'h00E3)) 
    \skd_data[data][21]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][21]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [21]),
        .I3(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][21]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0FCFA0AF00C0)) 
    \skd_data[data][21]_i_4 
       (.I0(\CPU/u_isu/res04_in [21]),
        .I1(\CPU/u_isu/Src1 [21]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][21]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [21]),
        .O(\skd_data[data][21]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][21]_i_5 
       (.I0(\skd_data[data][21]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][23]_i_11_n_0 ),
        .O(\skd_data[data][21]_i_5_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][21]_i_6 
       (.I0(\skd_data[data][23]_i_12_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][21]_i_10_n_0 ),
        .O(\skd_data[data][21]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][21]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [21]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [19]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\skd_data[data][21]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][21]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [21]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [21]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [21]));
  LUT6 #(
    .INIT(64'hF7F4FFFFF7F40000)) 
    \skd_data[data][21]_i_9 
       (.I0(\CPU/u_isu/Src1 [6]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][14]_i_8_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][25]_i_9_n_0 ),
        .O(\skd_data[data][21]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][22]_i_1 
       (.I0(base_ram_rdat[22]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [22]));
  LUT6 #(
    .INIT(64'hFFCCFFB8FFFFFFB8)) 
    \skd_data[data][22]_i_10 
       (.I0(\skd_data[data][26]_i_8_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][22]_i_8_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [30]),
        .O(\skd_data[data][22]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][22]_i_1__0 
       (.I0(\skd_data[data][22]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][22]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][22]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [22]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][22]_i_2 
       (.I0(\skd_data[data][23]_i_5_n_0 ),
        .I1(\skd_data[data][22]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][22]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][23]_i_6_n_0 ),
        .O(\skd_data[data][22]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][22]_i_2__0 
       (.I0(base_ram_data_IBUF[22]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[22]));
  LUT6 #(
    .INIT(64'h00000000FC0CABFB)) 
    \skd_data[data][22]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/isu_mul_data[src1] [22]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [22]),
        .I4(\skd_data[data][22]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\skd_data[data][22]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hA0AF0F3FA0AF0030)) 
    \skd_data[data][22]_i_4 
       (.I0(\CPU/u_isu/res04_in [22]),
        .I1(\skd_data[data][22]_i_8_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][22]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [22]),
        .O(\skd_data[data][22]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][22]_i_5 
       (.I0(\skd_data[data][22]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][24]_i_9_n_0 ),
        .O(\skd_data[data][22]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][22]_i_6 
       (.I0(\skd_data[data][24]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][22]_i_10_n_0 ),
        .O(\skd_data[data][22]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][22]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [22]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [20]),
        .O(\skd_data[data][22]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'hCFCFCF55CFCF5555)) 
    \skd_data[data][22]_i_8_comp 
       (.I0(\CPU/ifu_isu_data[PC] [22]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [22]),
        .I3(req_src_i_11_n_0),
        .I4(\skd_data[rd][4]_i_4_n_0 ),
        .I5(\skd_data[data][31]_i_13_n_0_repN ),
        .O(\skd_data[data][22]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hF7F4FFFFF7F40000)) 
    \skd_data[data][22]_i_9 
       (.I0(\CPU/u_isu/Src1 [7]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][15]_i_9_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][26]_i_9_n_0 ),
        .O(\skd_data[data][22]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][23]_i_1 
       (.I0(base_ram_rdat[23]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [23]));
  LUT6 #(
    .INIT(64'hBFB0FFFFBFB00000)) 
    \skd_data[data][23]_i_11 
       (.I0(\skd_data[data][4]_i_7_n_0 ),
        .I1(\CPU/u_isu/Src1 [8]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][23]_i_27_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][27]_i_11_n_0 ),
        .O(\skd_data[data][23]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFCF88CFBB)) 
    \skd_data[data][23]_i_12 
       (.I0(\skd_data[data][27]_i_8_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_17_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [23]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_12_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][23]_i_13 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [23]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][23]_i_13_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][23]_i_14 
       (.I0(\CPU/ifu_isu_data[PC] [21]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [21]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][23]_i_14_n_0 ));
  LUT4 #(
    .INIT(16'hAA9A)) 
    \skd_data[data][23]_i_15 
       (.I0(\skd_data[data][23]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [23]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][23]_i_15_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][23]_i_16 
       (.I0(\skd_data[data][22]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [22]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [22]),
        .O(\skd_data[data][23]_i_16_n_0 ));
  LUT5 #(
    .INIT(32'h6A6A656A)) 
    \skd_data[data][23]_i_17 
       (.I0(\skd_data[data][21]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [21]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [21]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][23]_i_17_n_0 ));
  LUT5 #(
    .INIT(32'h6A656A6A)) 
    \skd_data[data][23]_i_18 
       (.I0(\skd_data[data][20]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [20]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [20]),
        .O(\skd_data[data][23]_i_18_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][23]_i_19 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [23]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][23]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'hF4FFF400)) 
    \skd_data[data][23]_i_1__0 
       (.I0(\skd_data[data][23]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][23]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][23]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [23]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][23]_i_2 
       (.I0(\skd_data[data][24]_i_6_n_0 ),
        .I1(\skd_data[data][23]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][23]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][24]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h00F800F8FFF800F8)) 
    \skd_data[data][23]_i_20 
       (.I0(\CPU/ifu_isu_data[inst] [20]),
        .I1(\skd_data[data][30]_i_17_n_0 ),
        .I2(\skd_data[data][30]_i_16_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/u_isu/redirect_flush4 [22]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\skd_data[data][23]_i_20_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][23]_i_21 
       (.I0(\CPU/ifu_isu_data[PC] [21]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [21]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][23]_i_21_n_0 ));
  LUT6 #(
    .INIT(64'h00F800F8FFF800F8)) 
    \skd_data[data][23]_i_22 
       (.I0(\skd_data[data][30]_i_17_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [18]),
        .I2(\skd_data[data][30]_i_16_n_0 ),
        .I3(\skd_data[rd][4]_i_4_n_0 ),
        .I4(\CPU/u_isu/redirect_flush4 [20]),
        .I5(\req_wdata[15]_i_2_n_0 ),
        .O(\skd_data[data][23]_i_22_n_0 ));
  LUT4 #(
    .INIT(16'h04FB)) 
    \skd_data[data][23]_i_23 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [23]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][23]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_23_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][23]_i_24 
       (.I0(\CPU/u_isu/Rsrc1_h1 [22]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [22]),
        .I4(\skd_data[data][22]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_24_n_0 ));
  LUT5 #(
    .INIT(32'hF4040BFB)) 
    \skd_data[data][23]_i_25 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [21]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [21]),
        .I4(\skd_data[data][21]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_25_n_0 ));
  LUT5 #(
    .INIT(32'hF2020DFD)) 
    \skd_data[data][23]_i_26 
       (.I0(\CPU/u_isu/Rsrc1_h1 [20]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [20]),
        .I4(\skd_data[data][20]_i_8_n_0 ),
        .O(\skd_data[data][23]_i_26_n_0 ));
  LUT6 #(
    .INIT(64'hFFF5FFF53F303F3F)) 
    \skd_data[data][23]_i_27 
       (.I0(\CPU/u_isu/Rsrc1_h1 [0]),
        .I1(\CPU/ifu_isu_data[PC] [16]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [16]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_27_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][23]_i_2__0 
       (.I0(base_ram_data_IBUF[23]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[23]));
  LUT6 #(
    .INIT(64'h1111151111111411)) 
    \skd_data[data][23]_i_3 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\skd_data[data][23]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [23]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][23]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hC0CF0FAFC0CF00A0)) 
    \skd_data[data][23]_i_4 
       (.I0(\CPU/u_isu/Src1 [23]),
        .I1(\CPU/u_isu/res04_in [23]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][23]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [23]),
        .O(\skd_data[data][23]_i_4_n_0 ));
  LUT5 #(
    .INIT(32'hFF00B8B8)) 
    \skd_data[data][23]_i_5 
       (.I0(\skd_data[data][25]_i_9_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][29]_i_9_n_0 ),
        .I3(\skd_data[data][23]_i_11_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][23]_i_5_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][23]_i_6 
       (.I0(\skd_data[data][25]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][23]_i_12_n_0 ),
        .O(\skd_data[data][23]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hB0B0B0BFB0BFB0BF)) 
    \skd_data[data][23]_i_7 
       (.I0(\req_wdata[15]_i_2_n_0 ),
        .I1(\CPU/u_isu/redirect_flush4 [23]),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [21]),
        .I5(\skd_data[data][30]_i_17_n_0 ),
        .O(\skd_data[data][23]_i_7_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][23]_i_8 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [23]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [23]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][24]_i_1 
       (.I0(base_ram_rdat[24]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [24]));
  LUT5 #(
    .INIT(32'hFFF8FFFB)) 
    \skd_data[data][24]_i_10 
       (.I0(\skd_data[data][28]_i_8_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [24]),
        .O(\skd_data[data][24]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'hFFF5FFF53F303F3F)) 
    \skd_data[data][24]_i_11 
       (.I0(\CPU/u_isu/Rsrc1_h1 [1]),
        .I1(\CPU/ifu_isu_data[PC] [17]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [17]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][24]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'h1DFF1D00)) 
    \skd_data[data][24]_i_1__0 
       (.I0(\skd_data[data][24]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][24]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][24]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [24]));
  LUT5 #(
    .INIT(32'h33333433)) 
    \skd_data[data][24]_i_2 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][24]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [24]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][24]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][24]_i_2__0 
       (.I0(base_ram_data_IBUF[24]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[24]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][24]_i_3 
       (.I0(\skd_data[data][25]_i_6_n_0 ),
        .I1(\skd_data[data][24]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][24]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][25]_i_7_n_0 ),
        .O(\skd_data[data][24]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][24]_i_4 
       (.I0(\CPU/u_isu/Src1 [24]),
        .I1(\CPU/u_isu/res04_in [24]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][24]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [24]),
        .O(\skd_data[data][24]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][24]_i_5 
       (.I0(\CPU/u_isu/redirect_flush4 [24]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\CPU/ifu_isu_data[inst] [22]),
        .O(\skd_data[data][24]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hFF00B8B8)) 
    \skd_data[data][24]_i_6 
       (.I0(\skd_data[data][26]_i_9_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][30]_i_15_n_0 ),
        .I3(\skd_data[data][24]_i_9_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][24]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][24]_i_7 
       (.I0(\skd_data[data][26]_i_10_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][24]_i_10_n_0 ),
        .O(\skd_data[data][24]_i_7_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][24]_i_8 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [24]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [24]));
  LUT6 #(
    .INIT(64'hBFB0FFFFBFB00000)) 
    \skd_data[data][24]_i_9 
       (.I0(\skd_data[data][4]_i_7_n_0 ),
        .I1(\CPU/u_isu/Src1 [9]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][24]_i_11_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][28]_i_9_n_0 ),
        .O(\skd_data[data][24]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][25]_i_1 
       (.I0(base_ram_rdat[25]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [25]));
  LUT5 #(
    .INIT(32'hFFF4FFF7)) 
    \skd_data[data][25]_i_10 
       (.I0(\CPU/u_isu/Src1 [29]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [25]),
        .O(\skd_data[data][25]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'h1DFF1D00)) 
    \skd_data[data][25]_i_1__0 
       (.I0(\skd_data[data][25]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][25]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][25]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [25]));
  LUT5 #(
    .INIT(32'h33333433)) 
    \skd_data[data][25]_i_2 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][25]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [25]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][25]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][25]_i_2__0 
       (.I0(base_ram_data_IBUF[25]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[25]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][25]_i_3 
       (.I0(\skd_data[data][26]_i_5_n_0 ),
        .I1(\skd_data[data][25]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][25]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][26]_i_6_n_0 ),
        .O(\skd_data[data][25]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][25]_i_4 
       (.I0(\CPU/u_isu/Src1 [25]),
        .I1(\CPU/u_isu/res04_in [25]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][25]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [25]),
        .O(\skd_data[data][25]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][25]_i_5 
       (.I0(\CPU/u_isu/redirect_flush4 [25]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\CPU/ifu_isu_data[inst] [23]),
        .O(\skd_data[data][25]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hB8B8B8B8FF33CC00)) 
    \skd_data[data][25]_i_6 
       (.I0(\skd_data[data][25]_i_9_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][29]_i_9_n_0 ),
        .I3(\skd_data[data][27]_i_11_n_0 ),
        .I4(\skd_data[data][31]_i_24_n_0 ),
        .I5(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][25]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][25]_i_7 
       (.I0(\skd_data[data][27]_i_12_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][25]_i_10_n_0 ),
        .O(\skd_data[data][25]_i_7_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][25]_i_8 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [25]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [25]));
  LUT5 #(
    .INIT(32'hCFCF7744)) 
    \skd_data[data][25]_i_9 
       (.I0(\CPU/u_isu/Src1 [10]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [2]),
        .I3(\skd_data[data][18]_i_9_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][25]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][26]_i_1 
       (.I0(base_ram_rdat[26]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [26]));
  LUT5 #(
    .INIT(32'hFFFFF7F4)) 
    \skd_data[data][26]_i_10 
       (.I0(\CPU/u_isu/Src1 [30]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][26]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][26]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'h53FF5300)) 
    \skd_data[data][26]_i_1__0 
       (.I0(\skd_data[data][26]_i_2_n_0 ),
        .I1(\skd_data[data][26]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][26]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [26]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][26]_i_2 
       (.I0(\skd_data[data][27]_i_6_n_0 ),
        .I1(\skd_data[data][26]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][26]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][27]_i_7_n_0 ),
        .O(\skd_data[data][26]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][26]_i_2__0 
       (.I0(base_ram_data_IBUF[26]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[26]));
  LUT5 #(
    .INIT(32'h43444343)) 
    \skd_data[data][26]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][26]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [26]),
        .O(\skd_data[data][26]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC05F0FCFC05000)) 
    \skd_data[data][26]_i_4 
       (.I0(\skd_data[data][26]_i_8_n_0 ),
        .I1(\CPU/u_isu/res04_in [26]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][26]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [26]),
        .O(\skd_data[data][26]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hB8B8B8B8FF33CC00)) 
    \skd_data[data][26]_i_5 
       (.I0(\skd_data[data][26]_i_9_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][30]_i_15_n_0 ),
        .I3(\skd_data[data][28]_i_9_n_0 ),
        .I4(\skd_data[data][31]_i_20_n_0 ),
        .I5(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][26]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFFEFFFFFFFE0000)) 
    \skd_data[data][26]_i_6 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][28]_i_8_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .I5(\skd_data[data][26]_i_10_n_0 ),
        .O(\skd_data[data][26]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][26]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [26]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\CPU/ifu_isu_data[inst] [24]),
        .O(\skd_data[data][26]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'h45)) 
    \skd_data[data][26]_i_8 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [26]),
        .O(\skd_data[data][26]_i_8_n_0 ));
  LUT5 #(
    .INIT(32'hCFCFBB88)) 
    \skd_data[data][26]_i_9 
       (.I0(\skd_data[data][11]_i_8_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [3]),
        .I3(\skd_data[data][19]_i_9_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][26]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][27]_i_1 
       (.I0(base_ram_rdat[27]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [27]));
  LUT5 #(
    .INIT(32'hCC74FF74)) 
    \skd_data[data][27]_i_11 
       (.I0(\CPU/u_isu/Src1 [12]),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][20]_i_9_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [4]),
        .O(\skd_data[data][27]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFF7F4)) 
    \skd_data[data][27]_i_12 
       (.I0(\skd_data[data][31]_i_17_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][27]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][27]_i_12_n_0 ));
  LUT3 #(
    .INIT(8'hF2)) 
    \skd_data[data][27]_i_13 
       (.I0(\CPU/u_isu/Rsrc1_h1 [27]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [27]));
  LUT3 #(
    .INIT(8'hF2)) 
    \skd_data[data][27]_i_14 
       (.I0(\CPU/u_isu/Rsrc1_h1 [26]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [26]));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][27]_i_15 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [25]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][27]_i_15_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][27]_i_16 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [24]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][27]_i_16_n_0 ));
  LUT4 #(
    .INIT(16'h9A99)) 
    \skd_data[data][27]_i_17 
       (.I0(\skd_data[data][27]_i_5_n_0 ),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [27]),
        .O(\skd_data[data][27]_i_17_n_0 ));
  LUT4 #(
    .INIT(16'h9A99)) 
    \skd_data[data][27]_i_18 
       (.I0(\skd_data[data][26]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [26]),
        .O(\skd_data[data][27]_i_18_n_0 ));
  LUT4 #(
    .INIT(16'h5565)) 
    \skd_data[data][27]_i_19 
       (.I0(\skd_data[data][25]_i_5_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [25]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][27]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'h1DFF1D00)) 
    \skd_data[data][27]_i_1__0 
       (.I0(\skd_data[data][27]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][27]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][27]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [27]));
  LUT5 #(
    .INIT(32'h43444343)) 
    \skd_data[data][27]_i_2 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][27]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [27]),
        .O(\skd_data[data][27]_i_2_n_0 ));
  LUT4 #(
    .INIT(16'h5565)) 
    \skd_data[data][27]_i_20 
       (.I0(\skd_data[data][24]_i_5_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [24]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][27]_i_20_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][27]_i_21 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [25]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][27]_i_21_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][27]_i_22 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [24]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][27]_i_22_n_0 ));
  LUT4 #(
    .INIT(16'h0DF2)) 
    \skd_data[data][27]_i_23 
       (.I0(\CPU/u_isu/Rsrc1_h1 [27]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][27]_i_5_n_0 ),
        .O(\skd_data[data][27]_i_23_n_0 ));
  LUT4 #(
    .INIT(16'h0DF2)) 
    \skd_data[data][27]_i_24 
       (.I0(\CPU/u_isu/Rsrc1_h1 [26]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][26]_i_7_n_0 ),
        .O(\skd_data[data][27]_i_24_n_0 ));
  LUT4 #(
    .INIT(16'hFB04)) 
    \skd_data[data][27]_i_25 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [25]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][25]_i_5_n_0 ),
        .O(\skd_data[data][27]_i_25_n_0 ));
  LUT4 #(
    .INIT(16'hFB04)) 
    \skd_data[data][27]_i_26 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [24]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][24]_i_5_n_0 ),
        .O(\skd_data[data][27]_i_26_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][27]_i_2__0 
       (.I0(base_ram_data_IBUF[27]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[27]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][27]_i_3 
       (.I0(\skd_data[data][28]_i_6_n_0 ),
        .I1(\skd_data[data][27]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][27]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][28]_i_5_n_0 ),
        .O(\skd_data[data][27]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC05F0FCFC05000)) 
    \skd_data[data][27]_i_4 
       (.I0(\skd_data[data][27]_i_8_n_0 ),
        .I1(\CPU/u_isu/res04_in [27]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][27]_i_5_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [27]),
        .O(\skd_data[data][27]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][27]_i_5 
       (.I0(\CPU/u_isu/redirect_flush4 [27]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [5]),
        .O(\skd_data[data][27]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFF33CC00B8B8B8B8)) 
    \skd_data[data][27]_i_6 
       (.I0(\skd_data[data][29]_i_9_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_27_n_0 ),
        .I3(\skd_data[data][27]_i_11_n_0 ),
        .I4(\skd_data[data][31]_i_24_n_0 ),
        .I5(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][27]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'hFFFBFFFFFFFB0000)) 
    \skd_data[data][27]_i_7 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\CPU/u_isu/Src1 [29]),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .I5(\skd_data[data][27]_i_12_n_0 ),
        .O(\skd_data[data][27]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT3 #(
    .INIT(8'h45)) 
    \skd_data[data][27]_i_8 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [27]),
        .O(\skd_data[data][27]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][28]_i_1 
       (.I0(base_ram_rdat[28]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [28]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][28]_i_1__0 
       (.I0(\skd_data[data][28]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][28]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][28]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [28]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT3 #(
    .INIT(8'h8B)) 
    \skd_data[data][28]_i_1__0_comp 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [28]),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[wen] ),
        .O(\CPU/isu_alu_data[data][28]_repN ));
  LUT6 #(
    .INIT(64'h00530F53F053FF53)) 
    \skd_data[data][28]_i_2 
       (.I0(\skd_data[data][28]_i_5_n_0 ),
        .I1(\skd_data[data][29]_i_6_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][31]_i_8_n_0 ),
        .I4(\skd_data[data][28]_i_6_n_0 ),
        .I5(\skd_data[data][29]_i_5_n_0 ),
        .O(\skd_data[data][28]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][28]_i_2__0 
       (.I0(base_ram_data_IBUF[28]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[28]));
  LUT5 #(
    .INIT(32'hBBBBCCBC)) 
    \skd_data[data][28]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][28]_i_7_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [28]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][28]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hCFC05F0FCFC05000)) 
    \skd_data[data][28]_i_4 
       (.I0(\skd_data[data][28]_i_8_n_0 ),
        .I1(\CPU/u_isu/res04_in [28]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][28]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [28]),
        .O(\skd_data[data][28]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFDFDFFFFFFFC)) 
    \skd_data[data][28]_i_5 
       (.I0(\CPU/u_isu/Src1 [30]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\skd_data[data][28]_i_8_n_0 ),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][28]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][28]_i_6 
       (.I0(\skd_data[data][28]_i_9_n_0 ),
        .I1(\skd_data[data][31]_i_20_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][30]_i_15_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_22_n_0 ),
        .O(\skd_data[data][28]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][28]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [28]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [6]),
        .O(\skd_data[data][28]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'h45)) 
    \skd_data[data][28]_i_8 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [28]),
        .O(\skd_data[data][28]_i_8_n_0 ));
  LUT5 #(
    .INIT(32'hCF88CFBB)) 
    \skd_data[data][28]_i_9 
       (.I0(\skd_data[data][13]_i_8_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [5]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [21]),
        .O(\skd_data[data][28]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][29]_i_1 
       (.I0(base_ram_rdat[29]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [29]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][29]_i_1__0 
       (.I0(\skd_data[data][29]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][29]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][29]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [29]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT3 #(
    .INIT(8'h8B)) 
    \skd_data[data][29]_i_1__0_comp 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [29]),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[wen] ),
        .O(\CPU/isu_alu_data[data][29]_repN ));
  LUT6 #(
    .INIT(64'h553355330FFF0F00)) 
    \skd_data[data][29]_i_2 
       (.I0(\skd_data[data][30]_i_8_n_0 ),
        .I1(\skd_data[data][29]_i_5_n_0 ),
        .I2(\skd_data[data][29]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][30]_i_10_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][29]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][29]_i_2__0 
       (.I0(base_ram_data_IBUF[29]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[29]));
  LUT5 #(
    .INIT(32'hCCCCCBCC)) 
    \skd_data[data][29]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][29]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [29]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][29]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][29]_i_4 
       (.I0(\CPU/u_isu/Src1 [29]),
        .I1(\CPU/u_isu/res04_in [29]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][29]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [29]),
        .O(\skd_data[data][29]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][29]_i_5 
       (.I0(\skd_data[data][29]_i_9_n_0 ),
        .I1(\skd_data[data][31]_i_27_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_24_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_25_n_0 ),
        .O(\skd_data[data][29]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFF4F7)) 
    \skd_data[data][29]_i_6 
       (.I0(\skd_data[data][31]_i_17_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][2]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [29]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][29]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][29]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [29]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [7]),
        .O(\skd_data[data][29]_i_7_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][29]_i_8 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [29]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [29]));
  LUT5 #(
    .INIT(32'hCFCFBB88)) 
    \skd_data[data][29]_i_9 
       (.I0(\skd_data[data][14]_i_8_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [6]),
        .I3(\skd_data[data][22]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][29]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][2]_i_1 
       (.I0(\skd_data[data][2]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][2]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][2]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [2]));
  LUT6 #(
    .INIT(64'h5555555554440444)) 
    \skd_data[data][2]_i_10 
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [12]),
        .I2(\CPU/ifu_isu_data[inst] [24]),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/ifu_isu_data[inst] [2]),
        .I5(\CPU/ifu_isu_data[inst] [27]),
        .O(\skd_data[data][2]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][2]_i_1__0 
       (.I0(base_ram_data_IBUF[2]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[26]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][2]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [2]));
  LUT6 #(
    .INIT(64'h0F000FFF55335533)) 
    \skd_data[data][2]_i_2 
       (.I0(\skd_data[data][2]_i_5_n_0 ),
        .I1(\skd_data[data][3]_i_5_n_0 ),
        .I2(\skd_data[data][3]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][2]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][2]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][2]_i_2__0 
       (.I0(base_ram_data_IBUF[2]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[18]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[10]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][2]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][2]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [2]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [2]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][2]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][2]_i_4 
       (.I0(\CPU/u_isu/Src1 [2]),
        .I1(\CPU/u_isu/res04_in [2]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][2]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [2]),
        .O(\skd_data[data][2]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][2]_i_5 
       (.I0(\skd_data[data][8]_i_10_n_0 ),
        .I1(\skd_data[data][4]_i_9_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][6]_i_9_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][2]_i_9_n_0 ),
        .O(\skd_data[data][2]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFFEF)) 
    \skd_data[data][2]_i_6 
       (.I0(\skd_data[data][30]_i_7_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [1]),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][2]_i_6_n_0 ));
  LUT4 #(
    .INIT(16'h2F20)) 
    \skd_data[data][2]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [2]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][2]_i_10_n_0 ),
        .O(\skd_data[data][2]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][2]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [2]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [2]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [2]));
  LUT6 #(
    .INIT(64'hCFC05050CFC05F5F)) 
    \skd_data[data][2]_i_9 
       (.I0(\CPU/u_isu/Src1 [10]),
        .I1(\skd_data[data][26]_i_8_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][18]_i_9_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [2]),
        .O(\skd_data[data][2]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][30]_i_1 
       (.I0(base_ram_rdat[30]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [30]));
  LUT5 #(
    .INIT(32'h00000010)) 
    \skd_data[data][30]_i_10 
       (.I0(\skd_data[data][3]_i_7_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [30]),
        .I3(\skd_data[data][2]_i_7_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][30]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'h2F2F2F202F202F20)) 
    \skd_data[data][30]_i_11 
       (.I0(\CPU/u_isu/redirect_flush4 [30]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][30]_i_16_n_0 ),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [8]),
        .O(\skd_data[data][30]_i_11_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][30]_i_12 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [30]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [30]));
  LUT6 #(
    .INIT(64'h555555553F303F3F)) 
    \skd_data[data][30]_i_13 
       (.I0(\CPU/u_isu/Src1 [6]),
        .I1(\CPU/ifu_isu_data[PC] [22]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\CPU/u_isu/Rsrc1_h1 [22]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][30]_i_13_n_0 ));
  LUT6 #(
    .INIT(64'h000000000000BF80)) 
    \skd_data[data][30]_i_14 
       (.I0(\CPU/ifu_isu_data[inst] [1]),
        .I1(\CPU/ifu_isu_data[inst] [25]),
        .I2(\CPU/ifu_isu_data[inst] [24]),
        .I3(\CPU/ifu_isu_data[inst] [11]),
        .I4(\skd_data[data][30]_i_17_n_0 ),
        .I5(\CPU/ifu_isu_data[inst] [27]),
        .O(\CPU/u_isu/imm [1]));
  LUT5 #(
    .INIT(32'hCF88CFBB)) 
    \skd_data[data][30]_i_15 
       (.I0(\skd_data[data][15]_i_9_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [7]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [23]),
        .O(\skd_data[data][30]_i_15_n_0 ));
  LUT6 #(
    .INIT(64'h0333033300000332)) 
    \skd_data[data][30]_i_16 
       (.I0(\CPU/ifu_isu_data[inst] [26]),
        .I1(\skd_data[data][30]_i_18_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [23]),
        .I3(\CPU/ifu_isu_data[inst] [22]),
        .I4(\CPU/ifu_isu_data[inst] [24]),
        .I5(\CPU/ifu_isu_data[inst] [25]),
        .O(\skd_data[data][30]_i_16_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hAAAAAAAAAAAAAAA8)) 
    \skd_data[data][30]_i_17 
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [22]),
        .I2(\CPU/ifu_isu_data[inst][25]_repN ),
        .I3(\CPU/ifu_isu_data[inst] [23]),
        .I4(\CPU/ifu_isu_data[inst] [26]),
        .I5(\CPU/ifu_isu_data[inst] [24]),
        .O(\skd_data[data][30]_i_17_n_0 ));
  LUT3 #(
    .INIT(8'hFD)) 
    \skd_data[data][30]_i_18 
       (.I0(\CPU/ifu_isu_data[inst] [21]),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [28]),
        .O(\skd_data[data][30]_i_18_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hEFE0FFFFEFE00000)) 
    \skd_data[data][30]_i_1__0 
       (.I0(\skd_data[data][30]_i_2_n_0 ),
        .I1(\skd_data[data][30]_i_3_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][30]_i_4_n_0 ),
        .I4(\CPU/isu_bse_req_data[wen] ),
        .I5(\skd_data[data][30]_i_5_n_0 ),
        .O(\CPU/isu_alu_data[data] [30]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hF1F1000000FF0000)) 
    \skd_data[data][30]_i_2 
       (.I0(\skd_data[data][30]_i_6_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_11_n_0 ),
        .I3(\skd_data[data][30]_i_8_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\skd_data[data][31]_i_9_n_0 ),
        .O(\skd_data[data][30]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][30]_i_2__0 
       (.I0(base_ram_data_IBUF[30]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[30]));
  LUT5 #(
    .INIT(32'h0000F101)) 
    \skd_data[data][30]_i_3 
       (.I0(\skd_data[data][30]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][30]_i_10_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][30]_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hCCCCCBCC)) 
    \skd_data[data][30]_i_4 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][30]_i_11_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [30]),
        .I4(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][30]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][30]_i_5 
       (.I0(\CPU/u_isu/Src1 [30]),
        .I1(\CPU/u_isu/res04_in [30]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][30]_i_11_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [30]),
        .O(\skd_data[data][30]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hB8BBB8BBB888B8BB)) 
    \skd_data[data][30]_i_6 
       (.I0(\skd_data[data][31]_i_27_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][30]_i_13_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][14]_i_8_n_0 ),
        .O(\skd_data[data][30]_i_6_n_0 ));
  LUT4 #(
    .INIT(16'h2F20)) 
    \skd_data[data][30]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [1]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\CPU/u_isu/imm [1]),
        .O(\skd_data[data][30]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][30]_i_8 
       (.I0(\skd_data[data][30]_i_15_n_0 ),
        .I1(\skd_data[data][31]_i_22_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_20_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_21_n_0 ),
        .O(\skd_data[data][30]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFEFF)) 
    \skd_data[data][30]_i_9 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\skd_data[data][4]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [31]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][30]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hE0FFE000)) 
    \skd_data[data][31]_i_1 
       (.I0(base_ram_strb[2]),
        .I1(\CPU/u_bse_ram/req_src ),
        .I2(base_ram_rdat[31]),
        .I3(base_ram_strb[3]),
        .I4(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_isu_mem_data[rdata] ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][31]_i_10 
       (.I0(\skd_data[data][31]_i_20_n_0 ),
        .I1(\skd_data[data][31]_i_21_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_22_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_23_n_0 ),
        .O(\skd_data[data][31]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hFFFF4700)) 
    \skd_data[data][31]_i_11 
       (.I0(\skd_data[data][31]_i_24_n_0 ),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_25_n_0 ),
        .I3(\skd_data[data][30]_i_7_n_0 ),
        .I4(\skd_data[data][30]_i_10_n_0 ),
        .O(\skd_data[data][31]_i_11_n_0 ));
  LUT4 #(
    .INIT(16'h0151)) 
    \skd_data[data][31]_i_12 
       (.I0(\skd_data[data][30]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_26_n_0 ),
        .I2(\skd_data[data][2]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_27_n_0 ),
        .O(\skd_data[data][31]_i_12_n_0 ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT REWIRE" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT6 #(
    .INIT(64'h5111555551115111)) 
    \skd_data[data][31]_i_13 
       (.I0(\skd_data[rd][4]_i_4_n_0 ),
        .I1(req_src_i_11_n_0),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\CPU/ifu_isu_data[inst] [24]),
        .I4(\CPU/ifu_isu_data[inst] [15]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\skd_data[data][31]_i_13_n_0 ));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT4 #(
    .INIT(16'h2A3F)) 
    \skd_data[data][31]_i_13_comp 
       (.I0(\CPU/ifu_isu_data[inst] [15]),
        .I1(\CPU/ifu_isu_data[inst] [24]),
        .I2(\CPU/ifu_isu_data[inst] [25]),
        .I3(\skd_data[rd][1]_i_5_n_0 ),
        .O(\skd_data[data][31]_i_13_n_0_repN ));
  LUT5 #(
    .INIT(32'h00000001)) 
    \skd_data[data][31]_i_14 
       (.I0(\CPU/ifu_isu_data[inst][9]_repN ),
        .I1(\CPU/ifu_isu_data[inst] [5]),
        .I2(\CPU/ifu_isu_data[inst] [6]),
        .I3(\CPU/ifu_isu_data[inst] [7]),
        .I4(\CPU/ifu_isu_data[inst] [8]),
        .O(\skd_data[data][31]_i_14_n_0 ));
  LUT6 #(
    .INIT(64'h8B8888888B8B8B8B)) 
    \skd_data[data][31]_i_15 
       (.I0(\CPU/isu_mul_data[src2] [31]),
        .I1(\skd_data[rd][4]_i_4_n_0 ),
        .I2(\skd_data[rd][1]_i_5_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [9]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\skd_data[data][31]_i_28_n_0 ),
        .O(\skd_data[data][31]_i_15_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][31]_i_17 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [31]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_17_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000000100)) 
    \skd_data[data][31]_i_19 
       (.I0(\CPU/ifu_isu_data[inst] [24]),
        .I1(\CPU/ifu_isu_data[inst] [26]),
        .I2(\CPU/ifu_isu_data[inst] [23]),
        .I3(\CPU/ifu_isu_data[inst] [17]),
        .I4(\CPU/ifu_isu_data[inst] [25]),
        .I5(\CPU/ifu_isu_data[inst] [28]),
        .O(\skd_data[data][31]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][31]_i_1__0 
       (.I0(\skd_data[data][31]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][31]_i_4_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][31]_i_6_n_0 ),
        .O(\CPU/isu_alu_data[data] [31]));
  LUT6 #(
    .INIT(64'h2CEC2CEC2CEC20E0)) 
    \skd_data[data][31]_i_2 
       (.I0(\skd_data[data][31]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .I2(\skd_data[data][31]_i_9_n_0 ),
        .I3(\skd_data[data][31]_i_10_n_0 ),
        .I4(\skd_data[data][31]_i_11_n_0 ),
        .I5(\skd_data[data][31]_i_12_n_0 ),
        .O(\skd_data[data][31]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h505FC0C0505FCFCF)) 
    \skd_data[data][31]_i_20 
       (.I0(\CPU/u_isu/Src1 [1]),
        .I1(\skd_data[data][17]_i_8_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [9]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [25]),
        .O(\skd_data[data][31]_i_20_n_0 ));
  LUT6 #(
    .INIT(64'h5F5F5050303F303F)) 
    \skd_data[data][31]_i_21 
       (.I0(\CPU/u_isu/Src1 [5]),
        .I1(\CPU/u_isu/Src1 [21]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [29]),
        .I4(\skd_data[data][13]_i_8_n_0 ),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][31]_i_21_n_0 ));
  LUT6 #(
    .INIT(64'h5F50CFCF5F50C0C0)) 
    \skd_data[data][31]_i_22 
       (.I0(\CPU/u_isu/Src1 [3]),
        .I1(\skd_data[data][19]_i_9_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][11]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][27]_i_8_n_0 ),
        .O(\skd_data[data][31]_i_22_n_0 ));
  LUT6 #(
    .INIT(64'h5F5F303F5050303F)) 
    \skd_data[data][31]_i_23 
       (.I0(\CPU/u_isu/Src1 [7]),
        .I1(\CPU/u_isu/Src1 [23]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][31]_i_17_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\skd_data[data][15]_i_9_n_0 ),
        .O(\skd_data[data][31]_i_23_n_0 ));
  LUT6 #(
    .INIT(64'h505FC0C0505FCFCF)) 
    \skd_data[data][31]_i_24 
       (.I0(\CPU/u_isu/Src1 [0]),
        .I1(\skd_data[data][16]_i_8_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [8]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [24]),
        .O(\skd_data[data][31]_i_24_n_0 ));
  LUT6 #(
    .INIT(64'h30303F3FAFA0AFA0)) 
    \skd_data[data][31]_i_25 
       (.I0(\skd_data[data][20]_i_9_n_0 ),
        .I1(\CPU/u_isu/Src1 [4]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][28]_i_8_n_0 ),
        .I4(\CPU/u_isu/Src1 [12]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][31]_i_25_n_0 ));
  LUT5 #(
    .INIT(32'h5FCF50CF)) 
    \skd_data[data][31]_i_26 
       (.I0(\CPU/u_isu/Src1 [6]),
        .I1(\skd_data[data][22]_i_8_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][14]_i_8_n_0 ),
        .O(\skd_data[data][31]_i_26_n_0 ));
  LUT6 #(
    .INIT(64'h505F505FCFCFC0C0)) 
    \skd_data[data][31]_i_27 
       (.I0(\CPU/u_isu/Src1 [2]),
        .I1(\skd_data[data][18]_i_9_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [10]),
        .I4(\skd_data[data][26]_i_8_n_0 ),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][31]_i_27_n_0 ));
  LUT6 #(
    .INIT(64'hF444FFFFFFFFFFFF)) 
    \skd_data[data][31]_i_28 
       (.I0(\CPU/ifu_isu_data[inst] [25]),
        .I1(\CPU/ifu_isu_data[inst] [24]),
        .I2(\CPU/ifu_isu_data[inst] [22]),
        .I3(\CPU/ifu_isu_data[inst] [23]),
        .I4(\CPU/ifu_isu_data[inst] [21]),
        .I5(req_src_i_11_n_0),
        .O(\skd_data[data][31]_i_28_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][31]_i_29 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [30]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_29_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][31]_i_2__0 
       (.I0(base_ram_data_IBUF[31]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[31]));
  LUT6 #(
    .INIT(64'hB8BB0000B8880000)) 
    \skd_data[data][31]_i_3 
       (.I0(base_ram_rdat[23]),
        .I1(base_ram_strb[2]),
        .I2(base_ram_rdat[15]),
        .I3(base_ram_strb[1]),
        .I4(\CPU/u_bse_ram/req_src ),
        .I5(base_ram_rdat[7]),
        .O(\skd_data[data][31]_i_3_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][31]_i_30 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [29]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_30_n_0 ));
  LUT3 #(
    .INIT(8'hF2)) 
    \skd_data[data][31]_i_31 
       (.I0(\CPU/u_isu/Rsrc1_h1 [28]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_31_n_0 ));
  LUT4 #(
    .INIT(16'h04FB)) 
    \skd_data[data][31]_i_32 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [31]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_15_n_0 ),
        .O(\skd_data[data][31]_i_32_n_0 ));
  LUT4 #(
    .INIT(16'h5565)) 
    \skd_data[data][31]_i_33 
       (.I0(\skd_data[data][30]_i_11_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [30]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_33_n_0 ));
  LUT4 #(
    .INIT(16'h5565)) 
    \skd_data[data][31]_i_34 
       (.I0(\skd_data[data][29]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [29]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_34_n_0 ));
  LUT4 #(
    .INIT(16'h9A99)) 
    \skd_data[data][31]_i_35 
       (.I0(\skd_data[data][28]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [28]),
        .O(\skd_data[data][31]_i_35_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][31]_i_36 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [30]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_36_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][31]_i_37 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [29]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][31]_i_37_n_0 ));
  LUT3 #(
    .INIT(8'hF2)) 
    \skd_data[data][31]_i_38 
       (.I0(\CPU/u_isu/Rsrc1_h1 [28]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\CPU/u_isu/Src1 [28]));
  LUT4 #(
    .INIT(16'hFB04)) 
    \skd_data[data][31]_i_39 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [31]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_15_n_0 ),
        .O(\skd_data[data][31]_i_39_n_0 ));
  LUT5 #(
    .INIT(32'h000E000A)) 
    \skd_data[data][31]_i_3__0 
       (.I0(\CPU/ifu_isu_data[inst] [23]),
        .I1(\CPU/ifu_isu_data[inst] [18]),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\skd_data[rd][1]_i_5_n_0 ),
        .O(\skd_data[data][31]_i_3__0_n_0 ));
  LUT5 #(
    .INIT(32'hFFEF0030)) 
    \skd_data[data][31]_i_4 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [31]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .I4(\skd_data[data][31]_i_15_n_0 ),
        .O(\skd_data[data][31]_i_4_n_0 ));
  LUT4 #(
    .INIT(16'hFB04)) 
    \skd_data[data][31]_i_40 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [30]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][30]_i_11_n_0 ),
        .O(\skd_data[data][31]_i_40_n_0 ));
  LUT4 #(
    .INIT(16'hFB04)) 
    \skd_data[data][31]_i_41 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [29]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][29]_i_7_n_0 ),
        .O(\skd_data[data][31]_i_41_n_0 ));
  LUT4 #(
    .INIT(16'h0DF2)) 
    \skd_data[data][31]_i_42 
       (.I0(\CPU/u_isu/Rsrc1_h1 [28]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\skd_data[data][28]_i_7_n_0 ),
        .O(\skd_data[data][31]_i_42_n_0 ));
  LUT5 #(
    .INIT(32'h000E000A)) 
    \skd_data[data][31]_i_5 
       (.I0(\CPU/ifu_isu_data[inst] [24]),
        .I1(\CPU/ifu_isu_data[inst] [19]),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\skd_data[rd][1]_i_5_n_0 ),
        .O(\CPU/isu_bse_req_data[wen] ));
  LUT6 #(
    .INIT(64'hAFA0CF0FAFA0C000)) 
    \skd_data[data][31]_i_6 
       (.I0(\CPU/u_isu/res04_in [31]),
        .I1(\skd_data[data][31]_i_17_n_0 ),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][31]_i_15_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [31]),
        .O(\skd_data[data][31]_i_6_n_0 ));
  LUT5 #(
    .INIT(32'h00000010)) 
    \skd_data[data][31]_i_7 
       (.I0(\skd_data[data][30]_i_7_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\skd_data[data][31]_i_17_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][31]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h00000000CD45CDCD)) 
    \skd_data[data][31]_i_8 
       (.I0(\CPU/ifu_isu_data[inst] [27]),
        .I1(\CPU/ifu_isu_data[inst] [28]),
        .I2(\CPU/ifu_isu_data[inst] [22]),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/ifu_isu_data[inst] [26]),
        .I5(\skd_data[data][31]_i_19_n_0 ),
        .O(\skd_data[data][31]_i_8_n_0 ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h4447774777777777)) 
    \skd_data[data][31]_i_9 
       (.I0(\CPU/isu_mul_data[src2] [0]),
        .I1(\skd_data[rd][4]_i_4_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [0]),
        .I3(\skd_data[rd][4]_i_5_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [10]),
        .I5(req_src_i_11_n_0),
        .O(\skd_data[data][31]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][3]_i_1 
       (.I0(\skd_data[data][3]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][3]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][3]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [3]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'hAFA0C0C0AFA0CFCF)) 
    \skd_data[data][3]_i_11 
       (.I0(\skd_data[data][27]_i_8_n_0 ),
        .I1(\skd_data[data][11]_i_8_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][19]_i_9_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [3]),
        .O(\skd_data[data][3]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'h1011111110000000)) 
    \skd_data[data][3]_i_12 
       (.I0(\skd_data[data][30]_i_17_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [3]),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/ifu_isu_data[inst] [24]),
        .I5(\CPU/ifu_isu_data[inst] [13]),
        .O(\CPU/u_isu/imm [3]));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][3]_i_13 
       (.I0(\CPU/ifu_isu_data[PC] [3]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [3]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][3]_i_13_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][3]_i_14 
       (.I0(\CPU/ifu_isu_data[PC] [2]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [2]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][3]_i_14_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][3]_i_15 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [1]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][3]_i_15_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][3]_i_16 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [0]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][3]_i_16_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][3]_i_17 
       (.I0(\skd_data[data][3]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [3]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [3]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][3]_i_17_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][3]_i_18 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [2]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [2]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][3]_i_18_n_0 ));
  LUT4 #(
    .INIT(16'h5565)) 
    \skd_data[data][3]_i_19 
       (.I0(\skd_data[data][30]_i_7_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [1]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][3]_i_19_n_0 ));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][3]_i_1__0 
       (.I0(base_ram_data_IBUF[3]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[27]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][3]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [3]));
  LUT6 #(
    .INIT(64'h0F000FFF55335533)) 
    \skd_data[data][3]_i_2 
       (.I0(\skd_data[data][3]_i_5_n_0 ),
        .I1(\skd_data[data][4]_i_5_n_0 ),
        .I2(\skd_data[data][4]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][3]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][3]_i_2_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT4 #(
    .INIT(16'hAA9A)) 
    \skd_data[data][3]_i_20 
       (.I0(\skd_data[data][31]_i_9_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [0]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][3]_i_20_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][3]_i_21 
       (.I0(\CPU/ifu_isu_data[PC] [3]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [3]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][3]_i_21_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][3]_i_22 
       (.I0(\CPU/ifu_isu_data[PC] [2]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [2]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][3]_i_22_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][3]_i_23 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [1]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][3]_i_23_n_0 ));
  LUT3 #(
    .INIT(8'h04)) 
    \skd_data[data][3]_i_24 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [0]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .O(\skd_data[data][3]_i_24_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][3]_i_25 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [3]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [3]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][3]_i_25_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][3]_i_26 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [2]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [2]),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .O(\skd_data[data][3]_i_26_n_0 ));
  LUT4 #(
    .INIT(16'hFB04)) 
    \skd_data[data][3]_i_27 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [1]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][3]_i_27_n_0 ));
  LUT4 #(
    .INIT(16'h04FB)) 
    \skd_data[data][3]_i_28 
       (.I0(\skd_data[data][31]_i_13_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [0]),
        .I2(\skd_data[data][31]_i_14_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .O(\skd_data[data][3]_i_28_n_0 ));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][3]_i_2__0 
       (.I0(base_ram_data_IBUF[3]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[19]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[11]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][3]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFF4040BFBF404)) 
    \skd_data[data][3]_i_3 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [3]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [3]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][3]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][3]_i_4 
       (.I0(\CPU/u_isu/Src1 [3]),
        .I1(\CPU/u_isu/res04_in [3]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [3]),
        .O(\skd_data[data][3]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][3]_i_5 
       (.I0(\skd_data[data][9]_i_10_n_0 ),
        .I1(\skd_data[data][5]_i_9_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][7]_i_12_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][3]_i_11_n_0 ),
        .O(\skd_data[data][3]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFF4FFF7)) 
    \skd_data[data][3]_i_6 
       (.I0(\CPU/u_isu/Src1 [0]),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][2]_i_7_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [2]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][3]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT PLACEMENT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT4 #(
    .INIT(16'h2F20)) 
    \skd_data[data][3]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [3]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\CPU/u_isu/imm [3]),
        .O(\skd_data[data][3]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][3]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [3]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [3]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [3]));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][4]_i_1 
       (.I0(\skd_data[data][4]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][4]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][4]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [4]));
  LUT6 #(
    .INIT(64'h1011111110000000)) 
    \skd_data[data][4]_i_10 
       (.I0(\skd_data[data][30]_i_17_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [27]),
        .I2(\CPU/ifu_isu_data[inst] [4]),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/ifu_isu_data[inst] [24]),
        .I5(\CPU/ifu_isu_data[inst] [14]),
        .O(\CPU/u_isu/imm [4]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][4]_i_1__0 
       (.I0(base_ram_data_IBUF[4]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[28]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][4]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [4]));
  (* PHYS_OPT_MODIFIED = "RESTRUCT_OPT" *) 
  LUT3 #(
    .INIT(8'h8B)) 
    \skd_data[data][4]_i_1_comp 
       (.I0(\CPU/u_skd_isu_alu/skd_data_reg[data] [4]),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[wen] ),
        .O(\CPU/isu_alu_data[data][4]_repN ));
  LUT6 #(
    .INIT(64'h0F000FFF55335533)) 
    \skd_data[data][4]_i_2 
       (.I0(\skd_data[data][4]_i_5_n_0 ),
        .I1(\skd_data[data][5]_i_5_n_0 ),
        .I2(\skd_data[data][5]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][4]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][4]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][4]_i_2__0 
       (.I0(base_ram_data_IBUF[4]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[20]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[12]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][4]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hAAEFFFEFFF300030)) 
    \skd_data[data][4]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [4]),
        .I3(\skd_data[data][31]_i_13_n_0 ),
        .I4(\CPU/ifu_isu_data[PC] [4]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][4]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CF0FAFA0C000)) 
    \skd_data[data][4]_i_4 
       (.I0(\CPU/u_isu/res04_in [4]),
        .I1(\CPU/u_isu/Src1 [4]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [4]),
        .O(\skd_data[data][4]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][4]_i_5 
       (.I0(\skd_data[data][10]_i_10_n_0 ),
        .I1(\skd_data[data][6]_i_9_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][8]_i_10_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][4]_i_9_n_0 ),
        .O(\skd_data[data][4]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFF4FFF7)) 
    \skd_data[data][4]_i_6 
       (.I0(\CPU/u_isu/Src1 [1]),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][2]_i_7_n_0 ),
        .I3(\skd_data[data][3]_i_7_n_0 ),
        .I4(\CPU/u_isu/Src1 [3]),
        .I5(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][4]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT4 #(
    .INIT(16'h2F20)) 
    \skd_data[data][4]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [4]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\CPU/u_isu/imm [4]),
        .O(\skd_data[data][4]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][4]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [4]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [4]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [4]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'hCFC05050CFC05F5F)) 
    \skd_data[data][4]_i_9 
       (.I0(\CPU/u_isu/Src1 [12]),
        .I1(\skd_data[data][28]_i_8_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][20]_i_9_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [4]),
        .O(\skd_data[data][4]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][5]_i_1 
       (.I0(\skd_data[data][5]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][5]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][5]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [5]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][5]_i_1__0 
       (.I0(base_ram_data_IBUF[5]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[29]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][5]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [5]));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP" *) 
  LUT6 #(
    .INIT(64'h0F000FFF55335533)) 
    \skd_data[data][5]_i_2 
       (.I0(\skd_data[data][5]_i_5_n_0 ),
        .I1(\skd_data[data][6]_i_5_n_0 ),
        .I2(\skd_data[data][6]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][5]_i_6_n_0 ),
        .I5(\skd_data[data][31]_i_8_n_0 ),
        .O(\skd_data[data][5]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][5]_i_2__0 
       (.I0(base_ram_data_IBUF[5]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[21]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[13]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][5]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][5]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [5]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [5]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][5]_i_7_n_0 ),
        .O(\skd_data[data][5]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][5]_i_4 
       (.I0(\CPU/u_isu/Src1 [5]),
        .I1(\CPU/u_isu/res04_in [5]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][5]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [5]),
        .O(\skd_data[data][5]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][5]_i_5 
       (.I0(\skd_data[data][11]_i_14_n_0 ),
        .I1(\skd_data[data][7]_i_12_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][9]_i_10_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][5]_i_9_n_0 ),
        .O(\skd_data[data][5]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFEF0000FFEFFFFF)) 
    \skd_data[data][5]_i_6 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [2]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .I5(\skd_data[data][7]_i_11_n_0 ),
        .O(\skd_data[data][5]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h202020202F202020)) 
    \skd_data[data][5]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [5]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][10]_i_11_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [15]),
        .I5(\skd_data[data][10]_i_12_n_0 ),
        .O(\skd_data[data][5]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][5]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [5]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [5]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [5]));
  LUT6 #(
    .INIT(64'h303FA0A0303FAFAF)) 
    \skd_data[data][5]_i_9 
       (.I0(\skd_data[data][13]_i_8_n_0 ),
        .I1(\CPU/u_isu/Src1 [29]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [21]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [5]),
        .O(\skd_data[data][5]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][6]_i_1 
       (.I0(\skd_data[data][6]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][6]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][6]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [6]));
  LUT6 #(
    .INIT(64'h2F20FFFF2F200000)) 
    \skd_data[data][6]_i_1__0 
       (.I0(base_ram_data_IBUF[6]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_strb[2]),
        .I3(base_ram_rdat[30]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][6]_i_2__0_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [6]));
  LUT6 #(
    .INIT(64'h8803BB0388CFBBCF)) 
    \skd_data[data][6]_i_2 
       (.I0(\skd_data[data][7]_i_5_n_0 ),
        .I1(\skd_data[data][31]_i_8_n_0 ),
        .I2(\skd_data[data][7]_i_6_n_0 ),
        .I3(\skd_data[data][31]_i_9_n_0 ),
        .I4(\skd_data[data][6]_i_5_n_0 ),
        .I5(\skd_data[data][6]_i_6_n_0 ),
        .O(\skd_data[data][6]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hF0FFF000F022F022)) 
    \skd_data[data][6]_i_2__0 
       (.I0(base_ram_data_IBUF[6]),
        .I1(base_ram_oe_n_OBUF),
        .I2(base_ram_rdat[22]),
        .I3(base_ram_strb[2]),
        .I4(base_ram_rdat[14]),
        .I5(base_ram_strb[1]),
        .O(\skd_data[data][6]_i_2__0_n_0 ));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][6]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [6]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [6]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][6]_i_7_n_0 ),
        .O(\skd_data[data][6]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][6]_i_4 
       (.I0(\CPU/u_isu/Src1 [6]),
        .I1(\CPU/u_isu/res04_in [6]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][6]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [6]),
        .O(\skd_data[data][6]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][6]_i_5 
       (.I0(\skd_data[data][12]_i_11_n_0 ),
        .I1(\skd_data[data][8]_i_10_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][10]_i_10_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][6]_i_9_n_0 ),
        .O(\skd_data[data][6]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFEF0000FFEFFFFF)) 
    \skd_data[data][6]_i_6 
       (.I0(\skd_data[data][2]_i_7_n_0 ),
        .I1(\skd_data[data][3]_i_7_n_0 ),
        .I2(\CPU/u_isu/Src1 [3]),
        .I3(\skd_data[data][4]_i_7_n_0 ),
        .I4(\skd_data[data][30]_i_7_n_0 ),
        .I5(\skd_data[data][8]_i_9_n_0 ),
        .O(\skd_data[data][6]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h202020202F202020)) 
    \skd_data[data][6]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [6]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][10]_i_11_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [16]),
        .I5(\skd_data[data][10]_i_12_n_0 ),
        .O(\skd_data[data][6]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][6]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [6]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [6]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [6]));
  LUT6 #(
    .INIT(64'h3F30A0A03F30AFAF)) 
    \skd_data[data][6]_i_9 
       (.I0(\skd_data[data][14]_i_8_n_0 ),
        .I1(\CPU/u_isu/Src1 [30]),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\skd_data[data][22]_i_8_n_0 ),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [6]),
        .O(\skd_data[data][6]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][7]_i_1 
       (.I0(base_ram_rdat[7]),
        .I1(base_ram_strb[2]),
        .I2(base_ram_rdat[31]),
        .I3(base_ram_strb[3]),
        .I4(\skd_data[data][7]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [7]));
  LUT5 #(
    .INIT(32'h00000B08)) 
    \skd_data[data][7]_i_11 
       (.I0(\CPU/u_isu/Src1 [0]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [4]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][7]_i_11_n_0 ));
  LUT6 #(
    .INIT(64'h303FA0A0303FAFAF)) 
    \skd_data[data][7]_i_12 
       (.I0(\skd_data[data][15]_i_9_n_0 ),
        .I1(\skd_data[data][31]_i_17_n_0 ),
        .I2(\skd_data[data][3]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [23]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .I5(\CPU/u_isu/Src1 [7]),
        .O(\skd_data[data][7]_i_12_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_13 
       (.I0(\CPU/ifu_isu_data[PC] [7]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [7]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_13_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_14 
       (.I0(\CPU/ifu_isu_data[PC] [6]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [6]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_14_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_15 
       (.I0(\CPU/ifu_isu_data[PC] [5]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [5]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_15_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_16 
       (.I0(\CPU/ifu_isu_data[PC] [4]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [4]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_16_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][7]_i_17 
       (.I0(\skd_data[data][7]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [7]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [7]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_17_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][7]_i_18 
       (.I0(\skd_data[data][6]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [6]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [6]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_18_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][7]_i_19 
       (.I0(\skd_data[data][5]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [5]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [5]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_19_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][7]_i_1__0 
       (.I0(\skd_data[data][7]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][7]_i_3__0_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][7]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [7]));
  LUT6 #(
    .INIT(64'hA0AFCFCFA0AFC0C0)) 
    \skd_data[data][7]_i_2 
       (.I0(\skd_data[data][8]_i_5_n_0 ),
        .I1(\skd_data[data][7]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][7]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][8]_i_6_n_0 ),
        .O(\skd_data[data][7]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h95959A95)) 
    \skd_data[data][7]_i_20 
       (.I0(\skd_data[data][4]_i_7_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [4]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [4]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_20_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_21 
       (.I0(\CPU/ifu_isu_data[PC] [7]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [7]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_21_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_22 
       (.I0(\CPU/ifu_isu_data[PC] [6]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [6]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_22_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_23 
       (.I0(\CPU/ifu_isu_data[PC] [5]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [5]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_23_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_24 
       (.I0(\CPU/ifu_isu_data[PC] [4]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [4]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\skd_data[data][7]_i_24_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][7]_i_25 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [7]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [7]),
        .I4(\skd_data[data][7]_i_7_n_0 ),
        .O(\skd_data[data][7]_i_25_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][7]_i_26 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [6]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [6]),
        .I4(\skd_data[data][6]_i_7_n_0 ),
        .O(\skd_data[data][7]_i_26_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][7]_i_27 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [5]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [5]),
        .I4(\skd_data[data][5]_i_7_n_0 ),
        .O(\skd_data[data][7]_i_27_n_0 ));
  LUT5 #(
    .INIT(32'h0BFBF404)) 
    \skd_data[data][7]_i_28 
       (.I0(\skd_data[data][31]_i_14_n_0 ),
        .I1(\CPU/u_isu/Rsrc1_h1 [4]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/ifu_isu_data[PC] [4]),
        .I4(\skd_data[data][4]_i_7_n_0 ),
        .O(\skd_data[data][7]_i_28_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][7]_i_2__0 
       (.I0(base_ram_data_IBUF[7]),
        .I1(base_ram_oe_n_OBUF_repN),
        .O(base_ram_rdat[7]));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    \skd_data[data][7]_i_3 
       (.I0(base_ram_rdat[23]),
        .I1(base_ram_strb[2]),
        .I2(base_ram_rdat[15]),
        .I3(base_ram_strb[1]),
        .I4(base_ram_rdat[7]),
        .O(\skd_data[data][7]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][7]_i_3__0 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [7]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [7]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][7]_i_7_n_0 ),
        .O(\skd_data[data][7]_i_3__0_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][7]_i_4 
       (.I0(\CPU/u_isu/Src1 [7]),
        .I1(\CPU/u_isu/res04_in [7]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][7]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [7]),
        .O(\skd_data[data][7]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][7]_i_5 
       (.I0(\skd_data[data][7]_i_11_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][9]_i_9_n_0 ),
        .O(\skd_data[data][7]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][7]_i_6 
       (.I0(\skd_data[data][11]_i_12_n_0 ),
        .I1(\skd_data[data][9]_i_10_n_0 ),
        .I2(\skd_data[data][30]_i_7_n_0 ),
        .I3(\skd_data[data][11]_i_14_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][7]_i_12_n_0 ),
        .O(\skd_data[data][7]_i_6_n_0 ));
  LUT6 #(
    .INIT(64'h202020202F202020)) 
    \skd_data[data][7]_i_7 
       (.I0(\CPU/u_isu/redirect_flush4 [7]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .I3(\skd_data[data][10]_i_11_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [17]),
        .I5(\skd_data[data][10]_i_12_n_0 ),
        .O(\skd_data[data][7]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][7]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [7]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [7]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [7]));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][8]_i_1 
       (.I0(base_ram_rdat[8]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [8]));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT5 #(
    .INIT(32'hFAFA303F)) 
    \skd_data[data][8]_i_10 
       (.I0(\skd_data[data][16]_i_8_n_0 ),
        .I1(\CPU/u_isu/Src1 [24]),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [8]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][8]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][8]_i_1__0 
       (.I0(\skd_data[data][8]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][8]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][8]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [8]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][8]_i_2 
       (.I0(\skd_data[data][9]_i_5_n_0 ),
        .I1(\skd_data[data][8]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][8]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][9]_i_6_n_0 ),
        .O(\skd_data[data][8]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][8]_i_2__0 
       (.I0(base_ram_data_IBUF[8]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[8]));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][8]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [8]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [8]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][8]_i_7_n_0 ),
        .O(\skd_data[data][8]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][8]_i_4 
       (.I0(\CPU/u_isu/Src1 [8]),
        .I1(\CPU/u_isu/res04_in [8]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][8]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [8]),
        .O(\skd_data[data][8]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][8]_i_5 
       (.I0(\skd_data[data][8]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][10]_i_9_n_0 ),
        .O(\skd_data[data][8]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h553355330F000FFF)) 
    \skd_data[data][8]_i_6 
       (.I0(\skd_data[data][12]_i_10_n_0 ),
        .I1(\skd_data[data][10]_i_10_n_0 ),
        .I2(\skd_data[data][12]_i_11_n_0 ),
        .I3(\skd_data[data][2]_i_7_n_0 ),
        .I4(\skd_data[data][8]_i_10_n_0 ),
        .I5(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][8]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h888888888B888888)) 
    \skd_data[data][8]_i_7 
       (.I0(\CPU/isu_mul_data[src2] [8]),
        .I1(\skd_data[rd][4]_i_4_n_0 ),
        .I2(\skd_data[rd][1]_i_5_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [18]),
        .I4(req_src_i_11_n_0),
        .I5(\skd_data[data][10]_i_12_n_0 ),
        .O(\skd_data[data][8]_i_7_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][8]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [8]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [8]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [8]));
  LUT5 #(
    .INIT(32'h00000B08)) 
    \skd_data[data][8]_i_9 
       (.I0(\CPU/u_isu/Src1 [1]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [5]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][8]_i_9_n_0 ));
  LUT6 #(
    .INIT(64'hB888FFFFB8880000)) 
    \skd_data[data][9]_i_1 
       (.I0(base_ram_rdat[9]),
        .I1(base_ram_strb[2]),
        .I2(\CPU/u_bse_ram/req_src ),
        .I3(base_ram_rdat[31]),
        .I4(base_ram_strb[3]),
        .I5(\skd_data[data][31]_i_3_n_0 ),
        .O(\CPU/bse_ifu_rsp_data[rdata] [9]));
  LUT5 #(
    .INIT(32'hFAFA303F)) 
    \skd_data[data][9]_i_10 
       (.I0(\skd_data[data][17]_i_8_n_0 ),
        .I1(\CPU/u_isu/Src1 [25]),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [9]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][9]_i_10_n_0 ));
  LUT5 #(
    .INIT(32'hB8FFB800)) 
    \skd_data[data][9]_i_1__0 
       (.I0(\skd_data[data][9]_i_2_n_0 ),
        .I1(\skd_data[data][31]_i_3__0_n_0 ),
        .I2(\skd_data[data][9]_i_3_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\skd_data[data][9]_i_4_n_0 ),
        .O(\CPU/isu_alu_data[data] [9]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \skd_data[data][9]_i_2 
       (.I0(\skd_data[data][10]_i_5_n_0 ),
        .I1(\skd_data[data][9]_i_5_n_0 ),
        .I2(\skd_data[data][31]_i_8_n_0 ),
        .I3(\skd_data[data][9]_i_6_n_0 ),
        .I4(\skd_data[data][31]_i_9_n_0 ),
        .I5(\skd_data[data][10]_i_6_n_0 ),
        .O(\skd_data[data][9]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \skd_data[data][9]_i_2__0 
       (.I0(base_ram_data_IBUF[9]),
        .I1(base_ram_oe_n_OBUF),
        .O(base_ram_rdat[9]));
  LUT6 #(
    .INIT(64'hBFBFBABFC0C0CFC0)) 
    \skd_data[data][9]_i_3 
       (.I0(\skd_data[data][31]_i_8_n_0 ),
        .I1(\CPU/ifu_isu_data[PC] [9]),
        .I2(\skd_data[data][31]_i_13_n_0 ),
        .I3(\CPU/u_isu/Rsrc1_h1 [9]),
        .I4(\skd_data[data][31]_i_14_n_0 ),
        .I5(\skd_data[data][9]_i_7_n_0 ),
        .O(\skd_data[data][9]_i_3_n_0 ));
  LUT6 #(
    .INIT(64'hCFC0AF0FCFC0A000)) 
    \skd_data[data][9]_i_4 
       (.I0(\CPU/u_isu/Src1 [9]),
        .I1(\CPU/u_isu/res04_in [9]),
        .I2(\skd_data[data][31]_i_3__0_n_0 ),
        .I3(\skd_data[data][9]_i_7_n_0 ),
        .I4(\skd_data[data][31]_i_8_n_0 ),
        .I5(\CPU/u_isu/res05_in [9]),
        .O(\skd_data[data][9]_i_4_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \skd_data[data][9]_i_5 
       (.I0(\skd_data[data][9]_i_9_n_0 ),
        .I1(\skd_data[data][30]_i_7_n_0 ),
        .I2(\skd_data[data][11]_i_11_n_0 ),
        .O(\skd_data[data][9]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h555533330F0F00FF)) 
    \skd_data[data][9]_i_6 
       (.I0(\skd_data[data][11]_i_13_n_0 ),
        .I1(\skd_data[data][11]_i_14_n_0 ),
        .I2(\skd_data[data][11]_i_12_n_0 ),
        .I3(\skd_data[data][9]_i_10_n_0 ),
        .I4(\skd_data[data][2]_i_7_n_0 ),
        .I5(\skd_data[data][30]_i_7_n_0 ),
        .O(\skd_data[data][9]_i_6_n_0 ));
  (* PHYS_OPT_MODIFIED = "PIN_SWAP RESTRUCT_OPT" *) 
  LUT6 #(
    .INIT(64'h888888888B888888)) 
    \skd_data[data][9]_i_7 
       (.I0(\CPU/isu_mul_data[src2] [9]),
        .I1(\skd_data[rd][4]_i_4_n_0 ),
        .I2(\skd_data[rd][1]_i_5_n_0 ),
        .I3(\CPU/ifu_isu_data[inst] [19]),
        .I4(req_src_i_11_n_0),
        .I5(\skd_data[data][10]_i_12_n_0 ),
        .O(\skd_data[data][9]_i_7_n_0 ));
  LUT4 #(
    .INIT(16'h88B8)) 
    \skd_data[data][9]_i_8 
       (.I0(\CPU/ifu_isu_data[PC] [9]),
        .I1(\skd_data[data][31]_i_13_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [9]),
        .I3(\skd_data[data][31]_i_14_n_0 ),
        .O(\CPU/u_isu/Src1 [9]));
  LUT5 #(
    .INIT(32'h00000B08)) 
    \skd_data[data][9]_i_9 
       (.I0(\CPU/u_isu/Src1 [2]),
        .I1(\skd_data[data][2]_i_7_n_0 ),
        .I2(\skd_data[data][4]_i_7_n_0 ),
        .I3(\CPU/u_isu/Src1 [6]),
        .I4(\skd_data[data][3]_i_7_n_0 ),
        .O(\skd_data[data][9]_i_9_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h00A200A2AAAA22A2)) 
    \skd_data[rd][0]_i_1 
       (.I0(\CPU/ifu_isu_data[inst] [0]),
        .I1(\skd_data[rd][1]_i_5_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [15]),
        .I3(\skd_data[rd][1]_i_4_n_0 ),
        .I4(\skd_data[rd][1]_i_3_n_0 ),
        .I5(\skd_data[rd][1]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[extra] [0]));
  (* ORIG_CELL_NAME = "skd_data[rd][0]_i_1" *) 
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT PIN_SWAP" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h00A200A2AAAA22A2)) 
    \skd_data[rd][0]_i_1_replica 
       (.I0(\CPU/ifu_isu_data[inst] [0]),
        .I1(\skd_data[rd][1]_i_5_n_0_repN ),
        .I2(\CPU/ifu_isu_data[inst] [15]),
        .I3(\skd_data[rd][1]_i_4_n_0 ),
        .I4(\skd_data[rd][1]_i_3_n_0 ),
        .I5(\skd_data[rd][1]_i_2_n_0 ),
        .O(\CPU/isu_bse_req_data[extra][0]_repN ));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT6 #(
    .INIT(64'h20AA202022AA22AA)) 
    \skd_data[rd][1]_i_1 
       (.I0(\CPU/ifu_isu_data[inst] [1]),
        .I1(\skd_data[rd][1]_i_2_n_0 ),
        .I2(\skd_data[rd][1]_i_3_n_0 ),
        .I3(\skd_data[rd][1]_i_4_n_0 ),
        .I4(\CPU/ifu_isu_data[inst] [15]),
        .I5(\skd_data[rd][1]_i_5_n_0 ),
        .O(\CPU/isu_bse_req_data[extra] [1]));
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT5 #(
    .INIT(32'hF500F5C0)) 
    \skd_data[rd][1]_i_2 
       (.I0(\CPU/ifu_isu_data[inst] [26]),
        .I1(\CPU/ifu_isu_data[inst] [24]),
        .I2(\CPU/ifu_isu_data[inst][25]_repN ),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\CPU/ifu_isu_data[inst] [27]),
        .O(\skd_data[rd][1]_i_2_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'hB)) 
    \skd_data[rd][1]_i_3 
       (.I0(\reg_data[inst][27]_i_1_n_0 ),
        .I1(\reg_data[inst][16]_i_1_n_0 ),
        .O(\skd_data[rd][1]_i_3_n_0_retime ));
  FDSE #(
    .INIT(1'b1)) 
    \skd_data[rd][1]_i_3_retimeF 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\skd_data[rd][1]_i_3_n_0_retime ),
        .Q(\skd_data[rd][1]_i_3_n_0 ),
        .S(\<const0> ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT4 #(
    .INIT(16'hFEEE)) 
    \skd_data[rd][1]_i_4 
       (.I0(\reg_data[inst][27]_i_1_n_0 ),
        .I1(\reg_data[inst][28]_i_1_n_0 ),
        .I2(\reg_data[inst][25]_i_1_n_0 ),
        .I3(\reg_data[inst][24]_i_1_n_0 ),
        .O(\skd_data[rd][1]_i_4_n_0_retime ));
  FDRE #(
    .INIT(1'b0)) 
    \skd_data[rd][1]_i_4_retimeF 
       (.C(clk),
        .CE(\reg_data[PC][22]_i_1_n_0 ),
        .D(\skd_data[rd][1]_i_4_n_0_retime ),
        .Q(\skd_data[rd][1]_i_4_n_0 ),
        .R(\<const0> ));
  (* PHYS_OPT_MODIFIED = "REWIRE CRITICAL_CELL_OPT" *) 
  (* PHYS_OPT_SKIPPED = "CRITICAL_CELL_OPT" *) 
  LUT5 #(
    .INIT(32'h00000001)) 
    \skd_data[rd][1]_i_5 
       (.I0(\CPU/ifu_isu_data[inst] [24]),
        .I1(\CPU/ifu_isu_data[inst] [26]),
        .I2(\CPU/ifu_isu_data[inst] [23]),
        .I3(\CPU/ifu_isu_data[inst][25]_repN ),
        .I4(\CPU/ifu_isu_data[inst] [22]),
        .O(\skd_data[rd][1]_i_5_n_0 ));
  (* ORIG_CELL_NAME = "skd_data[rd][1]_i_5" *) 
  (* PHYS_OPT_MODIFIED = "CRITICAL_CELL_OPT" *) 
  LUT5 #(
    .INIT(32'h00000001)) 
    \skd_data[rd][1]_i_5_replica 
       (.I0(\CPU/ifu_isu_data[inst] [24]),
        .I1(\CPU/ifu_isu_data[inst] [26]),
        .I2(\CPU/ifu_isu_data[inst] [23]),
        .I3(\CPU/ifu_isu_data[inst][25]_repN ),
        .I4(\CPU/ifu_isu_data[inst] [22]),
        .O(\skd_data[rd][1]_i_5_n_0_repN ));
  LUT3 #(
    .INIT(8'h8A)) 
    \skd_data[rd][2]_i_1 
       (.I0(\CPU/ifu_isu_data[inst] [2]),
        .I1(\skd_data[rd][4]_i_3_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .O(\CPU/isu_bse_req_data[extra] [2]));
  LUT3 #(
    .INIT(8'h8A)) 
    \skd_data[rd][3]_i_1 
       (.I0(\CPU/ifu_isu_data[inst] [3]),
        .I1(\skd_data[rd][4]_i_3_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .O(\CPU/isu_bse_req_data[extra] [3]));
  LUT5 #(
    .INIT(32'h000000E0)) 
    \skd_data[rd][4]_i_1 
       (.I0(\CPU/ext_isu_valid ),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/alu_isu_valid ),
        .I3(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I4(rst),
        .O(\skd_data[rd][4]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h000000000000CCC8)) 
    \skd_data[rd][4]_i_1__0 
       (.I0(\CPU/alu_isu_valid ),
        .I1(\CPU/mul_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/bse_isu_valid ),
        .I4(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I5(rst),
        .O(\skd_data[rd][4]_i_1__0_n_0 ));
  LUT4 #(
    .INIT(16'h0008)) 
    \skd_data[rd][4]_i_1__1 
       (.I0(\CPU/ext_isu_valid ),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I3(rst),
        .O(\skd_data[rd][4]_i_1__1_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000EF0000)) 
    \skd_data[rd][4]_i_1__2 
       (.I0(\CPU/alu_isu_valid ),
        .I1(\CPU/mul_isu_valid ),
        .I2(reg_valid_i_2__2_n_0),
        .I3(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I4(\CPU/urt_isu_valid ),
        .I5(rst),
        .O(\skd_data[rd][4]_i_1__2_n_0 ));
  LUT3 #(
    .INIT(8'h8A)) 
    \skd_data[rd][4]_i_2 
       (.I0(\CPU/ifu_isu_data[inst] [4]),
        .I1(\skd_data[rd][4]_i_3_n_0 ),
        .I2(\skd_data[rd][4]_i_4_n_0 ),
        .O(\CPU/isu_bse_req_data[extra] [4]));
  LUT6 #(
    .INIT(64'h0000000000000DDD)) 
    \skd_data[rd][4]_i_3 
       (.I0(\skd_data[rd][1]_i_5_n_0 ),
        .I1(\CPU/ifu_isu_data[inst] [15]),
        .I2(\CPU/ifu_isu_data[inst] [24]),
        .I3(\CPU/ifu_isu_data[inst] [25]),
        .I4(\CPU/ifu_isu_data[inst] [28]),
        .I5(\CPU/ifu_isu_data[inst] [27]),
        .O(\skd_data[rd][4]_i_3_n_0 ));
  (* PHYS_OPT_MODIFIED = "FANOUT_OPT" *) 
  (* PHYS_OPT_SKIPPED = "FANOUT_OPT" *) 
  LUT6 #(
    .INIT(64'hFFFFFFFF0808080F)) 
    \skd_data[rd][4]_i_4 
       (.I0(\CPU/ifu_isu_data[inst] [16]),
        .I1(\skd_data[rd][1]_i_5_n_0 ),
        .I2(\CPU/ifu_isu_data[inst] [27]),
        .I3(\CPU/ifu_isu_data[inst] [28]),
        .I4(\skd_data[rd][4]_i_5_n_0 ),
        .I5(\skd_data[rd][4]_i_6_n_0 ),
        .O(\skd_data[rd][4]_i_4_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT2 #(
    .INIT(4'h7)) 
    \skd_data[rd][4]_i_5 
       (.I0(\CPU/ifu_isu_data[inst] [24]),
        .I1(\CPU/ifu_isu_data[inst][25]_repN ),
        .O(\skd_data[rd][4]_i_5_n_0 ));
  (* PHYS_OPT_MODIFIED = "PLACEMENT_OPT" *) 
  LUT3 #(
    .INIT(8'h8A)) 
    \skd_data[rd][4]_i_6 
       (.I0(\CPU/ifu_isu_data[inst] [28]),
        .I1(\CPU/ifu_isu_data[inst] [25]),
        .I2(\CPU/ifu_isu_data[inst] [26]),
        .O(\skd_data[rd][4]_i_6_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][11]_i_10 
       (.CI(\skd_data_reg[data][7]_i_10_n_0 ),
        .CO({\skd_data_reg[data][11]_i_10_n_0 ,\skd_data_reg[data][11]_i_10_n_1 ,\skd_data_reg[data][11]_i_10_n_2 ,\skd_data_reg[data][11]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][11]_i_7_n_0 ,\skd_data[data][11]_i_24_n_0 ,\skd_data[data][11]_i_25_n_0 ,\skd_data[data][11]_i_26_n_0 }),
        .O(\CPU/u_isu/res05_in [11:8]),
        .S({\skd_data[data][11]_i_27_n_0 ,\skd_data[data][11]_i_28_n_0 ,\skd_data[data][11]_i_29_n_0 ,\skd_data[data][11]_i_30_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][11]_i_9 
       (.CI(\skd_data_reg[data][7]_i_9_n_0 ),
        .CO({\skd_data_reg[data][11]_i_9_n_0 ,\skd_data_reg[data][11]_i_9_n_1 ,\skd_data_reg[data][11]_i_9_n_2 ,\skd_data_reg[data][11]_i_9_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\CPU/u_isu/Src1 [11],\skd_data[data][11]_i_17_n_0 ,\skd_data[data][11]_i_18_n_0 ,\skd_data[data][11]_i_19_n_0 }),
        .O(\CPU/u_isu/res04_in [11:8]),
        .S({\skd_data[data][11]_i_20_n_0 ,\skd_data[data][11]_i_21_n_0 ,\skd_data[data][11]_i_22_n_0 ,\skd_data[data][11]_i_23_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][15]_i_10 
       (.CI(\skd_data_reg[data][11]_i_10_n_0 ),
        .CO({\skd_data_reg[data][15]_i_10_n_0 ,\skd_data_reg[data][15]_i_10_n_1 ,\skd_data_reg[data][15]_i_10_n_2 ,\skd_data_reg[data][15]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\CPU/u_isu/Src1 [15:14],\skd_data[data][15]_i_24_n_0 ,\skd_data[data][15]_i_25_n_0 }),
        .O(\CPU/u_isu/res05_in [15:12]),
        .S({\skd_data[data][15]_i_26_n_0 ,\skd_data[data][15]_i_27_n_0 ,\skd_data[data][15]_i_28_n_0 ,\skd_data[data][15]_i_29_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][15]_i_8 
       (.CI(\skd_data_reg[data][11]_i_9_n_0 ),
        .CO({\skd_data_reg[data][15]_i_8_n_0 ,\skd_data_reg[data][15]_i_8_n_1 ,\skd_data_reg[data][15]_i_8_n_2 ,\skd_data_reg[data][15]_i_8_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][15]_i_15_n_0 ,\skd_data[data][15]_i_16_n_0 ,\skd_data[data][13]_i_7_n_0 ,\skd_data[data][15]_i_17_n_0 }),
        .O(\CPU/u_isu/res04_in [15:12]),
        .S({\skd_data[data][15]_i_18_n_0 ,\skd_data[data][15]_i_19_n_0 ,\skd_data[data][15]_i_20_n_0 ,\skd_data[data][15]_i_21_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][19]_i_10 
       (.CI(\skd_data_reg[data][15]_i_10_n_0 ),
        .CO({\skd_data_reg[data][19]_i_10_n_0 ,\skd_data_reg[data][19]_i_10_n_1 ,\skd_data_reg[data][19]_i_10_n_2 ,\skd_data_reg[data][19]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][19]_i_18_n_0 ,\skd_data[data][19]_i_19_n_0 ,\skd_data[data][19]_i_20_n_0 ,\CPU/u_isu/Src1 [16]}),
        .O(\CPU/u_isu/res05_in [19:16]),
        .S({\skd_data[data][19]_i_22_n_0 ,\skd_data[data][19]_i_23_n_0 ,\skd_data[data][19]_i_24_n_0 ,\skd_data[data][19]_i_25_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][19]_i_8 
       (.CI(\skd_data_reg[data][15]_i_8_n_0 ),
        .CO({\skd_data_reg[data][19]_i_8_n_0 ,\skd_data_reg[data][19]_i_8_n_1 ,\skd_data_reg[data][19]_i_8_n_2 ,\skd_data_reg[data][19]_i_8_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][19]_i_7_n_0 ,\skd_data[data][18]_i_8_n_0 ,\skd_data[data][17]_i_7_n_0 ,\skd_data[data][19]_i_13_n_0 }),
        .O(\CPU/u_isu/res04_in [19:16]),
        .S({\skd_data[data][19]_i_14_n_0 ,\skd_data[data][19]_i_15_n_0 ,\skd_data[data][19]_i_16_n_0 ,\skd_data[data][19]_i_17_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][23]_i_10 
       (.CI(\skd_data_reg[data][19]_i_10_n_0 ),
        .CO({\skd_data_reg[data][23]_i_10_n_0 ,\skd_data_reg[data][23]_i_10_n_1 ,\skd_data_reg[data][23]_i_10_n_2 ,\skd_data_reg[data][23]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][23]_i_19_n_0 ,\skd_data[data][23]_i_20_n_0 ,\skd_data[data][23]_i_21_n_0 ,\skd_data[data][23]_i_22_n_0 }),
        .O(\CPU/u_isu/res05_in [23:20]),
        .S({\skd_data[data][23]_i_23_n_0 ,\skd_data[data][23]_i_24_n_0 ,\skd_data[data][23]_i_25_n_0 ,\skd_data[data][23]_i_26_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][23]_i_9 
       (.CI(\skd_data_reg[data][19]_i_8_n_0 ),
        .CO({\skd_data_reg[data][23]_i_9_n_0 ,\skd_data_reg[data][23]_i_9_n_1 ,\skd_data_reg[data][23]_i_9_n_2 ,\skd_data_reg[data][23]_i_9_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][23]_i_13_n_0 ,\skd_data[data][22]_i_7_n_0 ,\skd_data[data][23]_i_14_n_0 ,\skd_data[data][20]_i_8_n_0 }),
        .O(\CPU/u_isu/res04_in [23:20]),
        .S({\skd_data[data][23]_i_15_n_0 ,\skd_data[data][23]_i_16_n_0 ,\skd_data[data][23]_i_17_n_0 ,\skd_data[data][23]_i_18_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][27]_i_10 
       (.CI(\skd_data_reg[data][23]_i_10_n_0 ),
        .CO({\skd_data_reg[data][27]_i_10_n_0 ,\skd_data_reg[data][27]_i_10_n_1 ,\skd_data_reg[data][27]_i_10_n_2 ,\skd_data_reg[data][27]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][27]_i_5_n_0 ,\skd_data[data][26]_i_7_n_0 ,\skd_data[data][27]_i_21_n_0 ,\skd_data[data][27]_i_22_n_0 }),
        .O(\CPU/u_isu/res05_in [27:24]),
        .S({\skd_data[data][27]_i_23_n_0 ,\skd_data[data][27]_i_24_n_0 ,\skd_data[data][27]_i_25_n_0 ,\skd_data[data][27]_i_26_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][27]_i_9 
       (.CI(\skd_data_reg[data][23]_i_9_n_0 ),
        .CO({\skd_data_reg[data][27]_i_9_n_0 ,\skd_data_reg[data][27]_i_9_n_1 ,\skd_data_reg[data][27]_i_9_n_2 ,\skd_data_reg[data][27]_i_9_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\CPU/u_isu/Src1 [27:26],\skd_data[data][27]_i_15_n_0 ,\skd_data[data][27]_i_16_n_0 }),
        .O(\CPU/u_isu/res04_in [27:24]),
        .S({\skd_data[data][27]_i_17_n_0 ,\skd_data[data][27]_i_18_n_0 ,\skd_data[data][27]_i_19_n_0 ,\skd_data[data][27]_i_20_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][31]_i_16 
       (.CI(\skd_data_reg[data][27]_i_9_n_0 ),
        .CO({\skd_data_reg[data][31]_i_16_n_1 ,\skd_data_reg[data][31]_i_16_n_2 ,\skd_data_reg[data][31]_i_16_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\skd_data[data][31]_i_29_n_0 ,\skd_data[data][31]_i_30_n_0 ,\skd_data[data][31]_i_31_n_0 }),
        .O(\CPU/u_isu/res04_in [31:28]),
        .S({\skd_data[data][31]_i_32_n_0 ,\skd_data[data][31]_i_33_n_0 ,\skd_data[data][31]_i_34_n_0 ,\skd_data[data][31]_i_35_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][31]_i_18 
       (.CI(\skd_data_reg[data][27]_i_10_n_0 ),
        .CO({\skd_data_reg[data][31]_i_18_n_1 ,\skd_data_reg[data][31]_i_18_n_2 ,\skd_data_reg[data][31]_i_18_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,\skd_data[data][31]_i_36_n_0 ,\skd_data[data][31]_i_37_n_0 ,\CPU/u_isu/Src1 [28]}),
        .O(\CPU/u_isu/res05_in [31:28]),
        .S({\skd_data[data][31]_i_39_n_0 ,\skd_data[data][31]_i_40_n_0 ,\skd_data[data][31]_i_41_n_0 ,\skd_data[data][31]_i_42_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][3]_i_10 
       (.CI(\<const0> ),
        .CO({\skd_data_reg[data][3]_i_10_n_0 ,\skd_data_reg[data][3]_i_10_n_1 ,\skd_data_reg[data][3]_i_10_n_2 ,\skd_data_reg[data][3]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][3]_i_21_n_0 ,\skd_data[data][3]_i_22_n_0 ,\skd_data[data][3]_i_23_n_0 ,\skd_data[data][3]_i_24_n_0 }),
        .O(\CPU/u_isu/res05_in [3:0]),
        .S({\skd_data[data][3]_i_25_n_0 ,\skd_data[data][3]_i_26_n_0 ,\skd_data[data][3]_i_27_n_0 ,\skd_data[data][3]_i_28_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][3]_i_9 
       (.CI(\<const0> ),
        .CO({\skd_data_reg[data][3]_i_9_n_0 ,\skd_data_reg[data][3]_i_9_n_1 ,\skd_data_reg[data][3]_i_9_n_2 ,\skd_data_reg[data][3]_i_9_n_3 }),
        .CYINIT(\<const1> ),
        .DI({\skd_data[data][3]_i_13_n_0 ,\skd_data[data][3]_i_14_n_0 ,\skd_data[data][3]_i_15_n_0 ,\skd_data[data][3]_i_16_n_0 }),
        .O(\CPU/u_isu/res04_in [3:0]),
        .S({\skd_data[data][3]_i_17_n_0 ,\skd_data[data][3]_i_18_n_0 ,\skd_data[data][3]_i_19_n_0 ,\skd_data[data][3]_i_20_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][7]_i_10 
       (.CI(\skd_data_reg[data][3]_i_10_n_0 ),
        .CO({\skd_data_reg[data][7]_i_10_n_0 ,\skd_data_reg[data][7]_i_10_n_1 ,\skd_data_reg[data][7]_i_10_n_2 ,\skd_data_reg[data][7]_i_10_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][7]_i_21_n_0 ,\skd_data[data][7]_i_22_n_0 ,\skd_data[data][7]_i_23_n_0 ,\skd_data[data][7]_i_24_n_0 }),
        .O(\CPU/u_isu/res05_in [7:4]),
        .S({\skd_data[data][7]_i_25_n_0 ,\skd_data[data][7]_i_26_n_0 ,\skd_data[data][7]_i_27_n_0 ,\skd_data[data][7]_i_28_n_0 }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \skd_data_reg[data][7]_i_9 
       (.CI(\skd_data_reg[data][3]_i_9_n_0 ),
        .CO({\skd_data_reg[data][7]_i_9_n_0 ,\skd_data_reg[data][7]_i_9_n_1 ,\skd_data_reg[data][7]_i_9_n_2 ,\skd_data_reg[data][7]_i_9_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\skd_data[data][7]_i_13_n_0 ,\skd_data[data][7]_i_14_n_0 ,\skd_data[data][7]_i_15_n_0 ,\skd_data[data][7]_i_16_n_0 }),
        .O(\CPU/u_isu/res04_in [7:4]),
        .S({\skd_data[data][7]_i_17_n_0 ,\skd_data[data][7]_i_18_n_0 ,\skd_data[data][7]_i_19_n_0 ,\skd_data[data][7]_i_20_n_0 }));
  LUT5 #(
    .INIT(32'h00300020)) 
    skd_valid_i_1
       (.I0(\CPU/ifu_isu_core_valid ),
        .I1(\CPU/redirect_valid_q ),
        .I2(\CPU/u_skd_ifu_isu/reg_valid ),
        .I3(\CPU/isu_ifu_ready ),
        .I4(\CPU/u_skd_ifu_isu/skd_valid_reg_n_0 ),
        .O(skd_valid_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair15" *) 
  LUT5 #(
    .INIT(32'hDDD00000)) 
    skd_valid_i_1__0
       (.I0(reg_valid_i_2__3_n_0),
        .I1(\CPU/u_skd_isu_alu/skd_valid_reg_n_0 ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/bse_isu_valid ),
        .I4(\CPU/alu_isu_valid ),
        .O(skd_valid_i_1__0_n_0));
  (* SOFT_HLUTNM = "soft_lutpair46" *) 
  LUT5 #(
    .INIT(32'hE0EE0000)) 
    skd_valid_i_1__1
       (.I0(\CPU/u_mul/reg_s2_valid ),
        .I1(\CPU/u_skd_mul_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/alu_isu_valid ),
        .I3(reg_valid_i_2__2_n_0),
        .I4(\CPU/mul_isu_valid ),
        .O(skd_valid_i_1__1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair91" *) 
  LUT4 #(
    .INIT(16'hE000)) 
    skd_valid_i_1__2
       (.I0(\CPU/bse_isu_mem_valid ),
        .I1(\CPU/u_skd_bse_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/bse_isu_valid ),
        .O(skd_valid_i_1__2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair94" *) 
  LUT4 #(
    .INIT(16'h0E00)) 
    skd_valid_i_1__3
       (.I0(\CPU/u_urt/rsp_valid_q_reg_n_0 ),
        .I1(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I2(\CPU/isu_urt_ready ),
        .I3(\CPU/urt_isu_valid ),
        .O(skd_valid_i_1__3_n_0));
  LUT5 #(
    .INIT(32'h00000001)) 
    skd_valid_i_2
       (.I0(rst),
        .I1(\CPU/bse_isu_valid ),
        .I2(\CPU/ext_isu_valid ),
        .I3(\CPU/mul_isu_valid ),
        .I4(\CPU/alu_isu_valid ),
        .O(\CPU/isu_urt_ready ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[0]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[0]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [24]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [16]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [0]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[0]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [8]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [0]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[0]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[1]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[1]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [25]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [17]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [1]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[1]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [9]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [1]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[1]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[2]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[2]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [26]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [18]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [2]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[2]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [10]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [2]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[2]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[3]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[3]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [27]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [19]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [3]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[3]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [11]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [3]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[3]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[4]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[4]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [28]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [20]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [4]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[4]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [12]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [4]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[4]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[5]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[5]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [29]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [21]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [5]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[5]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [13]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [5]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[5]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[6]_i_1 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[6]_i_2_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [30]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [22]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [6]));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[6]_i_2 
       (.I0(\CPU/u_isu/redirect_flush4 [14]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [6]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[6]_i_2_n_0 ));
  LUT4 #(
    .INIT(16'h8000)) 
    \tx_data_q[7]_i_1 
       (.I0(\CPU/u_urt/req_fire ),
        .I1(\CPU/u_urt/tx_on_q_reg_n_0 ),
        .I2(\CPU/isu_bse_req_data[wen] ),
        .I3(\CPU/u_urt/req_data ),
        .O(\CPU/u_urt/tx_data_q ));
  LUT6 #(
    .INIT(64'hAAAAA888A888A888)) 
    \tx_data_q[7]_i_2 
       (.I0(\tx_data_q[7]_i_5_n_0 ),
        .I1(\tx_data_q[7]_i_6_n_0 ),
        .I2(\CPU/isu_bse_req_data[wdata] [31]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .I4(\CPU/isu_bse_req_data[wdata] [23]),
        .I5(\CPU/isu_bse_req_data[strb] [2]),
        .O(\CPU/u_urt/req_wbyte [7]));
  LUT6 #(
    .INIT(64'h0010001000000010)) 
    \tx_data_q[7]_i_3 
       (.I0(rst),
        .I1(\tx_data_q[7]_i_7_n_0 ),
        .I2(reg_valid_i_5_n_0),
        .I3(req_src_i_4_n_0),
        .I4(\CPU/u_skd_urt_isu/skd_valid_reg_n_0 ),
        .I5(\tx_data_q[7]_i_8_n_0 ),
        .O(\CPU/u_urt/req_fire ));
  LUT5 #(
    .INIT(32'h00000001)) 
    \tx_data_q[7]_i_4 
       (.I0(\CPU/isu_bse_req_data[addr] [2]),
        .I1(\CPU/isu_bse_req_data[addr] [3]),
        .I2(\req_addr_reg[3]_i_2_n_6 ),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\CPU/u_urt/req_data ));
  LUT4 #(
    .INIT(16'h0441)) 
    \tx_data_q[7]_i_5 
       (.I0(\skd_data[data][31]_i_3__0_n_0 ),
        .I1(\req_addr_reg[3]_i_2_n_6 ),
        .I2(\CPU/isu_bse_req_data[strb] [2]),
        .I3(\CPU/isu_bse_req_data[strb] [3]),
        .O(\tx_data_q[7]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h0030003200300030)) 
    \tx_data_q[7]_i_6 
       (.I0(\CPU/u_isu/redirect_flush4 [15]),
        .I1(\req_wdata[15]_i_2_n_0 ),
        .I2(\CPU/u_isu/redirect_flush4 [7]),
        .I3(\req_addr_reg[3]_i_2_n_6 ),
        .I4(\req_addr_reg[3]_i_2_n_7 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(\tx_data_q[7]_i_6_n_0 ));
  LUT4 #(
    .INIT(16'hEDFD)) 
    \tx_data_q[7]_i_7 
       (.I0(\CPU/u_isu/Rsrc1_h1 [24]),
        .I1(\skd_data[data][31]_i_14_n_0 ),
        .I2(\CPU/u_isu/Rsrc1_h1 [23]),
        .I3(\CPU/u_isu/Rsrc1_h1 [22]),
        .O(\tx_data_q[7]_i_7_n_0 ));
  LUT2 #(
    .INIT(4'hB)) 
    \tx_data_q[7]_i_8 
       (.I0(\CPU/isu_bse_req_data[wen] ),
        .I1(\CPU/u_urt/rsp_valid_q_reg_n_0 ),
        .O(\tx_data_q[7]_i_8_n_0 ));
  LUT4 #(
    .INIT(16'hBF80)) 
    tx_on_q_i_1
       (.I0(\CPU/u_urt/req_wbyte [0]),
        .I1(tx_on_q_i_2_n_0),
        .I2(\CPU/u_urt/req_fire ),
        .I3(\CPU/u_urt/tx_on_q_reg_n_0 ),
        .O(tx_on_q_i_1_n_0));
  LUT6 #(
    .INIT(64'h0000000002000000)) 
    tx_on_q_i_2
       (.I0(\CPU/isu_bse_req_data[wen] ),
        .I1(\CPU/isu_bse_req_data[addr] [2]),
        .I2(\CPU/isu_bse_req_data[addr] [3]),
        .I3(\req_addr_reg[3]_i_2_n_7 ),
        .I4(\req_addr_reg[3]_i_2_n_6 ),
        .I5(\skd_data[data][31]_i_3__0_n_0 ),
        .O(tx_on_q_i_2_n_0));
  LUT5 #(
    .INIT(32'h20000000)) 
    tx_start_q_i_1
       (.I0(\CPU/u_urt/req_data ),
        .I1(rst),
        .I2(\CPU/u_urt/tx_on_q_reg_n_0 ),
        .I3(\CPU/isu_bse_req_data[wen] ),
        .I4(\CPU/u_urt/req_fire ),
        .O(tx_start_q_i_1_n_0));
  OBUF txd_OBUF_inst
       (.I(txd_OBUF),
        .O(txd));
  LUT6 #(
    .INIT(64'hFFFFFFFFFD01FFFF)) 
    txd_OBUF_inst_i_1
       (.I0(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[1] ),
        .I1(txd_OBUF_inst_i_2_n_0),
        .I2(txd_OBUF_inst_i_3_n_0),
        .I3(\CPU/u_urt/u_async_transmitter/TxD_shift_reg_n_0_[0] ),
        .I4(\CPU/u_urt/tx_on_q_reg_n_0 ),
        .I5(rst),
        .O(txd_OBUF));
  LUT4 #(
    .INIT(16'hFFFE)) 
    txd_OBUF_inst_i_2
       (.I0(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[6] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[7] ),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[9] ),
        .I3(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[8] ),
        .O(txd_OBUF_inst_i_2_n_0));
  LUT4 #(
    .INIT(16'hFFFE)) 
    txd_OBUF_inst_i_3
       (.I0(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[2] ),
        .I1(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[3] ),
        .I2(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[4] ),
        .I3(\CPU/u_urt/u_async_transmitter/FSM_onehot_TxD_state_reg_n_0_[5] ),
        .O(txd_OBUF_inst_i_3_n_0));
  (* SOFT_HLUTNM = "soft_lutpair97" *) 
  LUT4 #(
    .INIT(16'h8FE0)) 
    \u_async_receiver/Filter_cnt[0]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/p_0_in8_in ),
        .I1(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[1] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I3(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[0] ),
        .O(\u_async_receiver/Filter_cnt[0]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair97" *) 
  LUT4 #(
    .INIT(16'hECC4)) 
    \u_async_receiver/Filter_cnt[1]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I1(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[1] ),
        .I2(\CPU/u_urt/u_async_receiver/Filter_cnt_reg_n_0_[0] ),
        .I3(\CPU/u_urt/u_async_receiver/p_0_in8_in ),
        .O(\u_async_receiver/Filter_cnt[1]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair98" *) 
  LUT3 #(
    .INIT(8'h1A)) 
    \u_async_receiver/OversamplingCnt[0]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingCnt0 ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .O(\u_async_receiver/OversamplingCnt[0]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair98" *) 
  LUT4 #(
    .INIT(16'h06AA)) 
    \u_async_receiver/OversamplingCnt[1]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt0 ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .O(\u_async_receiver/OversamplingCnt[1]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h006AAAAA)) 
    \u_async_receiver/OversamplingCnt[2]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[2] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[1] ),
        .I2(\CPU/u_urt/u_async_receiver/OversamplingCnt_reg_n_0_[0] ),
        .I3(\CPU/u_urt/u_async_receiver/OversamplingCnt0 ),
        .I4(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .O(\u_async_receiver/OversamplingCnt[2]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'hB8)) 
    \u_async_receiver/RxD_sync[1]_i_1 
       (.I0(\CPU/u_urt/u_async_receiver/RxD_sync_reg_n_0_[0] ),
        .I1(\CPU/u_urt/u_async_receiver/OversamplingTick ),
        .I2(\CPU/u_urt/u_async_receiver/p_0_in8_in ),
        .O(\u_async_receiver/RxD_sync[1]_i_1_n_0 ));
  (* IMPORTED_FROM = "/nfs/home/hugezhi/personal/preT2026144300010292/fpga/thinpad_top_144.444444MHz_20260727_163737/tcl/syn/AlternateRoutability/ip/clk_boost/clk_boost.dcp" *) 
  (* IMPORTED_TYPE = "CHECKPOINT" *) 
  (* IS_IMPORTED *) 
  clk_boost u_clk_boost
       (.clk_in1(clk_50M),
        .clk_out1(clk),
        .locked(locked),
        .reset(reset_btn_IBUF));
endmodule

`endif
