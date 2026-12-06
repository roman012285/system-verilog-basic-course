#!/usr/bin/env xtclsh.bat
# ---------------------------------------------------------------------------
# build.tcl - Vivado (xsim) compile / elaborate / simulate flow
#
# Workspace layout (relative to this script):
#   source/<dut>.sv      - design
#   verif/<dut>_tb.sv    - testbench (top module must be named <dut>_tb)
#   build/<dut>/         - generated outputs (logs, xsim.dir, ...)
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
# ---------------------------------------------------------------------------

# Wrap text in ANSI red so errors stand out in the terminal.
proc red {msg} {
    return "\033\[1;31m$msg\033\[0m"
}

proc usage {} {
    puts "Usage: build.tcl -dut <dut_name> -hw \[-sim\] \[-gui\] \[-no_tb\] \[-part <part>\]"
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
set part    "xc7a35tcpg236-1"

for {set i 0} {$i < [llength $argv]} {incr i} {
    set arg [lindex $argv $i]
    switch -- $arg {
        -dut   { incr i; set dut  [lindex $argv $i] }
        -part  { incr i; set part [lindex $argv $i] }
        -hw    { set do_hw  1 }
        -sim   { set do_sim 1 }
        -gui   { set do_gui 1 }
        -no_tb { set no_tb  1 }
        -h - -help { usage }
        default { puts stderr [red "Unknown option: $arg"]; usage }
    }
}

if {$dut eq ""} { puts stderr [red "Missing -dut"]; usage }
if {!$do_hw}    { puts stderr [red "Missing -hw"];  usage }
if {$do_gui && !$do_sim} { die "-gui requires -sim" }

# ---- paths -----------------------------------------------------------------
set root    [file dirname [file normalize [info script]]]
set src     [file join $root source "${dut}.sv"]
set tb      [file join $root verif  "${dut}_tb.sv"]
if {!$no_tb} {
    # Fall back to files sitting next to this script (e.g. the home directory)
    if {![file exists $src]} { set src [file join $root "${dut}.sv"] }
    if {![file exists $tb]}  { set tb  [file join $root "${dut}_tb.sv"] }
}
set top     [expr {$no_tb ? $dut : "${dut}_tb"}]
set snap    "${dut}_snap"
set workdir [file join $root build $dut]

if {[info exists ::env(XILINX_VIVADO)]} {
    set vivado_bin [file join $::env(XILINX_VIVADO) bin]
} else {
    set vivado_bin "C:/Xilinx/2025.1/Vivado/bin"
}

if {![file exists $src]} { die "design not found: $src" }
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

# ---- 1. compile (-hw) ------------------------------------------------------
# Compile every design file in source/ so submodules (e.g. full_adder_1bit
# used by fa_top) are always available; the top-level <dut> file is included
# even when it came from the fallback location.
set design_files [lsort [glob -nocomplain -directory [file join $root source] *.sv]]
if {[lsearch -exact $design_files $src] < 0} { lappend design_files $src }
set files $design_files
if {!$no_tb && [file exists $tb]} { lappend files $tb }
run_tool xvlog -sv {*}$files -log xvlog.log

if {!$do_sim} {
    puts "\nCompile of '$dut' done. Outputs in $workdir"
    exit 0
}

# ---- 2. elaborate ----------------------------------------------------------
run_tool xelab $top -debug typical --timescale 1ns/1ps -s $snap -log xelab.log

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
    puts $fh "synth_design -rtl -top $dut -part $part"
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
