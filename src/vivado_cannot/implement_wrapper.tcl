# Generate and implement a registered wrapper around one RTL module.
#
# Usage:
#   vivado -mode batch -source implement_wrapper.tcl -tclargs <MODULE> <FREQ_MHZ>
#
# The wrapper forwards clk/rst directly.  Every other input is captured on
# posedge clk before it reaches the DUT, and every DUT output is captured on
# posedge clk before it reaches the wrapper output.

if {$argc != 2} {
    puts stderr "Usage: vivado -mode batch -source implement_wrapper.tcl -tclargs <MODULE> <FREQ_MHZ>"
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
set report_dir [file normalize [file join $repo_root fpga "${timestamp}_${top_module}_Wrapper_${freq_mhz}"]]
set build_path [file join $report_dir build]
set build_src_root [file join $build_path src]
set build_soc_path [file join $build_src_root soc]
set project_path [file join $report_dir project]
set project_name wrapper_impl
set part xc7a200tfbg676-2
set period_ns [expr {1000.0 / $freq_mhz}]
set wrapper_module "${top_module}_Wrapper"

# Allow Vivado synthesis, placement, and routing to use up to 32 threads.
set_param general.maxThreads 32

proc find_module_header {source_files module_name} {
    set pattern [format {module[[:space:]]+%s[[:space:]]*} $module_name]
    foreach source_file $source_files {
        set input [open $source_file r]
        set contents [read $input]
        close $input
        if {![regexp -indices -expanded -- $pattern $contents match]} {
            continue
        }

        set cursor [expr {[lindex $match 1] + 1}]
        set open_paren [string first "(" $contents $cursor]
        if {$open_paren < 0} {
            continue
        }

        # Skip an optional parameter list before the ANSI port list.
        set prefix [string trim [string range $contents $cursor [expr {$open_paren - 1}]]]
        if {[string first "#" $prefix] >= 0} {
            set depth 0
            for {set i $open_paren} {$i < [string length $contents]} {incr i} {
                set character [string index $contents $i]
                if {$character eq "("} { incr depth }
                if {$character eq ")"} {
                    incr depth -1
                    if {$depth == 0} {
                        set cursor [expr {$i + 1}]
                        set open_paren [string first "(" $contents $cursor]
                        break
                    }
                }
            }
        }
        if {$open_paren < 0} {
            continue
        }

        set depth 0
        set close_paren -1
        for {set i $open_paren} {$i < [string length $contents]} {incr i} {
            set character [string index $contents $i]
            if {$character eq "("} { incr depth }
            if {$character eq ")"} {
                incr depth -1
                if {$depth == 0} {
                    set close_paren $i
                    break
                }
            }
        }
        if {$close_paren >= 0 &&
            [string trim [string range $contents [expr {$close_paren + 1}] [expr {$close_paren + 2}]]] eq ";"} {
            return [dict create \
                source_file $source_file \
                port_text [string range $contents [expr {$open_paren + 1}] [expr {$close_paren - 1}]]]
        }
    }
    error "module '$module_name' was not found in src/soc"
}

proc parse_port_decl {decl direction type} {
    set decl [string trim $decl]
    if {$decl eq ""} {
        return {}
    }

    # Strip line comments before normalizing the ANSI port declaration.
    regsub {//[^\r\n]*} $decl {} decl
    regsub -all {[[:space:]]+} $decl { } decl
    set decl [string trim $decl]
    if {$decl eq ""} {
        return {}
    }

    if {[regexp {^(input|output|inout)[[:space:]]+(.+)$} $decl -> direction rest]} {
        if {$direction eq "inout"} {
            error "inout ports are not supported by the generated wrapper: '$decl'"
        }
        set type {}
        set suffix {}
        if {[regexp {^(.*[[:space:]])([A-Za-z_][A-Za-z0-9_]*)$} $rest -> type name]} {
            set type [string trim $type]
            set suffix {}
        } elseif {[regexp {^([A-Za-z_][A-Za-z0-9_]*)$} $rest -> name]} {
            set type logic
        } else {
            error "cannot parse port declaration '$decl'"
        }
    } else {
        if {$direction eq ""} {
            error "port declaration has no direction: '$decl'"
        }
        set rest $decl
        set suffix {}
        if {[regexp {^([A-Za-z_][A-Za-z0-9_]*)$} $rest -> name]} {
            # Use the type from the preceding ANSI declaration.
        } else {
            error "cannot parse continued port declaration '$decl'"
        }
    }

    if {$type eq ""} {
        set type logic
    }
    return [dict create \
        direction $direction \
        type [string trim $type] \
        name $name \
        suffix [string trim $suffix]]
}

proc parse_ports {port_text} {
    set ports {}
    set direction {}
    set type {}
    foreach raw_decl [split $port_text ","] {
        set port [parse_port_decl $raw_decl $direction $type]
        if {$port eq ""} {
            continue
        }
        set direction [dict get $port direction]
        set type [dict get $port type]
        lappend ports $port
    }
    return $ports
}

file mkdir $report_dir

set rtl_files {}
foreach rtl_file [glob -nocomplain \
    [file join $repo_root src soc *.sv] \
    [file join $repo_root src soc *.v]] {
    if {[file tail $rtl_file] ne "thinpad_top.sv"} {
        lappend rtl_files $rtl_file
    }
}
set module_info [find_module_header $rtl_files $top_module]
set module_ports [parse_ports [dict get $module_info port_text]]
set has_clk 0
set has_rst 0
set registered_inputs {}
set registered_outputs {}
foreach port $module_ports {
    set name [dict get $port name]
    set direction [dict get $port direction]
    if {$name eq "clk"} {
        set has_clk 1
    } elseif {$name eq "rst"} {
        set has_rst 1
    } elseif {$direction eq "input"} {
        lappend registered_inputs $port
    } elseif {$direction eq "output"} {
        lappend registered_outputs $port
    }
}
if {!$has_clk} {
    error "module '$top_module' has no input named clk"
}

set wrapper_path [file join $report_dir "${wrapper_module}.sv"]
set wrapper_file [open $wrapper_path w]
puts $wrapper_file "`include \"CFG.svh\""
puts $wrapper_file "`include \"ISA.svh\""
puts $wrapper_file "`include \"BUS.svh\""
puts $wrapper_file "import CFG::*;"
puts $wrapper_file "import ISA::*;"
puts $wrapper_file "import BUS::*;"
puts $wrapper_file ""
puts $wrapper_file "module $wrapper_module ("
set port_index 0
foreach port $module_ports {
    set direction [dict get $port direction]
    set type [dict get $port type]
    set name [dict get $port name]
    set suffix [dict get $port suffix]
    set declaration "$direction $type $name$suffix"
    set comma [expr {$port_index + 1 < [llength $module_ports] ? "," : ""}]
    puts $wrapper_file "    $declaration$comma"
    incr port_index
}
puts $wrapper_file ");"
puts $wrapper_file ""

foreach port $registered_inputs {
    set type [dict get $port type]
    set name [dict get $port name]
    set suffix [dict get $port suffix]
    puts $wrapper_file "$type __src_$name$suffix;"
}
foreach port $registered_outputs {
    set type [dict get $port type]
    set name [dict get $port name]
    set suffix [dict get $port suffix]
    puts $wrapper_file "$type __dut_$name$suffix;"
}
puts $wrapper_file ""

if {[llength $registered_inputs] > 0} {
    puts $wrapper_file "always_ff @(posedge clk) begin"
    if {$has_rst} {
        puts $wrapper_file "    if (rst) begin"
        foreach port $registered_inputs {
            puts $wrapper_file "        __src_[dict get $port name] <= '0;"
        }
        puts $wrapper_file "    end else begin"
        set indent "        "
    } else {
        set indent "    "
    }
    foreach port $registered_inputs {
        set name [dict get $port name]
        puts $wrapper_file "${indent}__src_$name <= $name;"
    }
    if {$has_rst} {
        puts $wrapper_file "    end"
    }
    puts $wrapper_file "end"
    puts $wrapper_file ""
}

if {[llength $registered_outputs] > 0} {
    puts $wrapper_file "always_ff @(posedge clk) begin"
    if {$has_rst} {
        puts $wrapper_file "    if (rst) begin"
        foreach port $registered_outputs {
            puts $wrapper_file "        [dict get $port name] <= '0;"
        }
        puts $wrapper_file "    end else begin"
        set indent "        "
    } else {
        set indent "    "
    }
    foreach port $registered_outputs {
        set name [dict get $port name]
        puts $wrapper_file "${indent}$name <= __dut_$name;"
    }
    if {$has_rst} {
        puts $wrapper_file "    end"
    }
    puts $wrapper_file "end"
    puts $wrapper_file ""
}

puts $wrapper_file "$top_module dut ("
set port_index 0
foreach port $module_ports {
    set direction [dict get $port direction]
    set name [dict get $port name]
    if {$name eq "clk" || $name eq "rst"} {
        set connected $name
    } elseif {$direction eq "input"} {
        set connected "__src_$name"
    } else {
        set connected "__dut_$name"
    }
    set comma [expr {$port_index + 1 < [llength $module_ports] ? "," : ""}]
    puts $wrapper_file "    .${name}(${connected})$comma"
    incr port_index
}
puts $wrapper_file ");"
puts $wrapper_file "endmodule"
close $wrapper_file

# Freeze the RTL and generated wrapper before creating the Vivado project.
# All synthesis inputs below come from this per-run build snapshot, so later
# edits to src/soc cannot change an implementation already in progress.
file mkdir $build_src_root
file copy -force [file join $repo_root src soc] $build_src_root
set build_wrapper_path [file join $build_soc_path "${wrapper_module}.sv"]
file rename -force $wrapper_path $build_wrapper_path
set wrapper_path $build_wrapper_path

set rtl_files {}
foreach rtl_file [glob -nocomplain \
    [file join $build_soc_path *.sv] \
    [file join $build_soc_path *.v]] {
    set rtl_name [file tail $rtl_file]
    if {$rtl_name ne "thinpad_top.sv" && $rtl_name ne "${wrapper_module}.sv"} {
        lappend rtl_files $rtl_file
    }
}

# Create the project with the object module and generated wrapper as the only
# possible hierarchy.  The board-level thinpad_top is deliberately excluded,
# and every source path points into the immutable build snapshot above.
create_project -force $project_name $project_path -part $part
add_files -scan_for_includes $rtl_files
add_files -scan_for_includes $wrapper_path
set_property verilog_define [list FREQ=$freq_hz] [current_fileset]

set xdc_path [file join $report_dir clock.xdc]
set xdc_file [open $xdc_path w]
puts $xdc_file [format {create_clock -name clk -period %.6f [get_ports clk]} $period_ns]
close $xdc_file
add_files -fileset constrs_1 -quiet $xdc_path

set_property top $wrapper_module [current_fileset]
update_compile_order -fileset sources_1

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

# Report the timing that matters for the wrapper itself: the paths ending at
# the D pins of the output registers.  The generated __dut_* nets drive these
# registers, so this excludes the output-buffer delay and captures the actual
# DUT-to-wrapper-register timing.  Also emit one report per wrapper output
# signal to make it easy to identify the worst output field.
set wrapper_reg_pins {}
set wrapper_reg_timing [file join $report_dir wrapper_register_timing.rpt]
set wrapper_reg_file [open $wrapper_reg_timing w]
puts $wrapper_reg_file "Wrapper output-register timing (D-pin endpoints)"
puts $wrapper_reg_file "Generated from __dut_* signals; one worst path per output signal follows."
puts $wrapper_reg_file ""
close $wrapper_reg_file

foreach port $registered_outputs {
    set name [dict get $port name]
    set d_pins [get_pins -hier -quiet "${name}_reg*/D"]
    if {[llength $d_pins] == 0} {
        puts "WARNING: No output-register D pins found for $name"
        continue
    }
    foreach pin $d_pins {
        lappend wrapper_reg_pins $pin
    }
    set signal_report [file join $report_dir "wrapper_register_${name}.rpt"]
    report_timing -delay_type max -from [all_registers] \
        -to $d_pins -max_paths 1 -nworst 1 -sort_by slack \
        -file $signal_report
}

if {[llength $wrapper_reg_pins] > 0} {
    report_timing -delay_type max -from [all_registers] \
        -to $wrapper_reg_pins -max_paths [llength $wrapper_reg_pins] \
        -nworst 1 -sort_by slack -file $wrapper_reg_timing
} else {
    set wrapper_reg_file [open $wrapper_reg_timing a]
    puts $wrapper_reg_file "No wrapper output-register D pins were found."
    close $wrapper_reg_file
}

puts "Generated wrapper: $wrapper_path"
puts "Reports written to $report_dir"
puts "  [file join $report_dir utilization.rpt]"
puts "  [file join $report_dir timing_summary.rpt]"
puts "  [file join $report_dir delay_calculation.rpt]"
puts "  [file join $report_dir wrapper_register_timing.rpt]"

close_project
exit 0
