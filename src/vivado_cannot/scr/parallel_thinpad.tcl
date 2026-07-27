# ---------------------------------------------------------------------------
# parallel_thinpad.tcl
#
# Implement the board-level thinpad_top with the same parallel SYN / PLC / ROT
# exploration and iterative optimisation policy as parallel_part.tcl.  The
# board clock is always sourced from clk_50M and multiplied by a clk_wiz IP;
# no artificial over-clock constraint is applied.
#
# Usage:
#   vivado -mode batch -source src/vivado_cannot/scr/parallel_thinpad.tcl \
#       -tclargs FREQ_MHZ
#
#   FREQ_MHZ  : requested clk_boost output frequency in MHz, e.g. 300
# ---------------------------------------------------------------------------

set_param general.maxThreads 32

# ===========================================================================
# 0. Argument parsing and workspace setup
# ===========================================================================
if { $argc != 1 } {
    puts "Usage: vivado -mode batch -source parallel_thinpad.tcl -tclargs FREQ_MHZ"
    exit 1
}

# -- optimisation thresholds -------------------------------------
set wns_eps 0.001
set tns_eps 0.1
# Kept for the common helper interface.  Unlike parallel_part.tcl, this flow
# never subtracts it from a clock period: timing is checked at FREQ_MHZ.
set wns_max 0.0

set TOP_NAME   thinpad_top
set FREQ_MHZ   [lindex $argv 0]
if { ![string is double -strict $FREQ_MHZ] || $FREQ_MHZ <= 0.0 } {
    puts "ERROR: FREQ_MHZ must be a positive number, got '$FREQ_MHZ'"
    exit 1
}
set FREQ       $FREQ_MHZ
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
set FREQ_HZ    [expr { int($FREQ_MHZ * 1000000) }]
set XDC_SRC    [file normalize [file join $SCRIPT_DIR ../xdc thinpad_top.xdc]]
if { ![file exists $XDC_SRC] } {
    puts "ERROR: board XDC not found: $XDC_SRC"
    exit 1
}

file mkdir $BUILD_DIR
file mkdir $RTL_DIR
set XDC_DIR [file join $WORK_ROOT xdc]
file mkdir $XDC_DIR
set BOARD_XDC [file join $XDC_DIR thinpad_top.xdc]
file copy -force $XDC_SRC $BOARD_XDC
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
LOG " parallel_thinpad.tcl"
LOG "   TOP_NAME   = $TOP_NAME"
LOG "   clk_50M    = 50.000 MHz (from thinpad_top.xdc)"
LOG "   clk_boost  = ${FREQ_MHZ} MHz"
LOG "   FREQ macro = ${FREQ_HZ} Hz"
LOG "   XDC        = $BOARD_XDC"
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

# thinpad_top is intentionally listed last: it instantiates CPU after the
# packages and all CPU RTL have been parsed.  Keep the guard even though the
# repository filelist contains it, so a copied/older filelist cannot silently
# omit the board wrapper.
set thinpad_top_file [file join $RTL_DIR thinpad_top.sv]
if { ![file exists $thinpad_top_file] } {
    error "thinpad_top RTL not found: $thinpad_top_file"
}
if { [llength $flist_in_build] > 0 && [lsearch -exact $flist_in_build $thinpad_top_file] < 0 } {
    lappend flist_in_build $thinpad_top_file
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
source [file join $SCRIPT_DIR _write_impl_job.tcl]
LOG "  _write_impl_job.tcl"

# Synthesis sub-jobs need their own clk_wiz output directory because SYN runs
# directives concurrently.  The board XDC supplies the 50 MHz input clock;
# clk_wiz supplies the generated SoC clock, so no synthetic overclock XDC is
# created or read by this flow.
proc write_thinpad_synth_job {directive out_prefix} {
    global rtl_read_block PART TOP_NAME FREQ_HZ FREQ_MHZ WNS_DIR DCP_DIR BUILD_DIR BOARD_XDC \
           opt_dirs wns_eps tns_eps wns_max
    set job_dir  [file join $BUILD_DIR syn]
    set job_tcl  [file join $job_dir "syn_${directive}.tcl"]
    set dcp      [file join $DCP_DIR syn $directive "${directive}.dcp"]
    set f [open $job_tcl w]

    puts $f "set wns_eps $wns_eps; set tns_eps $tns_eps; set wns_max $wns_max"
    puts $f "set FREQ_MHZ $FREQ_MHZ"
    puts $f [format {set IP_DIR "%s"} [file join $BUILD_DIR syn $directive ip]]
    puts $f [format {set BOARD_XDC "%s"} $BOARD_XDC]

    puts $f "proc get_wns {} \{"
    puts $f {    set p [get_timing_paths -max_paths 1 -nworst 1 -setup -quiet]}
    puts $f {    if {[llength $p] == 0} { return 999.0 }}
    puts $f {    set s [get_property -quiet SLACK [lindex $p 0]]}
    puts $f {    if {$s eq ""} { return 999.0 }}
    puts $f {    return $s}
    puts $f "\}"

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

    puts $f "create_project -in_memory -part $PART"
    puts $f {file mkdir $IP_DIR}
    puts $f {create_ip -name clk_wiz -vendor xilinx.com -library ip -version 6.0 -module_name clk_boost -dir $IP_DIR}
    puts $f {set_property -dict [list \
    CONFIG.PRIM_IN_FREQ {50.000} \
    CONFIG.PRIMARY_PORT {clk_in1} \
    CONFIG.USE_RESET {true} \
    CONFIG.RESET_PORT {reset} \
    CONFIG.RESET_TYPE {ACTIVE_HIGH} \
    CONFIG.CLKOUT1_USED {true} \
    CONFIG.CLK_OUT1_PORT {clk_out1} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $FREQ_MHZ \
    CONFIG.USE_LOCKED {true} \
    CONFIG.LOCKED_PORT {locked} \
] [get_ips clk_boost]}
    puts $f {generate_target all [get_ips clk_boost]}
    puts $f {synth_ip [get_ips clk_boost]}
    puts $f $rtl_read_block
    puts $f {read_xdc $BOARD_XDC}
    puts $f "set ok \[catch {synth_design -top $TOP_NAME -part $PART -directive $directive \\"
    puts $f "    -flatten_hierarchy full -global_retiming auto -fanout_limit 25 \\"
    puts $f "    -verilog_define \"FPGA=1\" -verilog_define \"FREQ=$FREQ_HZ\"} emsg\]"
    puts $f "if \{\$ok\} \{ set rf \[open \"[file join $WNS_DIR [file tail $out_prefix]_${directive}.wns]\" w\]"
    puts $f {    puts $rf "FAIL"; close $rf; puts $emsg; exit 1 }
    puts $f "\}"

    puts $f {set best [get_wns]; set best_tns [get_tns]}
    puts $f "write_checkpoint -force \{$dcp\}"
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

    puts $f {set wns [get_wns]}
    puts $f "write_checkpoint -force \"${out_prefix}_${directive}.dcp\""
    puts $f "set rf \[open \"[file join $WNS_DIR [file tail $out_prefix]_${directive}.wns]\" w\]"
    puts $f {puts $rf $wns; close $rf; exit 0}
    close $f
    return [list $job_tcl $job_dir]
}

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
set syn_n [parallel_sweep SYN $synth_dirs write_thinpad_synth_job $syn_prefix]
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
# The board XDC constrains clk_50M and clk_wiz contributes the generated clk.
# Do not replace either clock: fin_* must use the requested IP frequency.
report_clocks -file [file join $RPT_DIR fin_clocks.rpt]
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
LOG "  -> ${RPT_DIR}/fin_*.rpt (clk_wiz requested frequency)"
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
puts $fout " PARALLEL_THINPAD SUMMARY"
puts $fout "=================================================================="
puts $fout " Top module  : $TOP_NAME"
puts $fout " Part        : $PART"
puts $fout " Source clock: 50.000 MHz (thinpad_top.xdc)"
puts $fout " SoC clock   : ${FREQ_MHZ} MHz (clk_wiz request, no overclock)"
puts $fout " FREQ macro  : ${FREQ_HZ} Hz"
puts $fout " Board XDC   : $BOARD_XDC"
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
