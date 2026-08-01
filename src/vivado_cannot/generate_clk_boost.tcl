# Generate the clk_wiz IP used by src/soc/thinpad_top.sv.
# Usage:
#   vivado -mode batch -source generate_clk_boost.tcl -tclargs <FREQ_MHZ>

if {$argc != 1} {
    puts stderr "Usage: vivado -mode batch -source generate_clk_boost.tcl -tclargs <FREQ_MHZ>"
    exit 2
}

set freq_mhz [lindex $argv 0]
if {![string is double -strict $freq_mhz] || [expr {$freq_mhz <= 0.0}]} {
    puts stderr "ERROR: FREQ_MHZ must be a positive number, got '$freq_mhz'"
    exit 2
}

set repo_root [file normalize [file join [file dirname [info script]] .. ..]]
set ip_root [file join $repo_root src soc xilinx_ip]
set ip_dir  [file join $ip_root clk_boost]
set part xc7a200tfbg676-2

# This directory is dedicated to the generated clk_boost IP.
file delete -force $ip_dir
file mkdir $ip_root

create_project -in_memory -part $part

create_ip \
    -name clk_wiz \
    -vendor xilinx.com \
    -library ip \
    -version 6.0 \
    -module_name clk_boost \
    -dir $ip_root

set_property -dict [list \
    CONFIG.PRIM_IN_FREQ {50.000} \
    CONFIG.PRIMARY_PORT {clk_in1} \
    CONFIG.USE_RESET {true} \
    CONFIG.RESET_PORT {reset} \
    CONFIG.RESET_TYPE {ACTIVE_HIGH} \
    CONFIG.CLKOUT1_USED {true} \
    CONFIG.CLK_OUT1_PORT {clk_out1} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $freq_mhz \
    CONFIG.USE_LOCKED {true} \
    CONFIG.LOCKED_PORT {locked} \
] [get_ips clk_boost]

# Keep only the IP configuration in the source tree. The standard project flow
# generates output products in its IP run; pre-generating them here makes the
# recursive RTL scan treat clk_wiz implementation files as design sources.

puts "Generated clk_boost IP at $ip_dir"
puts "Requested output frequency: ${freq_mhz} MHz"
close_project
exit 0
