# _write_impl_job.tcl -- proc for generating place/route sub-job TCL
# Sourced by parallel_part.tcl

proc write_impl_job {directive out_prefix cmd phys_dirs base_dcp extra overclock} {
    global CLK_PERIOD wns_eps tns_eps wns_max shared_tcl BUILD_DIR WNS_DIR
    set tag     [expr {$cmd eq "route_design" ? "rot" : "plc"}]
    set job_dir [file join $BUILD_DIR [string tolower $tag]]
    set job_tcl [file join $job_dir "${tag}_${directive}.tcl"]

    # reroute=1 only for route_design (re-route after each phys_opt iter)
    set reroute [expr {$cmd eq "route_design" ? 1 : 0}]

    set f [open $job_tcl w]
    puts $f [format {set CLK_PERIOD %s} $CLK_PERIOD]
    puts $f "set wns_eps $wns_eps; set tns_eps $tns_eps; set wns_max $wns_max"
    puts $f "set OVERCLOCK $overclock"
    puts $f "set reroute $reroute"
    puts $f [format {set JOBDIR "%s"} [file join $DCP_DIR $tag $directive]]
    puts $f [format {source "%s"} $shared_tcl]
    puts $f ""
    puts $f [format {open_checkpoint "%s"} $base_dcp]
    puts $f {create_clock -period $CLK_PERIOD -name clk [get_ports clk]}

    set extra_str ""
    foreach e $extra { append extra_str " $e" }

    puts $f [format {L "--- %s -directive %s%s ---"} $cmd $directive $extra_str]
    puts $f [format {set ok [catch {%s -directive %s%s} emsg]} $cmd $directive $extra_str]
    puts $f {if {$ok} { L "FATAL: $emsg" }}
    set _wns [file join $WNS_DIR [file tail $out_prefix]_${directive}.wns]
    puts $f "if \{\$ok\} \{ set rf \[open \"$_wns\" w\]"
    puts $f "    puts \$rf \"FAIL\"; close \$rf; exit 1 \}"
    puts $f {}
    puts $f {pre_boost}
    puts $f [format {set phys_dirs [list %s]} $phys_dirs]
    puts $f {set wns [iter_until_done $phys_dirs]}
    puts $f {}
    puts $f [format {write_checkpoint -force "%s_%s.dcp"} $out_prefix $directive]
    puts $f "set rf \[open \"$_wns\" w\]"
    puts $f {puts $rf $wns; close $rf; exit 0}
    close $f
    return [list $job_tcl $job_dir]
}
