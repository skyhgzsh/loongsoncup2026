# _shared.tcl -- shared procedures for place/route sub-jobs
# Sourced by plc_*.tcl and rot_*.tcl

proc get_wns {} {
    set p [get_timing_paths -max_paths 1 -nworst 1 -setup -quiet]
    if {[llength $p] == 0} { return 999.0 }
    set s [get_property -quiet SLACK [lindex $p 0]]
    if {$s eq ""} { return 999.0 }
    return $s
}

proc get_tns {} {
    set tns 0.0
    set paths [get_timing_paths -max_paths 1000 -nworst 1 -setup -quiet]
    if {[llength $paths] == 0} { return 0.0 }
    foreach p $paths {
        set s [get_property -quiet SLACK $p]
        if {$s ne "" && [string is double -strict $s] && $s < 0.0} {
            set tns [expr {$tns + $s}]
        }
    }
    return $tns
}

proc L {msg} { puts $msg }

proc pre_boost {} {
    global reroute
    L "--- pre-boost (AggressiveExplore) ---"
    catch {phys_opt_design -directive AggressiveExplore}
    if {$reroute} { catch {route_design -preserve} }
}

proc iter_until_done {phys_dirs} {
    global wns_eps tns_eps wns_max CLK_PERIOD reroute JOBDIR OVERCLOCK
    set tmpdir "$JOBDIR"
    file mkdir $tmpdir
    set bdcp "$tmpdir/_best.dcp"
    set precp "$tmpdir/_pre.dcp"

    # over-constrain: tighten clock (only if OVERCLOCK=1) by wns_max to keep phys_opt active
    if {$OVERCLOCK && $CLK_PERIOD ne ""} {
        set ::real_clk $CLK_PERIOD
        set CLK_PERIOD [expr {$CLK_PERIOD - $wns_max}]
        if {$CLK_PERIOD < 0.1} { set CLK_PERIOD 0.1 }
        catch {remove_clock [get_clocks -quiet clk]}; create_clock -period $CLK_PERIOD -name clk [get_ports clk]
        L "over-constrain: clock $CLK_PERIOD ns (real = $::real_clk ns)"
    }

    set best [get_wns]
    set best_tns [get_tns]
    write_checkpoint -force $bdcp

    for {set i 1} {1} {incr i} {
        write_checkpoint -force $precp
        set pre $best
        L "--- iter $i ---"

        foreach d $phys_dirs {
            set ok [catch {phys_opt_design -directive $d} emsg]
            if {$ok} {
                L "  phys_opt -directive $d SKIPPED: [lindex [split $emsg "\n"] 0]"
            } else {
                L [format "  phys_opt -directive %-30s WNS = %7.3f" $d [get_wns]]
            }
        }

        # standalone retiming pass
        set ok_retime [catch {phys_opt_design -interconnect_retime} emsg]
        if {!$ok_retime} {
            L [format "  interconnect_retime             WNS = %7.3f" [get_wns]]
        }

        # non-directive optimizations (pin-level + hold fixing)
        catch {phys_opt_design -critical_pin_opt}
        catch {phys_opt_design -hold_fix}
        if {$reroute} { catch {route_design -preserve} }

        set w [get_wns]
        set t [get_tns]
        L [format "  iter %d  WNS = %7.3f (best %7.3f)  TNS = %7.3f" $i $w $best $t]

        if {$w < $pre} {
            L "  -> degraded, rollback"
            close_design; open_checkpoint $precp
            set w [get_wns]; set best $w; write_checkpoint -force $bdcp; break
        }

        set wns_imp [expr {$w > $best + $wns_eps}]
        set tns_imp [expr {$t > $best_tns + $tns_eps}]
        if {$wns_imp || $tns_imp} {
            set best $w; set best_tns $t; write_checkpoint -force $bdcp
            L "  -> improved"
        } else {
            L "  -> no improvement, stop"; break
        }
    }

    # restore: reopen best checkpoint, remove over-constrained clock
    if {[info exists ::real_clk]} {
        close_design; open_checkpoint $bdcp
        catch {remove_clock -name clk}
        set CLK_PERIOD $::real_clk
        create_clock -period $CLK_PERIOD -name clk [get_ports clk]
        set best [get_wns]
        L "clock restored to $::real_clk ns"
    } else {
        close_design; open_checkpoint $bdcp
    }
    return $best
}
