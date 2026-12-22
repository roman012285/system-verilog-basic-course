#!/usr/bin/env xtclsh.bat
# ---------------------------------------------------------------------------
# build.tcl - Vivado (xsim) compile / elaborate / simulate flow
#
# Workspace layout (relative to this script):
#   source/<dut>.sv      - design
#     or source/<dir>/<dut>.sv   (any folder; all .sv in source/<dir>/ compiled)
#   verif/<dut>_tb.sv    - testbench (top module must be named <dut>_tb)
#     or verif/<dir>/<dut>_tb.sv
#   common/*.vh          - shared include files (`include "x.vh"), searched by
#                          xvlog and by every synth_design run (lint/RTL/imp)
#   packages             - any .sv file in source/ (or common/) that declares
#                          `package <name>;` is compiled first, in every mode
#                          (also with -only), so modules can import it
#   build/<dut>/         - generated outputs (logs, xsim.dir, ...)
#   `SIM                 - defined for simulation (xvlog) only, never for
#                          synthesis (lint/RTL/imp): wrap sim-only code such as
#                          $fatal / $display / assertions in `ifdef SIM ... `endif
#
# Usage:
#   build.tcl -dut <dut> -hw              compile only
#   build.tcl -dut <dut> -hw -sim         compile + elaborate + simulate
#   build.tcl -dut <dut> -hw -sim -gui    same, in the Vivado simulator GUI
#
#   -no_tb   ignore the testbench; use only source/<dut>.sv with <dut> as top
#   build.tcl -dut <dut> -hw -no_tb              compile the design only
#   build.tcl -dut <dut> -hw -sim -no_tb         compile + elaborate the design
#   build.tcl -dut <dut> -hw -sim -gui -no_tb    + open the elaborated design
#                                                (RTL schematic) in Vivado
#   -part <part>   FPGA part used for the RTL elaboration (default below)
#   -lint    also run the Vivado RTL linter (synth_design -lint) on the design
#            (source/ only, <dut> as top) right after xvlog. It catches what
#            xvlog/xelab do not report, e.g. undriven nets and unused signals.
#            Its warnings/errors are printed to the terminal (warnings in
#            yellow, errors in red) and appended to xelab.log (or xvlog.log on
#            a compile-only run); the full linter output is in lint.log.
#            Adds ~10-15 s. Works with any of the modes above.
#   build.tcl -dut <dut> -hw -lint               compile + lint
#   build.tcl -dut <dut> -hw -sim -no_tb -lint   compile + lint + elaborate
#   -only    use only the <dut> design file (plus its testbench) instead of
#            every file in source/. Faster, but fails if <dut> instantiates
#            modules defined in other files. For a DUT in source/<dir>/, every
#            file of that folder is used. Works with any of the modes above.
#   build.tcl -dut <dut> -hw -sim -only          compile + simulate <dut> only
#   -imp     run full implementation (synth_design + opt/place/route_design)
#            on the design (source/ only, <dut> as top, -part) and open the
#            implemented design in Vivado showing its schematic (the real
#            FPGA primitives: LUTs, FDRE/FDCE, IBUF/OBUF, BUFG). The
#            testbench is not used. -gui is optional (the GUI always opens);
#            -sim is ignored (no simulation is run).
#            Reports go to build/<dut>/imp_utilization.rpt / imp_timing.rpt.
#   build.tcl -dut <dut> -hw -imp                compile + implement + GUI
#   build.tcl -dut <dut> -hw -lint -imp          compile + lint + implement
#   -define <NAME[=VAL]>   Verilog define (like `define NAME VAL) for every
#            file, in simulation (xvlog -d) and in synthesis (lint / RTL view /
#            -imp, synth_design -verilog_define). Repeat the flag for more
#            names, or give several in one value: "DEBUG TRACE_LEVEL=2".
#            SIM is always defined for simulation only; no need to pass it.
#   build.tcl -dut <dut> -hw -sim -define DEBUG  simulate with `DEBUG defined
# ---------------------------------------------------------------------------

# Wrap text in ANSI red so errors stand out in the terminal.
proc red {msg} {
    return "\033\[1;31m$msg\033\[0m"
}

proc usage {} {
    puts "Usage: build.tcl -dut <dut_name> -hw \[-sim\] \[-gui\] \[-no_tb\] \[-lint\] \[-only\] \[-imp\] \[-part <part>\] \[-define <NAME\[=VAL\]>\]..."
    exit 1
}

proc die {msg} {
    puts stderr [red "ERROR: $msg"]
    exit 1
}

# ---- parse arguments -------------------------------------------------------
set dut ""
set do_hw   0
set do_sim  0
set do_gui  0
set no_tb   0
set do_lint 0
set only    0
set do_imp  0
set part    "xc7a35tcpg236-1"
set defines {}

for {set i 0} {$i < [llength $argv]} {incr i} {
    set arg [lindex $argv $i]
    switch -- $arg {
        -dut   { incr i; set dut  [lindex $argv $i] }
        -part  { incr i; set part [lindex $argv $i] }
        -define { incr i; lappend defines {*}[regexp -all -inline {[^\s,]+} [lindex $argv $i]] }
        -hw    { set do_hw  1 }
        -sim   { set do_sim 1 }
        -gui   { set do_gui 1 }
        -no_tb { set no_tb  1 }
        -lint  { set do_lint 1 }
        -only  { set only    1 }
        -imp   { set do_imp  1 }
        -h - -help { usage }
        default { puts stderr [red "Unknown option: $arg"]; usage }
    }
}

if {$dut eq ""} { puts stderr [red "Missing -dut"]; usage }
# -define names for synth_design (lint / RTL view / -imp); SIM is not among them
set synth_defs [expr {[llength $defines] ? " -verilog_define {$defines}" : ""}]
if {[llength $defines]} { puts "Defines: [join $defines {, }] (+ SIM in simulation)" }
if {!$do_hw}    { puts stderr [red "Missing -hw"];  usage }
if {$do_gui && !$do_sim && !$do_imp} { die "-gui requires -sim (or -imp)" }
# Implementation works on the design only and always opens the Vivado GUI:
# never use the testbench; -sim/-gui are accepted but have no extra effect.
if {$do_imp} {
    if {$do_sim} { puts "NOTE: -imp given, -sim ignored (no simulation is run)" }
    set no_tb  1
    set do_sim 0
}

# ---- paths -----------------------------------------------------------------
set root    [file dirname [file normalize [info script]]]
set src     [file join $root source "${dut}.sv"]
set tb      [file join $root verif  "${dut}_tb.sv"]
# A DUT may also live in a sub-folder: source/<dir>/<dut>.sv and
# verif/<dir>/<dut>_tb.sv (the flat location is checked first, then
# <dir> = <dut>, then any other folder; it is an error if more than one
# other folder holds the file).
proc find_in_subdirs {dir dut fname} {
    if {[file exists [file join $dir $dut $fname]]} {
        return [file join $dir $dut $fname]
    }
    set hits [lsort [glob -nocomplain -directory $dir -types f */$fname]]
    if {[llength $hits] > 1} {
        die "$fname found in more than one folder:\n  [join $hits "\n  "]"
    }
    return [lindex $hits 0]
}
if {![file exists $src]} {
    set alt [find_in_subdirs [file join $root source] $dut "${dut}.sv"]
    if {$alt ne ""} { set src $alt }
}
if {![file exists $tb]} {
    set alt [find_in_subdirs [file join $root verif] $dut "${dut}_tb.sv"]
    if {$alt ne ""} { set tb $alt }
}
if {!$no_tb} {
    # Fall back to files sitting next to this script (e.g. the home directory)
    if {![file exists $src]} { set src [file join $root "${dut}.sv"] }
    if {![file exists $tb]}  { set tb  [file join $root "${dut}_tb.sv"] }
}
set top     [expr {$no_tb ? $dut : "${dut}_tb"}]
set snap    "${dut}_snap"
set workdir [file join $root build $dut]
set inc_dir [file join $root common]

if {[info exists ::env(XILINX_VIVADO)]} {
    set vivado_bin [file join $::env(XILINX_VIVADO) bin]
} else {
    set vivado_bin "C:/Xilinx/2025.1/Vivado/bin"
}

if {![file exists $src]} {
    die "design not found: ${dut}.sv (looked in source/, source/*/ and $root)"
}
if {$do_sim && !$no_tb && ![file exists $tb]} { die "testbench not found: $tb" }

file mkdir $workdir
cd $workdir

# Run a Vivado tool (.bat on Windows), streaming its output to the terminal.
# Lines reporting an error (ERROR:, Error:, FATAL:, $error/$fatal) are shown in red.
proc run_tool {tool args} {
    global vivado_bin tcl_platform
    if {$tcl_platform(platform) eq "windows"} {
        set cmd [list cmd /c [file nativename [file join $vivado_bin "${tool}.bat"]]]
    } else {
        set cmd [list [file join $vivado_bin $tool]]
    }
    puts "\n>>> $tool [join $args]"
    set pipe [open "|[list {*}$cmd {*}$args 2>@1]" r]
    while {[gets $pipe line] >= 0} {
        if {[regexp -nocase {^\s*(error|fatal)\M} $line]} {
            puts [red $line]
        } else {
            puts $line
        }
        flush stdout
    }
    if {[catch {close $pipe}]} {
        die "$tool failed (see $tool.log in [pwd])"
    }
}

proc yellow {msg} {
    return "\033\[1;33m$msg\033\[0m"
}

# -lint: run the Vivado RTL linter (full output -> lint.log), print its
# WARNING/CRITICAL WARNING/ERROR lines and return them. Never fails the build:
# a non-synthesizable design just shows up as lint errors.
proc run_lint {} {
    global vivado_bin tcl_platform design_files dut part inc_dir synth_defs
    set fh [open lint.tcl w]
    foreach f $design_files {
        puts $fh "read_verilog -sv {[file normalize $f]}"
    }
    puts $fh "synth_design -lint -top $dut -part $part -include_dirs {$inc_dir}$synth_defs"
    close $fh
    file delete -force lint.log
    if {$tcl_platform(platform) eq "windows"} {
        set cmd [list cmd /c [file nativename [file join $vivado_bin vivado.bat]]]
    } else {
        set cmd [list [file join $vivado_bin vivado]]
    }
    puts "\n>>> lint: synth_design -lint -top $dut (full output in lint.log)"
    flush stdout
    set null [expr {$tcl_platform(platform) eq "windows" ? "NUL" : "/dev/null"}]
    catch {exec {*}$cmd -mode batch -source lint.tcl -log lint.log -nojournal \
               >$null 2>@1}
    set msgs {}
    if {[file exists lint.log]} {
        set fh [open lint.log r]
        foreach line [split [read $fh] \n] {
            if {[regexp -nocase {^\s*(critical\s+warning|warning|error)\M} $line]} {
                lappend msgs $line
            }
        }
        close $fh
    } else {
        lappend msgs "ERROR: lint did not run (no lint.log produced)"
    }
    foreach line $msgs {
        if {[regexp -nocase {^\s*error} $line]} {
            puts [red $line]
        } else {
            puts [yellow $line]
        }
    }
    puts [lint_tally $msgs]
    return $msgs
}

proc lint_tally {msgs} {
    set w [llength [lsearch -all -regexp -nocase $msgs {^\s*(critical\s+)?warning}]]
    set e [llength [lsearch -all -regexp -nocase $msgs {^\s*error}]]
    return "Lint: $w warning(s), $e error(s)"
}

# Append lint results to an existing tool log.
proc append_lint {log msgs} {
    set fh [open $log a]
    puts $fh "\n---- RTL lint (synth_design -lint, full output in lint.log) ----"
    if {[llength $msgs]} {
        puts $fh [join $msgs \n]
    }
    puts $fh [lint_tally $msgs]
    close $fh
}

# ---- 1. compile (-hw) ------------------------------------------------------
# Compile every design file in source/ so submodules (e.g. full_adder_1bit
# used by fa_top) are always available; the top-level <dut> file is included
# even when it came from the fallback location. With -only, just <dut>'s file
# (plus the package files).
#
# Package files (a file that declares `package <name>;`, in source/ or
# common/) are always compiled first, so any module can `import <name>::*;`
# no matter how the files sort alphabetically, also with -only.
proc is_package_file {f} {
    set fh [open $f r]
    set text [read $fh]
    close $fh
    return [regexp -line {^\s*package\s+\w+\s*;} $text]
}
# All design files: source/*.sv plus source/<dir>/*.sv (one folder level).
proc source_files {root} {
    set sdir [file join $root source]
    return [lsort [concat \
        [glob -nocomplain -directory $sdir *.sv] \
        [glob -nocomplain -directory $sdir */*.sv]]]
}
set pkg_files {}
foreach f [lsort [concat \
        [source_files $root] \
        [glob -nocomplain -directory $inc_dir *.sv]]] {
    if {[is_package_file $f]} { lappend pkg_files $f }
}
if {$only} {
    # A DUT in a sub-folder (source/<dir>/) brings every file of that
    # folder, so its submodules are found; a flat DUT just its own file.
    if {[file dirname [file dirname $src]] eq [file join $root source]} {
        set design_files [lsort [glob -nocomplain -directory [file dirname $src] *.sv]]
    } else {
        set design_files [list $src]
    }
} else {
    set design_files [source_files $root]
    if {[lsearch -exact $design_files $src] < 0} { lappend design_files $src }
}
set other_files {}
foreach f $design_files {
    if {[lsearch -exact $pkg_files $f] < 0} { lappend other_files $f }
}
set design_files [concat $pkg_files $other_files]
set files $design_files
if {!$no_tb && [file exists $tb]} { lappend files $tb }
# SIM is defined only here (simulation compile). synth_design (lint / RTL view /
# -imp) does not define it, so `ifdef SIM code is left out of synthesis.
# The defines go through an options file (-f): on Windows xvlog.bat would split
# NAME=VAL at the '=' if it were given on the command line.
set fh [open xvlog_defines.f w]
foreach d [concat SIM $defines] { puts $fh "-d $d" }
close $fh
run_tool xvlog -sv -f xvlog_defines.f -i $inc_dir {*}$files -log xvlog.log

# ---- 1b. lint (-lint only; design only, <dut> as top) ----------------------
# xvlog/xelab don't report undriven/unused nets; the Vivado RTL linter does.
# Its findings are printed and go into xelab.log (after elaboration) or xvlog.log.
set lint_msgs {}
if {$do_lint} { set lint_msgs [run_lint] }

# ---- 1c. implementation (-imp): synth + opt/place/route, open in Vivado -----
if {$do_imp} {
    if {$do_lint} { append_lint xvlog.log $lint_msgs }
    set fh [open imp.tcl w]
    foreach f $design_files {
        puts $fh "read_verilog -sv {[file normalize $f]}"
    }
    puts $fh "synth_design -top $dut -part $part -include_dirs {$inc_dir}$synth_defs"
    puts $fh "opt_design"
    puts $fh "place_design"
    puts $fh "route_design"
    puts $fh "report_utilization -file imp_utilization.rpt"
    puts $fh "report_timing_summary -file imp_timing.rpt"
    puts $fh "catch {show_schematic \[concat \[get_cells\] \[get_ports\] \[get_nets\]\]}"
    close $fh
    run_tool vivado -mode gui -source imp.tcl \
        -log imp.log -journal imp.jou
    puts "\nVivado implemented view of '$dut' closed. Outputs in $workdir"
    exit 0
}

if {!$do_sim} {
    if {$do_lint} { append_lint xvlog.log $lint_msgs }
    puts "\nCompile of '$dut' done. Outputs in $workdir"
    exit 0
}

# ---- 2. elaborate ----------------------------------------------------------
run_tool xelab $top -debug typical --timescale 1ns/1ps -s $snap -log xelab.log
if {$do_lint} { append_lint xelab.log $lint_msgs }

# ---- 2b. design only (-no_tb): nothing to simulate -------------------------
if {$no_tb} {
    if {!$do_gui} {
        puts "\nElaboration of '$dut' (no testbench) done. Outputs in $workdir"
        exit 0
    }
    # Open the elaborated (RTL) design in Vivado and show its schematic.
    set fh [open rtl_elab.tcl w]
    foreach f $design_files {
        puts $fh "read_verilog -sv {[file normalize $f]}"
    }
    puts $fh "synth_design -rtl -top $dut -part $part -include_dirs {$inc_dir}$synth_defs"
    puts $fh "catch {show_schematic \[concat \[get_cells\] \[get_ports\] \[get_nets\]\]}"
    close $fh
    run_tool vivado -mode gui -source rtl_elab.tcl \
        -log vivado.log -journal vivado.jou
    puts "\nVivado RTL view of '$dut' closed. Outputs in $workdir"
    exit 0
}

# ---- 3. simulate -----------------------------------------------------------
if {$do_gui} {
    set fh [open wave.tcl w]
    puts $fh "log_wave -recursive *"
    puts $fh "add_wave {{/$top}}"
    puts $fh "run all"
    close $fh
    run_tool xsim $snap -gui -tclbatch wave.tcl -log xsim.log
} else {
    run_tool xsim $snap -runall -log xsim.log
}

puts "\nSimulation of '$dut' done. Outputs in $workdir"
