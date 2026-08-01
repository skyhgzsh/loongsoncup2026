# Implement one RTL module as the Vivado top.
#
# Usage:
#   vivado -mode batch -source implement_fpga.tcl -tclargs <MODULE> <FREQ_MHZ>
#
# This flow is intentionally for submodules.  It does not add thinpad_top,
# board constraints, or the clk_boost IP.  It constrains a direct input named
# clk to the requested frequency and then follows the normal impl_1 flow.

if {$argc != 2} {
    puts stderr "Usage: vivado -mode batch -source implement_fpga.tcl -tclargs <MODULE> <FREQ_MHZ>"
    exit 2
}

set top_module [lindex $argv 0]
set freq_mhz   [lindex $argv 1]

if {![regexp {^[A-Za-z_][A-Za-z0-9_]*$} $top_module]} {
    puts stderr "ERROR: MODULE must be a Verilog identifier, got '$top_module'"
    exit 2
}
if {![string is double -strict $freq_mhz] || [expr {$freq_mhz <= 0.0}]} {
    puts stderr "ERROR: FREQ_MHZ must be a positive number, got '$freq_mhz'"
    exit 2
}
set freq_hz [expr {int(round($freq_mhz * 1000000.0))}]

set repo_root [file normalize [file join [file dirname [info script]] .. ..]]
set timestamp [clock format [clock seconds] -format {%Y%m%d-%H%M%S}]
set report_dir [file normalize [file join $repo_root fpga "${timestamp}-${top_module}-${freq_mhz}"]]
set project_path [file join $report_dir project]
set project_name fpga_impl
set part xc7a200tfbg676-2
set period_ns [expr {1000.0 / $freq_mhz}]

# Allow Vivado synthesis, placement, and routing to use up to 32 threads.
set_param general.maxThreads 32

file mkdir $report_dir

# Read RTL without the board-level top.  The object module is the actual
# synthesis/implementation top for this project.
set rtl_files {}
foreach rtl_file [glob -nocomplain \
    [file join $repo_root src soc *.sv] \
    [file join $repo_root src soc *.v]] {
    if {[file tail $rtl_file] ne "thinpad_top.sv"} {
        lappend rtl_files $rtl_file
    }
}

create_project -force $project_name $project_path -part $part
add_files -scan_for_includes $rtl_files
set_property verilog_define [list FREQ=$freq_hz] [current_fileset]

# This is the only clock constraint for a submodule implementation.
set xdc_path [file join $report_dir clock.xdc]
set xdc_file [open $xdc_path w]
puts $xdc_file [format {create_clock -name clk -period %.6f [get_ports clk]} $period_ns]
close $xdc_file
add_files -fileset constrs_1 -quiet $xdc_path

set_property top $top_module [current_fileset]
update_compile_order -fileset sources_1

# Match run_vivado/flow/implement_design.tcl: impl_1 pulls in synth_1,
# then performs placement and routing before the reports are generated.
set impl_run [get_runs impl_1]
reset_run $impl_run
launch_runs impl_1
wait_on_run impl_1

set impl_progress [get_property PROGRESS $impl_run]
set impl_status [get_property STATUS $impl_run]
puts "impl_1 progress: $impl_progress"
puts "impl_1 status: $impl_status"

if {$impl_progress ne "100%"} {
    puts stderr "ERROR: Implementation did not complete."
    close_project
    exit 1
}
if {[string first "ERROR" $impl_status] >= 0} {
    puts stderr "ERROR: Implementation failed: $impl_status"
    close_project
    exit 1
}
if {[string first "Failed Timing" $impl_status] >= 0} {
    puts "WARNING: Implementation completed with timing violations."
} elseif {[string first "Failed" $impl_status] >= 0} {
    puts stderr "ERROR: Implementation failed: $impl_status"
    close_project
    exit 1
}

open_run impl_1
report_utilization \
    -file [file join $report_dir utilization.rpt] \
    -pb   [file join $report_dir utilization.pb]
report_timing_summary -delay_type min_max -report_unconstrained \
    -file [file join $report_dir timing_summary.rpt]
set delay_report [file join $report_dir delay_calculation.rpt]
if {[catch {report_delay_calculation -output_ports -file $delay_report} delay_error]} {
    puts "WARNING: report_delay_calculation is unavailable in this Vivado version: $delay_error"
    puts "WARNING: Writing output-port timing fallback to $delay_report"
    report_timing -delay_type max -max_paths 100 -to [all_outputs] -file $delay_report
}

puts "Reports written to $report_dir"
puts "  [file join $report_dir utilization.rpt]"
puts "  [file join $report_dir timing_summary.rpt]"
puts "  [file join $report_dir delay_calculation.rpt]"

close_project
exit 0
