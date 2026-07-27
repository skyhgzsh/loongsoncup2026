# ---------------------------------------------------------------------------
# parallel_part.tcl
#
# Synthesize a sub-module with multiple directives.  Each directive launches
# as an independent Vivado sub-job; syn / plc / rot are all fully parallel.
# Post-place and post-route phys_opt uses over-constrain + iterative
# refinement with rollback protection.  Best result per phase is selected
# automatically and full reports are generated at every stage.
#
# Usage:
#   vivado -mode batch -source parallel_part.tcl -tclargs TOP_NAME [FREQ]
#
#   TOP_NAME  : top-level module name (required)
#   FREQ      : clock constraint in MHz (optional, default 300)
# ---------------------------------------------------------------------------

set_param general.maxThreads 32

# ===========================================================================
# 0. Argument parsing and workspace setup
# ===========================================================================
if { $argc < 1 } {
    puts "Usage: vivado -mode batch -source parallel_part.tcl -tclargs TOP_NAME \[FREQ\]"
    exit 1
}

# -- optimisation thresholds -------------------------------------
set wns_eps 0.001
set tns_eps 0.1
set wns_max 0.2

set TOP_NAME   [lindex $argv 0]
set FREQ       [expr { ($argc >= 2) ? [lindex $argv 1] : 300 }]
set TIMESTAMP  [clock format [clock seconds] -format "%Y%m%d_%H%M%S"]
set WORK_ROOT  [file normalize "fpga/${TOP_NAME}_${FREQ}MHz_${TIMESTAMP}"]
set BUILD_DIR  ${WORK_ROOT}/tcl
set RTL_DIR    ${WORK_ROOT}/rtl
set RPT_DIR    ${WORK_ROOT}/rpt
set DCP_DIR    ${WORK_ROOT}/dcp
set LOG_DIR    ${WORK_ROOT}/log
set WNS_DIR    ${WORK_ROOT}/wns
set NET_DIR    ${WORK_ROOT}/net
set BIN_DIR    ${WORK_ROOT}/bin
set SCRIPT_DIR [file dirname [file normalize [info script]]]
set FREQ_HZ    [expr { int($FREQ * 1000000) }]
set CLK_PERIOD [expr { 1000.0 / $FREQ }]
set CLK_ORIG_PERIOD $CLK_PERIOD
set CLK_PERIOD [expr { $CLK_PERIOD - $wns_max }]

# generate overclock XDC for synth sub-jobs
file mkdir $BUILD_DIR
set OVERCLOCK_XDC [file join $BUILD_DIR overclock.xdc]
set fx [open $OVERCLOCK_XDC w]
puts $fx "create_clock -period $CLK_PERIOD -name clk \[get_ports clk\]"
close $fx
file mkdir $RTL_DIR
file mkdir $RPT_DIR
file mkdir $DCP_DIR
file mkdir ${BUILD_DIR}/syn
file mkdir ${BUILD_DIR}/plc
file mkdir ${BUILD_DIR}/rot
file mkdir $LOG_DIR
file mkdir $WNS_DIR
file mkdir $NET_DIR
file mkdir $BIN_DIR

# -- core allocation ---------------------------------------------
if { [catch { set nproc [exec nproc] } ] } { set nproc 8 }
if { $nproc <= 32 } {
    set TOTAL_CORES [expr { int($nproc * 1.5) }]
} elseif { $nproc <= 192 } {
    set TOTAL_CORES 48
} else {
    set TOTAL_CORES [expr { int($nproc / 4) }]
}

# -- Vivado version detection ------------------------------------
if { [catch { set vivado_ver [version -short] } ] } { set vivado_ver 2024.2 }
set vivado_year [lindex [split $vivado_ver .] 0]

# -- path to vivado binary (for sub-job bash scripts) ------------
set VIVADO_BIN [file dirname [info nameofexecutable]]
if { [file pathtype [info nameofexecutable]] ne "absolute" } {
    foreach dir [split $::env(PATH) ":"] {
        if { [file executable [file join $dir vivado]] } { set VIVADO_BIN $dir; break }
    }
}
if { ![string is integer -strict $vivado_year] } { set vivado_year 2024 }

# -- logging ----------------------------------------------------
set log_file [open [file join $WORK_ROOT flow.log] w]
proc LOG {msg} {
    global log_file
    puts stderr $msg; flush stderr
    puts $log_file $msg; flush $log_file
}

LOG "=================================================================="
LOG " parallel_part.tcl"
LOG "   TOP_NAME   = $TOP_NAME"
LOG "   FREQ       = ${FREQ} MHz"
LOG "   WORK_ROOT  = $WORK_ROOT"
LOG "   Vivado     = $vivado_ver"
LOG "   nproc      = $nproc"
LOG "   max cores  = $TOTAL_CORES"
LOG "=================================================================="

# ===========================================================================
# 1. Collect RTL source files and copy to build/rtl/
# ===========================================================================

# Search under rtl/ (sibling of scr/)
set rtl_sources [list]
set search_paths [list \
    [file normalize [file join $SCRIPT_DIR ../rtl]] \
]

foreach sp $search_paths {
    if { [file isdirectory $sp] } {
        foreach ext {.sv .v .vh .svh} {
            foreach f [glob -nocomplain -directory $sp *${ext}] {
                lappend rtl_sources $f
            }
            foreach sub [glob -nocomplain -directory $sp *] {
                if { [file isdirectory $sub] } {
                    foreach f [glob -nocomplain -directory $sub *${ext}] {
                        lappend rtl_sources $f
                    }
                }
            }
        }
    }
}

if { [llength $rtl_sources] == 0 } {
    LOG "ERROR: no RTL source files (.sv/.v/.vh) found"
    exit 1
}

LOG "\n--- RTL sources -------------------------------------------------"
foreach f $rtl_sources {
    file copy -force $f $RTL_DIR
    LOG "  [file tail $f]"
}

# -- collect .f / .flist filelists ---------------------------------
set rtl_filelists [list]
foreach sp $search_paths {
    if { [file isdirectory $sp] } {
        foreach f [glob -nocomplain -directory $sp *.f] {
            lappend rtl_filelists $f
        }
        foreach f [glob -nocomplain -directory $sp *.flist] {
            lappend rtl_filelists $f
        }
    }
}

if { [llength $rtl_filelists] > 0 } {
    LOG "\n--- RTL filelists -----------------------------------------------"
    foreach f $rtl_filelists {
        file copy -force $f $RTL_DIR
        LOG "  [file tail $f]"
    }
}

# ===========================================================================
# 2. Directive lists
# ===========================================================================
set PART "xc7a200tfbg676-2"

# synth_design directives (common across versions)
set synth_dirs {Default PerformanceOptimized AlternateRoutability FewerCarryChains}
if { $vivado_year >= 2022 } {
    lappend synth_dirs LogicCompaction
}

# post-synthesis opt_design directives
set opt_dirs {ExploreWithRemap Explore}

# place_design directives
set place_dirs {Default Explore ExtraTimingOpt ExtraPostPlacementOpt}
if { $vivado_year >= 2022 } {
    lappend place_dirs ExtraNetDelay_high ExtraNetDelay_low EarlyBlockPlacement
    lappend place_dirs AltSpreadLogic_high AltSpreadLogic_medium AltSpreadLogic_low
}

# route_design directives
set route_dirs {Default Explore AggressiveExplore NoTimingRelaxation}
if { $vivado_year >= 2022 } {
    lappend route_dirs HigherDelayCost MoreGlobalIterations AdvancedSkewModeling
}

# phys_opt_design directives
set place_phys_dirs {Default AggressiveExplore AlternateReplication AddRetime \
                      AggressiveFanoutOpt AlternateFlowWithRetiming Explore}
set route_phys_dirs {Default AggressiveExplore AlternateReplication AddRetime \
                      AggressiveFanoutOpt AlternateFlowWithRetiming Explore ExploreWithHoldFix}

# ===========================================================================
# 3. Build RTL read block for synth sub-job TCL
# ===========================================================================
# Build RTL read block from filelist (if present) or glob fallback
set flist_in_build [list]
if { [llength $rtl_filelists] > 0 } {
    foreach fl $rtl_filelists {
        set fl_in_rtl [file join $RTL_DIR [file tail $fl]]
        if { [file exists $fl_in_rtl] } {
            set fh [open $fl_in_rtl r]
            while { [gets $fh line] >= 0 } {
                set line [string trim $line]
                if { $line ne "" && [string index $line 0] ne "#" } {
                    set abs_f [file join $RTL_DIR $line]
                    if { [file exists $abs_f] } {
                        lappend flist_in_build $abs_f
                    }
                }
            }
            close $fh
        }
    }
}
set rtl_read_block ""
if { [llength $flist_in_build] > 0 } {
    foreach fl $flist_in_build {
        append rtl_read_block "read_verilog -sv [list $fl]\n"
    }
} else {
    foreach f [glob -nocomplain -directory $RTL_DIR *.{sv,v,vh,svh}] {
        append rtl_read_block "read_verilog -sv [list $f]\n"
    }
}

# ===========================================================================
# 4. TCL scripts for sub-jobs
LOG "\n--- TCL scripts -------------------------------------------------"
set shared_tcl [file join $BUILD_DIR _shared.tcl]
file copy -force [file join $SCRIPT_DIR _shared.tcl] $shared_tcl
LOG "  _shared.tcl            copied from template"

# ===========================================================================
source [file join $SCRIPT_DIR _write_synth_job.tcl]
LOG "  _write_synth_job.tcl"
source [file join $SCRIPT_DIR _write_impl_job.tcl]
LOG "  _write_impl_job.tcl"
proc parallel_sweep {tag dirs job_writer_cmd out_prefix args} {
    global VIVADO_BIN TOTAL_CORES LOG_DIR
    set scripts [list]
    set job_dir ""

    foreach d $dirs {
        set result [{*}$job_writer_cmd $d $out_prefix {*}$args]
        lappend scripts [lindex $result 0]
        if { $job_dir eq "" } { set job_dir [lindex $result 1] }
    }

    set MAX_PARALLEL [llength $scripts]
    set MAX_SUB_CORE [expr { int(ceil($TOTAL_CORES / double($MAX_PARALLEL))) }]
    if { $MAX_SUB_CORE < 2 } { set MAX_SUB_CORE 2 }

    set sh_file [file join $job_dir "${tag}_run.sh"]
    set sh [open $sh_file w]
    puts $sh "#!/bin/bash"
    puts $sh "export PATH=\"$::env(PATH)\""
    puts $sh "trap 'kill 0; exit 130' INT"
    puts $sh "MAX_PARALLEL=$MAX_PARALLEL"
    puts $sh "running=0"
    puts $sh "echo \"$tag: launching [llength $scripts] jobs (max \$MAX_PARALLEL parallel, $MAX_SUB_CORE cores/job)\""
    foreach s $scripts {
        set d [file rootname [file tail $s]]
        set d [string range $d [expr {[string length $tag] + 1}] end]
        puts $sh "$VIVADO_BIN/vivado -mode batch -source \"$s\" -nolog -nojournal > \"${LOG_DIR}/[file tail ${out_prefix}]_${d}.log\" 2>&1 &"
        puts $sh {running=$((running+1))}
        puts $sh [format {echo "  started: %s"} $d]
        puts $sh {if [ "$running" -ge "$MAX_PARALLEL" ]; then}
        puts $sh {    wait -n || true}
        puts $sh {    running=$((running-1))}
        puts $sh {fi}
    }
    puts $sh "wait || true"
    puts $sh "echo \"$tag: all jobs done\""
    close $sh

    LOG "\n--- parallel $tag sweep: [llength $scripts] jobs (max $MAX_PARALLEL parallel, $MAX_SUB_CORE cores/job) ---"
    exec chmod +x $sh_file
    if { [catch { exec bash $sh_file } bash_err] } {
        LOG "WARNING: bash exit: $bash_err"
    }
    return $MAX_PARALLEL
}

# -- collect .wns results, pick best ------------------------------
proc collect_and_pick {tag dirs out_prefix cmd_label} {
    global WNS_DIR
    set best_wns -1.0e9; set best_dir ""; set any_ok 0
    LOG "\n--- $tag summary -----------------------------------------------"
    foreach d $dirs {
        set wns_f [file join $WNS_DIR [file tail $out_prefix]_${d}.wns]
        if { ![file exists $wns_f] } {
            LOG [format "    %-52s WNS =   FAILED (no result)" "$cmd_label $d"]; continue
        }
        set fh [open $wns_f r]; set w [string trim [read $fh]]; close $fh
        if { $w eq "FAIL" } {
            LOG [format "    %-52s WNS =   FAILED" "$cmd_label $d"]; continue
        }
        if { ![string is double -strict $w] || $w eq "" } {
            LOG [format "    %-52s WNS =   FAILED (bad: %s)" "$cmd_label $d" $w]; continue
        }
        if { $w >= 998.0 } {
            LOG [format "    %-52s WNS =   N/A (no timing paths)" "$cmd_label $d"]
            set any_ok 1
            if { $best_dir eq "" } { set best_dir $d; set best_wns $w; set best_dcp ${out_prefix}_${d}.dcp }
            continue
        }
        LOG [format "    %-52s WNS = %7.3f   -> %s_%s.dcp" "$cmd_label $d" $w [file tail $out_prefix] $d]
        set any_ok 1
        if { $w > $best_wns } { set best_wns $w; set best_dir $d; set best_dcp ${out_prefix}_${d}.dcp }
    }
    if { !$any_ok } { error "$tag: all directives failed" }
    LOG [format "\n  Selected: %s  (WNS = %7.3f)" $best_dir $best_wns]
    return [list $best_dir $best_wns $best_dcp]
}

# -- emit full timing reports for a phase checkpoint ---------------
proc emit_all_reports {prefix} {
    global RPT_DIR
    set pf [file join $RPT_DIR ${prefix}]
    report_timing_summary -delay_type min_max -report_unconstrained \
        -check_timing_verbose -file ${pf}_timing_summary.rpt
    report_timing -sort_by slack -max_paths 25 -delay_type max \
        -path_type full_clock_expanded -file ${pf}_worst25.rpt
    if { [catch { report_qor_assessment -file ${pf}_qor.rpt }] } {}
    report_utilization -file ${pf}_utilization.rpt
    if { [catch { report_clock_networks -file ${pf}_clock.rpt }] } {}
    if { [catch { report_clock_interaction -file ${pf}_clock_interaction.rpt }] } {}
    if { [catch { report_datasheet -file ${pf}_datasheet.rpt }] } {}
    report_drc -file ${pf}_drc.rpt
    if { [catch { report_methodology -file ${pf}_methodology.rpt }] } {}
    if { [catch { report_high_fanout_nets -file ${pf}_high_fanout.rpt }] } {}
    if { [catch { report_exceptions -file ${pf}_exceptions.rpt }] } {}
}

# ===========================================================================
# 6. Phase 1: Parallel Synthesis
# ===========================================================================

LOG "\n=================================================================="
LOG " Phase 1: Parallel Synthesis"
LOG "=================================================================="
LOG "  directives: $synth_dirs"

set syn_prefix $DCP_DIR/syn
set syn_n [parallel_sweep SYN $synth_dirs write_synth_job $syn_prefix]
lassign [collect_and_pick SYN $synth_dirs $syn_prefix "synth"] \
    best_sdir best_swns best_sdcp

open_checkpoint $best_sdcp
emit_all_reports "syn"
LOG "  -> ${RPT_DIR}/syn_*.rpt"

# ===========================================================================
# 7. Phase 2: Parallel Placement
# ===========================================================================

LOG "\n=================================================================="
LOG " Phase 2: Parallel Placement"
LOG "=================================================================="
LOG "  directives: $place_dirs"
LOG "  phys_opt   : $place_phys_dirs"

set plc_prefix $DCP_DIR/plc
set plc_n [parallel_sweep PLC $place_dirs write_impl_job $plc_prefix \
    "place_design" $place_phys_dirs $best_sdcp {} 1]
lassign [collect_and_pick PLC $place_dirs $plc_prefix "place"] \
    best_pdir best_pwns best_pdcp

open_checkpoint $best_pdcp
emit_all_reports "plc"
if { [catch { report_qor_suggestions -file [file join $RPT_DIR plc_qor_suggestions.rpt] }] } {}
LOG "  -> ${RPT_DIR}/plc_*.rpt"

# ===========================================================================
# 8. Phase 3: Parallel Routing
# ===========================================================================

LOG "\n=================================================================="
LOG " Phase 3: Parallel Routing"
LOG "=================================================================="
LOG "  directives: $route_dirs"
LOG "  phys_opt   : $route_phys_dirs"

set rot_prefix $DCP_DIR/rot
set rot_n [parallel_sweep ROT $route_dirs write_impl_job $rot_prefix \
    "route_design" $route_phys_dirs $best_pdcp {-tns_cleanup} 1]
lassign [collect_and_pick ROT $route_dirs $rot_prefix "route"] \
    best_rdir best_rwns best_rdcp

open_checkpoint $best_rdcp
emit_all_reports "rot"
# Restore nominal clock for final fin_* reports
set CLK_PERIOD $CLK_ORIG_PERIOD
catch {remove_clock [get_clocks -quiet clk]}; create_clock -period $CLK_PERIOD -name clk [get_ports clk]
report_timing_summary -delay_type min_max -report_unconstrained \
    -check_timing_verbose -file [file join $RPT_DIR fin_timing_summary.rpt]
report_timing -sort_by slack -max_paths 25 -delay_type max \
    -path_type full_clock_expanded -file [file join $RPT_DIR fin_worst25.rpt]
if { [catch { report_qor_assessment -file [file join $RPT_DIR fin_qor.rpt] }] } {}
report_utilization -file [file join $RPT_DIR fin_utilization.rpt]
if { [catch { report_clock_networks -file [file join $RPT_DIR fin_clock.rpt] }] } {}
if { [catch { report_clock_interaction -file [file join $RPT_DIR fin_clock_interaction.rpt] }] } {}
if { [catch { report_datasheet -file [file join $RPT_DIR fin_datasheet.rpt] }] } {}
report_drc -file [file join $RPT_DIR fin_drc.rpt]
if { [catch { report_methodology -file [file join $RPT_DIR fin_methodology.rpt] }] } {}
if { [catch { report_design_analysis -timing -logic_level_distribution \
    -file [file join $RPT_DIR fin_logic_levels.rpt] }] } {}
LOG "  -> ${RPT_DIR}/fin_*.rpt (nominal clock)"
if { [catch { report_qor_suggestions -file [file join $RPT_DIR rot_qor_suggestions.rpt] }] } {}
if { [catch { report_design_analysis -timing -logic_level_distribution \
    -file [file join $RPT_DIR rot_logic_levels.rpt] }] } {}
LOG "  -> ${RPT_DIR}/rot_*.rpt (final)"

# -- final outputs: netlist + bitstream -------------------------
if { [catch { write_verilog -force [file join $NET_DIR ${TOP_NAME}.v] } emsg] } {
    LOG "WARNING: write_verilog failed: $emsg"
} else {
    LOG "  -> ${NET_DIR}/${TOP_NAME}.v"
}
if { [catch { write_bitstream -force [file join $BIN_DIR ${TOP_NAME}.bit] } emsg] } {
    LOG "WARNING: write_bitstream failed: $emsg"
} else {
    LOG "  -> ${BIN_DIR}/${TOP_NAME}.bit"
}

# ===========================================================================
# 9. Final summary
# ===========================================================================

# -- final checkpoint ---------------------------------------------
write_checkpoint -force [file join $DCP_DIR ${TOP_NAME}_final.dcp]

# -- summary report -----------------------------------------------
set rpt_summary [file join $RPT_DIR summary.rpt]
set fout [open $rpt_summary w]
puts $fout "=================================================================="
puts $fout " PARALLEL_PART SUMMARY"
puts $fout "=================================================================="
puts $fout " Top module  : $TOP_NAME"
puts $fout " Part        : $PART"
puts $fout " Frequency   : ${FREQ} MHz"
puts $fout " Vivado      : $vivado_ver"
puts $fout " Timestamp   : $TIMESTAMP"
puts $fout ""
puts $fout " Best Synthesis  : $best_sdir  (WNS = $best_swns ns)"
puts $fout " Best Placement  : $best_pdir  (WNS = $best_pwns ns)"
puts $fout " Best Routing    : $best_rdir  (WNS = $best_rwns ns)"
puts $fout ""
puts $fout " Synthesis directives tried: $synth_dirs"
puts $fout " Placement directives tried: $place_dirs"
puts $fout " Routing   directives tried: $route_dirs"
puts $fout " Placement phys_opt        : $place_phys_dirs"
puts $fout " Routing   phys_opt        : $route_phys_dirs"
puts $fout "=================================================================="
close $fout

LOG ""
LOG "=================================================================="
LOG " FINAL RESULT"
LOG "=================================================================="
LOG [format "  %-18s %-26s  WNS = %7.3f" "Synthesis" $best_sdir $best_swns]
LOG [format "  %-18s %-26s  WNS = %7.3f" "Placement" $best_pdir $best_pwns]
LOG [format "  %-18s %-26s  WNS = %7.3f" "Routing"   $best_rdir $best_rwns]
LOG "------------------------------------------------------------------"
if { $best_rwns < 0.0 } {
    LOG "  STATUS: TIMING FAILED (negative slack)"
} else {
    LOG "  STATUS: TIMING MET  (all slacks >= 0)"
}
LOG "=================================================================="
LOG " All outputs under: $WORK_ROOT"
LOG "=================================================================="

close_design
close $log_file
exit 0
