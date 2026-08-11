# Open an existing thinpad_top project and define `FREQ so CFG.svh's
# CLK_FREQ matches the generated clock.  This keeps run_vivado/flow
# untouched: the isolated build script calls this between project creation
# and implementation.
#
# Usage:
#   vivado -mode batch -source set_freq_define.tcl -tclargs <PROJECT.XPR> <FREQ_MHZ>

if {$argc != 2} {
    puts stderr "Usage: vivado -mode batch -source set_freq_define.tcl -tclargs <PROJECT.XPR> <FREQ_MHZ>"
    exit 2
}

set project_path [lindex $argv 0]
set freq_mhz [lindex $argv 1]
if {![string is double -strict $freq_mhz] || [expr {$freq_mhz <= 0.0}]} {
    puts stderr "ERROR: FREQ_MHZ must be a positive number, got '$freq_mhz'"
    exit 2
}
set freq_hz [expr {int(round($freq_mhz * 1000000.0))}]

open_project $project_path
set_property verilog_define [list FREQ=$freq_hz] [get_filesets sources_1]
puts "Set verilog_define FREQ=$freq_hz on [get_filesets sources_1]"
close_project
exit 0
