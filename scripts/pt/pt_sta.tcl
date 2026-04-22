#!/usr/bin/env pt_shell
# ============================================================
# Static Timing Analysis Script — Synopsys PrimeTime
# Design : lfsr_8bit
# Author : Sahil Lahane
# ============================================================

set DESIGN_NAME lfsr_8bit
set PDK_PATH    ./../ref

# Standard cell library
set_app_var search_path "$PDK_PATH/lib/db"
set_app_var target_library "saed32rvt_tt0p78vn40c.db"
set_app_var link_library   "* $target_library"

# Read routed netlist
read_verilog ./results/lfsr_8bit.routed.v
current_design $DESIGN_NAME
link_design

# Apply constraints
read_sdc ./results/lfsr_8bit.routed.sdc

# Load SPEF parasitics
read_parasitics -format spef ./results/lfsr_8bit_func_nom.spef

# Run timing analysis
update_timing -full
report_timing  -path_type full -delay_type max -max_paths 10 \
    > ./results/pt_setup_timing.rpt
report_timing  -path_type full -delay_type min -max_paths 10 \
    > ./results/pt_hold_timing.rpt
report_constraint -all_violators \
    > ./results/pt_violations.rpt
report_qor \
    > ./results/pt_qor.rpt

echo "STA complete. Check ./results/ for reports."
