# Generate the clk_wiz IP used by src/soc/thinpad_top.sv.
# Usage:
#   vivado -mode batch -source generate_clk_boost.tcl -tclargs <FREQ_MHZ> [OUTPUT_ROOT]
# OUTPUT_ROOT defaults to the repository root; when given, the IP is written
# to <OUTPUT_ROOT>/src/soc/xilinx_ip/clk_boost (isolated build directories).

if {$argc < 1 || $argc > 2} {
    puts stderr "Usage: vivado -mode batch -source generate_clk_boost.tcl -tclargs <FREQ_MHZ> \[OUTPUT_ROOT\]"
    exit 2
}

set freq_mhz [lindex $argv 0]
if {![string is double -strict $freq_mhz] || [expr {$freq_mhz <= 0.0}]} {
    puts stderr "ERROR: FREQ_MHZ must be a positive number, got '$freq_mhz'"
    exit 2
}
# Keep the XCI text stable across invocations (Vivado otherwise writes the
# same value with a different number of trailing zeroes).
set freq_mhz [format "%.6f" $freq_mhz]

if {$argc == 2} {
    set repo_root [file normalize [lindex $argv 1]]
} else {
    set repo_root [file normalize [file join [file dirname [info script]] .. ..]]
}
set ip_root [file join $repo_root src soc xilinx_ip]
set ip_dir  [file join $ip_root clk_boost]
# Generate in a private staging directory first.  `create_ip` may leave
# simulation netlists, synthesis targets, and auxiliary metadata beside the
# XCI; those files are derived products and must not become RTL sources when
# the normal project flow recursively scans this tree.
set stage_root [file join $repo_root .clk_boost_ipgen]
set stage_dir  [file join $stage_root clk_boost]
set part xc7a200tfbg676-2

# Keep the checked-in IP directory deterministic: only the XCI/XCIX
# description is copied there after generation.
file delete -force $ip_dir
file delete -force $stage_root
file mkdir $ip_root
file mkdir $stage_root

create_project -in_memory -part $part

create_ip \
    -name clk_wiz \
    -vendor xilinx.com \
    -library ip \
    -version 6.0 \
    -module_name clk_boost \
    -dir $stage_root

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

# Keep only the IP configuration in the source tree.  The standard project
# flow generates output products in its own run directory; copying anything
# else here makes the recursive RTL scan treat clk_wiz implementation files as
# design sources.
set descriptions [concat \
    [glob -nocomplain -types f [file join $stage_dir *.xci]] \
    [glob -nocomplain -types f [file join $stage_dir *.xcix]]]
if {[llength $descriptions] == 0} {
    puts stderr "ERROR: clk_boost generation did not produce an XCI/XCIX description"
    close_project
    file delete -force $stage_root
    exit 1
}
file mkdir $ip_dir
foreach description $descriptions {
    file copy -force $description [file join $ip_dir [file tail $description]]
}
file delete -force $stage_root

puts "Generated clk_boost IP at $ip_dir"
puts "Requested output frequency: ${freq_mhz} MHz"
close_project
exit 0
