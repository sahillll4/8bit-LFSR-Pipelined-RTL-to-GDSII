#!/usr/bin/env dc_shell
# ============================================================
# Logic Synthesis Script — Synopsys Design Compiler
# Design : lfsr_8bit
# Author : Sahil Lahane
# ============================================================

source -echo -verbose ./rm_setup/dc_setup.tcl

set DESIGN_NAME      lfsr_8bit
set RTL_SOURCE_FILES ./../rtl/lfsr_8bit.v

# Define working library
define_design_lib WORK -path ./WORK

# Restrict cell usage for cleaner synthesis
foreach cell {FADD* HADD* AO* OA* NAND* XOR* NOR* XNOR* MUX*} {
    set_dont_use [get_lib_cells */$cell]
}

# Analyze and elaborate RTL
analyze   -format verilog ${RTL_SOURCE_FILES}
elaborate ${DESIGN_NAME}
current_design

# Apply timing constraints
read_sdc ./../constraints/lfsr_8bit.sdc

# Synthesize with ultra effort
compile_ultra

# Reports
report_timing
report_qor
report_area

# Write outputs
write -format verilog -hierarchy -output \
    ${RESULTS_DIR}/${DCRM_FINAL_VERILOG_OUTPUT_FILE}
write_sdc -output ${RESULTS_DIR}/lfsr_8bit.sdc
