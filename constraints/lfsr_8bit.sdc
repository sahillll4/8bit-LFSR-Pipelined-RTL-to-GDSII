# ============================================================
# Synopsys Design Constraints (SDC)
# Design : lfsr_8bit
# Clock  : 100 MHz (10 ns period)
# Author : Sahil Lahane
# ============================================================

# --- Clock Definition ---
create_clock -period 10 [get_ports clk]

# --- Input / Output Delays ---
set_input_delay  -max 2.0 -clock clk [all_inputs]
set_output_delay -max 2.0 -clock clk [all_outputs]

# --- Input Transition ---
set_input_transition 0.2 [all_inputs]

# --- Clock Uncertainty ---
set_clock_uncertainty -setup 0.30  [get_clocks clk]
set_clock_uncertainty -hold  0.100 [get_clocks clk]

# --- Max Transition ---
set_max_transition 0.50  [current_design]
set_max_transition -clock_path 0.150 [get_clocks clk]
