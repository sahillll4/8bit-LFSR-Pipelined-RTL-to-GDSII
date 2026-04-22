#!/usr/bin/env icc2_shell
# ============================================================
# Physical Design Script — Synopsys IC Compiler II
# Covers: Floorplan → Power Plan → Placement → CTS → Route
# Author: Sahil Lahane
# ============================================================

set PDK_PATH ./../ref

# ----- Create Library -----
create_lib -ref_lib $PDK_PATH/lib/ndm/saed32rvt_c.ndm LFSR_LIB

# Read synthesised netlist
read_verilog {./../results/lfsr_mapped.v} \
    -library LFSR_LIB -design lfsr_8bit -top lfsr_8bit

# ============================================================
# 1. FLOORPLANNING
# ============================================================
initialize_floorplan -core -shape u_utilization 0.6 \
    -core_offset {3 3} -coincident_boundary false
place_pins -self
create_placement -floorplan -effort high
save_block -as lfsr_8bit_floorplan

# ============================================================
# 2. POWER PLANNING
# ============================================================
create_net -power  {VDD}
create_net -ground {VSS}
connect_pg_net -all_blocks -automatic

# Core power ring (M7/M8)
create_pg_ring_pattern core_ring_pattern \
    -horizontal_layer M7 -horizontal_width 0.4 -horizontal_spacing 0.3 \
    -vertical_layer   M8 -vertical_width   0.4 -vertical_spacing   0.3
set_pg_strategy core_power_ring -core \
    -pattern {{name: core_ring_pattern}{nets: {VDD VSS}}{offset: {0.5 0.5}}}
compile_pg -strategies core_power_ring

# Power mesh (M6/M7/M8)
create_pg_mesh_pattern mesh -layers {
    {{vertical_layer:   M6}{width: 0.34}{spacing: interleaving}{pitch: 5}{offset: 0.5}}
    {{horizontal_layer: M7}{width: 0.38}{spacing: interleaving}{pitch: 5}{offset: 0.5}}
    {{vertical_layer:   M8}{width: 0.38}{spacing: interleaving}{pitch: 5}{offset: 0.5}}
}
set_pg_strategy core_mesh \
    -pattern {{pattern: mesh}{nets: VDD VSS}} \
    -core -extension {stop: innermost_ring}
compile_pg -strategies core_mesh

# Standard cell rails (M1)
create_pg_std_cell_conn_pattern std_cell_rail -layers {M1} -rail_width 0.09
set_pg_strategy rail_strat -core \
    -pattern {{name: std_cell_rail}{nets: VDD VSS}}
compile_pg -strategies rail_strat
save_block -as lfsr_8bit_powerplan

# ============================================================
# 3. PLACEMENT
# ============================================================
remove_modes -all; remove_corners -all; remove_scenarios -all

set mode1    "func"
set corner1  "nom"
create_mode  $mode1
create_corner $corner1
create_scenario -name func::nom -mode func -corner nom
source ./../constraints/lfsr_8bit.sdc
current_scenario func::nom

# Load parasitic models
read_parasitic_tech \
    -tlup     $PDK_PATH/tech/star_rcxt/saed32nm_1p9m_Cmax.tluplus \
    -layermap $PDK_PATH/tech/star_rcxt/saed32nm_tf_itf_tluplus.map \
    -name p1
read_parasitic_tech \
    -tlup     $PDK_PATH/tech/star_rcxt/saed32nm_1p9m_Cmin.tluplus \
    -layermap $PDK_PATH/tech/star_rcxt/saed32nm_tf_itf_tluplus.map \
    -name p2
set_parasitic_parameters -late_spec p1 -early_spec p2

set_app_options -name place.coarse.continue_on_missing_scandef -value true
place_pins -self
place_opt
save_block -as lfsr_8bit_placement

# ============================================================
# 4. CLOCK TREE SYNTHESIS (CTS)
# ============================================================
synthesize_clock_tree
set_app_options -name cts.optimize.enable_local_skew   -value true
set_app_options -name cts.compile.enable_local_skew    -value true
set_app_options -name cts.compile.enable_global_route  -value false
set_app_options -name clock_opt.flow.enable_ccd        -value true
clock_opt
report_clock_qor
save_block -as lfsr_8bit_cts

# ============================================================
# 5. ROUTING
# ============================================================
set_app_options -name route.global.timing_driven              -value true
set_app_options -name route.global.crosstalk_driven           -value false
set_app_options -name route.track.timing_driven               -value true
set_app_options -name route.track.crosstalk_driven            -value true
set_app_options -name route.detail.timing_driven              -value true
set_app_options -name route.detail.antenna                    -value true
set_app_options -name route.detail.antenna_fixing_preference  -value use_diodes
set_app_options -name route.detail.diode_libcell_names        -value */ANTENNA_RVT

route_global
route_track
route_detail
route_auto
route_opt

# Write outputs
write_verilog    ./results/lfsr_8bit.routed.v
write_sdc -output ./results/lfsr_8bit.routed.sdc
write_parasitics -format spef -output ./results/lfsr_8bit_func_nom.spef
write_gds -merge_files {$PDK_PATH/lib/gds/saed32nm_rvt_oa.gds} lfsr_8bit.gds

save_block -as lfsr_8bit_routed
save_lib
