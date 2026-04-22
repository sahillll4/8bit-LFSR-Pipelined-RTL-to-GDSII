# 8-Bit Pipelined Linear Feedback Shift Register (LFSR) — RTL to GDSII

> **Complete ASIC implementation flow** using Synopsys EDA tools on the SAED 32nm RVT library.

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Repository Structure](#repository-structure)
4. [Tool Flow](#tool-flow)
5. [Key Results](#key-results)
6. [How to Run](#how-to-run)
7. [Author](#author)

---

## Project Overview

Linear Feedback Shift Registers (LFSRs) are sequential circuits widely used in:
- Pseudo-random number generation (PRNG)
- Cryptographic applications
- Data scrambling / descrambling
- Built-In Self-Test (BIST)

This project implements a **3-stage pipelined 8-bit LFSR** and takes it through the complete RTL-to-GDSII ASIC design flow using industry-standard Synopsys tools.

**Feedback Polynomial:** `x⁸ + x⁶ + x⁵ + x⁴ + 1`  
**Technology:** SAED 32nm RVT  
**Target Clock:** 100 MHz (10 ns period)

---

## Architecture

The design is split into three pipeline stages to improve timing closure:

```
     ┌──────────┐    ┌──────────┐    ┌──────────┐
clk─►│  Stage 0 │───►│  Stage 1 │───►│  Stage 2 │───► lfsr_out[7:0]
     │  (Input  │    │(Feedback │    │(Shift +  │
     │  Regs)   │    │  Calc)   │    │ Output)  │
     └──────────┘    └──────────┘    └──────────┘
```

| Stage | Function |
|-------|----------|
| Stage 0 | Registers `enable`, `load_seed`, `seed` inputs |
| Stage 1 | Computes XOR feedback from taps [7,5,4,3] |
| Stage 2 | Shifts register and drives output |

**I/O Ports:**

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | In | 1 | Clock |
| `rst_n` | In | 1 | Active-low synchronous reset |
| `enable` | In | 1 | Shift enable |
| `load_seed` | In | 1 | Load initial seed value |
| `seed` | In | 8 | Seed input |
| `lfsr_out` | Out | 8 | LFSR output sequence |

---

## Repository Structure

```
lfsr_8bit/
├── rtl/
│   └── lfsr_8bit.v              # RTL source (Verilog)
├── tb/
│   └── tb_lfsr_8bit.v           # Testbench
├── constraints/
│   └── lfsr_8bit.sdc            # Synopsys Design Constraints
├── scripts/
│   ├── dc/
│   │   └── dc_synthesis.tcl     # Design Compiler synthesis script
│   ├── icc2/
│   │   └── icc2_pnr.tcl         # IC Compiler II P&R script
│   └── pt/
│       └── pt_sta.tcl           # PrimeTime STA script
├── docs/
│   └── project_report.pdf       # Full project report with screenshots
├── results/                     # (generated) Netlists, SPEF, reports
└── README.md
```

---

## Tool Flow

```
Verilog RTL
    │
    ▼
[VCS] ──────────────────► Functional Simulation
    │
    ▼
[Design Compiler] ───────► Gate-level Netlist + SDC
    │
    ▼
[IC Compiler II]
  ├─ Floorplanning  (utilization ~60%)
  ├─ Power Planning (M1/M6/M7/M8 rings + mesh)
  ├─ Placement      (timing-driven, TLU+ parasitics)
  ├─ CTS            (local skew opt, CCD enabled)
  └─ Routing        (global → track → detail, antenna fixing)
    │
    ▼
[PrimeTime] ─────────────► STA Sign-off (setup + hold)
    │
    ▼
  GDSII
```

---

## Key Results

### Synthesis (Design Compiler)

| Metric | Value |
|--------|-------|
| Clock Period | 10 ns |
| Critical Path Slack (setup) | **+6.78 ns** |
| Total Negative Slack | 0.00 |
| Violating Paths | 0 |
| Leaf Cell Count | 104 |
| Sequential Cells | 26 |
| Combinational Cells | 78 |
| Cell Area | 337.25 µm² |
| Design Area | 395.69 µm² |

### Post-Route (IC Compiler II)

| Metric | Value |
|--------|-------|
| DRC Violations | **0** |
| Critical Path Slack | +7.39 ns |
| Hold Violations | 0 |
| Total Wire Length | 1178.93 µm |
| Total Wires | 798 |
| Total Contacts | 1148 |
| Core Area | 526.078 µm² |
| Chip Area | 976.462 µm² |

### STA Sign-off (PrimeTime)

| Check | Result |
|-------|--------|
| Setup (all paths) | ✅ Met |
| Hold (all paths) | ✅ Met |
| Design Status | **Timing Clean** |

---

## How to Run

### 1. RTL Simulation (VCS)

```bash
vcs -sverilog rtl/lfsr_8bit.v tb/tb_lfsr_8bit.v -o simv
./simv
# View waveform
dve -vpd vcdplus.vpd &
```

### 2. Logic Synthesis (Design Compiler)

```bash
cd scripts/dc
dc_shell -f dc_synthesis.tcl | tee dc_run.log
```

### 3. Physical Design (IC Compiler II)

```bash
cd scripts/icc2
icc2_shell -f icc2_pnr.tcl | tee icc2_run.log
```

### 4. Static Timing Analysis (PrimeTime)

```bash
cd scripts/pt
pt_shell -f pt_sta.tcl | tee pt_run.log
```

> **Note:** Ensure `$PDK_PATH` points to your local SAED 32nm PDK installation before running any script.

---

## Author

**Sahil Lahane**  
[LinkedIn](https://www.linkedin.com/in/sahillahane4)

---

*Completed: February 2026 | Tool Version: Synopsys V-2023.12-SP4*
