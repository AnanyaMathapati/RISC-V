# BabySoC Gate-Level Simulation (GLS) & Multi-Corner Static Timing Analysis

## Project Overview

This project performs Gate-Level Simulation (GLS) and multi-corner Static Timing Analysis (STA) on the **VSDBabySoC** design using Icarus Verilog, Yosys and OpenSTA.

The objective is to verify functional consistency between RTL and the synthesized gate-level netlist, evaluate timing across 13 process-voltage-temperature (PVT) corners, and compare reference timing constraints against a custom timing configuration.

The project also investigates critical setup and hold paths at the selected worst-case corner.

## Objectives

- Perform pre-synthesis RTL simulation.
- Synthesize the VSDBabySoC design using Yosys.
- Perform post-synthesis gate-level simulation.
- Compare RTL and GLS outputs at a fixed simulation checkpoint.
- Execute reference STA across 13 PVT corners.
- Execute custom STA across the same 13 PVT corners.
- Compare setup slack, hold slack, WNS and TNS.
- Analyze detailed setup and hold paths at the focus corner.
- Understand the impact of clock period and clock uncertainty on timing.

## Design and Tool Configuration

| Parameter | Configuration |
|---|---|
| Design | VSDBabySoC |
| HDL | Verilog |
| Synthesis tool | Yosys |
| Simulation tool | Icarus Verilog |
| Waveform viewer | GTKWave |
| STA tool | OpenSTA |
| Standard-cell library | SKY130 HD |
| Synthesis library corner | `tt_025C_1v80` |
| Number of STA corners | 13 |
| Focus corner | `ss_n40C_1v28` |
| GLS checkpoint | `66.63 µs` |

### Unique Timing Parameters

| Parameter | Value |
|---|---:|
| Reference clock period | 10.00 ns |
| Custom clock period | 13.75 ns |
| Setup uncertainty | 0.50 ns |
| Hold uncertainty | 0.08 ns |
| Focus corner | `ss_n40C_1v28` |

## Repository Structure

```text
VSDBabySoC/
│
├── TASK/
│   ├── README.md
│   ├── reference.sdc
│   ├── custom.sdc
│   │
│   ├── images/
│   │   ├── graphs/
│   │   │   ├── 01_setup_comparison.png
│   │   │   ├── 02_hold_comparison.png
│   │   │   ├── 03_wns_comparison.png
│   │   │   ├── 04_tns_comparison.png
│   │   │   └── sta_comparison.csv
│   │   │
│   │   ├── waveforms/
│   │   │   ├── rtl_checkpoint.png
│   │   │   └── gls_checkpoint.png
│   │   │
│   │   ├── handwritten/
│   │   │   ├── step1_flow.png
│   │   │   ├── step3_prediction.png
│   │   │   ├── step5_paths.png
│   │   │   └── step6_equations.png
│   │   │
│   │   └── reports/
│   │       └── focus_corner_report.png
│   │
│   ├── reports/
│   │   ├── reference_*.log
│   │   ├── custom_*.log
│   │   ├── focus_custom_fields.log
│   │   └── focus_custom_critical_paths.txt
│   │
│   └── waveforms/
│       ├── rtl_checkpoint.vcd
│       └── gls_checkpoint.vcd
│
├── scripts/
│   └── sta/
│       ├── run_reference.tcl
│       ├── focus_custom.tcl
│       ├── plot_sta.py
│       └── custom_scripts/
│           └── 13 custom corner scripts
│
└── src/
    ├── gls_model/
    │   └── sky130_fd_sc_hd.v
    ├── module/
    │   ├── testbench.v
    │   └── vsdbabysoc_synth.v
    └── script/
        ├── yosys.ys
        └── yosys_before_gls.ys
```

*Note: The image paths above are intended locations for the screenshots and handwritten evidence. Add those images before publishing. The four STA graphs, CSV, reports and checkpoint VCD files are already part of the staged project.*

---

# STEP 1 — Gate-Level Simulation

## 1.1 RTL Simulation

The VSDBabySoC RTL design was simulated using Icarus Verilog.

The simulation waveform was inspected using GTKWave, focusing on:

- `REF`
- `CLK`
- `reset`
- `RV_TO_DAC[9:0]`
- `OUT`

## 1.2 Synthesis

The design was synthesized using Yosys with the SKY130 HD standard-cell library at:

`tt_025C_1v80`

The synthesized netlist was used for post-synthesis gate-level simulation.

## 1.3 Gate-Level Simulation

The synthesized netlist was simulated using the SKY130 standard-cell simulation model.

The RTL and GLS waveforms were inspected at the specified checkpoint:

**66.63 µs**

### Checkpoint Comparison

| Signal | RTL | GLS |
|---|---|---|
| `RV_TO_DAC[9:0]` | `1100001100` | `1100001100` |
| DAC code (hex) | `30C` | `30C` |
| DAC code (decimal) | 780 | 780 |
| Analog output | 2.516129 V | 2.516129 V |

The digital DAC code matches in both simulations.

Since the synthesized netlist exposes the digital DAC code, the equivalent analog output was reconstructed in the GLS testbench using the same DAC transfer equation:

\[
OUT=VREFL+\frac{RV\_TO\_DAC}{1023}(VREFH-VREFL)
\]

At the checkpoint, both RTL and GLS produced an equivalent analog output of approximately **2.516129 V**.

### Initial Simulation Differences

Unknown (`X`) values may appear at the beginning of simulation because sequential elements are not necessarily initialized before reset takes effect.

After reset and subsequent active clock edges, the relevant signals become known.

The comparison at the specified checkpoint confirms matching DAC functionality.

### Waveform Evidence

![RTL checkpoint waveform](images/waveforms/rtl_checkpoint.png)

*Figure 1: RTL waveform at 66.63 µs.*

![GLS checkpoint waveform](images/waveforms/gls_checkpoint.png)

*Figure 2: GLS waveform at 66.63 µs.*

### RTL-to-GLS Flow

![RTL to GLS flow diagram](images/handwritten/step1_flow.png)

*Figure 3: RTL simulation, synthesis and gate-level verification flow.*

---

# STEP 2 — Reference and Custom STA

Static Timing Analysis was performed across 13 PVT corners using OpenSTA.

Two timing configurations were evaluated.

## 2.1 Reference SDC

File: `TASK/reference.sdc`

```tcl
create_clock -name CLK -period 10.0 [get_pins pll/CLK]
```

Reference configuration:
- Clock period: 10 ns
- No clock uncertainty
- No input or output delay constraints

## 2.2 Custom SDC

File: `TASK/custom.sdc`

```tcl
create_clock -name CLK -period 13.75 [get_pins pll/CLK]

set_clock_uncertainty -setup 0.50 [get_clocks CLK]

set_clock_uncertainty -hold 0.08 [get_clocks CLK]
```

Custom configuration:
- Clock period: 13.75 ns
- Setup uncertainty: 0.50 ns
- Hold uncertainty: 0.08 ns

## 2.3 PVT Corner Coverage

The following 13 corners were evaluated:

| No. | PVT Corner |
|---:|---|
| 1 | `ff_100C_1v65` |
| 2 | `ff_100C_1v95` |
| 3 | `ff_n40C_1v56` |
| 4 | `ff_n40C_1v65` |
| 5 | `ff_n40C_1v76` |
| 6 | `ss_100C_1v40` |
| 7 | `ss_100C_1v60` |
| 8 | `ss_n40C_1v28` |
| 9 | `ss_n40C_1v35` |
| 10 | `ss_n40C_1v40` |
| 11 | `ss_n40C_1v44` |
| 12 | `ss_n40C_1v76` |
| 13 | `tt_025C_1v80` |

---

# STEP 3 — Timing Prediction

The focus corner selected for detailed analysis was:

**`ss_n40C_1v28`**

The reference STA results were used to derive the expected custom timing behavior.

## 3.1 Setup Prediction

The custom clock period is increased from 10 ns to 13.75 ns.

The setup uncertainty is 0.50 ns.

Expected setup slack:

\[
S_{setup,custom}
=
S_{setup,reference}
+
(T_{custom}-T_{reference})
-
U_{setup}
\]

Substituting the measured reference setup slack:

\[
=-58.02+(13.75-10)-0.50
\]

\[
\boxed{S_{setup,custom}=-54.77\ ns}
\]

## 3.2 Hold Prediction

For an ordinary same-edge register-to-register hold path, the clock period does not directly improve hold slack.

The custom hold uncertainty is 0.08 ns.

For the ordinary hold path:

\[
S_{hold,custom}=S_{hold,reference}-U_{hold}
\]

\[
=1.83-0.08
\]

\[
\boxed{S_{hold,custom}=1.75\ ns}
\]

The worst reported hold path in this design is a clock-gating half-cycle check. Its required timing also changes with half the clock-period increase.

\[
S_{hold,custom}
=
-3.04-\frac{13.75-10}{2}-0.08
\]

\[
\boxed{S_{hold,custom}\approx-5.00\ ns}
\]

The exact reported value is -5.00 ns.

### Prediction Summary

| Metric | Expected custom result |
|---|---:|
| Worst setup slack | -54.77 ns |
| Ordinary hold slack | +1.75 ns |
| Worst clock-gating hold slack | -5.00 ns |

The calculations are compared with the custom STA results in the following sections.

### Handwritten Prediction

![Timing prediction and graph sketch](images/handwritten/step3_prediction.png)

*Figure 4: Hand calculation and timing prediction.*

---

# STEP 4 — Multi-Corner STA Results

The reference and custom STA results were collected across all 13 corners.

## 4.1 Complete STA Comparison

| PVT Corner | Ref Setup | Custom Setup | Ref Hold | Custom Hold | Ref WNS | Custom WNS | Ref TNS | Custom TNS |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| ff_100C_1v65 | 1.21 | 4.46 | -4.68 | -6.63 | 0.00 | 0.00 | 0.00 | 0.00 |
| ff_100C_1v95 | 2.67 | 5.92 | -4.74 | -6.70 | 0.00 | 0.00 | 0.00 | 0.00 |
| ff_n40C_1v56 | -0.31 | 2.94 | -4.64 | -6.59 | -0.31 | 0.00 | -71.47 | 0.00 |
| ff_n40C_1v65 | 0.75 | 4.00 | -4.68 | -6.63 | 0.00 | 0.00 | 0.00 | 0.00 |
| ff_n40C_1v76 | 1.68 | 4.93 | -4.71 | -6.67 | 0.00 | 0.00 | 0.00 | 0.00 |
| ss_100C_1v40 | -14.88 | -11.63 | -3.92 | -5.88 | -14.88 | -11.63 | -8880.10 | -5902.07 |
| ss_100C_1v60 | -7.89 | -4.64 | -4.23 | -6.19 | -7.89 | -4.64 | -3599.52 | -1647.08 |
| ss_n40C_1v28 | -58.02 | -54.77 | -3.04 | -5.00 | -58.02 | -54.77 | -39923.44 | -36717.25 |
| ss_n40C_1v35 | -36.50 | -33.25 | -3.52 | -5.48 | -36.50 | -33.25 | -25483.48 | -22333.94 |
| ss_n40C_1v40 | -27.38 | -24.13 | -3.75 | -5.70 | -27.38 | -24.13 | -19089.75 | -15946.47 |
| ss_n40C_1v44 | -22.39 | -19.14 | -3.89 | -5.84 | -22.39 | -19.14 | -15384.77 | -12289.94 |
| ss_n40C_1v76 | -5.67 | -2.42 | -4.41 | -6.37 | -5.67 | -2.42 | -2792.10 | -848.61 |
| tt_025C_1v80 | -0.24 | 3.01 | -4.61 | -6.57 | -0.24 | 0.00 | -55.76 | 0.00 |

*Slack values are in ns. TNS values are reproduced from the STA comparison CSV.*

## 4.2 Setup Slack Comparison

![Setup comparison](images/graphs/01_setup_comparison.png)

*Figure 5: Reference versus custom setup slack across 13 PVT corners.*

The custom configuration improves setup slack by 3.25 ns across the evaluated corners.

This improvement follows from the increase in clock period and the inclusion of setup uncertainty:

\[
13.75-10-0.50=3.25\ ns
\]

## 4.3 Hold Slack Comparison

![Hold comparison](images/graphs/02_hold_comparison.png)

*Figure 6: Reference versus custom hold slack across 13 PVT corners.*

The reported worst hold slack becomes more negative in the custom configuration.

The worst hold path is a clock-gating half-cycle check, so the increased clock period changes its half-cycle timing requirement. The additional hold uncertainty also reduces hold slack.

## 4.4 WNS Comparison

![WNS comparison](images/graphs/03_wns_comparison.png)

*Figure 7: Worst Negative Slack comparison.*

WNS improves in the custom configuration because the setup timing budget increases.

At several corners, the custom WNS reaches zero, indicating no negative setup slack in the reported result.

## 4.5 TNS Comparison

![TNS comparison](images/graphs/04_tns_comparison.png)

*Figure 8: Total Negative Slack comparison.*

The custom configuration reduces the magnitude of negative TNS at the slow corners.

This indicates an improvement in the aggregate setup timing violations.

---

# STEP 5 — Detailed Critical Path Analysis

Detailed timing analysis was performed at:

**Focus corner: `ss_n40C_1v28`**

The custom timing configuration was used for the detailed maximum and minimum path reports.

The following report fields were requested:

- Slew
- Capacitance
- Input pins
- Fanout

The report script is:

`scripts/sta/focus_custom.tcl`

## 5.1 Worst Setup Path

| Parameter | Value |
|---|---:|
| Startpoint | `_6422_` |
| Endpoint | `_6346_` |
| Data arrival time | 66.32 ns |
| Required time | 11.56 ns |
| Setup slack | -54.77 ns |

### Setup Path Cell Sequence

```text
_6422_ (dfxtp_1)
      |
   nor4_1
      |
  clkinv_1
      |
   o21ai_0
      |
   nand3_1
      |
   nor2_1
      |
  clkinv_1
      |
   o21ai_0
      |
   a21oi_1
      |
_6346_ (dfxtp_1)
```

The path contains multiple combinational logic stages between the launch and capture registers.

The accumulated cell and net delays result in a data arrival time of 66.32 ns, producing a setup slack of -54.77 ns.

## 5.2 Worst Hold Path

| Parameter | Value |
|---|---:|
| Startpoint | `_9490_` |
| Endpoint | `_9497_` |
| Data arrival time | 1.96 ns |
| Required time | 6.95 ns |
| Hold slack | -5.00 ns |

### Hold Path Cell Sequence

```text
_9490_
   |
 edfxtp_1
   |
 clkinv_1
   |
 nand3_1
   |
_9497_
```

The worst reported hold path is a clock-gating half-cycle timing check.

Its required time is affected by the half-cycle clock relationship and hold uncertainty.

An ordinary register-to-register hold path was also observed with a positive slack of approximately 1.75 ns. Therefore, the worst reported hold violation should not be confused with an ordinary same-edge register hold path.

### Critical Path Drawings

![Critical path drawings](images/handwritten/step5_paths.png)

*Figure 9: Hand-drawn setup and hold critical paths.*

### Detailed OpenSTA Report

![Focus corner detailed report](images/reports/focus_corner_report.png)

*Figure 10: Detailed setup and hold timing report at `ss_n40C_1v28`.*

---

# STEP 6 — Setup and Hold Timing Concepts

## 6.1 Setup Time

Setup time is the minimum amount of time that input data must remain stable before the active clock edge.

A setup violation occurs when data arrives too late for the capture register.

The setup slack is:

\[
Slack_{setup}=T_{required}-T_{arrival}
\]

- Positive slack: setup timing is satisfied.
- Zero slack: setup timing is exactly met.
- Negative slack: setup timing violation.

Increasing the clock period generally provides more time for data propagation and can improve setup slack.

## 6.2 Hold Time

Hold time is the minimum amount of time that input data must remain stable after the active clock edge.

A hold violation occurs when new data arrives too early at the capture register.

The hold slack is:

\[
Slack_{hold}=T_{arrival}-T_{required}
\]

- Positive slack: hold timing is satisfied.
- Zero slack: hold timing is exactly met.
- Negative slack: hold timing violation.

For an ordinary same-edge register-to-register hold check, increasing the clock period does not directly improve hold timing. Hold uncertainty reduces hold slack.

In this design, the worst reported hold path is a clock-gating half-cycle check, so its timing requirement is also affected by the half-cycle clock relationship.

### Handwritten Timing Explanation

![Setup and hold equations](images/handwritten/step6_equations.png)

*Figure 11: Setup and hold timing equations and explanation.*

---

# Results and Observations

The STA comparison produced the following key observations:

1. RTL and GLS produce matching DAC codes at the 66.63 µs checkpoint.
2. The equivalent analog output is 2.516129 V in both simulations.
3. Increasing the clock period from 10 ns to 13.75 ns improves setup slack.
4. Setup uncertainty of 0.50 ns reduces the setup improvement.
5. Hold uncertainty of 0.08 ns reduces hold slack.
6. The worst reported hold path is a clock-gating half-cycle check.
7. The custom timing configuration improves setup WNS and reduces the magnitude of setup TNS at the slow corners.
8. The selected focus corner, `ss_n40C_1v28`, has significant setup and hold violations that require further timing optimization.

## OpenSTA Operating-Condition Note

During the detailed STA run, OpenSTA displayed a warning indicating that the default operating condition `ss_n40C_1v28` was not found.

The selected Liberty file was loaded, and the script explicitly included `set_operating_conditions`. The warning persisted in the tool output and is retained here for transparency.

The reported timing values are the values collected from the executed STA reports.

---

# Project Files and Reproducibility

## Important Scripts

| File | Purpose |
|---|---|
| `src/script/yosys.ys` | Yosys synthesis script |
| `src/script/yosys_before_gls.ys` | Synthesis preparation for GLS |
| `scripts/sta/run_reference.tcl` | Reference STA flow |
| `scripts/sta/focus_custom.tcl` | Detailed focus-corner timing analysis |
| `scripts/sta/custom_scripts/` | Custom STA scripts for PVT corners |
| `scripts/sta/plot_sta.py` | STA comparison graph generation |
| `TASK/reference.sdc` | Reference timing constraints |
| `TASK/custom.sdc` | Custom timing constraints |

## Reports and Waveforms

- `TASK/reports/` contains reference and custom STA logs and detailed focus-corner reports.
- `TASK/waveforms/rtl_checkpoint.vcd` contains the RTL checkpoint waveform data.
- `TASK/waveforms/gls_checkpoint.vcd` contains the GLS checkpoint waveform data.
- `TASK/images/graphs/` contains the four STA comparison graphs and the comparison CSV.

---

# Conclusion

This project demonstrates a complete RTL-to-gate-level verification and multi-corner STA workflow for VSDBabySoC.

The GLS comparison confirms that the synthesized design produces the same DAC code as the RTL design at the specified simulation checkpoint.

The 13-corner STA analysis demonstrates how clock period and timing uncertainty affect setup and hold behavior. The detailed focus-corner analysis identifies critical setup and hold paths and highlights the impact of a clock-gating half-cycle timing check.

The project provides practical experience with:

- RTL and gate-level simulation
- Yosys synthesis
- SKY130 standard-cell libraries
- Icarus Verilog and GTKWave
- OpenSTA timing analysis
- SDC timing constraints
- Multi-corner PVT analysis
- Setup and hold timing
- Critical path analysis
- Timing report interpretation

**Key takeaway:** Timing closure requires more than increasing the clock period. Setup and hold constraints, clock relationships, uncertainty and critical path characteristics must all be considered.

---

## Author

**Ananya Mathapati**

VLSI | RTL-to-GDSII | Static Timing Analysis | Digital Design

