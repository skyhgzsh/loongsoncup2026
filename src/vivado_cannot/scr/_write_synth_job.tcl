# _write_synth_job.tcl -- proc for generating synthesis sub-job TCL
# Sourced by parallel_part.tcl

proc write_synth_job {directive out_prefix} {
    global rtl_read_block PART TOP_NAME FREQ_HZ CLK_PERIOD WNS_DIR \
           opt_dirs wns_eps tns_eps wns_max BUILD_DIR
    set job_dir  [file join $BUILD_DIR syn]
    set job_tcl  [file join $job_dir "syn_${directive}.tcl"]
    set dcp      [file join $DCP_DIR syn $directive "${directive}.dcp"]
    set f [open $job_tcl w]

    puts $f "set CLK_PERIOD $CLK_PERIOD"
    puts $f "set wns_eps $wns_eps; set tns_eps $tns_eps; set wns_max $wns_max"

    # -- get_wns ---------------------------------------------------
    puts $f "proc get_wns {} \{"
    puts $f {    set p [get_timing_paths -max_paths 1 -nworst 1 -setup -quiet]}
    puts $f {    if {[llength $p] == 0} { return 999.0 }}
    puts $f {    set s [get_property -quiet SLACK [lindex $p 0]]}
    puts $f {    if {$s eq ""} { return 999.0 }}
    puts $f {    return $s}
    puts $f "\}"

    # -- get_tns ---------------------------------------------------
    puts $f "proc get_tns {} \{"
    puts $f {    set tns 0.0}
    puts $f {    set paths [get_timing_paths -max_paths 1000 -nworst 1 -setup -quiet]}
    puts $f {    if {[llength $paths] == 0} { return 0.0 }}
    puts $f "    foreach p \$paths \{"
    puts $f {        set s [get_property -quiet SLACK $p]}
    puts $f "        if \{\$s ne \"\" && \[string is double -strict \$s\] && \$s < 0.0\} \{"
    puts $f {            set tns [expr {$tns + $s}]}
    puts $f "        \}"
    puts $f "    \}"
    puts $f {    return $tns}
    puts $f "\}"

    # -- synth design ----------------------------------------------
    puts $f "create_project -in_memory -part $PART"
    puts $f $rtl_read_block
    puts $f "set ok \[catch {synth_design -top $TOP_NAME -part $PART -directive $directive \\"
    puts $f "    -flatten_hierarchy full -global_retiming auto -fanout_limit 25 \\"
    puts $f "    -verilog_define \"FPGA=1\" -verilog_define \"FREQ=$FREQ_HZ\"} emsg\]"
    puts $f "if \{\$ok\} \{ set rf \[open \"[file join $WNS_DIR [file tail $out_prefix]_${directive}.wns]\" w\]"
    puts $f {    puts $rf "FAIL"; close $rf; exit 1 }
    puts $f "\}"
    puts $f {create_clock -period $CLK_PERIOD -name clk [get_ports clk]}

    # -- initial snapshot ------------------------------------------
    puts $f {set best [get_wns]; set best_tns [get_tns]}
    puts $f "write_checkpoint -force \{$dcp\}"

    # -- iterative opt_design loop ---------------------------------
    puts $f "for \{set i 1\} \{1\} \{incr i\} \{"
    puts $f {    set pre $best; set pre_tns $best_tns}
    puts $f "    set precp \{$dcp\_pre.dcp\}"
    puts $f {    write_checkpoint -force $precp}
    puts $f "    foreach d \{$opt_dirs\} \{"
    puts $f {        catch {opt_design -directive $d}}
    puts $f "    \}"
    puts $f {    catch {opt_design -aggressive_remap}}
    puts $f {    catch {opt_design -retarget}}
    puts $f {    set w [get_wns]; set t [get_tns]}
    puts $f "    if \{\$w < \$pre\} \{ close_design; open_checkpoint \$precp; set w \[get_wns\]; set best \$w; write_checkpoint -force \{$dcp\}; break \}"
    puts $f {    set wns_imp [expr {$w > $best + $wns_eps}]}
    puts $f {    set tns_imp [expr {$t > $best_tns + $tns_eps}]}
    puts $f "    if \{\$wns_imp || \$tns_imp\} \{ set best \$w; set best_tns \$t; write_checkpoint -force \{$dcp\} \} else \{ break \}"
    puts $f "\}"

    # -- final result ----------------------------------------------
    puts $f {set wns [get_wns]}
    puts $f "write_checkpoint -force \"${out_prefix}_${directive}.dcp\""
    puts $f "set rf \[open \"[file join $WNS_DIR [file tail $out_prefix]_${directive}.wns]\" w\]"
    puts $f {puts $rf $wns; close $rf; exit 0}
    close $f
    return [list $job_tcl $job_dir]
}
